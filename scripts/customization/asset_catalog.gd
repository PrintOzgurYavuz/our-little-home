extends RefCounted
## Read-only view of assets/models/asset_library.json: asset id -> entry.
## Used to name customisable objects and to tell soft furniture from hard.

const CATALOG_PATH: String = "res://assets/models/asset_library.json"

static var _loaded: bool = false
static var _by_id: Dictionary = {}


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var file: FileAccess = FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_warning("Asset catalogue %s is missing." % CATALOG_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or not (parsed as Dictionary).get("assets") is Array:
		push_warning("Asset catalogue %s could not be read." % CATALOG_PATH)
		return
	for entry: Variant in (parsed as Dictionary)["assets"]:
		if entry is Dictionary and (entry as Dictionary).get("id") is String:
			_by_id[(entry as Dictionary)["id"]] = entry


static func has_asset(asset_id: String) -> bool:
	ensure_loaded()
	return _by_id.has(asset_id)


## Every asset id, in catalogue order.
static func all_ids() -> Array[String]:
	ensure_loaded()
	var result: Array[String] = []
	for key: Variant in _by_id.keys():
		result.append(str(key))
	return result


static func get_entry(asset_id: String) -> Dictionary:
	ensure_loaded()
	return _by_id.get(asset_id, {})


static func scene_path(asset_id: String) -> String:
	return str(get_entry(asset_id).get("res_path", ""))


static func display_name(asset_id: String) -> String:
	var entry: Dictionary = get_entry(asset_id)
	return str(entry.get("name", asset_id.capitalize()))


## Words that describe what the asset is, for slot rules ("sofa armchair ...").
static func kind_hint(asset_id: String) -> String:
	var entry: Dictionary = get_entry(asset_id)
	return " ".join([asset_id, str(entry.get("type", "")), str(entry.get("family", ""))])
