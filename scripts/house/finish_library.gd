extends RefCounted
## Wall and floor finishes the player can pick per room (content/finishes.json).
## Builds one shared material per finish: paints on plaster relief, tinted CC0
## photo textures, or patterns drawn by shaders/finish_pattern.gdshader.

const FINISHES_PATH: String = "res://content/finishes.json"
const PATTERN_SHADER: Shader = preload("res://shaders/finish_pattern.gdshader")
const TEXTURE_FOLDER: String = "res://assets/textures/%s/"
## Pattern names in the JSON and their ids in the shader.
const PATTERNS: Dictionary = {
	"stripes": 1, "pinstripe": 2, "gingham": 3, "floral": 4, "botanical": 5,
	"geometric": 6, "damask": 7, "deco_fans": 8, "circles_70s": 9, "memphis": 10,
	"checker": 11, "herringbone": 12, "chevron": 13, "parquet": 14, "hexagon": 15,
	"terrazzo": 16, "marble": 17, "brick": 18, "subway": 19, "wainscot": 20,
	"beadboard": 21, "wood_panel": 22, "encaustic": 23, "zellige": 24, "boards": 25,
	"concrete": 26, "limewash": 27, "sisal": 28, "cork": 29, "tiles": 30,
	"stars": 31, "clouds": 32, "polka_dots": 33, "rainbows": 34, "puzzle_mat": 35,
}
const KINDS: Array[String] = ["paint", "texture", "pattern"]

static var _loaded: bool = false
static var _walls: Array[Dictionary] = []
static var _floors: Array[Dictionary] = []
static var _groups: Dictionary = {}
static var _by_id: Dictionary = {}
static var _materials: Dictionary = {}
static var load_error: String = ""


static func ensure_loaded() -> bool:
	if _loaded:
		return load_error == ""
	_loaded = true
	var file: FileAccess = FileAccess.open(FINISHES_PATH, FileAccess.READ)
	if file == null:
		load_error = "Could not open %s." % FINISHES_PATH
		push_error(load_error)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		load_error = "%s is not a JSON object." % FINISHES_PATH
		push_error(load_error)
		return false
	var data: Dictionary = parsed
	_groups = data.get("groups", {}) if data.get("groups", {}) is Dictionary else {}
	for surface: String in ["walls", "floors"]:
		var entries: Variant = data.get(surface, [])
		if not entries is Array:
			load_error = "%s: '%s' must be a list." % [FINISHES_PATH, surface]
			push_error(load_error)
			return false
		for entry_variant: Variant in entries:
			var problem: String = validate_entry(entry_variant)
			if problem != "":
				push_error("Finish skipped: %s" % problem)
				continue
			var entry: Dictionary = entry_variant
			entry["surface"] = surface
			if _by_id.has(entry["id"]):
				push_error("Finish skipped: duplicate id %s." % entry["id"])
				continue
			_by_id[entry["id"]] = entry
			if surface == "walls":
				_walls.append(entry)
			else:
				_floors.append(entry)
	return true


## Returns "" when the entry can be turned into a material.
static func validate_entry(entry_variant: Variant) -> String:
	if not entry_variant is Dictionary:
		return "entry is not an object"
	var entry: Dictionary = entry_variant
	for key: String in ["id", "name", "group", "kind"]:
		if not entry.get(key) is String or str(entry[key]) == "":
			return "missing '%s'" % key
	var kind: String = entry["kind"]
	if not kind in KINDS:
		return "%s has unknown kind '%s'" % [entry["id"], kind]
	if kind == "pattern":
		if not PATTERNS.has(entry.get("pattern", "")):
			return "%s has unknown pattern '%s'" % [entry["id"], entry.get("pattern", "")]
		var colors: Variant = entry.get("colors")
		if not colors is Array or (colors as Array).size() != 3:
			return "%s needs three colours" % entry["id"]
		for c: Variant in colors:
			if not _is_colour(c):
				return "%s has a bad colour" % entry["id"]
		if not _is_positive(entry.get("scale")):
			return "%s needs a positive scale" % entry["id"]
	else:
		if not _is_colour(entry.get("color")):
			return "%s has a bad colour" % entry["id"]
	if kind == "texture":
		if not entry.get("texture") is String or not _is_positive(entry.get("tile")):
			return "%s needs a texture and a tile size" % entry["id"]
	return ""


static func walls() -> Array[Dictionary]:
	ensure_loaded()
	return _walls


static func floors() -> Array[Dictionary]:
	ensure_loaded()
	return _floors


static func group_names(surface: String) -> Dictionary:
	ensure_loaded()
	return _groups.get(surface, {}) if _groups.get(surface, {}) is Dictionary else {}


static func has_finish(finish_id: String, surface: String = "") -> bool:
	ensure_loaded()
	if not _by_id.has(finish_id):
		return false
	return surface == "" or str(_by_id[finish_id]["surface"]) == surface


static func get_finish(finish_id: String) -> Dictionary:
	ensure_loaded()
	return _by_id.get(finish_id, {})


## The colour a menu swatch shows for this finish.
static func swatch_color(finish_id: String) -> Color:
	var entry: Dictionary = get_finish(finish_id)
	if entry.is_empty():
		return Color(0.5, 0.5, 0.5)
	if str(entry["kind"]) == "pattern":
		return _colour(entry["colors"][0])
	return _colour(entry["color"])


static func swatch_accent(finish_id: String) -> Color:
	var entry: Dictionary = get_finish(finish_id)
	if entry.is_empty() or str(entry["kind"]) != "pattern":
		return swatch_color(finish_id).darkened(0.2)
	return _colour(entry["colors"][1])


## Shared material for a finish, or null for an unknown id.
static func get_material(finish_id: String) -> Material:
	if _materials.has(finish_id):
		return _materials[finish_id]
	var entry: Dictionary = get_finish(finish_id)
	if entry.is_empty():
		return null
	var material: Material
	match str(entry["kind"]):
		"paint":
			material = _paint_material(entry)
		"texture":
			material = _texture_material(entry)
		_:
			material = _pattern_material(entry)
	material.resource_name = finish_id
	_materials[finish_id] = material
	return material


static func _paint_material(entry: Dictionary) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = _colour(entry["color"])
	material.roughness = float(entry.get("roughness", 0.85))
	# Borrow only the plaster's relief, as the house's own paints do.
	var normal: Texture2D = _load_texture("Plaster001", "normal.jpg")
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
		material.normal_scale = 0.3
		_world_triplanar(material, 2.5)
	return material


static func _texture_material(entry: Dictionary) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = _colour(entry["color"])
	material.roughness = float(entry.get("roughness", 0.8))
	var folder: String = str(entry["texture"])
	var color_texture: Texture2D = _load_texture(folder, "color.jpg")
	if color_texture == null:
		push_warning("Finish %s: texture %s is missing; using the flat colour." % [entry["id"], folder])
		return material
	# Some photos (carpet) carry their own colour; those lend only their relief.
	if bool(entry.get("albedo_texture", true)):
		material.albedo_texture = color_texture
	var normal: Texture2D = _load_texture(folder, "normal.jpg")
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
		material.normal_scale = float(entry.get("normal", 0.5))
	_world_triplanar(material, float(entry["tile"]))
	return material


static func _pattern_material(entry: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = PATTERN_SHADER
	material.set_shader_parameter("pattern", int(PATTERNS[entry["pattern"]]))
	material.set_shader_parameter("color_a", _colour(entry["colors"][0]))
	material.set_shader_parameter("color_b", _colour(entry["colors"][1]))
	material.set_shader_parameter("color_c", _colour(entry["colors"][2]))
	material.set_shader_parameter("scale", float(entry["scale"]))
	material.set_shader_parameter("rough", float(entry.get("roughness", 0.8)))
	material.set_shader_parameter("jitter", float(entry.get("jitter", 0.08)))
	var detail: String = str(entry.get("detail", ""))
	var detail_texture: Texture2D = _load_texture(detail, "color.jpg") if detail != "" else null
	if detail_texture != null:
		material.set_shader_parameter("detail_tex", detail_texture)
		material.set_shader_parameter("detail_mix", float(entry.get("detail_mix", 0.5)))
	else:
		material.set_shader_parameter("detail_mix", 0.0)
	return material


static func _world_triplanar(material: StandardMaterial3D, tile: float) -> void:
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	material.uv1_scale = Vector3.ONE / maxf(tile, 0.01)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


static func _load_texture(folder: String, file_name: String) -> Texture2D:
	var path: String = (TEXTURE_FOLDER % folder) + file_name
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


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


static func _is_positive(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) > 0.0
