extends Node

## Garden additions: the back gate leads into the park only when open, the
## fence keeps the player in, and the garage door, car door and record player
## respond. Loads only the house scene; no saved data is touched.

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var house: Node3D = HOUSE_SCENE.instantiate()
	add_child(house)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var extras: VillaGardenExtras = house.find_child("GardenExtras", true, false) as VillaGardenExtras
	_check(extras != null, "The garden extras should be built.")
	if extras == null:
		_finish()
		return
	var gate: GardenGate = extras.find_child("BackGate", true, false) as GardenGate
	_check(gate != null and not gate.is_open, "The back gate should start closed.")
	var north: float = extras.plot.position.y
	var start: Vector3 = Vector3(VillaGardenExtras.GATE_X, 0.2, north + 2.5)
	var closed_end: Vector3 = await _walk(start, Vector3(0.0, 0.0, -2.5), 150)
	_check(closed_end.z > north, "A closed gate should keep the player in the garden (got z %.2f)." % closed_end.z)
	gate.set_open(true, false)
	await get_tree().physics_frame
	var open_end: Vector3 = await _walk(start, Vector3(0.0, 0.0, -2.5), 200)
	_check(open_end.z < north - 3.0 and open_end.y > -0.5, "An open gate should lead into the park (got %s)." % open_end)
	var far_end: Vector3 = await _walk(Vector3(VillaGardenExtras.GATE_X, 0.2, north - 3.0), Vector3(0.0, 0.0, -4.0), 400)
	# No invisible edge any more (owner's wish); the ground goes on.
	_check(far_end.z < north - 10.0 and far_end.y > -0.5, "The park and the land beyond should be walkable ground with no invisible wall (got %s)." % far_end)
	# The fence holds on the street side away from the driveways.
	var fence_end: Vector3 = await _walk(Vector3(-4.0, 0.2, extras.plot.end.y - 2.0), Vector3(0.0, 0.0, 2.5), 150)
	_check(fence_end.z < extras.plot.end.y, "The street fence should keep the player in (got z %.2f)." % fence_end.z)

	var garage_door: GarageDoor = extras.find_child("GarageDoor", true, false) as GarageDoor
	_check(garage_door != null and garage_door.is_open, "The garage door should start open.")
	if garage_door != null:
		garage_door.set_open(false, false)
		var closed_panel: Transform3D = garage_door.get_node("Panel").transform
		garage_door.set_open(true, false)
		_check(not closed_panel.is_equal_approx(garage_door.get_node("Panel").transform), "The garage door should move when used.")
	var car_door: CarDoor = extras.find_child("DriverDoor", true, false) as CarDoor
	_check(car_door != null, "The car should have a driver's door.")
	if car_door != null:
		car_door.set_open(true, false)
		_check(absf((car_door.get_parent() as Node3D).rotation.y) > 0.5, "The car door should swing open.")
		car_door.set_open(false, false)
	var record: RecordPlayer = extras.find_child("RecordPlayer", true, false) as RecordPlayer
	_check(record != null, "There should be a record player by the pool.")
	if record != null:
		record.interact(null)
		_check(record.is_playing, "Clicking the record player should start it.")
		record.interact(null)
		_check(not record.is_playing, "Clicking again should stop it.")
	_check(extras.find_child("DogHouse", true, false) != null, "There should be a dog house.")
	_check(extras.find_child("DogBowl", true, false) != null, "There should be a dog bowl.")
	_check(extras.find_child("FestoonBulb", true, false) != null, "The pergola should have string lights.")
	_check(extras.find_child("BBQCart", true, false) != null, "There should be a barbecue.")
	_check(extras.find_child("LoungeSeat", true, false) != null, "There should be a lounge corner.")
	# Owner's wish: the invisible edge is two blocks away, not at the fence,
	# and the neighbours' houses are solid now that the streets are open.
	var edges: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group("villa_boundaries"):
		if String(node.name).begins_with("WorldBoundary"):
			edges.append(node)
	_check(edges.size() == 4, "There should be a far invisible edge on four sides (got %d)." % edges.size())
	var neighbour_bodies: Array[Node] = get_tree().get_nodes_in_group("villa_neighbour_houses")
	_check(not neighbour_bodies.is_empty() and neighbour_bodies[0].get_child_count() > 20, "The neighbours' houses should be solid.")
	var street_end: Vector3 = await _walk(Vector3(VillaGardenExtras.GARAGE_DRIVEWAY.get_center().x, 0.2, extras.plot.end.y - 1.0), Vector3(0.0, 0.0, 4.0), 150)
	_check(street_end.z > extras.plot.end.y + 3.0, "The player should walk out through the drive to the street (got z %.2f)." % street_end.z)
	_finish()


func _walk(from: Vector3, velocity: Vector3, frames: int) -> Vector3:
	var probe: CharacterBody3D = CharacterBody3D.new()
	var capsule: CollisionShape3D = CollisionShape3D.new()
	var shape: CapsuleShape3D = CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.7
	capsule.shape = shape
	capsule.position.y = 0.85
	probe.add_child(capsule)
	probe.floor_snap_length = 0.2
	add_child(probe)
	probe.global_position = from
	await get_tree().physics_frame
	var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	for _frame: int in range(frames):
		probe.velocity = Vector3(velocity.x, 0.0 if probe.is_on_floor() else probe.velocity.y - gravity / 60.0, velocity.z)
		probe.move_and_slide()
		await get_tree().physics_frame
	var end: Vector3 = probe.global_position
	probe.queue_free()
	return end


func _finish() -> void:
	if _failures.is_empty():
		print("Garden extras tests passed.")
		get_tree().quit(0)
	else:
		for failure: String in _failures:
			push_error(failure)
		get_tree().quit(1)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
