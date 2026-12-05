extends Node3D
## Finish showroom: lays wall finishes out as wall panels and floor finishes as
## floor slabs, lit like a villa room, and saves screenshots page by page.
## Run windowed:
##   godot --path . --scene res://tools/finish_showroom.tscn -- <output folder> [walls|floors|all] [per_page]
## Never saves game data.

const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
const HOUSE_MATERIALS: GDScript = preload("res://scripts/house/house_materials.gd")
const COLUMNS: int = 5

var _camera: Camera3D


func _ready() -> void:
	SessionManager.session_restore_enabled = false
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("finish_showroom")
	var which: String = args[1] if args.size() > 1 else "all"
	var per_page: int = int(args[2]) if args.size() > 2 else 10
	# Walls stand up, so a wall page is a single row.
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1600, 900)
	_build_stage()
	FINISH_LIBRARY.ensure_loaded()
	for surface: String in ["walls", "floors"]:
		if which != "all" and which != surface:
			continue
		var list: Array[Dictionary] = FINISH_LIBRARY.walls() if surface == "walls" else FINISH_LIBRARY.floors()
		var page: int = 0
		var size: int = mini(per_page, COLUMNS) if surface == "walls" else per_page
		for start: int in range(0, list.size(), size):
			var chunk: Array[Dictionary] = list.slice(start, mini(start + size, list.size()))
			print("%s page %d: %s" % [surface, page, ", ".join(chunk.map(func(e: Dictionary) -> String: return str(e["id"])))])
			await _shoot(chunk, surface, out_dir.path_join("%s_%02d.jpg" % [surface, page]))
			page += 1
	get_tree().quit()


func _build_stage() -> void:
	var env: WorldEnvironment = WorldEnvironment.new()
	env.environment = load("res://scenes/main/world_environment.tres")
	add_child(env)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation = Vector3(-0.6, -2.5 + PI, 0.0)
	sun.light_energy = 0.45
	sun.light_color = Color(1, 0.76, 0.52)
	sun.shadow_enabled = true
	add_child(sun)
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.name = "RoomLamp"
	lamp.light_color = Color(1.0, 0.82, 0.62)
	lamp.omni_range = 14.0
	lamp.light_energy = 1.3
	add_child(lamp)
	_camera = Camera3D.new()
	_camera.fov = 40.0
	add_child(_camera)
	_camera.make_current()


func _shoot(chunk: Array[Dictionary], surface: String, path: String) -> void:
	var holder: Node3D = Node3D.new()
	add_child(holder)
	var cell: float = 1.7
	var rows: int = int(ceil(float(chunk.size()) / COLUMNS))
	for i: int in chunk.size():
		var entry: Dictionary = chunk[i]
		var col: int = i % COLUMNS
		var row: int = i / COLUMNS
		var origin: Vector3 = Vector3((col - (COLUMNS - 1) / 2.0) * cell, 0.0, row * cell * 1.25)
		var material: Material = FINISH_LIBRARY.get_material(str(entry["id"]))
		var wall_mat: Material = material if surface == "walls" else HOUSE_MATERIALS.get_material("paint_living")
		var floor_mat: Material = material if surface == "floors" else HOUSE_MATERIALS.get_material("wood_floor")
		# Wall panel 1.5 m wide and 1.6 m tall (the wainscot rail sits at 0.95 m).
		# Floor pages leave the walls out so every slab stays in view.
		if surface == "walls":
			_add_box(holder, origin + Vector3(0.0, 0.8, -0.55), Vector3(1.5, 1.6, 0.04), wall_mat)
		_add_box(holder, origin + Vector3(0.0, -0.02, 0.1), Vector3(1.5, 0.04, 1.3), floor_mat)
		var label: Label3D = Label3D.new()
		label.text = str(entry["name"])
		label.pixel_size = 0.0022
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(0.12, 0.1, 0.08)
		label.outline_modulate = Color(1, 1, 1, 0.9)
		label.outline_size = 10
		label.font_size = 40
		label.position = origin + Vector3(0.0, 0.08, 0.85)
		holder.add_child(label)
	var depth: float = (rows - 1) * cell * 1.25
	var centre: Vector3 = Vector3(0.0, 0.5, depth / 2.0)
	var lamp: OmniLight3D = get_node("RoomLamp") as OmniLight3D
	lamp.position = centre + Vector3(0.0, 3.0, 3.5)
	var dist: float = maxf(COLUMNS * cell * 0.5, depth * 0.9 + 3.0) / tan(deg_to_rad(_camera.fov / 2.0)) * 0.62
	var tilt: Vector3 = Vector3(0.0, 0.62, 1.0) if surface == "walls" else Vector3(0.0, 1.5, 1.0)
	_camera.global_position = centre + tilt.normalized() * dist
	_camera.look_at(centre, Vector3.UP)
	for i: int in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.save_jpg(path, 0.88)
	print("saved ", path)
	holder.queue_free()
	await get_tree().process_frame


func _add_box(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> void:
	var node: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	parent.add_child(node)
	node.position = position
