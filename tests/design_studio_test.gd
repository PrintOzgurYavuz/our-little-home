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
	studio.click_at(point)
	_check(studio.selected.get("id", "") == "sofa" and studio.find_child("ObjectPanel", true, false).visible, "Clicking should open the sofa's panel.")
	var caps: Array[String] = studio.capabilities(studio.selected)
	_check(caps == ["models", "materials"], "A sofa should offer models and materials (got %s)." % str(caps))
	_check(studio.capabilities({"type": "wall", "id": "living"}) == ["wall"], "Walls should offer only wall finishes.")
	studio.hover_at(Vector2(-50, -50))
	_check(view.get_hovered() == "", "Pointing at nothing should clear the hover.")

	# Model: preview, discard, preview again, then apply.
	var models: Array[String] = studio.places.candidates("sofa")
	_check(not models.is_empty(), "The sofa should have library models.")
	if models.is_empty():
		return
	_check(studio.choose_model("sofa", models[0]) == "", "Choosing a sofa model should work.")
	_check(studio.places.shown_choice("sofa") == models[0], "The chosen sofa should show at once.")
	_check(SaveManager.get_furniture_choice("sofa") == "", "Nothing should be saved before Apply.")
	_check(studio.pending_count() == 1, "One change should wait.")
	studio.discard_changes()
	_check(studio.places.shown_choice("sofa") == "" and studio.pending_count() == 0, "Discard should bring the original back.")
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

	# Leaving: everything cut away comes back; the player's camera returns.
	await studio._close_now()
	_check(not studio.is_open and player_camera.current, "Leaving should give the player's camera back.")
	var leftover: int = 0
	for node: Node in find_children("*", "GeometryInstance3D", true, false):
		if (node as GeometryInstance3D).layers == DesignRoomView.HIDDEN_LAYER:
			leftover += 1
		if (node as GeometryInstance3D).material_overlay != null and (node as GeometryInstance3D).material_overlay.resource_name == "":
			pass
	_check(leftover == 0, "No mesh should stay cut away after leaving (%d did)." % leftover)
	_check(studio.lock.state == "idle", "Leaving should release the lock.")
	_check(SaveManager.set_furniture_choice("sofa", "") == "", "With nobody editing, the local home may still be changed by tools.")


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
