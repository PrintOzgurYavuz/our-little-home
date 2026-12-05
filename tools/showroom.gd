extends Node3D
## Showroom: lays the Blender asset library out on a lit floor with the game's own
## environment and saves screenshots page by page, so models can be judged in Godot.
## Run windowed:
##   godot --path . --scene res://tools/showroom.tscn -- <output folder> [filter] [per_page]
## filter: a category, a family, an id prefix, or "all" (default). Never saves game data.

const MANIFEST_PATH: String = "res://assets/models/asset_library.json"
const HOUSE_MATERIALS: GDScript = preload("res://scripts/house/house_materials.gd")
const COLUMNS: int = 4

var _camera: Camera3D


func _ready() -> void:
	SessionManager.session_restore_enabled = false
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("showroom")
	var filter: String = args[1] if args.size() > 1 else "all"
	var per_page: int = int(args[2]) if args.size() > 2 else 8
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1600, 900)
	_build_stage()
	var assets: Array = _load_assets(filter)
	print("showroom: %d assets for filter '%s'" % [assets.size(), filter])
	var page: int = 0
	for chunk: Array in _paginate(assets, per_page):
		print("page %d: %s" % [page, ", ".join(chunk.map(func(e: Dictionary) -> String: return str(e["id"])))])
		await _shoot_page(chunk, out_dir.path_join("%s_%02d.jpg" % [filter, page]))
		page += 1
	get_tree().quit()


## Pages never mix categories, and a new page starts when sizes jump a lot,
## so small things are not lost beside a wardrobe.
func _paginate(assets: Array, per_page: int) -> Array:
	var pages: Array = []
	var current: Array = []
	var smallest: float = 0.0
	for entry: Dictionary in assets:
		var size: float = _footprint(entry)
		if not current.is_empty():
			var full: bool = current.size() >= per_page
			var other_category: bool = current[0]["category"] != entry["category"]
			if full or other_category or size > smallest * 2.2:
				pages.append(current)
				current = []
		if current.is_empty():
			smallest = size
		current.append(entry)
	if not current.is_empty():
		pages.append(current)
	return pages


func _footprint(entry: Dictionary) -> float:
	var s: Array = entry.get("size_m", [1, 1, 1])
	return maxf(0.15, maxf(float(s[0]), maxf(float(s[1]), float(s[2]))))


func _load_assets(filter: String) -> Array:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	var out: Array = []
	for entry_variant: Variant in data.get("assets", []):
		var entry: Dictionary = entry_variant
		var asset_id: String = str(entry.get("id", ""))
		if filter == "all" or filter in [entry.get("category"), entry.get("family"), entry.get("style"), entry.get("type")] or asset_id.begins_with(filter):
			out.append(entry)
	# Group by category, then by size, so a page holds things of a similar scale.
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["category"] != b["category"]:
			return str(a["category"]) < str(b["category"])
		var sa: Array = a.get("size_m", [1, 1, 1])
		var sb: Array = b.get("size_m", [1, 1, 1])
		var ma: float = maxf(float(sa[0]), maxf(float(sa[1]), float(sa[2])))
		var mb: float = maxf(float(sb[0]), maxf(float(sb[1]), float(sb[2])))
		if not is_equal_approx(ma, mb):
			return ma < mb
		return str(a["id"]) < str(b["id"]))
	return out


func _build_stage() -> void:
	var env: WorldEnvironment = WorldEnvironment.new()
	env.environment = load("res://scenes/main/world_environment.tres")
	add_child(env)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	# Same low warm sun as scenes/house/house.tscn.
	sun.rotation = Vector3(-0.38, -2.5 + PI, 0.0)
	sun.light_energy = 0.45  # indoors the walls block most of the low sun
	sun.light_color = Color(1, 0.76, 0.52)
	sun.shadow_enabled = true
	add_child(sun)
	var fill: OmniLight3D = OmniLight3D.new()
	# Like a villa room lamp (scripts/house/villa_lighting.gd), moved with the camera.
	fill.name = "RoomLamp"
	fill.light_color = Color(1.0, 0.82, 0.62)
	fill.omni_range = 7.5
	fill.light_energy = 1.1
	add_child(fill)
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(80.0, 80.0)
	floor_mesh.mesh = plane
	floor_mesh.material_override = HOUSE_MATERIALS.get_material("wood_floor")
	add_child(floor_mesh)
	var wall: MeshInstance3D = MeshInstance3D.new()
	var wall_box: BoxMesh = BoxMesh.new()
	wall_box.size = Vector3(80.0, 12.0, 0.2)
	wall.mesh = wall_box
	wall.position = Vector3(0.0, 6.0, -1.0)
	wall.material_override = HOUSE_MATERIALS.get_material("paint_living")
	wall.name = "BackWall"
	add_child(wall)
	_camera = Camera3D.new()
	_camera.fov = 38.0
	add_child(_camera)
	_camera.make_current()


func _shoot_page(chunk: Array, path: String) -> void:
	var holder: Node3D = Node3D.new()
	add_child(holder)
	var cell: float = 0.3
	var tallest: float = 0.15
	for entry: Dictionary in chunk:
		var s: Array = entry.get("size_m", [1, 1, 1])
		cell = maxf(cell, maxf(float(s[0]), float(s[1])) * 1.3 + 0.1)
		tallest = maxf(tallest, float(s[2]))
	var rows: int = int(ceil(float(chunk.size()) / COLUMNS))
	var cols: int = mini(COLUMNS, chunk.size())
	for i: int in chunk.size():
		var entry: Dictionary = chunk[i]
		var scene: PackedScene = load(str(entry["res_path"])) as PackedScene
		if scene == null:
			push_error("showroom: could not load %s" % entry["res_path"])
			continue
		var model: Node3D = scene.instantiate() as Node3D
		var col: int = i % COLUMNS
		var row: int = i / COLUMNS
		model.position = Vector3((col - (cols - 1) / 2.0) * cell, 0.0, row * cell * 1.05)
		holder.add_child(model)
		var label: Label3D = Label3D.new()
		label.text = str(entry["id"])
		label.pixel_size = 0.0018 * cell
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(0.15, 0.12, 0.1)
		label.outline_modulate = Color(1, 1, 1, 0.8)
		label.position = model.position + Vector3(0.0, 0.02, cell * 0.45)
		holder.add_child(label)
	var width: float = cols * cell
	var depth: float = rows * cell * 1.05
	var centre: Vector3 = Vector3(0.0, tallest * 0.35, (rows - 1) * cell * 1.05 / 2.0)
	var extent: float = maxf(width * 0.25, maxf(depth * 0.5, tallest * 0.7))
	var dist: float = extent / tan(deg_to_rad(_camera.fov / 2.0))
	var lamp: OmniLight3D = get_node("RoomLamp") as OmniLight3D
	lamp.omni_range = maxf(7.5, dist * 1.6)
	lamp.position = centre + Vector3(0.0, tallest + 1.2, dist * 0.4)
	var dir: Vector3 = Vector3(0.0, 0.55, 1.0).normalized()
	_camera.global_position = centre + dir * dist
	_camera.look_at(centre, Vector3.UP)
	var back: Node3D = get_node("BackWall") as Node3D
	back.position.z = -cell * 0.75
	for i: int in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.save_jpg(path, 0.85)
	print("saved ", path)
	holder.queue_free()
	await get_tree().process_frame
