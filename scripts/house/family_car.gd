extends Node3D
class_name FamilyCar

## A family hatchback parked in the garage, facing +Z (out of the door). The
## cabin is hollow with seats, dashboard and steering wheel behind tinted
## glass; the driver's door (left, +X side) opens.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const LENGTH: float = 4.3
const WIDTH: float = 1.8
const PAINT: String = "car_paint"
## The cabin runs between these Z values; the bonnet and boot are solid.
const CABIN_BACK: float = -1.35
const CABIN_FRONT: float = 0.95
const SILL: float = 0.34
const BELT: float = 0.95
const ROOF: float = 1.45


func build() -> void:
	var half_l: float = LENGTH / 2.0
	var half_w: float = WIDTH / 2.0
	# One collision box for the body; the driver's door has its own.
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "CarBody"
	body.add_to_group("villa_garage")
	add_child(body)
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(WIDTH - 0.04, ROOF - 0.2, LENGTH)
	shape.shape = box
	shape.position.y = 0.2 + (ROOF - 0.2) / 2.0
	body.add_child(shape)
	# Floor pan, bonnet block and boot block.
	_box("FloorPan", Vector3(0.0, SILL, (CABIN_BACK + CABIN_FRONT) / 2.0), Vector3(WIDTH - 0.08, 0.06, CABIN_FRONT - CABIN_BACK), "charcoal")
	_box("Bonnet", Vector3(0.0, (0.3 + BELT - 0.04) / 2.0, (CABIN_FRONT + half_l) / 2.0), Vector3(WIDTH, BELT - 0.34, half_l - CABIN_FRONT), PAINT)
	_box("BonnetTop", Vector3(0.0, BELT - 0.05, (CABIN_FRONT + half_l - 0.1) / 2.0), Vector3(WIDTH - 0.06, 0.04, half_l - CABIN_FRONT - 0.1), PAINT)
	_box("Boot", Vector3(0.0, (0.3 + BELT + 0.05) / 2.0, (CABIN_BACK - half_l) / 2.0), Vector3(WIDTH, BELT - 0.25, half_l + CABIN_BACK), PAINT)
	# Bumpers, grille, lights and number plates.
	_box("FrontBumper", Vector3(0.0, 0.38, half_l + 0.02), Vector3(WIDTH + 0.02, 0.2, 0.12), "charcoal")
	_box("RearBumper", Vector3(0.0, 0.4, -half_l - 0.02), Vector3(WIDTH + 0.02, 0.22, 0.12), "charcoal")
	_box("Grille", Vector3(0.0, 0.62, half_l + 0.005), Vector3(0.8, 0.16, 0.02), "charcoal")
	for side: float in [-1.0, 1.0]:
		_box("Headlight", Vector3(side * 0.62, 0.72, half_l + 0.006), Vector3(0.36, 0.11, 0.02), "headlight")
		_box("TailLight", Vector3(side * 0.66, 0.82, -half_l - 0.006), Vector3(0.3, 0.1, 0.02), "tail_light")
	_box("FrontPlate", Vector3(0.0, 0.42, half_l + 0.085), Vector3(0.52, 0.11, 0.01), "car_white")
	_box("RearPlate", Vector3(0.0, 0.62, -half_l - 0.006), Vector3(0.52, 0.11, 0.01), "car_white")
	_box("PlateBand", Vector3(-0.23, 0.42, half_l + 0.091), Vector3(0.05, 0.11, 0.004), "car_blue")
	# Side skins: right side whole, left side split around the driver's door.
	var door_back: float = -0.25
	_box("SideRight", Vector3(-half_w + 0.02, (SILL + BELT) / 2.0, (CABIN_BACK + CABIN_FRONT) / 2.0), Vector3(0.04, BELT - SILL + 0.06, CABIN_FRONT - CABIN_BACK), PAINT)
	_box("SideLeftRear", Vector3(half_w - 0.02, (SILL + BELT) / 2.0, (CABIN_BACK + door_back) / 2.0), Vector3(0.04, BELT - SILL + 0.06, door_back - CABIN_BACK), PAINT)
	_box("SeamRight", Vector3(-half_w - 0.001, 0.68, door_back), Vector3(0.005, 0.55, 0.008), "charcoal")
	_box("DoorHandleRight", Vector3(-half_w - 0.01, 0.82, door_back - 0.25), Vector3(0.02, 0.025, 0.14), "chrome")
	# Pillars, roof and glass.
	for side: float in [-1.0, 1.0]:
		var x: float = side * (half_w - 0.08)
		_tilted("APillar", Vector3(x, BELT, CABIN_FRONT + 0.35), Vector3(x, ROOF, CABIN_FRONT - 0.15), 0.06, PAINT)
		_box("BPillar", Vector3(x, (BELT + ROOF) / 2.0, door_back - 0.02), Vector3(0.06, ROOF - BELT, 0.08), "charcoal")
		_tilted("CPillar", Vector3(x, ROOF, CABIN_BACK + 0.15), Vector3(x, BELT + 0.05, CABIN_BACK - 0.25), 0.07, PAINT)
		_box("SideGlassRear", Vector3(side * (half_w - 0.09), (BELT + ROOF) / 2.0, (CABIN_BACK + 0.15 + door_back) / 2.0), Vector3(0.01, ROOF - BELT - 0.06, door_back - CABIN_BACK - 0.2), "car_glass")
		_box("Mirror", Vector3(side * (half_w + 0.09), BELT + 0.08, CABIN_FRONT + 0.2), Vector3(0.16, 0.1, 0.06), PAINT)
	_box("SideGlassFrontRight", Vector3(-(half_w - 0.09), (BELT + ROOF) / 2.0, (door_back + CABIN_FRONT) / 2.0), Vector3(0.01, ROOF - BELT - 0.06, CABIN_FRONT - door_back - 0.1), "car_glass")
	_box("Roof", Vector3(0.0, ROOF, (CABIN_BACK + 0.15 + CABIN_FRONT - 0.15) / 2.0), Vector3(WIDTH - 0.12, 0.05, CABIN_FRONT - CABIN_BACK - 0.3), PAINT)
	_box("Headliner", Vector3(0.0, ROOF - 0.03, (CABIN_BACK + CABIN_FRONT) / 2.0), Vector3(WIDTH - 0.2, 0.01, CABIN_FRONT - CABIN_BACK - 0.35), "linen")
	_tilted("Windscreen", Vector3(0.0, BELT, CABIN_FRONT + 0.35), Vector3(0.0, ROOF, CABIN_FRONT - 0.15), WIDTH - 0.2, "car_glass", true)
	_tilted("RearScreen", Vector3(0.0, ROOF, CABIN_BACK + 0.15), Vector3(0.0, BELT + 0.05, CABIN_BACK - 0.25), WIDTH - 0.22, "car_glass", true)
	# Wheels with rims.
	for wheel_z: float in [-1.35, 1.35]:
		for side: float in [-1.0, 1.0]:
			var center: Vector3 = Vector3(side * (half_w - 0.06), 0.33, wheel_z)
			_wheel_disc("Tyre", center, 0.33, 0.22, "tyre")
			_wheel_disc("Rim", center + Vector3(side * 0.01, 0.0, 0.0), 0.2, 0.22, "chrome")
			_box("Arch", center + Vector3(side * 0.02, 0.36, 0.0), Vector3(0.06, 0.05, 0.78), "charcoal")
	_interior()
	_driver_door(door_back)


func _interior() -> void:
	# Front seats (driver on the left, +X), rear bench, dashboard, wheel.
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.4
		_box("SeatCushion", Vector3(x, 0.5, 0.15), Vector3(0.5, 0.12, 0.52), "seat_leather")
		var back: MeshInstance3D = _box("SeatBack", Vector3(x, 0.82, -0.14), Vector3(0.5, 0.6, 0.12), "seat_leather")
		back.rotation.x = 0.18
		_box("Headrest", Vector3(x, 1.2, -0.2), Vector3(0.28, 0.17, 0.1), "seat_leather")
	_box("RearCushion", Vector3(0.0, 0.5, -0.95), Vector3(1.45, 0.12, 0.5), "seat_leather")
	var rear_back: MeshInstance3D = _box("RearBack", Vector3(0.0, 0.82, -1.22), Vector3(1.45, 0.58, 0.12), "seat_leather")
	rear_back.rotation.x = 0.2
	_box("CentreConsole", Vector3(0.0, 0.52, 0.35), Vector3(0.22, 0.26, 0.7), "charcoal")
	_box("GearLever", Vector3(0.0, 0.7, 0.45), Vector3(0.04, 0.14, 0.04), "chrome")
	_box("Dashboard", Vector3(0.0, 0.9, CABIN_FRONT - 0.12), Vector3(WIDTH - 0.16, 0.24, 0.4), "charcoal")
	_box("DashTop", Vector3(0.0, 1.03, CABIN_FRONT - 0.05), Vector3(WIDTH - 0.18, 0.03, 0.38), "seat_leather")
	_box("Instruments", Vector3(0.4, 1.0, CABIN_FRONT - 0.33), Vector3(0.32, 0.1, 0.01), "screen_on")
	_box("CentreScreen", Vector3(0.0, 1.02, CABIN_FRONT - 0.32), Vector3(0.26, 0.15, 0.01), "screen_on")
	for vent_x: float in [-0.6, -0.12, 0.12, 0.6]:
		_box("Vent", Vector3(vent_x, 0.93, CABIN_FRONT - 0.325), Vector3(0.12, 0.04, 0.01), "metal_dark")
	var wheel: MeshInstance3D = MeshInstance3D.new()
	wheel.name = "SteeringWheel"
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = 0.15
	torus.outer_radius = 0.18
	wheel.mesh = torus
	wheel.material_override = HOUSE_MATERIALS.get_material("charcoal")
	wheel.position = Vector3(0.4, 0.98, CABIN_FRONT - 0.42)
	wheel.rotation.x = PI / 2.0 - 0.4
	add_child(wheel)
	_box("WheelHub", Vector3(0.4, 0.98, CABIN_FRONT - 0.41), Vector3(0.1, 0.1, 0.03), "metal_dark")
	_box("RearViewMirror", Vector3(0.0, ROOF - 0.12, CABIN_FRONT - 0.2), Vector3(0.24, 0.06, 0.02), "charcoal")
	for side: float in [-1.0, 1.0]:
		_box("DoorCardRight" if side < 0.0 else "DoorCardLeftRear", Vector3(side * (WIDTH / 2.0 - 0.05), 0.68, -0.8 if side > 0.0 else -0.2), Vector3(0.02, 0.4, 1.0 if side > 0.0 else 2.1), "seat_leather")
	_box("Carpet", Vector3(0.0, SILL + 0.035, -0.2), Vector3(WIDTH - 0.12, 0.01, 2.0), "rug_dark_pattern")


func _driver_door(door_back: float) -> void:
	var hinge: Node3D = Node3D.new()
	hinge.name = "DriverDoorHinge"
	hinge.position = Vector3(WIDTH / 2.0 - 0.02, 0.0, CABIN_FRONT + 0.05)
	add_child(hinge)
	var door: CarDoor = CarDoor.new()
	door.name = "DriverDoor"
	hinge.add_child(door)
	door.build(CABIN_FRONT + 0.05 - door_back, SILL, BELT, ROOF)


func _box(part_name: String, center: Vector3, size: Vector3, material_name: String) -> MeshInstance3D:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	add_child(mesh_node)
	return mesh_node


## A bar (or a sheet when wide) from one point to another in a Y/Z plane.
func _tilted(part_name: String, from: Vector3, to: Vector3, width: float, material_name: String, sheet: bool = false) -> void:
	var delta: Vector3 = to - from
	var length: float = Vector2(delta.y, delta.z).length()
	var node: MeshInstance3D = _box(part_name, (from + to) / 2.0, Vector3(width, 0.012 if sheet else 0.06, length), material_name)
	node.rotation.x = -atan2(delta.y, delta.z)


func _wheel_disc(part_name: String, center: Vector3, radius: float, width: float, material_name: String) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = width
	mesh.radial_segments = 20
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.rotation.z = PI / 2.0
	mesh_node.position = center
	add_child(mesh_node)
