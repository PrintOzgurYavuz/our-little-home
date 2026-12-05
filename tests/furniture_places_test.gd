extends Node
## Furnish: the place rules, swapping a villa piece for a library model and
## back, decor following the new piece, saving and loading the choices,
## damaged-file safety, per-place material choices and the Furnish panel.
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
		await _check_panel()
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
	for locked: String in ["fridge", "counter_east", "island", "shower_base"]:
		_check(FurniturePlaces.layout_place_rule(locked).is_empty(), "'%s' must stay out of Furnish." % locked)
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
		if _places.candidates(place_id).is_empty():
			empty.append(place_id)
		_check(_places.place_room(place_id) != "", "Place '%s' must be in a room." % place_id)
		_check(_places.shown_choice(place_id) == "", "Place '%s' must start with its original piece." % place_id)
	_check(empty.is_empty(), "Places without any model that fits: %s" % ", ".join(empty))
	_check(_places.place_room("sofa") == "living", "The sofa is in the living room.")
	_check(_places.place_room("bed_master") == "master", "The big bed is in the main bedroom.")
	_check(_places.place_room("balcony_table") == "balcony", "The balcony table is on the balcony.")
	_check("sofa" in _places.places_in_room("living"), "The living room lists its sofa.")
	var rooms: Array = _places.rooms()
	_check(rooms.size() >= 8, "Furnish should offer most rooms (have %d)." % rooms.size())
	# Kids' rooms take single beds only.
	for asset_id: String in _places.candidates("bed_girl"):
		_check(str(ASSET_CATALOG.get_entry(asset_id).get("family", "")) == "bed_single", "%s must not go in the girl's bed place." % asset_id)


func _check_swap() -> void:
	var sofa: Node3D = _places.place_node("sofa")
	var base: Node3D = sofa.get_node_or_null("Model")
	_check(base != null and base.visible, "The sofa starts with its KayKit model.")
	var candidates: Array[String] = _places.candidates("sofa")
	var choice: String = "sofa_boho_01" if "sofa_boho_01" in candidates else candidates[0]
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
	_check(base.visible and _places.customizable_at("sofa") == null, "Discarding must bring the original back.")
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
	var top: float = _world_bounds(_places.customizable_at("desk")).end.y - desk.global_position.y
	var first: Node3D = lamp_parts[0]
	_check(absf(first.position.y - float(first.get_meta("furnish_home_y")) - (top - float(desk.get_meta("footprint").y))) < 0.01, "Desk dressing must follow the new desk top.")
	_check(first.visible, "Dressing stays visible on a desk of about the same height.")
	_places.preview("desk", "desk_04")
	_check(not first.visible, "Dressing hides on a desk with a tall hutch (no free top).")
	var curtain: Node3D = desk.get_node_or_null("Curtain")
	_check(curtain != null and curtain.visible, "The window curtains above the desk stay.")
	_places.preview("bed_girl", _places.candidates("bed_girl")[0])
	var duvet: Node3D = _places.place_node("bed_girl").get_node_or_null("Duvet")
	_check(duvet != null and not duvet.visible, "The girl's duvet must hide under a library bed.")
	_places.discard_preview()
	_check(absf(first.position.y - float(first.get_meta("furnish_home_y"))) < 0.001, "Desk dressing must return with the original desk.")
	_check(duvet == null or duvet.visible, "The duvet must return with the original bed.")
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
	_check(_places.shown_choice("armchair_w") == "", "A cleared place shows its original piece.")
	_check(not (JSON.parse_string(FileAccess.get_file_as_string(TEST_FILE))["places"] as Dictionary).has("armchair_w"), "A cleared place leaves the file.")
	# A saved model that no longer suits the place is ignored but kept.
	SaveManager.set_furniture_choice("chair_d2", "bed_double_01")
	_check(_places.shown_choice("chair_d2") == "", "A saved model that does not suit the place shows the original.")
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
	for place_id: String in ["pool_lounger_1", "pool_lounger_2", "lounge_sofa_west", "lounge_sofa_north", "lounge_armchair_1", "lounge_armchair_2", "lounge_fire_table"]:
		_check(_places.has_place(place_id), "Outdoor place '%s' must exist." % place_id)
		_check(_places.place_room(place_id) == "garden", "'%s' belongs to the garden." % place_id)
		_check(not _places.candidates(place_id).is_empty(), "'%s' needs library models that fit." % place_id)
	var lounger: Node3D = _places.place_node("pool_lounger_1")
	if lounger == null:
		return
	var frame: StaticBody3D = lounger.find_child("Lounger", false, false) as StaticBody3D
	_check(frame != null, "The original lounger moved under its place.")
	var model: String = _places.candidates("pool_lounger_1")[0]
	_places.preview("pool_lounger_1", model)
	_check(frame != null and not frame.visible, "The original lounger hides under a library model.")
	_check(frame != null and frame.get_child_count() > 0 and frame.process_mode != Node.PROCESS_MODE_DISABLED, "Its collision stays in place.")
	var bounds: AABB = _world_bounds(_places.customizable_at("pool_lounger_1"))
	_check(bounds.size.x > bounds.size.z, "A library lounger lies along the deck like the original (%s)." % bounds.size)
	_places.discard_preview()
	_check(frame.visible, "The original lounger comes back.")
	await get_tree().process_frame


func _check_panel() -> void:
	var panel: FurnishPanel = FurnishPanel.new()
	get_tree().root.add_child(panel)
	await get_tree().process_frame
	panel.open_panel("living")
	_check(panel.is_open and panel.room_id == "living", "Furnish must open on the living room.")
	var room_menu: OptionButton = panel.find_child("RoomSelect", true, false)
	_check(room_menu != null and room_menu.item_count == _places.rooms().size(), "The room menu lists every room with places.")
	panel.set_place("sofa")
	var grid: GridContainer = panel.find_child("ModelGrid", true, false)
	_check(grid.get_child_count() == _places.candidates("sofa").size() + 1, "The grid shows Original plus every suitable sofa.")
	var materials_button: Button = panel._materials_button
	_check(materials_button.disabled, "Materials need a library piece first.")
	var choice: String = _places.candidates("sofa")[2]
	_check(panel.preview_model(choice) == "", "Clicking a model previews it.")
	_check(_places.shown_choice("sofa") == choice, "The house shows the clicked model.")
	_check(materials_button.disabled, "Materials wait until the look is kept.")
	_check(panel.preview_model("bed_double_01") != "", "A bed is refused at the sofa.")
	# Style filter keeps one style.
	var styles: OptionButton = panel.find_child("StyleSelect", true, false)
	styles.select(2)
	styles.item_selected.emit(2)
	var style: String = str(styles.get_item_metadata(2))
	for child: Node in grid.get_children():
		var asset_id: String = str(child.get_meta("asset_id", ""))
		_check(asset_id == "" or FurniturePlaces.style_of(asset_id) == style, "The style filter must show only %s pieces." % style)
	# Close drops the preview.
	panel.close_panel()
	_check(_places.shown_choice("sofa") == "", "Closing without keeping brings the original back.")
	# Keep saves; materials then open for the kept piece and Furnish comes back.
	AppManager.is_paused = true
	panel.open_panel("", "sofa")
	_check(panel.place_id == "sofa", "Furnish can open on a place.")
	panel.preview_model(choice)
	_check(panel.keep_changes() == "", "Keep saves the sofa.")
	_check(SaveManager.get_furniture_choice("sofa") == choice, "The kept sofa is saved.")
	_check(not materials_button.disabled, "Materials open for a kept library piece.")
	var material_panel: MaterialPanel = MaterialPanel.new()
	get_tree().root.add_child(material_panel)
	UIManager.register_material_panel(material_panel)
	panel.open_materials()
	_check(material_panel.is_open and material_panel.target == _places.customizable_at("sofa"), "Change materials opens the material panel on the sofa.")
	_check(not panel.is_open, "Furnish steps aside for the material panel.")
	material_panel.close_panel()
	_check(panel.is_open and panel.place_id == "sofa", "Furnish comes back after the material panel.")
	# Whole room in one style, then undo.
	var changed: int = panel.preview_room_style("scandinavian")
	_check(changed >= 5, "A whole-room style should change most living-room pieces (%d)." % changed)
	_check(FurniturePlaces.style_of(_places.current_choice("armchair_w")) == "scandinavian", "The armchair follows the room style.")
	var first_round: String = _places.current_choice("armchair_w")
	panel.preview_room_style("scandinavian")
	var second_round: String = _places.current_choice("armchair_w")
	_check(second_round != first_round and FurniturePlaces.style_of(second_round) == "scandinavian", "Trying the style again shows its next variant.")
	panel.undo_changes()
	_check(_places.shown_choice("sofa") == choice and _places.shown_choice("armchair_w") == "", "Undo goes back to the kept look.")
	panel.close_panel()
	AppManager.is_paused = false
	UIManager.unregister_material_panel(material_panel)
	material_panel.queue_free()
	panel.queue_free()
	SaveManager.set_furniture_choice("sofa", "")
	await get_tree().process_frame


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
