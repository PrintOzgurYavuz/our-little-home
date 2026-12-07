extends Node3D
class_name VillaGroundFloor

const VILLA_CHRISTMAS = preload("res://scripts/house/villa_christmas.gd")
const LAYOUT_PATH: String = "res://content/architecture/villa_layout.json"
const UP: Vector3 = Vector3.UP
const FLOOR_THICKNESS: float = 0.22
const CEILING_THICKNESS: float = 0.15
const GLASS_DOOR_FIXED_SHARE: float = 0.55
const HEADER_TOP_GAP: float = 0.01
const GALLERY_BOTTOM: float = 0.4
const GALLERY_TOP: float = 2.2
# Gallery surfaces sit slightly in front of the generic wall-segment surfaces
# (0.012 m), so the interaction ray picks the gallery where both exist.
const GALLERY_FACE_OFFSET: float = 0.016
# Gallery walls that also get warm string lights with paper lanterns.
const STRING_LIGHT_GALLERIES: Array[String] = ["G01_living_west", "U01_master_west", "U02_girl_west"]
const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const FURNITURE_BUILDER = preload("res://scripts/house/villa_furniture.gd")
const ARTWORK_BUILDER = preload("res://scripts/house/villa_artworks.gd")
const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")

var layout_data: Dictionary = {}


func _ready() -> void:
	if not _load_layout():
		return
	for floor_index: int in range(2):
		var floor_key: String = str(floor_index)
		var rooms_variant: Variant = layout_data["rooms"].get(floor_key)
		var walls_variant: Variant = layout_data["walls"].get(floor_key)
		if not rooms_variant is Array or not walls_variant is Array:
			push_error("Villa layout is missing floor %d rooms or walls." % floor_index)
			return
		var rooms: Array = rooms_variant
		var walls: Array = walls_variant
		for room_variant: Variant in rooms:
			if not room_variant is Dictionary or not _valid_room(room_variant):
				push_error("Villa floor %d contains an invalid room definition." % floor_index)
				return
		for wall_variant: Variant in walls:
			if not wall_variant is Dictionary or not _valid_wall(wall_variant):
				push_error("Villa floor %d contains an invalid wall definition." % floor_index)
				return
		var floor_y: float = float(floor_index) * float(layout_data["floor_height"])
		_build_room_floors(rooms, floor_index, floor_y)
		_build_walls(walls, floor_index, floor_y)
	_build_top_ceiling()
	_build_gallery_walls()
	_build_staircase()
	_build_balcony_railings()
	_build_stairwell_guardrails()
	FURNITURE_BUILDER.new().build(self, layout_data)
	# Furnish: places whose piece can be swapped for a library model.
	var furniture_places: FurniturePlaces = FurniturePlaces.new()
	furniture_places.name = "FurniturePlaces"
	add_child(furniture_places)
	furniture_places.setup_villa(layout_data, get_node_or_null("VillaFurniture"))
	# Christmas: tree and gifts, the door wreath and the snowman (also places).
	VILLA_CHRISTMAS.build(self)
	furniture_places.collect_places()
	ARTWORK_BUILDER.new().build(self, layout_data)
	# Wall and floor finishes picked in Decorate (old saves: the original look).
	add_to_group("villa_ground_floor")
	VILLA_DECOR.apply_saved(get_tree())
	if not SaveManager.room_finishes_changed.is_connected(_on_room_finishes_changed):
		SaveManager.room_finishes_changed.connect(_on_room_finishes_changed)


func _on_room_finishes_changed() -> void:
	VILLA_DECOR.apply_saved(get_tree())


func _load_layout() -> bool:
	if not FileAccess.file_exists(LAYOUT_PATH):
		push_error("Required villa layout file was not found: %s" % LAYOUT_PATH)
		return false
	var file: FileAccess = FileAccess.open(LAYOUT_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not read the villa layout file: %s" % LAYOUT_PATH)
		return false
	var json: JSON = JSON.new()
	var parse_error: Error = json.parse(file.get_as_text())
	file.close()
	if parse_error != OK or not json.data is Dictionary:
		push_error(
			"Could not parse villa layout JSON at line %d: %s"
			% [json.get_error_line(), json.get_error_message()]
		)
		return false
	layout_data = json.data
	for key: String in [
		"floor_height",
		"wall_height",
		"ext_wall_thickness",
		"int_wall_thickness",
		"rooms",
		"walls",
	]:
		if not layout_data.has(key):
			push_error("Villa layout is missing required field '%s'." % key)
			return false
	if not (
		is_equal_approx(float(layout_data["floor_height"]), 3.0)
		and is_equal_approx(float(layout_data["wall_height"]), 2.7)
		and is_equal_approx(float(layout_data["ext_wall_thickness"]), 0.25)
		and is_equal_approx(float(layout_data["int_wall_thickness"]), 0.15)
	):
		push_error("Villa layout floor 0 dimensions do not match the project specification.")
		return false
	if not layout_data["rooms"] is Dictionary or not layout_data["walls"] is Dictionary:
		push_error("Villa layout rooms and walls must be JSON objects.")
		return false
	return true


func _valid_room(room: Dictionary) -> bool:
	for key: String in ["id", "x0", "y0", "x1", "y1"]:
		if not room.has(key):
			return false
	if not room["id"] is String:
		return false
	for key: String in ["x0", "y0", "x1", "y1"]:
		if not _is_number(room[key]):
			return false
	return float(room["x1"]) > float(room["x0"]) and float(room["y1"]) > float(room["y0"])


func _valid_wall(wall: Dictionary) -> bool:
	if not (
		wall.get("from", null) is Array
		and wall.get("to", null) is Array
		and wall.get("openings", null) is Array
		and _is_number(wall.get("thickness", null))
	):
		return false
	var start: Array = wall["from"]
	var end: Array = wall["to"]
	if start.size() != 2 or end.size() != 2:
		return false
	for coordinate: Variant in start + end:
		if not _is_number(coordinate):
			return false
	if Vector2(float(end[0]) - float(start[0]), float(end[1]) - float(start[1])).length() <= 0.001:
		return false
	for opening_variant: Variant in wall["openings"]:
		if not opening_variant is Dictionary:
			return false
		var opening: Dictionary = opening_variant
		if (
			not _is_number(opening.get("start", null))
			or not _is_number(opening.get("end", null))
			or not opening.get("kind", null) is String
			or not _opening_kind_is_valid(str(opening["kind"]))
			or float(opening["start"]) < 0.0
			or float(opening["end"]) <= float(opening["start"])
			or float(opening["end"]) > Vector2(
				float(end[0]) - float(start[0]),
				float(end[1]) - float(start[1])
			).length()
		):
			return false
	return float(wall["thickness"]) > 0.0


func _build_room_floors(rooms: Array, floor_index: int, floor_y: float) -> void:
	var x_boundaries: Array[float] = []
	var z_boundaries: Array[float] = []
	for room_variant: Variant in rooms:
		var room: Dictionary = room_variant
		x_boundaries.append(float(room["x0"]))
		x_boundaries.append(float(room["x1"]))
		z_boundaries.append(float(room["y0"]))
		z_boundaries.append(float(room["y1"]))
	x_boundaries = _unique_sorted(x_boundaries)
	z_boundaries = _unique_sorted(z_boundaries)
	var wood_floor: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_floor")
	for x_index: int in range(x_boundaries.size() - 1):
		for z_index: int in range(z_boundaries.size() - 1):
			var start: Vector2 = Vector2(x_boundaries[x_index], z_boundaries[z_index])
			var end: Vector2 = Vector2(x_boundaries[x_index + 1], z_boundaries[z_index + 1])
			var center: Vector2 = (start + end) / 2.0
			if _inside_void(rooms, center):
				continue
			var room: Dictionary = _smallest_room_at(rooms, center)
			if room.is_empty():
				continue
			var floor_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("bath_floor") if str(room.get("id", "")) in ["ensuite", "wc"] else wood_floor
			for piece: Rect2 in _floor_pieces(floor_index, start, end):
				_add_floor_piece(room, floor_index, floor_y, piece, floor_material)


func _add_floor_piece(
	room: Dictionary,
	floor_index: int,
	floor_y: float,
	piece: Rect2,
	material: StandardMaterial3D
) -> void:
	_add_box_body(
		"%s_Floor_%d" % [str(room["id"]), floor_index],
		Vector3(piece.get_center().x, floor_y - FLOOR_THICKNESS / 2.0, piece.get_center().y),
		Basis.IDENTITY,
		Vector3(piece.size.x, FLOOR_THICKNESS, piece.size.y),
		material,
		"villa_floors"
	)
	var floor_body: StaticBody3D = get_child(get_child_count() - 1) as StaticBody3D
	if floor_index == 1 and str(room["id"]) != "balcony":
		_add_ceiling_face(floor_body, piece, floor_y - FLOOR_THICKNESS)
	floor_body.set_meta("floor_index", floor_index)
	floor_body.set_meta("room_id", str(room["id"]))
	floor_body.set_meta("floor_bounds", piece)


# Visual plaster face on the underside of a slab (no collision).
func _add_ceiling_face(parent: Node3D, piece: Rect2, underside_y: float) -> void:
	var face: MeshInstance3D = MeshInstance3D.new()
	face.name = "CeilingFace"
	face.add_to_group("villa_ceilings")
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = piece.size
	mesh.flip_faces = true
	face.mesh = mesh
	face.material_override = HOUSE_MATERIALS.get_material("ceiling")
	parent.add_child(face)
	face.global_position = Vector3(piece.get_center().x, underside_y - 0.003, piece.get_center().y)


# Flat ceiling over the whole upper floor, resting on the upper walls.
# A pitched roof belongs to the exterior task (09.21).
func _build_top_ceiling() -> void:
	var minimum := Vector2(INF, INF)
	var maximum := Vector2(-INF, -INF)
	for wall_variant: Variant in layout_data["walls"]["1"]:
		var wall: Dictionary = wall_variant
		if not is_equal_approx(float(wall["thickness"]), float(layout_data["ext_wall_thickness"])):
			continue
		for point_data: Array in [wall["from"], wall["to"]]:
			var point := Vector2(float(point_data[0]), float(point_data[1]))
			minimum = minimum.min(point)
			maximum = maximum.max(point)
	if minimum.x == INF:
		return
	var inset: float = float(layout_data["ext_wall_thickness"]) / 2.0
	minimum -= Vector2(inset, inset)
	maximum += Vector2(inset, inset)
	var size_2d: Vector2 = maximum - minimum
	var top_y: float = float(layout_data["floor_height"]) + float(layout_data["wall_height"])
	var ceiling: StaticBody3D = _add_box_body(
		"VillaTopCeiling",
		Vector3((minimum.x + maximum.x) / 2.0, top_y + CEILING_THICKNESS / 2.0, (minimum.y + maximum.y) / 2.0),
		Basis.IDENTITY,
		Vector3(size_2d.x, CEILING_THICKNESS, size_2d.y),
		HOUSE_MATERIALS.get_material("ceiling"),
		"villa_ceilings"
	)
	_add_ceiling_face(ceiling, Rect2(minimum, size_2d), top_y)


# Registers every JSON gallery wall as a PhotoPlacementSurface whose
# surface_id is exactly the JSON id (e.g. "G01_living_west").
func _build_gallery_walls() -> void:
	var galleries_variant: Variant = layout_data.get("gallery_walls")
	if not galleries_variant is Array:
		return
	var seen_ids: Dictionary = {}
	for gallery_variant: Variant in galleries_variant:
		if not gallery_variant is Dictionary:
			push_warning("Skipping an invalid gallery wall entry.")
			continue
		var gallery: Dictionary = gallery_variant
		var gallery_id: String = str(gallery.get("id", ""))
		var axis: String = str(gallery.get("axis", ""))
		if (
			gallery_id == ""
			or seen_ids.has(gallery_id)
			or not axis in ["x", "y"]
			or not _is_number(gallery.get("fixed"))
			or not _is_number(gallery.get("from"))
			or not _is_number(gallery.get("to"))
			or not _is_number(gallery.get("normal"))
			or not _is_number(gallery.get("floor"))
		):
			push_warning("Skipping gallery wall '%s': missing, duplicate or invalid fields." % gallery_id)
			continue
		seen_ids[gallery_id] = true
		_add_gallery_surface(gallery)


func _add_gallery_surface(gallery: Dictionary) -> void:
	var floor_index: int = int(gallery["floor"])
	var floor_key: String = str(floor_index)
	if not layout_data["walls"].has(floor_key):
		push_warning("Gallery wall '%s' is on an unknown floor." % gallery["id"])
		return
	var walls: Array = layout_data["walls"][floor_key]
	var axis: String = str(gallery["axis"])
	var fixed: float = float(gallery["fixed"])
	var span_start: float = minf(float(gallery["from"]), float(gallery["to"]))
	var span_end: float = maxf(float(gallery["from"]), float(gallery["to"]))
	var normal_sign: float = signf(float(gallery["normal"]))
	var thickness: float = _wall_thickness_at(walls, axis, fixed, span_start, span_end)
	# Trim span ends that run into a crossing wall, so photos never hang inside it.
	for wall_variant: Variant in walls:
		var wall: Dictionary = wall_variant
		var a: Vector2 = Vector2(float(wall["from"][0]), float(wall["from"][1]))
		var b: Vector2 = Vector2(float(wall["to"][0]), float(wall["to"][1]))
		var crossing_coordinate: float
		var crossing_min: float
		var crossing_max: float
		if axis == "x":
			if not is_equal_approx(a.y, b.y):
				continue
			crossing_coordinate = a.y
			crossing_min = minf(a.x, b.x)
			crossing_max = maxf(a.x, b.x)
		else:
			if not is_equal_approx(a.x, b.x):
				continue
			crossing_coordinate = a.x
			crossing_min = minf(a.y, b.y)
			crossing_max = maxf(a.y, b.y)
		if fixed < crossing_min - 0.01 or fixed > crossing_max + 0.01:
			continue
		var half: float = float(wall["thickness"]) / 2.0
		if absf(crossing_coordinate - span_start) <= half + 0.001:
			span_start = maxf(span_start, crossing_coordinate + half)
		if absf(crossing_coordinate - span_end) <= half + 0.001:
			span_end = minf(span_end, crossing_coordinate - half)
	var length: float = span_end - span_start
	if length <= 0.2:
		push_warning("Gallery wall '%s' is too short after trimming." % gallery["id"])
		return
	var along_mid: float = (span_start + span_end) / 2.0
	var normal: Vector3
	var tangent: Vector3
	var face_point: Vector2
	if axis == "x":
		normal = Vector3(normal_sign, 0.0, 0.0)
		face_point = Vector2(fixed + normal_sign * thickness / 2.0, along_mid)
	else:
		normal = Vector3(0.0, 0.0, normal_sign)
		face_point = Vector2(along_mid, fixed + normal_sign * thickness / 2.0)
	tangent = UP.cross(normal)
	var floor_y: float = float(floor_index) * float(layout_data["floor_height"])
	var height: float = GALLERY_TOP - GALLERY_BOTTOM
	var is_string_wall: bool = str(gallery.get("style", "")) == "strings"
	var surface: PhotoPlacementSurface
	if is_string_wall:
		var string_surface: PhotoStringSurface = PhotoStringSurface.new()
		string_surface.string_rows = int(gallery.get("rows", 2))
		surface = string_surface
	else:
		surface = PhotoPlacementSurface.new()
	surface.name = "GalleryWall_%s" % gallery["id"]
	surface.surface_id = str(gallery["id"])
	surface.usable_size = Vector2(length, height)
	surface.add_to_group("villa_gallery_walls")
	surface.set_meta("gallery_id", str(gallery["id"]))
	surface.set_meta("floor_index", floor_index)
	surface.transform = Transform3D(
		Basis(tangent, UP, normal),
		Vector3(face_point.x, floor_y + GALLERY_BOTTOM + height / 2.0, face_point.y)
			+ normal * GALLERY_FACE_OFFSET
	)
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(length, height, 0.04)
	collision.shape = shape
	surface.add_child(collision)
	add_child(surface)
	if not is_string_wall:
		_add_gallery_decor(surface, str(gallery["id"]), length, height)


## Optional string lights above a gallery wall. Visual only (no collision),
## built in the surface's local space. Gallery walls have no coloured backing:
## photos can go on any wall, so the wall keeps its normal paint.
func _add_gallery_decor(surface: Node3D, gallery_id: String, length: float, height: float) -> void:
	if not gallery_id in STRING_LIGHT_GALLERIES:
		return
	var lights: Node3D = Node3D.new()
	lights.name = "StringLights"
	lights.add_to_group("villa_string_lights")
	surface.add_child(lights)
	var top_y: float = height / 2.0 + 0.16
	var anchor_count: int = maxi(3, int(length / 1.3) + 1)
	var span_start: float = -length / 2.0 + 0.15
	var span_end: float = length / 2.0 - 0.15
	var cable_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("cable")
	var lantern_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("paper_lantern")
	for anchor: int in range(anchor_count - 1):
		var a: float = lerpf(span_start, span_end, float(anchor) / float(anchor_count - 1))
		var b: float = lerpf(span_start, span_end, float(anchor + 1) / float(anchor_count - 1))
		var sag: float = 0.22
		var segments: int = 8
		var previous: Vector3 = Vector3(a, top_y, 0.03)
		for segment: int in range(1, segments + 1):
			var t: float = float(segment) / float(segments)
			var point: Vector3 = Vector3(lerpf(a, b, t), top_y - sag * 4.0 * t * (1.0 - t), 0.03)
			_add_cable_piece(lights, previous, point, cable_material)
			previous = point
		# One lantern hangs at the low point of every scallop.
		var lantern: MeshInstance3D = MeshInstance3D.new()
		lantern.name = "PaperLantern"
		var sphere: SphereMesh = SphereMesh.new()
		sphere.radius = 0.11
		sphere.height = 0.2
		sphere.radial_segments = 12
		sphere.rings = 6
		lantern.mesh = sphere
		lantern.material_override = lantern_material
		lantern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lantern.position = Vector3((a + b) / 2.0, top_y - sag - 0.12, 0.09)
		lights.add_child(lantern)
	var glow: OmniLight3D = OmniLight3D.new()
	glow.name = "StringLightGlow"
	glow.add_to_group("villa_room_lights")
	glow.light_color = Color(1.0, 0.74, 0.45)
	glow.light_energy = 0.7
	glow.omni_range = clampf(length * 0.75, 2.5, 4.5)
	glow.position = Vector3(0.0, top_y - 0.3, 0.6)
	lights.add_child(glow)


func _add_cable_piece(parent: Node3D, from: Vector3, to: Vector3, material: StandardMaterial3D) -> void:
	var piece: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	var length: float = from.distance_to(to)
	mesh.size = Vector3(length, 0.008, 0.008)
	piece.mesh = mesh
	piece.material_override = material
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piece.position = (from + to) / 2.0
	piece.rotation.z = atan2(to.y - from.y, to.x - from.x)
	parent.add_child(piece)


func _wall_thickness_at(walls: Array, axis: String, fixed: float, span_start: float, span_end: float) -> float:
	for wall_variant: Variant in walls:
		var wall: Dictionary = wall_variant
		var a: Vector2 = Vector2(float(wall["from"][0]), float(wall["from"][1]))
		var b: Vector2 = Vector2(float(wall["to"][0]), float(wall["to"][1]))
		var on_line: bool
		var wall_min: float
		var wall_max: float
		if axis == "x":
			on_line = is_equal_approx(a.x, fixed) and is_equal_approx(b.x, fixed)
			wall_min = minf(a.y, b.y)
			wall_max = maxf(a.y, b.y)
		else:
			on_line = is_equal_approx(a.y, fixed) and is_equal_approx(b.y, fixed)
			wall_min = minf(a.x, b.x)
			wall_max = maxf(a.x, b.x)
		if on_line and wall_min < span_end and wall_max > span_start:
			return float(wall["thickness"])
	return float(layout_data["int_wall_thickness"])


func _floor_pieces(floor_index: int, start: Vector2, end: Vector2) -> Array[Rect2]:
	var whole := Rect2(start, end - start)
	if floor_index != 1:
		return [whole]
	var blocked: Rect2 = _stair_headroom_block()
	if blocked.size.x <= 0.0 or not whole.intersects(blocked):
		return [whole]
	var overlap := Rect2(whole.position.max(blocked.position), Vector2.ZERO)
	var overlap_end: Vector2 = whole.end.min(blocked.end)
	overlap.size = overlap_end - overlap.position
	var pieces: Array[Rect2] = []
	if overlap.position.y > whole.position.y:
		pieces.append(Rect2(whole.position, Vector2(whole.size.x, overlap.position.y - whole.position.y)))
	if whole.end.y > overlap.end.y:
		pieces.append(Rect2(Vector2(whole.position.x, overlap.end.y), Vector2(whole.size.x, whole.end.y - overlap.end.y)))
	if overlap.end.x < whole.end.x:
		pieces.append(Rect2(Vector2(overlap.end.x, overlap.position.y), Vector2(whole.end.x - overlap.end.x, overlap.size.y)))
	if overlap.position.x > whole.position.x:
		pieces.append(Rect2(Vector2(whole.position.x, overlap.position.y), Vector2(overlap.position.x - whole.position.x, overlap.size.y)))
	return pieces


func _stair_headroom_block() -> Rect2:
	var stair_room: Dictionary = {}
	for room_variant: Variant in layout_data["rooms"]["0"]:
		var room: Dictionary = room_variant
		if str(room["id"]) == "stair":
			stair_room = room
			break
	if stair_room.is_empty():
		return Rect2()
	var run: float = float(stair_room["x1"]) - float(stair_room["x0"])
	var rise: float = float(layout_data["floor_height"])
	var underside: float = rise - FLOOR_THICKNESS
	const BODY_CLEARANCE: float = 2.05
	var max_rise: float = underside - BODY_CLEARANCE
	if max_rise <= 0.0 or run <= 0.0:
		return Rect2(
			Vector2(float(stair_room["x0"]), float(stair_room["y0"])),
			Vector2(run, float(stair_room["y1"]) - float(stair_room["y0"]))
		)
	var open_run: float = max_rise * run / rise
	var open_east: float = float(stair_room["x1"]) - open_run
	if open_east <= float(stair_room["x0"]):
		return Rect2()
	return Rect2(
		Vector2(float(stair_room["x0"]), float(stair_room["y0"])),
		Vector2(open_east - float(stair_room["x0"]), float(stair_room["y1"]) - float(stair_room["y0"]))
	)


func _inside_void(rooms: Array, point: Vector2) -> bool:
	for room_variant: Variant in rooms:
		var room: Dictionary = room_variant
		if str(room["id"]) != "void":
			continue
		if (
			point.x >= float(room["x0"])
			and point.x <= float(room["x1"])
			and point.y >= float(room["y0"])
			and point.y <= float(room["y1"])
		):
			return true
	return false


## Rooms with their own wall colour get a thin visual paint layer on each
## wall panel face that looks into them (openings stay open: panels are the
## pieces between openings). No collision; photos and surfaces are unchanged.
## Each room gets its own wall colour (inside faces only; the outside keeps
## the facade plaster).
const FACADE_ID: String = "@facade"
const FACADE_PLINTH_HEIGHT: float = 0.5
const ROOM_PAINT: Dictionary = {
	"living": "paint_living", "kitchen": "paint_kitchen", "study": "paint_study",
	"hall": "paint_hall", "stair": "paint_hall", "master": "paint_master",
	"uphall": "paint_hall", "void": "paint_hall", "girl": "paint_girl", "boy": "paint_boy",
	"ensuite": "bath_wall", "wc": "bath_wall",
}


func _add_room_paint(panel: Node3D, face_normal: Vector2, length: float, height: float, thickness: float, floor_index: int) -> void:
	var rooms: Array = layout_data["rooms"].get(str(floor_index), [])
	var center: Vector2 = Vector2(panel.global_position.x, panel.global_position.z)
	var tangent_3d: Vector3 = panel.global_transform.basis.x.normalized()
	var tangent: Vector2 = Vector2(tangent_3d.x, tangent_3d.z)
	var along_x: bool = absf(tangent.x) > 0.5
	var panel_center_along: float = center.x if along_x else center.y
	var panel_low: float = panel_center_along - length / 2.0
	var panel_high: float = panel_center_along + length / 2.0
	var probe_offset: float = thickness / 2.0 + 0.3
	var local_normal: Vector3 = (panel.global_transform.basis.inverse() * Vector3(face_normal.x, 0.0, face_normal.y)).normalized()
	var local_tangent_sign: float = 1.0 if (tangent.x if along_x else tangent.y) > 0.0 else -1.0
	var is_exterior: bool = is_equal_approx(thickness, float(layout_data["ext_wall_thickness"]))
	# Cut the panel at every room edge, then give each piece the paint of the
	# smallest room it looks into. One layer per piece: a room inside another
	# (the WC inside the hall) never gets two coplanar layers that flicker.
	var cuts: Array[float] = [panel_low, panel_high]
	for room: Dictionary in rooms:
		for key: String in (["x0", "x1"] if along_x else ["y0", "y1"]):
			var value: float = float(room[key])
			if value > panel_low + 0.01 and value < panel_high - 0.01:
				cuts.append(value)
	cuts = _unique_sorted(cuts)
	var pieces: Array = []
	for index: int in range(cuts.size() - 1):
		var low: float = cuts[index]
		var high: float = cuts[index + 1]
		if high - low < 0.05:
			continue
		var mid_along: float = (low + high) / 2.0
		var probe_point: Vector2 = (Vector2(mid_along, center.y) if along_x else Vector2(center.x, mid_along)) + face_normal * probe_offset
		var room_id: String = str(_smallest_room_at(rooms, probe_point).get("id", ""))
		if is_exterior and (room_id == "" or room_id == "balcony"):
			room_id = FACADE_ID
		if not ROOM_PAINT.has(room_id) and room_id != FACADE_ID:
			continue
		if not pieces.is_empty() and pieces[-1][0] == room_id and is_equal_approx(float(pieces[-1][2]), low):
			pieces[-1][2] = high
		else:
			pieces.append([room_id, low, high])
	for piece: Array in pieces:
		var room_id: String = piece[0]
		var low: float = piece[1]
		var high: float = piece[2]
		var mid_along: float = (low + high) / 2.0
		var paint: MeshInstance3D = MeshInstance3D.new()
		paint.name = "RoomPaint_%s" % room_id
		paint.add_to_group("villa_room_paint")
		paint.set_meta("room_id", room_id)
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = Vector3(high - low, height, 0.003)
		paint.mesh = mesh
		paint.material_override = HOUSE_MATERIALS.get_material("paint_facade" if room_id == FACADE_ID else str(ROOM_PAINT[room_id]))
		paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		panel.add_child(paint)
		var along_offset: Vector3 = Vector3(1.0, 0.0, 0.0) * (mid_along - panel_center_along) * local_tangent_sign
		paint.position = local_normal * (thickness / 2.0 + 0.003) + along_offset
		# Outside, a stone base band runs along the bottom of the ground floor.
		if room_id == FACADE_ID and floor_index == 0 and is_zero_approx(float(panel.get_meta("bottom", -1.0))):
			var band: MeshInstance3D = MeshInstance3D.new()
			band.name = "FacadePlinth"
			var band_mesh: BoxMesh = BoxMesh.new()
			band_mesh.size = Vector3(high - low + 0.02, FACADE_PLINTH_HEIGHT, 0.02)
			band.mesh = band_mesh
			band.material_override = HOUSE_MATERIALS.get_material("facade_stone")
			panel.add_child(band)
			band.position = local_normal * (thickness / 2.0 + 0.016) + along_offset + Vector3(0.0, -height / 2.0 + FACADE_PLINTH_HEIGHT / 2.0, 0.0)


func _smallest_room_at(rooms: Array, point: Vector2) -> Dictionary:
	var selected: Dictionary = {}
	var selected_area: float = INF
	for room_variant: Variant in rooms:
		var room: Dictionary = room_variant
		if (
			point.x < float(room["x0"])
			or point.x > float(room["x1"])
			or point.y < float(room["y0"])
			or point.y > float(room["y1"])
		):
			continue
		var area: float = (
			(float(room["x1"]) - float(room["x0"]))
			* (float(room["y1"]) - float(room["y0"]))
		)
		if area < selected_area:
			selected = room
			selected_area = area
	return selected


func _unique_sorted(values: Array[float]) -> Array[float]:
	values.sort()
	var unique: Array[float] = []
	for value: float in values:
		if unique.is_empty() or not is_equal_approx(unique[-1], value):
			unique.append(value)
	return unique


func _build_walls(walls: Array, floor_index: int, floor_y: float) -> void:
	var interior_point: Vector2 = _building_center(walls)
	for wall_index: int in range(walls.size()):
		var wall: Dictionary = walls[wall_index]
		var start_data: Array = wall["from"]
		var end_data: Array = wall["to"]
		var start: Vector2 = Vector2(float(start_data[0]), float(start_data[1]))
		var end: Vector2 = Vector2(float(end_data[0]), float(end_data[1]))
		var direction: Vector2 = (end - start).normalized()
		var length: float = start.distance_to(end)
		var thickness: float = float(wall["thickness"])
		var north_normal: Vector2 = Vector2(-direction.y, direction.x)
		var midpoint: Vector2 = (start + end) / 2.0
		var center_side: float = (interior_point - midpoint).dot(north_normal)
		var primary_normal: Vector2 = north_normal if center_side >= 0.0 else -north_normal
		var tangential_cursor: float = 0.0
		var segment_index: int = 0
		var openings: Array = wall["openings"]
		openings.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["start"]) < float(b["start"])
		)
		for opening: Dictionary in openings:
			var opening_start: float = clampf(float(opening["start"]), 0.0, length)
			var opening_end: float = clampf(float(opening["end"]), 0.0, length)
			if opening_start > tangential_cursor:
				_add_wall_panel(
					wall_index,
					segment_index,
					start,
					direction,
					tangential_cursor,
					opening_start,
					0.0,
					float(layout_data["wall_height"]),
					thickness,
					primary_normal,
					floor_index,
					floor_y
				)
				segment_index += 1
			var heights: Vector2 = _opening_heights(str(opening["kind"]))
			if str(opening["kind"]) == "door":
				_add_door(floor_index, floor_y, start, direction, opening_start, opening_end, thickness, primary_normal)
			_add_opening_glass(
				wall_index, segment_index, start, direction, opening_start, opening_end,
				str(opening["kind"]), heights, thickness, floor_y
			)
			if heights.x > 0.001:
				_add_wall_panel(
					wall_index,
					segment_index,
					start,
					direction,
					opening_start,
					opening_end,
					0.0,
					heights.x,
					thickness,
					primary_normal,
					floor_index,
					floor_y
				)
				segment_index += 1
			if heights.y < float(layout_data["wall_height"]) - 0.001:
				_add_wall_panel(
					wall_index,
					segment_index,
					start,
					direction,
					opening_start,
					opening_end,
					heights.y,
					float(layout_data["wall_height"]),
					thickness,
					primary_normal,
					floor_index,
					floor_y
				)
				segment_index += 1
			tangential_cursor = opening_end
		if tangential_cursor < length:
			_add_wall_panel(
				wall_index,
				segment_index,
				start,
				direction,
				tangential_cursor,
				length,
				0.0,
				float(layout_data["wall_height"]),
				thickness,
				primary_normal,
				floor_index,
				floor_y
			)
		_add_wall_header(wall_index, start, direction, length, thickness, floor_index, floor_y)


# Fills the band between the top of a wall (wall_height) and the next level so
# no sky shows between walls and the upper slab / ceiling. It is a separate body
# with no photo surface, so existing wall-photo surfaces, their IDs and saved
# local positions stay exactly as before.
func _add_wall_header(
	wall_index: int,
	wall_start: Vector2,
	direction: Vector2,
	length: float,
	thickness: float,
	floor_index: int,
	floor_y: float
) -> void:
	var wall_height: float = float(layout_data["wall_height"])
	# Stop 1 cm below the next floor level: a header top flush with the upper
	# floor's top face z-fights in upper doorways and the balcony opening.
	var header_height: float = float(layout_data["floor_height"]) - wall_height - HEADER_TOP_GAP
	if floor_index != 0:
		return  # The flat top ceiling already rests on the upper walls.
	if header_height <= 0.01 or length <= 0.01:
		return
	var midpoint: Vector2 = wall_start + direction * (length / 2.0)
	var tangent: Vector3 = Vector3(direction.x, 0.0, direction.y)
	var wall_basis: Basis = Basis(tangent, UP, tangent.cross(UP))
	_add_box_body(
		"VillaWallHeader_Floor%d_%02d" % [floor_index, wall_index],
		Vector3(midpoint.x, floor_y + wall_height + header_height / 2.0, midpoint.y),
		wall_basis,
		# Extend by the thickness so wall corners close cleanly.
		Vector3(length + thickness, header_height, thickness),
		HOUSE_MATERIALS.get_material("wall_living"),
		"villa_wall_headers"
	)


# Glass for windows (full pane) and glass doors (a fixed pane over part of the
# opening, the rest left open like a slid-open door so terrace and balcony stay
# reachable). Frames use the trim wood. Panes collide so the player cannot step
# out through a window sill.
func _add_opening_glass(
	wall_index: int,
	segment_index: int,
	wall_start: Vector2,
	direction: Vector2,
	opening_start: float,
	opening_end: float,
	kind: String,
	heights: Vector2,
	thickness: float,
	floor_y: float
) -> void:
	if kind == "door":
		return
	var pane_start: float = opening_start
	var pane_end: float = opening_end
	if kind == "glass":
		pane_end = opening_start + (opening_end - opening_start) * GLASS_DOOR_FIXED_SHARE
	var width: float = pane_end - pane_start
	if width <= 0.05:
		return
	var height: float = heights.y - heights.x
	var tangent: Vector3 = Vector3(direction.x, 0.0, direction.y)
	var pane_basis: Basis = Basis(tangent, UP, tangent.cross(UP))
	var mid: Vector2 = wall_start + direction * ((pane_start + pane_end) / 2.0)
	var center: Vector3 = Vector3(mid.x, floor_y + heights.x + height / 2.0, mid.y)
	var prefix: String = "VillaGlass_%02d_%02d" % [wall_index, segment_index]
	var pane: StaticBody3D = _add_box_body(
		prefix + "_Pane", center, pane_basis,
		Vector3(width, height, 0.02), HOUSE_MATERIALS.get_material("glass"), "villa_glass"
	)
	(pane.get_node("MeshInstance3D") as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var frame_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_trim")
	var depth: float = minf(thickness, 0.08)
	var bar: float = 0.05
	var parts: Array = [
		["Top", Vector3(0.0, height / 2.0 - bar / 2.0, 0.0), Vector3(width, bar, depth)],
		["Bottom", Vector3(0.0, -height / 2.0 + bar / 2.0, 0.0), Vector3(width, bar, depth)],
		["Left", Vector3(-width / 2.0 + bar / 2.0, 0.0, 0.0), Vector3(bar, height, depth)],
		["Right", Vector3(width / 2.0 - bar / 2.0, 0.0, 0.0), Vector3(bar, height, depth)],
	]
	if width > 1.4:
		parts.append(["Mullion", Vector3.ZERO, Vector3(bar * 0.8, height, depth)])
	for part: Array in parts:
		var piece: MeshInstance3D = MeshInstance3D.new()
		piece.name = prefix + "_Frame" + str(part[0])
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = part[2]
		piece.mesh = mesh
		piece.material_override = frame_material
		piece.transform = Transform3D(pane_basis, center + pane_basis * (part[1] as Vector3))
		piece.add_to_group("villa_glass_frames")
		add_child(piece)


func _building_center(walls: Array) -> Vector2:
	var minimum: Vector2 = Vector2(INF, INF)
	var maximum: Vector2 = Vector2(-INF, -INF)
	for wall_variant: Variant in walls:
		var wall: Dictionary = wall_variant
		for point_data: Array in [wall["from"], wall["to"]]:
			var point: Vector2 = Vector2(float(point_data[0]), float(point_data[1]))
			minimum = minimum.min(point)
			maximum = maximum.max(point)
	return (minimum + maximum) / 2.0


## Which side each doorway's leaf is hinged on and which room it opens into,
## keyed "floor|wall start x,y|opening start". Chosen so an open door stands
## clear of furniture and boards. hinge: "start"/"end" of the opening along
## the wall; into: world (x, z) direction of the room it swings into.
const DOOR_SPECS: Dictionary = {
	"0|0.00,12.50|7.000": {"hinge": "start", "into": Vector2(0, -1), "open": false, "material": "front_door"},
	"0|0.00,7.50|6.375": {"hinge": "start", "into": Vector2(0, 1), "open": true},
	"0|0.00,7.50|10.125": {"hinge": "end", "into": Vector2(0, 1), "open": true},
	"0|5.00,7.50|1.375": {"hinge": "start", "into": Vector2(-1, 0), "open": true},
	"0|15.50,7.50|0.613": {"hinge": "end", "into": Vector2(1, 0), "open": false},
	"1|0.00,7.50|1.625": {"hinge": "end", "into": Vector2(0, 1), "open": false},
	"1|0.00,7.50|7.613": {"hinge": "end", "into": Vector2(0, -1), "open": true},
	"1|0.00,7.50|10.125": {"hinge": "start", "into": Vector2(0, -1), "open": true},
	"1|0.00,7.50|14.625": {"hinge": "end", "into": Vector2(0, -1), "open": true},
}
const DOOR_HEIGHT: float = 2.08


func _add_door(
	floor_index: int, floor_y: float, wall_start: Vector2, direction: Vector2,
	opening_start: float, opening_end: float, thickness: float, fallback_into: Vector2
) -> void:
	var key: String = "%d|%.2f,%.2f|%.3f" % [floor_index, wall_start.x, wall_start.y, opening_start]
	var spec: Dictionary = {}
	var wall_key: String = "%d|%.2f,%.2f|" % [floor_index, wall_start.x, wall_start.y]
	for spec_key: String in DOOR_SPECS.keys():
		if spec_key.begins_with(wall_key) and absf(float(spec_key.trim_prefix(wall_key)) - opening_start) < 0.01:
			spec = DOOR_SPECS[spec_key]
			key = spec_key
			break
	var into: Vector2 = spec.get("into", fallback_into)
	var hinge_at_start: bool = str(spec.get("hinge", "start")) == "start"
	const JAMB_GAP: float = 0.012
	var hinge_along: float = opening_start + JAMB_GAP if hinge_at_start else opening_end - JAMB_GAP
	var leaf_dir: Vector2 = direction if hinge_at_start else -direction
	var width: float = opening_end - opening_start - JAMB_GAP * 2.0
	var hinge_point: Vector2 = wall_start + direction * hinge_along + into * (thickness / 2.0 - HouseDoor.LEAF_THICKNESS / 2.0 - 0.004)
	var hinge: Node3D = Node3D.new()
	hinge.name = "DoorHinge_%d_%d" % [floor_index, int(round(hinge_point.x * 100.0 + hinge_point.y * 10000.0))]
	add_child(hinge)
	hinge.position = Vector3(hinge_point.x, floor_y + 0.01, hinge_point.y)
	var base_yaw: float = atan2(-leaf_dir.y, leaf_dir.x)
	hinge.rotation.y = base_yaw
	hinge.set_meta("base_yaw", base_yaw)
	var turned: Vector2 = Vector2(leaf_dir.y, -leaf_dir.x)
	var open_sign: float = 1.0 if turned.dot(into) > 0.0 else -1.0
	var door: HouseDoor = HouseDoor.new()
	door.name = "Door"
	hinge.add_child(door)
	door.setup(key, width, DOOR_HEIGHT, open_sign, bool(spec.get("open", true)), str(spec.get("material", "door_paint")))
	_add_door_casing(floor_y, wall_start, direction, opening_start, opening_end, thickness)


## Painted architrave around a doorway on both faces of the wall.
func _add_door_casing(floor_y: float, wall_start: Vector2, direction: Vector2, opening_start: float, opening_end: float, thickness: float) -> void:
	const CASING: float = 0.07
	var center_along: float = (opening_start + opening_end) / 2.0
	var center: Vector2 = wall_start + direction * center_along
	var frame: Node3D = Node3D.new()
	frame.name = "DoorCasing"
	add_child(frame)
	frame.position = Vector3(center.x, floor_y, center.y)
	frame.rotation.y = atan2(-direction.y, direction.x)
	var half_open: float = (opening_end - opening_start) / 2.0
	var top: float = _opening_heights("door").y
	for face: float in [-1.0, 1.0]:
		var z: float = face * (thickness / 2.0 + 0.008)
		for side: float in [-1.0, 1.0]:
			_add_casing_piece(frame, Vector3(side * (half_open + CASING / 2.0 - 0.01), (top + CASING) / 2.0, z), Vector3(CASING, top + CASING, 0.016))
		_add_casing_piece(frame, Vector3(0.0, top + CASING / 2.0 - 0.005, z), Vector3(half_open * 2.0 + CASING * 2.0 - 0.02, CASING, 0.016))
	# Lining inside the opening, so the cut wall edge looks finished.
	for side: float in [-1.0, 1.0]:
		_add_casing_piece(frame, Vector3(side * (half_open - 0.006), top / 2.0, 0.0), Vector3(0.012, top, thickness + 0.004))
	_add_casing_piece(frame, Vector3(0.0, top - 0.006, 0.0), Vector3(half_open * 2.0, 0.012, thickness + 0.004))


func _add_casing_piece(parent: Node3D, center: Vector3, size: Vector3) -> void:
	var piece: MeshInstance3D = MeshInstance3D.new()
	piece.name = "Casing"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	piece.mesh = mesh
	piece.material_override = HOUSE_MATERIALS.get_material("white_paint")
	piece.position = center
	parent.add_child(piece)


func _opening_heights(kind: String) -> Vector2:
	match kind:
		"door":
			return Vector2(0.0, 2.1)
		"window":
			return Vector2(0.9, 2.1)
		"glass":
			return Vector2(0.0, 2.4)
	return Vector2.ZERO


func _opening_kind_is_valid(kind: String) -> bool:
	return kind in ["door", "window", "glass"]


func _add_wall_panel(
	wall_index: int,
	segment_index: int,
	wall_start: Vector2,
	direction: Vector2,
	along_start: float,
	along_end: float,
	bottom: float,
	top: float,
	thickness: float,
	primary_normal: Vector2,
	floor_index: int,
	floor_y: float
) -> void:
	var length: float = along_end - along_start
	var height: float = top - bottom
	if length <= 0.01 or height <= 0.01:
		return
	var midpoint: Vector2 = wall_start + direction * ((along_start + along_end) / 2.0)
	var tangent: Vector3 = Vector3(direction.x, 0.0, direction.y)
	var first_normal_2d: Vector2 = primary_normal
	var first_normal: Vector3 = Vector3(first_normal_2d.x, 0.0, first_normal_2d.y)
	var wall_basis: Basis = Basis(tangent, UP, first_normal)
	var center: Vector3 = Vector3(midpoint.x, floor_y + bottom + height / 2.0, midpoint.y)
	var wall_name: String = (
		"VillaWall_%02d_Segment_%02d" % [wall_index, segment_index]
		if floor_index == 0
		else "VillaWall_Floor1_%02d_Segment_%02d" % [wall_index, segment_index]
	)
	var panel: StaticBody3D = _add_box_body(
		wall_name,
		center,
		wall_basis,
		Vector3(length, height, thickness),
		HOUSE_MATERIALS.get_material("wall_living"),
		"villa_architecture_panels"
	)
	panel.add_to_group("photo_wall_geometry")
	panel.set_meta("wall_index", wall_index)
	panel.set_meta("along_start", along_start)
	panel.set_meta("along_end", along_end)
	panel.set_meta("bottom", bottom)
	panel.set_meta("top", top)
	panel.set_meta("wall_thickness", thickness)
	panel.set_meta("floor_index", floor_index)
	_add_surface_for_panel(
		wall_index, segment_index, midpoint, bottom, height, length, thickness,
		tangent, first_normal, 0, floor_index, floor_y
	)
	for side: float in [1.0, -1.0]:
		_add_room_paint(panel, Vector2(first_normal.x, first_normal.z) * side, length, height, thickness, floor_index)
	if not is_equal_approx(thickness, float(layout_data["ext_wall_thickness"])):
		_add_surface_for_panel(
			wall_index, segment_index, midpoint, bottom, height, length, thickness,
			-tangent, -first_normal, 1, floor_index, floor_y
		)


func _add_surface_for_panel(
	wall_index: int,
	segment_index: int,
	midpoint: Vector2,
	bottom: float,
	height: float,
	length: float,
	thickness: float,
	tangent: Vector3,
	normal: Vector3,
	side_index: int,
	floor_index: int,
	floor_y: float
) -> void:
	var side_suffix: String = "side_%d" % side_index
	var surface: PhotoPlacementSurface = PhotoPlacementSurface.new()
	surface.name = "PhotoSurface_Floor%d_%02d_%02d_%s" % [
		floor_index, wall_index, segment_index, side_suffix
	]
	surface.surface_id = "villa.floor%d.wall.%02d.segment.%02d.%s" % [
		floor_index, wall_index, segment_index, side_suffix
	]
	surface.usable_size = Vector2(length, height)
	var surface_basis: Basis = Basis(tangent, UP, normal)
	surface.transform = Transform3D(
		surface_basis,
		Vector3(midpoint.x, floor_y + bottom + height / 2.0, midpoint.y)
			+ normal * (thickness / 2.0 + 0.012)
	)
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(length, height, 0.04)
	collision.shape = shape
	surface.add_child(collision)
	add_child(surface)


func _build_staircase() -> void:
	var rooms: Array = layout_data["rooms"]["0"]
	var stair_room: Dictionary = {}
	for room_variant: Variant in rooms:
		var room: Dictionary = room_variant
		if str(room["id"]) == "stair":
			stair_room = room
			break
	if stair_room.is_empty():
		push_error("Villa layout is missing its ground-floor staircase bounds.")
		return

	var start_x: float = float(stair_room["x1"])
	var end_x: float = float(stair_room["x0"])
	var low_z: float = float(stair_room["y0"])
	var high_z: float = float(stair_room["y1"])
	var rise: float = float(layout_data["floor_height"])
	var run: float = start_x - end_x
	var width: float = high_z - low_z
	const STEP_COUNT: int = 18
	const RAMP_THICKNESS: float = 0.12
	var tread_depth: float = run / float(STEP_COUNT)
	var step_rise: float = rise / float(STEP_COUNT)
	var z_center: float = (low_z + high_z) / 2.0
	var stair_body: StaticBody3D = StaticBody3D.new()
	stair_body.name = "VillaStaircase"
	stair_body.add_to_group("villa_staircase")
	stair_body.collision_layer = 1
	stair_body.collision_mask = 1
	add_child(stair_body)

	var ramp_length: float = Vector2(run, rise).length()
	var ramp_angle: float = -atan2(rise, run)
	var ramp_basis: Basis = Basis(Vector3(cos(ramp_angle), sin(ramp_angle), 0.0),
		Vector3(-sin(ramp_angle), cos(ramp_angle), 0.0), Vector3(0.0, 0.0, 1.0))
	var ramp_center: Vector3 = Vector3(
		(start_x + end_x) / 2.0,
		rise / 2.0,
		z_center
	) - ramp_basis.y * (RAMP_THICKNESS / 2.0)
	var ramp_shape: BoxShape3D = BoxShape3D.new()
	ramp_shape.size = Vector3(ramp_length, RAMP_THICKNESS, width)
	var ramp_collision: CollisionShape3D = CollisionShape3D.new()
	ramp_collision.name = "WalkableStairRamp"
	ramp_collision.shape = ramp_shape
	ramp_collision.transform = Transform3D(ramp_basis, ramp_center)
	stair_body.add_child(ramp_collision)
	stair_body.set_meta("run", run)
	stair_body.set_meta("rise", rise)
	stair_body.set_meta("width", width)
	stair_body.set_meta("step_count", STEP_COUNT)

	# Painted risers, oak treads with a rounded-looking nosing, and a woven
	# runner down the middle held by brass rods.
	var stair_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("white_paint")
	var tread_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("stair_oak")
	var runner_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("stair_runner")
	var rod_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("brass")
	const TREAD_THICKNESS: float = 0.032
	const NOSING: float = 0.025
	var runner_width: float = minf(0.95, width - 0.4)
	for step_index: int in range(STEP_COUNT):
		var step: MeshInstance3D = MeshInstance3D.new()
		step.name = "StairStep_%02d" % (step_index + 1)
		step.add_to_group("villa_stair_steps")
		var step_mesh: BoxMesh = BoxMesh.new()
		step_mesh.size = Vector3(tread_depth + 0.01, step_rise, width)
		step.mesh = step_mesh
		step.material_override = stair_material
		step.position = Vector3(
			start_x - (float(step_index) + 0.5) * tread_depth,
			(float(step_index) + 0.5) * step_rise,
			z_center
		)
		stair_body.add_child(step)
		var tread: MeshInstance3D = MeshInstance3D.new()
		tread.name = "Tread"
		var tread_mesh: BoxMesh = BoxMesh.new()
		tread_mesh.size = Vector3(tread_depth + NOSING, TREAD_THICKNESS, width + 0.01)
		tread.mesh = tread_mesh
		tread.material_override = tread_material
		tread.position = Vector3(NOSING / 2.0, step_rise / 2.0 + TREAD_THICKNESS / 2.0 - 0.012, 0.0)
		step.add_child(tread)
		var runner_top: MeshInstance3D = MeshInstance3D.new()
		runner_top.name = "RunnerTread"
		var runner_top_mesh: BoxMesh = BoxMesh.new()
		runner_top_mesh.size = Vector3(tread_depth + NOSING, 0.008, runner_width)
		runner_top.mesh = runner_top_mesh
		runner_top.material_override = runner_material
		runner_top.position = tread.position + Vector3(0.0, TREAD_THICKNESS / 2.0 + 0.004, 0.0)
		step.add_child(runner_top)
		var runner_riser: MeshInstance3D = MeshInstance3D.new()
		runner_riser.name = "RunnerRiser"
		var runner_riser_mesh: BoxMesh = BoxMesh.new()
		runner_riser_mesh.size = Vector3(0.008, step_rise - TREAD_THICKNESS + 0.012, runner_width)
		runner_riser.mesh = runner_riser_mesh
		runner_riser.material_override = runner_material
		runner_riser.position = Vector3(tread_depth / 2.0 + 0.009, -TREAD_THICKNESS / 2.0 + 0.006, 0.0)
		step.add_child(runner_riser)
		var rod: MeshInstance3D = MeshInstance3D.new()
		rod.name = "RunnerRod"
		var rod_mesh: CylinderMesh = CylinderMesh.new()
		rod_mesh.top_radius = 0.007
		rod_mesh.bottom_radius = 0.007
		rod_mesh.height = runner_width + 0.08
		rod.mesh = rod_mesh
		rod.material_override = rod_material
		rod.rotation.x = PI / 2.0
		rod.position = Vector3(tread_depth / 2.0 - 0.012, -step_rise / 2.0 + 0.012, 0.0)
		step.add_child(rod)

	# Owner's wish (6 Dec 2026): no hand rails on the staircase itself; the
	# upper-floor guardrail around the stairwell stays. _add_stair_rails is
	# kept in case they are wanted back.
	# Owner's wish (7 Dec 2026): no wall under the stairs; the space under
	# them is open, with a painted sloped underside.
	# The staircase is a piece of the Staircase room in the Home Studio: its
	# risers, treads, runner and rods take other materials there.
	FurniturePlaces.wrap_place(
		self, stair_body.get_index(), "staircase", "staircase", "Staircase", "stair",
		Vector3((start_x + end_x) / 2.0, 0.0, z_center), Vector3(run, rise, width), Vector3(0.0, 0.0, 1.0)
	)
	_add_stair_underside(stair_body, start_x, end_x, low_z, high_z, rise, ramp_basis, ramp_length, stair_material)
	_add_stairwell_header_paint(high_z)


const STAIR_SOFFIT: float = 0.2
## Lowest headroom a player may walk into under the stairs.
const UNDER_STAIR_HEADROOM: float = 1.95


## The open space under the stairs: a painted sloped underside (it hides the
## stepped undersides of the steps) and, where the headroom is too low to
## stand, an invisible block so the player cannot get wedged under the slope.
func _add_stair_underside(
	stair_body: StaticBody3D, start_x: float, end_x: float, low_z: float, high_z: float,
	rise: float, ramp_basis: Basis, ramp_length: float, material: Material
) -> void:
	var run: float = start_x - end_x
	var inner_high_z: float = high_z - float(layout_data["ext_wall_thickness"]) / 2.0
	var soffit: MeshInstance3D = MeshInstance3D.new()
	soffit.name = "StairSoffit"
	soffit.add_to_group("villa_stair_soffit")
	var soffit_mesh: BoxMesh = BoxMesh.new()
	# A little narrower than the steps so its sides never share their plane.
	soffit_mesh.size = Vector3(ramp_length, STAIR_SOFFIT, (high_z - low_z) - 0.012)
	soffit.mesh = soffit_mesh
	soffit.material_override = material
	soffit.transform = Transform3D(
		ramp_basis,
		Vector3((start_x + end_x) / 2.0, rise / 2.0, (low_z + high_z) / 2.0) - ramp_basis.y * (STAIR_SOFFIT / 2.0)
	)
	stair_body.add_child(soffit)

	var cos_angle: float = run / ramp_length
	var low_run: float = (UNDER_STAIR_HEADROOM + STAIR_SOFFIT / cos_angle) * run / rise
	low_run = minf(low_run, run)
	var block: StaticBody3D = StaticBody3D.new()
	block.name = "UnderStairHeadroomBlock"
	block.add_to_group("villa_under_stair")
	add_child(block)
	var hull: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
	var points: PackedVector3Array = PackedVector3Array()
	for z: float in [low_z, inner_high_z]:
		points.append(Vector3(start_x, 0.0, z))
		points.append(Vector3(start_x - low_run, 0.0, z))
		points.append(Vector3(start_x - low_run, UNDER_STAIR_HEADROOM, z))
	hull.points = points
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "CollisionShape3D"
	shape.shape = hull
	block.add_child(shape)


## Over the stairs the upper floor is cut away, so the band between the top of
## the ground-floor wall and the upper wall (the wall header) shows. Paint it
## like the staircase walls so no sandy strip or sky line is seen there.
func _add_stairwell_header_paint(high_z: float) -> void:
	var opening: Rect2 = _stair_headroom_block()
	if opening.size.x <= 0.0:
		return
	var wall_height: float = float(layout_data["wall_height"])
	var bottom: float = wall_height - 0.005
	var top: float = float(layout_data["floor_height"]) + 0.005
	var paint: MeshInstance3D = MeshInstance3D.new()
	paint.name = "RoomPaint_stair_header"
	paint.add_to_group("villa_room_paint")
	paint.set_meta("room_id", "stair")
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(opening.size.x, top - bottom, 0.003)
	paint.mesh = mesh
	paint.material_override = HOUSE_MATERIALS.get_material(str(ROOM_PAINT["stair"]))
	paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(paint)
	var inner_face: float = high_z - float(layout_data["ext_wall_thickness"]) / 2.0
	paint.position = Vector3(opening.get_center().x, (bottom + top) / 2.0, inner_face - 0.006)


const FOOT_RAIL_SETBACK: float = 0.6


func _add_stair_rails(
	parent: StaticBody3D,
	ramp_basis: Basis,
	ramp_center: Vector3,
	ramp_length: float,
	low_z: float,
	high_z: float
) -> void:
	var rail_material: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_trim")
	# The hall-side rails stop below the upper slab, where the upper-floor
	# guardrail takes over; running them to the top made them poke through
	# the upper hall floor next to that guardrail and snag the player.
	var slab_underside: float = float(layout_data["floor_height"]) - 0.25
	var down_slope: float = absf(ramp_basis.x.y)
	for side_z: float in [low_z, high_z]:
		var z_offset: Vector3 = Vector3(0.0, 0.0, side_z - (low_z + high_z) / 2.0)
		# Along-ramp coordinate u: +ramp_length/2 at the foot, -ramp_length/2 at the top.
		var top_u: float = -ramp_length / 2.0
		if is_equal_approx(side_z, low_z):
			var highest_centre_y: float = slab_underside - 0.95 * ramp_basis.y.y - 0.05
			top_u = maxf(top_u, (ramp_center.y - highest_centre_y) / down_slope)
		# The rails stop just above the second step: a box rail running to
		# the very foot would hang out past the first step at hip height
		# (its end is cut square to the slope) and stop a player walking up.
		var bottom_u: float = ramp_length / 2.0 - FOOT_RAIL_SETBACK
		var length: float = bottom_u - top_u
		var centre_u: float = (top_u + bottom_u) / 2.0
		for rail_height: float in [0.55, 0.95]:
			var rail: StaticBody3D = _add_box_body(
				"StairRail",
				ramp_center + ramp_basis.x * centre_u + ramp_basis.y * rail_height + z_offset,
				ramp_basis,
				Vector3(length, 0.07, 0.07),
				rail_material,
				"villa_stair_railings"
			)
			rail.reparent(parent, true)
		if is_equal_approx(side_z, low_z):
			# Newel post at the foot, where the hall-side rails begin.
			# Set just inside the stair edge so it never stands out into the hall.
			var foot_base: Vector3 = ramp_center + ramp_basis.x * bottom_u + ramp_basis.y * 0.06 + z_offset + Vector3(0.0, 0.0, 0.05)
			var foot_post: StaticBody3D = _add_box_body(
				"StairFootNewelPost",
				foot_base + Vector3.UP * 0.45,
				Basis.IDENTITY,
				Vector3(0.09, 1.2, 0.09),
				rail_material,
				"villa_stair_railings"
			)
			foot_post.reparent(parent, true)
		if top_u > -ramp_length / 2.0:
			var post_base: Vector3 = ramp_center + ramp_basis.x * top_u + ramp_basis.y * 0.06 + z_offset
			var post: StaticBody3D = _add_box_body(
				"StairNewelPost",
				post_base + Vector3.UP * 0.52,
				Basis.IDENTITY,
				Vector3(0.09, 1.04, 0.09),
				rail_material,
				"villa_stair_railings"
			)
			post.reparent(parent, true)


func _build_balcony_railings() -> void:
	var rooms: Array = layout_data["rooms"]["1"]
	var balcony: Dictionary = {}
	for room_variant: Variant in rooms:
		var room: Dictionary = room_variant
		if str(room["id"]) == "balcony":
			balcony = room
			break
	if balcony.is_empty():
		push_error("Villa layout is missing its upper-floor balcony bounds.")
		return
	var floor_y: float = float(layout_data["floor_height"])
	var x0: float = float(balcony["x0"])
	var x1: float = float(balcony["x1"])
	var z0: float = float(balcony["y0"])
	var z1: float = float(balcony["y1"])
	var material: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_trim")
	_add_guardrail("BalconyOuterRail", Vector3(x0, floor_y, z0), Vector3(x1, floor_y, z0), material)
	_add_guardrail("BalconyWestRail", Vector3(x0, floor_y, z0), Vector3(x0, floor_y, z1), material)
	_add_guardrail("BalconyEastRail", Vector3(x1, floor_y, z0), Vector3(x1, floor_y, z1), material)


# Upper-floor guardrails around the open stairwell void: the north edge
# (facing the upper hall) and the east edge (above the low part of the stair).
# The west edge stays open because it is the top landing; the south edge is the
# exterior wall.
func _build_stairwell_guardrails() -> void:
	var void_room: Dictionary = {}
	for room_variant: Variant in layout_data["rooms"]["1"]:
		var room: Dictionary = room_variant
		if str(room["id"]) == "void":
			void_room = room
			break
	if void_room.is_empty():
		return
	var floor_y: float = float(layout_data["floor_height"])
	var x0: float = float(void_room["x0"])
	var x1: float = float(void_room["x1"])
	var z0: float = float(void_room["y0"])
	var z1: float = float(void_room["y1"])
	var exterior_inset: float = float(layout_data["ext_wall_thickness"]) / 2.0
	var material: StandardMaterial3D = HOUSE_MATERIALS.get_material("wood_trim")
	# The rails stand fully on the floor: their void-side face is flush with
	# the edge of the opening (half a rail back from the edge line), so
	# nothing hangs over the drop.
	var half: float = GUARDRAIL_THICKNESS / 2.0
	_add_guardrail("StairwellNorthRail", Vector3(x0 + half, floor_y, z0 - half), Vector3(x1 + half, floor_y, z0 - half), material)
	_add_guardrail(
		"StairwellEastRail",
		Vector3(x1 + half, floor_y, z0 - half),
		Vector3(x1 + half, floor_y, z1 - exterior_inset - half),
		material
	)


const GUARDRAIL_THICKNESS: float = 0.08


func _add_guardrail(
	rail_name: String,
	start: Vector3,
	end: Vector3,
	material: StandardMaterial3D
) -> void:
	var horizontal: Vector3 = end - start
	var length: float = Vector2(horizontal.x, horizontal.z).length()
	if length <= 0.01:
		return
	var along_x: bool = absf(horizontal.x) >= absf(horizontal.z)
	var rail_thickness: float = GUARDRAIL_THICKNESS
	var midpoint: Vector3 = (start + end) / 2.0
	var size: Vector3 = (
		Vector3(length, rail_thickness, rail_thickness)
		if along_x
		else Vector3(rail_thickness, rail_thickness, length)
	)
	var post_count: int = maxi(2, ceili(length / 0.8) + 1)
	for post_index: int in range(post_count):
		var fraction: float = float(post_index) / float(post_count - 1)
		var post_position: Vector3 = start.lerp(end, fraction)
		_add_box_body(
			"%s_Post_%02d" % [rail_name, post_index],
			post_position + Vector3.UP * 0.48,
			Basis.IDENTITY,
			Vector3(rail_thickness, 0.96, rail_thickness),
			material,
			"villa_safety_railings"
		)
	_add_box_body(
		rail_name,
		midpoint + Vector3.UP * 0.92,
		Basis.IDENTITY,
		size,
		material,
		"villa_safety_railings"
	)


func _add_box_body(
	body_name: String,
	position: Vector3,
	body_basis: Basis,
	size: Vector3,
	material: StandardMaterial3D,
	group_name: String
) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = body_name
	body.transform = Transform3D(body_basis, position)
	body.add_to_group(group_name)
	add_child(body)
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = "MeshInstance3D"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = material
	body.add_child(mesh_node)
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return body


func _is_number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))
