extends Node
## Object material customisation: the material library, slot discovery on
## imported Blender models, surface compatibility, per-instance independence,
## shared material resources, saving and loading, damaged-file safety and the
## material panel. Uses its own save file under user://cache, never the
## player's object_materials.json.

const MATERIAL_LIBRARY = preload("res://scripts/customization/material_library.gd")
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const TEST_DIR: String = "user://cache/material_test"
const TEST_FILE: String = "user://cache/material_test/object_materials.json"

var _failures: Array[String] = []
var _saved_file: String = ""


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting material customisation tests.")
	_saved_file = SaveManager._object_materials_file
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	_remove_test_files()
	SaveManager._object_materials_file = TEST_FILE
	SaveManager._load_object_materials()

	_check_library()
	_check_slot_rules()
	await _check_objects()
	await _check_persistence()
	_check_store_validation()
	_check_damaged_files()
	await _check_panel()
	_finish()


func _check_library() -> void:
	_check(MATERIAL_LIBRARY.ensure_loaded(), "The material library must load: %s" % MATERIAL_LIBRARY.load_error)
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MATERIAL_LIBRARY.LIBRARY_PATH))
	_check((raw["materials"] as Array).size() == MATERIAL_LIBRARY.all_materials().size(), "Every library entry must be valid (none skipped).")
	_check(MATERIAL_LIBRARY.all_materials().size() >= 90, "At least 90 materials (have %d)." % MATERIAL_LIBRARY.all_materials().size())
	for category: String in ["wood", "fabric", "leather", "metal", "stone", "ceramic", "glass", "plastic", "concrete", "decorative"]:
		_check(category in MATERIAL_LIBRARY.category_ids(), "Category %s must exist." % category)
		_check(MATERIAL_LIBRARY.materials_in(category).size() >= 3, "Category %s needs at least three materials." % category)
		var compatible: Array[String] = MATERIAL_LIBRARY.compatible_categories(category)
		_check(not compatible.is_empty() and compatible[0] == category, "A %s slot must accept %s first." % [category, category])
	for entry: Dictionary in MATERIAL_LIBRARY.all_materials():
		var id: String = str(entry["id"])
		var material: Material = MATERIAL_LIBRARY.get_material(id)
		_check(material is StandardMaterial3D, "%s must build a material." % id)
		_check(MATERIAL_LIBRARY.get_material(id) == material, "%s must reuse one shared material." % id)
	var glass: StandardMaterial3D = MATERIAL_LIBRARY.get_material("glass_clear") as StandardMaterial3D
	_check(glass != null and glass.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED, "Clear glass must be see-through.")
	_check(MATERIAL_LIBRARY.get_material("no_such_material") == null, "An unknown id must give no material.")


func _check_slot_rules() -> void:
	# Every material used by the imported library has a rule.
	var rules: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(MATERIAL_LIBRARY.LIBRARY_PATH)) as Dictionary)["source_materials"]
	var catalogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ASSET_CATALOG.CATALOG_PATH))
	var missing: Array[String] = []
	for asset: Variant in catalogue["assets"]:
		for name: Variant in (asset as Dictionary).get("materials", []):
			if not rules.has(name) and not str(name) in missing:
				missing.append(str(name))
	_check(missing.is_empty(), "Imported materials without a slot rule: %s" % ", ".join(missing))
	_check(MATERIAL_LIBRARY.slot_category_for("lamp_glow") == "", "Light bulbs must stay locked.")
	_check(MATERIAL_LIBRARY.slot_category_for("leaf", "plant_01") == "", "Leaves must stay locked.")
	_check(MATERIAL_LIBRARY.slot_category_for("oak") == "wood", "Oak is a wood slot.")
	_check(MATERIAL_LIBRARY.slot_category_for("cream", ASSET_CATALOG.kind_hint("sofa_01")) == "fabric", "Cream on a sofa is upholstery.")
	_check(MATERIAL_LIBRARY.slot_category_for("cream", ASSET_CATALOG.kind_hint("sideboard_01")) == "painted", "Cream on a sideboard is paint.")
	_check(MATERIAL_LIBRARY.is_compatible("fabric", "leather_tan"), "A fabric slot may take leather.")
	_check(not MATERIAL_LIBRARY.is_compatible("wood", "fabric_velvet_navy"), "A wood slot must refuse velvet.")
	_check(not MATERIAL_LIBRARY.is_compatible("glass", "wood_oak"), "A glass slot must refuse wood.")
	_check(CustomizableObject.slot_id_for("linen.001") == "linen", "Blender suffixes must be removed from slot ids.")


func _fail_missing_shade() -> void:
	_check(false, "table_lamp_01 should have a lampshade slot.")


func _check_objects() -> void:
	var sofa_a: CustomizableObject = CustomizableObject.from_asset("test:sofa_a", "sofa_01")
	var sofa_b: CustomizableObject = CustomizableObject.from_asset("test:sofa_b", "sofa_01")
	var lamp: CustomizableObject = CustomizableObject.from_asset("test:lamp", "table_lamp_01")
	_check(sofa_a != null and sofa_b != null and lamp != null, "Library assets must become customisable objects.")
	if sofa_a == null or sofa_b == null or lamp == null:
		return
	for object: CustomizableObject in [sofa_a, sofa_b, lamp]:
		add_child(object)
	await get_tree().process_frame

	_check(sofa_a.slot_ids() == ["wood_mid", "linen", "pink_fabric", "ochre"], "The sofa must have its four material slots (has %s)." % str(sofa_a.slot_ids()))
	_check(sofa_a.slot_category("wood_mid") == "wood" and sofa_a.slot_category("linen") == "fabric", "Sofa slots must have the right categories.")
	_check(sofa_a.slot_category("ochre") == "fabric", "An 'auto' colour on a sofa must be fabric.")
	_check(not lamp.has_slot("lamp_glow"), "The glowing bulb must not be a slot.")
	# Lamp shades can change and keep glowing.
	if lamp.has_slot("lampshade"):
		_check(lamp.slot_category("lampshade") == "shade", "A lamp shade is a shade slot.")
		_check(lamp.can_use("lampshade", "fabric_velvet_navy") and not lamp.can_use("lampshade", "metal_brass"), "A shade takes fabric, not metal.")
		_check(lamp.preview_material("lampshade", "fabric_velvet_navy") == "", "A shade can preview fabric.")
		var shade: StandardMaterial3D = lamp.shown_material("lampshade") as StandardMaterial3D
		var navy: StandardMaterial3D = MATERIAL_LIBRARY.get_material("fabric_velvet_navy") as StandardMaterial3D
		_check(shade != null and shade.emission_enabled and shade.albedo_color == navy.albedo_color, "The new shade must keep glowing in its new colour.")
		_check(not navy.emission_enabled, "The shared fabric itself must not start glowing.")
		lamp.discard_preview()
	else:
		_fail_missing_shade()
	_check(lamp.has_slot("brass") and lamp.slot_category("brass") == "metal", "The lamp's brass must be a metal slot.")
	_check(sofa_a.get_node_or_null("CustomizeTarget") is CustomizeTarget, "The object must add an aimable target.")
	var target: CustomizeTarget = sofa_a.get_node_or_null("CustomizeTarget") as CustomizeTarget
	if target != null:
		_check(target.collision_layer & 3 != 0, "The target must be on the interaction ray's layers.")

	var original_linen: Material = sofa_a.shown_material("linen")
	var navy: Material = MATERIAL_LIBRARY.get_material("fabric_velvet_navy")
	_check(sofa_a.preview_material("linen", "fabric_velvet_navy") == "", "Velvet must fit the linen slot.")
	_check(sofa_a.shown_material("linen") == navy, "Assignment must show the library material.")
	_check(sofa_b.shown_material("linen") == original_linen, "Changing one sofa must not change the other.")
	_check(_mesh_source(sofa_a, "linen") == original_linen, "The imported mesh's own material must stay untouched.")
	_check(sofa_a.shown_material("pink_fabric") != navy, "Other slots of the same object must not change.")
	_check(sofa_a.preview_material("wood_mid", "fabric_velvet_navy") != "", "A wood slot must refuse velvet.")
	_check(sofa_a.shown_material("wood_mid") != navy, "A refused material must not be shown.")
	_check(sofa_a.preview_material("no_slot", "wood_oak") != "", "An unknown slot must be refused.")
	_check(sofa_b.preview_material("linen", "fabric_velvet_navy") == "", "The second sofa may take the same material.")
	_check(sofa_a.shown_material("linen") == sofa_b.shown_material("linen"), "Two objects with one material must share one resource.")
	_check(sofa_a.has_unsaved_changes(), "A preview is not saved yet.")
	_check(SaveManager.get_object_materials("test:sofa_a").is_empty(), "A preview must not be saved.")
	sofa_a.discard_preview()
	sofa_b.discard_preview()
	_check(sofa_a.shown_material("linen") == original_linen, "Discarding must bring the original back.")
	for object: CustomizableObject in [sofa_a, sofa_b, lamp]:
		object.queue_free()
	await get_tree().process_frame


func _check_persistence() -> void:
	var memory_file: String = SaveManager._memory_file
	var rooms_before: Dictionary = SaveManager.get_room_finishes()
	var sofa: CustomizableObject = CustomizableObject.from_asset("test:sofa_a", "sofa_01")
	add_child(sofa)
	await get_tree().process_frame
	sofa.preview_material("linen", "leather_cognac")
	sofa.preview_material("wood_mid", "wood_walnut")
	_check(sofa.keep_changes() == "", "Keep must save the object's materials.")
	var saved: Dictionary = SaveManager.get_object_materials("test:sofa_a")
	_check(saved == {"linen": "leather_cognac", "wood_mid": "wood_walnut"}, "The saved slots must match (have %s)." % str(saved))
	_check(FileAccess.file_exists(TEST_FILE), "The object material file must be written.")
	var document: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_FILE))
	_check(document is Dictionary and int((document as Dictionary).get("schema_version", 0)) == 1, "The file must carry schema_version 1.")
	if document is Dictionary:
		var entry: Dictionary = (document as Dictionary)["objects"].get("test:sofa_a", {})
		_check(str(entry.get("asset_id", "")) == "sofa_01", "The file must record the asset id.")
		_check(str(entry.get("updated_at", "")) != "", "The file must record when the object changed (for future sync).")
	_check(SaveManager._memory_file == memory_file, "Saving materials must not move the memory store.")
	_check(SaveManager.get_room_finishes() == rooms_before, "Saving materials must not touch room finishes.")

	# Load from disk, then a fresh copy of the same object shows the saved look.
	SaveManager._load_object_materials()
	_check(SaveManager.get_object_materials("test:sofa_a") == saved, "Saved materials must load back from disk.")
	sofa.queue_free()
	await get_tree().process_frame
	var reloaded: CustomizableObject = CustomizableObject.from_asset("test:sofa_a", "sofa_01")
	var other: CustomizableObject = CustomizableObject.from_asset("test:sofa_b", "sofa_01")
	add_child(reloaded)
	add_child(other)
	await get_tree().process_frame
	_check(reloaded.shown_material("linen") == MATERIAL_LIBRARY.get_material("leather_cognac"), "A loaded object must restore its saved material.")
	_check(other.shown_material("linen") != MATERIAL_LIBRARY.get_material("leather_cognac"), "Saved choices must not leak to another object.")

	# Saving through SaveManager updates a live object.
	_check(SaveManager.set_object_materials("test:sofa_a", "sofa_01", {"linen": "fabric_boucle"}) == "", "Direct save must work.")
	_check(reloaded.shown_material("linen") == MATERIAL_LIBRARY.get_material("fabric_boucle"), "A live object must follow a saved change.")
	_check(reloaded.shown_material("wood_mid") == _mesh_source(reloaded, "wood_mid"), "A slot left out of the save must go back to original.")

	# Original on every slot forgets the object.
	reloaded.preview_all_original()
	_check(reloaded.keep_changes() == "", "Keeping the original look must save.")
	_check(not SaveManager.get_all_object_materials().has("test:sofa_a"), "An object back to original must leave the file.")

	# Unknown material ids from a newer game are kept but not shown.
	_write_raw({"schema_version": 1, "objects": {"test:sofa_b": {"asset_id": "sofa_01", "slots": {"linen": "fabric_from_the_future"}, "updated_at": ""}}})
	SaveManager._load_object_materials()
	other.apply_saved()
	_check(SaveManager.get_object_materials("test:sofa_b").get("linen") == "fabric_from_the_future", "Unknown material ids must be kept.")
	_check(other.shown_material("linen") == _mesh_source(other, "linen"), "An unknown material must show the original.")
	reloaded.queue_free()
	other.queue_free()
	await get_tree().process_frame
	_remove_test_files()
	SaveManager._load_object_materials()


func _check_store_validation() -> void:
	_check(SaveManager.set_object_materials("Bad Id!", "", {"linen": "fabric_linen"}) != "", "A bad object id must be refused.")
	_check(SaveManager.set_object_materials("test:x", "", {"Bad Slot": "fabric_linen"}) != "", "A bad slot id must be refused.")
	_check(SaveManager.set_object_materials("test:x", "", {"linen": "no_such_material"}) != "", "An unknown material must be refused.")
	_check(not FileAccess.file_exists(TEST_FILE), "A refused save must not write a file.")


func _check_damaged_files() -> void:
	_check(SaveManager.set_object_materials("test:a", "sofa_01", {"linen": "fabric_linen"}) == "", "First save must work.")
	_check(SaveManager.set_object_materials("test:a", "sofa_01", {"linen": "fabric_denim"}) == "", "Second save must work (makes a .bak).")
	var file: FileAccess = FileAccess.open(TEST_FILE, FileAccess.WRITE)
	file.store_string("{ damaged")
	file.close()
	SaveManager._load_object_materials()
	_check(SaveManager.get_object_materials("test:a").get("linen") == "fabric_linen", "A damaged file must fall back to its previous copy.")
	_check(SaveManager.set_object_materials("test:a", "sofa_01", {"linen": "fabric_mustard"}) != "", "The store must be read-only while the main file is damaged.")
	_check(FileAccess.get_file_as_string(TEST_FILE) == "{ damaged", "A damaged file must be left untouched.")
	_remove_test_files()
	file = FileAccess.open(TEST_FILE, FileAccess.WRITE)
	file.store_string("not json")
	file.close()
	SaveManager._load_object_materials()
	_check(SaveManager.get_all_object_materials().is_empty(), "A damaged file with no copy must load nothing.")
	_check(SaveManager.set_object_materials("test:a", "", {"linen": "fabric_linen"}) != "", "A damaged file with no copy must not be overwritten.")
	_remove_test_files()
	SaveManager._load_object_materials()


func _check_panel() -> void:
	var panel: MaterialPanel = MaterialPanel.new()
	add_child(panel)
	var chair: CustomizableObject = CustomizableObject.from_asset("test:chair", "armchair_industrial_01")
	add_child(chair)
	await get_tree().process_frame
	panel.open_for(chair)
	_check(panel.is_open and panel.target == chair, "The panel must open for the object.")
	_check(panel.slot_id == chair.slot_ids()[0], "The panel must start on the first slot.")
	panel.set_slot("cognac")
	_check(panel.slot_id == "cognac", "The panel must switch slots.")
	var swatches: int = panel.find_children("Swatch_*", "Button", true, false).size()
	_check(swatches == chair.compatible_materials("cognac").size() + 1, "The grid must list every suitable material plus Original (have %d)." % swatches)
	_check(panel.preview_material("wood_oak") != "", "The panel must refuse a material that does not suit the slot.")
	_check(panel.preview_material("leather_oxblood") == "", "The panel must preview a suitable material.")
	_check(chair.shown_material("cognac") == MATERIAL_LIBRARY.get_material("leather_oxblood"), "The preview must show at once.")
	panel.close_panel()
	_check(not panel.is_open, "The panel must close.")
	_check(chair.shown_material("cognac") == _mesh_source(chair, "cognac"), "Closing without keeping must undo the preview.")
	panel.open_for(chair)
	panel.set_slot("cognac")
	panel.preview_material("leather_black")
	_check(panel.keep_changes() == "", "Keep must save.")
	_check(SaveManager.get_object_materials("test:chair").get("cognac") == "leather_black", "The kept material must be saved.")
	panel.preview_material("leather_tan")
	panel.undo_changes()
	_check(chair.shown_material("cognac") == MATERIAL_LIBRARY.get_material("leather_black"), "Undo must go back to the kept look.")
	panel.close_panel()
	panel.queue_free()
	chair.queue_free()
	await get_tree().process_frame


## The material the imported mesh itself carries for a slot (never edited).
func _mesh_source(object: CustomizableObject, slot_id: String) -> Material:
	for mesh_instance: MeshInstance3D in object.find_children("*", "MeshInstance3D", true, false):
		for surface: int in mesh_instance.mesh.get_surface_count():
			var source: Material = mesh_instance.mesh.surface_get_material(surface)
			if source != null and CustomizableObject.slot_id_for(source.resource_name) == slot_id:
				return source
	return null


func _write_raw(data: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(TEST_FILE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


func _remove_test_files() -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(TEST_FILE + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FILE + suffix))


func _finish() -> void:
	_remove_test_files()
	SaveManager._object_materials_file = _saved_file
	SaveManager._load_object_materials()
	if _failures.is_empty():
		print("Material customisation tests passed.")
		get_tree().quit(0)
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Material customisation tests FAILED: %d" % _failures.size())
		get_tree().quit(1)


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
