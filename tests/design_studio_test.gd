extends Node
## The Home Studio: rooms found from the house, the room view (cutaway,
## picking, highlight), per-piece options, preview / apply / discard, the
## design lock (local lease and a fake server) and that leaving gives the
## house back exactly. Uses its own save files under user://cache, never the
## player's.

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")
const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
const TEST_DIR: String = "user://cache/design_studio_test"

var _failures: Array[String] = []
var _saved_files: Array[String] = []
var _clock: float = 0.0


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting Home Studio tests.")
	_saved_files = [SaveManager._furniture_file, SaveManager._object_materials_file, SaveManager._decor_file]
	_clean_dir(TEST_DIR)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	SaveManager._furniture_file = TEST_DIR.path_join("furniture_choices.json")
	SaveManager._object_materials_file = TEST_DIR.path_join("object_materials.json")
	SaveManager._decor_file = TEST_DIR.path_join("decor.json")
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	SaveManager._load_room_finishes()

	var house: Node3D = HOUSE_SCENE.instantiate() as Node3D
	add_child(house)
	var player_camera: Camera3D = Camera3D.new()
	add_child(player_camera)
	player_camera.current = true
	var studio: DesignStudio = DesignStudio.new()
	add_child(studio)
	studio.lock.local_root_override = TEST_DIR.path_join("lock")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR.path_join("lock")))
	for i: int in 3:
		await get_tree().process_frame

	await _check_photo_cameras(studio)
	await _check_studio(studio, player_camera)
	await _check_local_lock()
	await _check_remote_lock()

	studio.queue_free()
	house.queue_free()
	await get_tree().process_frame
	SaveManager.design_write_guard = Callable()
	SaveManager._furniture_file = _saved_files[0]
	SaveManager._object_materials_file = _saved_files[1]
	SaveManager._decor_file = _saved_files[2]
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	SaveManager._load_room_finishes()
	_clean_dir(TEST_DIR)
	if _failures.is_empty():
		print("Home Studio tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Home Studio tests failed: %d" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_studio(studio: DesignStudio, player_camera: Camera3D) -> void:
	_check(SaveManager.design_write_guard.is_valid(), "The studio should guard choice writes.")
	await studio.open_studio()
	_check(studio.is_open and studio.screen == "rooms", "The studio should open on the room cards.")
	var town: Node3D = get_tree().get_first_node_in_group("villa_neighbourhood") as Node3D
	_check(town == null or not town.visible, "The town should be hidden on the room cards.")
	_check(studio.lock.state == "editing", "The first person at the computer should get the lock (got %s)." % studio.lock.state)
	var ids: Array[String] = []
	for room: Dictionary in studio.rooms:
		ids.append(str(room["id"]))
	for wanted: String in ["living", "kitchen", "study", "master", "girl", "boy", "garden"]:
		_check(wanted in ids, "The studio should offer the room '%s'." % wanted)
	_check(studio.find_child("RoomCards", true, false).get_child_count() == studio.rooms.size(), "Every room should have a card.")

	var living: Dictionary = studio._room_by_id("living")
	studio.open_room(living)
	for i: int in 3:
		await get_tree().physics_frame
	_check(studio.camera.current and not player_camera.current, "The room view should use the studio camera.")
	var view: DesignRoomView = studio.room_view
	var hidden_ceiling: bool = false
	var hidden_outside: bool = false
	var shown_sofa: bool = false
	for entry: Array in view._meshes:
		if not is_instance_valid(entry[0]):
			continue  # Freed since (a piece rebuilt its model).
		var geometry: GeometryInstance3D = entry[0]
		var box: AABB = entry[1]
		if geometry.is_in_group("villa_ceilings") and box.get_center().x < 8.0 and box.get_center().z < 7.0:
			hidden_ceiling = hidden_ceiling or view.is_cut(geometry)
		if box.get_center().z > 10.5 and box.get_center().x < 4.0 and box.end.y < 2.5:
			hidden_outside = hidden_outside or view.is_cut(geometry)
	var sofa_node: Node3D = studio.places.place_node("sofa")
	for node: Node in sofa_node.find_children("*", "MeshInstance3D", true, false):
		shown_sofa = shown_sofa or ((node as MeshInstance3D).is_visible_in_tree() and not view.is_cut(node as MeshInstance3D))
	_check(hidden_ceiling, "The living room's ceiling should be cut away.")
	_check(hidden_outside, "The study's furniture should be hidden while the living room is shown.")
	_check(shown_sofa, "The sofa should stay in view.")
	var keys: Array[String] = []
	for target: Dictionary in view.pickable_targets():
		keys.append(DesignRoomView.key_of(target))
	_check("place:sofa" in keys and "wall:living" in keys and "floor:living" in keys, "The sofa, the walls and the floor should be pickable (%s)." % ", ".join(keys))

	# Hover and click through the real camera and physics.
	var sofa_target: Dictionary = {"type": "place", "id": "sofa"}
	var point: Vector2 = view.screen_point_of(sofa_target)
	var picked: Dictionary = view.pick(point)
	_check(DesignRoomView.key_of(picked) == "place:sofa", "Pointing at the sofa should find it (found %s)." % DesignRoomView.key_of(picked))
	studio.hover_at(point)
	_check(view.get_hovered() == "place:sofa" and view.has_overlay("place:sofa"), "Hovering should highlight the sofa.")
	var town_indoor: Node3D = get_tree().get_first_node_in_group("villa_neighbourhood") as Node3D
	_check(town_indoor == null or not town_indoor.visible, "The town should be hidden while a room inside is edited.")
	studio._view_input.mouse_exited.emit()
	_check(view.get_hovered() == "" and not view.has_overlay("place:sofa"), "Moving onto a panel should clear the glow.")
	studio.hover_at(point)
	studio.click_at(point)
	_check(studio.selected.get("id", "") == "sofa" and studio.find_child("ObjectPanel", true, false).visible, "Clicking should open the sofa's panel.")
	_check(not view.has_overlay("place:sofa"), "The chosen sofa should show its own colours, not the glow.")
	var finishes: Array[Dictionary] = DesignStudio.FINISH_LIBRARY.walls()
	finishes.append_array(DesignStudio.FINISH_LIBRARY.floors())
	var missing: Array[String] = []
	for entry: Dictionary in finishes:
		if not studio._finish_icon(str(entry["id"])).resource_path.ends_with("finishes/%s.png" % entry["id"]):
			missing.append(str(entry["id"]))
	_check(missing.is_empty(), "Every wall and floor finish should show a piece of itself (missing %s)." % ", ".join(missing))
	# Only Blender models are offered: no tile for the piece built in code.
	_check(studio.find_child("Model_original", true, false) == null, "The sofa should not offer the piece built in code.")
	studio._on_tab("materials")
	var original_swatches: Array[Node] = studio.find_children("Swatch_Original", "Button", true, false)
	var stripes: Texture2D = studio._stripes()
	var striped: int = 0
	for swatch: Node in original_swatches:
		if (swatch as Button).icon == stripes:
			striped += 1
	_check(not original_swatches.is_empty() and striped == 0, "Original colour swatches should show the real look (%d of %d striped)." % [striped, original_swatches.size()])
	studio._on_tab("models")
	var caps: Array[String] = studio.capabilities(studio.selected)
	_check(caps == ["models", "materials"], "A sofa should offer models and materials (got %s)." % str(caps))
	_check(studio.capabilities({"type": "wall", "id": "living"}) == ["wall"], "Walls should offer only wall finishes.")
	studio.hover_at(Vector2(-50, -50))
	_check(view.get_hovered() == "", "Pointing at nothing should clear the hover.")

	# How many original pieces offer their own surfaces (printed for the docs).
	var with_slots: int = 0
	var without: Array[String] = []
	for place_id: String in studio.places.place_ids():
		var piece: CustomizableObject = studio.places.materials_object(place_id) if studio.places.shown_choice(place_id) == "" else studio.places.customizable_at(place_id)
		if piece != null and not piece.slot_ids().is_empty():
			with_slots += 1
		else:
			without.append(place_id)
	print("Original pieces with surfaces: %d of %d (without: %s)" % [with_slots, studio.places.place_ids().size(), ", ".join(without)])
	_check(without.is_empty(), "Every original piece should offer surfaces (without: %s)." % ", ".join(without))

	# The original sofa's own fabric can change too (no library model needed).
	var original: CustomizableObject = studio.places.customizable_at("sofa")
	_check(original != null and original.object_id == "sofa:%s" % studio.places.default_model("sofa") and not original.slot_ids().is_empty(), "The default sofa should offer its own surfaces.")
	if original != null and not original.slot_ids().is_empty():
		var original_slot: String = original.slot_ids()[0]
		var before: Material = original.shown_material(original_slot)
		var options: Array[Dictionary] = original.compatible_materials(original_slot)
		_check(not options.is_empty(), "The original sofa's surface should have materials to choose.")
		if not options.is_empty():
			_check(studio.choose_material("sofa", original_slot, str(options[0]["id"])) == "", "Choosing a material for the original sofa should work.")
			_check(original.shown_material(original_slot) != before, "The original sofa should show the new material.")
			_check(studio.pending_count() == 1, "The original's material should wait for Apply.")
			studio.discard_changes()
			_check(original.shown_material(original_slot) == before, "Discard should bring the original material back.")

	# The whole room in one style, cycling variants; then back to the originals.
	var styles: Array[String] = studio.room_styles()
	print("Living room styles: ", ", ".join(styles))
	_check(not styles.is_empty(), "The living room should offer styles.")
	if not styles.is_empty():
		var changed: int = studio.preview_room_style(styles[0])
		_check(changed >= 2, "A room style should change several pieces (%d did)." % changed)
		_check(studio.pending_count() >= changed, "Every styled piece should wait for Apply.")
		var first_look: Dictionary = {}
		for place_id: String in studio.places.unsaved_places():
			first_look[place_id] = studio.places.current_choice(place_id)
			_check(FurniturePlaces.style_of(studio.places.current_choice(place_id)) == styles[0], "%s should show a %s model." % [place_id, styles[0]])
		studio.preview_room_style(styles[0])
		var moved: int = 0
		for place_id: String in first_look:
			if studio.places.current_choice(place_id) != first_look[place_id]:
				moved += 1
		print("Second variant moved %d of %d pieces." % [moved, first_look.size()])
		_check(moved >= 1 or first_look.size() == 0, "Trying the style again should show other variants where there are some.")
		_check(SaveManager.get_furniture_choice("sofa") == "", "A room style should not be saved before Apply.")
		studio._select({"type": "room", "id": "living", "name": "Whole room"})
		_check(studio.capabilities(studio.selected) == ["room"], "The whole room should offer styles.")
		_check(studio.find_child("RoomStyles", true, false) != null, "The style cards should be shown.")
		studio.preview_room_original()
		_check(studio.places.unsaved_places().is_empty() or studio.pending_count() == 0, "Original pieces everywhere should leave nothing to apply.")
		studio.discard_changes()
		studio._select({})

	# Compare: hold shows the saved look, letting go brings every change back.
	var compare_models: Array[String] = studio.places.candidates("sofa")
	compare_models.erase(studio.places.default_model("sofa"))
	var original_sofa: CustomizableObject = studio.places.materials_object("sofa")
	if not compare_models.is_empty():
		studio.choose_model("sofa", compare_models[0])
		var library_sofa: CustomizableObject = studio.places.materials_object("sofa")
		var compare_slot: String = library_sofa.slot_ids()[0] if library_sofa != null and not library_sofa.slot_ids().is_empty() else ""
		var compare_material: String = ""
		if compare_slot != "":
			var options_c: Array[Dictionary] = library_sofa.compatible_materials(compare_slot)
			if options_c.size() > 1:
				compare_material = str(options_c[1]["id"])
				studio.choose_material("sofa", compare_slot, compare_material)
		var compare_wall: String = str(FINISH_LIBRARY.walls()[1]["id"])
		studio.choose_finish("living", "walls", compare_wall)
		var waiting: int = studio.pending_count()
		studio.set_comparing(true)
		_check(studio.comparing and studio.places.shown_choice("sofa") == studio.places.default_model("sofa"), "Comparing should show the saved (default) sofa.")
		_check(studio.pending_count() == waiting, "Comparing should not lose the waiting changes.")
		_check(studio.places.customizable_at("sofa") != null and studio.places.customizable_at("sofa").asset_id == studio.places.default_model("sofa"), "Comparing should show the default sofa's surfaces.")
		studio.set_comparing(false)
		_check(studio.places.shown_choice("sofa") == compare_models[0], "Letting go should bring the chosen sofa back.")
		if compare_material != "":
			_check(studio.places.materials_object("sofa").current_choice(compare_slot) == compare_material, "Letting go should bring the chosen material back.")
		_check(studio._finish_choice("living")["wall"] == compare_wall, "Letting go should bring the wall finish back.")
		_check(studio.pending_count() == waiting, "After comparing the same changes should wait (%d, was %d)." % [studio.pending_count(), waiting])
		studio.discard_changes()
		_check(studio.pending_count() == 0 and studio.places.shown_choice("sofa") == studio.places.default_model("sofa"), "Discard after comparing should clear everything.")

	# Model: preview, discard, preview again, then apply.
	var models: Array[String] = studio.places.candidates("sofa")
	models.erase(studio.places.default_model("sofa"))
	_check(not models.is_empty(), "The sofa should have library models.")
	if models.is_empty():
		return
	_check(studio.choose_model("sofa", models[0]) == "", "Choosing a sofa model should work.")
	_check(studio.places.shown_choice("sofa") == models[0], "The chosen sofa should show at once.")
	_check(SaveManager.get_furniture_choice("sofa") == "", "Nothing should be saved before Apply.")
	_check(studio.pending_count() == 1, "One change should wait.")
	studio.discard_changes()
	_check(studio.places.shown_choice("sofa") == studio.places.default_model("sofa") and studio.pending_count() == 0, "Discard should bring the default back.")
	studio.choose_model("sofa", models[0])
	await get_tree().process_frame
	await get_tree().physics_frame
	_check(view.pick(view.screen_point_of(sofa_target)).get("id", "") == "sofa", "The new sofa should be pickable.")
	var object: CustomizableObject = studio.places.customizable_at("sofa")
	var slot_done: bool = false
	if object != null and not object.slot_ids().is_empty():
		var slot_id: String = object.slot_ids()[0]
		var materials: Array[Dictionary] = object.compatible_materials(slot_id)
		if not materials.is_empty():
			_check(studio.choose_material("sofa", slot_id, str(materials[0]["id"])) == "", "Choosing a material should work.")
			slot_done = true
			_check(studio.pending_count() == 2, "The model and the material should both wait.")
	_check(slot_done, "The library sofa should have a material slot to change.")
	var wall_id: String = str(FINISH_LIBRARY.walls()[0]["id"])
	_check(studio.choose_finish("living", "walls", wall_id) == "", "Choosing a wall finish should work.")
	_check(SaveManager.get_room_finish("living")["wall"] == "", "The wall should not be saved before Apply.")
	_check(await studio.apply_changes() == "", "Apply should save everything.")
	_check(SaveManager.get_furniture_choice("sofa") == models[0], "Apply should save the sofa model.")
	_check(object != null and not SaveManager.get_object_materials(object.object_id).is_empty(), "Apply should save the material.")
	_check(SaveManager.get_room_finish("living")["wall"] == wall_id, "Apply should save the wall finish.")
	_check(studio.pending_count() == 0, "Nothing should wait after Apply.")

	# Fixed things (kitchen run, shower) catch clicks; the pieces stay pickable.
	var blocked_rooms: int = 0
	var reachable: int = 0
	var total_places: int = 0
	var report: Array[String] = []
	for room_entry: Dictionary in studio.rooms:
		studio.open_room(room_entry)
		await get_tree().process_frame
		await get_tree().physics_frame
		await get_tree().physics_frame
		var count: int = studio.room_view.blocker_count()
		if count > 0:
			blocked_rooms += 1
		var room_reachable: int = 0
		for place_id: String in room_entry.get("places", []):
			var centre_point: Vector2 = studio.room_view.screen_point_of({"type": "place", "id": place_id})
			if centre_point.x < 0.0:
				continue
			total_places += 1
			if studio.room_view.pick(centre_point).get("id", "") == place_id:
				room_reachable += 1
		reachable += room_reachable
		report.append("%s %d blockers, %d/%d pickable" % [room_entry["id"], count, room_reachable, (room_entry.get("places", []) as Array).size()])
	print("Blockers: ", "; ".join(report))
	_check(blocked_rooms >= 2, "Fixed things in some rooms should block clicks (%d rooms)." % blocked_rooms)
	_check(reachable * 10 >= total_places * 8, "Most pieces should still be pickable at their middle (%d of %d)." % [reachable, total_places])
	_check_kids_room(studio)
	await _check_garden_zones(studio)
	studio.open_room(studio._room_by_id("living"))

	# Long walls are drawn clipped to the room.
	var wall_box: MeshInstance3D = MeshInstance3D.new()
	var long_mesh: BoxMesh = BoxMesh.new()
	long_mesh.size = Vector3(10.0, 3.0, 0.2)
	wall_box.mesh = long_mesh
	add_child(wall_box)
	wall_box.global_position = Vector3(3.0, 1.5, 0.0)
	var clipped: MeshInstance3D = DesignRoomView.clipped_copy(wall_box, Rect2(0.0, -1.0, 2.0, 2.0))
	var clipped_box: AABB = clipped.mesh.get_aabb() if clipped != null else AABB()
	_check(clipped != null and is_equal_approx(clipped_box.position.x, 0.0) and is_equal_approx(clipped_box.end.x, 2.0) and is_equal_approx(clipped_box.size.y, 3.0), "A long wall should be cut at the room edge (%s)." % clipped_box)
	if clipped != null:
		clipped.free()
	wall_box.queue_free()
	var clipped_rooms: int = 0
	var outside: int = 0
	for room_entry: Dictionary in studio.rooms:
		if bool(room_entry.get("outdoor", false)):
			continue
		studio.open_room(room_entry)
		await get_tree().process_frame
		if studio.room_view.clipped_count() > 0:
			clipped_rooms += 1
		var area: Rect2 = (room_entry["rect"] as Rect2).grow(DesignRoomView.ROOM_MARGIN + 0.01)
		for copy: Node in studio.room_view.find_children("Clipped_*", "MeshInstance3D", false, false):
			var copy_box: AABB = (copy as MeshInstance3D).mesh.get_aabb()
			if not area.encloses(Rect2(copy_box.position.x, copy_box.position.z, copy_box.size.x, copy_box.size.z)):
				outside += 1
	print("Rooms with clipped long meshes: ", clipped_rooms)
	_check(clipped_rooms >= 3, "Long walls should be clipped in several rooms (%d)." % clipped_rooms)
	_check(outside == 0, "No clipped copy should reach past its room (%d)." % outside)
	studio.open_room(studio._room_by_id("living"))
	await _check_freed_meshes(studio)

	# Leaving: everything cut away comes back; the player's camera returns.
	await studio._close_now()
	var town_after: Node3D = get_tree().get_first_node_in_group("villa_neighbourhood") as Node3D
	_check(town_after != null and town_after.visible, "The town should come back when the studio closes.")
	_check(not studio.is_open and player_camera.current, "Leaving should give the player's camera back.")
	var leftover: int = 0
	for node: Node in find_children("*", "GeometryInstance3D", true, false):
		if (node as GeometryInstance3D).layers == DesignRoomView.HIDDEN_LAYER:
			leftover += 1
		if (node as GeometryInstance3D).material_overlay != null and (node as GeometryInstance3D).material_overlay.resource_name == "":
			pass
	_check(leftover == 0, "No mesh should stay cut away after leaving (%d did)." % leftover)
	await get_tree().process_frame
	_check(studio.room_view.find_children("Clipped_*", "MeshInstance3D", false, false).is_empty(), "Clipped copies should be gone after leaving.")
	_check(studio.lock.state == "idle", "Leaving should release the lock.")
	_check(SaveManager.set_furniture_choice("sofa", "") == "", "With nobody editing, the local home may still be changed by tools.")


## Every room's photo camera is a place whose model can change (five
## Blender cameras); the body that is clicked for photos stays.
func _check_photo_cameras(studio: DesignStudio) -> void:
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	var models: Dictionary = {}
	for room: String in ["living", "kitchen", "study", "hall", "master", "girl", "boy", "uphall", "balcony"]:
		var place_id: String = "photo_camera_" + room
		_check(places.has_place(place_id), "The %s camera should be a furniture place." % room)
		if not places.has_place(place_id):
			continue
		_check(places.candidates(place_id).size() >= 4, "The %s camera should offer the camera models (%d)." % [room, places.candidates(place_id).size()])
		_check(places.place_node(place_id).get_parent() is PhotoCamera, "The %s camera place should sit inside the clickable camera." % room)
		models[str(places.place_node(place_id).get_meta("original_asset", ""))] = true
		_check(not str(places.place_node(place_id).get_meta("original_asset", "")) in places.candidates(place_id), "The %s camera should not offer its own model twice." % room)
	_check(models.size() == 5, "The rooms should show all five camera models (%d)." % models.size())
	var kitchen: String = "photo_camera_kitchen"
	if not places.has_place(kitchen):
		return
	var node: Node3D = places.place_node(kitchen)
	var body: PhotoCamera = node.get_parent() as PhotoCamera
	_check(places.preview(kitchen, "camera_instant_01") == "", "The kitchen camera should take the instant camera.")
	await get_tree().process_frame
	var original: Node3D = node.get_node("CameraModel") as Node3D
	_check(not original.visible, "The original camera should hide when another is chosen.")
	var shown: AABB = AABB()
	var first: bool = true
	for mesh: Node in node.find_children("*", "MeshInstance3D", true, false):
		if not (mesh as MeshInstance3D).is_visible_in_tree():
			continue
		var box: AABB = (mesh as MeshInstance3D).global_transform * (mesh as MeshInstance3D).get_aabb()
		shown = box if first else shown.merge(box)
		first = false
	_check(not first and absf(shown.position.y - node.global_position.y) < 0.02, "The new camera should stand where the old one stood (bottom %.3f, place %.3f)." % [shown.position.y, node.global_position.y])
	_check(shown.size.x > 0.2 and shown.size.x < 0.4, "The new camera should be camera-sized (%.2f m wide)." % shown.size.x)
	_check(body.can_interact and body.get_node("CollisionShape3D") != null, "The camera should still be clickable for photos.")
	places.discard_preview()
	await get_tree().process_frame
	_check(original.visible, "Discarding should bring the original camera back.")


## The girl's room is styled only with its own pieces, and its own wall papers
## come first; the living room never offers them.
func _check_kids_room(studio: DesignStudio) -> void:
	studio.open_room(studio._room_by_id("girl"))
	var styles: Array[String] = studio.room_styles()
	_check(styles == FurniturePlaces.kid_styles("girl"), "The girl's room should offer only its own styles (got %s)." % str(styles))
	if not styles.is_empty():
		var changed: int = studio.preview_room_style(styles[0])
		_check(changed >= 10, "A girl's room style should change most pieces (%d did)." % changed)
		var prints: Dictionary = {}
		for place_id: String in studio.places.unsaved_places():
			_check(FurniturePlaces.style_of(studio.places.current_choice(place_id)) == styles[0], "%s should take the %s piece." % [place_id, styles[0]])
			if studio.places.place_kind(place_id) == "wall_art":
				prints[studio.places.current_choice(place_id)] = true
		_check(prints.size() >= 2, "The pictures should not all be the same print.")
		studio.discard_changes()
	studio._select({"type": "wall", "id": "girl", "name": "Walls"})
	studio._on_tab("wall")
	var first_group: Node = studio.find_child("Group_kids", true, false)
	_check(first_group != null and first_group.get_child_count() >= 3, "The girl's room should show its own wall papers first.")
	studio._select({})
	studio.open_room(studio._room_by_id("living"))
	_check(not "kids_blossom" in studio.room_styles() and not "kids_space" in studio.room_styles(), "The living room should not offer the kids' styles.")
	studio._select({"type": "wall", "id": "living", "name": "Walls"})
	studio._on_tab("wall")
	var kids_group: Node = null
	for node: Node in studio.find_children("Group_kids", "", true, false):
		if not node.is_queued_for_deletion():
			kids_group = node
	_check(kids_group == null, "The living room should not offer the kids' papers.")
	studio._select({})


## The garden first offers its areas (pool, pergola, lounge, dog house): the
## mouse finds an area, a click zooms in, then its pieces are picked as usual.
func _check_garden_zones(studio: DesignStudio) -> void:
	var garden: Dictionary = studio._room_by_id("garden")
	var zone_places: Dictionary = {}
	for zone: Dictionary in garden.get("zones", []):
		zone_places[str(zone["id"])] = zone["places"]
	print("Garden areas: ", zone_places)
	for wanted: Array in [["pool", "pool_lounger_1"], ["pool", "record_cabinet"], ["lounge", "lounge_sofa_north"], ["dog", "dog_house"], ["pergola", "pergola_table"], ["pergola", "barbecue"], ["front", "snowman"], ["front", "front_wreath"]]:
		_check(str(wanted[1]) in (zone_places.get(str(wanted[0]), []) as Array), "The garden area '%s' should hold '%s'." % wanted)
	var places: FurniturePlaces = studio.places
	for place_id: String in ["dog_house", "pergola_table", "barbecue"]:
		_check(places.candidates(place_id).size() >= 2, "'%s' should offer library models (%d)." % [place_id, places.candidates(place_id).size()])
	studio.open_room(garden)
	var town: Node3D = get_tree().get_first_node_in_group("villa_neighbourhood") as Node3D
	_check(town != null and town.visible, "The town should show around the garden in the studio.")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var view: DesignRoomView = studio.room_view
	_check(studio.in_zone_overview(), "The garden should open on its areas.")
	_check(studio.find_child("ZoneLabel_pool", true, false) != null and studio.find_child("ZoneLabel_dog", true, false) != null, "Every area should show its name.")
	_check(not studio.find_child("ZoneBackButton", true, false).visible, "The whole garden needs no way back to itself.")
	# Pointing at a lounger finds the pool area, not the lounger.
	var lounger: Dictionary = {"type": "place", "id": "pool_lounger_1"}
	var point: Vector2 = view.screen_point_of(lounger)
	studio.hover_at(point)
	_check(studio.hovered_zone == "pool" and view.get_hovered() == "", "Hovering a lounger in the garden should light the pool area (area '%s', piece '%s')." % [studio.hovered_zone, view.get_hovered()])
	_check("place:pool_lounger_1" in view.get_hovered_group() and view.has_overlay("place:record_cabinet"), "The whole pool area should light up.")
	var far: float = studio.camera.distance
	studio.click_at(point)
	_check(studio.selected.is_empty() and str(studio.current_zone.get("id", "")) == "pool", "Clicking the pool area should open it, not a piece.")
	_check(studio.camera.distance < far * 0.7, "Opening an area should zoom in (%.1f -> %.1f m)." % [far, studio.camera.distance])
	_check(studio.find_child("ZoneBackButton", true, false).visible and studio.find_child("ZoneLabel_pool", true, false) == null, "An open area should offer the way back and hide the area names.")
	studio.camera.snap()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var keys: Array[String] = []
	for target: Dictionary in view.pickable_targets():
		keys.append(DesignRoomView.key_of(target))
	_check("place:pool_lounger_1" in keys and not "place:lounge_sofa_north" in keys, "Only the pool area's pieces should be pickable there (%s)." % ", ".join(keys))
	point = view.screen_point_of(lounger)
	studio.hover_at(point)
	_check(view.get_hovered() == "place:pool_lounger_1", "Inside the area the lounger itself should light up (got '%s')." % view.get_hovered())
	studio.click_at(point)
	_check(studio.selected.get("id", "") == "pool_lounger_1", "Inside the area a click should open the lounger.")
	studio.go_back()
	studio.go_back()
	_check(studio.in_zone_overview() and studio.selected.is_empty(), "Esc should close the panel, then go back to the whole garden.")
	studio.camera.snap()
	await get_tree().physics_frame
	await get_tree().physics_frame
	for zone_id: String in ["dog", "lounge", "pergola", "front"]:
		var zone_point: Vector2 = studio.zone_screen_point(zone_id)
		_check(studio.zone_at(zone_point) == zone_id, "The middle of the '%s' area should find it (found '%s')." % [zone_id, studio.zone_at(zone_point)])
	# The kennel and the pergola table take library models; the table's
	# dressing goes with the new top, the bench cushions with the old benches.
	_check(places.preview("dog_house", places.candidates("dog_house")[0]) == "", "The dog house should take a library kennel.")
	var table_model: String = "garden_table_01"
	_check(places.preview("pergola_table", table_model) == "", "The pergola table should take a garden table.")
	await get_tree().process_frame
	var table_place: Node3D = places.place_node("pergola_table")
	var runner: Node3D = table_place.find_child("TableRunner", true, false) as Node3D
	var cushion: Node3D = table_place.find_child("BenchCushion", true, false) as Node3D
	_check(runner != null and runner.get_meta("furniture_part", "") == "decor", "The table dressing should ride on the pergola table.")
	_check(cushion != null and not cushion.is_visible_in_tree(), "The bench cushions should go with the original benches.")
	places.discard_preview()
	await get_tree().process_frame
	_check(cushion != null and not cushion.is_visible_in_tree() and places.shown_choice("pergola_table") == places.default_model("pergola_table"), "Discarding should bring the default table back (the code benches stay hidden).")


## A shared-home change can rebuild a model while the room view is open, so
## meshes it knows about are freed under it. Seen live: "Trying to assign
## invalid previously freed instance" in update_cutaway, every frame.
func _check_freed_meshes(studio: DesignStudio) -> void:
	var view: DesignRoomView = studio.room_view
	await get_tree().process_frame
	var with_copy: MeshInstance3D = null
	var plain: GeometryInstance3D = null
	for entry: Array in view._meshes:
		if not is_instance_valid(entry[0]):
			continue
		var geometry: GeometryInstance3D = entry[0]
		if with_copy == null and view.clipped_copy_of(geometry as MeshInstance3D) != null if geometry is MeshInstance3D else false:
			with_copy = geometry as MeshInstance3D
		elif plain == null and not view.is_cut(geometry):
			plain = geometry
	_check(with_copy != null and plain != null, "The living room should have a clipped wall and a plain mesh to free.")
	if with_copy == null or plain == null:
		return
	var copy: MeshInstance3D = view.clipped_copy_of(with_copy)
	var count_before: int = view._meshes.size()
	with_copy.free()
	plain.free()
	# Move the camera to every side so the cutaway is recomputed.
	var rect: Rect2 = view.room["rect"]
	for corner: Vector2 in [rect.position, rect.end, Vector2(rect.position.x, rect.end.y), Vector2(rect.end.x, rect.position.y)]:
		studio.camera.global_position = Vector3(corner.x, float(view.room["floor_y"]) + 3.0, corner.y)
		view.update_cutaway(true)
		await get_tree().process_frame
	var freed_left: int = 0
	for entry: Array in view._meshes:
		if not is_instance_valid(entry[0]):
			freed_left += 1
	_check(freed_left == 0 and view._meshes.size() == count_before - 2, "Freed meshes should be dropped from the room view (%d left)." % freed_left)
	_check(not is_instance_valid(copy) or copy.is_queued_for_deletion(), "A freed wall's clipped copy should go too.")
	_check(view.pick(view.screen_point_of({"type": "place", "id": "sofa"})).get("id", "") == "sofa", "Picking should still work after meshes were freed.")


func _check_local_lock() -> void:
	var folder: String = TEST_DIR.path_join("lock2")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	_clock = 1000000.0
	var a: DesignLock = _make_lock(folder)
	var b: DesignLock = _make_lock(folder)
	await get_tree().process_frame
	# 1. A gets the lock.
	_check(await a.open_session(), "User A should get the editing lock.")
	_check(a.is_editing() and a.commit_error() == "", "A may apply changes.")
	# 2. B can browse only.
	_check(not await b.open_session(), "User B should not get the lock while A edits.")
	_check(b.state == "read_only" and b.commit_error() == DesignLock.BUSY_TEXT, "B should be read-only with the busy message.")
	# 3. B cannot change anything, not even through a direct save.
	SaveManager.design_write_guard = b.write_guard
	_check(SaveManager.set_furniture_choice("sofa", "") != "", "A direct save by B should be refused.")
	_check(SaveManager.set_room_finish("living", "", "") != "", "A finish save by B should be refused.")
	SaveManager.design_write_guard = a.write_guard
	_check(SaveManager.set_room_finish("living", "", "") == "", "A's save should go through.")
	# A renews within its lease.
	_clock += 20.0
	_check(await a.renew(), "A should be able to renew its lease.")
	# 4. A leaves; 5. B takes it.
	await a.close_session()
	_check(a.state == "idle", "A should be idle after leaving.")
	_check(await b.acquire(), "B should get the lock once A has left.")
	await b.close_session()
	# 6. A disconnects: its lease runs out by itself.
	_check(await a.open_session(), "A should get the lock again.")
	_clock += float(DesignLock.LEASE_SECONDS) + 5.0
	_check(not a.is_editing(), "A's lock should expire when A stops renewing.")
	# 7. An expired lock cannot apply anything.
	_check(a.commit_error() == DesignLock.EXPIRED_TEXT, "An expired lock should refuse to apply.")
	_check(not await a.renew(), "An expired lease should not be renewed.")
	SaveManager.design_write_guard = a.write_guard
	_check(SaveManager.set_furniture_choice("sofa", "") != "", "A direct save on an expired lock should be refused.")
	_check(await b.open_session(), "B should take the expired lock.")
	_check(not await a.acquire() and a.state == "read_only", "A should come back read-only while B edits.")
	await b.close_session()
	SaveManager.design_write_guard = Callable()
	a.queue_free()
	b.queue_free()


## The same seven steps against a fake server that behaves like the SQL
## functions (one row per home, lease, renew only while live).
func _check_remote_lock() -> void:
	var server: Dictionary = {}
	var a: DesignLock = _make_lock("")
	var b: DesignLock = _make_lock("")
	a.rpc_override = _fake_rpc.bind(server, "user-a")
	b.rpc_override = _fake_rpc.bind(server, "user-b")
	await get_tree().process_frame
	a.remote_home_id = "home"
	b.remote_home_id = "home"
	_clock = 2000000.0
	_check(await a.acquire(), "Online: A should get the lock.")
	_check(not await b.acquire() and b.state == "read_only", "Online: B should be read-only.")
	_check(b.holder_name == "user-a", "Online: B should be told who is editing.")
	_clock += 20.0
	_check(await a.renew(), "Online: A should renew.")
	await a.close_session()
	_check(server.is_empty(), "Online: leaving should release the lock on the server.")
	_check(await b.acquire(), "Online: B should get it after A left.")
	await b.close_session()
	_check(await a.acquire(), "Online: A should get it again.")
	_clock += float(DesignLock.LEASE_SECONDS) + 1.0
	_check(not await a.renew() and a.state == "expired", "Online: an expired lease should not renew.")
	_check(a.commit_error() == DesignLock.EXPIRED_TEXT, "Online: an expired lock should not apply.")
	_check(await b.acquire(), "Online: B should take the expired lock.")
	a.rpc_override = func(_name: String, _payload: Dictionary) -> Dictionary: return {"ok": false, "status": 0, "error": "offline"}
	_check(not await a.acquire() and a.state == "offline", "Online: without a connection A should browse only.")
	a.queue_free()
	b.queue_free()


func _fake_rpc(function_name: String, payload: Dictionary, server: Dictionary, user: String) -> Dictionary:
	await get_tree().process_frame
	var session: String = str(payload.get("p_session_id", ""))
	var live: bool = not server.is_empty() and float(server["expires"]) > _clock
	var mine: bool = live and server["user"] == user and server["session"] == session
	var lease: float = float(payload.get("p_lease_seconds", 45))
	var data: Dictionary = {}
	match function_name:
		"acquire_home_design_lock":
			var taken: bool = not live or mine
			if taken:
				server["user"] = user
				server["session"] = session
				server["expires"] = _clock + lease
			data = {"acquired": taken, "holder_name": str(server.get("user", "")), "same_person": server.get("user", "") == user, "expires_in": float(server["expires"]) - _clock}
		"renew_home_design_lock":
			if mine:
				server["expires"] = _clock + lease
			data = {"renewed": mine, "expires_in": float(server.get("expires", 0.0)) - _clock}
		"release_home_design_lock":
			if not server.is_empty() and server["user"] == user and server["session"] == session:
				server.clear()
			data = {"released": true}
	return {"ok": true, "data": data}


func _make_lock(folder: String) -> DesignLock:
	var lock: DesignLock = DesignLock.new()
	lock.local_root_override = folder
	lock.clock_override = func() -> float: return _clock
	add_child(lock)
	return lock


func _clean_dir(path: String) -> void:
	var absolute: String = ProjectSettings.globalize_path(path)
	if not DirAccess.dir_exists_absolute(absolute):
		return
	for folder: String in DirAccess.get_directories_at(absolute):
		_clean_dir(path.path_join(folder))
	for file_name: String in DirAccess.get_files_at(absolute):
		DirAccess.remove_absolute(absolute.path_join(file_name))
	DirAccess.remove_absolute(absolute)


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
