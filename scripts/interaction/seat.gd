extends Interactable
class_name Seat
## A place to sit or lie on a piece of furniture (a sofa, a chair, a bed, a
## park bench). A seat belongs to the piece, never to a spot in the house: it
## is a child of the piece's node and reads that node's footprint and
## back_direction (its own space) and the meshes shown there now, so it
## follows the piece when it is moved or swapped for a library model.
##
## Spec (content/furniture_places.json, a kind's "seat"):
##   pose "Sit", "Lie" or "Recline" (an Avatar action; Recline lies with the
##     back raised, on a lounger),
##   spacing: width each person takes (several people fit on a sofa),
##   height (optional): the seat's top in the piece's space; without it the
##     top is found on the piece's meshes under the sitter.

const GROUP: String = "seats"
const NODE_NAME: String = "Seat"
## Seen by the interaction ray only; the player walks into the piece's own
## collision, never into this box.
const LAYER: int = FamilyDog.PET_LAYER
## Sitting (Avatar "Sit"): the underside of the thighs is this high above
## the feet, the pelvis this far behind them (measured on the animation).
const SIT_DROP: float = 0.37
const SIT_BACK: float = 0.16
## Lying (Avatar "Lie"): the back is this high above the feet (the pelvis);
## the top of the head is this far behind the pelvis.
const LIE_DROP: float = 0.03
const LIE_HEAD: float = 0.75
## Room left between the head and the bed head.
const LIE_HEAD_ROOM: float = 0.12
## Reclining: the pelvis this far along the piece from its back (a
## lounger's hinge, where the backrest rises).
const RECLINE_FROM_BACK: float = 0.37
## Flat faces higher than this are never a seat (a shelf, a canopy).
const MAX_HEIGHT: float = 1.2

var pose: String = "Sit"
var spacing: float = 0.6
## The seat's top in the piece's space; negative = find it on the meshes.
var fixed_height: float = -1.0
var _shape: CollisionShape3D


## Adds a seat to a piece (a furniture place or any Node3D with footprint
## and back_direction metas), or updates the one it has.
static func attach(piece: Node3D, spec: Dictionary) -> Seat:
	var seat: Seat = piece.get_node_or_null(NODE_NAME) as Seat
	if seat == null:
		seat = Seat.new()
		seat.name = NODE_NAME
		piece.add_child(seat)
	var wanted: String = str(spec.get("pose", "Sit"))
	seat.pose = wanted if wanted in ["Sit", "Lie", "Recline"] else "Sit"
	seat.spacing = maxf(0.3, float(spec.get("spacing", 0.6 if seat.pose == "Sit" else 0.9)))
	seat.fixed_height = float(spec.get("height", -1.0))
	seat.display_name = str(piece.get_meta("place_name", "Seat"))
	seat.interaction_prompt = "Sit down" if seat.pose == "Sit" else "Lie down"
	seat.refresh()
	return seat


func _init() -> void:
	collision_layer = LAYER
	collision_mask = 0
	add_to_group(GROUP)
	_shape = CollisionShape3D.new()
	_shape.name = "Box"
	_shape.shape = BoxShape3D.new()
	add_child(_shape)


func piece() -> Node3D:
	return get_parent() as Node3D


## Fits the box the player looks at around the piece shown now (a little
## larger, so the interaction ray meets it before the piece's own collision).
func refresh() -> void:
	var holder: Node3D = piece()
	if holder == null:
		return
	var bounds: AABB = _piece_bounds()
	if bounds.size == Vector3.ZERO:
		var footprint: Vector3 = holder.get_meta("footprint", Vector3.ONE)
		bounds = AABB(Vector3(-footprint.x / 2.0, 0.0, -footprint.z / 2.0), footprint)
	bounds = bounds.grow(0.03)
	(_shape.shape as BoxShape3D).size = bounds.size
	_shape.position = bounds.get_center()
	position = Vector3.ZERO
	rotation = Vector3.ZERO


## Where people sit or lie on the piece now: [{"feet": Vector3 (world, where
## the Avatar's origin goes), "forward": Vector3 (world, the way the body
## faces)}]. Sitters face away from the back; lying and reclining people
## have their head towards the back (the bed head) and face the foot end.
func slots() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var holder: Node3D = piece()
	if holder == null:
		return result
	var footprint: Vector3 = holder.get_meta("footprint", Vector3.ONE)
	var back: Vector3 = holder.get_meta("back_direction", Vector3(0.0, 0.0, -1.0))
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.0001 else Vector3(0.0, 0.0, -1.0)
	var across_x: bool = absf(back.x) > 0.5
	var depth: float = footprint.x if across_x else footprint.z
	var width: float = footprint.z if across_x else footprint.x
	var side: Vector3 = Vector3(-back.z, 0.0, back.x)
	var count: int = maxi(1, floori((width - (0.2 if pose == "Sit" else 0.0)) / spacing))
	var from_back: float
	var support: float
	if pose == "Sit":
		# The knees just over the front edge, the seat behind them.
		from_back = clampf(depth - 0.3, 0.18, depth * 0.6)
		support = from_back - SIT_BACK * 0.6
	elif pose == "Recline":
		from_back = depth * RECLINE_FROM_BACK
		support = from_back + 0.08
	else:
		from_back = minf(LIE_HEAD_ROOM + LIE_HEAD, depth * 0.5)
		support = from_back
	# Arms: a sofa's arm is higher than its cushion; sitters keep inside
	# them (people sat on the arm), and every sitter uses the cushion's
	# height measured in the middle.
	var middle_probe: Vector3 = back * (depth / 2.0 - support)
	var middle_height: float = fixed_height if fixed_height >= 0.0 else _height_at(middle_probe, footprint)
	var inner: float = width
	if pose == "Sit" and fixed_height < 0.0 and width > 0.9:
		var edge: float = width / 2.0 - 0.1
		for sign_side: float in [-1.0, 1.0]:
			var edge_height: float = _height_at(middle_probe + side * edge * sign_side, footprint)
			if edge_height > middle_height + 0.06:
				inner = minf(inner, width - 2.0 * _arm_width(middle_probe, side * sign_side, width, middle_height, footprint))
		count = maxi(1, floori(inner / spacing))
	for index: int in count:
		var along: float = (float(index) + 0.5) / float(count) * inner - inner / 2.0 if count > 1 else 0.0
		var local: Vector3 = back * (depth / 2.0 - from_back) + side * along
		var probe: Vector3 = back * (depth / 2.0 - support) + side * along
		var height: float = middle_height if pose == "Sit" or fixed_height >= 0.0 else _height_at(probe, footprint)
		local.y = height - (SIT_DROP if pose == "Sit" else LIE_DROP)
		if pose == "Lie" and fixed_height < 0.0:
			# A pillow under the head: the body rises a little with it
			# rather than the head sinking into it.
			var head_at: Vector3 = back * (depth / 2.0 - maxf(0.08, from_back - LIE_HEAD + 0.15)) + side * along
			var pillow: float = _height_at(head_at, footprint) - height
			if pillow > 0.02:
				local.y += minf(pillow * 0.6, 0.1)
		var world_back: Vector3 = (holder.global_basis * back)
		world_back.y = 0.0
		result.append({"feet": holder.global_transform * local, "forward": -world_back.normalized()})
	return result


## How wide the arm on one side is: the distance from that end to where
## the cushion's height begins (piece space).
func _arm_width(middle: Vector3, outward: Vector3, width: float, cushion: float, footprint: Vector3) -> float:
	var distance: float = 0.0
	while distance < width / 2.0 - 0.2:
		var at: Vector3 = middle + outward * (width / 2.0 - 0.04 - distance)
		if _height_at(at, footprint) <= cushion + 0.06:
			return distance + 0.1
		distance += 0.04
	return 0.25


## The slot nearest a point (world), or an empty Dictionary.
func nearest_slot(from: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_distance: float = INF
	for slot: Dictionary in slots():
		var distance: float = (slot["feet"] as Vector3).distance_squared_to(from)
		if distance < best_distance:
			best_distance = distance
			best = slot
	return best


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	if player != null:
		player.sit_on(self)
	interacted.emit(self, interactor)


# --- The piece's shape ------------------------------------------------------------

## The meshes of the piece shown now: the chosen library model, else the
## original piece; a plain node (a park bench marker) uses all its meshes.
func _piece_meshes() -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	var holder: Node3D = piece()
	if holder == null:
		return result
	var tagged: bool = false
	for child: Node in holder.get_children():
		if child.has_meta("furniture_part"):
			tagged = true
	for child: Node in holder.get_children():
		if child == self:
			continue
		var part: String = str(child.get_meta("furniture_part", ""))
		var shown: bool = child.name == FurniturePlaces.CHOICE_NODE or part == "base" or (not tagged and not child is CustomizableObject)
		if not shown or not child is Node3D or not (child as Node3D).visible:
			continue
		if child is MeshInstance3D:
			result.append(child as MeshInstance3D)
		for found: Node in child.find_children("*", "MeshInstance3D", true, false):
			if (found as MeshInstance3D).is_visible_in_tree():
				result.append(found as MeshInstance3D)
	return result


func _piece_bounds() -> AABB:
	var holder: Node3D = piece()
	var to_piece: Transform3D = holder.global_transform.affine_inverse()
	var result: AABB = AABB()
	for mesh_instance: MeshInstance3D in _piece_meshes():
		if mesh_instance.mesh == null:
			continue
		var box: AABB = (to_piece * mesh_instance.global_transform) * mesh_instance.get_aabb()
		result = box if result.size == Vector3.ZERO else result.merge(box)
	return result


## The highest upward face of the piece over a point (piece space): the
## cushion, the mattress, a chair's seat.
func _height_at(point: Vector3, footprint: Vector3) -> float:
	var holder: Node3D = piece()
	var to_piece: Transform3D = holder.global_transform.affine_inverse()
	var flat: Vector2 = Vector2(point.x, point.z)
	var best: float = -1.0
	for mesh_instance: MeshInstance3D in _piece_meshes():
		if mesh_instance.mesh == null:
			continue
		var transform: Transform3D = to_piece * mesh_instance.global_transform
		var box: AABB = transform * mesh_instance.get_aabb()
		if flat.x < box.position.x or flat.x > box.end.x or flat.y < box.position.z or flat.y > box.end.z or box.position.y > MAX_HEIGHT:
			continue
		var faces: PackedVector3Array = mesh_instance.mesh.get_faces()
		for index: int in range(0, faces.size() - 2, 3):
			var a: Vector3 = transform * faces[index]
			var b: Vector3 = transform * faces[index + 1]
			var c: Vector3 = transform * faces[index + 2]
			var normal: Vector3 = (b - a).cross(c - a)
			if normal.length_squared() < 1e-10:
				continue
			# Either winding: a face is a seat if it lies flat enough.
			if absf(normal.normalized().y) < 0.7:
				continue
			var a2: Vector2 = Vector2(a.x, a.z)
			var b2: Vector2 = Vector2(b.x, b.z)
			var c2: Vector2 = Vector2(c.x, c.z)
			if not Geometry2D.point_is_inside_triangle(flat, a2, b2, c2):
				continue
			# The face's height right over the point.
			var plane: Plane = Plane(a, b, c)
			var hit: Variant = plane.intersects_ray(Vector3(flat.x, 10.0, flat.y), Vector3.DOWN)
			var y: float = (hit as Vector3).y if hit != null else (a.y + b.y + c.y) / 3.0
			if y <= MAX_HEIGHT and y > best:
				best = y
	if best < 0.05:
		best = footprint.y * (0.45 if pose == "Sit" else 0.6)
	return best
