extends RefCounted
## Framed paintings, posters, the hall mirror and the living-room TV from the
## layout's "artworks" list. Each piece has a thin collision box on layer 3
## (value 4) so the photo placement query (mask 5) refuses photos on top of
## it; the player (mask 1) never touches it.
##
## Each piece is also a furniture place (kind wall_art, the TV tv_screen), so
## the Home Studio can hang another picture, mirror or clock there. The place
## is the piece's own body, turned to face the room: its footprint and back
## are in that turned space (width, height, depth; back = -Z, the wall).
##
## Entry: {id, floor, axis ("x" = wall line x = fixed, "y" = line y = fixed),
## fixed, normal (+1/-1, the side the art faces), along (centre along the
## wall), y (centre height above the floor), w, h, art, frame}.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const ART_DIR: String = "res://assets/art/"
const BLOCKER_LAYER: int = 4
const FRAME_BORDER: Dictionary = {"gold": 0.06, "wood": 0.045, "black": 0.03, "white": 0.035, "tv": 0.018}
const FRAME_MATERIAL: Dictionary = {"gold": "gold", "wood": "wood_trim", "black": "frame_black", "white": "white_paint", "tv": "frame_black"}

static var _art_materials: Dictionary = {}


func build(parent: Node3D, layout_data: Dictionary) -> void:
	if parent.get_node_or_null("VillaArtworks") != null or not layout_data.get("artworks") is Array:
		return
	var root: Node3D = Node3D.new()
	root.name = "VillaArtworks"
	parent.add_child(root)
	var floor_height: float = float(layout_data.get("floor_height", 3.0))
	for entry_variant: Variant in layout_data["artworks"]:
		if not entry_variant is Dictionary:
			continue
		var entry: Dictionary = entry_variant
		var thickness: float = _wall_thickness(layout_data, entry)
		_build_piece(root, entry, floor_height, thickness)
	if parent.is_inside_tree():
		parent.get_tree().call_group.call_deferred(FurniturePlaces.GROUP, "collect_places")


func _wall_thickness(layout_data: Dictionary, entry: Dictionary) -> float:
	var walls: Array = (layout_data.get("walls", {}) as Dictionary).get(str(int(entry["floor"])), [])
	var fixed: float = float(entry["fixed"])
	var along: float = float(entry["along"])
	for wall: Dictionary in walls:
		var from: Array = wall["from"]
		var to: Array = wall["to"]
		var on_line: bool
		var span: Vector2
		if str(entry["axis"]) == "x":
			on_line = is_equal_approx(float(from[0]), fixed) and is_equal_approx(float(to[0]), fixed)
			span = Vector2(minf(float(from[1]), float(to[1])), maxf(float(from[1]), float(to[1])))
		else:
			on_line = is_equal_approx(float(from[1]), fixed) and is_equal_approx(float(to[1]), fixed)
			span = Vector2(minf(float(from[0]), float(to[0])), maxf(float(from[0]), float(to[0])))
		if on_line and along >= span.x and along <= span.y:
			return float(wall.get("thickness", 0.15))
	return float(layout_data.get("int_wall_thickness", 0.15))


func _build_piece(root: Node3D, entry: Dictionary, floor_height: float, thickness: float) -> void:
	var art: String = str(entry["art"])
	var frame: String = str(entry.get("frame", "wood"))
	var width: float = float(entry["w"])
	var height: float = float(entry["h"])
	var normal: float = signf(float(entry["normal"]))
	var depth: float = 0.05 if frame == "tv" else 0.035
	var face: float = float(entry["fixed"]) + normal * (thickness / 2.0 + depth / 2.0 + 0.002)
	var body: StaticBody3D = StaticBody3D.new()
	body.name = str(entry["id"])
	body.add_to_group("villa_artworks")
	body.set_meta("art", art)
	body.collision_layer = BLOCKER_LAYER
	body.collision_mask = 0
	var center_y: float = float(int(entry["floor"])) * floor_height + float(entry["y"])
	if str(entry["axis"]) == "x":
		body.position = Vector3(face, center_y, float(entry["along"]))
		body.rotation.y = PI / 2.0 * normal
	else:
		body.position = Vector3(float(entry["along"]), center_y, face)
		body.rotation.y = 0.0 if normal > 0.0 else PI
	root.add_child(body)

	var border: float = float(FRAME_BORDER.get(frame, 0.04))
	_part(body, "Frame", Vector3.ZERO, Vector3(width, height, depth), HOUSE_MATERIALS.get_material(str(FRAME_MATERIAL.get(frame, "wood_trim"))))
	var inner: Vector2 = Vector2(width - border * 2.0, height - border * 2.0)
	if frame == "white" and art != "mirror":
		# Passe-partout between the frame and the print.
		_part(body, "Mat", Vector3(0.0, 0.0, depth / 2.0 + 0.001), Vector3(inner.x, inner.y, 0.002), HOUSE_MATERIALS.get_material("linen"))
		inner -= Vector2(0.06, 0.06)
	var canvas_material: StandardMaterial3D
	match art:
		"tv":
			canvas_material = HOUSE_MATERIALS.get_material("tv_screen")
		"mirror":
			canvas_material = HOUSE_MATERIALS.get_material("mirror")
		_:
			canvas_material = _art_material(art)
	var canvas: MeshInstance3D = MeshInstance3D.new()
	canvas.name = "Canvas"
	var quad: QuadMesh = QuadMesh.new()
	quad.size = inner
	canvas.mesh = quad
	canvas.material_override = canvas_material
	canvas.position = Vector3(0.0, 0.0, depth / 2.0 + 0.003)
	canvas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(canvas)
	if art == "tv":
		_part(body, "PowerLight", Vector3(width * 0.42, -height / 2.0 + 0.008, depth / 2.0 + 0.004), Vector3(0.012, 0.006, 0.004), HOUSE_MATERIALS.get_material("lamp_glow"))

	for child: Node in body.get_children():
		if child is MeshInstance3D:
			child.set_meta("furniture_part", "base")
	var piece_id: String = str(entry["id"])
	var parts: PackedStringArray = piece_id.split("_")
	# Save keys are lower case; the layout ids start with a capital (A01_...).
	body.set_meta("place_id", piece_id.to_lower())
	body.set_meta("place_kind", "tv_screen" if art == "tv" else "wall_art")
	body.set_meta("place_name", "Television" if art == "tv" else ("Mirror" if art == "mirror" else "Picture (%s)" % art.replace("_", " ")))
	body.set_meta("place_room", parts[1] if parts.size() > 2 else "")
	body.set_meta("footprint", Vector3(width, height, depth))
	body.set_meta("back_direction", Vector3(0.0, 0.0, -1.0))
	body.add_to_group(FurniturePlaces.PLACE_GROUP)

	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(width, height, depth + 0.02)
	collision.shape = shape
	body.add_child(collision)


func _part(parent: Node3D, part_name: String, center: Vector3, size: Vector3, material: Material) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = material
	mesh_node.position = center
	mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_node)


## Printed art: the generated PNG on a QuadMesh (UV 0..1 over the face).
static func _art_material(art: String) -> StandardMaterial3D:
	if _art_materials.has(art):
		return _art_materials[art]
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.roughness = 0.75
	var path: String = ART_DIR + art + ".png"
	var texture: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	if texture == null:
		push_warning("Artwork image missing: %s (using a plain canvas)." % path)
		material.albedo_color = Color(0.85, 0.8, 0.72)
	else:
		material.albedo_texture = texture
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_art_materials[art] = material
	return material
