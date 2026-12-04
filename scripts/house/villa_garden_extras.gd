extends Node3D
class_name VillaGardenExtras

## Garden life around the villa, added on top of the plain garden built by
## villa_exterior.gd: string lights and decor on the pergola, a lounge corner,
## a barbecue, a record player by the pool, a dog house, a timber fence with a
## back gate into the park behind the house, and a garage with a car.
## All positions are world X/Z (house corner at 0, 0; garden behind the house
## is -Z, the street is +Z).

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")
const FENCE_HEIGHT: float = 1.35
const BOUNDARY_HEIGHT: float = 3.0
const GROUND_TOP: float = -0.02
## Back gate in the north fence, leading into the park.
const GATE_X: float = 26.3
const GATE_WIDTH: float = 1.3
## Garage footprint and its door opening (south face, towards the street).
const GARAGE: Rect2 = Rect2(19.0, 4.0, 6.5, 7.5)
const GARAGE_HEIGHT: float = 2.8
const GARAGE_DOOR_WIDTH: float = 4.0
const GARAGE_DOOR_HEIGHT: float = 2.3
const GARAGE_DRIVEWAY: Rect2 = Rect2(19.75, 11.5, 5.0, 6.5)

var plot: Rect2 = Rect2()
var park: Rect2 = Rect2()


## plot_area: the garden in world X/Z; pergola: the pergola deck rect.
func build(plot_area: Rect2, pergola: Rect2, driveway: Rect2) -> void:
	plot = plot_area
	park = _park_rect(plot_area)
	_pergola_decor(pergola)
	_lounge_corner(Vector2(-3.25, -7.5))
	_barbecue(Vector3(17.6, 0.0, -13.6))
	_record_player_corner(Vector3(2.0, 0.0, -9.35))
	_dog_house(Vector3(-4.2, 0.0, 4.2))
	_fence(driveway)
	_park_access()
	_garage()


# --- Park behind the house --------------------------------------------------

## Same rectangle the neighbourhood keeps free for its park.
static func _park_rect(area: Rect2) -> Rect2:
	var margin: float = NEIGHBOURHOOD.ROAD_HALF + NEIGHBOURHOOD.SIDEWALK + 1.0
	var start: Vector2 = Vector2(area.position.x - 34.0 + margin, area.position.y - 36.0 + margin)
	var end: Vector2 = Vector2(area.end.x + 40.0 - margin, area.position.y)
	return Rect2(start, end - start)


## The park pool, where the neighbourhood draws its pond: a rectangle inside
## the pond's oval so the reeds and the path loop stay around it.
static func park_pool_rect(area: Rect2) -> Rect2:
	# Mirrors villa_neighbourhood.gd's park and pond sizes.
	var margin: float = NEIGHBOURHOOD.ROAD_HALF + NEIGHBOURHOOD.SIDEWALK + 1.0
	var start: Vector2 = Vector2(area.position.x - 34.0 + margin, area.position.y - 36.0 + margin)
	var end: Vector2 = Vector2(area.end.x + 40.0 - margin, area.position.y - 1.0)
	var neighbourhood_park: Rect2 = Rect2(start, end - start)
	var pond_center: Vector2 = Vector2(neighbourhood_park.get_center().x, neighbourhood_park.position.y + neighbourhood_park.size.y * 0.45)
	var pond_size: Vector2 = Vector2(minf(22.0, neighbourhood_park.size.x * 0.3), minf(11.0, neighbourhood_park.size.y * 0.4))
	var size: Vector2 = (pond_size * 0.7).round()
	return Rect2(pond_center - size / 2.0, size)


## outer minus every hole, as a few non-overlapping rectangles (a grid cut at
## the holes' edges, cells inside a hole left out, then merged along rows).
static func subtract_rects(outer: Rect2, holes: Array[Rect2]) -> Array[Rect2]:
	var xs: Array[float] = [outer.position.x, outer.end.x]
	var zs: Array[float] = [outer.position.y, outer.end.y]
	for hole: Rect2 in holes:
		var clipped: Rect2 = hole.intersection(outer)
		if clipped.size.x <= 0.0 or clipped.size.y <= 0.0:
			continue
		xs.append_array([clipped.position.x, clipped.end.x])
		zs.append_array([clipped.position.y, clipped.end.y])
	xs.sort()
	zs.sort()
	var result: Array[Rect2] = []
	for zi: int in range(zs.size() - 1):
		if zs[zi + 1] - zs[zi] < 0.001:
			continue
		var run: Rect2 = Rect2()
		for xi: int in range(xs.size() - 1):
			if xs[xi + 1] - xs[xi] < 0.001:
				continue
			var cell: Rect2 = Rect2(xs[xi], zs[zi], xs[xi + 1] - xs[xi], zs[zi + 1] - zs[zi])
			var inside_hole: bool = false
			for hole: Rect2 in holes:
				if hole.has_point(cell.get_center()):
					inside_hole = true
					break
			if inside_hole:
				if run.size.x > 0.0:
					result.append(run)
				run = Rect2()
			elif run.size.x > 0.0:
				run = run.merge(cell)
			else:
				run = cell
		if run.size.x > 0.0:
			result.append(run)
	return result


func _park_access() -> void:
	# Walkable ground under the park (the park itself is visual only), open
	# where the pool is dug in.
	var pool: Rect2 = park_pool_rect(plot)
	var pieces: Array[Rect2] = subtract_rects(park, [pool])
	for piece: Rect2 in pieces:
		_box_body("ParkGround", Vector3(piece.get_center().x, GROUND_TOP - 0.1, piece.get_center().y),
			Vector3(piece.size.x, 0.2, piece.size.y), "", "villa_exterior", false)
	_park_pool(pool)
	var center: Vector2 = park.get_center()
	_invisible_wall("ParkBoundary", Vector3(center.x, BOUNDARY_HEIGHT / 2.0, park.position.y), Vector3(park.size.x, BOUNDARY_HEIGHT, 0.2))
	_invisible_wall("ParkBoundary", Vector3(park.position.x, BOUNDARY_HEIGHT / 2.0, center.y), Vector3(0.2, BOUNDARY_HEIGHT, park.size.y))
	_invisible_wall("ParkBoundary", Vector3(park.end.x, BOUNDARY_HEIGHT / 2.0, center.y), Vector3(0.2, BOUNDARY_HEIGHT, park.size.y))
	# Stepping stones from the pergola to the back gate, then a gravel path
	# into the park towards the pond.
	var stones: Array[Vector2] = []
	for step: int in range(8):
		stones.append(Vector2(lerpf(22.6, GATE_X, float(step) / 7.0), -10.4))
	for step: int in range(13):
		stones.append(Vector2(GATE_X, lerpf(-11.2, plot.position.y + 0.6, float(step) / 12.0)))
	for index: int in range(stones.size()):
		var stone: MeshInstance3D = _visual_box("SteppingStone", Vector3(stones[index].x, 0.0, stones[index].y), Vector3(0.55, 0.05, 0.42), "stone")
		stone.rotation.y = sin(float(index) * 2.3) * 0.3
	var gravel_length: float = 12.0
	_visual_box("ParkPath", Vector3(GATE_X, -0.005, plot.position.y - gravel_length / 2.0), Vector3(1.5, 0.03, gravel_length), "paving")
	# A bench just outside the gate, looking back at the house.
	_bench(Vector3(GATE_X + 2.2, 0.0, plot.position.y - 3.0), PI)


## A real but shallow pool in the park: a tiled basin 0.6 m deep (a jump
## gets you out from anywhere), stone coping, and steps at the east end.
func _park_pool(pool: Rect2) -> void:
	const DEPTH: float = 0.6
	const WALL: float = 0.25
	var center: Vector2 = pool.get_center()
	_box_body("ParkPoolFloor", Vector3(center.x, -DEPTH - 0.1, center.y), Vector3(pool.size.x, 0.2, pool.size.y), "pool_tile", "villa_park_pool", true)
	var wall_height: float = DEPTH + GROUND_TOP
	var wall_y: float = -DEPTH + wall_height / 2.0
	for side: Array in [
		[Vector3(center.x, wall_y, pool.position.y - WALL / 2.0), Vector3(pool.size.x + WALL * 2.0, wall_height, WALL)],
		[Vector3(center.x, wall_y, pool.end.y + WALL / 2.0), Vector3(pool.size.x + WALL * 2.0, wall_height, WALL)],
		[Vector3(pool.position.x - WALL / 2.0, wall_y, center.y), Vector3(WALL, wall_height, pool.size.y)],
		[Vector3(pool.end.x + WALL / 2.0, wall_y, center.y), Vector3(WALL, wall_height, pool.size.y)],
	]:
		_box_body("ParkPoolWall", side[0], side[1], "pool_tile", "villa_park_pool", true)
	var water: MeshInstance3D = _visual_box("ParkPoolWater", Vector3(center.x, -0.17, center.y), Vector3(pool.size.x - 0.01, 0.02, pool.size.y - 0.01), "pool_water")
	water.add_to_group("villa_park_pool")
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Stone coping, a little proud of the grass, overlapping the wall tops.
	var coping: float = 0.4
	for edge: Array in [
		[Vector3(center.x, 0.0, pool.position.y - coping / 2.0 + 0.05), Vector3(pool.size.x + coping * 2.0 - 0.1, 0.06, coping)],
		[Vector3(center.x, 0.0, pool.end.y + coping / 2.0 - 0.05), Vector3(pool.size.x + coping * 2.0 - 0.1, 0.06, coping)],
		[Vector3(pool.position.x - coping / 2.0 + 0.05, 0.0, center.y), Vector3(coping, 0.06, pool.size.y - 0.1)],
		[Vector3(pool.end.x + coping / 2.0 - 0.05, 0.0, center.y), Vector3(coping, 0.06, pool.size.y - 0.1)],
	]:
		_visual_box("ParkPoolCoping", edge[0], edge[1], "stone")
	# Walk-out steps at the east end: visible treads over a hidden ramp.
	const STEPS: int = 3
	const RUN: float = 1.5
	const STEP_WIDTH: float = 2.0
	var top_x: float = pool.end.x
	var bottom_x: float = top_x - RUN
	for step: int in range(STEPS):
		var height: float = DEPTH - float(step) * DEPTH / float(STEPS) + GROUND_TOP
		var x: float = top_x - (float(step) + 0.5) * RUN / float(STEPS)
		_visual_box("ParkPoolStep", Vector3(x, -DEPTH + height / 2.0 - 0.01, center.y), Vector3(RUN / float(STEPS), height, STEP_WIDTH), "stone")
	var ramp_length: float = Vector2(RUN, DEPTH).length()
	var ramp_basis: Basis = Basis(Vector3(0.0, 0.0, 1.0), atan2(DEPTH, RUN))
	var ramp: StaticBody3D = StaticBody3D.new()
	ramp.name = "ParkPoolStepRamp"
	ramp.add_to_group("villa_park_pool")
	ramp.transform = Transform3D(ramp_basis, Vector3((top_x + bottom_x) / 2.0, -DEPTH / 2.0, center.y) - ramp_basis.y * 0.06)
	add_child(ramp)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(ramp_length, 0.12, STEP_WIDTH)
	collision.shape = shape
	ramp.add_child(collision)


# --- Fence ------------------------------------------------------------------

## Timber fence on a low stone plinth all round the plot, with gaps for the
## two driveways and a gate at the back into the park. Replaces the hedges.
func _fence(driveway: Rect2) -> void:
	var inset: float = 0.15
	var north: float = plot.position.y + inset
	var south: float = plot.end.y - inset
	var west: float = plot.position.x + inset
	var east: float = plot.end.x - inset
	_fence_run(Vector2(west, north), Vector2(GATE_X - GATE_WIDTH / 2.0, north))
	_fence_run(Vector2(GATE_X + GATE_WIDTH / 2.0, north), Vector2(east, north))
	_fence_run(Vector2(west, north), Vector2(west, south))
	_fence_run(Vector2(east, north), Vector2(east, south))
	var gaps: Array[Vector2] = [Vector2(driveway.position.x, driveway.end.x), Vector2(GARAGE_DRIVEWAY.position.x, GARAGE_DRIVEWAY.end.x)]
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var cursor: float = west
	for gap: Vector2 in gaps:
		_fence_run(Vector2(cursor, south), Vector2(gap.x, south))
		_stone_pillar(Vector3(gap.x, 0.0, south))
		_stone_pillar(Vector3(gap.y, 0.0, south))
		cursor = gap.y
	_fence_run(Vector2(cursor, south), Vector2(east, south))
	# Gate posts and the gate itself (it swings into the garden).
	_stone_pillar(Vector3(GATE_X - GATE_WIDTH / 2.0 - 0.1, 0.0, north))
	_stone_pillar(Vector3(GATE_X + GATE_WIDTH / 2.0 + 0.1, 0.0, north))
	var hinge: Node3D = Node3D.new()
	hinge.name = "BackGateHinge"
	add_child(hinge)
	hinge.position = Vector3(GATE_X - GATE_WIDTH / 2.0 + 0.02, 0.05, north)
	hinge.set_meta("base_yaw", 0.0)
	var gate: GardenGate = GardenGate.new()
	gate.name = "BackGate"
	hinge.add_child(gate)
	gate.setup("back_gate", GATE_WIDTH - 0.04, 1.2, -1.0, false, "wood_plank_light")
	# Low shrubs along the fence soften the line.
	var shrub_spots: Array[Vector2] = [
		Vector2(-6.8, -15.0), Vector2(-6.9, -1.0), Vector2(-6.8, 9.0), Vector2(27.0, -15.5),
		Vector2(27.0, 1.5), Vector2(2.0, -19.0), Vector2(9.0, -19.1), Vector2(16.0, -19.0),
		Vector2(-5.0, 17.0), Vector2(14.0, 17.1), Vector2(27.0, 15.0),
	]
	for index: int in range(shrub_spots.size()):
		var spot: Vector2 = shrub_spots[index]
		var radius: float = 0.55 + 0.15 * absf(sin(float(index) * 1.9))
		var shrub: MeshInstance3D = _visual_sphere("Shrub", Vector3(spot.x, radius * 0.55, spot.y), radius, "foliage" if index % 3 else "foliage_light")
		shrub.scale = Vector3(1.3, 0.8, 1.1)


func _fence_run(start: Vector2, end: Vector2) -> void:
	var length: float = start.distance_to(end)
	if length < 0.2:
		return
	var along_x: bool = absf(end.x - start.x) >= absf(end.y - start.y)
	var center: Vector2 = (start + end) / 2.0
	var depth: float = 0.25
	var plinth: Vector3 = Vector3(length, 0.38, depth) if along_x else Vector3(depth, 0.38, length)
	_box_body("FencePlinth", Vector3(center.x, 0.19, center.y), plinth, "stone", "villa_fence", true)
	# Horizontal cedar slats with small gaps, collision as one box.
	var slat_height: float = 0.11
	var slats: int = 8
	for slat: int in range(slats):
		var y: float = 0.44 + float(slat) * (slat_height + 0.012) + slat_height / 2.0
		var size: Vector3 = Vector3(length - 0.02, slat_height, 0.03) if along_x else Vector3(0.03, slat_height, length - 0.02)
		_visual_box("FenceSlat", Vector3(center.x, y, center.y), size, "fence_wood")
	var body_size: Vector3 = Vector3(length, FENCE_HEIGHT - 0.38, 0.06) if along_x else Vector3(0.06, FENCE_HEIGHT - 0.38, length)
	_box_body("FenceBody", Vector3(center.x, 0.38 + (FENCE_HEIGHT - 0.38) / 2.0, center.y), body_size, "", "villa_fence", false)
	var posts: int = maxi(1, int(length / 2.2))
	for post: int in range(posts + 1):
		var point: Vector2 = start.lerp(end, float(post) / float(posts))
		_visual_box("FencePost", Vector3(point.x, FENCE_HEIGHT / 2.0 + 0.05, point.y), Vector3(0.09, FENCE_HEIGHT + 0.1, 0.09), "wood_trim")
	var cap: Vector3 = Vector3(length, 0.04, 0.12) if along_x else Vector3(0.12, 0.04, length)
	_visual_box("FenceCap", Vector3(center.x, FENCE_HEIGHT + 0.02, center.y), cap, "wood_trim")


func _stone_pillar(base: Vector3) -> void:
	_box_body("StonePillar", base + Vector3(0.0, 0.75, 0.0), Vector3(0.4, 1.5, 0.4), "stone", "villa_fence", true)
	_visual_box("PillarCap", base + Vector3(0.0, 1.53, 0.0), Vector3(0.48, 0.06, 0.48), "concrete")
	var lamp: MeshInstance3D = _visual_sphere("PillarLamp", base + Vector3(0.0, 1.66, 0.0), 0.09, "lamp_glow")
	lamp.add_to_group("villa_lamps")


# --- Pergola ----------------------------------------------------------------

func _pergola_decor(area: Rect2) -> void:
	if area.size.x <= 0.0:
		return
	const POST_HEIGHT: float = 2.6
	var inset: float = 0.25
	var x0: float = area.position.x + inset
	var x1: float = area.end.x - inset
	var z0: float = area.position.y + inset
	var z1: float = area.end.y - inset
	# Festoon lights: zig-zag strands between the two long beams, sagging.
	var strands: int = 5
	for strand: int in range(strands):
		var from_x: float = lerpf(x0, x1, float(strand) / float(strands))
		var to_x: float = lerpf(x0, x1, float(strand + 1) / float(strands))
		var from: Vector3 = Vector3(from_x, POST_HEIGHT - 0.02, z0 if strand % 2 == 0 else z1)
		var to: Vector3 = Vector3(to_x, POST_HEIGHT - 0.02, z1 if strand % 2 == 0 else z0)
		_festoon(from, to, 0.35, 11)
	# Along both beams too.
	_festoon(Vector3(x0, POST_HEIGHT - 0.02, z0), Vector3(x1, POST_HEIGHT - 0.02, z0), 0.25, 12)
	_festoon(Vector3(x0, POST_HEIGHT - 0.02, z1), Vector3(x1, POST_HEIGHT - 0.02, z1), 0.25, 12)
	# Climbing plants on the posts and big pots at their feet.
	for corner: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1)]:
		for leaf_index: int in range(7):
			var angle: float = float(leaf_index) * 1.7
			_visual_sphere("Vine", Vector3(corner.x + cos(angle) * 0.1, 0.4 + float(leaf_index) * 0.33, corner.y + sin(angle) * 0.1),
				0.13 + 0.03 * float(leaf_index % 2), "leaf" if leaf_index % 2 else "leaf_light")
		var pot: Vector3 = Vector3(corner.x + signf(area.get_center().x - corner.x) * 0.45, 0.0, corner.y + signf(area.get_center().y - corner.y) * 0.45)
		_cylinder_body("PergolaPot", pot + Vector3(0.0, 0.25, 0.0), 0.22, 0.5, "terracotta")
		_visual_sphere("PotPlant", pot + Vector3(0.0, 0.7, 0.0), 0.32, "foliage_light")
	# Table dressing: runner, candle lanterns and a jug of flowers.
	var center: Vector2 = area.get_center()
	_visual_box("TableRunner", Vector3(center.x, 0.775, center.y), Vector3(1.9, 0.006, 0.3), "linen")
	for offset: float in [-0.6, 0.6]:
		_visual_box("Lantern", Vector3(center.x + offset, 0.86, center.y), Vector3(0.12, 0.16, 0.12), "glass")
		_visual_sphere("Candle", Vector3(center.x + offset, 0.83, center.y), 0.03, "lamp_glow")
	_cylinder_visual("FlowerJug", Vector3(center.x, 0.86, center.y), 0.07, 0.17, "ceramic_white")
	for bloom: int in range(5):
		var angle: float = TAU * float(bloom) / 5.0
		_visual_sphere("Bloom", Vector3(center.x + cos(angle) * 0.07, 1.02, center.y + sin(angle) * 0.07), 0.04, "flower_pink")
	# Seat cushions on both benches and an outdoor rug under the table.
	for side: float in [-1.0, 1.0]:
		for cushion: int in range(3):
			_visual_box("BenchCushion", Vector3(center.x - 0.7 + float(cushion) * 0.7, 0.49, center.y + side * 0.72), Vector3(0.6, 0.05, 0.28), "sage")
	_visual_box("OutdoorRug", Vector3(center.x, 0.045, center.y), Vector3(3.6, 0.01, 2.8), "rug_accent")
	var bulb_light: OmniLight3D = OmniLight3D.new()
	bulb_light.name = "FestoonLight"
	bulb_light.light_color = Color(1.0, 0.78, 0.5)
	bulb_light.light_energy = 0.8
	bulb_light.omni_range = 7.0
	bulb_light.position = Vector3(center.x, POST_HEIGHT - 0.3, center.y)
	add_child(bulb_light)


## A sagging cable with warm bulbs hanging from it.
func _festoon(from: Vector3, to: Vector3, sag: float, bulbs: int) -> void:
	var previous: Vector3 = from
	var segments: int = bulbs + 1
	for index: int in range(1, segments + 1):
		var t: float = float(index) / float(segments)
		var point: Vector3 = from.lerp(to, t) - Vector3(0.0, sag * 4.0 * t * (1.0 - t), 0.0)
		_cable(previous, point)
		if index < segments:
			var bulb: MeshInstance3D = _visual_sphere("FestoonBulb", point - Vector3(0.0, 0.06, 0.0), 0.035, "lamp_glow")
			bulb.add_to_group("villa_lamps")
		previous = point


func _cable(from: Vector3, to: Vector3) -> void:
	var length: float = from.distance_to(to)
	if length < 0.001:
		return
	var piece: MeshInstance3D = _visual_box("FestoonCable", (from + to) / 2.0, Vector3(0.008, 0.008, length), "cable")
	piece.look_at_from_position((from + to) / 2.0, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)


# --- Lounge corner and barbecue ------------------------------------------------

func _lounge_corner(center: Vector2) -> void:
	_visual_box("LoungePad", Vector3(center.x, 0.0, center.y), Vector3(4.4, 0.05, 4.0), "stone")
	_visual_box("LoungeRug", Vector3(center.x, 0.03, center.y), Vector3(2.8, 0.01, 2.16), "rug_accent")
	# L-shaped rattan sofa along the west and north sides of the pad.
	var west_x: float = center.x - 1.6
	var north_z: float = center.y - 1.45
	_sofa_block(Vector3(west_x, 0.0, center.y + 0.15), Vector3(0.85, 0.42, 2.5), Vector3(-1, 0, 0))
	_sofa_block(Vector3(center.x + 0.2, 0.0, north_z), Vector3(2.2, 0.42, 0.85), Vector3(0, 0, -1))
	# Low fire table in the middle with a glowing bowl.
	_box_body("FireTable", Vector3(center.x + 0.1, 0.2, center.y + 0.15), Vector3(1.1, 0.4, 0.8), "concrete", "villa_exterior", true)
	_visual_box("FireTray", Vector3(center.x + 0.1, 0.41, center.y + 0.15), Vector3(0.6, 0.02, 0.3), "charcoal")
	for flame: int in range(4):
		_visual_sphere("FireGlow", Vector3(center.x - 0.12 + float(flame) * 0.15, 0.45, center.y + 0.15), 0.05, "fire_glow")
	var fire_light: OmniLight3D = OmniLight3D.new()
	fire_light.name = "FireTableLight"
	fire_light.light_color = Color(1.0, 0.55, 0.25)
	fire_light.light_energy = 0.7
	fire_light.omni_range = 4.0
	fire_light.position = Vector3(center.x + 0.1, 0.7, center.y + 0.15)
	add_child(fire_light)
	# Two armchairs facing the sofa.
	for offset: float in [-0.7, 0.7]:
		_sofa_block(Vector3(center.x + 1.45, 0.0, center.y + 0.6 + offset * 0.75), Vector3(0.8, 0.42, 0.8), Vector3(1, 0, 0))


## Woven frame, seat cushion, back cushions; back_dir points to the back.
func _sofa_block(base: Vector3, size: Vector3, back_dir: Vector3) -> void:
	_box_body("LoungeSeat", base + Vector3(0.0, size.y / 2.0, 0.0), size, "wicker", "villa_exterior", true)
	_visual_box("LoungeCushion", base + Vector3(0.0, size.y + 0.06, 0.0), Vector3(size.x - 0.06, 0.12, size.z - 0.06), "linen")
	var along_x: bool = absf(back_dir.x) < 0.5
	var back_size: Vector3 = Vector3(size.x, 0.4, 0.14) if along_x else Vector3(0.14, 0.4, size.z)
	var back_center: Vector3 = base + Vector3(back_dir.x * (size.x / 2.0 - 0.07), size.y + 0.25, back_dir.z * (size.z / 2.0 - 0.07))
	_visual_box("LoungeBack", back_center, back_size, "wicker")
	var cushions: int = maxi(1, int((size.x if along_x else size.z) / 0.7))
	for index: int in range(cushions):
		var t: float = (float(index) + 0.5) / float(cushions) - 0.5
		var offset: Vector3 = Vector3(t * size.x, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, t * size.z)
		var pillow: MeshInstance3D = _visual_box("BackCushion", back_center + offset - back_dir * 0.13 + Vector3(0.0, 0.03, 0.0),
			Vector3(0.55, 0.38, 0.13) if along_x else Vector3(0.13, 0.38, 0.55), "ochre" if index % 2 else "navy_fabric")
		pillow.rotation = Vector3(0.12 * back_dir.z, 0.0, -0.12 * back_dir.x)


func _barbecue(base: Vector3) -> void:
	_visual_box("BBQPad", base + Vector3(0.0, 0.0, 0.0), Vector3(2.0, 0.05, 2.0), "stone")
	# Gas grill on a cart: cabinet, side shelves, hood, knobs, wheels.
	_box_body("BBQCart", base + Vector3(0.0, 0.42, 0.0), Vector3(1.0, 0.8, 0.55), "metal_dark", "villa_exterior", true)
	_visual_box("BBQDoor", base + Vector3(0.0, 0.42, 0.28), Vector3(0.9, 0.62, 0.02), "stainless")
	_visual_box("BBQFirebox", base + Vector3(0.0, 0.95, 0.0), Vector3(0.95, 0.22, 0.55), "charcoal")
	var hood: MeshInstance3D = _visual_box("BBQHood", base + Vector3(0.0, 1.13, -0.05), Vector3(0.99, 0.18, 0.5), "stainless")
	hood.rotation.x = -0.15
	_visual_box("BBQHandle", base + Vector3(0.0, 1.13, 0.27), Vector3(0.6, 0.025, 0.025), "metal")
	for knob: int in range(4):
		_cylinder_visual("BBQKnob", base + Vector3(-0.3 + float(knob) * 0.2, 0.93, 0.29), 0.022, 0.03, "metal")
	for side: float in [-1.0, 1.0]:
		_visual_box("BBQShelf", base + Vector3(side * 0.72, 0.9, 0.0), Vector3(0.45, 0.03, 0.5), "wood_plank_light")
	for tool_index: int in range(3):
		_visual_box("BBQTool", base + Vector3(0.6 + float(tool_index) * 0.08, 0.75, 0.27), Vector3(0.025, 0.3, 0.01), "metal")
	_cylinder_visual("GasBottle", base + Vector3(-0.75, 0.3, 0.0), 0.15, 0.6, "car_blue")
	# Prep things on the shelf.
	_visual_box("CuttingBoard", base + Vector3(-0.72, 0.925, 0.0), Vector3(0.35, 0.02, 0.25), "wood_trim")
	_cylinder_visual("SpicePot", base + Vector3(0.7, 0.96, -0.1), 0.03, 0.09, "terracotta")
	_cylinder_visual("SpicePot", base + Vector3(0.78, 0.96, -0.12), 0.03, 0.09, "ceramic_white")


# --- Record player by the pool ------------------------------------------------

func _record_player_corner(base: Vector3) -> void:
	_box_body("RecordCabinet", base + Vector3(0.0, 0.3, 0.0), Vector3(0.95, 0.6, 0.45), "wood_plank_dark", "villa_exterior", true)
	for leg: Vector2 in [Vector2(-0.4, -0.17), Vector2(0.4, -0.17), Vector2(-0.4, 0.17), Vector2(0.4, 0.17)]:
		_visual_box("CabinetLeg", base + Vector3(leg.x, 0.04, leg.y), Vector3(0.04, 0.08, 0.04), "gold")
	# Records standing in the cabinet's open shelf, sleeves in warm colours.
	for record: int in range(9):
		_visual_box("RecordSleeve", base + Vector3(-0.38 + float(record) * 0.035, 0.32, 0.05), Vector3(0.012, 0.31, 0.31),
			["book_rust", "ochre", "book_blue", "book_sage", "book_cream"][record % 5])
	var player: RecordPlayer = RecordPlayer.new()
	player.name = "RecordPlayer"
	add_child(player)
	player.position = base + Vector3(0.12, 0.6, 0.0)
	player.build()
	# A small speaker beside it.
	_box_body("Speaker", base + Vector3(0.75, 0.32, 0.0), Vector3(0.3, 0.64, 0.28), "wood_trim", "villa_exterior", true)
	_cylinder_x_visual("SpeakerCone", base + Vector3(0.75, 0.42, 0.145), 0.09, 0.01, "charcoal", true)
	_cylinder_x_visual("SpeakerTweeter", base + Vector3(0.75, 0.56, 0.145), 0.035, 0.01, "charcoal", true)


# --- Dog house --------------------------------------------------------------

func _dog_house(base: Vector3) -> void:
	# Kennel with its door facing the house (+X).
	var root: StaticBody3D = StaticBody3D.new()
	root.name = "DogHouse"
	root.position = base
	root.add_to_group("villa_exterior")
	add_child(root)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.0, 1.0, 1.2)
	collision.shape = shape
	collision.position.y = 0.5
	root.add_child(collision)
	_part(root, "KennelBase", Vector3(0.0, 0.04, 0.0), Vector3(1.05, 0.08, 1.25), "wood_trim")
	for side: float in [-1.0, 1.0]:
		_part(root, "KennelSide", Vector3(0.0, 0.42, side * 0.56), Vector3(1.0, 0.7, 0.06), "kennel_wood")
	_part(root, "KennelBack", Vector3(-0.47, 0.42, 0.0), Vector3(0.06, 0.7, 1.1), "kennel_wood")
	# Front wall with an opening (two side pieces and a lintel) and gable ends.
	_part(root, "KennelFrontL", Vector3(0.47, 0.42, -0.39), Vector3(0.06, 0.7, 0.32), "kennel_wood")
	_part(root, "KennelFrontR", Vector3(0.47, 0.42, 0.39), Vector3(0.06, 0.7, 0.32), "kennel_wood")
	_part(root, "KennelLintel", Vector3(0.47, 0.69, 0.0), Vector3(0.06, 0.16, 0.5), "kennel_wood")
	_part(root, "KennelDoorTrim", Vector3(0.505, 0.62, 0.0), Vector3(0.02, 0.05, 0.56), "white_paint")
	for gable_x: float in [-0.47, 0.47]:
		var gable: MeshInstance3D = MeshInstance3D.new()
		gable.name = "KennelGable"
		var prism: PrismMesh = PrismMesh.new()
		prism.size = Vector3(1.12, 0.38, 0.06)
		gable.mesh = prism
		gable.material_override = HOUSE_MATERIALS.get_material("kennel_wood")
		gable.position = Vector3(gable_x, 0.96, 0.0)
		gable.rotation.y = PI / 2.0
		root.add_child(gable)
	for side: float in [-1.0, 1.0]:
		var roof: MeshInstance3D = _part(root, "KennelRoof", Vector3(0.0, 0.98, side * 0.33), Vector3(1.2, 0.05, 0.78), "roof")
		roof.rotation.x = side * 0.6
	_part(root, "KennelCushion", Vector3(0.0, 0.12, 0.0), Vector3(0.8, 0.06, 0.9), "navy_fabric")
	_part(root, "NamePlate", Vector3(0.505, 0.86, 0.0), Vector3(0.015, 0.09, 0.3), "brass")
	# Food and water bowls on a little mat, a ball and a bone.
	var bowls: Vector3 = base + Vector3(1.0, 0.0, -0.45)
	_visual_box("BowlMat", bowls + Vector3(0.0, 0.005, 0.0), Vector3(0.45, 0.01, 0.75), "rug_accent")
	for bowl_index: int in range(2):
		var z: float = -0.18 + float(bowl_index) * 0.36
		_cylinder_visual("DogBowl", bowls + Vector3(0.0, 0.045, z), 0.11, 0.07, "stainless")
		_cylinder_visual("BowlInside", bowls + Vector3(0.0, 0.079, z), 0.085, 0.01, "kibble" if bowl_index == 0 else "pool_water")
	_visual_sphere("DogBall", base + Vector3(1.4, 0.07, 0.5), 0.07, "pin_red")
	_visual_box("DogBone", base + Vector3(1.25, 0.03, 0.85), Vector3(0.22, 0.04, 0.05), "ceramic_white")


# --- Garage and car -----------------------------------------------------------

func _garage() -> void:
	var g: Rect2 = GARAGE
	var wall: float = 0.2
	var center: Vector2 = g.get_center()
	_visual_box("GarageDriveway", Vector3(GARAGE_DRIVEWAY.get_center().x, 0.0, GARAGE_DRIVEWAY.get_center().y),
		Vector3(GARAGE_DRIVEWAY.size.x, 0.05, GARAGE_DRIVEWAY.size.y), "paving")
	_box_body("GarageFloor", Vector3(center.x, -0.01, center.y), Vector3(g.size.x + 0.04, 0.06, g.size.y + 0.04), "concrete", "villa_garage", true)
	# Walls: back (north), east, west (with a side door), front around the opening.
	_box_body("GarageWall", Vector3(center.x, GARAGE_HEIGHT / 2.0, g.position.y + wall / 2.0), Vector3(g.size.x, GARAGE_HEIGHT, wall), "garage_render", "villa_garage", true)
	_box_body("GarageWall", Vector3(g.end.x - wall / 2.0, GARAGE_HEIGHT / 2.0, center.y), Vector3(wall, GARAGE_HEIGHT, g.size.y), "garage_render", "villa_garage", true)
	var side_door_z0: float = g.position.y + 2.2
	var side_door_z1: float = side_door_z0 + 0.95
	var west_x: float = g.position.x + wall / 2.0
	_box_body("GarageWall", Vector3(west_x, GARAGE_HEIGHT / 2.0, (g.position.y + side_door_z0) / 2.0), Vector3(wall, GARAGE_HEIGHT, side_door_z0 - g.position.y), "garage_render", "villa_garage", true)
	_box_body("GarageWall", Vector3(west_x, GARAGE_HEIGHT / 2.0, (side_door_z1 + g.end.y) / 2.0), Vector3(wall, GARAGE_HEIGHT, g.end.y - side_door_z1), "garage_render", "villa_garage", true)
	_box_body("GarageWall", Vector3(west_x, (2.1 + GARAGE_HEIGHT) / 2.0, (side_door_z0 + side_door_z1) / 2.0), Vector3(wall, GARAGE_HEIGHT - 2.1, side_door_z1 - side_door_z0), "garage_render", "villa_garage", true)
	var side_hinge: Node3D = Node3D.new()
	side_hinge.name = "GarageSideDoorHinge"
	add_child(side_hinge)
	side_hinge.position = Vector3(g.position.x + wall - 0.03, 0.01, side_door_z0 + 0.01)
	var side_yaw: float = -PI / 2.0
	side_hinge.rotation.y = side_yaw
	side_hinge.set_meta("base_yaw", side_yaw)
	var side_door: HouseDoor = HouseDoor.new()
	side_door.name = "GarageSideDoor"
	side_hinge.add_child(side_door)
	side_door.setup("garage_side", 0.93, 2.08, 1.0, false, "front_door")
	var front_z: float = g.end.y - wall / 2.0
	var side_width: float = (g.size.x - GARAGE_DOOR_WIDTH) / 2.0
	for side: float in [-1.0, 1.0]:
		_box_body("GarageWall", Vector3(center.x + side * (GARAGE_DOOR_WIDTH + side_width) / 2.0, GARAGE_HEIGHT / 2.0, front_z), Vector3(side_width, GARAGE_HEIGHT, wall), "garage_render", "villa_garage", true)
	_box_body("GarageWall", Vector3(center.x, (GARAGE_DOOR_HEIGHT + GARAGE_HEIGHT) / 2.0, front_z), Vector3(GARAGE_DOOR_WIDTH, GARAGE_HEIGHT - GARAGE_DOOR_HEIGHT, wall), "garage_render", "villa_garage", true)
	# Flat roof with an overhang and a dark fascia.
	_box_body("GarageRoof", Vector3(center.x, GARAGE_HEIGHT + 0.08, center.y), Vector3(g.size.x + 0.5, 0.16, g.size.y + 0.5), "concrete", "villa_garage", true)
	_visual_box("GarageFascia", Vector3(center.x, GARAGE_HEIGHT + 0.08, g.end.y + 0.25), Vector3(g.size.x + 0.52, 0.2, 0.02), "charcoal")
	_visual_box("GarageCeiling", Vector3(center.x, GARAGE_HEIGHT - 0.005, center.y), Vector3(g.size.x - 0.4, 0.01, g.size.y - 0.4), "ceiling")
	# Roll-up sectional door.
	var door: GarageDoor = GarageDoor.new()
	door.name = "GarageDoor"
	add_child(door)
	door.position = Vector3(center.x, 0.0, front_z + 0.05)
	door.build(GARAGE_DOOR_WIDTH - 0.04, GARAGE_DOOR_HEIGHT)
	door.set_open(true, false)
	# Light inside: a long tube and a soft lamp.
	_visual_box("GarageTubeLight", Vector3(center.x, GARAGE_HEIGHT - 0.05, center.y), Vector3(0.08, 0.05, 1.4), "lamp_glow")
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.name = "GarageLight"
	lamp.light_color = Color(1.0, 0.94, 0.85)
	lamp.light_energy = 0.9
	lamp.omni_range = 6.5
	lamp.position = Vector3(center.x, GARAGE_HEIGHT - 0.4, center.y)
	add_child(lamp)
	_garage_interior()
	var car: Node3D = FamilyCar.new()
	car.name = "FamilyCar"
	add_child(car)
	car.position = Vector3(g.position.x + 2.6, 0.02, center.y + 0.3)
	(car as FamilyCar).build()


func _garage_interior() -> void:
	var g: Rect2 = GARAGE
	var east: float = g.end.x - 0.2
	# Workbench with a vice, toolbox, lamp and a pegboard of tools above it.
	var bench_z: float = g.position.y + 1.5
	_box_body("Workbench", Vector3(east - 0.33, 0.45, bench_z), Vector3(0.65, 0.9, 2.0), "wood_plank_light", "villa_garage", true)
	_visual_box("WorkbenchTop", Vector3(east - 0.33, 0.92, bench_z), Vector3(0.7, 0.05, 2.05), "wood_trim")
	_visual_box("Vice", Vector3(east - 0.6, 1.0, bench_z + 0.75), Vector3(0.12, 0.12, 0.2), "car_blue")
	_visual_box("Toolbox", Vector3(east - 0.35, 1.05, bench_z - 0.6), Vector3(0.3, 0.2, 0.5), "car_red")
	_visual_box("ToolboxHandle", Vector3(east - 0.35, 1.17, bench_z - 0.6), Vector3(0.03, 0.03, 0.3), "metal")
	_visual_box("Pegboard", Vector3(east - 0.01, 1.6, bench_z), Vector3(0.02, 0.9, 1.9), "cork")
	var tools: Array = [[-0.7, 0.3, "metal"], [-0.45, 0.25, "car_red"], [-0.2, 0.35, "metal"], [0.1, 0.22, "wood_trim"], [0.35, 0.3, "metal"], [0.6, 0.28, "car_blue"]]
	for tool: Array in tools:
		_visual_box("Tool", Vector3(east - 0.035, 1.62, bench_z + float(tool[0])), Vector3(0.025, float(tool[1]), 0.05), str(tool[2]))
	# Shelving with boxes and paint tins.
	var shelf_z: float = g.position.y + 4.3
	for level: int in range(4):
		_visual_box("GarageShelf", Vector3(east - 0.23, 0.3 + float(level) * 0.5, shelf_z), Vector3(0.45, 0.03, 1.6), "metal_dark")
		for box_index: int in range(3):
			var materials: Array[String] = ["cardboard", "cardboard", "car_white"]
			_visual_box("StorageBox", Vector3(east - 0.25, 0.3 + float(level) * 0.5 + 0.13, shelf_z - 0.5 + float(box_index) * 0.5), Vector3(0.35, 0.23, 0.38), materials[(box_index + level) % 3])
	for upright: float in [-0.78, 0.78]:
		_box_body("ShelfUpright", Vector3(east - 0.23, 0.95, shelf_z + upright), Vector3(0.45, 1.9, 0.03), "metal_dark", "villa_garage", true)
	# A bicycle against the back wall.
	var bike: Vector3 = Vector3(g.position.x + 4.6, 0.0, g.position.y + 0.45)
	for wheel_x: float in [-0.5, 0.5]:
		var wheel: MeshInstance3D = MeshInstance3D.new()
		wheel.name = "BikeWheel"
		var torus: TorusMesh = TorusMesh.new()
		torus.inner_radius = 0.3
		torus.outer_radius = 0.33
		wheel.mesh = torus
		wheel.material_override = HOUSE_MATERIALS.get_material("tyre")
		wheel.rotation.x = PI / 2.0
		wheel.position = bike + Vector3(wheel_x, 0.33, 0.0)
		add_child(wheel)
	var frame: MeshInstance3D = _visual_box("BikeFrame", bike + Vector3(0.0, 0.5, 0.0), Vector3(0.9, 0.03, 0.03), "car_green")
	frame.rotation.z = 0.15
	_visual_box("BikeSeat", bike + Vector3(-0.2, 0.75, 0.0), Vector3(0.2, 0.04, 0.08), "charcoal")
	_visual_box("BikeBar", bike + Vector3(0.38, 0.78, 0.0), Vector3(0.03, 0.03, 0.45), "metal")
	# Oil-stain on the floor and a mat by the side door.
	_visual_box("FloorMat", Vector3(g.position.x + 0.65, 0.025, g.position.y + 2.67), Vector3(0.6, 0.01, 0.9), "rug_accent")


# --- Small helpers --------------------------------------------------------------

func _bench(base: Vector3, yaw: float) -> void:
	var bench: Node3D = Node3D.new()
	bench.name = "ParkBench"
	bench.position = base
	bench.rotation.y = yaw
	add_child(bench)
	_part(bench, "BenchSeat", Vector3(0.0, 0.45, 0.0), Vector3(1.6, 0.06, 0.45), "wood_plank_light")
	_part(bench, "BenchBack", Vector3(0.0, 0.75, -0.22), Vector3(1.6, 0.4, 0.05), "wood_plank_light")
	for side: float in [-0.7, 0.7]:
		_part(bench, "BenchLeg", Vector3(side, 0.22, 0.0), Vector3(0.06, 0.45, 0.42), "metal_dark")


func _part(parent: Node3D, part_name: String, center: Vector3, size: Vector3, material_name: String) -> MeshInstance3D:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	parent.add_child(mesh_node)
	return mesh_node


func _box_body(body_name: String, position: Vector3, size: Vector3, material_name: String, group_name: String, visible_mesh: bool) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	body.position = position
	body.add_to_group(group_name)
	add_child(body)
	if visible_mesh and material_name != "":
		_part(body, "Mesh", Vector3.ZERO, size, material_name)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return body


func _visual_box(node_name: String, position: Vector3, size: Vector3, material_name: String) -> MeshInstance3D:
	return _part(self, node_name, position, size, material_name)


func _visual_sphere(node_name: String, position: Vector3, radius: float, material_name: String) -> MeshInstance3D:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh_node.position = position
	add_child(mesh_node)
	return mesh_node


func _cylinder_visual(node_name: String, center: Vector3, radius: float, height: float, material_name: String) -> MeshInstance3D:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	add_child(mesh_node)
	return mesh_node


## A disc facing +Z (or +X when facing_z is false).
func _cylinder_x_visual(node_name: String, center: Vector3, radius: float, height: float, material_name: String, facing_z: bool) -> MeshInstance3D:
	var mesh_node: MeshInstance3D = _cylinder_visual(node_name, center, radius, height, material_name)
	if facing_z:
		mesh_node.rotation.x = PI / 2.0
	else:
		mesh_node.rotation.z = PI / 2.0
	return mesh_node


func _cylinder_body(body_name: String, center: Vector3, radius: float, height: float, material_name: String) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	body.position = center
	body.add_to_group("villa_exterior")
	add_child(body)
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 0.8
	mesh.height = height
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	body.add_child(mesh_node)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collision.shape = shape
	body.add_child(collision)


func _invisible_wall(body_name: String, position: Vector3, size: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	body.position = position
	body.add_to_group("villa_boundaries")
	add_child(body)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
