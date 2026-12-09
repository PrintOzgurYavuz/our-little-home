extends Node3D
class_name VillaExterior

## Builds the garden, pool, pergola, trees, boundary and the gable roof from
## the "site" block of villa_layout.json.
## Site coordinates are plot metres (x east, y south). The house plan origin
## sits at site.house_origin_on_plot, so world = (plot - origin) on X/Z.

const LAYOUT_PATH: String = "res://content/architecture/villa_layout.json"
const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")
const GROUND_TOP: float = -0.02
const PAVING_HEIGHT: float = 0.06
const ROOF_OVERHANG: float = 0.45
const ROOF_RISE: float = 2.1
const BOUNDARY_HEIGHT: float = 3.0
## The picnic table under the pergola is a furniture place; its top height.
const PERGOLA_TABLE: String = "pergola_table"
const PERGOLA_TABLE_TOP: float = 0.77
## The chairs a library table at the pergola gets (the picnic table has benches).
const PERGOLA_CHAIR: String = "garden_chair_01"

var layout_data: Dictionary = {}
var _origin: Vector2 = Vector2.ZERO


func _ready() -> void:
	if not _load_layout():
		return
	var site: Dictionary = layout_data["site"]
	_origin = _vec2(site["house_origin_on_plot"])
	var plot: Vector2 = _vec2(site["plot"])
	_build_ground(plot, _rect(site.get("pool")))
	_build_paving("Terrace", _rect(site.get("terrace")), "stone")
	_build_pool(_rect(site.get("pool_deck")), _rect(site.get("pool")))
	_build_paving("Driveway", _rect(site.get("driveway")), "paving")
	_build_path(site.get("path", []))
	_build_pergola(_rect(site.get("picnic_pergola")), _rect(site.get("picnic_table")))
	for tree_index: int in range((site.get("trees", []) as Array).size()):
		_build_tree(tree_index, _vec2(site["trees"][tree_index]))
	_build_roof()
	# Fence, back gate to the park, garage and garden life (replaces the hedges).
	var extras: VillaGardenExtras = VillaGardenExtras.new()
	extras.name = "GardenExtras"
	add_child(extras)
	extras.build(Rect2(-_origin, plot), _rect(site.get("picnic_pergola")), _rect(site.get("driveway")))
	_build_boundary(plot, _rect(site.get("driveway")))
	var neighbourhood: Node3D = NEIGHBOURHOOD.new()
	neighbourhood.name = "Neighbourhood"
	neighbourhood.add_to_group("villa_neighbourhood")
	add_child(neighbourhood)
	neighbourhood.build(Rect2(-_origin, plot))
	_build_neighbour_collision(neighbourhood, NEIGHBOURHOOD.walk_limits(Rect2(-_origin, plot)))
	# Cars driving and parking in the streets (hidden with the town too).
	var traffic: TownTraffic = TownTraffic.new()
	traffic.name = "TownTraffic"
	neighbourhood.add_child(traffic)
	traffic.build(Rect2(-_origin, plot))
	# Neighbours in the streets (hidden with the town in the design studio).
	var people: NeighbourhoodPeople = NeighbourhoodPeople.new()
	people.name = "People"
	neighbourhood.add_child(people)
	people.build(Rect2(-_origin, plot), neighbourhood.get("door_spots"), neighbourhood.get("park_loop"), neighbourhood.get("park_benches"))
	var dog: FamilyDog = FamilyDog.new()
	dog.name = "FamilyDog"
	dog.setup(extras.dog_spot(), extras.dog_facing())
	add_child(dog)


func _load_layout() -> bool:
	var file: FileAccess = FileAccess.open(LAYOUT_PATH, FileAccess.READ)
	if file == null:
		push_error("Villa exterior could not read %s." % LAYOUT_PATH)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or not (parsed as Dictionary).get("site") is Dictionary:
		push_error("Villa layout has no valid 'site' block; exterior skipped.")
		return false
	layout_data = parsed
	return true


# --- Coordinate helpers -----------------------------------------------------

func _vec2(values: Variant) -> Vector2:
	var array: Array = values
	return Vector2(float(array[0]), float(array[1]))


## Converts a plot rectangle [x0, y0, x1, y1] to a world-space Rect2 on X/Z.
func _rect(values: Variant) -> Rect2:
	if not values is Array or (values as Array).size() != 4:
		return Rect2()
	var array: Array = values
	var start: Vector2 = Vector2(float(array[0]), float(array[1])) - _origin
	var end: Vector2 = Vector2(float(array[2]), float(array[3])) - _origin
	return Rect2(start.min(end), (end - start).abs())


func _world(plot_point: Vector2) -> Vector2:
	return plot_point - _origin


# --- Builders ---------------------------------------------------------------

func _build_ground(plot: Vector2, hole: Rect2) -> void:
	var area: Rect2 = Rect2(-_origin, plot)
	var pieces: Array[Rect2] = [area]
	if hole.size.x > 0.0 and area.encloses(hole):
		# Four pieces around the pool so the basin is not covered by grass.
		pieces = [
			Rect2(area.position, Vector2(area.size.x, hole.position.y - area.position.y)),
			Rect2(Vector2(area.position.x, hole.end.y), Vector2(area.size.x, area.end.y - hole.end.y)),
			Rect2(Vector2(area.position.x, hole.position.y), Vector2(hole.position.x - area.position.x, hole.size.y)),
			Rect2(Vector2(hole.end.x, hole.position.y), Vector2(area.end.x - hole.end.x, hole.size.y)),
		]
	# Solid land all round the plot, out to the hills: thick boxes with
	# collision, so it is real ground from any angle (a flat plane vanished
	# when seen from below). Never under the plot or the park pool, which
	# are dug into it. Its top sits just under the roads and pavements.
	var reach: float = 1300.0
	var land_rect: Rect2 = area.grow(reach)
	var land_holes: Array[Rect2] = [area, VillaGardenExtras.park_pool_rect(area)]
	var strips: Array[Rect2] = VillaGardenExtras.subtract_rects(land_rect, land_holes)
	const LAND_THICKNESS: float = 1.0
	for strip_index: int in range(strips.size()):
		var strip: Rect2 = strips[strip_index]
		var land: StaticBody3D = _box_body("SurroundingLand_%d" % strip_index,
			Vector3(strip.get_center().x, GROUND_TOP - 0.06 - LAND_THICKNESS / 2.0, strip.get_center().y),
			Vector3(strip.size.x, LAND_THICKNESS, strip.size.y), "meadow", "villa_surrounding_land")
		var land_mesh: MeshInstance3D = land.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if land_mesh != null:
			land_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for piece_index: int in range(pieces.size()):
		var piece: Rect2 = pieces[piece_index]
		if piece.size.x <= 0.01 or piece.size.y <= 0.01:
			continue
		_box_body("Ground_%d" % piece_index, Vector3(piece.get_center().x, GROUND_TOP - 0.1, piece.get_center().y),
			Vector3(piece.size.x, 0.2, piece.size.y), "grass", "villa_exterior")


func _build_paving(name_prefix: String, area: Rect2, material_name: String) -> void:
	if area.size.x <= 0.0:
		return
	_box_body(name_prefix, Vector3(area.get_center().x, -PAVING_HEIGHT / 2.0 + 0.0, area.get_center().y),
		Vector3(area.size.x, PAVING_HEIGHT, area.size.y), material_name, "villa_exterior")


func _build_pool(deck: Rect2, pool: Rect2) -> void:
	if deck.size.x <= 0.0 or pool.size.x <= 0.0:
		return
	FurniturePlaces.mark_zone(self, "pool", "Poolside", "garden", deck)
	# Deck as four strips around the pool opening.
	var strips: Array[Rect2] = [
		Rect2(deck.position, Vector2(deck.size.x, pool.position.y - deck.position.y)),
		Rect2(Vector2(deck.position.x, pool.end.y), Vector2(deck.size.x, deck.end.y - pool.end.y)),
		Rect2(Vector2(deck.position.x, pool.position.y), Vector2(pool.position.x - deck.position.x, pool.size.y)),
		Rect2(Vector2(pool.end.x, pool.position.y), Vector2(deck.end.x - pool.end.x, pool.size.y)),
	]
	for strip_index: int in range(strips.size()):
		_build_paving("PoolDeck_%d" % strip_index, strips[strip_index], "stone")
	var depth: float = 1.3
	var center: Vector2 = pool.get_center()
	_box_body("PoolFloor", Vector3(center.x, -depth - 0.05, center.y),
		Vector3(pool.size.x, 0.1, pool.size.y), "pool_tile", "villa_exterior")
	var wall: float = 0.1
	for side: Array in [
		[Vector3(center.x, -depth / 2.0, pool.position.y + wall / 2.0), Vector3(pool.size.x, depth, wall)],
		[Vector3(center.x, -depth / 2.0, pool.end.y - wall / 2.0), Vector3(pool.size.x, depth, wall)],
		[Vector3(pool.position.x + wall / 2.0, -depth / 2.0, center.y), Vector3(wall, depth, pool.size.y)],
		[Vector3(pool.end.x - wall / 2.0, -depth / 2.0, center.y), Vector3(wall, depth, pool.size.y)],
	]:
		_box_body("PoolWall", side[0], side[1], "pool_tile", "villa_exterior")
	_visual_box("PoolWater", Vector3(center.x, -0.18, center.y),
		Vector3(pool.size.x - 0.02, 0.02, pool.size.y - 0.02), "pool_water")
	# A soft lapping of water, heard only near the pool.
	var water_sound: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	water_sound.name = "PoolWaterSound"
	water_sound.stream = SoundLibrary.loop(SoundLibrary.POOL_WATER)
	water_sound.bus = AudioManager.AMBIENCE_BUS
	water_sound.volume_db = -14.0
	water_sound.unit_size = 2.5
	water_sound.max_distance = 14.0
	water_sound.autoplay = true
	water_sound.position = Vector3(center.x, 0.0, center.y)
	add_child(water_sound)
	# Stone coping around the edge. The pool can be entered; steps at the
	# east end lead back out.
	var coping: float = 0.22
	for edge: Array in [
		[Vector3(center.x, 0.03, pool.position.y), Vector3(pool.size.x + coping, 0.06, coping)],
		[Vector3(center.x, 0.03, pool.end.y), Vector3(pool.size.x + coping, 0.06, coping)],
		[Vector3(pool.position.x, 0.03, center.y), Vector3(coping, 0.06, pool.size.y + coping)],
		[Vector3(pool.end.x, 0.03, center.y), Vector3(coping, 0.06, pool.size.y + coping)],
	]:
		_visual_box("PoolCoping", edge[0], edge[1], "stone")
	_build_pool_steps(pool, depth)
	# Two loungers on the wide west deck, feet toward the water, with a side
	# table and a parasol between them.
	var lounger_x: float = (deck.position.x + pool.position.x) / 2.0
	for lounger_index: int in range(2):
		var z: float = center.y + (lounger_index - 0.5) * 1.5
		var first_part: int = get_child_count()
		_lounger(Vector3(lounger_x, 0.0, z))
		# Furnish can swap each lounger for a library model.
		FurniturePlaces.wrap_place(self, first_part, "pool_lounger_%d" % (lounger_index + 1), "garden_lounger",
			"Pool lounger %d" % (lounger_index + 1), "garden", Vector3(lounger_x, 0.0, z), Vector3(1.95, 0.8, 0.66), Vector3(-1.0, 0.0, 0.0))
	_lounger_side_table(Vector3(lounger_x - 0.55, 0.0, center.y))


## Walk-out steps at the east end: visible treads on a hidden ramp (the
## player controller cannot climb vertical steps), plus two metal handrails.
func _build_pool_steps(pool: Rect2, depth: float) -> void:
	const STEP_COUNT: int = 5
	const RUN: float = 2.0
	const WIDTH: float = 1.4
	var z: float = pool.get_center().y
	var top_x: float = pool.end.x - 0.1
	var bottom_x: float = top_x - RUN
	var tread: float = RUN / float(STEP_COUNT)
	var rise: float = depth / float(STEP_COUNT)
	for step: int in range(STEP_COUNT):
		var height: float = depth - float(step) * rise
		var x: float = top_x - (float(step) + 0.5) * tread
		var tread_node: MeshInstance3D = _visual_box("PoolStep_%d" % step,
			Vector3(x, -depth + height / 2.0 - 0.02, z), Vector3(tread, height, WIDTH), "stone")
		tread_node.add_to_group("villa_pool_steps")
	var ramp_length: float = Vector2(RUN, depth).length()
	var angle: float = atan2(depth, RUN)
	var ramp_basis: Basis = Basis(Vector3(0.0, 0.0, 1.0), angle)
	var ramp: StaticBody3D = StaticBody3D.new()
	ramp.name = "PoolStepRamp"
	ramp.add_to_group("villa_pool_steps")
	ramp.transform = Transform3D(
		ramp_basis,
		Vector3((top_x + bottom_x) / 2.0, -depth / 2.0, z) - ramp_basis.y * 0.06
	)
	add_child(ramp)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(ramp_length, 0.12, WIDTH)
	collision.shape = shape
	ramp.add_child(collision)
	for side: float in [-1.0, 1.0]:
		var rail: MeshInstance3D = _visual_box("PoolHandrail",
			Vector3((top_x + bottom_x) / 2.0 + 0.15, -depth / 2.0 + 0.85, z + side * (WIDTH / 2.0 + 0.05)),
			Vector3(ramp_length, 0.05, 0.05), "metal")
		rail.basis = ramp_basis
		_visual_box("PoolRailPost", Vector3(top_x + 0.25, 0.45, z + side * (WIDTH / 2.0 + 0.05)),
			Vector3(0.05, 0.9, 0.05), "metal")


## A sun lounger lying along +X (feet toward +X): four legs, side rails,
## a slatted seat, a backrest hinged to the seat at about 40 degrees and
## cushions on both parts. One simple collision box covers it.
func _lounger(base: Vector3) -> void:
	const LENGTH: float = 1.95
	const WIDTH: float = 0.66
	const SEAT_Y: float = 0.34
	const HINGE_X: float = -0.3
	const BACK_LENGTH: float = 0.72
	const BACK_ANGLE: float = 0.7
	var frame: StaticBody3D = _box_body("Lounger", base + Vector3(0.0, 0.2, 0.0),
		Vector3(LENGTH, 0.4, WIDTH), "wood_trim", "villa_exterior")
	frame.set_meta("kind", "lounger")
	# The body's own box mesh would be a solid block: hide it, draw the parts.
	for child: Node in frame.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
	for leg_x: float in [-LENGTH / 2.0 + 0.08, LENGTH / 2.0 - 0.08]:
		for side: float in [-1.0, 1.0]:
			_visual_box("LoungerLeg", base + Vector3(leg_x, (SEAT_Y - 0.05) / 2.0, side * (WIDTH / 2.0 - 0.04)),
				Vector3(0.06, SEAT_Y - 0.05, 0.06), "wood_trim")
	for side: float in [-1.0, 1.0]:
		_visual_box("LoungerRail", base + Vector3(0.0, SEAT_Y - 0.06, side * (WIDTH / 2.0 - 0.03)),
			Vector3(LENGTH, 0.08, 0.05), "wood_trim")
	# Seat slats from the hinge to the foot end.
	var seat_start: float = HINGE_X
	var seat_end: float = LENGTH / 2.0 - 0.02
	var slat_count: int = 9
	var slat_pitch: float = (seat_end - seat_start) / float(slat_count)
	for slat: int in range(slat_count):
		_visual_box("LoungerSlat", base + Vector3(seat_start + (float(slat) + 0.5) * slat_pitch, SEAT_Y, 0.0),
			Vector3(slat_pitch * 0.78, 0.03, WIDTH - 0.06), "wood_plank_light")
	_visual_box("LoungerSeatCushion", base + Vector3((seat_start + seat_end) / 2.0, SEAT_Y + 0.05, 0.0),
		Vector3(seat_end - seat_start - 0.04, 0.07, WIDTH - 0.1), "linen")
	# Backrest: rises from the hinge toward -X; the cushion lies on it.
	var direction: Vector3 = Vector3(-cos(BACK_ANGLE), sin(BACK_ANGLE), 0.0)
	var hinge: Vector3 = base + Vector3(HINGE_X, SEAT_Y, 0.0)
	var back: MeshInstance3D = _visual_box("LoungerBack", hinge + direction * (BACK_LENGTH / 2.0),
		Vector3(BACK_LENGTH, 0.04, WIDTH - 0.06), "wood_plank_light")
	back.rotation.z = -BACK_ANGLE
	var normal: Vector3 = Vector3(sin(BACK_ANGLE), cos(BACK_ANGLE), 0.0)
	var back_cushion: MeshInstance3D = _visual_box("LoungerBackCushion",
		hinge + direction * (BACK_LENGTH / 2.0) + normal * 0.055,
		Vector3(BACK_LENGTH - 0.04, 0.07, WIDTH - 0.1), "linen")
	back_cushion.rotation.z = -BACK_ANGLE
	# Prop under the raised backrest.
	_visual_box("LoungerProp", hinge + direction * (BACK_LENGTH * 0.75) + Vector3(0.0, -0.18, 0.0),
		Vector3(0.04, 0.36, WIDTH - 0.12), "wood_trim")


## Small slatted table with a parasol between the two loungers.
func _lounger_side_table(base: Vector3) -> void:
	var first_part: int = get_child_count()
	_box_body("LoungerTable", base + Vector3(0.0, 0.2, 0.0), Vector3(0.42, 0.4, 0.42), "wood_trim", "villa_exterior")
	_visual_box("LoungerTableTop", base + Vector3(0.0, 0.41, 0.0), Vector3(0.46, 0.03, 0.46), "wood_plank_light")
	FurniturePlaces.wrap_place(self, first_part, "pool_side_table", "side_table", "Pool side table", "garden",
		base, Vector3(0.46, 0.43, 0.46), Vector3(-1.0, 0.0, 0.0))
	first_part = get_child_count()
	_visual_box("ParasolPole", base + Vector3(0.0, 1.2, 0.0), Vector3(0.04, 2.4, 0.04), "wood_trim")
	var canopy: MeshInstance3D = MeshInstance3D.new()
	canopy.name = "ParasolCanopy"
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.04
	cone.bottom_radius = 1.25
	cone.height = 0.38
	cone.radial_segments = 8
	canopy.mesh = cone
	canopy.material_override = HOUSE_MATERIALS.get_material("parasol")
	canopy.position = base + Vector3(0.0, 2.3, 0.0)
	add_child(canopy)
	FurniturePlaces.wrap_place(self, first_part, "pool_parasol", "parasol", "Parasol", "garden",
		base, Vector3(2.5, 2.5, 2.5), Vector3(-1.0, 0.0, 0.0))


func _build_path(points_variant: Variant) -> void:
	if not points_variant is Array:
		return
	var points: Array = points_variant
	var stone_index: int = 0
	for segment_index: int in range(points.size() - 1):
		var start: Vector2 = _world(_vec2(points[segment_index]))
		var end: Vector2 = _world(_vec2(points[segment_index + 1]))
		var length: float = start.distance_to(end)
		var steps: int = maxi(1, int(length / 0.75))
		for step: int in range(steps):
			var point: Vector2 = start.lerp(end, (float(step) + 0.5) / float(steps))
			# Small deterministic jitter so the stones look hand-laid.
			var jitter: float = sin(float(stone_index) * 2.3) * 0.08
			var stone: MeshInstance3D = _visual_box(
				"PathStone_%02d" % stone_index,
				Vector3(point.x + jitter, GROUND_TOP + 0.015, point.y - jitter),
				Vector3(0.58, 0.04, 0.5),
				"stone"
			)
			stone.rotation.y = jitter * 2.0
			stone_index += 1


func _build_pergola(area: Rect2, table: Rect2) -> void:
	if area.size.x <= 0.0:
		return
	var center: Vector2 = area.get_center()
	FurniturePlaces.mark_zone(self, "pergola", "Pergola", "garden", area)
	_box_body("PergolaDeck", Vector3(center.x, 0.0, center.y), Vector3(area.size.x, 0.08, area.size.y),
		"wood_plank_light", "villa_exterior")
	var post_height: float = 2.6
	var inset: float = 0.25
	for corner: Vector2 in [
		area.position + Vector2(inset, inset),
		Vector2(area.end.x - inset, area.position.y + inset),
		Vector2(area.position.x + inset, area.end.y - inset),
		area.end - Vector2(inset, inset),
	]:
		_box_body("PergolaPost", Vector3(corner.x, post_height / 2.0, corner.y),
			Vector3(0.16, post_height, 0.16), "wood_trim", "villa_exterior")
	for side: float in [area.position.y + inset, area.end.y - inset]:
		_visual_box("PergolaBeam", Vector3(center.x, post_height + 0.08, side),
			Vector3(area.size.x, 0.16, 0.12), "wood_trim")
	var slats: int = 9
	for slat: int in range(slats):
		var x: float = lerpf(area.position.x + 0.3, area.end.x - 0.3, float(slat) / float(slats - 1))
		_visual_box("PergolaSlat", Vector3(x, post_height + 0.22, center.y),
			Vector3(0.07, 0.1, area.size.y + 0.3), "wood_plank_light")
	if table.size.x > 0.0:
		var table_center: Vector2 = table.get_center()
		var first_part: int = get_child_count()
		_box_body("PicnicTable", Vector3(table_center.x, 0.74, table_center.y),
			Vector3(table.size.x, 0.06, table.size.y * 0.55), "wood_plank_light", "villa_exterior")
		for leg_x: float in [table.position.x + 0.2, table.end.x - 0.2]:
			_visual_box("PicnicLeg", Vector3(leg_x, 0.37, table_center.y), Vector3(0.08, 0.72, table.size.y * 0.5), "wood_trim")
		for bench_side: float in [-1.0, 1.0]:
			var z: float = table_center.y + bench_side * table.size.y * 0.45
			_box_body("PicnicBench", Vector3(table_center.x, 0.44, z),
				Vector3(table.size.x, 0.05, 0.3), "wood_plank_light", "villa_exterior")
		# Table and benches are one place: a library garden table can stand there
		# (the table dressing, VillaGardenExtras, rides on its top).
		var place: Node3D = FurniturePlaces.wrap_place(self, first_part, PERGOLA_TABLE, "garden_table", "Pergola table", "garden",
			Vector3(table_center.x, 0.0, table_center.y), Vector3(table.size.x, PERGOLA_TABLE_TOP, table.size.y * 1.1), Vector3(0, 0, -1))
		# The picnic table has its own benches; any other table gets chairs.
		for side: int in [-1, 1]:
			for slot: int in [-1, 1]:
				FurniturePlaces.add_extra_seat(place, PERGOLA_CHAIR, side, slot)
	# Warm paper lanterns under the pergola: the only real light outside.
	for lantern_index: int in range(3):
		var x: float = lerpf(area.position.x + 1.2, area.end.x - 1.2, float(lantern_index) / 2.0)
		var lantern: MeshInstance3D = _visual_sphere("PergolaLantern", Vector3(x, post_height - 0.25, center.y), 0.16, "lamp_glow")
		lantern.add_to_group("villa_lamps")
	var light: OmniLight3D = OmniLight3D.new()
	light.name = "PergolaLight"
	light.light_color = Color(1.0, 0.7, 0.42)
	light.light_energy = 1.4
	light.omni_range = 6.0
	light.position = Vector3(center.x, post_height - 0.4, center.y)
	add_child(light)


func _build_tree(tree_index: int, plot_point: Vector2) -> void:
	var point: Vector2 = _world(plot_point)
	var scale_variation: float = 0.85 + 0.3 * absf(sin(float(tree_index) * 1.7))
	var trunk_height: float = 2.2 * scale_variation
	var trunk: StaticBody3D = StaticBody3D.new()
	trunk.name = "Tree_%d" % tree_index
	trunk.add_to_group("villa_trees")
	trunk.position = Vector3(point.x, 0.0, point.y)
	add_child(trunk)
	var trunk_mesh: MeshInstance3D = MeshInstance3D.new()
	var cylinder: CylinderMesh = CylinderMesh.new()
	cylinder.top_radius = 0.12
	cylinder.bottom_radius = 0.2
	cylinder.height = trunk_height
	cylinder.radial_segments = 7
	trunk_mesh.mesh = cylinder
	trunk_mesh.material_override = HOUSE_MATERIALS.get_material("bark")
	trunk_mesh.position.y = trunk_height / 2.0
	trunk.add_child(trunk_mesh)
	var shape: CollisionShape3D = CollisionShape3D.new()
	var trunk_shape: CylinderShape3D = CylinderShape3D.new()
	trunk_shape.radius = 0.25
	trunk_shape.height = trunk_height
	shape.shape = trunk_shape
	shape.position.y = trunk_height / 2.0
	trunk.add_child(shape)
	# Three overlapping low-poly blobs form the canopy.
	var blobs: Array = [
		[Vector3(0.0, trunk_height + 0.6, 0.0), 1.5],
		[Vector3(0.55, trunk_height + 0.15, 0.3), 1.05],
		[Vector3(-0.5, trunk_height + 0.3, -0.35), 1.1],
	]
	for blob_index: int in range(blobs.size()):
		var blob: Array = blobs[blob_index]
		var canopy: MeshInstance3D = MeshInstance3D.new()
		var sphere: SphereMesh = SphereMesh.new()
		var radius: float = float(blob[1]) * scale_variation
		sphere.radius = radius
		sphere.height = radius * 1.7
		sphere.radial_segments = 8
		sphere.rings = 5
		canopy.mesh = sphere
		canopy.material_override = HOUSE_MATERIALS.get_material("foliage" if blob_index != 1 else "foliage_light")
		canopy.position = (blob[0] as Vector3) * Vector3(1.0, 1.0, 1.0)
		trunk.add_child(canopy)
	# The tree is a furniture place: the trunk's collision stays, its meshes
	# can be swapped for another tree.
	for child: Node in trunk.get_children():
		if child is MeshInstance3D:
			child.set_meta("furniture_part", "base")
	trunk.set_meta("place_id", "garden_tree_%d" % tree_index)
	trunk.set_meta("place_kind", "garden_tree")
	trunk.set_meta("place_name", "Tree %d" % tree_index)
	trunk.set_meta("place_room", "garden")
	trunk.set_meta("footprint", Vector3(3.2, trunk_height + 2.0, 3.2) * scale_variation)
	trunk.set_meta("back_direction", Vector3(0.0, 0.0, -1.0))
	trunk.add_to_group(FurniturePlaces.PLACE_GROUP)


## Invisible walls on the plot's sides; the north side is open through the
## back gate into the park and the front is open to the street, with a far
## edge two blocks away. The visible fence replaces the old hedges.
func _build_boundary(plot: Vector2, _driveway: Rect2) -> void:
	var area: Rect2 = Rect2(-_origin, plot)
	var center: Vector2 = area.get_center()
	var gate_x: float = VillaGardenExtras.GATE_X
	var gate_half: float = VillaGardenExtras.GATE_WIDTH / 2.0
	var west_len: float = gate_x - gate_half - area.position.x
	var east_len: float = area.end.x - (gate_x + gate_half)
	_invisible_wall("PlotBoundary", Vector3(area.position.x + west_len / 2.0, BOUNDARY_HEIGHT / 2.0, area.position.y), Vector3(west_len, BOUNDARY_HEIGHT, 0.2))
	_invisible_wall("PlotBoundary", Vector3(area.end.x - east_len / 2.0, BOUNDARY_HEIGHT / 2.0, area.position.y), Vector3(east_len, BOUNDARY_HEIGHT, 0.2))
	# The front (street side) and the park are open: the owner wants to walk
	# out onto the streets. The invisible edge sits two blocks away instead,
	# on the far side of the outer streets.
	var limits: Rect2 = NEIGHBOURHOOD.walk_limits(area)
	var limits_center: Vector2 = limits.get_center()
	var wall_height: float = 6.0
	_invisible_wall("WorldBoundaryNorth", Vector3(limits_center.x, wall_height / 2.0, limits.position.y), Vector3(limits.size.x, wall_height, 0.4))
	_invisible_wall("WorldBoundarySouth", Vector3(limits_center.x, wall_height / 2.0, limits.end.y), Vector3(limits.size.x, wall_height, 0.4))
	_invisible_wall("WorldBoundaryWest", Vector3(limits.position.x, wall_height / 2.0, limits_center.y), Vector3(0.4, wall_height, limits.size.y))
	_invisible_wall("WorldBoundaryEast", Vector3(limits.end.x, wall_height / 2.0, limits_center.y), Vector3(0.4, wall_height, limits.size.y))
	_invisible_wall("PlotBoundary", Vector3(area.position.x, BOUNDARY_HEIGHT / 2.0, center.y), Vector3(0.2, BOUNDARY_HEIGHT, area.size.y))
	_invisible_wall("PlotBoundary", Vector3(area.end.x, BOUNDARY_HEIGHT / 2.0, center.y), Vector3(0.2, BOUNDARY_HEIGHT, area.size.y))


func _hedge(start: Vector2, end: Vector2, height: float, depth: float) -> void:
	var length: float = start.distance_to(end)
	if length < 0.1:
		return
	var center: Vector2 = (start + end) / 2.0
	var along_x: bool = absf(end.x - start.x) >= absf(end.y - start.y)
	var size: Vector3 = Vector3(length, height, depth) if along_x else Vector3(depth, height, length)
	_box_body("Hedge", Vector3(center.x, height / 2.0, center.y), size, "hedge", "villa_hedges")


## Gable roof over the house footprint. The ridge runs along the longer side.
## The upper floor's outer wall line (plan x, z) the roof rests on:
## {"min": Vector2, "max": Vector2, "base_y": float}, or {} without walls.
static func roof_frame(layout: Dictionary) -> Dictionary:
	var walls_variant: Variant = layout.get("walls", {}).get("1")
	if not walls_variant is Array:
		return {}
	var minimum: Vector2 = Vector2(INF, INF)
	var maximum: Vector2 = Vector2(-INF, -INF)
	for wall_variant: Variant in walls_variant:
		var wall: Dictionary = wall_variant
		for point_data: Array in [wall["from"], wall["to"]]:
			var point: Vector2 = Vector2(float(point_data[0]), float(point_data[1]))
			minimum = minimum.min(point)
			maximum = maximum.max(point)
	if minimum.x == INF:
		return {}
	var inset: float = float(layout.get("ext_wall_thickness", 0.25)) / 2.0
	return {"min": minimum - Vector2(inset, inset), "max": maximum + Vector2(inset, inset),
		"base_y": float(layout["floor_height"]) + float(layout["wall_height"]) + 0.15}


## Height of the roof's outer surface above plan depth z (either slope).
static func roof_height_at(layout: Dictionary, z: float) -> float:
	var frame: Dictionary = roof_frame(layout)
	if frame.is_empty():
		return 0.0
	var minimum: Vector2 = frame["min"]
	var maximum: Vector2 = frame["max"]
	var half: float = (maximum.y - minimum.y) / 2.0
	var from_ridge: float = absf(z - (minimum.y + maximum.y) / 2.0)
	return float(frame["base_y"]) + ROOF_RISE * (1.0 - from_ridge / half)


func _build_roof() -> void:
	var frame: Dictionary = roof_frame(layout_data)
	if frame.is_empty():
		return
	var minimum: Vector2 = frame["min"]
	var maximum: Vector2 = frame["max"]
	var base_y: float = frame["base_y"]
	var x0: float = minimum.x - ROOF_OVERHANG
	var x1: float = maximum.x + ROOF_OVERHANG
	var z0: float = minimum.y - ROOF_OVERHANG
	var z1: float = maximum.y + ROOF_OVERHANG
	var ridge_z: float = (minimum.y + maximum.y) / 2.0
	var overhang_drop: float = ROOF_RISE * ROOF_OVERHANG / ((maximum.y - minimum.y) / 2.0)
	var eave_y: float = base_y - overhang_drop
	var ridge_y: float = base_y + ROOF_RISE

	var slopes: SurfaceTool = SurfaceTool.new()
	slopes.begin(Mesh.PRIMITIVE_TRIANGLES)
	# North slope (faces -Z and up), south slope (faces +Z and up).
	_quad(slopes, Vector3(x0, eave_y, z0), Vector3(x1, eave_y, z0), Vector3(x1, ridge_y, ridge_z), Vector3(x0, ridge_y, ridge_z))
	_quad(slopes, Vector3(x1, eave_y, z1), Vector3(x0, eave_y, z1), Vector3(x0, ridge_y, ridge_z), Vector3(x1, ridge_y, ridge_z))
	slopes.generate_normals()
	var roof: MeshInstance3D = MeshInstance3D.new()
	roof.name = "RoofSlopes"
	roof.add_to_group("villa_roof")
	roof.mesh = slopes.commit()
	roof.material_override = _double_sided("roof")
	# A single-plane roof that shadows itself shows wavy acne, so the visible
	# roof casts no shadow and a copy slightly below it casts the shadow.
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(roof)
	var roof_shadow: MeshInstance3D = MeshInstance3D.new()
	roof_shadow.name = "RoofShadow"
	roof_shadow.mesh = roof.mesh
	roof_shadow.material_override = roof.material_override
	roof_shadow.position.y = -0.15
	roof_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(roof_shadow)

	var gables: SurfaceTool = SurfaceTool.new()
	gables.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gable_x: float in [minimum.x, maximum.x]:
		var a: Vector3 = Vector3(gable_x, base_y, minimum.y)
		var b: Vector3 = Vector3(gable_x, base_y, maximum.y)
		var c: Vector3 = Vector3(gable_x, ridge_y, ridge_z)
		if gable_x == minimum.x:
			_triangle(gables, a, b, c)  # faces -X
		else:
			_triangle(gables, b, a, c)  # faces +X
	gables.generate_normals()
	var gable_mesh: MeshInstance3D = MeshInstance3D.new()
	gable_mesh.name = "RoofGables"
	gable_mesh.add_to_group("villa_roof")
	gable_mesh.mesh = gables.commit()
	gable_mesh.material_override = _double_sided("wall_living")
	add_child(gable_mesh)


func _double_sided(material_name: String) -> StandardMaterial3D:
	var material: StandardMaterial3D = HOUSE_MATERIALS.get_material(material_name).duplicate() as StandardMaterial3D
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_triangle(tool, a, b, c)
	_triangle(tool, a, c, d)


func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	# Godot treats clockwise winding (seen from the front) as the front face.
	tool.add_vertex(a)
	tool.add_vertex(c)
	tool.add_vertex(b)


# --- Primitive helpers ------------------------------------------------------

func _box_body(body_name: String, position: Vector3, size: Vector3, material_name: String, group_name: String) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	body.position = position
	body.add_to_group(group_name)
	add_child(body)
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = "MeshInstance3D"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	body.add_child(mesh_node)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return body


func _visual_box(node_name: String, position: Vector3, size: Vector3, material_name: String) -> MeshInstance3D:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = position
	add_child(mesh_node)
	return mesh_node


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


## Now that the streets can be walked, the neighbours' houses are solid:
## one static body with a box per house and garage inside the walk limits.
func _build_neighbour_collision(neighbourhood: Node, limits: Rect2) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "NeighbourHouseCollision"
	body.add_to_group("villa_neighbour_houses")
	add_child(body)
	for entry: Array in neighbourhood.get("solid_boxes"):
		var xform: Transform3D = entry[0]
		if not limits.grow(20.0).has_point(Vector2(xform.origin.x, xform.origin.z)):
			continue
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = entry[1]
		var collision: CollisionShape3D = CollisionShape3D.new()
		collision.shape = shape
		collision.transform = xform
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
