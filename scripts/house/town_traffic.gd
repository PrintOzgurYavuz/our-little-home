extends Node3D
class_name TownTraffic

## Cars of the town library driving on the street grid around the plot (and
## beyond the walk limits, so they are seen from its edge), plus parked cars
## along the kerbs. Cars keep to the right, turn at random at crossings, wait
## behind each other and for people on the road, and now and then pull in to
## a free kerb spot, stay a while and drive off again. Cars that reach the
## end of a street leave the town and come back in at another street end.
##
## Visual traffic: it is not saved or shared with the partner.

const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const CAR_FAMILY: String = "town_car"
const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")
## Lane centre and kerb (parking) offsets from the street's middle line.
const LANE: float = 1.55
const KERB: float = 2.75
## Where a turn starts before the crossing's middle.
const TURN: float = 6.0
const CRUISE_MIN: float = 8.0
const CRUISE_MAX: float = 12.5
const TURN_SPEED: float = 4.5
const ACCEL: float = 3.0
const BRAKE: float = 7.0
## Gap kept to the car (or person) ahead.
const GAP: float = 6.5
## Parked cars along the kerbs (the rest of the spots stay free for drivers).
const MAX_PARKED: int = 40
## Cars are not drawn beyond this distance.
const DRAW_DISTANCE: float = 190.0
const PAINTS: Array[Color] = [
	Color(0.80, 0.12, 0.10), Color(0.12, 0.25, 0.55), Color(0.93, 0.93, 0.92), Color(0.08, 0.08, 0.09),
	Color(0.55, 0.57, 0.60), Color(0.20, 0.42, 0.30), Color(0.85, 0.70, 0.45), Color(0.35, 0.62, 0.80),
	Color(0.60, 0.10, 0.20), Color(0.95, 0.55, 0.15),
]

## Nodes: crossings and street ends, Vector3 on the ground.
var nodes: Array[Vector3] = []
## Node index -> Array of neighbour node indices.
var links: Dictionary = {}
var ends: Array[int] = []
var cars: Array[Dictionary] = []
var parked_count: int = 0
## Kerb spots: {"from", "to", "s" (metres along), "taken": bool}.
var spots: Array[Dictionary] = []
var _models: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _walk: Rect2 = Rect2()
var _plot: Rect2 = Rect2()


func build(area: Rect2, moving: int = 16, seed_value: int = -1) -> void:
	_plot = area
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_load_models()
	if _models.is_empty():
		return
	_walk = NEIGHBOURHOOD.walk_limits(area)
	var xs: Array[float] = NEIGHBOURHOOD.road_lines_x(area)
	var zs: Array[float] = NEIGHBOURHOOD.road_lines_z(area)
	var x_range: Vector2 = Vector2(xs[0] - 110.0, xs[3] + 110.0)
	var z_range: Vector2 = Vector2(zs[0] - 100.0, zs[3] + 100.0)
	_build_graph(xs, zs, x_range, z_range)
	_build_spots()
	# Parked cars along the kerbs inside the walk limits.
	var free: Array[Dictionary] = spots.duplicate()
	while parked_count < MAX_PARKED and not free.is_empty():
		var spot: Dictionary = free.pop_at(_rng.randi_range(0, free.size() - 1))
		if not _spot_near_taken(spot):
			_add_parked(spot)
	for index: int in range(moving):
		_add_moving()


func _load_models() -> void:
	ASSET_CATALOG.ensure_loaded()
	for asset_id: String in ASSET_CATALOG.all_ids():
		var entry: Dictionary = ASSET_CATALOG.get_entry(asset_id)
		if str(entry.get("family", "")) != CAR_FAMILY:
			continue
		var path: String = str(entry.get("res_path", ""))
		if path == "" or not ResourceLoader.exists(path):
			continue
		var scene: PackedScene = load(path) as PackedScene
		var root: Node = scene.instantiate()
		var mesh: Mesh = null
		for child: Node in root.find_children("*", "MeshInstance3D", true, false):
			mesh = (child as MeshInstance3D).mesh
			break
		root.free()
		if mesh == null:
			continue
		var size: Array = entry.get("size_m", [1.9, 4.6, 1.5])
		var paint: int = -1
		for surface: int in mesh.get_surface_count():
			var material: Material = mesh.surface_get_material(surface)
			if material != null and material.resource_name.begins_with("car_paint"):
				paint = surface
		_models.append({"id": asset_id, "mesh": mesh, "paint": paint, "size": Vector3(float(size[0]), float(size[2]), float(size[1]))})


# --- Street graph -------------------------------------------------------------

func _build_graph(xs: Array[float], zs: Array[float], x_range: Vector2, z_range: Vector2) -> void:
	var grid: Dictionary = {}
	for i: int in xs.size():
		for j: int in zs.size():
			grid[Vector2i(i, j)] = _add_node(Vector3(xs[i], 0.0, zs[j]))
	for j: int in zs.size():
		var west: int = _add_node(Vector3(x_range.x, 0.0, zs[j]))
		var east: int = _add_node(Vector3(x_range.y, 0.0, zs[j]))
		ends.append_array([west, east])
		var row: Array[int] = [west]
		for i: int in xs.size():
			row.append(grid[Vector2i(i, j)])
		row.append(east)
		for k: int in row.size() - 1:
			_link(row[k], row[k + 1])
	for i: int in xs.size():
		var north: int = _add_node(Vector3(xs[i], 0.0, z_range.x))
		var south: int = _add_node(Vector3(xs[i], 0.0, z_range.y))
		ends.append_array([north, south])
		var column: Array[int] = [north]
		for j: int in zs.size():
			column.append(grid[Vector2i(i, j)])
		column.append(south)
		for k: int in column.size() - 1:
			_link(column[k], column[k + 1])


func _add_node(point: Vector3) -> int:
	nodes.append(point)
	links[nodes.size() - 1] = []
	return nodes.size() - 1


func _link(a: int, b: int) -> void:
	(links[a] as Array).append(b)
	(links[b] as Array).append(a)


func _is_end(node: int) -> bool:
	return node in ends


## The right-hand side of travelling from a to b.
func _right(a: int, b: int) -> Vector3:
	return (nodes[b] - nodes[a]).normalized().cross(Vector3.UP)


## Kerb spots on the streets inside the walk limits, away from crossings and
## the plot's own gate.
func _build_spots() -> void:
	for a: int in links:
		for b: int in links[a]:
			var length: float = nodes[a].distance_to(nodes[b])
			var s: float = 14.0
			while s < length - 14.0:
				var point: Vector3 = _lane_point(a, b, s, KERB)
				var inside: bool = _walk.grow(-4.0).has_point(Vector2(point.x, point.z))
				var at_gate: bool = absf(point.x - _plot.get_center().x) < 8.0 and absf(point.z - _plot.end.y) < 12.0
				if inside and not at_gate and _rng.randf() < 0.75:
					spots.append({"from": a, "to": b, "s": s, "taken": false})
				s += 7.0


## Parked cars keep a car's length between them.
func _spot_near_taken(spot: Dictionary) -> bool:
	for other: Dictionary in spots:
		if bool(other["taken"]) and int(other["from"]) == int(spot["from"]) and int(other["to"]) == int(spot["to"]) and absf(float(other["s"]) - float(spot["s"])) < 7.5:
			return true
	return false


func _lane_point(a: int, b: int, s: float, offset: float) -> Vector3:
	var direction: Vector3 = (nodes[b] - nodes[a]).normalized()
	return nodes[a] + direction * s + _right(a, b) * offset


# --- Cars -------------------------------------------------------------------------

func _make_car_node(model: Dictionary, moving: bool) -> Node3D:
	var body: Node3D
	if moving:
		var animatable: AnimatableBody3D = AnimatableBody3D.new()
		animatable.sync_to_physics = false
		body = animatable
	else:
		body = StaticBody3D.new()
	body.name = "Car%d" % get_child_count()
	body.add_to_group("town_cars")
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = "Body"
	mesh_instance.mesh = model["mesh"]
	mesh_instance.visibility_range_end = DRAW_DISTANCE
	if int(model["paint"]) >= 0:
		var paint: StandardMaterial3D = StandardMaterial3D.new()
		paint.albedo_color = PAINTS[_rng.randi_range(0, PAINTS.size() - 1)]
		paint.metallic = 0.35
		paint.roughness = 0.3
		mesh_instance.set_surface_override_material(int(model["paint"]), paint)
	body.add_child(mesh_instance)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	var size: Vector3 = model["size"]
	box.size = Vector3(size.x - 0.1, size.y - 0.3, size.z - 0.1)
	collision.shape = box
	collision.position.y = 0.3 + (size.y - 0.3) / 2.0
	body.add_child(collision)
	add_child(body)
	return body


func _add_parked(spot: Dictionary) -> void:
	var model: Dictionary = _models[_rng.randi_range(0, _models.size() - 1)]
	var node: Node3D = _make_car_node(model, false)
	var a: int = spot["from"]
	var b: int = spot["to"]
	_place(node, _lane_point(a, b, float(spot["s"]), KERB), (nodes[b] - nodes[a]).normalized())
	spot["taken"] = true
	parked_count += 1


func _add_moving() -> void:
	var model: Dictionary = _models[_rng.randi_range(0, _models.size() - 1)]
	var node: Node3D = _make_car_node(model, true)
	var a: int = _rng.randi_range(0, nodes.size() - 1)
	var options: Array = links[a]
	var b: int = options[_rng.randi_range(0, options.size() - 1)]
	var length: float = nodes[a].distance_to(nodes[b])
	var car: Dictionary = {
		"node": node, "from": a, "to": b, "s": _rng.randf_range(0.0, length * 0.8), "speed": 0.0,
		"cruise": _rng.randf_range(CRUISE_MIN, CRUISE_MAX), "length": float((model["size"] as Vector3).z),
		"state": "drive", "turn": {}, "wait": 0.0, "stuck": 0.0, "offset": LANE, "spot": {},
	}
	cars.append(car)
	_update_pose(car)


func _place(node: Node3D, point: Vector3, forward: Vector3) -> void:
	node.global_transform = Transform3D(Basis(Vector3.UP, atan2(forward.x, forward.z)), point)


# --- Driving ------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	for car: Dictionary in cars:
		_drive(car, delta, players)


func _drive(car: Dictionary, delta: float, players: Array[Node]) -> void:
	var node: Node3D = car["node"]
	match str(car["state"]):
		"parked":
			car["wait"] = float(car["wait"]) - delta
			if float(car["wait"]) <= 0.0 and _lane_clear_behind(car):
				car["state"] = "leave"
			return
		"leave":
			car["offset"] = move_toward(float(car["offset"]), LANE, delta * 0.8)
			if is_equal_approx(float(car["offset"]), LANE):
				(car["spot"] as Dictionary)["taken"] = false
				car["spot"] = {}
				car["state"] = "drive"
	var target: float = float(car["cruise"])
	var a: int = car["from"]
	var b: int = car["to"]
	var length: float = nodes[a].distance_to(nodes[b])
	var turn_at: float = length - (0.0 if _is_end(b) else TURN)
	if str(car["state"]) == "turning":
		target = TURN_SPEED
	elif not _is_end(b) and float(car["s"]) > turn_at - 12.0:
		target = minf(target, TURN_SPEED + (turn_at - float(car["s"])) * 0.6)
	# Pulling in to a kerb spot ahead.
	var spot: Dictionary = car["spot"]
	if str(car["state"]) == "drive" and spot.is_empty() and _rng.randf() < delta * 0.01:
		spot = _free_spot_ahead(car)
		if not spot.is_empty():
			spot["taken"] = true
			car["spot"] = spot
			car["state"] = "park"
	if str(car["state"]) == "park":
		var left: float = float(spot["s"]) - float(car["s"])
		target = minf(target, maxf(0.0, left * 0.7))
		if left < 12.0:
			car["offset"] = move_toward(float(car["offset"]), KERB, delta * 0.6)
		if left <= 0.3:
			car["s"] = float(spot["s"])
			car["offset"] = KERB
			car["speed"] = 0.0
			car["state"] = "parked"
			car["wait"] = _rng.randf_range(15.0, 70.0)
			_update_pose(car)
			return
	# Keep a gap to whatever is ahead (cars, people on the road).
	var ahead: float = _clear_ahead(car, players)
	if ahead < INF:
		target = minf(target, maxf(0.0, (ahead - GAP) * 1.2))
	if float(car["speed"]) < 0.2 and target < 0.2:
		car["stuck"] = float(car["stuck"]) + delta
	else:
		car["stuck"] = 0.0
	# Two cars at a crossing that wait for each other: the one that waited
	# longest goes on slowly (never into a person).
	if float(car["stuck"]) > 4.0 and not _person_ahead(car, players):
		target = 2.0
	var speed: float = float(car["speed"])
	speed = move_toward(speed, target, (ACCEL if target > speed else BRAKE) * delta)
	car["speed"] = speed
	_advance(car, speed * delta)
	_update_pose(car)


func _advance(car: Dictionary, step: float) -> void:
	if str(car["state"]) == "turning":
		var turn: Dictionary = car["turn"]
		turn["t"] = float(turn["t"]) + step / maxf(0.5, float(turn["length"]))
		if float(turn["t"]) >= 1.0:
			car["state"] = "drive"
			car["s"] = TURN
			car["turn"] = {}
		return
	car["s"] = float(car["s"]) + step
	var a: int = car["from"]
	var b: int = car["to"]
	var length: float = nodes[a].distance_to(nodes[b])
	if _is_end(b):
		if float(car["s"]) >= length:
			_reenter(car)
		return
	if float(car["s"]) >= length - TURN and str(car["state"]) == "drive":
		_start_turn(car)


## Leaves the town at a street end and comes back in at another.
func _reenter(car: Dictionary) -> void:
	var start: int = ends[_rng.randi_range(0, ends.size() - 1)]
	car["from"] = start
	car["to"] = (links[start] as Array)[0]
	car["s"] = 0.0
	car["speed"] = float(car["cruise"]) * 0.8


func _start_turn(car: Dictionary) -> void:
	var a: int = car["from"]
	var b: int = car["to"]
	var options: Array = []
	for next: int in links[b]:
		if next != a:
			options.append(next)
	if options.is_empty():
		options = [a]
	var c: int = options[_rng.randi_range(0, options.size() - 1)]
	var in_dir: Vector3 = (nodes[b] - nodes[a]).normalized()
	var out_dir: Vector3 = (nodes[c] - nodes[b]).normalized()
	var p0: Vector3 = nodes[b] - in_dir * TURN + _right(a, b) * LANE
	var p2: Vector3 = nodes[b] + out_dir * TURN + _right(b, c) * LANE
	var p1: Vector3 = (p0 + p2) / 2.0
	if absf(in_dir.dot(out_dir)) < 0.5:
		p1 = nodes[b] + _right(a, b) * LANE + _right(b, c) * LANE
	var length: float = 0.0
	var last: Vector3 = p0
	for k: int in range(1, 9):
		var point: Vector3 = _bezier(p0, p1, p2, float(k) / 8.0)
		length += last.distance_to(point)
		last = point
	car["turn"] = {"p0": p0, "p1": p1, "p2": p2, "t": 0.0, "length": length}
	car["state"] = "turning"
	car["from"] = b
	car["to"] = c


static func _bezier(p0: Vector3, p1: Vector3, p2: Vector3, t: float) -> Vector3:
	var u: float = 1.0 - t
	return p0 * u * u + p1 * 2.0 * u * t + p2 * t * t


func _car_pose(car: Dictionary) -> Transform3D:
	if str(car["state"]) == "turning":
		var turn: Dictionary = car["turn"]
		var t: float = clampf(float(turn["t"]), 0.0, 1.0)
		var point: Vector3 = _bezier(turn["p0"], turn["p1"], turn["p2"], t)
		var next: Vector3 = _bezier(turn["p0"], turn["p1"], turn["p2"], minf(1.0, t + 0.05))
		var back: Vector3 = _bezier(turn["p0"], turn["p1"], turn["p2"], maxf(0.0, t - 0.05))
		var forward: Vector3 = (next - back).normalized()
		return Transform3D(Basis(Vector3.UP, atan2(forward.x, forward.z)), point)
	var a: int = car["from"]
	var b: int = car["to"]
	var direction: Vector3 = (nodes[b] - nodes[a]).normalized()
	var point_s: Vector3 = _lane_point(a, b, float(car["s"]), float(car["offset"]))
	var yaw: float = atan2(direction.x, direction.z)
	# A little steer while changing to or from the kerb.
	if str(car["state"]) in ["park", "leave"] and not is_equal_approx(float(car["offset"]), KERB):
		yaw -= 0.12 if str(car["state"]) == "park" else -0.12
	return Transform3D(Basis(Vector3.UP, yaw), point_s)


func _update_pose(car: Dictionary) -> void:
	(car["node"] as Node3D).global_transform = _car_pose(car)


func _heading(car: Dictionary) -> Vector3:
	return (car["node"] as Node3D).global_basis.z


## Distance to the nearest car or person in front, in the car's lane.
func _clear_ahead(car: Dictionary, players: Array[Node]) -> float:
	var node: Node3D = car["node"]
	var origin: Vector3 = node.global_position
	var forward: Vector3 = _heading(car)
	var right: Vector3 = forward.cross(Vector3.UP)
	var look: float = float(car["speed"]) * 1.6 + GAP + 6.0
	var nearest: float = INF
	for other: Dictionary in cars:
		if other == car or str(other["state"]) == "parked":
			continue
		var offset: Vector3 = (other["node"] as Node3D).global_position - origin
		var along: float = offset.dot(forward)
		if along <= 0.5 or along > look:
			continue
		if absf(offset.dot(right)) < 1.6:
			nearest = minf(nearest, along - float(other["length"]) / 2.0 + 2.0)
	for player: Node in players:
		if not player is Node3D:
			continue
		var offset_p: Vector3 = (player as Node3D).global_position - origin
		var along_p: float = offset_p.dot(forward)
		if along_p > 0.0 and along_p < look + 4.0 and absf(offset_p.dot(right)) < 2.2:
			nearest = minf(nearest, along_p - 1.0)
	return nearest


func _person_ahead(car: Dictionary, players: Array[Node]) -> bool:
	var node: Node3D = car["node"]
	for player: Node in players:
		if player is Node3D:
			var offset: Vector3 = (player as Node3D).global_position - node.global_position
			if offset.dot(_heading(car)) > -1.0 and offset.length() < 9.0:
				return true
	return false


func _lane_clear_behind(car: Dictionary) -> bool:
	var node: Node3D = car["node"]
	for other: Dictionary in cars:
		if other == car or str(other["state"]) == "parked":
			continue
		var offset: Vector3 = (other["node"] as Node3D).global_position - node.global_position
		var along: float = offset.dot(_heading(car))
		if along < 2.0 and along > -18.0 and absf(offset.dot(_heading(car).cross(Vector3.UP))) < 2.5:
			return false
	return true


func _free_spot_ahead(car: Dictionary) -> Dictionary:
	for spot: Dictionary in spots:
		if bool(spot["taken"]) or int(spot["from"]) != int(car["from"]) or int(spot["to"]) != int(car["to"]):
			continue
		var left: float = float(spot["s"]) - float(car["s"])
		if left > 20.0 and left < 70.0:
			return spot
	return {}


## Moving cars, for tests and tools.
func moving_cars() -> Array[Node3D]:
	var result: Array[Node3D] = []
	for car: Dictionary in cars:
		result.append(car["node"])
	return result
