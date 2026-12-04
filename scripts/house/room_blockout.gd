extends Node3D

enum RoomKind { LIVING_ROOM, BEDROOM, LIBRARY, BALCONY }

@export var room_kind: RoomKind = RoomKind.LIVING_ROOM
@export var generate_architecture: bool = true
@export var generate_furnishings: bool = true

const WALL_HEIGHT: float = 3.0
const WALL_THICKNESS: float = 0.2
const CEILING_HEIGHT: float = 3.0
const DOOR_WIDTH: float = 2.2
const DOOR_HEIGHT: float = 2.4
const WINDOW_WIDTH: float = 2.0
const WINDOW_BOTTOM: float = 0.9
const WINDOW_TOP: float = 2.25
const BALCONY_RAIL_HEIGHT: float = 1.4
const PLANK_WIDTH: float = 0.36
const PLANK_LENGTH: float = 1.8

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const ROOM_FURNISHINGS_SCRIPT = preload("res://scripts/house/room_furnishings.gd")


func _ready() -> void:
	if generate_architecture:
		var dimensions: Vector2 = _room_dimensions()
		var wall_material: StandardMaterial3D = HOUSE_MATERIALS.get_material(_wall_material_name())
		var floor_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_floor")
		var trim_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_trim")

		_add_box(
			"Floor",
			Vector3(0.0, -0.11, 0.0),
			Vector3(dimensions.x, 0.22, dimensions.y),
			floor_material
		)
		_add_floor_planks(dimensions)

		if room_kind == RoomKind.BALCONY:
			_build_balcony_edge(
				"WestBalconyRail", "x", -dimensions.x / 2.0, dimensions.y, trim_material
			)
			_build_balcony_edge(
				"EastBalconyRail", "x", dimensions.x / 2.0, dimensions.y, trim_material
			)
		else:
			_build_wall(
				"WestWall",
				"x",
				-dimensions.x / 2.0,
				dimensions.y,
				_wall_openings("west"),
				wall_material,
				trim_material
			)
			_build_wall(
				"EastWall",
				"x",
				dimensions.x / 2.0,
				dimensions.y,
				_wall_openings("east"),
				wall_material,
				trim_material
			)
		_build_wall(
			"NorthWall",
			"z",
			-dimensions.y / 2.0,
			dimensions.x,
			_wall_openings("north"),
			wall_material,
			trim_material
		)
		if room_kind == RoomKind.BALCONY:
			_build_balcony_edge(
				"SouthBalconyRail", "z", dimensions.y / 2.0, dimensions.x, trim_material
			)
		else:
			_build_wall(
				"SouthWall",
				"z",
				dimensions.y / 2.0,
				dimensions.x,
				_wall_openings("south"),
				wall_material,
				trim_material
			)
			_add_ceiling(dimensions)
			_add_corner_trim(dimensions, trim_material)
			_add_warm_room_light()
	if generate_furnishings:
		_add_room_furnishings()


func _room_dimensions() -> Vector2:
	match room_kind:
		RoomKind.LIVING_ROOM:
			return Vector2(8.0, 8.0)
		RoomKind.BEDROOM:
			return Vector2(6.0, 8.0)
		RoomKind.LIBRARY:
			return Vector2(8.0, 6.0)
		RoomKind.BALCONY:
			return Vector2(8.0, 4.0)
	return Vector2(8.0, 8.0)


func _wall_material_name() -> String:
	match room_kind:
		RoomKind.LIVING_ROOM:
			return "wall_living"
		RoomKind.BEDROOM:
			return "wall_bedroom"
		RoomKind.LIBRARY:
			return "wall_library"
		RoomKind.BALCONY:
			return "wall_balcony"
	return "wall_living"


func _wall_openings(side: String) -> Array[Dictionary]:
	var openings: Array[Dictionary] = []
	match room_kind:
		RoomKind.LIVING_ROOM:
			if side == "east" or side == "south":
				openings.append(_make_opening(0.0, DOOR_WIDTH, 0.0, DOOR_HEIGHT, true))
			elif side == "west":
				openings.append(_make_opening(0.0, WINDOW_WIDTH, WINDOW_BOTTOM, WINDOW_TOP, false))
		RoomKind.BEDROOM:
			if side == "west":
				openings.append(_make_opening(0.0, DOOR_WIDTH, 0.0, DOOR_HEIGHT, true))
			elif side == "east":
				openings.append(_make_opening(0.0, WINDOW_WIDTH, WINDOW_BOTTOM, WINDOW_TOP, false))
		RoomKind.LIBRARY:
			if side == "north" or side == "south":
				openings.append(_make_opening(0.0, DOOR_WIDTH, 0.0, DOOR_HEIGHT, true))
			elif side == "west":
				openings.append(_make_opening(0.0, WINDOW_WIDTH, WINDOW_BOTTOM, WINDOW_TOP, false))
		RoomKind.BALCONY:
			if side == "north":
				openings.append(_make_opening(0.0, DOOR_WIDTH, 0.0, DOOR_HEIGHT, true))
	return openings


func _make_opening(
	center: float,
	width: float,
	bottom: float,
	top: float,
	is_door: bool
) -> Dictionary:
	return {
		"center": center,
		"width": width,
		"bottom": bottom,
		"top": top,
		"is_door": is_door,
	}


func _build_wall(
	wall_name: String,
	axis: String,
	edge: float,
	length: float,
	openings: Array[Dictionary],
	wall_material: StandardMaterial3D,
	trim_material: StandardMaterial3D
) -> void:
	var inward: float = -1.0 if edge > 0.0 else 1.0
	var wall_edge: float = edge + inward * 0.004
	var wall_start: float = -length / 2.0 - WALL_THICKNESS / 2.0
	var wall_end: float = length / 2.0 + WALL_THICKNESS / 2.0
	var cursor: float = wall_start
	var surface_segment_index: int = 0

	for opening_index: int in range(openings.size()):
		var opening: Dictionary = openings[opening_index]
		var opening_start: float = float(opening["center"]) - float(opening["width"]) / 2.0
		var opening_end: float = float(opening["center"]) + float(opening["width"]) / 2.0
		var opening_surface_prefix: String = (
			_photo_surface_id(wall_name, surface_segment_index) + ".opening"
		)
		_add_wall_panel(
			wall_name + "Segment",
			axis,
			wall_edge,
			cursor,
			opening_start,
			0.0,
			WALL_HEIGHT,
			wall_material,
			_photo_surface_id(wall_name, surface_segment_index)
		)
		surface_segment_index += 1
		_add_wall_panel(
			wall_name + "OpeningSill",
			axis,
			wall_edge,
			opening_start,
			opening_end,
			0.0,
			float(opening["bottom"]),
			wall_material,
			opening_surface_prefix + ".sill"
		)
		_add_wall_panel(
			wall_name + "OpeningHeader",
			axis,
			wall_edge,
			opening_start,
			opening_end,
			float(opening["top"]),
			WALL_HEIGHT,
			wall_material,
			opening_surface_prefix + ".header"
		)
		if bool(opening["is_door"]):
			_add_door_frame(axis, edge, float(opening["center"]), float(opening["width"]), trim_material)
		else:
			_add_window(axis, edge, inward, float(opening["center"]), float(opening["width"]), trim_material)
		cursor = opening_end

	_add_wall_panel(
		wall_name + "Segment",
		axis,
		wall_edge,
		cursor,
		wall_end,
		0.0,
		WALL_HEIGHT,
		wall_material,
		_photo_surface_id(wall_name, surface_segment_index)
	)
	_add_baseboard(axis, edge, length, openings, inward, trim_material)


func _add_wall_panel(
	panel_name: String,
	axis: String,
	edge: float,
	start: float,
	end: float,
	bottom: float,
	top: float,
	material: StandardMaterial3D,
	photo_surface_id: String = ""
) -> void:
	var segment_length: float = end - start
	var panel_height: float = top - bottom
	if segment_length <= 0.01 or panel_height <= 0.01:
		return

	var size: Vector3
	var position: Vector3
	if axis == "x":
		size = Vector3(WALL_THICKNESS, panel_height, segment_length)
		position = Vector3(edge, bottom + panel_height / 2.0, (start + end) / 2.0)
	else:
		size = Vector3(segment_length, panel_height, WALL_THICKNESS)
		position = Vector3((start + end) / 2.0, bottom + panel_height / 2.0, edge)
	var wall_panel: StaticBody3D = _add_box(panel_name, position, size, material)
	wall_panel.add_to_group("photo_wall_geometry")
	if photo_surface_id != "":
		_add_photo_placement_surface(
			photo_surface_id, axis, edge, start, end, bottom, top
		)


func _photo_surface_id(wall_name: String, segment_index: int) -> String:
	var room_prefix: String
	match room_kind:
		RoomKind.LIVING_ROOM:
			room_prefix = "living_room"
		RoomKind.BEDROOM:
			room_prefix = "bedroom"
		RoomKind.LIBRARY:
			room_prefix = "library"
		RoomKind.BALCONY:
			room_prefix = "balcony"
	return "%s.%s.%d" % [room_prefix, wall_name.to_snake_case(), segment_index]


func _add_photo_placement_surface(
	surface_id: String,
	axis: String,
	edge: float,
	start: float,
	end: float,
	bottom: float,
	top: float
) -> void:
	var inward: float = -1.0 if edge > 0.0 else 1.0
	var surface: PhotoPlacementSurface = PhotoPlacementSurface.new()
	surface.name = "PhotoSurface_%s" % surface_id.replace(".", "_")
	surface.surface_id = surface_id
	surface.usable_size = Vector2(end - start, top - bottom)
	if axis == "x":
		surface.position = Vector3(
			edge + inward * (WALL_THICKNESS / 2.0 + 0.012),
			bottom + (top - bottom) / 2.0,
			(start + end) / 2.0
		)
		surface.rotation.y = -PI / 2.0 if inward < 0.0 else PI / 2.0
	else:
		surface.position = Vector3(
			(start + end) / 2.0,
			bottom + (top - bottom) / 2.0,
			edge + inward * (WALL_THICKNESS / 2.0 + 0.012)
		)
		surface.rotation.y = PI if inward < 0.0 else 0.0

	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(surface.usable_size.x, surface.usable_size.y, 0.04)
	collision.shape = shape
	surface.add_child(collision)
	add_child(surface)



func _add_door_frame(
	axis: String,
	edge: float,
	center: float,
	width: float,
	material: StandardMaterial3D
) -> void:
	var inward: float = -1.0 if edge > 0.0 else 1.0
	var frame_edge: float = edge + inward * 0.065
	var post_width: float = 0.12
	for side: int in range(2):
		var direction: float = -1.0 if side == 0 else 1.0
		_add_trim_box(
			"DoorJamb",
			axis,
			frame_edge,
			center + direction * (width / 2.0 - post_width / 2.0),
			DOOR_HEIGHT / 2.0,
			post_width,
			DOOR_HEIGHT,
			material
		)
	_add_trim_box(
		"DoorLintel",
		axis,
		frame_edge,
		center,
		DOOR_HEIGHT + post_width / 2.0,
		width + post_width,
		post_width,
		material
	)


func _add_window(
	axis: String,
	edge: float,
	inward: float,
	center: float,
	width: float,
	trim_material: StandardMaterial3D
) -> void:
	var glass_edge: float = edge + inward * (WALL_THICKNESS / 2.0 - 0.035)
	var pane_height: float = WINDOW_TOP - WINDOW_BOTTOM
	var pane_position: Vector3
	var pane_size: Vector3
	if axis == "x":
		pane_position = Vector3(glass_edge, (WINDOW_TOP + WINDOW_BOTTOM) / 2.0, center)
		pane_size = Vector3(0.04, pane_height, width - 0.18)
	else:
		pane_position = Vector3(center, (WINDOW_TOP + WINDOW_BOTTOM) / 2.0, glass_edge)
		pane_size = Vector3(width - 0.18, pane_height, 0.04)
	_add_box("WindowGlass", pane_position, pane_size, HOUSE_MATERIALS.get_material("glass"))

	var frame_edge: float = edge + inward * 0.065
	var post_width: float = 0.1
	for side: int in range(2):
		var direction: float = -1.0 if side == 0 else 1.0
		_add_trim_box(
			"WindowJamb",
			axis,
			frame_edge,
			center + direction * (width / 2.0 - post_width / 2.0),
			(WINDOW_TOP + WINDOW_BOTTOM) / 2.0,
			post_width,
			pane_height + post_width,
			trim_material
		)
	_add_trim_box(
		"WindowSill",
		axis,
		frame_edge,
		center,
		WINDOW_BOTTOM,
		width + post_width,
		post_width,
		trim_material
	)
	_add_trim_box(
		"WindowHeader",
		axis,
		frame_edge,
		center,
		WINDOW_TOP,
		width + post_width,
		post_width,
		trim_material
	)
	_add_trim_box(
		"WindowMullion",
		axis,
		frame_edge,
		center,
		(WINDOW_TOP + WINDOW_BOTTOM) / 2.0,
		width - 0.18,
		0.045,
		trim_material
	)


func _add_trim_box(
	trim_name: String,
	axis: String,
	edge: float,
	center: float,
	y: float,
	along_size: float,
	height: float,
	material: StandardMaterial3D
) -> void:
	var size: Vector3
	var position: Vector3
	if axis == "x":
		size = Vector3(0.09, height, along_size)
		position = Vector3(edge, y, center)
	else:
		size = Vector3(along_size, height, 0.09)
		position = Vector3(center, y, edge)
	_add_visual_box(trim_name, position, size, material)


func _add_baseboard(
	axis: String,
	edge: float,
	length: float,
	openings: Array[Dictionary],
	inward: float,
	material: StandardMaterial3D
) -> void:
	var start: float = -length / 2.0
	for opening: Dictionary in openings:
		if not bool(opening["is_door"]):
			continue
		var opening_start: float = float(opening["center"]) - float(opening["width"]) / 2.0
		var opening_end: float = float(opening["center"]) + float(opening["width"]) / 2.0
		_add_baseboard_segment(axis, edge, inward, start, opening_start, material)
		start = opening_end
	_add_baseboard_segment(axis, edge, inward, start, length / 2.0, material)


func _add_baseboard_segment(
	axis: String,
	edge: float,
	inward: float,
	start: float,
	end: float,
	material: StandardMaterial3D
) -> void:
	if end - start <= 0.01:
		return
	var center: float = (start + end) / 2.0
	var segment_length: float = end - start + WALL_THICKNESS
	var size: Vector3
	var position: Vector3
	if axis == "x":
		size = Vector3(0.09, 0.16, segment_length)
		position = Vector3(edge + inward * 0.11, 0.08, center)
	else:
		size = Vector3(segment_length, 0.16, 0.09)
		position = Vector3(center, 0.08, edge + inward * 0.11)
	_add_visual_box("Baseboard", position, size, material)


func _add_ceiling(dimensions: Vector2) -> void:
	_add_box(
		"Ceiling",
		Vector3(0.0, CEILING_HEIGHT + 0.08, 0.0),
		Vector3(dimensions.x, 0.16, dimensions.y),
		HOUSE_MATERIALS.get_material("ceiling")
	)
	var trim: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_trim")
	var beam_width: float = 0.14
	for side: int in range(2):
		var direction: float = -1.0 if side == 0 else 1.0
		_add_visual_box(
			"CeilingBeam",
			Vector3(direction * (dimensions.x / 2.0 - beam_width / 2.0), CEILING_HEIGHT - 0.04, 0.0),
			Vector3(beam_width, 0.12, dimensions.y - beam_width),
			trim
		)
		_add_visual_box(
			"CeilingBeam",
			Vector3(0.0, CEILING_HEIGHT - 0.04, direction * (dimensions.y / 2.0 - beam_width / 2.0)),
			Vector3(dimensions.x, 0.12, beam_width),
			trim
		)


func _add_corner_trim(dimensions: Vector2, material: StandardMaterial3D) -> void:
	for x_sign: float in [-1.0, 1.0]:
		for z_sign: float in [-1.0, 1.0]:
			_add_visual_box(
				"CornerTrim",
				Vector3(
					x_sign * (dimensions.x / 2.0 - WALL_THICKNESS / 2.0),
					WALL_HEIGHT / 2.0,
					z_sign * (dimensions.y / 2.0 - WALL_THICKNESS / 2.0)
				),
				Vector3(0.12, WALL_HEIGHT, 0.12),
				material
			)


func _add_warm_room_light() -> void:
	_add_visual_box(
		"CeilingLamp",
		Vector3(0.0, CEILING_HEIGHT - 0.12, 0.0),
		Vector3(0.78, 0.12, 0.52),
		HOUSE_MATERIALS.get_material("lamp")
	)
	var light: OmniLight3D = OmniLight3D.new()
	light.name = "WarmCeilingLight"
	light.position = Vector3(0.0, CEILING_HEIGHT - 0.25, 0.0)
	light.light_color = Color(1.0, 0.84, 0.67)
	light.light_energy = 0.85
	light.omni_range = 8.0
	light.shadow_enabled = true
	add_child(light)


func _build_balcony_edge(
	edge_name: String,
	axis: String,
	edge: float,
	length: float,
	material: StandardMaterial3D
) -> void:
	var inward: float = -1.0 if edge > 0.0 else 1.0
	var center_edge: float = edge + inward * WALL_THICKNESS / 2.0
	var barrier_position: Vector3
	var barrier_size: Vector3
	if axis == "x":
		barrier_position = Vector3(center_edge, BALCONY_RAIL_HEIGHT / 2.0, 0.0)
		barrier_size = Vector3(WALL_THICKNESS, BALCONY_RAIL_HEIGHT, length)
	else:
		barrier_position = Vector3(0.0, BALCONY_RAIL_HEIGHT / 2.0, center_edge)
		barrier_size = Vector3(length, BALCONY_RAIL_HEIGHT, WALL_THICKNESS)
	_add_collision_only(edge_name + "SafetyBarrier", barrier_position, barrier_size)

	var rail_edge: float = edge + inward * 0.04
	_add_trim_box(edge_name + "Curb", axis, rail_edge, 0.0, 0.1, length, 0.2, material)
	_add_trim_box(edge_name + "LowerRail", axis, rail_edge, 0.0, 0.42, length, 0.09, material)
	_add_trim_box(edge_name + "TopRail", axis, rail_edge, 0.0, 1.0, length + 0.12, 0.14, material)
	var post_count: int = int(ceil(length / 1.4)) + 1
	for post_index: int in range(post_count):
		var along: float = -length / 2.0 + float(post_index) * length / float(post_count - 1)
		_add_trim_box(edge_name + "Post", axis, rail_edge, along, 0.56, 0.12, 1.12, material)


func _add_floor_planks(dimensions: Vector2) -> void:
	var plank_rows: int = maxi(1, int(round(dimensions.y / PLANK_WIDTH)))
	var row_depth: float = dimensions.y / float(plank_rows)
	var row_index: int = 0
	while row_index < plank_rows:
		var z: float = -dimensions.y / 2.0 + (float(row_index) + 0.5) * row_depth
		var plank_start: float = -dimensions.x / 2.0
		if row_index % 2 == 1:
			plank_start -= PLANK_LENGTH / 2.0
		while plank_start < dimensions.x / 2.0:
			var visible_start: float = maxf(plank_start, -dimensions.x / 2.0)
			var visible_end: float = minf(plank_start + PLANK_LENGTH, dimensions.x / 2.0)
			var segment_length: float = visible_end - visible_start
			if segment_length > 0.08:
				var plank_material: StandardMaterial3D = HOUSE_MATERIALS.get_material(
					"wood_plank_light" if (row_index + int(floor(plank_start / PLANK_LENGTH))) % 2 == 0
					else "wood_plank_dark"
				)
				_add_visual_box(
					"FloorPlank",
					Vector3((visible_start + visible_end) / 2.0, 0.012, z),
					Vector3(segment_length - 0.025, 0.024, row_depth - 0.025),
					plank_material
				)
			plank_start += PLANK_LENGTH
		row_index += 1


func _add_box(
	box_name: String,
	position: Vector3,
	size: Vector3,
	material: StandardMaterial3D
) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = box_name
	body.position = position
	add_child(body)

	var mesh_instance: MeshInstance3D = _make_box_mesh(size, material)
	body.add_child(mesh_instance)

	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var box_shape: BoxShape3D = BoxShape3D.new()
	box_shape.size = size
	collision.shape = box_shape
	body.add_child(collision)
	return body


func _add_visual_box(
	box_name: String,
	position: Vector3,
	size: Vector3,
	material: StandardMaterial3D
) -> void:
	var mesh_instance: MeshInstance3D = _make_box_mesh(size, material)
	mesh_instance.name = box_name
	mesh_instance.position = position
	add_child(mesh_instance)


func _make_box_mesh(size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = "MeshInstance3D"
	var box_mesh: BoxMesh = BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	return mesh_instance


func _add_collision_only(
	body_name: String,
	position: Vector3,
	size: Vector3
) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	body.position = position
	add_child(body)
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var box_shape: BoxShape3D = BoxShape3D.new()
	box_shape.size = size
	collision.shape = box_shape
	body.add_child(collision)


func _add_room_furnishings() -> void:
	var furnishings: Node3D = Node3D.new()
	furnishings.name = "Furnishings"
	furnishings.set_script(ROOM_FURNISHINGS_SCRIPT)
	furnishings.set("room_kind", room_kind)
	add_child(furnishings)
