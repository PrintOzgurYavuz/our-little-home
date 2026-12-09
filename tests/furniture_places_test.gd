extends Node
## Furnish: the place rules, swapping a villa piece for a library model and
## back, decor following the new piece, saving and loading the choices,
## damaged-file safety and per-place material choices (the Home Studio is in
## design_studio_test).
## Uses its own save files under user://cache, never the player's.

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const TEST_DIR: String = "user://cache/furniture_test"
const TEST_FILE: String = "user://cache/furniture_test/furniture_choices.json"
const TEST_MATERIALS: String = "user://cache/furniture_test/object_materials.json"

var _failures: Array[String] = []
var _saved_files: Array[String] = []
var _places: FurniturePlaces


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting furniture place tests.")
	_saved_files = [SaveManager._furniture_file, SaveManager._object_materials_file]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	_remove_test_files()
	SaveManager._furniture_file = TEST_FILE
	SaveManager._object_materials_file = TEST_MATERIALS
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()

	_check_rules()
	var house: Node3D = HOUSE_SCENE.instantiate() as Node3D
	get_tree().root.add_child(house)
	await get_tree().process_frame
	await get_tree().process_frame
	_places = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	_check(_places != null, "The villa must build a FurniturePlaces node.")
	if _places != null:
		_check_places()
		await _check_swap()
		await _check_saving()
		_check_store_safety()
		await _check_outdoor()
		await _check_study()
		_check_kids_rooms()
	house.queue_free()
	await get_tree().process_frame
	_finish()


func _check_rules() -> void:
	_check(FurniturePlaces.ensure_rules_loaded(), "The furniture rules must load.")
	var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/architecture/villa_layout.json"))
	var ids: Array = []
	for item: Variant in layout["furniture"]:
		ids.append(str((item as Dictionary)["id"]))
	for place_id: String in FurniturePlaces.layout_place_ids():
		_check(place_id in ids, "Rule place '%s' must exist in the villa layout." % place_id)
		var kind: String = str(FurniturePlaces.layout_place_rule(place_id).get("kind", ""))
		_check(not FurniturePlaces.kind_rule(kind).is_empty(), "Place '%s' has an unknown kind '%s'." % [place_id, kind])
	# Every piece of the layout can be changed now (the kitchen, fridge, island,
	# shower, runners, kids' shelves and ball were fixed before 5 Dec 2026).
	for item_id: Variant in ids:
		_check(not FurniturePlaces.layout_place_rule(str(item_id)).is_empty(), "'%s' should be a place." % item_id)
	for kind: String in ["kitchen_run", "kitchen_island", "shower", "basin", "low_shelf", "ball", "runner", "bath_mat", "ceiling_lamp", "wall_art", "garden_tree", "record_cabinet", "speaker", "fridge", "wall_shelf", "tv_screen", "parasol", "outdoor_rug", "dog_house", "bbq", "garden_table"]:
		_check(FurniturePlaces.models_of_kind(kind).size() >= 2, "Kind '%s' should offer models (%d)." % [kind, FurniturePlaces.models_of_kind(kind).size()])
	_check(FurniturePlaces.models_of_kind("tv_screen") == ["television_01", "television_03"], "Only wall TVs should hang on the wall.")
	var sofas: Array[String] = FurniturePlaces.models_of_kind("sofa")
	_check(sofas.size() >= 30, "Sofas should offer the whole library (have %d)." % sofas.size())
	_check(not sofas.is_empty() and FurniturePlaces.style_of(sofas[0]) == "core", "The house collection comes first.")
	for asset_id: String in sofas:
		var entry: Dictionary = ASSET_CATALOG.get_entry(asset_id)
		_check(str(entry.get("family", "")).begins_with("sofa"), "%s is not a sofa." % asset_id)
	_check(FurniturePlaces.models_of_kind("no_such_kind").is_empty(), "An unknown kind has no models.")


func _check_places() -> void:
	var ids: Array[String] = _places.place_ids()
	_check(ids.size() >= FurniturePlaces.layout_place_ids().size(), "Every rule place must be found in the villa (%d)." % ids.size())
	var empty: Array[String] = []
	for place_id: String in ids:
		var materials_only: bool = bool(FurniturePlaces.kind_rule(_places.place_kind(place_id)).get("materials_only", false))
		if _places.candidates(place_id).is_empty() and not materials_only:
			empty.append(place_id)
		_check(_places.place_room(place_id) != "", "Place '%s' must be in a room." % place_id)
		_check(_places.shown_choice(place_id) == _places.default_model(place_id), "Place '%s' must start with its default model." % place_id)
		if not materials_only and not _places.place_node(place_id).has_meta("original_asset") and not _places.candidates(place_id).is_empty():
			_check(_places.shown_choice(place_id) != "", "Place '%s' must show a Blender model, not the piece built in code." % place_id)
	_check(empty.is_empty(), "Places without any model that fits: %s" % ", ".join(empty))
	# The staircase is a piece of the entrance hall whose surfaces change.
	_check("staircase" in _places.places_in_room("hall"), "The stairs should be a piece of the entrance hall.")
	_check(not "stair" in (load("res://scripts/house/villa_decor.gd") as GDScript).call("room_ids"), "The staircase has no room card of its own.")
	var stair_materials: CustomizableObject = _places.materials_object("staircase")
	_check(stair_materials != null and stair_materials.slot_ids().size() >= 2, "The stairs should offer materials (got %s)." % (str(stair_materials.slot_ids()) if stair_materials != null else "none"))
	_check(_places.place_room("sofa") == "living", "The sofa is in the living room.")
	_check(_places.place_room("bed_master") == "master", "The big bed is in the main bedroom.")
	_check(_places.place_room("balcony_table") == "balcony", "The balcony table is on the balcony.")
	_check("sofa" in _places.places_in_room("living"), "The living room lists its sofa.")
	var rooms: Array = _places.rooms()
	_check(rooms.size() >= 8, "Furnish should offer most rooms (have %d)." % rooms.size())
	# Kids' rooms take single beds only.
	for asset_id: String in _places.candidates("bed_girl"):
		var bed_entry: Dictionary = ASSET_CATALOG.get_entry(asset_id)
		_check(str(bed_entry.get("family", "")) == "bed_single" or str(bed_entry.get("type", "")) == "bed_single", "%s must not go in the girl's bed place." % asset_id)


func _check_swap() -> void:
	var sofa: Node3D = _places.place_node("sofa")
	var base: Node3D = sofa.get_node_or_null("Model")
	_check(base != null and not base.visible and _places.shown_choice("sofa") != "", "The sofa starts with a library model, the old piece hidden.")
	var default_sofa: String = _places.default_model("sofa")
	var candidates: Array[String] = _places.candidates("sofa")
	var choice: String = "sofa_boho_01" if "sofa_boho_01" in candidates and default_sofa != "sofa_boho_01" else (candidates[1] if candidates[0] == default_sofa else candidates[0])
	_check(_places.preview("sofa", choice) == "", "Previewing a sofa model must work.")
	_check(not base.visible, "The original sofa must be hidden while a model is shown.")
	var object: CustomizableObject = _places.customizable_at("sofa")
	_check(object != null and object.asset_id == choice, "The chosen sofa must be a customisable object.")
	if object != null:
		_check(object.object_id == "sofa:%s" % choice, "Material choices are kept per place and model.")
		_check(not object.slot_ids().is_empty(), "The chosen sofa must have material slots.")
		var bounds: AABB = _world_bounds(object)
		var expected: Vector3 = sofa.global_position
		_check(absf(bounds.get_center().x - expected.x) < 0.1 and absf(bounds.get_center().z - expected.z) < 0.1, "The model must stand centred on its place (%s vs %s)." % [bounds.get_center(), expected])
		_check(absf(bounds.position.y - expected.y) < 0.03, "The model must stand on the floor.")
		# Back to the wall: the sofa's back faces +X, so its front faces -X.
		var front: Vector3 = object.global_transform.basis * Vector3(0, 0, 1)
		_check(front.normalized().distance_to(Vector3(-1, 0, 0)) < 0.05, "The sofa must face into the room (faces %s)." % front)
	_check(_places.preview("sofa", "bed_double_01") != "", "A bed must be refused at the sofa place.")
	_check(_places.preview("sofa", "no_such_asset") != "", "An unknown model must be refused.")
	_check(_places.preview("no_such_place", choice) != "", "An unknown place must be refused.")
	_check(_places.has_unsaved_changes(), "A preview is an unsaved change.")
	_places.discard_preview()
	_check(not base.visible and _places.shown_choice("sofa") == default_sofa and _places.customizable_at("sofa") != null, "Discarding must bring the default model back.")
	_check(not _places.has_unsaved_changes(), "Nothing is unsaved after discarding.")
	# Decor: the lamp on the study desk moves with the desk top; the bedding of
	# the girl's bed is hidden under a library bed.
	var desk: Node3D = _places.place_node("desk")
	var lamp_parts: Array = []
	for child: Node in desk.get_children():
		if str(child.get_meta("furniture_part", "")) == "decor":
			lamp_parts.append(child)
	_check(not lamp_parts.is_empty(), "The study desk must have dressing on it.")
	var desk_choice: String = "desk_03" if "desk_03" in _places.candidates("desk") else _places.candidates("desk")[0]
	_places.preview("desk", desk_choice)
	var top: float = _places._top_surface(desk).position.y
	var first: Node3D = lamp_parts[0]
	_check(absf(first.position.y - float(first.get_meta("furnish_home_y")) - (top - float(desk.get_meta("footprint").y))) < 0.01, "Desk dressing must follow the new desk top.")
	_check(first.visible, "Dressing stays visible on a desk of about the same height.")
	# A desk with a hutch: the dressing stands on its work top, below the hutch.
	_places.preview("desk", "desk_04")
	var work_top: float = _places._top_surface(desk).position.y
	_check(work_top > 0.6 and work_top < 0.85, "A hutch desk's work top should be found (%.2f m)." % work_top)
	_check(first.visible and absf(first.position.y - float(first.get_meta("furnish_home_y")) - (work_top - float(desk.get_meta("footprint").y))) < 0.01, "Dressing should stand on a hutch desk's work top.")
	var curtain: Node3D = desk.get_node_or_null("Curtain")
	_check(curtain != null and curtain.visible, "The window curtains above the desk stay.")
	_places.preview("bed_girl", _places.candidates("bed_girl")[0])
	var duvet: Node3D = _places.place_node("bed_girl").get_node_or_null("Duvet")
	_check(duvet != null and not duvet.visible, "The girl's duvet must hide under a library bed.")
	_places.discard_preview()
	_check(_places.shown_choice("desk") == _places.default_model("desk"), "The desk must return to its default model.")
	_check(duvet == null or not duvet.visible, "The duvet stays hidden under the default library bed.")
	# Rugs spread over their place.
	var rug: String = _places.candidates("rug_living")[0]
	_places.preview("rug_living", rug)
	var rug_bounds: AABB = _world_bounds(_places.customizable_at("rug_living"))
	var footprint: Vector3 = _places.place_node("rug_living").get_meta("footprint")
	_check(absf(rug_bounds.size.x - footprint.x) < 0.05 and absf(rug_bounds.size.z - footprint.z) < 0.05, "A rug must cover its place (%s vs %s)." % [rug_bounds.size, footprint])
	_places.discard_preview()
	await get_tree().process_frame


func _check_saving() -> void:
	var choice: String = _places.candidates("armchair_w")[1]
	_places.preview("armchair_w", choice)
	_places.preview("chair_d1", _places.candidates("chair_d1")[0])
	_check(_places.keep_changes() == "", "Keeping must save.")
	_check(SaveManager.get_furniture_choice("armchair_w") == choice, "The choice must be in SaveManager.")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_FILE))
	_check(int(raw.get("schema_version", 0)) == 1 and (raw["places"] as Dictionary).has("chair_d1"), "Both places must be on disk in one file.")
	_check(str(raw["places"]["armchair_w"].get("updated_at", "")) != "", "Each place records when it changed.")
	_check(not _places.has_unsaved_changes(), "Nothing is unsaved after keeping.")
	# Reloading from disk keeps the choice; another copy of the house would show it.
	SaveManager._load_furniture_choices()
	_check(SaveManager.get_furniture_choice("armchair_w") == choice, "The choice must load back from disk.")
	_check(_places.shown_choice("armchair_w") == choice, "The kept model stays on screen.")
	# Material choices on a chosen model are kept per place and model.
	var object: CustomizableObject = _places.customizable_at("armchair_w")
	var fabric_slot: String = ""
	for slot: String in object.slot_ids():
		if object.slot_category(slot) == "fabric":
			fabric_slot = slot
			break
	if fabric_slot != "":
		object.preview_material(fabric_slot, "fabric_velvet_navy")
		_check(object.keep_changes() == "", "Keeping a material on a chosen model must save.")
		_check(SaveManager.get_object_materials("armchair_w:%s" % choice).get(fabric_slot) == "fabric_velvet_navy", "The material is saved for this place and model.")
		var other: String = _places.candidates("armchair_w")[0]
		_places.preview("armchair_w", other)
		_places.preview("armchair_w", choice)
		_check(_places.customizable_at("armchair_w").shown_material(fabric_slot) == MATERIAL_LIBRARY_GET.call("fabric_velvet_navy"), "Switching back must bring the model's colours back.")
		_places.discard_preview()
	# A saved change from elsewhere (sync, another panel) updates the house.
	_check(SaveManager.set_furniture_choice("armchair_w", "") == "", "Clearing a place must save.")
	_check(_places.shown_choice("armchair_w") == _places.default_model("armchair_w"), "A cleared place shows its default model.")
	_check(not (JSON.parse_string(FileAccess.get_file_as_string(TEST_FILE))["places"] as Dictionary).has("armchair_w"), "A cleared place leaves the file.")
	# A saved model that no longer suits the place is ignored but kept.
	SaveManager.set_furniture_choice("chair_d2", "bed_double_01")
	_check(_places.shown_choice("chair_d2") == _places.default_model("chair_d2"), "A saved model that does not suit the place shows the default.")
	_check(SaveManager.get_furniture_choice("chair_d2") == "bed_double_01", "It stays in the file for a newer game.")
	SaveManager.set_furniture_choices({"chair_d1": "", "chair_d2": ""})
	await get_tree().process_frame


var MATERIAL_LIBRARY_GET: Callable = func(id: String) -> Material:
	return preload("res://scripts/customization/material_library.gd").get_material(id)


func _check_store_safety() -> void:
	_check(SaveManager.set_furniture_choice("Bad Id!", "sofa_01") != "", "A bad place id is refused.")
	_check(SaveManager.set_furniture_choice("sofa", "no_such_asset") != "", "An unknown model is refused.")
	_check(SaveManager.set_furniture_choices({"sofa": 5}) != "", "A non-text model is refused.")
	# Damaged primary with a good backup: loads the backup, read-only.
	SaveManager.set_furniture_choice("sofa", "sofa_01")
	SaveManager.set_furniture_choice("sofa", "sofa_02")
	var file: FileAccess = FileAccess.open(TEST_FILE, FileAccess.WRITE)
	file.store_string("{ not json")
	file.close()
	SaveManager._load_furniture_choices()
	_check(SaveManager.get_furniture_choice("sofa") == "sofa_01", "A damaged file falls back to its backup copy.")
	_check(SaveManager.set_furniture_choice("sofa", "sofa_03") != "", "The store is read-only after a damaged file.")
	_check(FileAccess.get_file_as_string(TEST_FILE) == "{ not json", "The damaged file is never overwritten.")
	# Damaged file and no backup: everything original, still untouched.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FILE + ".bak"))
	SaveManager._load_furniture_choices()
	_check(SaveManager.get_all_furniture_choices().is_empty(), "A damaged file without a copy means original furniture.")
	_check(FileAccess.get_file_as_string(TEST_FILE) == "{ not json", "The damaged file is left alone.")
	_remove_test_files()
	SaveManager._load_furniture_choices()
	_check(SaveManager.set_furniture_choice("sofa", "") == "", "A fresh store is writable again.")


func _check_outdoor() -> void:
	_places.collect_places()
	for place_id: String in ["pool_lounger_1", "pool_lounger_2", "lounge_sofa_west", "lounge_sofa_north", "lounge_armchair_1", "lounge_armchair_2", "lounge_fire_table", "dog_house", "barbecue", "pergola_table"]:
		_check(_places.has_place(place_id), "Outdoor place '%s' must exist." % place_id)
		_check(_places.place_room(place_id) == "garden", "'%s' belongs to the garden." % place_id)
		_check(not _places.candidates(place_id).is_empty(), "'%s' needs library models that fit." % place_id)
	# Christmas: library models are the original pieces; the others can stand in.
	for entry: Array in [["christmas_tree", "living", 3], ["christmas_gifts", "living", 2], ["snowman", "garden", 2], ["front_wreath", "garden", 1]]:
		var christmas_id: String = str(entry[0])
		_check(_places.has_place(christmas_id), "The Christmas place '%s' must exist." % christmas_id)
		_check(_places.place_room(christmas_id) == str(entry[1]), "'%s' belongs to the %s." % [entry[0], entry[1]])
		_check(_places.candidates(christmas_id).size() >= int(entry[2]), "'%s' should offer at least %d other models (%d)." % [christmas_id, entry[2], _places.candidates(christmas_id).size()])
	_check(not "christmas_tree_02" in _places.candidates("christmas_tree"), "The tabletop fir is not a living-room tree.")
	_check(not _places.has_place("garden_santa"), "The waving Santa was taken off the front lawn.")
	var chimney: Node3D = get_tree().root.find_child("ChimneySanta", true, false) as Node3D
	_check(chimney != null, "Santa should be stuck in a chimney on the roof.")
	if chimney != null:
		# On the front slope: above the eave (5.7 m), below the ridge (7.95 m).
		_check(chimney.global_position.y > 5.8 and chimney.global_position.y < 7.9, "The chimney should stand on the roof (y %.2f)." % chimney.global_position.y)
	var wreath: Node3D = _places.place_node("front_wreath")
	if wreath != null:
		var door: HouseDoor = wreath.get_parent() as HouseDoor
		_check(door != null and door.door_id == "0|0.00,12.50|7.000", "The wreath should hang on the front door and swing with it.")
		_check(wreath.global_position.z > 12.45, "The wreath should be on the outside of the door (z %.2f)." % wreath.global_position.z)
	var lounger: Node3D = _places.place_node("pool_lounger_1")
	if lounger == null:
		return
	var frame: StaticBody3D = lounger.find_child("Lounger", false, false) as StaticBody3D
	_check(frame != null, "The original lounger moved under its place.")
	_check(frame != null and not frame.visible, "The lounger built in code stays hidden under its default model.")
	var model: String = _places.candidates("pool_lounger_1")[0]
	_places.preview("pool_lounger_1", model)
	_check(frame != null and not frame.visible, "The original lounger hides under a library model.")
	_check(frame != null and frame.get_child_count() > 0 and frame.process_mode != Node.PROCESS_MODE_DISABLED, "Its collision stays in place.")
	var bounds: AABB = _world_bounds(_places.customizable_at("pool_lounger_1"))
	_check(bounds.size.x > bounds.size.z, "A library lounger lies along the deck like the original (%s)." % bounds.size)
	_places.discard_preview()
	_check(not frame.visible and _places.shown_choice("pool_lounger_1") == _places.default_model("pool_lounger_1"), "The default lounger comes back.")
	await get_tree().process_frame
	# The pergola's own table has built-in benches; another table gets chairs.
	var pergola: Node3D = _places.place_node("pergola_table")
	var seats: Array[Node] = pergola.find_children("ExtraSeat_*", "", false, false) if pergola != null else []
	_check(seats.size() == 4, "The pergola table should carry four extra chairs (%d)." % seats.size())
	_check(seats.filter(func(seat: Node) -> bool: return (seat as Node3D).visible).size() >= 2, "The default table has chairs around it.")
	_places.preview("pergola_table", "garden_table_02")
	var shown: int = seats.filter(func(seat: Node) -> bool: return (seat as Node3D).visible).size()
	_check(shown >= 2, "A chosen table should get chairs around it (%d shown)." % shown)
	_places.discard_preview()
	_check(seats.filter(func(seat: Node) -> bool: return (seat as Node3D).visible).size() >= 2, "The default table keeps its chairs.")
	await get_tree().process_frame


## Desks turn their back to the wall; a smaller desk keeps its dressing and
## the loose things on it (photo camera, letter paper) on its top; the letters
## have their own desk.
func _check_study() -> void:
	_check(_places.has_place("desk_letters") and _places.place_room("desk_letters") == "study", "The study should have a letters desk.")
	var candidates: Array[String] = _places.candidates("desk")
	_check(not candidates.is_empty(), "The study desk should offer library desks.")
	if candidates.is_empty():
		return
	_check(_places.facing_for("desk", candidates[0]).z > 0.5, "The study desk's back should face the south wall (%s)." % str(_places.facing_for("desk", candidates[0])))
	var camera: Node3D = get_tree().root.find_child("StudyCamera", true, false) as Node3D
	var paper: Node3D = get_tree().root.find_child("LetterMailbox", true, false) as Node3D
	_check(camera != null and _places.rider_place(camera) == "desk", "The study camera should ride on the desk (%s)." % (_places.rider_place(camera) if camera != null else "none"))
	_check(paper != null and _places.rider_place(paper) == "desk_letters", "The letter paper should stand on the letters desk.")
	if camera == null:
		return
	var home: Vector3 = camera.global_position
	var desk: Node3D = _places.place_node("desk")
	var checked: int = 0
	for asset_id: String in candidates:
		_check(_places.preview("desk", asset_id) == "", "The desk should take %s." % asset_id)
		await get_tree().process_frame
		var top: AABB = _places._top_surface(desk)
		top.position += desk.global_position
		var feet: Vector3 = camera.global_position + Vector3(0.0, -0.09, 0.0)
		_check(absf(feet.y - top.position.y) < 0.03, "The camera should stand on %s (feet %.3f, top %.3f)." % [asset_id, feet.y, top.position.y])
		_check(feet.x >= top.position.x - 0.01 and feet.x <= top.end.x + 0.01 and feet.z >= top.position.z - 0.01 and feet.z <= top.end.z + 0.01, "The camera should stay over %s." % asset_id)
		for child: Node in desk.get_children():
			if str(child.get_meta("furniture_part", "")) != "decor" or not (child as Node3D).visible or child.has_meta("furnish_on_floor"):
				continue
			var box: AABB = _world_bounds(child)
			if child is MeshInstance3D:
				box = (child as MeshInstance3D).global_transform * (child as MeshInstance3D).get_aabb()
			if box.size == Vector3.ZERO:
				continue
			checked += 1
			var centre: Vector3 = box.get_center()
			_check(centre.x >= top.position.x - 0.02 and centre.x <= top.end.x + 0.02 and centre.z >= top.position.z - 0.02 and centre.z <= top.end.z + 0.02, "%s should stay on %s." % [child.name, asset_id])
	_check(checked > 0, "The desk's dressing should be checked.")
	_places.discard_preview()
	await get_tree().process_frame
	_check(camera.global_position.distance_to(home) < 0.001, "The camera should go back when the original desk returns.")


## The girl's and the boy's rooms get their own pieces first (and start in
## one of their styles); the rest of the house never offers them.
func _check_kids_rooms() -> void:
	for room: String in ["girl", "boy"]:
		var own: Array[String] = FurniturePlaces.kid_styles(room)
		_check(own.size() == 2, "The %s's room should have two styles of its own (%s)." % [room, str(own)])
		var kid_places: int = 0
		for place_id: String in _places.places_in_room(room):
			var choices: Array[String] = _places.candidates(place_id)
			if choices.is_empty() or not FurniturePlaces.style_of(choices[0]) in own:
				continue
			kid_places += 1
			_check(FurniturePlaces.style_of(_places.default_model(place_id)) in own, "%s should start with a %s's room piece (got %s)." % [place_id, room, _places.default_model(place_id)])
		_check(kid_places >= 10, "Most pieces of the %s's room should offer its own models first (%d do)." % [room, kid_places])
	for place_id: String in _places.places_in_room("living") + _places.places_in_room("master") + _places.places_in_room("girl"):
		for asset_id: String in _places.candidates(place_id):
			var style: String = FurniturePlaces.style_of(asset_id)
			if FurniturePlaces.is_kid_style(style) and not style in FurniturePlaces.kid_styles(_places.place_room(place_id)):
				_check(false, "%s should not offer the kids' piece %s." % [place_id, asset_id])
				return


func _world_bounds(node: Node) -> AABB:
	var result: AABB = AABB()
	var has_result: bool = false
	for child: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = child
		var box: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		result = box if not has_result else result.merge(box)
		has_result = true
	return result


func _remove_test_files() -> void:
	for path: String in [TEST_FILE, TEST_FILE + ".bak", TEST_FILE + ".tmp", TEST_MATERIALS, TEST_MATERIALS + ".bak", TEST_MATERIALS + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
		push_error(message)


func _finish() -> void:
	SaveManager._furniture_file = _saved_files[0]
	SaveManager._object_materials_file = _saved_files[1]
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	_remove_test_files()
	if _failures.is_empty():
		print("Furniture place tests passed.")
		get_tree().quit(0)
	else:
		print("Furniture place tests failed: %d" % _failures.size())
		for failure: String in _failures:
			print(" - " + failure)
		get_tree().quit(1)
