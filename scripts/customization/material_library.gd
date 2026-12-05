extends RefCounted
## The object material library (content/materials.json): the materials a
## customisable surface can take, grouped by category, and the rules that turn
## an imported Blender material into a slot.
##
## Materials are built once per id and shared: two sofas in navy velvet use the
## same Material resource. Objects never edit a shared material; they only point
## a surface at it (see CustomizableObject).

const LIBRARY_PATH: String = "res://content/materials.json"
const TEXTURE_FOLDER: String = "res://assets/textures/%s/"
## A slot rule: an imported material name maps to a category, "auto", or null (locked).
const AUTO: String = "auto"

static var _loaded: bool = false
static var load_error: String = ""
const GLOW_SLOT: String = "shade"
static var _categories: Dictionary = {}
static var _category_order: Array[String] = []
static var _compatibility: Dictionary = {}
## Slot categories that are not library categories ("shade": glowing lamp shades).
static var _slot_only: Dictionary = {}
static var _source_rules: Dictionary = {}
static var _soft_words: Array[String] = []
static var _by_id: Dictionary = {}
static var _by_category: Dictionary = {}
static var _materials: Dictionary = {}


static func ensure_loaded() -> bool:
	if _loaded:
		return load_error == ""
	_loaded = true
	var file: FileAccess = FileAccess.open(LIBRARY_PATH, FileAccess.READ)
	if file == null:
		load_error = "Could not open %s." % LIBRARY_PATH
		push_error(load_error)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		load_error = "%s is not a JSON object." % LIBRARY_PATH
		push_error(load_error)
		return false
	var data: Dictionary = parsed
	if not data.get("categories") is Dictionary or not data.get("materials") is Array:
		load_error = "%s needs 'categories' and 'materials'." % LIBRARY_PATH
		push_error(load_error)
		return false
	_categories = data["categories"]
	for key: Variant in _categories:
		_category_order.append(str(key))
		_by_category[str(key)] = [] as Array[Dictionary]
	_compatibility = data.get("slot_compatibility", {}) if data.get("slot_compatibility") is Dictionary else {}
	_slot_only = data.get("slot_only_categories", {}) if data.get("slot_only_categories") is Dictionary else {}
	_source_rules = data.get("source_materials", {}) if data.get("source_materials") is Dictionary else {}
	for word: Variant in data.get("soft_words", []):
		_soft_words.append(str(word))
	for entry_variant: Variant in data["materials"]:
		var problem: String = validate_entry(entry_variant)
		if problem != "":
			push_error("Material skipped: %s" % problem)
			continue
		var entry: Dictionary = entry_variant
		if _by_id.has(entry["id"]):
			push_error("Material skipped: duplicate id %s." % entry["id"])
			continue
		_by_id[entry["id"]] = entry
		(_by_category[entry["category"]] as Array[Dictionary]).append(entry)
	return true


## Returns "" when the entry can be turned into a material.
static func validate_entry(entry_variant: Variant) -> String:
	if not entry_variant is Dictionary:
		return "entry is not an object"
	var entry: Dictionary = entry_variant
	for key: String in ["id", "name", "category"]:
		if not entry.get(key) is String or str(entry[key]) == "":
			return "missing '%s'" % key
	if not _categories.has(entry["category"]):
		return "%s has unknown category '%s'" % [entry["id"], entry["category"]]
	if not _is_colour(entry.get("color")):
		return "%s has a bad colour" % entry["id"]
	for key: String in ["roughness", "metallic"]:
		var value: Variant = entry.get(key, 0.0)
		if not (value is int or value is float) or float(value) < 0.0 or float(value) > 1.0:
			return "%s has a bad %s" % [entry["id"], key]
	var alpha: Variant = entry.get("alpha", 1.0)
	if not (alpha is int or alpha is float) or float(alpha) <= 0.0 or float(alpha) > 1.0:
		return "%s has a bad alpha" % entry["id"]
	return ""


static func category_ids() -> Array[String]:
	ensure_loaded()
	return _category_order


static func category_name(category: String) -> String:
	ensure_loaded()
	return str(_categories.get(category, _slot_only.get(category, category.capitalize())))


static func has_material(material_id: String) -> bool:
	ensure_loaded()
	return _by_id.has(material_id)


static func get_entry(material_id: String) -> Dictionary:
	ensure_loaded()
	return _by_id.get(material_id, {})


static func materials_in(category: String) -> Array[Dictionary]:
	ensure_loaded()
	return _by_category.get(category, [] as Array[Dictionary])


static func all_materials() -> Array[Dictionary]:
	ensure_loaded()
	var result: Array[Dictionary] = []
	for category: String in _category_order:
		result.append_array(materials_in(category))
	return result


## Library categories a slot of this category may take (its own first).
static func compatible_categories(slot_category: String) -> Array[String]:
	ensure_loaded()
	var result: Array[String] = []
	for value: Variant in _compatibility.get(slot_category, [slot_category]):
		if _categories.has(str(value)) and not str(value) in result:
			result.append(str(value))
	return result


static func is_compatible(slot_category: String, material_id: String) -> bool:
	var entry: Dictionary = get_entry(material_id)
	return not entry.is_empty() and str(entry["category"]) in compatible_categories(slot_category)


## The slot category for an imported material, "" when it is locked or unknown.
## asset_hint is the asset id or type, used for colour names that may be
## upholstery or paint ("auto"). Unknown names fall back to the material itself.
static func slot_category_for(source_name: String, asset_hint: String = "", source: Material = null) -> String:
	ensure_loaded()
	if _source_rules.has(source_name):
		var rule: Variant = _source_rules[source_name]
		if rule == null:
			return ""
		if str(rule) == AUTO:
			return "fabric" if is_soft_asset(asset_hint) else "painted"
		return str(rule) if _categories.has(str(rule)) or _slot_only.has(str(rule)) else ""
	# A material the rules do not know (a future model): guess from how it looks.
	if source is BaseMaterial3D:
		var base: BaseMaterial3D = source
		if base.emission_enabled:
			return ""
		if base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return "glass"
		if base.metallic >= 0.3:
			return "metal"
		return "fabric" if base.roughness >= 0.85 and is_soft_asset(asset_hint) else "painted"
	return ""


static func is_soft_asset(asset_hint: String) -> bool:
	ensure_loaded()
	var hint: String = asset_hint.to_lower()
	for word: String in _soft_words:
		if hint.contains(word):
			return true
	return false


## The colour a menu swatch shows.
static func swatch_color(material_id: String) -> Color:
	var entry: Dictionary = get_entry(material_id)
	return _colour(entry["color"]) if not entry.is_empty() else Color(0.5, 0.5, 0.5)


## True for slots whose surface glows (lamp shades): they show a glowing copy.
static func is_glowing_slot(slot_category: String) -> bool:
	return slot_category == GLOW_SLOT


## A glowing copy of a library material for lamp shades, shared per id and
## brightness. energy follows the shade's own imported glow.
static func get_glow_material(material_id: String, energy: float = 0.4) -> Material:
	var key: String = "%s@glow%.2f" % [material_id, energy]
	if _materials.has(key):
		return _materials[key]
	var base: StandardMaterial3D = get_material(material_id) as StandardMaterial3D
	if base == null:
		return null
	var glow: StandardMaterial3D = base.duplicate() as StandardMaterial3D
	glow.resource_name = key
	glow.emission_enabled = true
	glow.emission = Color(base.albedo_color.r, base.albedo_color.g, base.albedo_color.b)
	glow.emission_energy_multiplier = energy
	_materials[key] = glow
	return glow


## Shared material for an id, or null for an unknown id.
static func get_material(material_id: String) -> Material:
	if _materials.has(material_id):
		return _materials[material_id]
	var entry: Dictionary = get_entry(material_id)
	if entry.is_empty():
		return null
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.resource_name = material_id
	material.albedo_color = _colour(entry["color"])
	material.roughness = float(entry.get("roughness", 0.7))
	material.metallic = float(entry.get("metallic", 0.0))
	var alpha: float = float(entry.get("alpha", 1.0))
	if alpha < 1.0:
		material.albedo_color.a = alpha
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	var relief: Variant = entry.get("relief")
	if relief is Dictionary:
		var normal_path: String = (TEXTURE_FOLDER % str(relief.get("texture", ""))) + "normal.jpg"
		if ResourceLoader.exists(normal_path):
			material.normal_enabled = true
			material.normal_texture = load(normal_path) as Texture2D
			material.normal_scale = float(relief.get("strength", 0.3))
			# Object-space triplanar: the relief follows the object when it moves.
			material.uv1_triplanar = true
			material.uv1_triplanar_sharpness = 4.0
			material.uv1_scale = Vector3.ONE / maxf(float(relief.get("tile", 0.5)), 0.01)
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_materials[material_id] = material
	return material


static func _colour(value: Variant) -> Color:
	var c: Array = value
	return Color(float(c[0]), float(c[1]), float(c[2]))


static func _is_colour(value: Variant) -> bool:
	if not value is Array or (value as Array).size() != 3:
		return false
	for component: Variant in value:
		if not (component is int or component is float) or float(component) < 0.0 or float(component) > 1.0:
			return false
	return true
