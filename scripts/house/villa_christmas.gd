extends RefCounted
## Christmas in the villa: a tree with gifts in the living room, a wreath on
## the front door and a snowman in the front garden. Each is a furniture place
## whose original piece is a library model (assets/blender/scripts/families/
## christmas.py and props.py), so the Home Studio offers the other trees,
## gift piles, wreaths and snowmen. The front door and the snowman form the
## garden area "Front door".

const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const FRONT_DOOR_ID: String = "0|0.00,12.50|7.000"

const TREE_AT: Vector3 = Vector3(7.35, 0.0, 0.85)
const TREE_FOOTPRINT: Vector3 = Vector3(1.3, 2.3, 1.3)
const GIFTS_AT: Vector3 = Vector3(7.3, 0.0, 1.65)
const GIFTS_FOOTPRINT: Vector3 = Vector3(1.1, 0.45, 0.55)
const SNOWMAN_AT: Vector3 = Vector3(11.7, 0.0, 14.0)
const SNOWMAN_FOOTPRINT: Vector3 = Vector3(1.5, 1.7, 0.8)
const WREATH_FOOTPRINT: Vector3 = Vector3(0.62, 0.72, 0.16)
## The wreath's middle above the middle of the door leaf.
const WREATH_RAISE: float = 0.3
## The front door area: the door and the lawn with the snowman.
const FRONT_AREA: Rect2 = Rect2(6.4, 12.3, 7.4, 3.4)


static func build(villa: Node3D) -> void:
	_model_place(villa, "christmas_tree", "christmas_tree", "Christmas tree", "living",
		TREE_AT, TREE_FOOTPRINT, Vector3(0, 0, -1), "christmas_tree_01")
	_solid(villa, "ChristmasTreeBody", TREE_AT, 0.45, 2.0)
	_model_place(villa, "christmas_gifts", "gift_pile", "Gifts", "living",
		GIFTS_AT, GIFTS_FOOTPRINT, Vector3(0, 0, -1), "gift_box_03")
	_model_place(villa, "snowman", "snowman", "Snowman", "garden",
		SNOWMAN_AT, SNOWMAN_FOOTPRINT, Vector3(0, 0, -1), "snowman_01")
	_solid(villa, "SnowmanBody", SNOWMAN_AT, 0.36, 1.6)
	FurniturePlaces.mark_zone(villa, "front", "Front door", "garden", FRONT_AREA, Vector3(0.4, 0.0, 1.0))
	var door: HouseDoor = _front_door(villa)
	if door != null:
		# On the outside of the leaf (its +Z), so it swings with the door.
		var depth: float = HouseDoor.LEAF_THICKNESS / 2.0 + WREATH_FOOTPRINT.z / 2.0 + 0.003
		_model_place(door, "front_wreath", "christmas_wreath", "Door wreath", "garden",
			Vector3(0.0, WREATH_RAISE, depth), WREATH_FOOTPRINT, Vector3(0, 0, -1), "christmas_wreath_01", true)


## A place whose original piece is a library model, standing (or, centred,
## hanging) at `at` in the parent's space with its back towards `back`.
static func _model_place(parent: Node3D, place_id: String, kind: String, display_name: String, room: String,
		at: Vector3, footprint: Vector3, back: Vector3, asset_id: String, centred: bool = false) -> Node3D:
	var path: String = ASSET_CATALOG.scene_path(asset_id)
	if path == "" or not ResourceLoader.exists(path):
		push_warning("Christmas: model %s is missing." % asset_id)
		return null
	var first: int = parent.get_child_count()
	var model: Node3D = (load(path) as PackedScene).instantiate() as Node3D
	model.name = "Original_%s" % asset_id
	parent.add_child(model)
	model.rotation.y = atan2(-back.x, -back.z)
	model.position = at
	if centred:
		var box: AABB = _bounds(model)
		model.position -= Vector3(0.0, box.size.y / 2.0, 0.0)
	var place: Node3D = FurniturePlaces.wrap_place(parent, first, place_id, kind, display_name, room, at, footprint, back)
	place.set_meta("original_asset", asset_id)
	return place


static func _bounds(model: Node3D) -> AABB:
	var result: AABB = AABB()
	var first: bool = true
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node
		var box: AABB = mesh.transform * mesh.get_aabb()
		result = box if first else result.merge(box)
		first = false
	return result


## Something to bump into (the models carry no collision of their own).
static func _solid(parent: Node3D, body_name: String, at: Vector3, radius: float, height: float) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	var shape: CollisionShape3D = CollisionShape3D.new()
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	shape.position.y = height / 2.0
	body.add_child(shape)
	parent.add_child(body)
	body.position = at


static func _front_door(villa: Node) -> HouseDoor:
	for node: Node in villa.find_children("Door", "HouseDoor", true, false):
		if (node as HouseDoor).door_id == FRONT_DOOR_ID:
			return node
	return null
