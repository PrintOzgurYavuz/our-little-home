extends Node3D

enum RoomKind { LIVING_ROOM, BEDROOM, LIBRARY, BALCONY }

@export var room_kind: RoomKind = RoomKind.LIVING_ROOM

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const BOOK_MATERIALS: Array[String] = ["book_rust", "book_sage", "book_blue", "book_cream"]


func _ready() -> void:
	match room_kind:
		RoomKind.LIVING_ROOM:
			_build_living_room()
		RoomKind.BEDROOM:
			_build_bedroom()
		RoomKind.LIBRARY:
			_build_library()
		RoomKind.BALCONY:
			_build_balcony()


func _build_living_room() -> void:
	var wood: StandardMaterial3D = _material("wood_trim")
	var sofa: StandardMaterial3D = _material("sofa")
	var shadow: StandardMaterial3D = _material("sofa_shadow")
	var linen: StandardMaterial3D = _material("linen")
	var rug: StandardMaterial3D = _material("rug")

	_add_visual_box("LivingRoomRug", Vector3(0.55, 0.045, -1.75), Vector3(3.2, 0.035, 2.6), rug)
	_add_visual_box("RugBorder", Vector3(0.55, 0.066, -1.75), Vector3(2.98, 0.012, 2.38), _material("rug_accent"))
	_add_visual_box("RugInset", Vector3(0.55, 0.074, -1.75), Vector3(2.78, 0.012, 2.18), rug)

	_add_solid_box("SofaBase", Vector3(-1.35, 0.40, -1.85), Vector3(1.15, 0.68, 2.95), shadow)
	_add_visual_box("SofaSeat", Vector3(-1.02, 0.77, -1.85), Vector3(0.9, 0.25, 2.55), sofa)
	_add_visual_box("SofaBack", Vector3(-1.83, 1.0, -1.85), Vector3(0.32, 1.05, 2.85), sofa)
	for side: int in range(2):
		var along: float = -1.85 + (-1.25 if side == 0 else 1.25)
		_add_visual_box("SofaArm", Vector3(-1.05, 0.79, along), Vector3(0.98, 0.72, 0.42), shadow)
		_add_visual_box("SeatCushion", Vector3(-0.88, 0.91, along), Vector3(0.72, 0.18, 1.05), sofa)
	_add_visual_box("SofaPillow", Vector3(-1.51, 1.15, -2.76), Vector3(0.18, 0.52, 0.55), _material("ochre"))
	_add_visual_box("SofaPillow", Vector3(-1.50, 1.16, -0.92), Vector3(0.18, 0.52, 0.55), _material("linen"))
	_add_box_legs("SofaLeg", Vector3(-1.35, 0.05, -1.85), Vector3(1.0, 0.1, 2.72), wood, 0.09)

	_add_solid_box("CoffeeTableTop", Vector3(0.48, 0.57, -1.78), Vector3(1.18, 0.14, 1.18), wood)
	_add_box_legs("CoffeeTableLeg", Vector3(0.48, 0.25, -1.78), Vector3(1.02, 0.50, 1.02), wood, 0.08)
	_add_visual_box("CoffeeTableBook", Vector3(0.40, 0.67, -1.74), Vector3(0.42, 0.06, 0.30), _material("book_sage"))
	_add_cylinder("CoffeeTableVase", Vector3(0.78, 0.78, -2.02), 0.12, 0.23, _material("ceramic"))

	_add_solid_box("TelevisionCabinet", Vector3(3.38, 0.38, -2.55), Vector3(0.66, 0.72, 2.25), wood)
	_add_visual_box("CabinetTop", Vector3(3.35, 0.78, -2.55), Vector3(0.78, 0.09, 2.42), _material("wood_plank_light"))
	for panel_index: int in range(3):
		var panel_z: float = -3.20 + float(panel_index) * 0.65
		_add_visual_box("CabinetDoor", Vector3(3.035, 0.39, panel_z), Vector3(0.025, 0.48, 0.58), _material("wood_plank_dark"))
		_add_visual_box("CabinetPull", Vector3(3.01, 0.40, panel_z + 0.2), Vector3(0.035, 0.045, 0.045), _material("metal"))
	_add_solid_box("Television", Vector3(3.15, 1.55, -2.55), Vector3(0.14, 1.18, 1.95), _material("screen"))
	_add_visual_box("TelevisionScreen", Vector3(3.065, 1.55, -2.55), Vector3(0.025, 0.97, 1.74), _material("screen"))
	_add_visual_box("TelevisionStandFoot", Vector3(3.13, 0.91, -2.55), Vector3(0.42, 0.08, 0.48), _material("metal"))

	_add_bookshelf(Vector3(-3.48, 0.0, -2.65), Vector3(0.62, 2.35, 2.15), "LivingBookshelf")
	_add_floor_lamp(Vector3(-2.65, 0.0, 1.15))
	_add_plant(Vector3(2.85, 0.0, -3.30), 0.9)
	_add_wall_frame("z", -3.84, -0.2, 2.1, 0.8, 0.92, _material("frame"))


func _build_bedroom() -> void:
	var wood: StandardMaterial3D = _material("wood_trim")
	var linen: StandardMaterial3D = _material("linen")

	_add_visual_box("BedroomRug", Vector3(0.82, 0.044, 0.80), Vector3(3.65, 0.035, 3.35), _material("rug"))
	_add_visual_box("BedroomRugBorder", Vector3(0.82, 0.065, 0.80), Vector3(3.4, 0.012, 3.1), _material("rug_accent"))
	_add_visual_box("BedroomRugInset", Vector3(0.82, 0.073, 0.80), Vector3(3.16, 0.012, 2.86), _material("rug"))

	_add_solid_box("BedBase", Vector3(0.9, 0.34, 0.76), Vector3(2.7, 0.58, 2.85), _material("wood_plank_dark"))
	_add_visual_box("Mattress", Vector3(0.9, 0.72, 0.76), Vector3(2.6, 0.28, 2.75), linen)
	_add_visual_box("BedBlanket", Vector3(0.9, 0.89, 1.15), Vector3(2.56, 0.09, 1.82), _material("linen_shadow"))
	_add_visual_box("BlanketFold", Vector3(0.9, 0.95, 0.25), Vector3(2.58, 0.12, 0.34), _material("ochre"))
	for side: int in range(2):
		var pillow_x: float = 0.19 if side == 0 else 1.61
		_add_visual_box("BedPillow", Vector3(pillow_x, 0.94, -0.19), Vector3(0.96, 0.16, 0.52), _material("linen"))
	_add_visual_box("BedHeadboard", Vector3(0.9, 1.10, -0.72), Vector3(2.82, 1.45, 0.16), wood)
	_add_visual_box("HeadboardInset", Vector3(0.9, 1.18, -0.625), Vector3(2.3, 0.72, 0.035), _material("wood_plank_light"))
	_add_bedside_table(Vector3(-0.78, 0.0, -0.20))
	_add_bedside_table(Vector3(2.58, 0.0, -0.20))

	_add_solid_box("BedroomDresser", Vector3(0.55, 0.56, -3.39), Vector3(2.55, 1.02, 0.74), wood)
	_add_visual_box("DresserTop", Vector3(0.55, 1.10, -3.39), Vector3(2.72, 0.12, 0.86), _material("wood_plank_light"))
	for drawer: int in range(3):
		var drawer_x: float = -0.25 + float(drawer) * 0.8
		_add_visual_box("DresserDrawer", Vector3(drawer_x, 0.58, -2.995), Vector3(0.68, 0.23, 0.035), _material("wood_plank_dark"))
		_add_visual_box("DresserPull", Vector3(drawer_x, 0.59, -2.965), Vector3(0.11, 0.035, 0.025), _material("metal"))
	_add_plant(Vector3(-0.30, 1.17, -3.37), 0.65)

	_add_wall_frame("z", -3.84, -0.58, 2.1, 0.72, 0.88, _material("frame"))
	_add_wall_frame("z", -3.84, 0.92, 2.1, 0.72, 0.88, _material("frame"))
	_add_plant(Vector3(2.25, 0.0, 2.85), 0.38)


func _build_library() -> void:
	var wood: StandardMaterial3D = _material("wood_trim")

	_add_bookshelf(Vector3(-3.48, 0.0, -2.15), Vector3(0.62, 2.45, 1.55), "MemoryBookshelfNorth")
	_add_bookshelf(Vector3(-3.48, 0.0, 2.15), Vector3(0.62, 2.45, 1.55), "MemoryBookshelfSouth")
	_add_bookshelf(Vector3(3.48, 0.0, -2.15), Vector3(0.62, 2.45, 1.55), "MemoryBookshelfEastNorth")
	_add_bookshelf(Vector3(3.48, 0.0, 2.15), Vector3(0.62, 2.45, 1.55), "MemoryBookshelfEastSouth")

	_add_solid_box("WritingDesk", Vector3(2.5, 0.82, 0.0), Vector3(1.2, 0.16, 1.95), wood)
	_add_box_legs("WritingDeskLeg", Vector3(2.5, 0.35, 0.0), Vector3(1.08, 0.70, 1.78), wood, 0.075)
	_add_visual_box("DeskWritingBook", Vector3(2.25, 0.92, -0.25), Vector3(0.55, 0.045, 0.39), _material("book_cream"))
	_add_visual_box("DeskWritingBookPage", Vector3(2.25, 0.947, -0.25), Vector3(0.47, 0.012, 0.34), _material("linen"))
	_add_desk_lamp(Vector3(2.75, 0.92, -0.62))
	_add_solid_box("ReadingChairSeat", Vector3(1.2, 0.48, 0.15), Vector3(0.92, 0.22, 0.92), _material("sage"))
	_add_visual_box("ReadingChairBack", Vector3(0.78, 1.04, 0.15), Vector3(0.18, 1.05, 0.92), _material("sage"))
	_add_visual_box("ReadingChairArm", Vector3(1.2, 0.76, -0.24), Vector3(0.92, 0.34, 0.16), _material("sofa"))
	_add_visual_box("ReadingChairArm", Vector3(1.2, 0.76, 0.54), Vector3(0.92, 0.34, 0.16), _material("sofa"))

	_add_solid_box("MemoryDisplayConsole", Vector3(2.5, 0.43, -1.93), Vector3(0.62, 0.82, 1.75), wood)
	_add_visual_box("MemoryDisplaySurface", Vector3(2.44, 0.88, -1.93), Vector3(0.84, 0.1, 1.88), _material("wood_plank_light"))
	_add_memory_box(Vector3(2.32, 1.12, -2.38))
	_add_visual_box("DisplayFrameBacking", Vector3(2.35, 1.16, -1.57), Vector3(0.10, 0.36, 0.32), _material("frame"))
	_add_visual_box("DisplayFrameInset", Vector3(2.29, 1.16, -1.57), Vector3(0.025, 0.25, 0.21), _material("linen"))
	_add_plant(Vector3(2.30, 0.94, -1.29), 0.52)
	_add_wall_frame("z", -2.84, -2.15, 2.05, 0.64, 0.78, _material("frame"))
	_add_wall_frame("z", -2.84, 2.15, 2.05, 0.64, 0.78, _material("frame"))


func _build_balcony() -> void:
	_add_outdoor_table(Vector3(2.45, 0.0, 0.55))
	_add_outdoor_chair(Vector3(1.30, 0.0, 0.55), true)
	_add_outdoor_chair(Vector3(3.22, 0.0, 0.55), false)
	_add_planter(Vector3(-2.85, 0.0, 1.30), 0.48)
	_add_planter(Vector3(2.75, 0.0, -1.35), 0.42)
	_add_planter(Vector3(-2.9, 0.0, -1.3), 0.35)
	_add_visual_box("BalconyLantern", Vector3(-1.75, 0.42, 1.30), Vector3(0.32, 0.72, 0.32), _material("wood_trim"))
	_add_visual_box("LanternGlass", Vector3(-1.75, 0.50, 1.30), Vector3(0.22, 0.38, 0.22), _material("lamp"))


func _add_bedside_table(center: Vector3) -> void:
	var wood: StandardMaterial3D = _material("wood_trim")
	_add_solid_box("BedsideTable", center + Vector3(0.0, 0.39, 0.0), Vector3(0.60, 0.68, 0.72), wood)
	_add_visual_box("BedsideTableTop", center + Vector3(0.0, 0.76, 0.0), Vector3(0.64, 0.09, 0.82), _material("wood_plank_light"))
	_add_visual_box("BedsideDrawer", center + Vector3(0.0, 0.46, 0.37), Vector3(0.48, 0.23, 0.025), _material("wood_plank_dark"))
	_add_visual_box("BedsideHandle", center + Vector3(0.0, 0.47, 0.40), Vector3(0.12, 0.035, 0.025), _material("metal"))
	_add_bedside_lamp(center + Vector3(0.0, 0.81, 0.0))


func _add_bedside_lamp(center: Vector3) -> void:
	_add_cylinder("BedsideLampBase", center + Vector3(0.0, 0.04, 0.0), 0.16, 0.08, _material("metal"))
	_add_cylinder("BedsideLampStem", center + Vector3(0.0, 0.24, 0.0), 0.035, 0.36, _material("metal"))
	_add_cone("BedsideLampShade", center + Vector3(0.0, 0.47, 0.0), 0.26, 0.32, _material("lamp"))


func _add_bookshelf(center: Vector3, size: Vector3, shelf_name: String) -> void:
	var wood: StandardMaterial3D = _material("wood_trim")
	_add_solid_box(shelf_name, center + Vector3(0.0, size.y / 2.0, 0.0), size, wood)
	var front_x: float = center.x + (0.32 if center.x < 0.0 else -0.32)
	var interior_depth: float = size.x * 0.74
	var top_y: float = size.y - 0.12
	for shelf_index: int in range(4):
		var shelf_y: float = 0.42 + float(shelf_index) * 0.52
		if shelf_y > top_y:
			break
		_add_visual_box(
			shelf_name + "Shelf",
			Vector3(front_x, shelf_y, center.z),
			Vector3(interior_depth, 0.07, size.z - 0.14),
			_material("wood_plank_light")
		)
		if shelf_index == 3:
			continue
		_add_book_row(front_x, shelf_y + 0.24, center.z, size.z - 0.24, interior_depth, shelf_index)


func _add_book_row(
	front_x: float,
	y: float,
	center_z: float,
	row_width: float,
	depth: float,
	row_index: int
) -> void:
	var book_count: int = maxi(4, int(floor(row_width / 0.20)))
	var gap: float = row_width / float(book_count)
	for book_index: int in range(book_count):
		if (book_index + row_index * 3) % 7 == 0:
			continue
		var height: float = 0.22 + float((book_index + row_index) % 4) * 0.055
		var book_name: String = BOOK_MATERIALS[(book_index + row_index) % BOOK_MATERIALS.size()]
		_add_visual_box(
			"Book",
			Vector3(front_x - depth * 0.18, y + height / 2.0, center_z - row_width / 2.0 + gap * (float(book_index) + 0.5)),
			Vector3(depth * 0.58, height, gap * 0.72),
			_material(book_name)
		)


func _add_memory_box(center: Vector3) -> void:
	var wood: StandardMaterial3D = _material("wood_plank_dark")
	_add_visual_box("DecorativeLetterBoxBase", center, Vector3(0.40, 0.18, 0.32), wood)
	_add_visual_box("DecorativeLetterBoxBody", center + Vector3(0.0, 0.14, 0.0), Vector3(0.34, 0.18, 0.26), _material("terracotta"))
	_add_visual_box("DecorativeLetterBoxLid", center + Vector3(0.0, 0.25, 0.0), Vector3(0.38, 0.045, 0.29), wood)
	_add_visual_box("DecorativeLetterBoxSlot", center + Vector3(0.0, 0.20, 0.135), Vector3(0.18, 0.025, 0.012), _material("metal"))


func _add_desk_lamp(center: Vector3) -> void:
	_add_cylinder("DeskLampFoot", center + Vector3(0.0, 0.035, 0.0), 0.17, 0.07, _material("metal"))
	_add_cylinder("DeskLampStem", center + Vector3(0.0, 0.24, 0.0), 0.035, 0.4, _material("metal"))
	_add_cone("DeskLampShade", center + Vector3(0.0, 0.48, 0.0), 0.23, 0.26, _material("lamp"))


func _add_floor_lamp(center: Vector3) -> void:
	_add_cylinder("FloorLampFoot", center + Vector3(0.0, 0.06, 0.0), 0.24, 0.12, _material("metal"))
	_add_cylinder("FloorLampStem", center + Vector3(0.0, 1.03, 0.0), 0.045, 1.82, _material("metal"))
	_add_cone("FloorLampShade", center + Vector3(0.0, 1.98, 0.0), 0.36, 0.48, _material("lamp"))


func _add_plant(center: Vector3, scale: float) -> void:
	var pot_height: float = 0.36 * scale
	_add_cylinder(
		"PlantPot",
		center + Vector3(0.0, pot_height / 2.0, 0.0),
		0.34 * scale,
		pot_height,
		_material("terracotta")
	)
	_add_cylinder(
		"PlantSoil",
		center + Vector3(0.0, pot_height * 0.94, 0.0),
		0.27 * scale,
		0.035 * scale,
		_material("wood_plank_dark")
	)
	var crown_y: float = pot_height + 0.46 * scale
	_add_sphere("PlantLeaf", center + Vector3(0.0, crown_y, 0.0), Vector3(0.37, 0.50, 0.36) * scale, _material("leaf"))
	for leaf_index: int in range(4):
		var angle: float = float(leaf_index) * PI / 2.0 + 0.4
		var offset: Vector3 = Vector3(cos(angle) * 0.25, crown_y - 0.05, sin(angle) * 0.25) * scale
		_add_sphere(
			"PlantLeaf",
			center + offset,
			Vector3(0.25, 0.39, 0.24) * scale,
			_material("leaf_light" if leaf_index % 2 == 0 else "leaf")
		)


func _add_planter(center: Vector3, scale: float) -> void:
	_add_visual_box(
		"BalconyPlanter",
		center + Vector3(0.0, 0.24 * scale, 0.0),
		Vector3(0.88, 0.48, 0.74) * scale,
		_material("terracotta")
	)
	_add_visual_box(
		"PlanterSoil",
		center + Vector3(0.0, 0.49 * scale, 0.0),
		Vector3(0.76, 0.06, 0.62) * scale,
		_material("wood_plank_dark")
	)
	for plant_index: int in range(3):
		var offset: float = float(plant_index - 1) * 0.24 * scale
		_add_sphere(
			"BalconyPlant",
			center + Vector3(offset, 0.78 * scale, 0.0),
			Vector3(0.34, 0.48, 0.32) * scale,
			_material("leaf" if plant_index % 2 == 0 else "leaf_light")
		)


func _add_outdoor_table(center: Vector3) -> void:
	var wood: StandardMaterial3D = _material("wood_plank_dark")
	_add_solid_box("BalconyTableTop", center + Vector3(0.0, 0.78, 0.0), Vector3(1.25, 0.12, 1.08), wood)
	_add_box_legs("BalconyTableLeg", center + Vector3(0.0, 0.34, 0.0), Vector3(1.08, 0.68, 0.9), wood, 0.075)
	_add_visual_box("OutdoorCup", center + Vector3(0.20, 0.94, -0.10), Vector3(0.16, 0.16, 0.16), _material("ceramic"))
	_add_plant(center + Vector3(-0.25, 0.84, 0.16), 0.20)


func _add_outdoor_chair(center: Vector3, face_left: bool) -> void:
	var wood: StandardMaterial3D = _material("wood_plank_light")
	var direction: float = -1.0 if face_left else 1.0
	_add_solid_box("BalconyChairSeat", center + Vector3(0.0, 0.48, 0.0), Vector3(0.78, 0.13, 0.76), wood)
	_add_visual_box(
		"BalconyChairBack",
		center + Vector3(0.0, 0.92, -direction * 0.32),
		Vector3(0.78, 0.82, 0.12),
		wood
	)
	_add_box_legs("BalconyChairLeg", center + Vector3(0.0, 0.20, 0.0), Vector3(0.66, 0.40, 0.62), wood, 0.065)
	_add_visual_box(
		"BalconyChairCushion",
		center + Vector3(0.0, 0.57, 0.0),
		Vector3(0.62, 0.07, 0.60),
		_material("linen")
	)


func _add_wall_frame(
	axis: String,
	edge: float,
	center: float,
	height: float,
	width: float,
	frame_height: float,
	material: StandardMaterial3D
) -> void:
	var backing_size: Vector3
	var backing_position: Vector3
	if axis == "x":
		backing_size = Vector3(0.06, frame_height, width)
		backing_position = Vector3(edge, height, center)
	else:
		backing_size = Vector3(width, frame_height, 0.06)
		backing_position = Vector3(center, height, edge)
	_add_visual_box("WallFrameBacking", backing_position, backing_size, material)
	if axis == "x":
		_add_visual_box("WallFramePicture", backing_position + Vector3(0.036, 0.0, 0.0), Vector3(0.018, frame_height - 0.14, width - 0.14), _material("linen"))
	else:
		_add_visual_box("WallFramePicture", backing_position + Vector3(0.0, 0.0, 0.036), Vector3(width - 0.14, frame_height - 0.14, 0.018), _material("linen"))


func _add_box_legs(
	leg_name: String,
	center: Vector3,
	size: Vector3,
	material: StandardMaterial3D,
	leg_width: float
) -> void:
	for x_sign: float in [-1.0, 1.0]:
		for z_sign: float in [-1.0, 1.0]:
			_add_visual_box(
				leg_name,
				center + Vector3(x_sign * (size.x / 2.0 - leg_width), 0.0, z_sign * (size.z / 2.0 - leg_width)),
				Vector3(leg_width, size.y, leg_width),
				material
			)


func _add_solid_box(
	box_name: String,
	center: Vector3,
	size: Vector3,
	material: StandardMaterial3D
) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = box_name
	body.position = center
	add_child(body)

	var mesh_instance: MeshInstance3D = _box_mesh(size, material)
	mesh_instance.name = "MeshInstance3D"
	body.add_child(mesh_instance)

	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return body


func _add_visual_box(
	box_name: String,
	center: Vector3,
	size: Vector3,
	material: StandardMaterial3D
) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = _box_mesh(size, material)
	mesh_instance.name = box_name
	mesh_instance.position = center
	add_child(mesh_instance)
	return mesh_instance


func _add_cylinder(
	mesh_name: String,
	center: Vector3,
	radius: float,
	height: float,
	material: StandardMaterial3D
) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = mesh_name
	var cylinder: CylinderMesh = CylinderMesh.new()
	cylinder.top_radius = radius * 0.86
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 8
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = material
	mesh_instance.position = center
	add_child(mesh_instance)
	return mesh_instance


func _add_cone(
	mesh_name: String,
	center: Vector3,
	radius: float,
	height: float,
	material: StandardMaterial3D
) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = mesh_name
	var cylinder: CylinderMesh = CylinderMesh.new()
	cylinder.top_radius = radius * 0.35
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 8
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = material
	mesh_instance.position = center
	add_child(mesh_instance)
	return mesh_instance


func _add_sphere(
	mesh_name: String,
	center: Vector3,
	size: Vector3,
	material: StandardMaterial3D
) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = mesh_name
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	sphere.radius = 1.0
	sphere.height = 2.0
	mesh_instance.mesh = sphere
	mesh_instance.material_override = material
	mesh_instance.position = center
	mesh_instance.scale = size / 2.0
	add_child(mesh_instance)
	return mesh_instance


func _box_mesh(size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	return mesh_instance


func _material(material_name: String) -> StandardMaterial3D:
	return HOUSE_MATERIALS.get_material(material_name)
