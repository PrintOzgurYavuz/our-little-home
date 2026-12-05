extends Node3D
## Renders both avatars standing and walking, to judge the look.
## Run windowed:
##   godot --path . --scene res://tools/avatar_shot.tscn -- <output folder>

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1280, 720)
	var environment: WorldEnvironment = WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.78, 0.80, 0.76)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.9, 0.88, 0.85)
	environment.environment.ambient_light_energy = 0.55
	environment.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(environment)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 35.0, 0.0)
	sun.shadow_enabled = true
	sun.light_energy = 1.1
	add_child(sun)
	var ground: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(20.0, 20.0)
	ground.mesh = plane
	var ground_material: StandardMaterial3D = StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.62, 0.56, 0.47)
	ground.material_override = ground_material
	add_child(ground)
	var female: Avatar = Avatar.new("female")
	female.position = Vector3(-0.45, 0.0, 0.0)
	add_child(female)
	var male: Avatar = Avatar.new("male")
	male.position = Vector3(0.45, 0.0, 0.0)
	add_child(male)
	var camera: Camera3D = Camera3D.new()
	camera.fov = 40.0
	add_child(camera)
	camera.make_current()
	var shots: Array = [
		["front", Vector3(0.0, 1.1, -3.6), 0.0, 0.0],
		["face", Vector3(0.0, 1.55, -1.5), 0.0, 0.0],
		["three_quarter", Vector3(-2.6, 1.3, -2.6), 0.0, 0.0],
		["side_walk", Vector3(-3.6, 1.1, 0.0), 4.5, 0.25],
		["back", Vector3(0.0, 1.3, 3.6), 0.0, 0.0],
		["walk_front", Vector3(0.0, 1.1, -3.6), 4.5, 0.6],
	]
	for shot: Array in shots:
		female.set_motion(float(shot[2]), true)
		male.set_motion(float(shot[2]), true)
		camera.global_position = shot[1]
		camera.look_at(Vector3(0.0, 1.5 if shot[0] == "face" else 0.9, 0.0), Vector3.UP)
		var wait_time: float = 0.5 + float(shot[3])
		var end: int = Time.get_ticks_msec() + int(wait_time * 1000.0)
		while Time.get_ticks_msec() < end:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("avatar_%s.jpg" % shot[0]), 0.88)
		print("saved ", shot[0])
	get_tree().quit()
