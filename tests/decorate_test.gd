extends Node
## Decorate: the finish catalogue, saving per-room choices, painting the villa,
## and the panel's preview / keep / undo. Uses its own decor file under
## user://cache, never the player's saved decoration.

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")
const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const TEST_DIR: String = "user://cache/decorate_test"
const TEST_FILE: String = "user://cache/decorate_test/decor.json"

var _failures: Array[String] = []
var _saved_decor_file: String = ""


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting decorate tests.")
	_saved_decor_file = SaveManager._decor_file
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	_remove_test_files()
	SaveManager._decor_file = TEST_FILE
	SaveManager._load_room_finishes()

	_check_catalogue()
	_check_store()
	var house: Node3D = HOUSE_SCENE.instantiate() as Node3D
	get_tree().root.add_child(house)
	await get_tree().physics_frame
	_check_villa()
	await _check_panel()
	house.queue_free()
	await get_tree().process_frame
	_finish()


func _check_catalogue() -> void:
	_check(FINISH_LIBRARY.ensure_loaded(), "The finish catalogue must load: %s" % FINISH_LIBRARY.load_error)
	_check(FINISH_LIBRARY.walls().size() >= 40, "At least 40 wall finishes (have %d)." % FINISH_LIBRARY.walls().size())
	_check(FINISH_LIBRARY.floors().size() >= 25, "At least 25 floor finishes (have %d)." % FINISH_LIBRARY.floors().size())
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FINISH_LIBRARY.FINISHES_PATH))
	var raw_count: int = (raw["walls"] as Array).size() + (raw["floors"] as Array).size()
	_check(raw_count == FINISH_LIBRARY.walls().size() + FINISH_LIBRARY.floors().size(), "Every catalogue entry must be valid (none skipped).")
	for surface: String in ["walls", "floors"]:
		var groups: Dictionary = FINISH_LIBRARY.group_names(surface)
		var list: Array[Dictionary] = FINISH_LIBRARY.walls() if surface == "walls" else FINISH_LIBRARY.floors()
		var used: Dictionary = {}
		for entry: Dictionary in list:
			var id: String = str(entry["id"])
			_check(groups.has(entry["group"]), "%s uses unknown group %s." % [id, entry["group"]])
			used[entry["group"]] = true
			var material: Material = FINISH_LIBRARY.get_material(id)
			_check(material != null, "%s must build a material." % id)
			if str(entry["kind"]) == "pattern":
				_check(material is ShaderMaterial and (material as ShaderMaterial).shader != null, "%s must use the pattern shader." % id)
			_check(FINISH_LIBRARY.get_material(id) == material, "%s must reuse one shared material." % id)
		for key: String in groups:
			_check(used.has(key), "Group %s/%s has no finishes." % [surface, key])
	_check(FINISH_LIBRARY.validate_entry({"id": "x", "name": "X", "group": "paint", "kind": "pattern", "pattern": "nope"}) != "", "Unknown patterns must be rejected.")
	_check(FINISH_LIBRARY.get_material("no_such_finish") == null, "Unknown finishes give no material.")


func _check_store() -> void:
	_check(SaveManager.get_room_finishes().is_empty(), "A missing decor file means no choices (old saves keep their look).")
	var none: Dictionary = SaveManager.get_room_finish("living")
	_check(none["wall"] == "" and none["floor"] == "", "Rooms without a choice report the original look.")
	_check(SaveManager.set_room_finish("living", "wall_paint_sage", "floor_herringbone_oak") == "", "Saving a valid choice must work.")
	_check(FileAccess.file_exists(TEST_FILE), "The choice must be written to the decor file.")
	_check(SaveManager.set_room_finish("living", "floor_oak", "") != "", "A floor finish must not be accepted for walls.")
	_check(SaveManager.set_room_finish("living", "", "wall_paint_sage") != "", "A wall finish must not be accepted for floors.")
	_check(SaveManager.set_room_finish("Living Room!", "wall_paint_sage", "") != "", "Bad room names must be refused.")
	_check(SaveManager.set_room_finish("kitchen", "wall_nothing", "") != "", "Unknown finishes must be refused.")
	SaveManager._load_room_finishes()
	var kept: Dictionary = SaveManager.get_room_finish("living")
	_check(kept["wall"] == "wall_paint_sage" and kept["floor"] == "floor_herringbone_oak", "The choice must survive a reload.")
	_check(SaveManager.set_room_finish("kitchen", "", "floor_terrazzo") == "", "A floor-only choice must save.")
	_check(SaveManager.set_room_finish("kitchen", "", "") == "", "Clearing a room must work.")
	_check(not SaveManager.get_room_finishes().has("kitchen"), "A cleared room is forgotten.")
	# A damaged file must not be overwritten; the previous copy is used read-only.
	var file: FileAccess = FileAccess.open(TEST_FILE, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	SaveManager._load_room_finishes()
	_check(SaveManager.get_room_finish("living")["wall"] == "wall_paint_sage", "A damaged decor file must fall back to its backup copy.")
	_check(SaveManager.set_room_finish("living", "", "") != "", "A damaged decor file must stay read-only.")
	_check(FileAccess.get_file_as_string(TEST_FILE) == "{ broken", "The damaged file must be left untouched.")
	_remove_test_files()
	SaveManager._load_room_finishes()
	_check(SaveManager.get_room_finishes().is_empty(), "Removing the test file resets the test store.")


func _check_villa() -> void:
	var villa: Node = get_tree().get_first_node_in_group("villa_ground_floor")
	_check(villa != null, "The villa must join the villa_ground_floor group.")
	var original: Material = HOUSE_MATERIALS.get_material("paint_living")
	var living_paint: Array[MeshInstance3D] = _paint_nodes("living")
	_check(not living_paint.is_empty(), "The living room must have wall paint layers with a room_id.")
	for node: MeshInstance3D in living_paint:
		_check(node.material_override == original, "Without a saved choice the living room keeps its original paint.")
		break
	for room_id: String in VILLA_DECOR.room_ids():
		_check(not _paint_nodes(room_id).is_empty(), "Room %s has no wall paint layers to decorate." % room_id)
		_check(_floor_meshes(room_id).size() > 0, "Room %s has no floor to decorate." % room_id)
	var changed: int = VILLA_DECOR.apply_room(get_tree(), "study", "wall_wainscot_navy", "floor_checker_bw")
	_check(changed == _paint_nodes("study").size() + _floor_meshes("study").size(), "apply_room must change every study wall and floor surface.")
	_check(_paint_nodes("study")[0].material_override == FINISH_LIBRARY.get_material("wall_wainscot_navy"), "The study walls must show the chosen finish.")
	_check(_floor_meshes("study")[0].material_override == FINISH_LIBRARY.get_material("floor_checker_bw"), "The study floor must show the chosen finish.")
	_check(_paint_nodes("living")[0].material_override == original, "Decorating one room must not touch another.")
	VILLA_DECOR.apply_room(get_tree(), "study", "wall_unknown", "")
	_check(_paint_nodes("study")[0].material_override == HOUSE_MATERIALS.get_material("paint_study"), "Unknown or empty ids fall back to the original look.")
	_check(_floor_meshes("study")[0].material_override == HOUSE_MATERIALS.get_material("wood_floor"), "The study floor falls back to the original wood.")
	_check(_floor_meshes("ensuite")[0].material_override == HOUSE_MATERIALS.get_material("bath_floor"), "The en-suite keeps its tiled floor by default.")
	# Saving through SaveManager repaints the villa through the signal.
	SaveManager.set_room_finish("master", "wall_damask", "floor_carpet_navy")
	_check(_paint_nodes("master")[0].material_override == FINISH_LIBRARY.get_material("wall_damask"), "A saved choice must repaint the villa at once.")
	_check(_floor_meshes("master")[0].material_override == FINISH_LIBRARY.get_material("floor_carpet_navy"), "A saved floor choice must show at once.")
	SaveManager.set_room_finish("master", "", "")
	_check(_paint_nodes("master")[0].material_override == HOUSE_MATERIALS.get_material("paint_master"), "Clearing a choice brings the original back.")
	var layout: Dictionary = villa.get("layout_data") if villa != null else {}
	var living_room: Dictionary = (layout["rooms"]["0"] as Array).filter(func(r: Dictionary) -> bool: return r["id"] == "living")[0]
	var inside: Vector3 = Vector3((float(living_room["x0"]) + float(living_room["x1"])) / 2.0, 0.9, (float(living_room["y0"]) + float(living_room["y1"])) / 2.0)
	_check(VILLA_DECOR.room_at(layout, inside) == "living", "room_at must find the living room.")
	_check(VILLA_DECOR.room_at(layout, Vector3(-500, 0, -500)) == "", "room_at outside the house gives no room.")


func _check_panel() -> void:
	var panel: DecoratePanel = DecoratePanel.new()
	get_tree().root.add_child(panel)
	await get_tree().process_frame
	panel.open_panel("kitchen")
	_check(panel.is_open and panel.room_id == "kitchen", "The panel must open on the requested room.")
	_check(panel.get_node_or_null("MarginContainer") != null or panel.get_child_count() > 0, "The panel must build its interface.")
	panel.set_surface("walls")
	panel.preview_finish("wall_paint_mustard")
	_check(_paint_nodes("kitchen")[0].material_override == FINISH_LIBRARY.get_material("wall_paint_mustard"), "Preview must show at once.")
	_check(panel.has_unsaved_changes(), "A preview is not kept yet.")
	_check(SaveManager.get_room_finish("kitchen")["wall"] == "", "A preview must not be saved.")
	panel.close_panel()
	_check(_paint_nodes("kitchen")[0].material_override == HOUSE_MATERIALS.get_material("paint_kitchen"), "Closing without keeping must undo the preview.")
	panel.open_panel("girl")
	panel.set_surface("floors")
	panel.preview_finish("floor_carpet_blush")
	panel.set_room("boy")
	panel.set_surface("walls")
	panel.preview_finish("wall_stripe_sage")
	_check(panel.keep_changes() == "", "Keep must save every previewed room.")
	_check(SaveManager.get_room_finish("girl")["floor"] == "floor_carpet_blush", "The girl's room floor must be kept.")
	_check(SaveManager.get_room_finish("boy")["wall"] == "wall_stripe_sage", "The boy's room walls must be kept.")
	_check(not panel.has_unsaved_changes(), "Nothing is pending after Keep.")
	panel.preview_finish("wall_paint_navy")
	panel.undo_changes()
	_check(_paint_nodes("boy")[0].material_override == FINISH_LIBRARY.get_material("wall_stripe_sage"), "Undo must go back to the kept look.")
	panel.preview_finish("")
	_check(_paint_nodes("boy")[0].material_override == HOUSE_MATERIALS.get_material("paint_boy"), "The Original swatch must show the original look.")
	panel.close_panel()
	_check(not panel.is_open, "The panel must close.")
	var swatches: int = 0
	panel.open_panel("living")
	for child: Node in panel.find_children("Swatch_*", "Button", true, false):
		swatches += 1
	_check(swatches == FINISH_LIBRARY.walls().size() + 1, "The walls tab must list every wall finish plus Original (have %d)." % swatches)
	panel.close_panel()
	panel.queue_free()
	SaveManager.set_room_finish("girl", "", "")
	SaveManager.set_room_finish("boy", "", "")


func _paint_nodes(room_id: String) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	for node: Node in get_tree().get_nodes_in_group("villa_room_paint"):
		if node is MeshInstance3D and str(node.get_meta("room_id", "")) == room_id:
			result.append(node as MeshInstance3D)
	return result


func _floor_meshes(room_id: String) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	for node: Node in get_tree().get_nodes_in_group("villa_floors"):
		if str(node.get_meta("room_id", "")) == room_id:
			var mesh: MeshInstance3D = node.get_node_or_null("MeshInstance3D") as MeshInstance3D
			if mesh != null:
				result.append(mesh)
	return result


func _remove_test_files() -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		var path: String = ProjectSettings.globalize_path(TEST_FILE + suffix)
		if FileAccess.file_exists(TEST_FILE + suffix):
			DirAccess.remove_absolute(path)


func _finish() -> void:
	_remove_test_files()
	SaveManager._decor_file = _saved_decor_file
	SaveManager._load_room_finishes()
	if _failures.is_empty():
		print("Decorate tests passed.")
		get_tree().quit(0)
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Decorate tests FAILED: %d" % _failures.size())
		get_tree().quit(1)


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
