extends RefCounted
class_name VillaFurniture

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")

const _RUG_IDS: Array[String] = ["rug_living", "rug_master"]
const _OPEN_IDS: Array[String] = ["shower_base"]
const MODEL_DIR: String = "res://assets/models/kaykit_furniture/"
## Layout id (or id prefix ending in "*") -> KayKit Furniture Bits model (CC0).
## Pieces not listed (kitchen, wardrobes, bathroom, bookshelf) stay procedural.
const MODEL_FOR_ID: Dictionary = {
	"sofa": "couch_pillows",
	"armchair_*": "armchair_pillows",
	"reading_armchair": "armchair_pillows",
	"coffee_table": "table_low",
	"dining_table": "table_medium_long",
	"balcony_table": "table_small",
	"chair_d*": "chair_A_wood",
	"desk_chair": "chair_B_wood",
	"balcony_chair*": "chair_B_wood",
	"stool*": "chair_stool_wood",
	"plant_l1": "cactus_medium_A",
	"plant_l2": "cactus_medium_B",
	"bed_master": "bed_double_A",
	"nightstand_*": "cabinet_small",
	"sideboard": "cabinet_medium",
	"shoe_bench": "cabinet_medium",
	"hall_console": "cabinet_medium",
	"desk": "table_medium",
	"desk_*": "table_medium",
	"rug_living": "rug_rectangle_stripes_A",
	"rug_master": "rug_oval_A",
	"bed_girl": "bed_double_B",
	"bed_boy": "bed_double_A",
	"rug_girl": "rug_oval_B",
	"dresser_*": "cabinet_medium",
	"chair_master": "chair_B_wood",
	"rug_master_corner": "rug_oval_B",
	"side_table_*": "table_small",
	"plant_master": "cactus_medium_A",
	"plant_hall": "cactus_medium_B",
	"plant_uphall": "cactus_small_B",
	"plant_bath": "cactus_small_A",
	"armchair_girl": "armchair_pillows",
	"chair_girl": "chair_A",
	"chair_boy": "chair_C",
	"lamp_*": "lamp_table",
	"floorlamp_*": "lamp_standing",
	"plant_girl": "cactus_small_A",
	"plant_boy": "cactus_medium_B",
}
const CHAIR_MODEL_HEIGHT: float = 0.9
## Top of the KayKit double bed mattress as a share of the model height (measured).
const BED_MATTRESS_RATIO: float = 0.73
static var _model_cache: Dictionary = {}
## Kinds whose back is turned to the nearest wall of their room automatically.
const _WALL_KINDS: Array[String] = ["nightstand", "cabinet", "wardrobe", "bookshelf", "toilet", "vanity", "media", "console", "bathtub", "shower", "decor", "desk"]
## floor index -> Array of room Rect2 (plan x/y), filled by build().
var _rooms: Dictionary = {}
## furniture id -> {"floor": int, "rect": Rect2}
var _item_rects: Dictionary = {}


func build(parent: Node3D, layout_data: Dictionary) -> void:
	if parent.get_node_or_null("VillaFurniture") != null:
		return
	if not layout_data.get("furniture") is Array:
		push_error("Villa layout is missing its furniture array.")
		return
	var root := Node3D.new()
	root.name = "VillaFurniture"
	parent.add_child(root)
	var floor_height: float = float(layout_data["floor_height"])
	for floor_key: Variant in (layout_data.get("rooms", {}) as Dictionary).keys():
		var rects: Array[Rect2] = []
		for room: Dictionary in layout_data["rooms"][floor_key]:
			if str(room.get("id", "")) in ["void", "stair"]:
				continue
			rects.append(Rect2(float(room["x0"]), float(room["y0"]), float(room["x1"]) - float(room["x0"]), float(room["y1"]) - float(room["y0"])))
		_rooms[int(str(floor_key))] = rects
	for item_variant: Variant in layout_data["furniture"]:
		if item_variant is Dictionary and _valid_item(item_variant):
			var entry: Dictionary = item_variant
			_item_rects[str(entry["id"])] = {
				"floor": int(entry["floor"]),
				"rect": Rect2(float(entry["x0"]), float(entry["y0"]), float(entry["x1"]) - float(entry["x0"]), float(entry["y1"]) - float(entry["y0"])),
			}
	var seen_ids: Dictionary = {}
	for item_variant: Variant in layout_data["furniture"]:
		if not item_variant is Dictionary or not _valid_item(item_variant):
			push_error("Villa layout contains an invalid furniture entry.")
			continue
		var item: Dictionary = item_variant
		var item_id: String = str(item["id"])
		if seen_ids.has(item_id):
			push_error("Villa furniture id '%s' is duplicated." % item_id)
			continue
		seen_ids[item_id] = true
		_build_item(root, item, floor_height)


func _valid_item(item: Dictionary) -> bool:
	for key: String in ["floor", "id", "x0", "y0", "x1", "y1", "height"]:
		if not item.has(key):
			return false
	if not item["id"] is String or str(item["id"]).is_empty():
		return false
	if not item["floor"] is int and not item["floor"] is float:
		return false
	for key: String in ["x0", "y0", "x1", "y1", "height"]:
		if not (item[key] is int or item[key] is float) or not is_finite(float(item[key])):
			return false
	return (
		float(item["x1"]) > float(item["x0"])
		and float(item["y1"]) > float(item["y0"])
		and float(item["height"]) > 0.0
	)


func _build_item(root: Node3D, item: Dictionary, floor_height: float) -> void:
	var item_id: String = str(item["id"])
	var size := Vector3(
		float(item["x1"]) - float(item["x0"]),
		float(item["height"]),
		float(item["y1"]) - float(item["y0"])
	)
	var node := Node3D.new()
	node.name = item_id
	node.position = Vector3(
		(float(item["x0"]) + float(item["x1"])) * 0.5,
		int(item["floor"]) * floor_height + float(item.get("elevation", 0.0)),
		(float(item["y0"]) + float(item["y1"])) * 0.5
	)
	node.add_to_group("villa_furniture")
	node.set_meta("furniture_id", item_id)
	node.set_meta("floor_index", int(item["floor"]))
	node.set_meta("height", size.y)
	root.add_child(node)
	# Furnish (FurniturePlaces) swaps the piece: it needs the facing, the
	# footprint, and which children are the piece and which are dressing on it.
	node.set_meta("back_direction", _back_direction(item_id))
	node.set_meta("footprint", size)
	node.set_meta("wall_direction", _nearest_wall_direction(item_id))
	var first_part: int = node.get_child_count()
	if not _add_model(node, item_id, size):
		_build_procedural(node, item_id, size)
	_tag_children(node, first_part, "base")
	var first_decor: int = node.get_child_count()
	_add_room_decor(node, item_id, size)
	# Pieces made only of "decor" (a coat stand, the kids' shelves, a ball) are
	# the piece itself: they are swapped and coloured like any original.
	_tag_children(node, first_decor, "base" if _kind(item_id) == "decor" else "decor")
	# Window curtains belong to the wall, not to the desk under them; the
	# fridge doors' photo surfaces stay where they are whatever fridge stands there.
	for child: Node in node.get_children():
		if str(child.name).begins_with("Curtain") or child.has_meta("window_curtain") or child is PhotoPlacementSurface:
			child.set_meta("furniture_part", "fixture")
	if bool(item.get("collision", true)) and not item_id.begins_with("rug") and not _OPEN_IDS.has(item_id):
		var collision_height: float = size.y * (0.42 if _kind(item_id) == "plant" else 1.0)
		var collision_scale: float = 0.42 if _kind(item_id) == "plant" else 0.9
		_add_collision(node, Vector3(size.x * collision_scale, collision_height, size.z * collision_scale))


func _tag_children(node: Node3D, from_index: int, part: String) -> void:
	for index: int in range(from_index, node.get_child_count()):
		node.get_child(index).set_meta("furniture_part", part)


static func model_name_for(item_id: String) -> String:
	if MODEL_FOR_ID.has(item_id):
		return str(MODEL_FOR_ID[item_id])
	for key: String in MODEL_FOR_ID.keys():
		if key.ends_with("*") and item_id.begins_with(key.trim_suffix("*")):
			return str(MODEL_FOR_ID[key])
	return ""


## Places the mapped model so it fills the layout footprint and height
## exactly (per-axis fit), turned so its back faces _back_direction().
## Returns false (procedural fallback) when there is no model or it fails to load.
func _add_model(node: Node3D, item_id: String, size: Vector3) -> bool:
	var model_name: String = model_name_for(item_id)
	if model_name == "":
		return false
	var path: String = MODEL_DIR + model_name + ".gltf"
	if not _model_cache.has(path):
		_model_cache[path] = load(path) if ResourceLoader.exists(path) else null
	var scene: PackedScene = _model_cache[path] as PackedScene
	if scene == null:
		push_warning("Furniture model missing: %s (using the simple shape)." % path)
		return false
	var model: Node3D = scene.instantiate() as Node3D
	if model == null:
		return false
	var bounds: AABB = _model_bounds(model, Transform3D())
	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0 or bounds.size.z <= 0.0:
		model.free()
		return false
	var back: Vector3 = _back_direction(item_id)
	var yaw: float = atan2(-back.x, -back.z)
	# After turning 90 degrees the model's X runs along the world Z.
	var turned: bool = absf(sin(yaw)) > 0.5
	var target_x: float = size.z if turned else size.x
	var target_z: float = size.x if turned else size.z
	# Chair heights in the layout are seat heights; the model includes its back.
	var target_height: float = maxf(size.y, CHAIR_MODEL_HEIGHT) if _kind(item_id) == "chair" else size.y
	var scale: Vector3 = Vector3(target_x / bounds.size.x, target_height / bounds.size.y, target_z / bounds.size.z)
	var center: Vector3 = bounds.get_center() * scale
	var holder: Node3D = Node3D.new()
	holder.name = "Model"
	holder.rotation.y = yaw
	node.add_child(holder)
	model.name = model_name
	model.scale = scale
	model.position = Vector3(-center.x, -bounds.position.y * scale.y, -center.z)
	holder.add_child(model)
	return true


func _model_bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var transform: Transform3D = parent_transform * ((node as Node3D).transform if node is Node3D else Transform3D())
	var result: AABB = AABB()
	var has_result: bool = false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		result = transform * (node as MeshInstance3D).get_aabb()
		has_result = true
	for child: Node in node.get_children():
		var child_bounds: AABB = _model_bounds(child, transform)
		if child_bounds.size == Vector3.ZERO:
			continue
		result = child_bounds if not has_result else result.merge(child_bounds)
		has_result = true
	return result


func _build_procedural(node: Node3D, item_id: String, size: Vector3) -> void:
	match _kind(item_id):
		"rug":
			_rug(node, size, item_id)
		"sofa", "armchair":
			_seat(node, size, _back_direction(item_id), item_id == "sofa" or item_id.begins_with("armchair") or item_id == "reading_armchair")
		"table":
			_table(node, size, "wood_plank_light" if item_id != "balcony_table" else "wood_trim")
		"chair":
			_chair(node, size, _back_direction(item_id))
		"stool":
			_stool(node, size)
		"plant":
			_plant(node, size)
		"bed":
			_bed(node, size, _back_direction(item_id))
		"nightstand", "cabinet":
			_cabinet(node, size, item_id == "shoe_bench")
		"wardrobe":
			_wardrobe(node, size, _back_direction(item_id))
		"media":
			_media_unit(node, size, _back_direction(item_id))
		"console":
			_console(node, size, _back_direction(item_id))
		"bench":
			_bench(node, size)
		"vanity":
			_vanity(node, size, _back_direction(item_id), item_id)
		"desk":
			_desk(node, size)
		"bookshelf":
			_bookshelf(node, size, _back_direction(item_id))
		"counter":
			if item_id == "counter_east":
				_kitchen_run(node, size)
			else:
				_counter(node, size, false)
				if item_id == "island":
					_island_dressing(node, size)
		"fridge":
			_fridge(node, size)
		"bathtub":
			_bathtub(node, size, _back_direction(item_id))
		"shower":
			_shower(node, size)
		"toilet":
			_toilet(node, size, _back_direction(item_id))
		"decor":
			pass  # Built entirely in _add_room_decor.
		_:
			_box(node, "Body", Vector3(0.0, size.y * 0.5, 0.0), size * 0.92, "wood_plank_light")


func _kind(item_id: String) -> String:
	if item_id.begins_with("rug"):
		return "rug"
	if item_id in ["shelf_girl", "shelf_boy", "ball_boy", "coat_stand", "towel_stand", "laundry_basket"]:
		return "decor"
	if item_id == "tv_unit":
		return "media"
	if item_id.begins_with("console"):
		return "console"
	if item_id.begins_with("bench"):
		return "bench"
	if item_id == "vanity" or item_id.begins_with("sink"):
		return "vanity"
	if item_id.begins_with("side_table"):
		return "table"
	if item_id.begins_with("dresser"):
		return "cabinet"
	if item_id == "sofa":
		return "sofa"
	if item_id.begins_with("armchair") or item_id == "reading_armchair":
		return "armchair"
	if item_id == "coffee_table" or item_id == "dining_table" or item_id == "balcony_table":
		return "table"
	if item_id.begins_with("chair") or item_id == "desk_chair" or item_id.begins_with("balcony_chair"):
		return "chair"
	if item_id.begins_with("stool"):
		return "stool"
	if item_id.begins_with("plant"):
		return "plant"
	if item_id.begins_with("bed"):
		return "bed"
	if item_id.begins_with("nightstand"):
		return "nightstand"
	if item_id.begins_with("wardrobe"):
		return "wardrobe"
	if item_id.begins_with("desk"):
		return "desk"
	if item_id == "bookshelf":
		return "bookshelf"
	if item_id == "sideboard" or item_id == "shoe_bench" or item_id == "hall_console":
		return "cabinet"
	if item_id.begins_with("counter") or item_id == "island":
		return "counter"
	if item_id == "fridge":
		return "fridge"
	if item_id == "bathtub":
		return "bathtub"
	if item_id == "shower_base":
		return "shower"
	if item_id.begins_with("toilet"):
		return "toilet"
	return "box"


func _back_direction(item_id: String) -> Vector3:
	match item_id:
		"chair_d3", "chair_d4", "bed_master", "armchair_e", "armchair_uphall":
			return Vector3(0.0, 0.0, 1.0)
		"sofa", "balcony_chair2", "bed_boy", "chair_boy", "chair_master":
			return Vector3(1.0, 0.0, 0.0)
		"balcony_chair1", "bed_girl", "armchair_girl", "chair_girl", "shelf_girl":
			return Vector3(-1.0, 0.0, 0.0)
		# The kitchen run and the fridge stand against the east wall and face
		# west; the island's seating side (the back of its models) faces the
		# stools in the south.
		"counter_east", "fridge":
			return Vector3(1.0, 0.0, 0.0)
		"island":
			return Vector3(0.0, 0.0, 1.0)
		_:
			if _kind(item_id) in _WALL_KINDS:
				return _nearest_wall_direction(item_id)
			return Vector3(0.0, 0.0, -1.0)


## Direction (world X/Z) from a piece to the closest wall of the room it stands in.
func _nearest_wall_direction(item_id: String) -> Vector3:
	if not _item_rects.has(item_id):
		return Vector3(0.0, 0.0, -1.0)
	var entry: Dictionary = _item_rects[item_id]
	var rect: Rect2 = entry["rect"]
	var center: Vector2 = rect.get_center()
	var best: Rect2 = Rect2()
	for room: Rect2 in _rooms.get(entry["floor"], []):
		if room.has_point(center) and (best.size == Vector2.ZERO or room.get_area() < best.get_area()):
			best = room
	if best.size == Vector2.ZERO:
		return Vector3(0.0, 0.0, -1.0)
	# [gap to the wall, direction, length of the piece's side facing that wall]
	var gaps: Array = [
		[rect.position.x - best.position.x, Vector3(-1.0, 0.0, 0.0), rect.size.y],
		[best.end.x - rect.end.x, Vector3(1.0, 0.0, 0.0), rect.size.y],
		[rect.position.y - best.position.y, Vector3(0.0, 0.0, -1.0), rect.size.x],
		[best.end.y - rect.end.y, Vector3(0.0, 0.0, 1.0), rect.size.x],
	]
	# In a corner (two walls equally close) the long side goes to the wall,
	# so a wardrobe's doors face the room and not the side wall.
	gaps.sort_custom(func(a: Array, b: Array) -> bool:
		if absf(float(a[0]) - float(b[0])) < 0.03:
			return float(a[2]) > float(b[2])
		return float(a[0]) < float(b[0]))
	return gaps[0][1]


## Holder turned like the models: in its local frame the back is -Z, the front
## +Z, and the returned Vector3 is the local (width, height, depth).
func _oriented(node: Node3D, size: Vector3, back: Vector3) -> Array:
	var holder: Node3D = Node3D.new()
	holder.name = "Body"
	holder.rotation.y = atan2(-back.x, -back.z)
	node.add_child(holder)
	var turned: bool = absf(back.x) > 0.5
	return [holder, Vector3(size.z if turned else size.x, size.y, size.x if turned else size.z)]


func _rug(node: Node3D, size: Vector3, item_id: String = "") -> void:
	var colours: Dictionary = {
		"rug_boy": ["charcoal", "rug_dark_pattern"], "rug_bath": ["bath_mat", "bath_mat_stripe"],
		"rug_hall_entry": ["terracotta", "linen"], "rug_hall_e": ["terracotta", "linen"], "rug_uphall": ["sage", "linen"],
	}
	var pair: Array = colours.get(item_id, ["rug", "rug_accent"])
	_box(node, "Rug", Vector3(0.0, size.y * 0.35, 0.0), Vector3(size.x, size.y * 0.55, size.z), str(pair[0]))
	_box(
		node,
		"RugCenter",
		Vector3(0.0, size.y * 0.72, 0.0),
		Vector3(size.x * 0.78, size.y * 0.28, size.z * 0.78),
		str(pair[1])
	)
	if item_id == "rug_boy":
		_box(node, "RugInner", Vector3(0.0, size.y * 0.9, 0.0), Vector3(size.x * 0.6, size.y * 0.1, size.z * 0.6), "charcoal")


func _seat(node: Node3D, size: Vector3, back: Vector3, armed: bool) -> void:
	var depth_on_x: bool = absf(back.x) > 0.5
	var width: float = size.z if depth_on_x else size.x
	var depth: float = size.x if depth_on_x else size.z
	var seat_size := Vector3(depth * 0.62, size.y * 0.34, width * 0.74) if depth_on_x else Vector3(width * 0.74, size.y * 0.34, depth * 0.62)
	var back_size := Vector3(depth * 0.16, size.y * 0.58, width * 0.9) if depth_on_x else Vector3(width * 0.9, size.y * 0.58, depth * 0.16)
	_box(node, "Seat", -back * depth * 0.08 + Vector3.UP * size.y * 0.3, seat_size, "sofa")
	_box(node, "Backrest", back * depth * 0.38 + Vector3.UP * size.y * 0.62, back_size, "sofa_shadow")
	_box(node, "Cushion", -back * depth * 0.08 + Vector3.UP * size.y * 0.5, seat_size * Vector3(0.72, 0.22, 0.72), "linen")
	if not armed:
		return
	var side := Vector3(0.0, 0.0, 1.0) if depth_on_x else Vector3(1.0, 0.0, 0.0)
	var arm_size := Vector3(depth * 0.7, size.y * 0.42, width * 0.12) if depth_on_x else Vector3(width * 0.12, size.y * 0.42, depth * 0.7)
	_box(node, "ArmLeft", side * width * 0.42 + Vector3.UP * size.y * 0.4, arm_size, "fabric")
	_box(node, "ArmRight", -side * width * 0.42 + Vector3.UP * size.y * 0.4, arm_size, "fabric")


func _table(node: Node3D, size: Vector3, top_material: String) -> void:
	var top_height: float = minf(0.06, size.y * 0.16)
	_box(node, "Tabletop", Vector3(0.0, size.y - top_height * 0.5, 0.0), Vector3(size.x, top_height, size.z), top_material)
	var leg_height: float = size.y - top_height
	var leg: float = minf(0.07, minf(size.x, size.z) * 0.18)
	var inset_x: float = size.x * 0.5 - leg * 0.8
	var inset_z: float = size.z * 0.5 - leg * 0.8
	var index: int = 0
	for x_sign: float in [-1.0, 1.0]:
		for z_sign: float in [-1.0, 1.0]:
			_box(
				node,
				"Leg%d" % index,
				Vector3(x_sign * inset_x, leg_height * 0.5, z_sign * inset_z),
				Vector3(leg, leg_height, leg),
				"wood_trim"
			)
			index += 1


func _chair(node: Node3D, size: Vector3, back: Vector3) -> void:
	var depth_on_x: bool = absf(back.x) > 0.5
	var width: float = size.z if depth_on_x else size.x
	var depth: float = size.x if depth_on_x else size.z
	var leg: float = minf(0.045, minf(width, depth) * 0.16)
	var seat_height: float = size.y * 0.62
	var index: int = 0
	for x_sign: float in [-1.0, 1.0]:
		for z_sign: float in [-1.0, 1.0]:
			_box(
				node,
				"Leg%d" % index,
				Vector3(x_sign * size.x * 0.28, seat_height * 0.45, z_sign * size.z * 0.28),
				Vector3(leg, seat_height * 0.9, leg),
				"wood_trim"
			)
			index += 1
	var seat_size := Vector3(depth * 0.86, size.y * 0.1, width * 0.86) if depth_on_x else Vector3(width * 0.86, size.y * 0.1, depth * 0.86)
	_box(node, "Seat", Vector3(0.0, seat_height, 0.0), seat_size, "ochre")
	var back_size := Vector3(depth * 0.1, size.y * 0.34, width * 0.7) if depth_on_x else Vector3(width * 0.7, size.y * 0.34, depth * 0.1)
	_box(node, "Backrest", back * depth * 0.38 + Vector3.UP * (size.y * 0.8), back_size, "wood_plank_light")


func _stool(node: Node3D, size: Vector3) -> void:
	_table(node, size, "wood_plank_dark")
	_box(node, "SeatPad", Vector3(0.0, size.y * 0.94, 0.0), Vector3(size.x * 0.72, size.y * 0.1, size.z * 0.72), "fabric")


func _plant(node: Node3D, size: Vector3) -> void:
	var pot_height: float = size.y * 0.38
	var radius: float = minf(size.x, size.z) * 0.34
	_cylinder(node, "Pot", Vector3(0.0, pot_height * 0.5, 0.0), radius, pot_height, "terracotta")
	_cylinder(node, "Soil", Vector3(0.0, pot_height * 0.92, 0.0), radius * 0.72, pot_height * 0.08, "wood_plank_dark")
	var crown: float = pot_height + (size.y - pot_height) * 0.48
	_sphere(node, "Leaves", Vector3(0.0, crown, 0.0), Vector3(radius * 1.7, (size.y - pot_height) * 0.7, radius * 1.7), "leaf")
	_sphere(node, "LeavesLight", Vector3(radius * 0.35, crown + radius * 0.15, 0.0), Vector3(radius, radius * 0.8, radius), "leaf_light")


func _bed(node: Node3D, size: Vector3, head: Vector3) -> void:
	var depth_on_x: bool = absf(head.x) > 0.5
	var depth: float = size.x if depth_on_x else size.z
	_box(node, "Frame", Vector3(0.0, size.y * 0.28, 0.0), Vector3(size.x, size.y * 0.5, size.z), "wood_trim")
	var mattress := Vector3(size.x * 0.78, size.y * 0.32, size.z * 0.88) if depth_on_x else Vector3(size.x * 0.88, size.y * 0.32, size.z * 0.78)
	_box(node, "Mattress", -head * depth * 0.04 + Vector3.UP * size.y * 0.62, mattress, "linen")
	var pillow := Vector3(size.x * 0.16, size.y * 0.16, size.z * 0.42) if depth_on_x else Vector3(size.x * 0.42, size.y * 0.16, size.z * 0.16)
	_box(node, "Pillow", head * depth * 0.32 + Vector3.UP * size.y * 0.78, pillow, "linen_shadow")


func _cabinet(node: Node3D, size: Vector3, low_bench: bool) -> void:
	_box(node, "Carcass", Vector3(0.0, size.y * 0.46, 0.0), size * Vector3(0.94, 0.88, 0.94), "wood_plank_light")
	_box(node, "Top", Vector3(0.0, size.y * 0.95, 0.0), Vector3(size.x, size.y * 0.08, size.z), "wood_trim")
	if low_bench:
		_box(node, "Cushion", Vector3(0.0, size.y * 0.86, 0.0), Vector3(size.x * 0.84, size.y * 0.12, size.z * 0.72), "fabric")


func _desk(node: Node3D, size: Vector3) -> void:
	_table(node, size, "wood_plank_light")
	_box(node, "Drawer", Vector3(0.0, size.y * 0.62, size.z * 0.18), Vector3(size.x * 0.42, size.y * 0.22, size.z * 0.5), "wood_trim")


func _counter(node: Node3D, size: Vector3, with_sink: bool) -> void:
	_box(node, "Base", Vector3(0.0, size.y * 0.42, 0.0), Vector3(size.x * 0.94, size.y * 0.78, size.z * 0.94), "wood_plank_light")
	_box(node, "Top", Vector3(0.0, size.y * 0.93, 0.0), Vector3(size.x, size.y * 0.1, size.z), "tile")
	if with_sink:
		_box(node, "Basin", Vector3(0.0, size.y * 0.9, 0.0), Vector3(size.x * 0.46, size.y * 0.08, size.z * 0.28), "ceramic")


## Hand-made details for the children's rooms, added on top of the model
## or simple shape of a layout piece. Local space: origin on the floor (or
## the elevation) at the footprint centre; X/Z follow the world axes.
func _add_room_decor(node: Node3D, item_id: String, size: Vector3) -> void:
	match item_id:
		"bed_girl":
			# Pink duvet with a lighter band, pink pillows and a teddy bear.
			var mattress: float = size.y * BED_MATTRESS_RATIO
			_box(node, "Duvet", Vector3(size.x * 0.12, mattress + 0.015, 0.0), Vector3(size.x * 0.74, 0.04, size.z * 0.97), "pink_fabric")
			_box(node, "DuvetBand", Vector3(size.x * 0.3, mattress + 0.04, 0.0), Vector3(size.x * 0.16, 0.02, size.z * 0.98), "pink_light")
			for side: float in [-0.22, 0.22]:
				_box(node, "Pillow", Vector3(-size.x * 0.36, mattress + 0.06, side * size.z), Vector3(0.24, 0.12, 0.44), "pink_light")
			_teddy(node, Vector3(-size.x * 0.2, mattress + 0.03, 0.0), 1.0)
		"bed_boy":
			var mattress: float = size.y * BED_MATTRESS_RATIO
			_box(node, "Duvet", Vector3(-size.x * 0.12, mattress + 0.015, 0.0), Vector3(size.x * 0.74, 0.04, size.z * 0.97), "navy_fabric")
			for side: float in [-0.22, 0.22]:
				_box(node, "Pillow", Vector3(size.x * 0.36, mattress + 0.06, side * size.z), Vector3(0.24, 0.12, 0.44), "charcoal")
		"desk_girl":
			# Vanity: oval-ish mirror with bulbs on the wall side (+X), make-up bits.
			var wall_x: float = size.x / 2.0 - 0.03
			_box(node, "MirrorFrame", Vector3(wall_x, size.y + 0.5, 0.15), Vector3(0.03, 0.72, 0.56), "white_paint")
			_box(node, "Mirror", Vector3(wall_x - 0.02, size.y + 0.5, 0.15), Vector3(0.01, 0.64, 0.48), "mirror")
			for index: int in range(8):
				var angle: float = TAU * float(index) / 8.0
				_ball(node, "MirrorBulb", Vector3(wall_x - 0.03, size.y + 0.5 + sin(angle) * 0.38, 0.15 + cos(angle) * 0.31), 0.025, "lamp_glow")
			for bit: Array in [[Vector3(-0.15, 0.05, -0.35), 0.03, "pink_fabric"], [Vector3(-0.1, 0.06, -0.25), 0.025, "white_paint"], [Vector3(-0.2, 0.05, -0.2), 0.035, "pink_light"]]:
				_cylinder(node, "MakeUp", Vector3(0.0, size.y, 0.0) + (bit[0] as Vector3), float(bit[1]), 0.1, str(bit[2]))
		"desk_boy":
			# Open laptop (lit screen) facing the chair on the room side (+X), and a desk lamp.
			_box(node, "LaptopBase", Vector3(0.06, size.y + 0.012, 0.2), Vector3(0.27, 0.018, 0.38), "laptop_silver")
			_box(node, "Keyboard", Vector3(0.05, size.y + 0.022, 0.2), Vector3(0.14, 0.004, 0.32), "charcoal")
			var lid: Node3D = Node3D.new()
			lid.name = "LaptopLid"
			lid.position = Vector3(-0.075, size.y + 0.02, 0.2)
			lid.rotation.z = -0.32
			node.add_child(lid)
			_box(lid, "LidShell", Vector3(-0.008, 0.13, 0.0), Vector3(0.014, 0.26, 0.38), "laptop_silver")
			_box(lid, "LidScreen", Vector3(0.002, 0.135, 0.0), Vector3(0.006, 0.22, 0.34), "screen_on")
			_cylinder(node, "DeskLampBase", Vector3(-0.25, size.y + 0.01, -0.5), 0.07, 0.02, "charcoal")
			_box(node, "DeskLampArm", Vector3(-0.25, size.y + 0.22, -0.5), Vector3(0.02, 0.42, 0.02), "charcoal")
			_cylinder(node, "DeskLampShade", Vector3(-0.17, size.y + 0.42, -0.5), 0.07, 0.11, "charcoal")
			_books(node, Vector3(-0.3, size.y, 0.45), 0.2, ["book_blue", "book_rust", "charcoal"], false)
		"desk_master":
			# Writing desk: table lamp, a stack of books, a vase with flowers and a notebook.
			_table_lamp(node, Vector3(-size.x * 0.2, size.y, -size.z * 0.36), "linen")
			_box(node, "BookStack", Vector3(-size.x * 0.15, size.y + 0.03, size.z * 0.3), Vector3(0.22, 0.06, 0.3), "book_sage")
			_box(node, "BookStack2", Vector3(-size.x * 0.15, size.y + 0.08, size.z * 0.3), Vector3(0.2, 0.04, 0.27), "book_cream")
			_vase(node, Vector3(-size.x * 0.25, size.y, size.z * 0.05), "ceramic_white", "flower_pink")
			_box(node, "Notebook", Vector3(size.x * 0.12, size.y + 0.006, -size.z * 0.05), Vector3(0.21, 0.012, 0.3), "book_rust")
		"desk":
			# Study desk under the window: brass desk lamp, open laptop, books,
			# pen pot, a waste-paper basket and curtains on the window above.
			_table_lamp(node, Vector3(-size.x * 0.43, size.y, 0.05), "linen")
			_box(node, "LaptopBase", Vector3(0.82, size.y + 0.008, -0.06), Vector3(0.34, 0.016, 0.24), "metal_dark")
			var screen: MeshInstance3D = MeshInstance3D.new()
			screen.name = "LaptopScreen"
			var screen_mesh: BoxMesh = BoxMesh.new()
			screen_mesh.size = Vector3(0.34, 0.23, 0.01)
			screen.mesh = screen_mesh
			screen.material_override = HOUSE_MATERIALS.get_material("screen")
			screen.position = Vector3(0.82, size.y + 0.12, 0.07)
			screen.rotation.x = -0.25
			node.add_child(screen)
			_books(node, Vector3(size.x * 0.4, size.y, 0.0), 0.2, ["book_rust", "book_sage", "book_blue"], true)
			_cylinder(node, "PenPot", Vector3(-0.95, size.y + 0.05, 0.2), 0.035, 0.1, "ceramic")
			for pen: int in range(3):
				_box(node, "Pen", Vector3(-0.95 + 0.012 * float(pen - 1), size.y + 0.13, 0.2), Vector3(0.008, 0.12, 0.008), "charcoal" if pen != 1 else "gold")
			_cylinder(node, "WasteBasket", Vector3(size.x * 0.42, 0.14, -0.1), 0.12, 0.28, "wood_trim")
			_add_window_curtains(node, Vector3(0.0, 0.0, size.z / 2.0 + 0.05), 1.6)
		"side_table_study":
			_books(node, Vector3(-0.12, size.y, -0.06), 0.2, ["book_cream", "book_rust", "book_sage"], true)
			_cylinder(node, "Mug", Vector3(0.1, size.y + 0.05, 0.08), 0.04, 0.1, "ceramic_white")
			_box(node, "Glasses", Vector3(0.08, size.y + 0.006, -0.1), Vector3(0.12, 0.012, 0.04), "charcoal")
		"dresser_study":
			# A globe and a small plant on the filing cabinet.
			_cylinder(node, "GlobeFoot", Vector3(-0.05, size.y + 0.015, -0.12), 0.07, 0.03, "gold")
			_box(node, "GlobeStem", Vector3(-0.05, size.y + 0.12, -0.12), Vector3(0.012, 0.18, 0.012), "gold")
			_ball(node, "Globe", Vector3(-0.05, size.y + 0.24, -0.12), 0.13, "globe")
			_vase(node, Vector3(0.05, size.y, 0.18), "terracotta", "leaf")
		"console_hall0":
			_table_lamp(node, Vector3(-size.x * 0.32, size.y, 0.0), "linen")
			_vase(node, Vector3(size.x * 0.3, size.y, 0.0), "ceramic", "leaf")
			_cylinder(node, "KeyBowl", Vector3(0.0, size.y + 0.03, 0.0), 0.12, 0.05, "ceramic_white")
		"hall_console":
			_vase(node, Vector3(0.0, size.y, -size.z * 0.3), "ceramic_white", "flower_pink")
		"dresser_master":
			_box(node, "JewelryBox", Vector3(0.0, size.y + 0.05, size.z * 0.25), Vector3(0.18, 0.1, 0.26), "wood_trim")
			_vase(node, Vector3(0.0, size.y, -size.z * 0.25), "ceramic_white", "flower_pink")
			_cylinder(node, "Candle", Vector3(0.05, size.y + 0.06, 0.0), 0.04, 0.12, "linen")
		"side_table_uphall":
			_books(node, Vector3(-0.08, size.y, -0.12), 0.24, ["book_rust", "book_sage", "book_cream"], true)
			_cylinder(node, "Mug", Vector3(0.1, size.y + 0.05, 0.1), 0.04, 0.1, "ceramic_white")
		"nightstand_l", "nightstand_r":
			_box(node, "Book", Vector3(0.05, size.y + 0.02, 0.0), Vector3(0.16, 0.035, 0.22), "book_blue")
		"coat_stand":
			_cylinder(node, "Base", Vector3(0.0, 0.02, 0.0), 0.2, 0.04, "metal_dark")
			_cylinder(node, "Pole", Vector3(0.0, size.y / 2.0, 0.0), 0.025, size.y, "wood_trim")
			for hook: int in range(4):
				var angle: float = TAU * float(hook) / 4.0 + 0.4
				_box(node, "Hook", Vector3(cos(angle) * 0.1, size.y - 0.08, sin(angle) * 0.1), Vector3(0.18, 0.02, 0.02), "wood_trim")
			_box(node, "Coat", Vector3(0.12, size.y - 0.45, 0.0), Vector3(0.1, 0.75, 0.38), "navy_fabric")
			_box(node, "Scarf", Vector3(-0.1, size.y - 0.33, 0.05), Vector3(0.06, 0.48, 0.12), "ochre")
			_sphere(node, "Hat", Vector3(0.0, size.y + 0.04, -0.08), Vector3(0.26, 0.1, 0.26), "rug")
		"towel_stand":
			# Free-standing towel ladder with two folded towels.
			for side: float in [-1.0, 1.0]:
				_box(node, "Rail", Vector3(side * size.x * 0.42, size.y / 2.0, 0.0), Vector3(0.03, size.y, 0.03), "wood_plank_light")
			for rung: int in range(4):
				_box(node, "Rung", Vector3(0.0, 0.25 + float(rung) * 0.22, 0.0), Vector3(size.x * 0.84, 0.02, 0.02), "wood_plank_light")
			_box(node, "Towel", Vector3(0.0, 0.62, 0.0), Vector3(size.x * 0.7, 0.4, 0.05), "bath_mat")
			_box(node, "Towel2", Vector3(0.0, 0.88, 0.0), Vector3(size.x * 0.6, 0.3, 0.058), "pink_light")
		"laundry_basket":
			_cylinder(node, "Basket", Vector3(0.0, size.y * 0.45, 0.0), size.x * 0.45, size.y * 0.9, "wicker")
			_cylinder(node, "Lid", Vector3(0.0, size.y * 0.92, 0.0), size.x * 0.47, 0.04, "wicker")
		"toilet_wc", "toilet":
			# Toilet roll on a holder beside the toilet.
			var side: Vector3 = Vector3(0.0, 0.0, 1.0) if absf(_back_direction(item_id).x) > 0.5 else Vector3(1.0, 0.0, 0.0)
			_cylinder(node, "PaperRoll", side * (maxf(size.x, size.z) * 0.62) + Vector3(0.0, 0.7, 0.0), 0.055, 0.1, "white_paint")
		"shelf_girl":
			# Three floating white shelves with books, a plant and a small bear.
			for level: int in range(3):
				var y: float = float(level) * 0.4
				_box(node, "FloatingShelf", Vector3(0.0, y, 0.0), Vector3(size.x, 0.03, size.z), "white_paint")
			_books(node, Vector3(0.0, 0.015, -size.z * 0.3), size.z * 0.4, ["pink_fabric", "book_cream", "pink_light", "book_blue"])
			_cylinder(node, "ShelfPot", Vector3(0.0, 0.46, size.z * 0.25), 0.05, 0.09, "white_paint")
			_ball(node, "ShelfPlant", Vector3(0.0, 0.55, size.z * 0.25), 0.07, "leaf_light")
			_teddy(node, Vector3(0.0, 0.815, -size.z * 0.2), 0.6)
		"shelf_boy":
			# Low black cube shelf with books, boxes and a trophy.
			# Open cubbies facing the room (+Z): a frame of panels, not a
			# solid block, so the books and the box inside show.
			const PANEL: float = 0.025
			_box(node, "ShelfTop", Vector3(0.0, size.y - PANEL / 2.0, 0.0), Vector3(size.x, PANEL, size.z), "charcoal")
			_box(node, "ShelfBottom", Vector3(0.0, 0.05, 0.0), Vector3(size.x, PANEL, size.z), "charcoal")
			_box(node, "ShelfPlinth", Vector3(0.0, 0.02, -0.02), Vector3(size.x - 0.04, 0.04, size.z - 0.06), "charcoal")
			_box(node, "ShelfMiddle", Vector3(0.0, 0.07 + size.y * 0.44, 0.0), Vector3(size.x - PANEL, PANEL, size.z), "charcoal")
			_box(node, "ShelfBack", Vector3(0.0, size.y / 2.0, -size.z / 2.0 + 0.01), Vector3(size.x, size.y, 0.02), "wood_plank_dark")
			for side: float in [-1.0, 1.0]:
				_box(node, "ShelfSide", Vector3(side * (size.x / 2.0 - PANEL / 2.0), size.y / 2.0, 0.0), Vector3(PANEL, size.y, size.z), "charcoal")
				_box(node, "ShelfDivider", Vector3(side * size.x / 6.0, size.y / 2.0, 0.0), Vector3(PANEL, size.y - PANEL, size.z), "charcoal")
			_books(node, Vector3(-size.x / 3.0, 0.07 + size.y * 0.02, -0.02), size.x * 0.22, ["book_blue", "book_cream", "charcoal", "book_rust"], true)
			_box(node, "StorageBox", Vector3(size.x / 3.0, 0.07 + size.y * 0.2, -0.02), Vector3(size.x / 3.0 - 0.1, size.y * 0.34, size.z - 0.1), "navy_fabric")
			_cylinder(node, "TrophyBase", Vector3(size.x * 0.3, size.y + 0.03, 0.0), 0.05, 0.06, "charcoal")
			_cylinder(node, "TrophyCup", Vector3(size.x * 0.3, size.y + 0.14, 0.0), 0.04, 0.14, "ochre")
			_cylinder(node, "Speaker", Vector3(-size.x * 0.3, size.y + 0.1, 0.0), 0.07, 0.2, "charcoal")
		"ball_boy":
			_ball(node, "Football", Vector3(0.0, size.y / 2.0, 0.0), size.y / 2.0, "white_paint")
			for patch: Vector3 in [Vector3(0, 1, 0), Vector3(0.8, 0.3, 0.5), Vector3(-0.8, 0.3, 0.5), Vector3(0, 0.3, -0.95), Vector3(0.5, -0.6, 0.6), Vector3(-0.5, -0.6, -0.6)]:
				_ball(node, "Patch", Vector3(0.0, size.y / 2.0, 0.0) + patch.normalized() * size.y * 0.45, size.y * 0.12, "charcoal")


func _teddy(node: Node3D, base: Vector3, scale_factor: float) -> void:
	var s: float = scale_factor
	_ball(node, "TeddyBody", base + Vector3(0.0, 0.1, 0.0) * s, 0.1 * s, "plush")
	_ball(node, "TeddyHead", base + Vector3(0.0, 0.25, 0.0) * s, 0.075 * s, "plush")
	for side: float in [-1.0, 1.0]:
		_ball(node, "TeddyEar", base + Vector3(0.0, 0.31, side * 0.055) * s, 0.028 * s, "plush")
		_ball(node, "TeddyArm", base + Vector3(0.0, 0.12, side * 0.1) * s, 0.04 * s, "plush")
	_ball(node, "TeddyNose", base + Vector3(0.065, 0.24, 0.0) * s, 0.02 * s, "pink_light")


## A row of upright books along Z (or along X with along_x).
func _books(node: Node3D, start: Vector3, span: float, materials: Array, along_x: bool = false) -> void:
	var count: int = 7
	var step: float = span / float(count)
	for index: int in range(count):
		var height: float = 0.18 + 0.05 * float(index % 3)
		var offset: float = float(index) * step
		var center: Vector3 = start + (Vector3(offset, height / 2.0, 0.0) if along_x else Vector3(0.0, height / 2.0, offset))
		var book_size: Vector3 = Vector3(step * 0.85, height, 0.16) if along_x else Vector3(0.16, height, step * 0.85)
		_box(node, "Book", center, book_size, str(materials[index % materials.size()]))


## The kitchen along the east wall (front faces -X, length along Z):
## cabinets with doors, oven under the hob, sink with tap, tiled splashback,
## extractor hood, wall cabinets and a few things on the worktop.
func _kitchen_run(node: Node3D, size: Vector3) -> void:
	var depth: float = size.x
	var length: float = size.z
	var top: float = size.y
	var front: float = -depth / 2.0
	var back: float = depth / 2.0
	var bays: int = int(length / 0.6)
	var bay: float = length / float(bays)
	# The hob/oven and the sink sit exactly on a bay so no door overlaps them.
	var hob_z: float = -length / 2.0 + (float(int(bays * 0.35)) + 0.5) * bay
	var sink_z: float = length * 0.28
	_box(node, "Plinth", Vector3(0.02, 0.05, 0.0), Vector3(depth - 0.06, 0.1, length - 0.02), "wood_trim")
	_box(node, "Base", Vector3(0.0, (top - 0.04) / 2.0 + 0.05, 0.0), Vector3(depth - 0.02, top - 0.14, length - 0.02), "wood_plank_light")
	_box(node, "Worktop", Vector3(-0.01, top - 0.02, 0.0), Vector3(depth + 0.02, 0.04, length), "tile")
	# Cabinet doors (two per 0.6 m bay) with small metal handles; the oven bay stays open.
	for index: int in range(bays):
		var z: float = -length / 2.0 + (float(index) + 0.5) * bay
		if absf(z - hob_z) < bay * 0.5:
			continue
		_box(node, "CabinetDoor", Vector3(front - 0.01, top * 0.5 + 0.03, z), Vector3(0.02, top - 0.2, bay - 0.03), "wood_plank_light")
		_box(node, "CabinetHandle", Vector3(front - 0.03, top - 0.16, z), Vector3(0.02, 0.02, bay * 0.4), "metal")
	# Built-in oven and the hob above it.
	_box(node, "OvenBody", Vector3(front - 0.012, top * 0.5 + 0.03, hob_z), Vector3(0.024, top - 0.2, bay - 0.04), "appliance")
	_box(node, "OvenWindow", Vector3(front - 0.026, top * 0.43, hob_z), Vector3(0.006, top * 0.4, bay * 0.7), "screen")
	_box(node, "OvenHandle", Vector3(front - 0.05, top * 0.68, hob_z), Vector3(0.02, 0.02, bay * 0.75), "metal")
	_box(node, "OvenControls", Vector3(front - 0.026, top * 0.8, hob_z), Vector3(0.006, 0.07, bay * 0.86), "screen")
	_box(node, "Hob", Vector3(-0.02, top + 0.005, hob_z), Vector3(depth * 0.78, 0.012, 0.6), "screen")
	for burner: Vector2 in [Vector2(-0.12, -0.14), Vector2(-0.12, 0.14), Vector2(0.12, -0.14), Vector2(0.12, 0.14)]:
		_cylinder(node, "Burner", Vector3(-0.02 + burner.x, top + 0.013, hob_z + burner.y), 0.075 if burner.y < 0.0 else 0.06, 0.004, "metal")
	# Sink, tap and drainer.
	_box(node, "SinkRim", Vector3(-0.02, top + 0.004, sink_z), Vector3(depth * 0.7, 0.01, 0.8), "metal")
	_box(node, "SinkBasin", Vector3(-0.02, top - 0.02, sink_z - 0.12), Vector3(depth * 0.55, 0.03, 0.42), "appliance")
	_cylinder(node, "TapPost", Vector3(back - 0.12, top + 0.15, sink_z - 0.12), 0.018, 0.3, "metal")
	_box(node, "TapSpout", Vector3(back - 0.22, top + 0.29, sink_z - 0.12), Vector3(0.22, 0.025, 0.025), "metal")
	# Tiled splashback and the wall above the worktop.
	_box(node, "Splashback", Vector3(back + 0.005, top + 0.33, 0.0), Vector3(0.01, 0.62, length), "bath_wall")
	_box(node, "HoodCanopy", Vector3(back - 0.22, top + 0.82, hob_z), Vector3(0.45, 0.12, 0.7), "appliance")
	_box(node, "HoodChimney", Vector3(back - 0.12, top + 1.3, hob_z), Vector3(0.24, 0.86, 0.3), "appliance")
	for index: int in range(bays):
		var z: float = -length / 2.0 + (float(index) + 0.5) * bay
		if absf(z - hob_z) < bay * 0.9:
			continue
		_box(node, "WallCabinet", Vector3(back - 0.17, top + 0.98, z), Vector3(0.34, 0.7, bay - 0.02), "wood_plank_light")
		_box(node, "WallCabinetHandle", Vector3(back - 0.35, top + 0.7, z), Vector3(0.02, 0.02, bay * 0.35), "metal")
	# A few everyday things on the worktop.
	var things_z: float = length * 0.42
	_cylinder(node, "Kettle", Vector3(-0.02, top + 0.11, -length * 0.38), 0.08, 0.2, "appliance")
	_box(node, "KettleHandle", Vector3(-0.02, top + 0.2, -length * 0.38 + 0.09), Vector3(0.03, 0.12, 0.04), "screen")
	_box(node, "CuttingBoard", Vector3(-0.05, top + 0.012, length * 0.05), Vector3(0.3, 0.02, 0.42), "wood_trim")
	_cylinder(node, "Canister", Vector3(back - 0.12, top + 0.1, things_z), 0.06, 0.18, "ceramic")
	_cylinder(node, "Canister", Vector3(back - 0.12, top + 0.08, things_z - 0.16), 0.055, 0.14, "terracotta")
	_cylinder(node, "HerbPot", Vector3(-0.05, top + 0.07, things_z + 0.05), 0.07, 0.12, "terracotta")
	_ball(node, "Herbs", Vector3(-0.05, top + 0.18, things_z + 0.05), 0.1, "leaf")


## Fruit bowl and two pendant-style place mats on the island top.
func _island_dressing(node: Node3D, size: Vector3) -> void:
	var top: float = size.y
	_cylinder(node, "FruitBowl", Vector3(0.0, top + 0.04, 0.0), 0.16, 0.08, "ceramic")
	var fruit: Array = [[Vector3(-0.06, 0.1, 0.02), "terracotta"], [Vector3(0.06, 0.1, -0.03), "ochre"], [Vector3(0.0, 0.13, 0.05), "leaf_light"], [Vector3(0.02, 0.1, -0.08), "terracotta"]]
	for item: Array in fruit:
		_ball(node, "Fruit", Vector3(0.0, top, 0.0) + (item[0] as Vector3), 0.05, str(item[1]))
	_box(node, "Placemat", Vector3(-size.x * 0.3, top + 0.004, size.z * 0.25), Vector3(0.4, 0.006, 0.3), "linen")
	_box(node, "Placemat", Vector3(size.x * 0.3, top + 0.004, size.z * 0.25), Vector3(0.4, 0.006, 0.3), "linen")


func _ball(parent: Node3D, part_name: String, center: Vector3, radius: float, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = part_name
	mesh_node.position = center
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	parent.add_child(mesh_node)


## A wide French-door fridge in stainless steel with a freezer drawer, and a
## slim pantry cupboard that closes the gap to the counter run. Doors face
## west (-X); local -Z is towards the counter.
func _fridge(node: Node3D, size: Vector3) -> void:
	const PANTRY_WIDTH: float = 0.3
	const FRIDGE_HEIGHT: float = 1.82
	var front: float = -size.x / 2.0
	var pantry_center: float = -size.z / 2.0 + PANTRY_WIDTH / 2.0
	var fridge_width: float = size.z - PANTRY_WIDTH - 0.01
	var fridge_center: float = size.z / 2.0 - fridge_width / 2.0
	# Pantry: full height, same wood as the kitchen.
	_box(node, "PantryBody", Vector3(0.01, size.y / 2.0, pantry_center), Vector3(size.x - 0.02, size.y, PANTRY_WIDTH), "wood_plank_light")
	_box(node, "PantryDoorLow", Vector3(front - 0.005, 0.5, pantry_center), Vector3(0.02, 0.86, PANTRY_WIDTH - 0.03), "wood_plank_light")
	_box(node, "PantryDoorHigh", Vector3(front - 0.005, 1.48, pantry_center), Vector3(0.02, 1.0, PANTRY_WIDTH - 0.03), "wood_plank_light")
	_box(node, "PantryHandle", Vector3(front - 0.025, 1.02, pantry_center + PANTRY_WIDTH * 0.32), Vector3(0.02, 0.3, 0.02), "metal")
	# Cupboard above the fridge, flush with the pantry.
	_box(node, "FridgeTopCupboard", Vector3(0.01, (FRIDGE_HEIGHT + size.y) / 2.0 + 0.01, fridge_center), Vector3(size.x - 0.02, size.y - FRIDGE_HEIGHT - 0.02, fridge_width), "wood_plank_light")
	# Fridge body and doors.
	_box(node, "Body", Vector3(0.02, FRIDGE_HEIGHT / 2.0, fridge_center), Vector3(size.x - 0.06, FRIDGE_HEIGHT, fridge_width - 0.02), "stainless")
	var door_x: float = front + 0.02
	var door_height: float = FRIDGE_HEIGHT * 0.64
	var door_y: float = FRIDGE_HEIGHT - door_height / 2.0 - 0.02
	var half: float = fridge_width / 2.0
	for side: float in [-1.0, 1.0]:
		var door_z: float = fridge_center + side * half / 2.0
		_box(node, "Door", Vector3(door_x, door_y, door_z), Vector3(0.04, door_height, half - 0.012), "stainless")
		# Tall bar handles next to the middle seam.
		_box(node, "Handle", Vector3(door_x - 0.045, door_y, fridge_center + side * 0.05), Vector3(0.022, door_height * 0.6, 0.022), "metal")
		for end_y: float in [door_y - door_height * 0.3, door_y + door_height * 0.3]:
			_box(node, "HandleFoot", Vector3(door_x - 0.03, end_y, fridge_center + side * 0.05), Vector3(0.03, 0.02, 0.02), "metal")
	var drawer_height: float = FRIDGE_HEIGHT - door_height - 0.1
	_box(node, "FreezerDrawer", Vector3(door_x, 0.06 + drawer_height / 2.0, fridge_center), Vector3(0.04, drawer_height, fridge_width - 0.012), "stainless")
	_box(node, "DrawerHandle", Vector3(door_x - 0.045, 0.06 + drawer_height - 0.06, fridge_center), Vector3(0.022, 0.022, fridge_width * 0.6), "metal")
	# Water and ice dispenser on the left door.
	_box(node, "Dispenser", Vector3(door_x - 0.022, door_y - 0.05, fridge_center - half / 2.0), Vector3(0.006, 0.3, 0.18), "screen")
	_box(node, "Kick", Vector3(0.0, 0.03, fridge_center), Vector3(size.x - 0.1, 0.06, fridge_width - 0.04), "screen")
	_fridge_photo_doors(node, front, door_y, door_height, fridge_center, half)


## Each fridge door takes photos and letters held up by a magnet, like any
## wall. The strip beside the middle handles stays free.
const FRIDGE_HANDLE_CLEARANCE: float = 0.075


func _fridge_photo_doors(node: Node3D, front: float, door_y: float, door_height: float, fridge_center: float, half: float) -> void:
	var normal: Vector3 = Vector3(-1.0, 0.0, 0.0)
	var tangent: Vector3 = Vector3.UP.cross(normal)
	for side: float in [-1.0, 1.0]:
		var inner: float = fridge_center + side * FRIDGE_HANDLE_CLEARANCE
		var outer: float = fridge_center + side * (half - 0.006)
		var surface: PhotoPlacementSurface = PhotoPlacementSurface.new()
		surface.name = "FridgeDoorPhotos_%s" % ("left" if side < 0.0 else "right")
		surface.surface_id = "villa.fridge.door.%s" % ("left" if side < 0.0 else "right")
		surface.usable_size = Vector2(absf(outer - inner), door_height - 0.04)
		surface.set_meta("magnet", true)
		surface.transform = Transform3D(Basis(tangent, Vector3.UP, normal), Vector3(front - 0.012, door_y, (inner + outer) / 2.0))
		var collision: CollisionShape3D = CollisionShape3D.new()
		collision.name = "CollisionShape3D"
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = Vector3(surface.usable_size.x, surface.usable_size.y, 0.04)
		collision.shape = shape
		surface.add_child(collision)
		node.add_child(surface)


## Wardrobe with a plinth, crown, proud doors with gaps and vertical handles.
## Front faces away from the nearest wall.
func _wardrobe(node: Node3D, size: Vector3, back: Vector3) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	var styles: Dictionary = {
		"wardrobe_girl": ["white_paint", "pink_light"],
		"wardrobe_boy": ["charcoal", "white_paint"],
	}
	var style: Array = styles.get(str(node.name), ["wood_plank_dark", "wood_plank_light"])
	var front: float = local.z / 2.0
	_box(body, "Plinth", Vector3(0.0, 0.04, -0.02), Vector3(local.x - 0.04, 0.08, local.z - 0.06), "wood_trim")
	_box(body, "Carcass", Vector3(0.0, local.y / 2.0 + 0.03, -0.01), Vector3(local.x, local.y - 0.1, local.z - 0.02), str(style[0]))
	_box(body, "Crown", Vector3(0.0, local.y - 0.02, 0.0), Vector3(local.x + 0.04, 0.04, local.z + 0.02), str(style[0]))
	var doors: int = maxi(2, int(round(local.x / 0.5)))
	var door_width: float = local.x / float(doors)
	for index: int in range(doors):
		var x: float = -local.x / 2.0 + (float(index) + 0.5) * door_width
		# Doors pair up with their handles side by side; with an odd count the
		# middle door stands alone, and the pairs either side stay matched.
		var pair_index: int = index
		var single: bool = false
		if doors % 2 == 1:
			var middle: int = doors / 2
			single = index == middle
			if index > middle:
				pair_index = index - middle - 1
		var handle_side: float = 1.0 if (single or pair_index % 2 == 0) else -1.0
		# Each door turns on a hinge at the edge away from its handle; the
		# wardrobe screen (WardrobeStage) swings it open by "swing" radians'
		# sign.
		var hinge: Node3D = Node3D.new()
		hinge.name = "DoorHinge%d" % index
		hinge.position = Vector3(x - handle_side * door_width / 2.0, 0.0, front + 0.005)
		hinge.set_meta("swing", -handle_side)
		body.add_child(hinge)
		var offset: Vector3 = Vector3(handle_side * door_width / 2.0, 0.0, 0.0)
		_box(hinge, "Door", offset + Vector3(0.0, local.y / 2.0 + 0.03, 0.0), Vector3(door_width - 0.012, local.y - 0.16, 0.02), str(style[1]))
		if str(node.name) == "wardrobe_master" and index == doors / 2:
			_box(hinge, "DoorMirror", offset + Vector3(0.0, local.y / 2.0 + 0.1, 0.012), Vector3(door_width - 0.12, local.y - 0.5, 0.006), "mirror")
		_box(hinge, "Handle", offset + Vector3((door_width / 2.0 - 0.06) * handle_side, local.y * 0.52, 0.03), Vector3(0.015, 0.26, 0.02), "metal")
	body.set_meta("wardrobe_size", local)
	body.set_meta("wardrobe_style", style)


## Open bookshelf: sides, back, shelves and rows of books with gaps and a few objects.
func _bookshelf(node: Node3D, size: Vector3, back: Vector3) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	var wood: String = "wood_plank_dark"
	_box(body, "Back", Vector3(0.0, local.y / 2.0, -local.z / 2.0 + 0.01), Vector3(local.x, local.y, 0.02), "wood_trim")
	for side: float in [-1.0, 1.0]:
		_box(body, "Side", Vector3(side * (local.x / 2.0 - 0.015), local.y / 2.0, 0.0), Vector3(0.03, local.y, local.z), wood)
	var colours: Array[String] = ["book_rust", "book_sage", "book_blue", "book_cream", "navy_fabric", "ochre", "charcoal"]
	var shelves: int = 5
	var inner: float = local.x - 0.06
	for shelf: int in range(shelves + 1):
		var y: float = 0.04 + float(shelf) * (local.y - 0.08) / float(shelves)
		_box(body, "Shelf", Vector3(0.0, y, 0.0), Vector3(inner, 0.03, local.z - 0.02), wood)
		if shelf == shelves:
			break
		var x: float = -inner / 2.0 + 0.03
		var book: int = shelf * 7
		while x < inner / 2.0 - 0.06:
			if (book + shelf) % 9 == 4:
				# Gap with a small box or plant instead of books.
				_box(body, "Keepsake", Vector3(x + 0.08, y + 0.08, 0.02), Vector3(0.14, 0.13, local.z * 0.5), "terracotta" if shelf % 2 == 0 else "leaf_light")
				x += 0.2
			else:
				var width: float = 0.025 + 0.012 * float((book * 5) % 4)
				var height: float = 0.2 + 0.03 * float((book * 3) % 5)
				_box(body, "Book", Vector3(x + width / 2.0, y + 0.015 + height / 2.0, 0.02), Vector3(width - 0.003, height, local.z * 0.7), colours[book % colours.size()])
				x += width
			book += 1


## Low TV unit: two drawers, an open middle shelf, soundbar, plant and books on top.
func _media_unit(node: Node3D, size: Vector3, back: Vector3) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	for x: float in [-local.x / 2.0 + 0.06, local.x / 2.0 - 0.06]:
		for z: float in [-local.z / 2.0 + 0.06, local.z / 2.0 - 0.06]:
			_box(body, "Leg", Vector3(x, 0.05, z), Vector3(0.04, 0.1, 0.04), "wood_trim")
	var third: float = local.x / 3.0
	# The carcass stops under the top board so their upper faces never meet.
	var carcass_height: float = local.y - 0.1 - 0.02
	var carcass_mid_y: float = 0.1 + carcass_height / 2.0
	# Two closed drawer blocks and a real open compartment between them (the
	# old dark box sat flush with the front and flickered against it).
	for side: float in [-1.0, 1.0]:
		_box(body, "Carcass", Vector3(side * third, carcass_mid_y, 0.0), Vector3(third, carcass_height, local.z), "wood_plank_light")
	_box(body, "ShelfBottom", Vector3(0.0, 0.1 + 0.01, 0.0), Vector3(third, 0.02, local.z), "wood_plank_light")
	_box(body, "ShelfBack", Vector3(0.0, carcass_mid_y, -local.z / 2.0 + 0.01), Vector3(third, carcass_height, 0.02), "wood_plank_dark")
	_box(body, "Top", Vector3(0.0, local.y - 0.01, 0.0), Vector3(local.x + 0.02, 0.02, local.z + 0.02), "wood_trim")
	for index: int in [0, 2]:
		var x: float = -local.x / 2.0 + (float(index) + 0.5) * third
		_box(body, "Drawer", Vector3(x, 0.1 + (local.y - 0.1) / 2.0, local.z / 2.0 + 0.008), Vector3(third - 0.02, local.y - 0.16, 0.016), "wood_plank_dark")
		_box(body, "Pull", Vector3(x, local.y - 0.12, local.z / 2.0 + 0.022), Vector3(0.16, 0.015, 0.015), "metal")
	_box(body, "GameConsole", Vector3(0.0, 0.12 + 0.03, 0.0), Vector3(0.3, 0.06, 0.22), "white_paint")
	_box(body, "Router", Vector3(-third * 0.3, 0.12 + 0.02, -0.05), Vector3(0.12, 0.04, 0.1), "charcoal")
	_box(body, "Soundbar", Vector3(0.0, local.y + 0.035, local.z * 0.2), Vector3(local.x * 0.45, 0.07, 0.09), "charcoal")
	_cylinder(body, "PlantPot", Vector3(-local.x * 0.38, local.y + 0.08, 0.0), 0.08, 0.16, "ceramic_white")
	_ball(body, "Plant", Vector3(-local.x * 0.38, local.y + 0.24, 0.0), 0.13, "leaf")
	_box(body, "BookStack", Vector3(local.x * 0.36, local.y + 0.03, 0.0), Vector3(0.26, 0.06, 0.2), "book_rust")
	_box(body, "BookStack2", Vector3(local.x * 0.36, local.y + 0.08, 0.0), Vector3(0.22, 0.04, 0.18), "book_cream")


## Slim hall console: thin metal legs, wooden top and a lower shelf.
func _console(node: Node3D, size: Vector3, back: Vector3) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	for x: float in [-local.x / 2.0 + 0.03, local.x / 2.0 - 0.03]:
		for z: float in [-local.z / 2.0 + 0.03, local.z / 2.0 - 0.03]:
			_box(body, "Leg", Vector3(x, (local.y - 0.03) / 2.0, z), Vector3(0.025, local.y - 0.03, 0.025), "metal_dark")
	_box(body, "Top", Vector3(0.0, local.y - 0.015, 0.0), Vector3(local.x, 0.03, local.z), "wood_plank_dark")
	_box(body, "Shelf", Vector3(0.0, 0.18, 0.0), Vector3(local.x - 0.04, 0.02, local.z - 0.04), "wood_plank_dark")
	_box(body, "Basket", Vector3(-local.x * 0.25, 0.3, 0.0), Vector3(0.3, 0.2, local.z * 0.7), "wicker")


## Upholstered bench at the foot of the bed.
func _bench(node: Node3D, size: Vector3) -> void:
	var along_x: bool = size.x >= size.z
	var length: float = size.x if along_x else size.z
	var depth: float = size.z if along_x else size.x
	for end: float in [-1.0, 1.0]:
		for side: float in [-1.0, 1.0]:
			var offset: Vector2 = Vector2(end * (length / 2.0 - 0.06), side * (depth / 2.0 - 0.05))
			var leg: Vector3 = Vector3(offset.x, 0.15, offset.y) if along_x else Vector3(offset.y, 0.15, offset.x)
			_box(node, "Leg", leg, Vector3(0.04, 0.3, 0.04), "wood_trim")
	_box(node, "Frame", Vector3(0.0, 0.32, 0.0), Vector3(size.x, 0.06, size.z), "wood_trim")
	_box(node, "Cushion", Vector3(0.0, size.y - 0.05, 0.0), Vector3(size.x - 0.03, 0.1, size.z - 0.03), "velvet")
	for index: int in range(4):
		var t: float = -length / 2.0 + (float(index) + 0.5) * length / 4.0
		_ball(node, "Button", Vector3(t, size.y, 0.0) if along_x else Vector3(0.0, size.y, t), 0.012, "gold")


## Bathroom vanity: cabinet with doors, stone top, vessel basin(s) with taps,
## a lit mirror on the wall above.
func _vanity(node: Node3D, size: Vector3, back: Vector3, item_id: String) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	var top: float = local.y
	_box(body, "Plinth", Vector3(0.0, 0.05, -0.03), Vector3(local.x - 0.04, 0.1, local.z - 0.06), "wood_trim")
	_box(body, "Cabinet", Vector3(0.0, (top - 0.04 + 0.1) / 2.0, 0.0), Vector3(local.x, top - 0.14, local.z), "wood_plank_light")
	var doors: int = maxi(2, int(round(local.x / 0.5)))
	var door_width: float = local.x / float(doors)
	for index: int in range(doors):
		var x: float = -local.x / 2.0 + (float(index) + 0.5) * door_width
		_box(body, "Door", Vector3(x, (top + 0.06) / 2.0, local.z / 2.0 + 0.008), Vector3(door_width - 0.012, top - 0.22, 0.016), "white_paint")
		_box(body, "Knob", Vector3(x + (door_width / 2.0 - 0.06) * (1.0 if index % 2 == 0 else -1.0), top - 0.2, local.z / 2.0 + 0.025), Vector3(0.02, 0.02, 0.02), "gold")
	_box(body, "Counter", Vector3(0.0, top - 0.02, 0.0), Vector3(local.x + 0.02, 0.04, local.z + 0.02), "marble")
	var basins: Array = [0.0] if local.x < 1.4 else [-local.x / 4.0, local.x / 4.0]
	for x: float in basins:
		_cylinder(body, "Basin", Vector3(x, top + 0.06, 0.03), minf(0.2, local.z * 0.36), 0.12, "porcelain")
		_cylinder(body, "BasinWater", Vector3(x, top + 0.095, 0.03), minf(0.17, local.z * 0.3), 0.01, "water")
		_cylinder(body, "TapPost", Vector3(x, top + 0.13, -local.z / 2.0 + 0.07), 0.015, 0.22, "metal")
		_box(body, "TapSpout", Vector3(x, top + 0.23, -local.z / 2.0 + 0.13), Vector3(0.025, 0.02, 0.13), "metal")
		var mirror_width: float = minf(0.7, local.x / float(basins.size()) - 0.15)
		_box(body, "MirrorFrame", Vector3(x, top + 0.78, -local.z / 2.0 + 0.01), Vector3(mirror_width + 0.06, 0.86, 0.02), "gold" if item_id == "vanity" else "metal_dark")
		_box(body, "Mirror", Vector3(x, top + 0.78, -local.z / 2.0 + 0.022), Vector3(mirror_width, 0.8, 0.006), "mirror")
		for side: float in [-1.0, 1.0]:
			_box(body, "Sconce", Vector3(x + side * (mirror_width / 2.0 + 0.1), top + 0.85, -local.z / 2.0 + 0.05), Vector3(0.06, 0.18, 0.06), "lamp_glow")
	_cylinder(body, "Soap", Vector3(basins[0] - 0.25 if local.x >= 1.0 else -local.x * 0.38, top + 0.08, -0.05), 0.03, 0.12, "ceramic_white")
	if local.x >= 1.4:
		_box(body, "TowelFolded", Vector3(0.0, top + 0.04, 0.0), Vector3(0.3, 0.06, 0.22), "bath_mat")
		_cylinder(body, "Candle", Vector3(0.1, top + 0.05, -0.12), 0.04, 0.08, "linen")
	else:
		_box(body, "TowelRing", Vector3(local.x / 2.0 + 0.12, top + 0.25, -local.z / 2.0 + 0.04), Vector3(0.16, 0.16, 0.02), "metal")
		_box(body, "HandTowel", Vector3(local.x / 2.0 + 0.12, top + 0.05, -local.z / 2.0 + 0.05), Vector3(0.22, 0.36, 0.03), "bath_mat")


## Built-in bath along a wall: white shell, recessed water, rim, wall tap and a hand shower.
func _bathtub(node: Node3D, size: Vector3, back: Vector3) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	var rim: float = 0.08
	_box(body, "Panel", Vector3(0.0, (local.y - 0.03) / 2.0, 0.0), Vector3(local.x, local.y - 0.03, local.z), "porcelain")
	_box(body, "RimFront", Vector3(0.0, local.y - 0.015, local.z / 2.0 - rim / 2.0), Vector3(local.x, 0.03, rim), "porcelain")
	_box(body, "RimBack", Vector3(0.0, local.y - 0.015, -local.z / 2.0 + rim / 2.0), Vector3(local.x, 0.03, rim), "porcelain")
	for side: float in [-1.0, 1.0]:
		_box(body, "RimEnd", Vector3(side * (local.x / 2.0 - rim / 2.0), local.y - 0.015, 0.0), Vector3(rim, 0.03, local.z), "porcelain")
	_box(body, "Water", Vector3(0.0, local.y - 0.1, 0.0), Vector3(local.x - rim * 2.0, 0.02, local.z - rim * 2.0), "water")
	var tap_x: float = -local.x / 2.0 + 0.25
	_cylinder(body, "TapPost", Vector3(tap_x, local.y + 0.08, -local.z / 2.0 + 0.04), 0.02, 0.16, "metal")
	_box(body, "TapSpout", Vector3(tap_x, local.y + 0.15, -local.z / 2.0 + 0.1), Vector3(0.03, 0.025, 0.13), "metal")
	_box(body, "HandShower", Vector3(tap_x + 0.25, local.y + 0.45, -local.z / 2.0 + 0.03), Vector3(0.05, 0.22, 0.04), "metal")
	_box(body, "Caddy", Vector3(0.1, local.y + 0.01, 0.0), Vector3(0.18, 0.02, local.z - 0.05), "wood_plank_light")
	_cylinder(body, "Bottle", Vector3(0.05, local.y + 0.08, -0.05), 0.03, 0.12, "pink_light")


## Shower tray with drain, glass panels on the open sides and a rain head on the wall.
func _shower(node: Node3D, size: Vector3) -> void:
	_box(node, "Tray", Vector3(0.0, size.y * 0.4, 0.0), Vector3(size.x, size.y * 0.7, size.z), "porcelain")
	_box(node, "Drain", Vector3(0.0, size.y * 0.78, 0.0), Vector3(0.12, size.y * 0.16, 0.12), "metal")
	var gaps: Array = _wall_gaps(str(node.name))
	var glass_height: float = 1.95
	var head_wall: Vector3 = Vector3.ZERO
	for gap: Array in gaps:
		var direction: Vector3 = gap[1]
		var along_x: bool = absf(direction.z) > 0.5
		var half: float = (size.z if absf(direction.x) > 0.5 else size.x) / 2.0
		var length: float = size.x if along_x else size.z
		if float(gap[0]) > 0.3:
			# Open side: glass panel that leaves an entry gap of 0.55 m.
			var panel: float = maxf(0.3, length - 0.55)
			var offset: float = -(length - panel) / 2.0
			var center: Vector3 = direction * half + Vector3(offset if along_x else 0.0, size.y + glass_height / 2.0, 0.0 if along_x else offset)
			_box(node, "Glass", center, Vector3(panel, glass_height, 0.012) if along_x else Vector3(0.012, glass_height, panel), "glass")
			_box(node, "GlassTrim", center + Vector3(0.0, glass_height / 2.0, 0.0), Vector3(panel, 0.02, 0.025) if along_x else Vector3(0.025, 0.02, panel), "metal")
		elif head_wall == Vector3.ZERO:
			head_wall = direction * half
	if head_wall != Vector3.ZERO:
		var inward: Vector3 = -head_wall.normalized()
		_box(node, "ShowerPipe", head_wall + Vector3(0.0, 1.2, 0.0) + inward * 0.03, Vector3(0.025, 1.2, 0.025), "metal")
		_box(node, "ShowerArm", head_wall + Vector3(0.0, 2.05, 0.0) + inward * 0.18, (Vector3(0.025, 0.025, 0.32) if absf(inward.z) > 0.5 else Vector3(0.32, 0.025, 0.025)), "metal")
		_cylinder(node, "RainHead", head_wall + Vector3(0.0, 2.02, 0.0) + inward * 0.34, 0.12, 0.02, "metal")
		_box(node, "Valve", head_wall + Vector3(0.0, 1.1, 0.0) + inward * 0.03, Vector3(0.1, 0.1, 0.1) * Vector3(1.0 if absf(inward.z) > 0.5 else 0.4, 1.0, 0.4 if absf(inward.z) > 0.5 else 1.0), "metal")


## Gaps from the piece to each wall of its room: [[gap, direction], ...] smallest first.
func _wall_gaps(item_id: String) -> Array:
	var result: Array = []
	if not _item_rects.has(item_id):
		return result
	var entry: Dictionary = _item_rects[item_id]
	var rect: Rect2 = entry["rect"]
	for room: Rect2 in _rooms.get(entry["floor"], []):
		if room.has_point(rect.get_center()):
			result = [
				[rect.position.x - room.position.x, Vector3(-1.0, 0.0, 0.0)],
				[room.end.x - rect.end.x, Vector3(1.0, 0.0, 0.0)],
				[rect.position.y - room.position.y, Vector3(0.0, 0.0, -1.0)],
				[room.end.y - rect.end.y, Vector3(0.0, 0.0, 1.0)],
			]
			break
	result.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return result


## Close-coupled toilet: pedestal, rounded bowl, seat and lid, cistern with flush button.
func _toilet(node: Node3D, size: Vector3, back: Vector3) -> void:
	var oriented: Array = _oriented(node, size, back)
	var body: Node3D = oriented[0]
	var local: Vector3 = oriented[1]
	var seat: float = 0.42
	_box(body, "Pedestal", Vector3(0.0, 0.14, 0.0), Vector3(local.x * 0.42, 0.28, local.z * 0.45), "porcelain")
	_sphere(body, "Bowl", Vector3(0.0, 0.31, local.z * 0.1), Vector3(local.x * 0.72, 0.24, local.z * 0.62), "porcelain")
	_sphere(body, "Seat", Vector3(0.0, seat - 0.02, local.z * 0.1), Vector3(local.x * 0.74, 0.03, local.z * 0.64), "white_paint")
	_box(body, "LidHinge", Vector3(0.0, seat, -local.z * 0.2), Vector3(local.x * 0.5, 0.03, 0.04), "porcelain")
	_box(body, "Cistern", Vector3(0.0, seat + 0.18, -local.z / 2.0 + 0.1), Vector3(local.x * 0.82, 0.36, 0.18), "porcelain")
	_box(body, "CisternLid", Vector3(0.0, seat + 0.37, -local.z / 2.0 + 0.1), Vector3(local.x * 0.86, 0.03, 0.2), "porcelain")
	_cylinder(body, "Flush", Vector3(0.0, seat + 0.39, -local.z / 2.0 + 0.1), 0.025, 0.012, "metal")


## Two linen curtains drawn to the sides of a window and a brass rod.
## center: on the window's inner face, at floor level; width: window width;
## the curtains hang in the node's X direction.
func _add_window_curtains(node: Node3D, center: Vector3, width: float) -> void:
	const TOP: float = 2.3
	const BOTTOM: float = 0.86
	var first: int = node.get_child_count()
	_cylinder_x(node, "CurtainRod", center + Vector3(0.0, TOP + 0.04, -0.06), 0.014, width + 0.7, "brass")
	for side: float in [-1.0, 1.0]:
		# A few vertical folds per curtain.
		for fold: int in range(4):
			var x: float = side * (width / 2.0 + 0.02 + float(fold) * 0.075)
			var depth: float = 0.03 if fold % 2 == 0 else 0.0
			_box(node, "Curtain", center + Vector3(x, (TOP + BOTTOM) / 2.0, -0.08 - depth), Vector3(0.08, TOP - BOTTOM, 0.025), "curtain")
	# Repeated names get engine names, so the curtains are marked, not named.
	for index: int in range(first, node.get_child_count()):
		node.get_child(index).set_meta("window_curtain", true)


func _cylinder_x(parent: Node3D, part_name: String, center: Vector3, radius: float, length: float, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.rotation.z = PI / 2.0
	mesh_node.position = center
	parent.add_child(mesh_node)


func _table_lamp(node: Node3D, base: Vector3, shade_material: String) -> void:
	_cylinder(node, "LampBase", base + Vector3(0.0, 0.1, 0.0), 0.06, 0.2, "ceramic_white")
	_cylinder(node, "LampStem", base + Vector3(0.0, 0.25, 0.0), 0.012, 0.12, "gold")
	var shade: MeshInstance3D = MeshInstance3D.new()
	shade.name = "LampShade"
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 0.09
	mesh.bottom_radius = 0.14
	mesh.height = 0.18
	shade.mesh = mesh
	shade.material_override = HOUSE_MATERIALS.get_material("lamp")
	shade.position = base + Vector3(0.0, 0.38, 0.0)
	node.add_child(shade)


func _vase(node: Node3D, base: Vector3, vase_material: String, flower_material: String) -> void:
	_cylinder(node, "Vase", base + Vector3(0.0, 0.09, 0.0), 0.05, 0.18, vase_material)
	for index: int in range(5):
		var angle: float = TAU * float(index) / 5.0
		var tip: Vector3 = base + Vector3(cos(angle) * 0.06, 0.3 + 0.03 * float(index % 2), sin(angle) * 0.06)
		_box(node, "Stem", (base + Vector3(0.0, 0.18, 0.0) + tip) / 2.0, Vector3(0.008, 0.14, 0.008), "leaf")
		_ball(node, "Bloom", tip, 0.03, flower_material)


func _box(parent: Node3D, part_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = part_name
	mesh_node.position = center
	var mesh := BoxMesh.new()
	mesh.size = Vector3(maxf(size.x, 0.01), maxf(size.y, 0.01), maxf(size.z, 0.01))
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	parent.add_child(mesh_node)


func _cylinder(parent: Node3D, part_name: String, center: Vector3, radius: float, height: float, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = part_name
	mesh_node.position = center
	var mesh := CylinderMesh.new()
	mesh.top_radius = maxf(radius, 0.01)
	mesh.bottom_radius = maxf(radius, 0.01)
	mesh.height = maxf(height, 0.01)
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	parent.add_child(mesh_node)


func _sphere(parent: Node3D, part_name: String, center: Vector3, scale: Vector3, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = part_name
	mesh_node.position = center
	mesh_node.scale = scale
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	parent.add_child(mesh_node)


func _add_collision(node: Node3D, size: Vector3) -> void:
	var body: StaticBody3D
	if str(node.name).begins_with("wardrobe"):
		# Wardrobes hold the clothes: E opens the wardrobe screen.
		var wardrobe := Interactable.new()
		wardrobe.display_name = "Wardrobe"
		wardrobe.interaction_prompt = "Change clothes"
		wardrobe.add_to_group("wardrobes")
		wardrobe.interacted.connect(func(_item: Interactable, _who: Node) -> void: UIManager.open_wardrobe(node))
		body = wardrobe
	else:
		body = StaticBody3D.new()
	body.name = "Collision"
	body.position = Vector3(0.0, size.y * 0.5, 0.0)
	body.collision_layer = 1
	body.collision_mask = 1
	node.add_child(body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
	collision.shape = shape
	body.add_child(collision)
