extends Node3D
class_name NeighbourhoodPeople
## Puts a few neighbours in the streets around the house, within two blocks:
## walkers on the sidewalk loops of the nearby blocks and a few people
## standing in front of the nearest houses. Same layout every run.

const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")
const SEED: int = 51226
## Sidewalk centre line, from the road's centre line.
const SIDEWALK_OFFSET: float = NEIGHBOURHOOD.ROAD_HALF + NEIGHBOURHOOD.SIDEWALK / 2.0
## Top of the sidewalk kerb.
const SIDEWALK_Y: float = 0.06
const STANDING_COUNT: int = 3
const KINDS: PackedStringArray = ["amara", "kwame", "mei", "kenji", "priya", "omar", "mateo", "freya", "sofie", "lukas", "female", "male"]

var neighbours: Array[Neighbour] = []


## area: the plot rectangle on X/Z; door_spots from VillaNeighbourhood.
func build(area: Rect2, door_spots: Array[Dictionary]) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	var xs: Array[float] = NEIGHBOURHOOD.road_lines_x(area)
	var zs: Array[float] = NEIGHBOURHOOD.road_lines_z(area)
	# [block corners, clockwise?] for each walker: the home block twice (both
	# ways), the block across the main street, and the blocks east and west.
	var walks: Array = [
		[xs[1], xs[2], zs[1], zs[2], true],
		[xs[1], xs[2], zs[1], zs[2], false],
		[xs[1], xs[2], zs[2], zs[3], true],
		[xs[2], xs[3], zs[1], zs[2], false],
		[xs[0], xs[1], zs[1], zs[2], true],
	]
	var kinds: Array = Array(KINDS)
	_shuffle(kinds, rng)
	var kind_index: int = 0
	for walk: Array in walks:
		var loop: PackedVector3Array = block_loop(walk[0], walk[1], walk[2], walk[3], walk[4])
		var start: int = rng.randi_range(0, loop.size() - 1)
		_add_neighbour(str(kinds[kind_index % kinds.size()]), loop, start, rng.randi(), Vector3(0.0, 0.0, 1.0))
		kind_index += 1
	# People standing at the doors nearest to the garden.
	var centre: Vector2 = area.get_center()
	var spots: Array[Dictionary] = door_spots.duplicate()
	spots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: Vector3 = a["position"]
		var pb: Vector3 = b["position"]
		return Vector2(pa.x, pa.z).distance_to(centre) < Vector2(pb.x, pb.z).distance_to(centre))
	for index: int in range(mini(STANDING_COUNT, spots.size())):
		# Every other nearest house, so they are not all next door to each other.
		var spot: Dictionary = spots[mini(index * 2, spots.size() - 1)]
		_add_neighbour(str(kinds[kind_index % kinds.size()]), PackedVector3Array(), 0, rng.randi(), spot["facing"], spot["position"])
		kind_index += 1


## The sidewalk loop on the inner side of the four streets around a block.
static func block_loop(x_west: float, x_east: float, z_north: float, z_south: float, clockwise: bool) -> PackedVector3Array:
	var w: float = x_west + SIDEWALK_OFFSET
	var e: float = x_east - SIDEWALK_OFFSET
	var n: float = z_north + SIDEWALK_OFFSET
	var s: float = z_south - SIDEWALK_OFFSET
	var points: PackedVector3Array = PackedVector3Array([
		Vector3(w, SIDEWALK_Y, n), Vector3(e, SIDEWALK_Y, n), Vector3(e, SIDEWALK_Y, s), Vector3(w, SIDEWALK_Y, s),
	])
	if not clockwise:
		points.reverse()
	return points


func _add_neighbour(kind: String, loop: PackedVector3Array, start: int, seed_value: int, facing: Vector3, at: Vector3 = Vector3.ZERO) -> void:
	var person: Neighbour = Neighbour.new()
	person.name = "Neighbour%d" % neighbours.size()
	person.setup(kind, loop, start, seed_value, facing)
	if loop.is_empty():
		person.position = at
	add_child(person)
	neighbours.append(person)


static func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for index: int in range(items.size() - 1, 0, -1):
		var other: int = rng.randi_range(0, index)
		var swap: Variant = items[index]
		items[index] = items[other]
		items[other] = swap
