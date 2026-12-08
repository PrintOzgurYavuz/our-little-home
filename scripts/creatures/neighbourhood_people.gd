extends Node3D
class_name NeighbourhoodPeople
## Puts neighbours in the streets around the house, within two blocks, and
## in the park behind the garden. Same layout every run:
## - walkers on the sidewalk loops of the nearby blocks, some with a dog,
##   one jogging;
## - in the park: people walking round the pond (most with a dog), a
##   jogger, and two readers on the benches;
## - at the nearest houses, chores: mowing the front lawn (twice),
##   watering the hedge, sweeping the front path, a phone call at the
##   door, and two neighbours chatting at a gate.

const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")
const SEED: int = 51226
## Sidewalk centre line, from the road's centre line.
const SIDEWALK_OFFSET: float = NEIGHBOURHOOD.ROAD_HALF + NEIGHBOURHOOD.SIDEWALK / 2.0
## Top of the sidewalk kerb.
const SIDEWALK_Y: float = 0.06
const PARK_Y: float = 0.04
const KINDS: PackedStringArray = ["amara", "kwame", "mei", "kenji", "priya", "omar", "mateo", "freya", "sofie", "lukas", "female", "male"]
## The chores at the nearest houses, nearest first ("chat" takes two people).
const HOME_CHORES: PackedStringArray = ["mow", "water", "sweep", "chat", "mow", "phone"]
const JOG_SPEED: float = 2.9
## Lawn rows this far apart; the mower is about half a metre wide.
const MOW_ROW: float = 0.55

var neighbours: Array[Neighbour] = []
var _kinds: Array = []
var _kind_index: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## area: the plot rectangle on X/Z; door_spots from VillaNeighbourhood (with
## the front paths and lawns), park_loop and park_benches from it too.
func build(area: Rect2, door_spots: Array[Dictionary], park_loop: Rect2 = Rect2(), park_benches: Array[Dictionary] = []) -> void:
	_rng.seed = SEED
	NeighbourDog.keep_out = area
	var xs: Array[float] = NEIGHBOURHOOD.road_lines_x(area)
	var zs: Array[float] = NEIGHBOURHOOD.road_lines_z(area)
	_kinds = Array(KINDS)
	_shuffle(_kinds, _rng)
	# [block corners, clockwise?, dog breed or "", jogging?] for each walker:
	# the home block twice (both ways), the block across the main street,
	# and the blocks east and west.
	var walks: Array = [
		[xs[1], xs[2], zs[1], zs[2], true, "beagle", false],
		[xs[1], xs[2], zs[1], zs[2], false, "", true],
		[xs[1], xs[2], zs[2], zs[3], true, "dalmatian", false],
		[xs[2], xs[3], zs[1], zs[2], false, "", false],
		[xs[0], xs[1], zs[1], zs[2], true, "corgi", false],
	]
	for walk: Array in walks:
		var loop: PackedVector3Array = block_loop(walk[0], walk[1], walk[2], walk[3], walk[4])
		_add_walker(loop, str(walk[5]), bool(walk[6]))
	if park_loop.size != Vector2.ZERO:
		_build_park(park_loop, park_benches)
	_build_home_chores(area, door_spots)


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


## The paved loop round the pond, as a walk (corners rounded off a little).
static func park_walk(loop: Rect2, clockwise: bool) -> PackedVector3Array:
	var points: PackedVector3Array = PackedVector3Array()
	var corners: Array[Vector2] = [loop.position, Vector2(loop.end.x, loop.position.y), loop.end, Vector2(loop.position.x, loop.end.y)]
	for index: int in corners.size():
		var corner: Vector2 = corners[index]
		var before: Vector2 = corners[(index + 3) % 4]
		var after: Vector2 = corners[(index + 1) % 4]
		var cut: float = 1.2
		var a: Vector2 = corner + (before - corner).normalized() * cut
		var b: Vector2 = corner + (after - corner).normalized() * cut
		points.append(Vector3(a.x, PARK_Y, a.y))
		points.append(Vector3(b.x, PARK_Y, b.y))
	if not clockwise:
		points.reverse()
	return points


func _build_park(loop: Rect2, benches: Array[Dictionary]) -> void:
	# [clockwise?, dog breed or "", jogging?]
	for walk: Array in [[true, "golden", false], [false, "husky", false], [true, "", true], [false, "dachshund", false]]:
		_add_walker(park_walk(loop, walk[0]), str(walk[1]), bool(walk[2]))
	# Two readers, on benches across the pond from each other.
	for bench_index: int in [0, 3]:
		if bench_index >= benches.size():
			continue
		var bench: Dictionary = benches[bench_index]
		var facing: Vector3 = bench["facing"]
		var reader: Neighbour = _make(facing)
		reader.position = (bench["position"] as Vector3) + Vector3(0.35 if bench_index == 0 else -0.35, 0.0, 0.0)
		var plan: Array[Dictionary] = [{"do": "SitRead", "seconds": 600.0, "face": facing}]
		reader.set_chore("read", plan, _rng.randi())
		_add(reader)


func _build_home_chores(area: Rect2, door_spots: Array[Dictionary]) -> void:
	var centre: Vector2 = area.get_center()
	var spots: Array[Dictionary] = door_spots.duplicate()
	spots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: Vector3 = a["position"]
		var pb: Vector3 = b["position"]
		return Vector2(pa.x, pa.z).distance_to(centre) < Vector2(pb.x, pb.z).distance_to(centre))
	var spot_index: int = 0
	for chore: String in HOME_CHORES:
		# The next house that suits the chore (a lawn for mowing and watering).
		while spot_index < spots.size() and (chore == "mow" or chore == "water") and not spots[spot_index].has("lawn_center"):
			spot_index += 1
		if spot_index >= spots.size():
			return
		var spot: Dictionary = spots[spot_index]
		spot_index += 1
		match chore:
			"mow":
				_add_chore("mow", _mow_plan(spot), spot["facing"])
			"water":
				_add_chore("water", _water_plan(spot), spot["facing"])
			"sweep":
				_add_chore("sweep", _sweep_plan(spot), spot["facing"])
			"phone":
				_add_chore("phone", _phone_plan(spot), spot["facing"])
			"chat":
				var gate: Vector3 = spot.get("path_to", spot["position"])
				var facing: Vector3 = spot["facing"]
				var outside: Vector3 = gate + facing * 1.3
				var plan_in: Array[Dictionary] = [{"go": gate, "speed": 1.0}, {"do": "Talk", "seconds": 600.0, "face": facing}]
				var plan_out: Array[Dictionary] = [{"go": outside, "speed": 1.0}, {"do": "Talk", "seconds": 600.0, "face": -facing}]
				_add_chore("chat", plan_in, facing, 0.0)
				_add_chore("chat", plan_out, -facing, 4.5)


## Up and down the lawn in rows along the street, then back to the start
## for a short rest.
func _mow_plan(spot: Dictionary) -> Array[Dictionary]:
	var centre: Vector3 = spot["lawn_center"]
	var along: Vector3 = spot["lawn_axis"]
	var across: Vector3 = along.cross(Vector3.UP)
	var size: Vector2 = spot["lawn_size"]
	# The mower runs about a metre ahead of the person: keep both on the lawn.
	var half_along: float = maxf(size.x / 2.0 - 1.1, 0.3)
	var rows: int = maxi(2, int((size.y - 0.6) / MOW_ROW))
	var plan: Array[Dictionary] = []
	for row: int in rows:
		var offset: float = -size.y / 2.0 + 0.3 + MOW_ROW * float(row)
		var sign_along: float = 1.0 if row % 2 == 0 else -1.0
		var row_start: Vector3 = centre + across * offset - along * half_along * sign_along
		var row_end: Vector3 = centre + across * offset + along * half_along * sign_along
		# Each row starts a little before the lawn edge, turning there.
		plan.append({"go": row_start - along * 0.6 * sign_along, "speed": 0.75, "style": "Push"})
		plan.append({"go": row_end, "speed": 0.75, "style": "Push"})
	plan.append({"do": "", "seconds": 7.0, "face": spot["facing"]})
	return plan


## Watering the hedge along the front of the lawn, a few spots in turn.
func _water_plan(spot: Dictionary) -> Array[Dictionary]:
	var centre: Vector3 = spot["lawn_center"]
	var along: Vector3 = spot["lawn_axis"]
	var across: Vector3 = along.cross(Vector3.UP)
	var size: Vector2 = spot["lawn_size"]
	var plan: Array[Dictionary] = []
	for part: float in [-0.3, 0.05, 0.32]:
		var stand: Vector3 = centre + along * size.x * part + across * (size.y / 2.0 - 0.6)
		plan.append({"go": stand, "speed": 0.9})
		plan.append({"do": "Water", "seconds": 8.0, "face": across})
	return plan


## Sweeping the front path a little at a time, gate and back.
func _sweep_plan(spot: Dictionary) -> Array[Dictionary]:
	var from: Vector3 = spot.get("path_from", spot["position"])
	var to: Vector3 = spot.get("path_to", spot["position"])
	var along: Vector3 = to - from
	along.y = 0.0
	var length: float = along.length()
	var direction: Vector3 = along / length if length > 0.01 else Vector3(spot["facing"])
	var drift_speed: float = 0.14
	var seconds: float = maxf(length, 1.0) / drift_speed
	return [
		{"go": from, "speed": 0.8},
		{"do": "Sweep", "seconds": seconds, "face": direction, "drift": direction * drift_speed},
		{"do": "", "seconds": 3.0, "face": direction},
		{"do": "Sweep", "seconds": seconds, "face": -direction, "drift": -direction * drift_speed},
	]


## On the phone at the door, pacing a little between calls.
func _phone_plan(spot: Dictionary) -> Array[Dictionary]:
	var door: Vector3 = spot.get("path_from", spot["position"])
	var facing: Vector3 = spot["facing"]
	var side: Vector3 = facing.cross(Vector3.UP)
	return [
		{"go": door + side * 0.8, "speed": 0.7},
		{"do": "Phone", "seconds": 9.0, "face": facing + side * 0.4},
		{"go": door - side * 0.8, "speed": 0.7},
		{"do": "Phone", "seconds": 9.0, "face": facing - side * 0.4},
	]


func _add_walker(loop: PackedVector3Array, dog_breed: String, jogging: bool) -> void:
	var person: Neighbour = Neighbour.new()
	person.setup(_next_kind(), loop, _rng.randi_range(0, loop.size() - 1), _rng.randi(), Vector3(0.0, 0.0, 1.0))
	if jogging:
		person.walk_speed = JOG_SPEED
	if dog_breed != "":
		person.walk_dog(dog_breed)
	_add(person)


func _add_chore(chore: String, plan: Array[Dictionary], facing: Vector3, chat_offset: float = 0.0) -> void:
	var person: Neighbour = _make(facing)
	person.set_chore(chore, plan, _rng.randi(), chat_offset)
	_add(person)


func _make(facing: Vector3) -> Neighbour:
	var person: Neighbour = Neighbour.new()
	person.setup(_next_kind(), PackedVector3Array(), 0, _rng.randi(), facing)
	return person


func _add(person: Neighbour) -> void:
	person.name = "Neighbour%d" % neighbours.size()
	add_child(person)
	neighbours.append(person)


func _next_kind() -> String:
	var kind: String = str(_kinds[_kind_index % _kinds.size()])
	_kind_index += 1
	return kind


static func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for index: int in range(items.size() - 1, 0, -1):
		var other: int = rng.randi_range(0, index)
		var swap: Variant = items[index]
		items[index] = items[other]
		items[other] = swap
