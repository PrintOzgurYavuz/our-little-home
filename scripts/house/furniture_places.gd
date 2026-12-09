extends Node
class_name FurniturePlaces
## Furnish: every furniture place in the house (the living-room sofa, a dining
## chair, a pool lounger) shows a library model made in Blender. With no
## choice kept, a place shows its default model (default_model: a well
## fitting one of the house collection); the piece built in code is only a
## fallback for kinds with no model at all (the staircase), and stays hidden
## otherwise.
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
##   seat {pose, spacing, height}: people can sit ("Sit") or lie ("Lie") on
##     the piece; a Seat child follows whatever piece is shown (seat.gd).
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
## Loose things standing on a place (a photo camera, letter paper): they ride
## on whatever piece is chosen there (see add_rider).
const RIDER_GROUP: String = "place_rider"
## How far a rider's bottom may be from a place's top to count as on it.
const RIDER_REACH: float = 0.2
const STYLE_ORDER: Array[String] = ["core", "minimalist", "scandinavian", "mid_century", "industrial", "rustic", "bohemian", "modern_luxury", "classic", "vintage", "retro", "kids_blossom", "kids_meadow", "kids_space", "kids_adventure"]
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
## place_id -> its default model (default_model)
var _defaults: Dictionary = {}
## place_id -> riders (Node3D) standing on it.
var _riders: Dictionary = {}
## How much of its outline the last found top fills (about 0.79 for a round top).
var _last_top_fill: float = 1.0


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


## The kids' room styles of a room (girl, boy), [] for every other room.
static func kid_styles(room_id: String) -> Array[String]:
	ensure_rules_loaded()
	var result: Array[String] = []
	for style: Variant in ((_rules.get("kid_styles", {}) as Dictionary).get(room_id, []) as Array):
		result.append(str(style))
	return result


## True for a style made for one of the kids' rooms only.
static func is_kid_style(style: String) -> bool:
	ensure_rules_loaded()
	for styles: Variant in (_rules.get("kid_styles", {}) as Dictionary).values():
		if style in (styles as Array):
			return true
	return false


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
		_add_seat(place_id)
	_attach_riders()


## Pieces people sit or lie on (a kind rule's "seat") get a Seat, which
## belongs to the piece and follows it when it moves or changes.
func _add_seat(place_id: String) -> void:
	var spec: Variant = kind_rule(place_kind(place_id)).get("seat")
	if spec is Dictionary:
		Seat.attach(place_node(place_id), spec as Dictionary)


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
	# Kids' pieces only in their own room, and first there.
	var own_kid: Array[String] = kid_styles(place_room(place_id))
	var kid_first: Array[String] = []
	for asset_id: String in models_of_kind(kind):
		if asset_id == original_asset:
			continue
		var style: String = style_of(asset_id)
		if is_kid_style(style) and not style in own_kid:
			continue
		if fit_scale(asset_id, footprint, facing_for(place_id, asset_id), fit_mode) >= smallest:
			if style in own_kid:
				kid_first.append(asset_id)
			else:
				result.append(asset_id)
	kid_first.append_array(result)
	return kid_first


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
	return saved if saved != ORIGINAL and can_use(place_id, saved) else default_model(place_id)


## The model a place shows when nothing was chosen: one that fits it well,
## from the house collection first; places of a kind in one room get the
## same one (all the dining chairs match). "" only when the kind has no model.
func default_model(place_id: String) -> String:
	if has_place(place_id) and place_node(place_id).has_meta("original_asset"):
		return ORIGINAL
	if _defaults.has(place_id):
		return str(_defaults[place_id])
	var choices: Array[String] = candidates(place_id)
	var result: String = ORIGINAL
	# A piece that is a library model already (the Christmas pieces) stays.
	if not choices.is_empty() and not place_node(place_id).has_meta("original_asset"):
		var node: Node3D = place_node(place_id)
		var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
		var fit_mode: String = str(kind_rule(place_kind(place_id)).get("fit", "fit"))
		var good: Array[String] = []
		for asset_id: String in choices:
			if fit_scale(asset_id, footprint, facing_for(place_id, asset_id), fit_mode) >= 0.85:
				good.append(asset_id)
		if good.is_empty():
			good = choices
		var core: Array[String] = []
		for asset_id: String in good:
			if style_of(asset_id) == "core":
				core.append(asset_id)
		var pool: Array[String] = core if not core.is_empty() else good
		var key: String = place_kind(place_id) + "|" + str(node.get_meta("place_room", ""))
		result = pool[absi(hash(key)) % mini(pool.size(), 4)]
		# A kids' room starts in one of its own styles (every piece the same).
		var own_kid: Array[String] = kid_styles(place_room(place_id))
		if not own_kid.is_empty():
			var room_style: String = own_kid[absi(hash(place_room(place_id))) % own_kid.size()]
			var of_style: Array[String] = []
			for asset_id: String in choices:
				if style_of(asset_id) == room_style:
					of_style.append(asset_id)
			if not of_style.is_empty():
				result = of_style[absi(hash(place_id)) % of_style.size()] if place_kind(place_id) == "wall_art" else of_style[0]
	_defaults[place_id] = result
	return result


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
	# Dressing on the top stands on the model's main flat top (not on a lamp
	# modelled on it); dressing lower down follows the model's height.
	var surface_top: float = _top_surface(node).position.y if asset_id != ORIGINAL else -1.0
	for child: Node in node.get_children():
		var part: String = str(child.get_meta("furniture_part", ""))
		if not child is Node3D or part == "":
			continue
		var child_3d: Node3D = child
		if part == "base":
			child_3d.visible = asset_id == ORIGINAL
		elif part == "extra_seat":
			child_3d.visible = asset_id != ORIGINAL
		elif part == "decor":
			if not child_3d.has_meta("furnish_home_y"):
				child_3d.set_meta("furnish_home_y", child_3d.position.y)
			var home_y: float = float(child_3d.get_meta("furnish_home_y"))
			if not child_3d.has_meta("furnish_home"):
				child_3d.set_meta("furnish_home", child_3d.position)
			var lift: float = model_top - footprint.y if asset_id != ORIGINAL and decor_rule == "move" else 0.0
			# Dressing on the floor beside the piece (a waste-paper basket) stays down.
			if home_y < footprint.y * 0.5:
				child_3d.set_meta("furnish_on_floor", true)
				lift = 0.0
			elif home_y >= footprint.y * 0.9:
				child_3d.set_meta("furnish_on_top", true)
				if lift != 0.0:
					lift = surface_top - footprint.y
			child_3d.visible = asset_id == ORIGINAL or (decor_rule != "hide" and absf(lift) <= DECOR_MOVE_LIMIT)
			child_3d.position = child_3d.get_meta("furnish_home") as Vector3
			child_3d.position.y = home_y + lift
	_fit_collision(place_id)
	if asset_id != ORIGINAL:
		_place_extra_seats(node)
	_place_riders(place_id)
	_settle_top(place_id, asset_id != ORIGINAL and decor_rule == "move")
	var seat: Seat = node.get_node_or_null(Seat.NODE_NAME) as Seat
	if seat != null:
		seat.refresh()


## The chosen model's main flat top in the place's own space: the height with
## the most upward-facing area (a desk's top, not the lamp modelled on it),
## and that area's outline. No size if no model is chosen.
func _top_surface(node: Node3D) -> AABB:
	var holder: Node3D = node.get_node_or_null(CHOICE_NODE) as Node3D
	if holder == null:
		return AABB()
	var to_place: Transform3D = node.global_transform.affine_inverse()
	var areas: Dictionary = {}
	var outlines: Dictionary = {}
	var triangles: Dictionary = {}
	for found: Node in holder.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = found
		if mesh_instance.mesh == null:
			continue
		var transform: Transform3D = to_place * mesh_instance.global_transform
		var faces: PackedVector3Array = mesh_instance.mesh.get_faces()
		for index: int in range(0, faces.size() - 2, 3):
			var a: Vector3 = transform * faces[index]
			var b: Vector3 = transform * faces[index + 1]
			var c: Vector3 = transform * faces[index + 2]
			var normal: Vector3 = (b - a).cross(c - a)
			var area: float = normal.length() / 2.0
			if area < 0.00001 or absf(normal.normalized().y) < 0.9:
				continue
			var height: int = roundi((a.y + b.y + c.y) / 3.0 * 100.0)
			areas[height] = float(areas.get(height, 0.0)) + area
			var outline: AABB = AABB(a, Vector3.ZERO).expand(b).expand(c)
			outlines[height] = outline if not outlines.has(height) else (outlines[height] as AABB).merge(outline)
			# Packed arrays are values: change a copy and store it back.
			var flat: PackedVector2Array = triangles.get(height, PackedVector2Array())
			flat.append_array([Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)])
			triangles[height] = flat
	var most: float = 0.0
	for height: int in areas:
		if height > 5:
			most = maxf(most, float(areas[height]))
	# A slab's top and underside have the same area: take the highest flat
	# level that is about as big as the biggest one.
	var best: int = -1
	for height: int in areas:
		if height > 5 and float(areas[height]) >= most * 0.6 and height > best:
			best = height
	if best < 0:
		return _bounds_of(holder, holder.transform)
	var top: AABB = outlines[best]
	_last_top_fill = _coverage(top, triangles[best])
	top.position.y = float(best) / 100.0
	top.size.y = 0.0
	return top


## Things on a piece's top. With a chosen model (fit_to_model) the dressing
## slides back onto its top if it would hang over, is pulled in on round tops
## and hides if wider than the top. With any piece, nothing overlaps: the
## loose things standing there (riders: a photo camera, the computer) keep
## their spots and the dressing moves aside along the top, or hides if there
## is no room. Dressing that touches (a laptop's screen and base, a pot and
## its pens) moves as one.
## Dressing thinner than this is a cloth (a table runner).
const CLOTH_HEIGHT: float = 0.02


func _settle_top(place_id: String, fit_to_model: bool) -> void:
	if not has_place(place_id):
		return
	var node: Node3D = place_node(place_id)
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var top: AABB = _top_surface(node) if fit_to_model else AABB(Vector3(-footprint.x / 2.0, footprint.y, -footprint.z / 2.0), Vector3(footprint.x, 0.0, footprint.z))
	if fit_to_model and top.size == Vector3.ZERO:
		return
	if not fit_to_model:
		_last_top_fill = 1.0
	var to_local: Transform3D = node.global_transform.affine_inverse()
	var taken: Array[AABB] = []
	for rider_variant: Variant in _riders.get(place_id, []):
		if is_instance_valid(rider_variant):
			var rider_box: AABB = _box_above(rider_variant as Node3D, to_local, top.position.y)
			if rider_box.size != Vector3.ZERO:
				taken.append(rider_box)
	var queue: Array = _top_clusters(node, to_local, top.position.y)
	while not queue.is_empty():
		var cluster: Array = queue.pop_front()
		var box: AABB = cluster[0]
		var shift: Vector2 = Vector2.ZERO
		if fit_to_model:
			shift = _shift_into(top, box)
			if shift.x == INF:
				# A runner longer than the new top: put away only the flat
				# cloths, and keep the vase that stood on them if it fits.
				var rest: Array = _without_cloths(cluster, to_local, top.position.y)
				if (rest[1] as Array).size() < (cluster[1] as Array).size():
					# Without the cloth the things on it may stand apart.
					queue.append_array(_group_touching(rest[1], to_local, top.position.y))
					continue
			if shift.x == INF:
				_hide_cluster(cluster)
				continue
			shift += _round_top_pull(top, box, shift)
		var moved: AABB = AABB(box.position + Vector3(shift.x, 0.0, shift.y), box.size)
		var free: Variant = _free_spot(top, moved, taken)
		if free == null:
			_hide_cluster(cluster)
			continue
		shift += free as Vector2
		moved.position += Vector3((free as Vector2).x, 0.0, (free as Vector2).y)
		taken.append(moved)
		for member: Node3D in cluster[1]:
			member.position.x += shift.x
			member.position.z += shift.y


## A cluster without its flat cloths (hidden): [box of the rest, the rest].
func _without_cloths(cluster: Array, to_local: Transform3D, top_y: float) -> Array:
	var box: AABB = AABB()
	var rest: Array[Node3D] = []
	for member: Node3D in cluster[1]:
		var member_box: AABB = _box_above(member, to_local, top_y)
		if member_box.size.y < CLOTH_HEIGHT:
			member.visible = false
			continue
		rest.append(member)
		box = member_box if box.size == Vector3.ZERO else box.merge(member_box)
	return [box, rest]


func _hide_cluster(cluster: Array) -> void:
	for member: Node3D in cluster[1]:
		member.visible = false


## The visible dressing on a place's top in touching groups: [box, members].
func _top_clusters(node: Node3D, to_local: Transform3D, top_y: float) -> Array:
	var dressing: Array[Node3D] = []
	for child: Node in node.get_children():
		if not child is Node3D or str(child.get_meta("furniture_part", "")) != "decor" or not (child as Node3D).visible or not child.has_meta("furnish_on_top"):
			continue
		dressing.append(child as Node3D)
	return _group_touching(dressing, to_local, top_y)


## Groups things into touching clusters: [box, members].
func _group_touching(things: Array, to_local: Transform3D, top_y: float) -> Array:
	var clusters: Array = []
	for thing: Node3D in things:
		var box: AABB = _box_above(thing, to_local, top_y)
		if box.size == Vector3.ZERO:
			continue
		var members: Array[Node3D] = [thing]
		var index: int = 0
		while index < clusters.size():
			var other: AABB = clusters[index][0]
			if _flat_overlap(box.grow(0.02), other):
				box = box.merge(other)
				members.append_array(clusters[index][1])
				clusters.remove_at(index)
				index = 0
				continue
			index += 1
		clusters.append([box, members])
	return clusters


## The outline (place space) of a node's meshes that lie on or above top_y
## (thin cloths count; a
## computer's tower under the desk does not count).
func _box_above(target: Node3D, to_local: Transform3D, top_y: float) -> AABB:
	var result: AABB = AABB()
	var meshes: Array[Node] = target.find_children("*", "MeshInstance3D", true, false)
	if target is MeshInstance3D:
		meshes.append(target)
	for found: Node in meshes:
		var mesh_instance: MeshInstance3D = found
		if mesh_instance.mesh == null or not mesh_instance.is_visible_in_tree():
			continue
		var box: AABB = (to_local * mesh_instance.global_transform) * mesh_instance.get_aabb()
		if box.end.y < top_y - 0.005 or box.position.y < top_y - 0.1:
			continue
		result = box if result.size == Vector3.ZERO else result.merge(box)
	return result


static func _flat_overlap(a: AABB, b: AABB) -> bool:
	return a.position.x < b.end.x and b.position.x < a.end.x and a.position.z < b.end.z and b.position.z < a.end.z


## The smallest move (x, z) along the top's long side that frees a box from
## the taken spots while keeping it on the top; Vector2.ZERO if it is free,
## null if there is no room.
func _free_spot(top: AABB, box: AABB, taken: Array[AABB]) -> Variant:
	var clear: Callable = func(candidate: AABB) -> bool:
		for other: AABB in taken:
			if _flat_overlap(candidate.grow(-0.005), other):
				return false
		return true
	if clear.call(box):
		return Vector2.ZERO
	var axis: int = 0 if top.size.x >= top.size.z else 2
	var options: Array[float] = []
	for other: AABB in taken:
		options.append(other.position[axis] - 0.02 - box.end[axis])
		options.append(other.end[axis] + 0.02 - box.position[axis])
	options.sort_custom(func(a: float, b: float) -> bool: return absf(a) < absf(b))
	for move: float in options:
		var candidate: AABB = box
		candidate.position[axis] += move
		if candidate.position[axis] < top.position[axis] - 0.02 or candidate.end[axis] > top.end[axis] + 0.02:
			continue
		if clear.call(candidate):
			return Vector2(move, 0.0) if axis == 0 else Vector2(0.0, move)
	return null


## How far (x, z) a box must move to lie within top's outline; INF when it
## is wider than the top (a small margin may hang over).
static func _shift_into(top: AABB, box: AABB) -> Vector2:
	var result: Vector2 = Vector2.ZERO
	for axis: int in [0, 2]:
		var low: float = top.position[axis]
		var high: float = top.end[axis]
		if box.size[axis] > (high - low) * OVERHANG + 0.02:
			return Vector2(INF, INF)
		var move: float = 0.0
		if box.position[axis] < low:
			move = low - box.position[axis]
		elif box.end[axis] > high:
			move = high - box.end[axis]
		if axis == 0:
			result.x = move
		else:
			result.y = move
	return result


## How much of an outline a set of flat triangles covers (sampled on a grid;
## layered faces count once).
static func _coverage(outline: AABB, triangles: PackedVector2Array) -> float:
	const STEPS: int = 14
	var inside: int = 0
	for i: int in STEPS:
		for j: int in STEPS:
			var point: Vector2 = Vector2(
				outline.position.x + (float(i) + 0.5) / STEPS * outline.size.x,
				outline.position.z + (float(j) + 0.5) / STEPS * outline.size.z)
			for t: int in range(0, triangles.size() - 2, 3):
				if Geometry2D.point_is_inside_triangle(point, triangles[t], triangles[t + 1], triangles[t + 2]):
					inside += 1
					break
	return float(inside) / float(STEPS * STEPS)


## On a round or oval top (it fills clearly less than its outline) a thing
## near a corner of the outline is pulled in towards the middle until it is
## within the oval.
func _round_top_pull(top: AABB, box: AABB, shift: Vector2) -> Vector2:
	if _last_top_fill > 0.9:
		return Vector2.ZERO
	var centre: Vector2 = Vector2(top.get_center().x, top.get_center().z)
	var spot: Vector2 = Vector2(box.get_center().x, box.get_center().z) + shift
	# A little in from the rim, so nothing stands right on the edge.
	var radii: Vector2 = Vector2(maxf(0.01, top.size.x * 0.42 - box.size.x / 2.0), maxf(0.01, top.size.z * 0.42 - box.size.z / 2.0))
	var offset: Vector2 = spot - centre
	var reach: float = Vector2(offset.x / radii.x, offset.y / radii.y).length()
	if reach <= 1.0:
		return Vector2.ZERO
	return offset / reach - offset


## A chair that stands at a place only while a library model is chosen there
## (the original piece has its own seats, like the picnic table's benches).
## side: -1 behind the table, 1 in front; slot: -1 left, 1 right.
static func add_extra_seat(place: Node3D, asset_id: String, side: int, slot: int) -> void:
	var scene: PackedScene = load(ASSET_CATALOG.scene_path(asset_id)) as PackedScene if ASSET_CATALOG.scene_path(asset_id) != "" else null
	if scene == null:
		push_warning("Extra seat model %s is missing." % asset_id)
		return
	var seat: Node3D = scene.instantiate() as Node3D
	seat.name = "ExtraSeat_%d_%d" % [side + 1, slot + 1]
	seat.set_meta("furniture_part", "extra_seat")
	seat.set_meta("seat_side", side)
	seat.set_meta("seat_slot", slot)
	seat.visible = false
	place.add_child(seat)


## Sets the extra chairs around the chosen model's top: two a side on a long
## table, one a side on a small one, each facing the table.
func _place_extra_seats(node: Node3D) -> void:
	var top: AABB = _top_surface(node)
	if top.size == Vector3.ZERO:
		return
	var centre: Vector3 = top.get_center()
	var two_a_side: bool = top.size.x >= 1.1
	for child: Node in node.get_children():
		if str(child.get_meta("furniture_part", "")) != "extra_seat":
			continue
		var seat: Node3D = child
		var side: int = int(seat.get_meta("seat_side", 1))
		var slot: int = int(seat.get_meta("seat_slot", 0))
		if not two_a_side and slot > 0:
			seat.visible = false
			continue
		var x: float = centre.x + (float(slot) * top.size.x * 0.25 if two_a_side else 0.0)
		var z: float = (top.end.z + 0.18) if side > 0 else (top.position.z - 0.18)
		seat.position = Vector3(x, 0.0, z)
		# Library models face +Z: the chair in front turns round to face the table.
		seat.rotation.y = PI if side > 0 else 0.0


## Marks a loose thing that stands on furniture (its origin's height minus
## bottom is where it touches): it follows the piece chosen under it.
static func add_rider(node: Node3D, bottom: float) -> void:
	node.set_meta("rider_bottom", bottom)
	node.add_to_group(RIDER_GROUP)


func _attach_riders() -> void:
	for rider_node: Node in get_tree().get_nodes_in_group(RIDER_GROUP):
		if not rider_node is Node3D or rider_node.has_meta("rides_on"):
			continue
		var rider: Node3D = rider_node
		var feet: Vector3 = rider.global_position + Vector3(0.0, float(rider.get_meta("rider_bottom", 0.0)), 0.0)
		for place_id: String in place_ids():
			var node: Node3D = place_node(place_id)
			if node == rider or rider.is_ancestor_of(node) or str(kind_rule(place_kind(place_id)).get("decor", "move")) != "move":
				continue
			var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
			var local: Vector3 = node.global_transform.affine_inverse() * feet
			if absf(local.x) <= footprint.x / 2.0 and absf(local.z) <= footprint.z / 2.0 and absf(local.y - footprint.y) <= RIDER_REACH:
				rider.set_meta("rides_on", place_id)
				rider.set_meta("rider_home", rider.global_position)
				var list: Array = _riders.get(place_id, [])
				list.append(rider)
				_riders[place_id] = list
				_fit_collision(place_id)
				_place_riders(place_id)
				_settle_top(place_id, str(_shown.get(place_id, ORIGINAL)) != ORIGINAL and str(kind_rule(place_kind(place_id)).get("decor", "move")) == "move")
				break


## Puts the riders of a place on its shown piece: lifted to its top and kept
## within its outline.
func _place_riders(place_id: String) -> void:
	if not _riders.has(place_id) or not has_place(place_id):
		return
	var node: Node3D = place_node(place_id)
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var top: AABB = _top_surface(node) if str(_shown.get(place_id, ORIGINAL)) != ORIGINAL else AABB()
	var to_local: Transform3D = node.global_transform.affine_inverse()
	for rider_variant: Variant in _riders[place_id]:
		if not is_instance_valid(rider_variant):
			continue
		var rider: Node3D = rider_variant
		var home: Vector3 = rider.get_meta("rider_home") as Vector3
		if top.size == Vector3.ZERO:
			rider.global_position = home
			continue
		var local: Vector3 = to_local * home
		var size: AABB = _bounds_of(rider, Transform3D())
		var half: Vector3 = size.size / 2.0
		var box: AABB = AABB(local - Vector3(half.x, 0.0, half.z), Vector3(size.size.x, 0.0, size.size.z))
		var shift: Vector2 = _shift_into(top, box)
		if shift.x == INF:
			shift = Vector2(top.get_center().x - local.x, top.get_center().z - local.z)
		local += Vector3(shift.x, top.position.y - footprint.y, shift.y)
		rider.global_position = node.global_transform * local


## A place with things standing on it: its block ("Collision", the original
## piece's box) ends at the shown piece's top, so a lower table does not hide
## the camera on it inside the old box.
func _fit_collision(place_id: String) -> void:
	if not _riders.has(place_id):
		return
	var node: Node3D = place_node(place_id)
	var body: StaticBody3D = node.get_node_or_null("Collision") as StaticBody3D
	if body == null:
		return
	var holder: CollisionShape3D = body.get_child(0) as CollisionShape3D if body.get_child_count() > 0 else null
	if holder == null or not holder.shape is BoxShape3D:
		return
	if not body.has_meta("furnish_home_size"):
		holder.shape = holder.shape.duplicate()
		body.set_meta("furnish_home_size", (holder.shape as BoxShape3D).size)
		body.set_meta("furnish_home_y", body.position.y)
	var size: Vector3 = body.get_meta("furnish_home_size")
	var height: float = size.y
	if str(_shown.get(place_id, ORIGINAL)) != ORIGINAL:
		height = maxf(0.05, _top_surface(node).position.y)
	(holder.shape as BoxShape3D).size = Vector3(size.x, height, size.z)
	body.position.y = float(body.get_meta("furnish_home_y")) - size.y / 2.0 + height / 2.0


## The place a rider stands on ("" if none).
func rider_place(rider: Node3D) -> String:
	return str(rider.get_meta("rides_on", "")) if is_instance_valid(rider) else ""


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
	_add_wardrobe_doors(holder, object, asset_id)
	return bounds.size.y * scale.y


## A wardrobe model whose door leaves were kept apart (the asset's "doors"):
## a frame in the model's own space (origin bottom centre, front +Z) with a
## hinge per leaf. The leaves stay hidden; the wardrobe screen shows them,
## hides the model ("carcass") and swings them open.
func _add_wardrobe_doors(holder: Node3D, object: Node3D, asset_id: String) -> void:
	var entry: Dictionary = ASSET_CATALOG.get_entry(asset_id)
	var doors: Dictionary = entry.get("doors", {})
	var size: Array = entry.get("size_m", [])
	if doors.is_empty() or size.size() < 3 or not ResourceLoader.exists(str(doors.get("res_path", ""))):
		return
	var scene: PackedScene = load(str(doors["res_path"])) as PackedScene
	if scene == null:
		return
	var swings: Array = doors.get("swing", [])
	var frame: Node3D = Node3D.new()
	frame.name = "WardrobeFrame"
	frame.transform = object.transform
	frame.set_meta("wardrobe_size", Vector3(float(size[0]), float(size[2]), float(size[1])))
	frame.set_meta("carcass", object)
	holder.add_child(frame)
	var leaves: Node3D = scene.instantiate() as Node3D
	var found: Array[Node] = leaves.find_children("Door*", "MeshInstance3D", true, false)
	found.sort_custom(func(a: Node, b: Node) -> bool: return String(a.name).naturalnocasecmp_to(String(b.name)) < 0)
	for index: int in found.size():
		var leaf: MeshInstance3D = found[index]
		# The leaf's node sits at its hinge.
		var at: Transform3D = Transform3D.IDENTITY
		var walk: Node = leaf
		while walk != leaves and walk is Node3D:
			at = (walk as Node3D).transform * at
			walk = walk.get_parent()
		var hinge: Node3D = Node3D.new()
		hinge.name = "DoorHinge%d" % index
		hinge.position = at.origin
		hinge.set_meta("swing", float(swings[index]) if index < swings.size() else 1.0)
		hinge.set_meta("model_door", true)
		hinge.visible = false
		frame.add_child(hinge)
		leaf.owner = null
		leaf.get_parent().remove_child(leaf)
		leaf.transform = Transform3D(at.basis, Vector3.ZERO)
		hinge.add_child(leaf)
	leaves.free()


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
