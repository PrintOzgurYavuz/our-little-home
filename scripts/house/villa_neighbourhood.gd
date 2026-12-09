extends Node3D
## Visual-only neighbourhood around the plot: a street grid with sidewalks,
## street lamps and neighbour houses (Blender models of the town library), a
## park with a pond behind the garden, a skyline of towers and hills on the
## horizon. The cars that drive and park are TownTraffic's.
##
## Nothing here has collision; the plot's invisible walls keep the player in
## the garden. Every part is a scaled unit mesh collected into one MultiMesh
## per (shape, material, shadow) so hundreds of houses cost a few draw calls.
## The layout is generated from a fixed seed, so it is identical every run.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
## Library families of the town (assets/blender/scripts/families/town.py).
const HOUSE_FAMILY: String = "town_house"
const TOWER_FAMILY: String = "town_tower"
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

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _meshes: Dictionary = {}
## key -> {"shape", "material", "shadow", "transforms": Array[Transform3D]}
var _batches: Dictionary = {}
var _reserved: Array[Rect2] = []
var _center: Vector2 = Vector2.ZERO
## Transform of the house being built (local +Z faces its road).
var _house: Transform3D = Transform3D.IDENTITY
## Town library models: id -> {"mesh": Mesh, "size": Vector3 (Godot axes), "door": Vector3 (local)}.
var _houses: Array[String] = []
var _towers: Array[String] = []
var _models: Dictionary = {}
var _last_house: String = ""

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
		var model: String = _pick_house()
		var size: Vector3 = _model_size(model)
		var width: float = size.x
		var depth: float = size.z
		var setback: float = _rng.randf_range(4.5, 7.0)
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
			_build_house(origin, atan2(facing.x, facing.z), model, setback)
			house_count += 1
		position += LOT_FRONTAGE + _rng.randf_range(0.0, 2.5)


func _is_free(lot: Rect2) -> bool:
	var shrunk: Rect2 = lot.grow(-0.2)
	for taken: Rect2 in _reserved:
		if shrunk.intersects(taken):
			return false
	return true


func _build_house(origin: Vector3, yaw: float, model: String, setback: float) -> void:
	_house = Transform3D(Basis(Vector3.UP, yaw), origin)
	var size: Vector3 = _model_size(model)
	var half_depth: float = size.z / 2.0
	_model_part(model, _house)
	solid_boxes.append([_house * Transform3D(Basis.IDENTITY, Vector3(0.0, size.y / 2.0, 0.0)), Vector3(size.x - 0.4, size.y, size.z - 0.4)])
	# The neighbour stands outside the model's own front door.
	var door: Vector3 = _model_door(model)
	var door_x: float = door.x
	var front_z: float = maxf(half_depth, door.z)
	door_spots.append({"position": _house * Vector3(door_x, 0.04, front_z + 1.2), "facing": _house.basis * Vector3(0.0, 0.0, 1.0)})
	var lot_front: float = half_depth + setback
	_local("box", "paving", Vector3(door_x, 0.02, (front_z + 0.3 + lot_front) / 2.0), Vector3(1.3, 0.04, lot_front - front_z - 0.3))
	var garage: bool = false
	var drive_x: float = door_x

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
	var front_tree_x: float = (-LOT_FRONTAGE / 2.0 + 2.5) if door_x > 0.0 else (LOT_FRONTAGE / 2.0 - 2.5)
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


# --- Park, trees ------------------------------------------------------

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
	# Towers of the town library, far behind the northern streets; a few
	# mid-rise blocks to the east and west.
	if _towers.is_empty():
		return
	for tower_index: int in range(18):
		var x: float = _center.x + _rng.randf_range(-260.0, 320.0)
		var z: float = north_edge - _rng.randf_range(20.0, 150.0)
		var model: String = _towers[_rng.randi_range(0, _towers.size() - 1)]
		var scale: float = _rng.randf_range(0.75, 1.2)
		var turn: Basis = Basis(Vector3.UP, PI * float(_rng.randi_range(0, 3)) / 2.0)
		_model_part(model, Transform3D(turn.scaled(Vector3.ONE * scale), Vector3(x, 0.0, z)), false)
	for side: float in [-1.0, 1.0]:
		for block_index: int in range(3):
			var model: String = _towers[_towers.size() - 1]
			var x: float = _center.x + side * _rng.randf_range(300.0, 380.0)
			var z: float = _center.y + _rng.randf_range(-120.0, 120.0)
			_model_part(model, Transform3D(Basis(Vector3.UP, side * PI / 2.0), Vector3(x, 0.0, z)), false)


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
	_load_models()


## Loads the town library: houses and towers, with their sizes and doors.
func _load_models() -> void:
	ASSET_CATALOG.ensure_loaded()
	for asset_id: String in ASSET_CATALOG.all_ids():
		var entry: Dictionary = ASSET_CATALOG.get_entry(asset_id)
		var family: String = str(entry.get("family", ""))
		if family != HOUSE_FAMILY and family != TOWER_FAMILY:
			continue
		var path: String = str(entry.get("res_path", ""))
		var scene: PackedScene = load(path) as PackedScene if path != "" and ResourceLoader.exists(path) else null
		if scene == null:
			continue
		var root: Node = scene.instantiate()
		var mesh: Mesh = null
		for child: Node in root.find_children("*", "MeshInstance3D", true, false):
			mesh = (child as MeshInstance3D).mesh
			break
		root.free()
		if mesh == null:
			continue
		var size: Array = entry.get("size_m", [10.0, 10.0, 6.0])
		# Blender X width, Y depth, Z height -> Godot x, z, y.
		var door: Array = (entry.get("anchors", {}) as Dictionary).get("door", [0.0, -float(size[1]) / 2.0, 0.0])
		_models[asset_id] = {
			"mesh": mesh,
			"size": Vector3(float(size[0]), float(size[2]), float(size[1])),
			"door": Vector3(float(door[0]), 0.0, -float(door[1])),
		}
		_meshes["model:" + asset_id] = mesh
		if family == HOUSE_FAMILY:
			_houses.append(asset_id)
		else:
			_towers.append(asset_id)
	_houses.sort()
	_towers.sort()


## A house design, never the same as the one just built.
func _pick_house() -> String:
	if _houses.is_empty():
		return ""
	var pick: String = _houses[_rng.randi_range(0, _houses.size() - 1)]
	if pick == _last_house and _houses.size() > 1:
		pick = _houses[(_houses.find(pick) + 1 + _rng.randi_range(0, _houses.size() - 2)) % _houses.size()]
	_last_house = pick
	return pick


func _model_size(model: String) -> Vector3:
	return (_models[model]["size"] as Vector3) if _models.has(model) else Vector3(10.0, 7.0, 9.0)


func _model_door(model: String) -> Vector3:
	return (_models[model]["door"] as Vector3) if _models.has(model) else Vector3(0.0, 0.0, 4.5)


## One library model placed by a transform (batched with its twins).
func _model_part(model: String, xform: Transform3D, shadow: bool = true) -> void:
	if not _models.has(model):
		return
	var casts: bool = shadow and _flat_distance(xform.origin) < SHADOW_RADIUS
	var key: String = "model:%s|%s" % [model, casts]
	if not _batches.has(key):
		_batches[key] = {"shape": "model:" + model, "material": "", "shadow": casts, "transforms": []}
	(_batches[key]["transforms"] as Array).append(xform)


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
		instance.name = ("Batch_%s_%s" % [batch["shape"], batch["material"]]).replace(":", "_")
		instance.multimesh = multimesh
		if str(batch["material"]) != "":
			instance.material_override = HOUSE_MATERIALS.get_material(batch["material"])
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if batch["shadow"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
	_batches.clear()
