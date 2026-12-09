extends Node
## Town: neighbour houses are Blender models of the town library, and cars
## of the library drive on the street grid (also beyond the walk limits),
## keep to their lane, wait for the car ahead and for a person on the road,
## and park along the kerbs.

const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")

var _failures: int = 0


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)


func _run() -> void:
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(game)
	for i: int in 3:
		await get_tree().physics_frame
	var player: CharacterBody3D = game.get_node("Player") as CharacterBody3D
	var town: Node = get_tree().get_first_node_in_group("villa_neighbourhood")
	var area: Rect2 = town.get("plot_area")
	# Houses: library models only, several designs.
	var designs: int = 0
	for child: Node in town.get_children():
		if child is MultiMeshInstance3D and child.name.begins_with("Batch_model_town_house"):
			designs += 1
		_check(not child.name.begins_with("Batch_box_n_wall"), "Neighbour walls should not be boxes any more (%s)." % child.name)
	_check(designs >= 8, "The street should show many house designs (got %d batches)." % designs)
	_check(int(town.get("house_count")) >= 40, "There should still be many neighbour houses.")
	var towers: int = 0
	for child: Node in town.get_children():
		if child.name.begins_with("Batch_model_town_tower"):
			towers += 1
	_check(towers >= 3, "The skyline should use the library towers (got %d)." % towers)

	var traffic: TownTraffic = town.get_node_or_null("TownTraffic") as TownTraffic
	_check(traffic != null, "The town should have traffic.")
	if traffic == null:
		_finish()
		return
	_check(traffic.cars.size() >= 12, "Enough cars should drive (%d)." % traffic.cars.size())
	_check(traffic.parked_count >= 20, "Cars should be parked along the kerbs (%d)." % traffic.parked_count)
	var meshes: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group("town_cars"):
		meshes[(node.get_node("Body") as MeshInstance3D).mesh] = true
	_check(meshes.size() >= 6, "Cars should be of many kinds (%d)." % meshes.size())
	var limits: Rect2 = NEIGHBOURHOOD.walk_limits(area)
	var xs: Array[float] = NEIGHBOURHOOD.road_lines_x(area)
	var zs: Array[float] = NEIGHBOURHOOD.road_lines_z(area)
	# Keep the player out of the way while the cars drive.
	player.global_position = Vector3(area.get_center().x, 0.2, area.get_center().y)
	var start: Array[Vector3] = []
	for node: Node3D in traffic.moving_cars():
		start.append(node.global_position)
	var off_road: int = 0
	var outside: int = 0
	for frame: int in 240:
		await get_tree().physics_frame
		if frame % 20 != 0:
			continue
		for node: Node3D in traffic.moving_cars():
			var p: Vector3 = node.global_position
			var to_road: float = INF
			for x: float in xs:
				to_road = minf(to_road, absf(p.x - x))
			for z: float in zs:
				to_road = minf(to_road, absf(p.z - z))
			if to_road > 3.6:
				off_road += 1
			if not limits.has_point(Vector2(p.x, p.z)):
				outside += 1
	var moved: int = 0
	var index: int = 0
	for node: Node3D in traffic.moving_cars():
		if node.global_position.distance_to(start[index]) > 8.0:
			moved += 1
		index += 1
	_check(moved * 10 >= traffic.cars.size() * 6, "Most cars should drive (%d of %d moved)." % [moved, traffic.cars.size()])
	_check(off_road == 0, "Cars should stay on the streets (%d off)." % off_road)
	print("Traffic: %d driving, %d parked, %d samples beyond the walk limits" % [traffic.cars.size(), traffic.parked_count, outside])
	# A person on the road stops the car coming.
	var car: Dictionary = {}
	for candidate: Dictionary in traffic.cars:
		if str(candidate["state"]) == "drive" and float(candidate["speed"]) > 5.0:
			car = candidate
			break
	_check(not car.is_empty(), "Some car should be cruising.")
	if not car.is_empty():
		var node: Node3D = car["node"]
		player.set_physics_process(false)
		player.global_position = node.global_position + node.global_basis.z * 14.0 + Vector3.UP * 0.1
		for frame: int in 150:
			await get_tree().physics_frame
		var gap: float = (player.global_position - node.global_position).dot(node.global_basis.z)
		_check(float(car["speed"]) < 0.5 and gap > 3.0, "A car should stop before a person on the road (speed %.1f, gap %.1f)." % [float(car["speed"]), gap])
		player.set_physics_process(true)
	game.queue_free()
	await get_tree().process_frame
	_finish()


func _finish() -> void:
	if _failures == 0:
		print("Traffic tests passed.")
	else:
		print("Traffic tests failed with %d problem(s)." % _failures)
	get_tree().quit(1 if _failures > 0 else 0)
