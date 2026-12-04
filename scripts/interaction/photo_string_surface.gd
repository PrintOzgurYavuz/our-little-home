extends PhotoPlacementSurface
class_name PhotoStringSurface

## A wall area with sagging twine strings. A photo aimed close to a string
## (from just above it to a bit more than one photo height below it) snaps so
## its top edge hangs from that string and gets a small wooden clothespin.
## Anywhere else on the wall it is placed freely, like on a normal wall; such
## a photo never crosses a string, and photos never overlap each other.
## Placement data is the same as on a normal gallery wall (surface_id +
## local position/rotation), so saved photos stay compatible.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const STRING_SEGMENTS: int = 16
const PIN_OVERLAP: float = 0.012
const MAX_HANG_TILT: float = 0.12
## How far below a string (in photo heights) a photo still snaps onto it.
const SNAP_BELOW_PHOTOS: float = 1.2
const SNAP_ABOVE_MARGIN: float = 0.03

@export var string_rows: int = 2
@export var sag: float = 0.07


func _ready() -> void:
	super()
	add_to_group("photo_string_surfaces")
	_build_strings()
	_add_clothespins()


## Local Y of string `row` at local X `x`.
func get_string_y(row: int, x: float) -> float:
	var half_length: float = usable_size.x / 2.0
	var t: float = clampf(x / half_length, -1.0, 1.0)
	return _row_top(row) - sag * (1.0 - t * t)


func placement_from_world_position(
	world_position: Vector3,
	rotation_z: float = 0.0,
	memory_id: String = ""
) -> Dictionary:
	var local_position: Vector3 = to_local(world_position)
	var row: int = snap_row_for(local_position, memory_id)
	if row < 0:
		return super.placement_from_world_position(world_position, rotation_z, memory_id)
	var tilt: float = clampf(wrapf(rotation_z, -PI, PI), -MAX_HANG_TILT, MAX_HANG_TILT)
	var half_height: float = _photo_half_extents(memory_id, 0.0, Vector3.ONE).y
	local_position.y = get_string_y(row, local_position.x) - half_height + PIN_OVERLAP
	return super.placement_from_world_position(to_global(local_position), tilt, memory_id)


## The string a photo centred at `local_position` would hang from, or -1
## when it is outside every string's snap zone (placed freely on the wall).
func snap_row_for(local_position: Vector3, memory_id: String) -> int:
	var half_height: float = _photo_half_extents(memory_id, 0.0, Vector3.ONE).y
	var best_row: int = -1
	var best_distance: float = INF
	for row: int in range(string_rows):
		var string_y: float = get_string_y(row, local_position.x)
		var top_limit: float = string_y + half_height + SNAP_ABOVE_MARGIN
		var bottom_limit: float = string_y - 2.0 * half_height * SNAP_BELOW_PHOTOS
		if local_position.y > top_limit or local_position.y < bottom_limit:
			continue
		var distance: float = absf(string_y - half_height - local_position.y)
		if distance < best_distance:
			best_distance = distance
			best_row = row
	return best_row


## True when a photo at this local position hangs from a string.
func is_hanging(local_position: Vector3, card_height: float) -> bool:
	for row: int in range(string_rows):
		var top: float = local_position.y + card_height / 2.0 - PIN_OVERLAP
		if absf(top - get_string_y(row, local_position.x)) < 0.02:
			return true
	return false


func _sync_placed_photos() -> void:
	super._sync_placed_photos()
	_add_clothespins()


func _row_top(row: int) -> float:
	var spacing: float = usable_size.y / float(maxi(string_rows, 1))
	return usable_size.y / 2.0 - 0.04 - spacing * float(row)


func _build_strings() -> void:
	var twine: StandardMaterial3D = HOUSE_MATERIALS.get_material("twine")
	var half_length: float = usable_size.x / 2.0
	for row: int in range(string_rows):
		var row_node: Node3D = Node3D.new()
		row_node.name = "String%d" % row
		add_child(row_node)
		for index: int in range(STRING_SEGMENTS):
			var x0: float = -half_length + usable_size.x * float(index) / float(STRING_SEGMENTS)
			var x1: float = -half_length + usable_size.x * float(index + 1) / float(STRING_SEGMENTS)
			var a: Vector3 = Vector3(x0, get_string_y(row, x0), 0.02)
			var b: Vector3 = Vector3(x1, get_string_y(row, x1), 0.02)
			var piece: MeshInstance3D = MeshInstance3D.new()
			var mesh: BoxMesh = BoxMesh.new()
			mesh.size = Vector3(a.distance_to(b) + 0.002, 0.006, 0.006)
			piece.mesh = mesh
			piece.material_override = twine
			piece.position = (a + b) / 2.0
			piece.rotation.z = atan2(b.y - a.y, b.x - a.x)
			row_node.add_child(piece)
		# Small nails holding each end of the string.
		for end_x: float in [-half_length, half_length]:
			var nail: MeshInstance3D = MeshInstance3D.new()
			var nail_mesh: CylinderMesh = CylinderMesh.new()
			nail_mesh.top_radius = 0.006
			nail_mesh.bottom_radius = 0.006
			nail_mesh.height = 0.03
			nail.mesh = nail_mesh
			nail.material_override = HOUSE_MATERIALS.get_material("metal")
			nail.rotation.x = PI / 2.0
			nail.position = Vector3(end_x, _row_top(row), 0.015)
			row_node.add_child(nail)


func _add_clothespins() -> void:
	for memory_id: String in _placed_photos.keys():
		var photo: Node = _placed_photos[memory_id]
		if not photo is FreePlacedPhoto or not is_instance_valid(photo) or photo.has_node("Clothespin"):
			continue
		var placed: FreePlacedPhoto = photo as FreePlacedPhoto
		var card_size: Vector2 = placed.polaroid.get_card_size() if placed.polaroid != null else Vector2(0.18, 0.2)
		# Same size source as the snapping, so the check matches the placement.
		if not is_hanging(placed.position, _photo_half_extents(memory_id, 0.0, Vector3.ONE).y * 2.0):
			continue
		var pin: MeshInstance3D = MeshInstance3D.new()
		pin.name = "Clothespin"
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = Vector3(0.014, 0.05, 0.012)
		pin.mesh = mesh
		pin.material_override = HOUSE_MATERIALS.get_material("clothespin")
		pin.position = Vector3(0.0, card_size.y / 2.0 - PIN_OVERLAP + 0.012, 0.01)
		placed.add_child(pin)
