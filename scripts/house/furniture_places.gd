extends Node
class_name FurniturePlaces
## Furnish: every furniture place in the house (the living-room sofa, a dining
## chair, a pool lounger) can show its original piece or a library model of
## the same kind. The original piece is only hidden, never removed, so
## "Original" brings it back exactly.
##
## A place is any Node3D in the group "furniture_place" with these metas:
##   place_id, place_kind, place_name, place_room, back_direction (Vector3, the
##   side the back of the piece faces), footprint (Vector3 width/height/depth
##   in world X/Y/Z).
## Its children tagged furniture_part = "base" are the original piece;
## "decor" children are dressing on it (lamps, books) that follows the rules in
## content/furniture_places.json. Villa furniture places get their metas here
## from the rules file; outdoor builders tag their own nodes.
##
## Kind rules may also say:
##   fit "face": things on a wall (pictures, mirrors); the model is fitted by
##     the place's width and height, its depth does not count.
##   anchor "bottom" (default), "center" or "top": which height of the model
##     sits at the place's origin (a picture's centre, a pendant's top at the
##     ceiling).
##   wall true: the model's back touches the place's back side (flat on the wall).
## A place's footprint and back_direction are in the place node's own space
## (the same as world space for unturned nodes).
##
## The chosen model is a CustomizableObject with the object id
## "<place_id>:<asset_id>", so material choices are kept per place and per
## model (switching back to a model brings its colours back).

const RULES_PATH: String = "res://content/furniture_places.json"
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
const GROUP: String = "furniture_places"
const PLACE_GROUP: String = "furniture_place"
const ORIGINAL: String = ""
const CHOICE_NODE: String = "FurnishChoice"
const ORIGINAL_MATERIALS: String = "OriginalMaterials"
## The object-id suffix of an original piece's materials ("sofa:original").
const ORIGINAL_ID: String = "original"
## A model may stand this much wider or deeper than its place before it shrinks.
const OVERHANG: float = 1.15
## Dressing only moves to a new top this close to the old one; a much taller
## piece (a desk with a hutch) has no free top where the old one was, so its
## dressing is hidden instead of floating.
const DECOR_MOVE_LIMIT: float = 0.15
const STYLE_ORDER: Array[String] = ["core", "minimalist", "scandinavian", "mid_century", "industrial", "rustic", "bohemian", "modern_luxury", "classic", "vintage", "retro"]
## Rooms outside the house, after the Decorate rooms.
const EXTRA_ROOMS: Array = [["balcony", "Balcony"], ["garden", "Garden and pool"]]
## Areas of a big outdoor room (the pool, the pergola) that the Home Studio
## offers first, before single pieces: Node3D markers made by mark_zone.
const ZONE_GROUP: String = "design_zone"
## A place belongs to the first zone whose outline (this much larger) holds it.
const ZONE_MARGIN: float = 0.4

signal place_changed(place_id: String)

static var _rules: Dictionary = {}
static var _rules_loaded: bool = false
static var _kind_candidates: Dictionary = {}

var layout_data: Dictionary = {}
## place_id -> Node3D
var _places: Dictionary = {}
## place_id -> asset id shown now ("" = original)
var _shown: Dictionary = {}
## place_id -> asset id previewed but not kept
var _preview: Dictionary = {}


# --- Rules (static) ------------------------------------------------------------

static func ensure_rules_loaded() -> bool:
	if _rules_loaded:
		return not _rules.is_empty()
	_rules_loaded = true
	var file: FileAccess = FileAccess.open(RULES_PATH, FileAccess.READ)
	if file == null:
		push_warning("Furniture rules %s are missing." % RULES_PATH)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or not (parsed as Dictionary).get("kinds") is Dictionary or not (parsed as Dictionary).get("places") is Dictionary:
		push_warning("Furniture rules %s could not be read." % RULES_PATH)
		return false
	_rules = parsed
	return true


static func kind_rule(kind: String) -> Dictionary:
	ensure_rules_loaded()
	return (_rules.get("kinds", {}) as Dictionary).get(kind, {})


static func kind_name(kind: String) -> String:
	return str(kind_rule(kind).get("name", kind.capitalize()))


static func layout_place_rule(place_id: String) -> Dictionary:
	ensure_rules_loaded()
	return (_rules.get("places", {}) as Dictionary).get(place_id, {})


static func layout_place_ids() -> Array[String]:
	ensure_rules_loaded()
	var result: Array[String] = []
	for key: Variant in (_rules.get("places", {}) as Dictionary).keys():
		result.append(str(key))
	return result


static func min_fit() -> float:
	ensure_rules_loaded()
	return float(_rules.get("min_fit", 0.72))


static func style_of(asset_id: String) -> String:
	var style: String = str(ASSET_CATALOG.get_entry(asset_id).get("style", ""))
	return style if style != "" else "core"


static func style_name(style: String) -> String:
	ensure_rules_loaded()
	return str((_rules.get("styles", {}) as Dictionary).get(style, style.capitalize()))


## Every library model of a kind, house collection first, then by style.
static func models_of_kind(kind: String) -> Array[String]:
	if _kind_candidates.has(kind):
		return (_kind_candidates[kind] as Array[String]).duplicate()
	var rule: Dictionary = kind_rule(kind)
	var result: Array[String] = []
	if rule.is_empty():
		return result
	var families: Array = rule.get("families", [])
	var types: Array = rule.get("types", [])
	var only: Array = rule.get("only", [])
	ASSET_CATALOG.ensure_loaded()
	for asset_id: String in ASSET_CATALOG.all_ids():
		if not only.is_empty() and not only.has(asset_id):
			continue
		var entry: Dictionary = ASSET_CATALOG.get_entry(asset_id)
		if str(entry.get("family", "")) in families or (str(entry.get("type", "")) != "" and str(entry.get("type", "")) in types):
			if str(entry.get("res_path", "")) != "":
				result.append(asset_id)
	result.sort_custom(func(a: String, b: String) -> bool:
		var style_a: int = STYLE_ORDER.find(style_of(a))
		var style_b: int = STYLE_ORDER.find(style_of(b))
		if style_a != style_b:
			return style_a < style_b
		return a < b)
	_kind_candidates[kind] = result
	return result.duplicate()


## How much a model must shrink to stand in a footprint (1.0 = natural size).
## Uses the catalogue size (Blender X width, Y depth, Z height).
static func fit_scale(asset_id: String, footprint: Vector3, back: Vector3, fit_mode: String) -> float:
	if fit_mode == "stretch":
		return 1.0
	var size: Array = ASSET_CATALOG.get_entry(asset_id).get("size_m", [])
	if size.size() < 3 or float(size[0]) <= 0.0 or float(size[1]) <= 0.0:
		return 1.0
	var turned: bool = absf(back.x) > 0.5
	var target_width: float = footprint.z if turned else footprint.x
	var target_depth: float = footprint.x if turned else footprint.z
	if fit_mode == "face":
		if float(size[2]) <= 0.0:
			return 1.0
		return minf(1.0, minf(target_width * OVERHANG / float(size[0]), footprint.y * OVERHANG / float(size[2])))
	return minf(1.0, minf(target_width * OVERHANG / float(size[0]), target_depth * OVERHANG / float(size[1])))


# --- Setup ----------------------------------------------------------------------

func _ready() -> void:
	add_to_group(GROUP)
	if not SaveManager.furniture_choices_changed.is_connected(_on_choices_changed):
		SaveManager.furniture_choices_changed.connect(_on_choices_changed)
	# Outdoor builders may add their places after the villa; collect them then.
	collect_places.call_deferred()


func _exit_tree() -> void:
	if SaveManager.furniture_choices_changed.is_connected(_on_choices_changed):
		SaveManager.furniture_choices_changed.disconnect(_on_choices_changed)


## Tags the villa's layout furniture that the rules list as places.
func setup_villa(villa_layout: Dictionary, furniture_root: Node) -> void:
	layout_data = villa_layout
	ensure_rules_loaded()
	if furniture_root == null:
		return
	var floor_height: float = float(villa_layout.get("floor_height", 3.0))
	for node: Node in furniture_root.get_children():
		if not node is Node3D:
			continue
		var place_id: String = str(node.get_meta("furniture_id", node.name))
		var rule: Dictionary = layout_place_rule(place_id)
		if rule.is_empty() or kind_rule(str(rule.get("kind", ""))).is_empty():
			continue
		var place: Node3D = node
		var where: Vector3 = place.global_position if place.is_inside_tree() else place.position
		var room: String = room_for(where)
		place.set_meta("place_id", place_id)
		place.set_meta("place_kind", str(rule["kind"]))
		place.set_meta("place_name", str(rule.get("name", place_id.capitalize())))
		place.set_meta("place_room", room)
		place.add_to_group(PLACE_GROUP)
	collect_places()


## The villa room a point is in ("balcony" for the balcony, "" outside).
func room_for(where: Vector3) -> String:
	var floor_height: float = float(layout_data.get("floor_height", 3.0))
	var room: String = VILLA_DECOR.room_at(layout_data, where + Vector3(0.0, 0.1, 0.0))
	if room == "" and where.z < 0.0 and where.y >= floor_height - 0.3:
		room = "balcony"
	return room


## Picks up every node in the place group (safe to call again).
func collect_places() -> void:
	if not is_inside_tree():
		return
	for node: Node in get_tree().get_nodes_in_group(PLACE_GROUP):
		var place_id: String = str(node.get_meta("place_id", ""))
		if place_id == "" or not node is Node3D:
			continue
		if _places.has(place_id) and _places[place_id] == node:
			continue
		_places[place_id] = node
		_shown[place_id] = ORIGINAL
		_add_original_materials(place_id)
		_show(place_id, _saved_or_original(place_id))


# --- Queries ----------------------------------------------------------------------

func place_ids() -> Array[String]:
	var result: Array[String] = []
	for place_id: Variant in _places.keys():
		result.append(str(place_id))
	return result


func has_place(place_id: String) -> bool:
	return _places.has(place_id) and is_instance_valid(_places[place_id])


func place_node(place_id: String) -> Node3D:
	return _places.get(place_id) as Node3D if has_place(place_id) else null


func place_kind(place_id: String) -> String:
	return str(place_node(place_id).get_meta("place_kind", "")) if has_place(place_id) else ""


func place_name(place_id: String) -> String:
	return str(place_node(place_id).get_meta("place_name", place_id)) if has_place(place_id) else place_id


func place_room(place_id: String) -> String:
	return str(place_node(place_id).get_meta("place_room", "")) if has_place(place_id) else ""


## Rooms that have places: [[room_id, name], ...] in house order.
func rooms() -> Array:
	var result: Array = []
	var used: Dictionary = {}
	for place_id: String in _places:
		used[place_room(place_id)] = true
	for room: Array in VILLA_DECOR.ROOMS + EXTRA_ROOMS:
		if used.has(str(room[0])):
			result.append([str(room[0]), str(room[1])])
	return result


## Places in a room, sorted by their name.
func places_in_room(room_id: String) -> Array[String]:
	var result: Array[String] = []
	for place_id: String in _places:
		if place_room(place_id) == room_id:
			result.append(place_id)
	result.sort_custom(func(a: String, b: String) -> bool: return place_name(a).naturalnocasecmp_to(place_name(b)) < 0)
	return result


## The library models that suit a place (right kind, and they fit). A place
## whose original piece is itself a library model (meta original_asset, the
## Christmas pieces) does not offer that model twice.
func candidates(place_id: String) -> Array[String]:
	var result: Array[String] = []
	if not has_place(place_id):
		return result
	var node: Node3D = place_node(place_id)
	var kind: String = place_kind(place_id)
	var fit_mode: String = str(kind_rule(kind).get("fit", "fit"))
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var smallest: float = min_fit()
	var original_asset: String = str(node.get_meta("original_asset", ""))
	for asset_id: String in models_of_kind(kind):
		if asset_id == original_asset:
			continue
		if fit_scale(asset_id, footprint, facing_for(place_id, asset_id), fit_mode) >= smallest:
			result.append(asset_id)
	return result


func can_use(place_id: String, asset_id: String) -> bool:
	return asset_id == ORIGINAL or asset_id in candidates(place_id)


## The kept choice ("" = original). Saved models that no longer suit are ignored.
func saved_choice(place_id: String) -> String:
	return SaveManager.get_furniture_choice(place_id)


func current_choice(place_id: String) -> String:
	return str(_preview[place_id]) if _preview.has(place_id) else _saved_or_original(place_id)


func shown_choice(place_id: String) -> String:
	return str(_shown.get(place_id, ORIGINAL))


func has_unsaved_changes() -> bool:
	for place_id: String in _preview:
		if str(_preview[place_id]) != saved_choice(place_id):
			return true
	return false


func unsaved_places() -> Array[String]:
	var result: Array[String] = []
	for place_id: String in _preview:
		if str(_preview[place_id]) != saved_choice(place_id):
			result.append(place_id)
	return result


## The CustomizableObject showing a library model at the place, or null.
func customizable_at(place_id: String) -> CustomizableObject:
	if not has_place(place_id):
		return null
	var holder: Node = place_node(place_id).get_node_or_null(CHOICE_NODE)
	if holder == null:
		return null
	for child: Node in holder.get_children():
		if child is CustomizableObject:
			return child
	return null


## The object whose materials can change at a place now: the library model
## when one is shown, else the original piece's own (OriginalMaterials).
func materials_object(place_id: String) -> CustomizableObject:
	var library: CustomizableObject = customizable_at(place_id)
	if library != null:
		return library
	if not has_place(place_id) or shown_choice(place_id) != ORIGINAL:
		return null
	return place_node(place_id).get_node_or_null(ORIGINAL_MATERIALS) as CustomizableObject


## The original piece's surfaces as a CustomizableObject ("<place>:original"),
## so its fabrics, woods and paints can change like a library model's.
func _add_original_materials(place_id: String) -> void:
	var node: Node3D = place_node(place_id)
	if node == null or node.get_node_or_null(ORIGINAL_MATERIALS) != null:
		return
	var parts: Array[Node] = []
	for child: Node in node.get_children():
		if str(child.get_meta("furniture_part", "")) == "base":
			parts.append(child)
	if parts.is_empty():
		return
	var object: CustomizableObject = CustomizableObject.for_original(object_id_for(place_id, ORIGINAL_ID), place_name(place_id), place_kind(place_id), parts)
	node.add_child(object)


## The side the back of a model faces at a place. Usually the place's own
## facing; but when the place is long the other way (a desk set along a side
## wall), the model turns its back to the nearest wall so it lies along it.
func facing_for(place_id: String, asset_id: String) -> Vector3:
	var node: Node3D = place_node(place_id)
	if node == null:
		return Vector3(0.0, 0.0, -1.0)
	var back: Vector3 = node.get_meta("back_direction", Vector3(0.0, 0.0, -1.0))
	if str(kind_rule(place_kind(place_id)).get("fit", "fit")) != "fit":
		return back
	var size: Array = ASSET_CATALOG.get_entry(asset_id).get("size_m", [])
	if size.size() < 3:
		return back
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var turned: bool = absf(back.x) > 0.5
	var target_width: float = footprint.z if turned else footprint.x
	var target_depth: float = footprint.x if turned else footprint.z
	var width: float = float(size[0])
	var depth: float = float(size[1])
	var place_long_across: bool = target_depth > target_width * 1.25
	var model_long_across: bool = depth > width * 1.25
	var place_long_along: bool = target_width > target_depth * 1.25
	var model_long_along: bool = width > depth * 1.25
	if (place_long_across and model_long_along) or (place_long_along and model_long_across):
		var wall: Vector3 = node.get_meta("wall_direction", Vector3.ZERO)
		if wall != Vector3.ZERO and absf(wall.dot(back)) < 0.5:
			return wall
		return Vector3(back.z, 0.0, -back.x)
	return back


## Turns pieces an outdoor builder just made (its children from first_child on)
## into a furniture place: they move under a new node at base (the centre of
## the footprint, on the ground), keeping where they are in the world.
static func wrap_place(builder: Node3D, first_child: int, place_id: String, kind: String, display_name: String, room: String, base: Vector3, footprint: Vector3, back: Vector3) -> Node3D:
	var place: Node3D = Node3D.new()
	place.name = "Place_%s" % place_id
	place.position = base
	var parts: Array[Node] = []
	for index: int in range(first_child, builder.get_child_count()):
		parts.append(builder.get_child(index))
	builder.add_child(place)
	for part: Node in parts:
		builder.remove_child(part)
		if part is Node3D:
			(part as Node3D).position -= base
		place.add_child(part)
		part.set_meta("furniture_part", "base")
	place.set_meta("place_id", place_id)
	place.set_meta("place_kind", kind)
	place.set_meta("place_name", display_name)
	place.set_meta("place_room", room)
	place.set_meta("footprint", footprint)
	place.set_meta("back_direction", back)
	place.add_to_group(PLACE_GROUP)
	return place


## Marks an area of an outdoor room as a zone: rect is in the builder's X/Z.
## Several marks with the same id make one zone (their outlines merged).
## view_from: the side the Home Studio camera looks from (a kennel's door);
## zero lets the studio choose (away from the house).
static func mark_zone(builder: Node3D, zone_id: String, display_name: String, room: String, rect: Rect2, view_from: Vector3 = Vector3.ZERO) -> Node3D:
	var marker: Node3D = Node3D.new()
	marker.name = "Zone_%s_%d" % [zone_id, builder.get_child_count()]
	marker.position = Vector3(rect.get_center().x, 0.0, rect.get_center().y)
	marker.set_meta("zone_id", zone_id)
	marker.set_meta("zone_name", display_name)
	marker.set_meta("zone_room", room)
	marker.set_meta("zone_size", rect.size)
	marker.set_meta("zone_view_from", view_from)
	marker.add_to_group(ZONE_GROUP)
	builder.add_child(marker)
	return marker


## The zones of a room in marking order: [{id, name, rect (world X/Z),
## places (Array[String]), view_from (world, may be zero)}]. Zones without a
## place are left out.
func zones_in_room(room_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not is_inside_tree():
		return result
	var by_id: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group(ZONE_GROUP):
		if not node is Node3D or str(node.get_meta("zone_room", "")) != room_id:
			continue
		var marker: Node3D = node
		var size: Vector2 = marker.get_meta("zone_size", Vector2.ZERO)
		var centre: Vector3 = marker.global_position
		var rect: Rect2 = Rect2(Vector2(centre.x, centre.z) - size * 0.5, size)
		var zone_id: String = str(marker.get_meta("zone_id", ""))
		if by_id.has(zone_id):
			var zone: Dictionary = by_id[zone_id]
			zone["rect"] = (zone["rect"] as Rect2).merge(rect)
			continue
		var places_list: Array[String] = []
		var zone: Dictionary = {"id": zone_id, "name": str(marker.get_meta("zone_name", zone_id)), "rect": rect, "places": places_list,
			"view_from": marker.global_basis * (marker.get_meta("zone_view_from", Vector3.ZERO) as Vector3)}
		by_id[zone_id] = zone
		result.append(zone)
	for place_id: String in places_in_room(room_id):
		var point: Vector3 = place_node(place_id).global_position
		for zone: Dictionary in result:
			if (zone["rect"] as Rect2).grow(ZONE_MARGIN).has_point(Vector2(point.x, point.z)):
				(zone["places"] as Array[String]).append(place_id)
				break
	var filled: Array[Dictionary] = []
	for zone: Dictionary in result:
		if not (zone["places"] as Array).is_empty():
			filled.append(zone)
	return filled


static func object_id_for(place_id: String, asset_id: String) -> String:
	return "%s:%s" % [place_id, asset_id]


# --- Changes ----------------------------------------------------------------------

## Shows a model (or "" for the original) without saving. Returns "" or an error.
func preview(place_id: String, asset_id: String) -> String:
	if not has_place(place_id):
		return "There is no furniture place '%s'." % place_id
	if not can_use(place_id, asset_id):
		return "%s does not suit the %s." % [ASSET_CATALOG.display_name(asset_id), place_name(place_id).to_lower()]
	_preview[place_id] = asset_id
	_show(place_id, asset_id)
	place_changed.emit(place_id)
	return ""


## Saves every previewed place at once. Returns "" or the save error (then the
## preview stays on screen).
func keep_changes() -> String:
	if _preview.is_empty():
		return ""
	var changes: Dictionary = {}
	for place_id: String in _preview:
		changes[place_id] = str(_preview[place_id])
	var error: String = SaveManager.set_furniture_choices(changes)
	if error != "":
		return error
	_preview = {}
	return ""


## Drops every preview and shows the kept look again.
func discard_preview() -> void:
	var previewed: Array = _preview.keys()
	_preview = {}
	for place_id: Variant in previewed:
		_show(str(place_id), _saved_or_original(str(place_id)))
		place_changed.emit(str(place_id))


func _saved_or_original(place_id: String) -> String:
	var saved: String = saved_choice(place_id)
	return saved if saved != ORIGINAL and can_use(place_id, saved) else ORIGINAL


func _on_choices_changed(place_id: String) -> void:
	if place_id == "":
		_preview = {}
		for id: String in _places:
			_show(id, _saved_or_original(id))
		return
	if has_place(place_id) and not _preview.has(place_id):
		_show(place_id, _saved_or_original(place_id))


# --- Showing a model ------------------------------------------------------------

func _show(place_id: String, asset_id: String) -> void:
	if not has_place(place_id) or str(_shown.get(place_id, "-")) == asset_id:
		return
	var node: Node3D = place_node(place_id)
	var old: Node = node.get_node_or_null(CHOICE_NODE)
	if old != null:
		node.remove_child(old)
		old.queue_free()
	var model_top: float = -1.0
	if asset_id != ORIGINAL:
		model_top = _add_choice(node, place_id, asset_id)
		if model_top < 0.0:
			asset_id = ORIGINAL
	_shown[place_id] = asset_id
	var decor_rule: String = str(kind_rule(place_kind(place_id)).get("decor", "move"))
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	for child: Node in node.get_children():
		var part: String = str(child.get_meta("furniture_part", ""))
		if not child is Node3D or part == "":
			continue
		var child_3d: Node3D = child
		if part == "base":
			child_3d.visible = asset_id == ORIGINAL
		elif part == "decor":
			if not child_3d.has_meta("furnish_home_y"):
				child_3d.set_meta("furnish_home_y", child_3d.position.y)
			var home_y: float = float(child_3d.get_meta("furnish_home_y"))
			var lift: float = model_top - footprint.y if asset_id != ORIGINAL and decor_rule == "move" else 0.0
			child_3d.visible = asset_id == ORIGINAL or (decor_rule != "hide" and absf(lift) <= DECOR_MOVE_LIMIT)
			child_3d.position.y = home_y + lift


## Builds the model at the place. Returns the height of its top, or -1.
func _add_choice(node: Node3D, place_id: String, asset_id: String) -> float:
	var object: CustomizableObject = CustomizableObject.from_asset(object_id_for(place_id, asset_id), asset_id)
	if object == null:
		return -1.0
	object.add_interaction = false
	var bounds: AABB = _bounds_of(object, Transform3D())
	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0 or bounds.size.z <= 0.0:
		object.free()
		return -1.0
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var back: Vector3 = facing_for(place_id, asset_id)
	var fit_mode: String = str(kind_rule(place_kind(place_id)).get("fit", "fit"))
	var yaw: float = atan2(-back.x, -back.z)
	var turned: bool = absf(sin(yaw)) > 0.5
	var target_width: float = footprint.z if turned else footprint.x
	var target_depth: float = footprint.x if turned else footprint.z
	var scale: Vector3
	if fit_mode == "stretch":
		# A rug lies along the longer side of its place.
		if (bounds.size.x > bounds.size.z) != (target_width > target_depth):
			yaw += PI / 2.0
			var swap: float = target_width
			target_width = target_depth
			target_depth = swap
		scale = Vector3(target_width / bounds.size.x, 1.0, target_depth / bounds.size.z)
	elif fit_mode == "face":
		var face_factor: float = minf(1.0, minf(target_width * OVERHANG / bounds.size.x, footprint.y * OVERHANG / bounds.size.y))
		scale = Vector3.ONE * face_factor
	else:
		var factor: float = minf(1.0, minf(target_width * OVERHANG / bounds.size.x, target_depth * OVERHANG / bounds.size.z))
		scale = Vector3.ONE * factor
	var holder: Node3D = Node3D.new()
	holder.name = CHOICE_NODE
	holder.rotation.y = yaw
	node.add_child(holder)
	var center: Vector3 = bounds.get_center() * scale
	object.scale = scale
	var rule: Dictionary = kind_rule(place_kind(place_id))
	var lift: float = -bounds.position.y * scale.y
	match str(rule.get("anchor", "bottom")):
		"center":
			lift = -center.y
		"top":
			lift = -bounds.end.y * scale.y
	var forward: float = -center.z
	if bool(rule.get("wall", false)):
		# Back flat against the place's back side (the wall).
		forward = -center.z - target_depth / 2.0 + bounds.size.z * scale.z / 2.0
	object.position = Vector3(-center.x, lift, forward)
	holder.add_child(object)
	return bounds.size.y * scale.y


func _bounds_of(node: Node, parent_transform: Transform3D, is_root: bool = true) -> AABB:
	var transform: Transform3D = parent_transform
	if not is_root and node is Node3D:
		transform = parent_transform * (node as Node3D).transform
	var result: AABB = AABB()
	var has_result: bool = false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		result = transform * (node as MeshInstance3D).get_aabb()
		has_result = true
	for child: Node in node.get_children():
		var child_bounds: AABB = _bounds_of(child, transform, false)
		if child_bounds.size == Vector3.ZERO:
			continue
		result = child_bounds if not has_result else result.merge(child_bounds)
		has_result = true
	return result
