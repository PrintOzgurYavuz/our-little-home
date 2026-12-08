extends Node3D
## Visual-only neighbourhood around the plot: a street grid with sidewalks,
## street lamps, parked cars and neighbour houses, a park with a pond behind
## the garden, a town skyline and hills on the horizon.
##
## Nothing here has collision; the plot's invisible walls keep the player in
## the garden. Every part is a scaled unit mesh collected into one MultiMesh
## per (shape, material, shadow) so hundreds of houses cost a few draw calls.
## The layout is generated from a fixed seed, so it is identical every run.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const SEED: int = 161226
const ROAD_HALF: float = 3.5
const SIDEWALK: float = 2.5
const LOT_FRONTAGE: float = 22.0
## Houses and lamps farther than this from the plot centre are not built.
const BUILD_RADIUS: float = 240.0
## Parts within this distance of the plot centre cast shadows.
const SHADOW_RADIUS: float = 90.0
const WALL_MATERIALS: Array[String] = ["n_wall_0", "n_wall_1", "n_wall_2", "n_wall_3", "n_wall_4"]
const ROOF_MATERIALS: Array[String] = ["roof", "n_roof_1", "n_roof_2"]
const CAR_MATERIALS: Array[String] = ["car_red", "car_blue", "car_white", "car_green", "charcoal"]

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _meshes: Dictionary = {}
## key -> {"shape", "material", "shadow", "transforms": Array[Transform3D]}
var _batches: Dictionary = {}
var _reserved: Array[Rect2] = []
var _center: Vector2 = Vector2.ZERO
## Transform of the house being built (local +Z faces its road).
var _house: Transform3D = Transform3D.IDENTITY

var plot_area: Rect2 = Rect2()
var house_count: int = 0


## Bodies of the neighbours' houses and garages as [Transform3D, size], so
## VillaExterior can make them solid (this node itself stays visual only).
var solid_boxes: Array = []
## In front of each neighbour's door: {"position": Vector3, "facing": Vector3}
## (facing points at the street), for neighbours standing at home. Also, in
## world space: "path_from"/"path_to" (the front path, door to gate),
## "lawn_center", "lawn_axis" (along the street) and "lawn_size" (Vector2:
## along, across) for the biggest clear patch of front lawn, if any.
var door_spots: Array[Dictionary] = []
## The paved loop around the park's pond, and where people sit on its
## benches: {"position": Vector3 (feet), "facing": Vector3}.
var park_loop: Rect2 = Rect2()
var park_benches: Array[Dictionary] = []
## The top of a park bench's seat.
const PARK_BENCH_SEAT: float = 0.49


## Z of the four east-west streets, north to south.
static func road_lines_z(area: Rect2) -> Array[float]:
	return [area.position.y - 136.0, area.position.y - 36.0, area.end.y + 6.0, area.end.y + 96.0]


## X of the four north-south streets, west to east.
static func road_lines_x(area: Rect2) -> Array[float]:
	return [area.position.x - 144.0, area.position.x - 34.0, area.end.x + 40.0, area.end.x + 150.0]


## How far the player may walk: out to the far side of the outer streets,
## two blocks from the house in every direction.
static func walk_limits(area: Rect2) -> Rect2:
	var edge: float = ROAD_HALF + SIDEWALK
	var xs: Array[float] = road_lines_x(area)
	var zs: Array[float] = road_lines_z(area)
	return Rect2(Vector2(xs[0] - edge, zs[0] - edge), Vector2(xs[3] - xs[0] + edge * 2.0, zs[3] - zs[0] + edge * 2.0))


func build(area: Rect2) -> void:
	plot_area = area
	_center = area.get_center()
	_rng.seed = SEED
	_build_meshes()
	var east_west: Array[float] = road_lines_z(area)
	var north_south: Array[float] = road_lines_x(area)
	var x_range: Vector2 = Vector2(north_south[0] - 110.0, north_south[3] + 110.0)
	var z_range: Vector2 = Vector2(east_west[0] - 100.0, east_west[3] + 100.0)

	# The garden itself and the park behind it stay free of houses.
	_reserved.append(area.grow(1.0))
	var park: Rect2 = Rect2(
		Vector2(north_south[1] + ROAD_HALF + SIDEWALK + 1.0, east_west[1] + ROAD_HALF + SIDEWALK + 1.0),
		Vector2.ZERO)
	park.end = Vector2(north_south[2] - ROAD_HALF - SIDEWALK - 1.0, area.position.y - 1.0)
	_reserved.append(park)

	_build_roads(east_west, north_south, x_range, z_range)
	_build_park(park)
	# Main street first so the houses facing the garden take priority.
	_line_of_lots(true, east_west[2], x_range, -1.0)
	_line_of_lots(true, east_west[2], x_range, 1.0)
	for road_index: int in [1, 3, 0]:
		_line_of_lots(true, east_west[road_index], x_range, -1.0)
		_line_of_lots(true, east_west[road_index], x_range, 1.0)
	for road_x: float in north_south:
		_line_of_lots(false, road_x, z_range, -1.0)
		_line_of_lots(false, road_x, z_range, 1.0)
	_build_parked_cars(east_west[2], area)
	_build_skyline(z_range.x - 90.0)
	_build_hills()
	_commit()


# --- Roads ------------------------------------------------------------------

func _build_roads(east_west: Array[float], north_south: Array[float], x_range: Vector2, z_range: Vector2) -> void:
	var edge: float = ROAD_HALF + SIDEWALK
	for z: float in east_west:
		_flat("box", "asphalt", Vector3((x_range.x + x_range.y) / 2.0, -0.05, z), Vector3(x_range.y - x_range.x, 0.04, ROAD_HALF * 2.0))
		_reserved.append(Rect2(x_range.x, z - edge, x_range.y - x_range.x, edge * 2.0))
		for side: float in [-1.0, 1.0]:
			for span: Vector2 in _gaps(x_range, north_south, edge):
				_flat("box", "concrete", Vector3((span.x + span.y) / 2.0, 0.0, z + side * (ROAD_HALF + SIDEWALK / 2.0)), Vector3(span.y - span.x, 0.12, SIDEWALK))
		for span: Vector2 in _gaps(x_range, north_south, ROAD_HALF):
			_dashes(Vector3(span.x, -0.028, z), Vector3(span.y, -0.028, z))
		_lamps(true, z, x_range, north_south)
	for x: float in north_south:
		_reserved.append(Rect2(x - edge, z_range.x, edge * 2.0, z_range.y - z_range.x))
		for span: Vector2 in _gaps(z_range, east_west, ROAD_HALF):
			_flat("box", "asphalt", Vector3(x, -0.05, (span.x + span.y) / 2.0), Vector3(ROAD_HALF * 2.0, 0.04, span.y - span.x))
			_dashes(Vector3(x, -0.028, span.x), Vector3(x, -0.028, span.y))
		for span: Vector2 in _gaps(z_range, east_west, edge):
			for side: float in [-1.0, 1.0]:
				_flat("box", "concrete", Vector3(x + side * (ROAD_HALF + SIDEWALK / 2.0), 0.0, (span.x + span.y) / 2.0), Vector3(SIDEWALK, 0.12, span.y - span.x))
		_lamps(false, x, z_range, east_west)


## Splits [range.x, range.y] into the pieces between crossing roads.
func _gaps(full: Vector2, crossings: Array[float], half_width: float) -> Array[Vector2]:
	var spans: Array[Vector2] = []
	var start: float = full.x
	for crossing: float in crossings:
		if crossing - half_width > start:
			spans.append(Vector2(start, crossing - half_width))
		start = crossing + half_width
	if full.y > start:
		spans.append(Vector2(start, full.y))
	return spans


func _dashes(from: Vector3, to: Vector3) -> void:
	var length: float = from.distance_to(to)
	var direction: Vector3 = (to - from).normalized()
	var along_x: bool = absf(direction.x) > 0.5
	var distance: float = 2.0
	while distance + 3.0 < length - 2.0:
		var center: Vector3 = from + direction * (distance + 1.5)
		var size: Vector3 = Vector3(3.0, 0.01, 0.14) if along_x else Vector3(0.14, 0.01, 3.0)
		_flat("box", "road_line", center, size)
		distance += 7.0


func _lamps(along_x: bool, road: float, span: Vector2, crossings: Array[float]) -> void:
	var offset: float = ROAD_HALF + 0.5
	var position: float = span.x + 10.0
	var side: float = 1.0
	while position < span.y:
		var near_crossing: bool = false
		for crossing: float in crossings:
			if absf(position - crossing) < ROAD_HALF + SIDEWALK + 2.0:
				near_crossing = true
		var base: Vector3 = Vector3(position, 0.06, road + side * offset) if along_x else Vector3(road + side * offset, 0.06, position)
		if not near_crossing and _flat_distance(base) < BUILD_RADIUS:
			var toward_road: Vector3 = Vector3(0.0, 0.0, -side) if along_x else Vector3(-side, 0.0, 0.0)
			_part("cylinder", "metal_dark", base + Vector3(0.0, 2.8, 0.0), Vector3(0.14, 5.6, 0.14))
			_part("box", "metal_dark", base + Vector3(0.0, 5.55, 0.0) + toward_road * 0.6, Vector3(0.08, 0.08, 0.08) + toward_road.abs() * 1.2)
			_part("box", "metal_dark", base + Vector3(0.0, 5.5, 0.0) + toward_road * 1.2, Vector3(0.45, 0.14, 0.45))
			_part("box", "lamp_glow", base + Vector3(0.0, 5.41, 0.0) + toward_road * 1.2, Vector3(0.36, 0.05, 0.36), Basis.IDENTITY, false)
		position += 32.0
		side = -side


# --- Houses -----------------------------------------------------------------

## Places lots along one side of a road (side -1 = north/west, 1 = south/east).
func _line_of_lots(along_x: bool, road: float, span: Vector2, side: float) -> void:
	var edge: float = ROAD_HALF + SIDEWALK
	var position: float = span.x + LOT_FRONTAGE / 2.0
	while position < span.y - LOT_FRONTAGE / 2.0:
		var width: float = _rng.randf_range(9.0, 13.0)
		var depth: float = _rng.randf_range(8.0, 11.0)
		var setback: float = _rng.randf_range(5.0, 7.5)
		var lot_depth: float = setback + depth + 8.0
		var lot: Rect2
		if along_x:
			var z0: float = road + side * edge
			lot = Rect2(position - LOT_FRONTAGE / 2.0, minf(z0, z0 + side * lot_depth), LOT_FRONTAGE, lot_depth)
		else:
			var x0: float = road + side * edge
			lot = Rect2(minf(x0, x0 + side * lot_depth), position - LOT_FRONTAGE / 2.0, lot_depth, LOT_FRONTAGE)
		var distance: float = lot.get_center().distance_to(_center)
		if distance < BUILD_RADIUS and _is_free(lot):
			_reserved.append(lot)
			var front: float = edge + setback + depth / 2.0
			var origin: Vector3 = Vector3(position, 0.0, road + side * front) if along_x else Vector3(road + side * front, 0.0, position)
			var facing: Vector3 = Vector3(0.0, 0.0, -side) if along_x else Vector3(-side, 0.0, 0.0)
			_build_house(origin, atan2(facing.x, facing.z), width, depth, setback)
			house_count += 1
		position += LOT_FRONTAGE + _rng.randf_range(0.0, 2.5)


func _is_free(lot: Rect2) -> bool:
	var shrunk: Rect2 = lot.grow(-0.2)
	for taken: Rect2 in _reserved:
		if shrunk.intersects(taken):
			return false
	return true


func _build_house(origin: Vector3, yaw: float, width: float, depth: float, setback: float) -> void:
	_house = Transform3D(Basis(Vector3.UP, yaw), origin)
	var floors: int = 2 if _rng.randf() < 0.6 else 1
	var modern: bool = _rng.randf() < 0.22
	var wall: String = "n_wall_0" if modern else WALL_MATERIALS[_rng.randi_range(1, WALL_MATERIALS.size() - 1)]
	var roof: String = ROOF_MATERIALS[_rng.randi_range(0, ROOF_MATERIALS.size() - 1)]
	var height: float = 3.0 * float(floors)
	var half_depth: float = depth / 2.0
	var garage: bool = _rng.randf() < 0.45
	var shift: float = -2.0 if garage else 0.0
	var front_z: float = half_depth
	_local("box", "concrete", Vector3(shift, 0.2, 0.0), Vector3(width + 0.2, 0.4, depth + 0.2))
	_local("box", wall, Vector3(shift, height / 2.0, 0.0), Vector3(width, height, depth))
	solid_boxes.append([_house * Transform3D(Basis.IDENTITY, Vector3(shift, height / 2.0, 0.0)), Vector3(width, height, depth)])
	if modern:
		_local("box", "concrete", Vector3(shift, height + 0.15, 0.0), Vector3(width + 0.6, 0.3, depth + 0.6))
	else:
		_gable_roof(shift, width, depth, height, wall, roof)

	# Front door with a step and a small canopy.
	var door_x: float = shift + _rng.randf_range(-width * 0.25, width * 0.25)
	door_spots.append({"position": _house * Vector3(door_x, 0.04, front_z + 1.7), "facing": _house.basis * Vector3(0.0, 0.0, 1.0)})
	_local("box", "wood_trim", Vector3(door_x, 1.25, front_z + 0.04), Vector3(1.05, 2.2, 0.1))
	_local("box", "concrete", Vector3(door_x, 0.1, front_z + 0.45), Vector3(1.6, 0.2, 0.9))
	_local("box", "white_paint", Vector3(door_x, 2.6, front_z + 0.45), Vector3(1.7, 0.1, 0.9))

	# Windows on every floor, front and back, and one per side wall.
	var count: int = maxi(1, int((width - 1.0) / 2.6))
	for floor_index: int in range(floors):
		var y: float = 3.0 * float(floor_index) + 1.75
		for window_index: int in range(count):
			var x: float = shift - width / 2.0 + width * (float(window_index) + 0.5) / float(count)
			if floor_index > 0 or absf(x - door_x) > 1.3:
				_window(Vector3(x, y, front_z), false)
			_window(Vector3(x, y, -half_depth), false)
		for side: float in [-1.0, 1.0]:
			_window(Vector3(shift + side * width / 2.0, y, 0.0), true)

	var lot_front: float = front_z + setback
	_local("box", "paving", Vector3(door_x, 0.02, (front_z + 0.9 + lot_front) / 2.0), Vector3(1.3, 0.04, lot_front - front_z - 0.9))
	var drive_x: float = door_x
	if garage:
		var garage_x: float = shift + width / 2.0 + 2.1
		_local("box", wall, Vector3(garage_x, 1.5, front_z - 3.6), Vector3(4.2, 3.0, 6.4))
		solid_boxes.append([_house * Transform3D(Basis.IDENTITY, Vector3(garage_x, 1.5, front_z - 3.6)), Vector3(4.2, 3.0, 6.4)])
		_local("box", "concrete", Vector3(garage_x, 3.08, front_z - 3.6), Vector3(4.5, 0.16, 6.7))
		_local("box", "garage_door", Vector3(garage_x, 1.15, front_z - 0.38), Vector3(3.0, 2.2, 0.06))
		_local("box", "paving", Vector3(garage_x, 0.02, (front_z - 0.4 + lot_front) / 2.0), Vector3(3.4, 0.04, lot_front - front_z + 0.4))
		drive_x = garage_x
	if not modern and _rng.randf() < 0.55:
		_local("box", "brick", Vector3(shift + width * 0.28, height + 1.3, -half_depth * 0.35), Vector3(0.7, 2.6, 0.7))

	# Front boundary: a hedge or a white fence with gaps for the path and drive.
	var fence: String = "hedge" if _rng.randf() < 0.55 else "white_paint"
	var fence_height: float = 0.85 if fence == "hedge" else 0.9
	var fence_depth: float = 0.5 if fence == "hedge" else 0.08
	var gaps: Array[Vector2] = [Vector2(door_x - 0.8, door_x + 0.8)]
	if garage:
		gaps.append(Vector2(drive_x - 1.9, drive_x + 1.9))
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var start: float = -LOT_FRONTAGE / 2.0 + 0.6
	for gap: Vector2 in gaps:
		if gap.x > start + 0.2:
			_local("box", fence, Vector3((start + gap.x) / 2.0, fence_height / 2.0, lot_front - 0.4), Vector3(gap.x - start, fence_height, fence_depth))
		start = maxf(start, gap.y)
	var end: float = LOT_FRONTAGE / 2.0 - 0.6
	if end > start + 0.2:
		_local("box", fence, Vector3((start + end) / 2.0, fence_height / 2.0, lot_front - 0.4), Vector3(end - start, fence_height, fence_depth))

	# A garden tree in front and one or two behind.
	var front_tree_x: float = (-LOT_FRONTAGE / 2.0 + 2.5) if door_x > shift or garage else (LOT_FRONTAGE / 2.0 - 2.5)
	_note_front_yard(door_x, drive_x if garage else INF, front_tree_x, front_z, lot_front)
	_tree(_house * Vector3(front_tree_x, 0.0, front_z + setback * 0.5), _rng.randf_range(0.75, 1.05))
	for tree_index: int in range(_rng.randi_range(1, 2)):
		_tree(_house * Vector3(_rng.randf_range(-8.0, 8.0), 0.0, -half_depth - _rng.randf_range(3.5, 6.5)), _rng.randf_range(0.8, 1.2))


## Adds the front path and the clear lawn to the house's door spot (for the
## neighbours' chores: sweeping the path, mowing and watering the lawn).
func _note_front_yard(door_x: float, drive_x: float, tree_x: float, front_z: float, lot_front: float) -> void:
	var spot: Dictionary = door_spots[door_spots.size() - 1]
	spot["path_from"] = _house * Vector3(door_x, 0.04, front_z + 1.3)
	spot["path_to"] = _house * Vector3(door_x, 0.04, lot_front - 1.0)
	var blocked: Array[Vector2] = [Vector2(door_x - 1.0, door_x + 1.0), Vector2(tree_x - 1.7, tree_x + 1.7)]
	if drive_x != INF:
		blocked.append(Vector2(drive_x - 2.0, drive_x + 2.0))
	blocked.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var best: Vector2 = Vector2.ZERO
	var start: float = -LOT_FRONTAGE / 2.0 + 1.0
	for gap: Vector2 in blocked + [Vector2(LOT_FRONTAGE / 2.0 - 1.0, INF)]:
		if gap.x - start > best.y - best.x:
			best = Vector2(start, gap.x)
		start = maxf(start, gap.y)
	var z0: float = front_z + 1.4
	var z1: float = lot_front - 1.2
	if best.y - best.x < 3.0 or z1 - z0 < 2.0:
		return
	spot["lawn_center"] = _house * Vector3((best.x + best.y) / 2.0, 0.04, (z0 + z1) / 2.0)
	spot["lawn_axis"] = _house.basis * Vector3.RIGHT
	spot["lawn_size"] = Vector2(best.y - best.x, z1 - z0)


func _gable_roof(shift: float, width: float, depth: float, height: float, wall: String, roof: String) -> void:
	var half: float = depth / 2.0
	var rise: float = clampf(depth * 0.32, 2.0, 3.0)
	var overhang: float = 0.45
	var angle: float = atan2(rise, half)
	var length: float = (half + overhang) / cos(angle)
	var thickness: float = 0.18
	# Wall-coloured gable triangle under the slopes (PrismMesh turned so its ridge runs along X).
	_local("prism", wall, Vector3(shift, height + rise / 2.0, 0.0), Vector3(depth, rise, width), Basis(Vector3.UP, PI / 2.0))
	for side: float in [-1.0, 1.0]:
		var mid_z: float = side * (half + overhang) / 2.0
		var mid_y: float = height + rise - (half + overhang) / 2.0 * tan(angle)
		var normal: Vector3 = Vector3(0.0, cos(angle), side * sin(angle))
		_local("box", roof, Vector3(shift, mid_y, mid_z) + normal * thickness / 2.0,
			Vector3(width + overhang * 2.0, thickness, length), Basis(Vector3.RIGHT, side * angle))


func _window(local_center: Vector3, on_side: bool) -> void:
	var lit: bool = _rng.randf() < 0.22
	var glass: String = "window_lit" if lit else "window_dark"
	var outward: float = signf(local_center.x if on_side else local_center.z)
	if on_side:
		# Side windows sit on a wall whose centre is offset by the house shift.
		_local("box", "white_paint", local_center + Vector3(outward * 0.02, 0.0, 0.0), Vector3(0.06, 1.4, 1.25))
		_local("box", glass, local_center + Vector3(outward * 0.04, 0.0, 0.0), Vector3(0.06, 1.2, 1.05), Basis.IDENTITY, false)
	else:
		_local("box", "white_paint", local_center + Vector3(0.0, 0.0, outward * 0.02), Vector3(1.3, 1.4, 0.06))
		_local("box", glass, local_center + Vector3(0.0, 0.0, outward * 0.04), Vector3(1.1, 1.2, 0.06), Basis.IDENTITY, false)


# --- Park, cars, trees ------------------------------------------------------

func _build_park(park: Rect2) -> void:
	var pond_center: Vector2 = Vector2(park.get_center().x, park.position.y + park.size.y * 0.45)
	var pond_size: Vector2 = Vector2(minf(22.0, park.size.x * 0.3), minf(11.0, park.size.y * 0.4))
	# The water itself is a real, walk-in pool built by VillaGardenExtras
	# (park_pool_rect); only the paths, trees and reeds around it are here.
	# Rectangular path loop around the pond, and a link to the back street.
	var loop: Rect2 = Rect2(pond_center - pond_size / 2.0 - Vector2(6.0, 4.0), pond_size + Vector2(12.0, 8.0))
	for z: float in [loop.position.y, loop.end.y]:
		_flat("box", "paving", Vector3(loop.get_center().x, 0.0, z), Vector3(loop.size.x + 1.6, 0.04, 1.6))
	for x: float in [loop.position.x, loop.end.x]:
		_flat("box", "paving", Vector3(x, 0.0, loop.get_center().y), Vector3(1.6, 0.04, loop.size.y))
	_flat("box", "paving", Vector3(loop.get_center().x, 0.0, (park.position.y + loop.position.y) / 2.0), Vector3(1.6, 0.04, loop.position.y - park.position.y))
	park_loop = loop
	for bench_index: int in range(4):
		var x: float = loop.position.x + loop.size.x * (0.25 + 0.5 * float(bench_index % 2))
		var z: float = loop.position.y + 1.4 if bench_index < 2 else loop.end.y - 1.4
		var facing: float = 1.0 if bench_index < 2 else -1.0
		# A sitter's feet: under the seat's top by the sit drop, a little in
		# front of the backrest (the same spot the player's Seat gives).
		park_benches.append({"position": Vector3(x, PARK_BENCH_SEAT - Seat.SIT_DROP, z - facing * 0.05), "facing": Vector3(0.0, 0.0, facing)})
		var bench: Node3D = Node3D.new()
		bench.name = "ParkBench_%d" % bench_index
		bench.position = Vector3(x, 0.0, z)
		bench.set_meta("place_name", "Park bench")
		bench.set_meta("footprint", Vector3(1.7, 0.98, 0.5))
		bench.set_meta("back_direction", Vector3(0.0, 0.0, -facing))
		add_child(bench)
		Seat.attach(bench, {"pose": "Sit", "spacing": 0.55, "height": PARK_BENCH_SEAT})
		_part("box", "wood_plank_light", Vector3(x, 0.45, z), Vector3(1.7, 0.08, 0.5))
		_part("box", "wood_plank_light", Vector3(x, 0.75, z - facing * 0.25), Vector3(1.7, 0.45, 0.06))
		for leg: float in [-0.7, 0.7]:
			_part("box", "metal_dark", Vector3(x + leg, 0.22, z), Vector3(0.06, 0.44, 0.45))
	# Trees scattered around, clear of the pond and the paths.
	var placed: int = 0
	var attempts: int = 0
	while placed < 34 and attempts < 400:
		attempts += 1
		var point: Vector2 = Vector2(_rng.randf_range(park.position.x + 2.0, park.end.x - 2.0), _rng.randf_range(park.position.y + 2.0, park.end.y - 2.0))
		var relative: Vector2 = (point - pond_center) / (pond_size / 2.0 + Vector2(3.0, 3.0))
		if relative.length() < 1.0 or loop.grow(1.8).has_point(point) and not loop.grow(-1.8).has_point(point):
			continue
		if absf(point.x - loop.get_center().x) < 2.0 and point.y < loop.position.y:
			continue
		_tree(Vector3(point.x, 0.0, point.y), _rng.randf_range(0.8, 1.35))
		placed += 1
	# Reeds and bushes on the pond edge.
	for bush_index: int in range(10):
		var angle: float = TAU * float(bush_index) / 10.0 + _rng.randf_range(-0.2, 0.2)
		var point: Vector2 = pond_center + Vector2(cos(angle) * (pond_size.x / 2.0 + 1.2), sin(angle) * (pond_size.y / 2.0 + 1.2))
		var radius: float = _rng.randf_range(0.5, 0.9)
		_part("sphere", "foliage_light" if bush_index % 2 == 0 else "hedge", Vector3(point.x, radius * 0.5, point.y), Vector3(radius * 2.0, radius * 1.3, radius * 2.0))


func _build_parked_cars(street_z: float, area: Rect2) -> void:
	var placed: int = 0
	var attempts: int = 0
	var taken: Array[float] = []
	while placed < 7 and attempts < 60:
		attempts += 1
		var x: float = _rng.randf_range(area.position.x - 60.0, area.end.x + 70.0)
		var blocked: bool = absf(x - area.get_center().x) < 6.0
		for other: float in taken:
			if absf(other - x) < 6.0:
				blocked = true
		if blocked:
			continue
		taken.append(x)
		var side: float = -1.0 if placed % 2 == 0 else 1.0
		_car(Vector3(x, 0.0, street_z + side * (ROAD_HALF - 1.1)), CAR_MATERIALS[_rng.randi_range(0, CAR_MATERIALS.size() - 1)])
		placed += 1


func _car(base: Vector3, paint: String) -> void:
	_part("box", paint, base + Vector3(0.0, 0.62, 0.0), Vector3(4.2, 0.7, 1.8))
	_part("box", "window_dark", base + Vector3(-0.2, 1.22, 0.0), Vector3(2.3, 0.55, 1.62))
	_part("box", paint, base + Vector3(-0.2, 1.52, 0.0), Vector3(2.2, 0.08, 1.56))
	for wheel_x: float in [-1.35, 1.35]:
		for wheel_z: float in [-0.86, 0.86]:
			_part("cylinder", "charcoal", base + Vector3(wheel_x, 0.36, wheel_z), Vector3(0.72, 0.26, 0.72), Basis(Vector3.RIGHT, PI / 2.0))
	_part("box", "lamp_glow", base + Vector3(2.11, 0.72, 0.6), Vector3(0.04, 0.12, 0.3), Basis.IDENTITY, false)
	_part("box", "lamp_glow", base + Vector3(2.11, 0.72, -0.6), Vector3(0.04, 0.12, 0.3), Basis.IDENTITY, false)


func _tree(base: Vector3, size: float) -> void:
	if _rng.randf() < 0.3:
		# Conifer: trunk and two stacked cones.
		var trunk: float = 1.4 * size
		_part("cylinder", "bark", base + Vector3(0.0, trunk / 2.0, 0.0), Vector3(0.3, trunk, 0.3) * Vector3(size, 1.0, size))
		_part("cone", "pine", base + Vector3(0.0, trunk + 1.6 * size, 0.0), Vector3(3.2, 3.6, 3.2) * size)
		_part("cone", "pine", base + Vector3(0.0, trunk + 3.4 * size, 0.0), Vector3(2.3, 2.8, 2.3) * size)
		return
	var trunk_height: float = 2.2 * size
	_part("cylinder", "bark", base + Vector3(0.0, trunk_height / 2.0, 0.0), Vector3(0.34, trunk_height, 0.34) * Vector3(size, 1.0, size))
	var blobs: Array = [[Vector3(0.0, 0.6, 0.0), 1.5, "foliage"], [Vector3(0.55, 0.15, 0.3), 1.05, "foliage_light"], [Vector3(-0.5, 0.3, -0.35), 1.1, "foliage"]]
	for blob: Array in blobs:
		var radius: float = float(blob[1]) * size
		_part("sphere", blob[2], base + Vector3(0.0, trunk_height, 0.0) + (blob[0] as Vector3) * size, Vector3(radius * 2.0, radius * 1.7, radius * 2.0))


# --- Horizon ----------------------------------------------------------------

func _build_skyline(north_edge: float) -> void:
	var materials: Array[String] = ["tower_0", "tower_1", "tower_2", "n_wall_0"]
	for tower_index: int in range(22):
		var x: float = _center.x + _rng.randf_range(-260.0, 320.0)
		var z: float = north_edge - _rng.randf_range(20.0, 150.0)
		var width: float = _rng.randf_range(14.0, 26.0)
		var depth: float = _rng.randf_range(14.0, 24.0)
		var height: float = _rng.randf_range(16.0, 58.0)
		var material: String = materials[_rng.randi_range(0, materials.size() - 1)]
		_part("box", material, Vector3(x, height / 2.0, z), Vector3(width, height, depth), Basis.IDENTITY, false)
		var floor_y: float = 2.4
		while floor_y < height - 1.5:
			_part("box", "window_dark", Vector3(x, floor_y, z), Vector3(width + 0.1, 1.1, depth + 0.1), Basis.IDENTITY, false)
			floor_y += 3.2
		_part("box", "concrete", Vector3(x, height + 0.4, z), Vector3(width * 0.4, 0.8, depth * 0.4), Basis.IDENTITY, false)


func _build_hills() -> void:
	for ring: int in range(2):
		var count: int = 16 if ring == 0 else 20
		for hill_index: int in range(count):
			var angle: float = TAU * float(hill_index) / float(count) + _rng.randf_range(-0.12, 0.12)
			var distance: float = (560.0 if ring == 0 else 900.0) + _rng.randf_range(-60.0, 80.0)
			var radius: float = _rng.randf_range(110.0, 190.0) * (1.0 + 0.5 * float(ring))
			var center: Vector3 = Vector3(_center.x + cos(angle) * distance, -radius * 0.04, _center.y + sin(angle) * distance)
			_part("sphere", "hill" if ring == 0 else "hill_far", center, Vector3(radius * 2.0, radius * (0.34 + 0.2 * float(ring)), radius * 1.6), Basis(Vector3.UP, angle), false)


# --- Batching ---------------------------------------------------------------

func _build_meshes() -> void:
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE
	var prism: PrismMesh = PrismMesh.new()
	prism.size = Vector3.ONE
	var cylinder: CylinderMesh = CylinderMesh.new()
	cylinder.top_radius = 0.5
	cylinder.bottom_radius = 0.5
	cylinder.height = 1.0
	cylinder.radial_segments = 10
	cylinder.rings = 1
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.5
	cone.height = 1.0
	cone.radial_segments = 8
	cone.rings = 1
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 8
	sphere.rings = 5
	_meshes = {"box": box, "prism": prism, "cylinder": cylinder, "cone": cone, "sphere": sphere}


## Adds one part of the current house, in the house's local frame.
func _local(shape: String, material: String, local_center: Vector3, size: Vector3, local_rotation: Basis = Basis.IDENTITY, shadow: bool = true) -> void:
	_part(shape, material, _house * local_center, size, _house.basis * local_rotation, shadow)


## Ground-level flat pieces never cast shadows.
func _flat(shape: String, material: String, center: Vector3, size: Vector3) -> void:
	_part(shape, material, center, size, Basis.IDENTITY, false)


func _part(shape: String, material: String, center: Vector3, size: Vector3, rotation: Basis = Basis.IDENTITY, shadow: bool = true) -> void:
	var casts: bool = shadow and _flat_distance(center) < SHADOW_RADIUS
	var key: String = "%s|%s|%s" % [shape, material, casts]
	if not _batches.has(key):
		_batches[key] = {"shape": shape, "material": material, "shadow": casts, "transforms": []}
	(_batches[key]["transforms"] as Array).append(Transform3D(rotation * Basis.from_scale(size), center))


func _flat_distance(point: Vector3) -> float:
	return Vector2(point.x, point.z).distance_to(_center)


func _commit() -> void:
	for key: String in _batches:
		var batch: Dictionary = _batches[key]
		var transforms: Array = batch["transforms"]
		var multimesh: MultiMesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = _meshes[batch["shape"]]
		multimesh.instance_count = transforms.size()
		for index: int in range(transforms.size()):
			multimesh.set_instance_transform(index, transforms[index])
		var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
		instance.name = "Batch_%s_%s" % [batch["shape"], batch["material"]]
		instance.multimesh = multimesh
		instance.material_override = HOUSE_MATERIALS.get_material(batch["material"])
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if batch["shadow"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
	_batches.clear()
