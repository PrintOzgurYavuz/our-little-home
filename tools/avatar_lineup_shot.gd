extends Node3D
## Every character side by side: front, faces up close, back, three-quarter,
## and walking. To judge the look of all of them at once. Run windowed:
##   godot --path . --scene res://tools/avatar_lineup_shot.tscn -- <output folder>

const SPACING: float = 0.75


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1600, 720)
	var environment: WorldEnvironment = WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.80, 0.82, 0.78)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.9, 0.88, 0.85)
	environment.environment.ambient_light_energy = 0.6
	environment.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(environment)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, -20.0, 0.0)
	sun.shadow_enabled = true
	sun.light_energy = 0.9
	add_child(sun)
	var ground: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(30.0, 30.0)
	ground.mesh = plane
	var ground_material: StandardMaterial3D = StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.62, 0.56, 0.47)
	ground.material_override = ground_material
	add_child(ground)
	var avatars: Array[Avatar] = []
	var count: int = Avatar.KINDS.size()
	for i: int in count:
		var avatar: Avatar = Avatar.new(Avatar.KINDS[i])
		avatar.position = Vector3((i - (count - 1) * 0.5) * SPACING, 0.0, 0.0)
		add_child(avatar)
		avatars.append(avatar)
	var camera: Camera3D = Camera3D.new()
	camera.fov = 34.0
	add_child(camera)
	camera.make_current()
	var width: float = (count - 1) * SPACING
	# [name, camera position, look at, speed, extra wait, turn]
	var shots: Array = [
		["lineup_front", Vector3(0.0, 1.1, -11.5), Vector3(0.0, 0.95, 0.0), 0.0, 0.0, 0.0],
		["lineup_back", Vector3(0.0, 1.2, 11.5), Vector3(0.0, 1.0, 0.0), 0.0, 0.0, 0.0],
		["lineup_three_quarter", Vector3(-6.0, 1.6, -9.0), Vector3(0.0, 1.0, 0.0), 0.0, 0.0, 0.0],
		["faces_left", Vector3(-width * 0.5 + SPACING * 1.5, 1.62, -3.2), Vector3(-width * 0.5 + SPACING * 1.5, 1.6, 0.0), 0.0, 0.0, 0.0],
		["faces_right", Vector3(width * 0.5 - SPACING * 2.0, 1.62, -3.6), Vector3(width * 0.5 - SPACING * 2.0, 1.6, 0.0), 0.0, 0.0, 0.0],
		["lineup_side", Vector3(0.0, 1.1, -11.5), Vector3(0.0, 0.95, 0.0), 0.0, 0.0, PI / 2.0],
		["lineup_walk", Vector3(0.0, 1.1, -11.5), Vector3(0.0, 0.95, 0.0), 1.4, 0.5, 0.0],
	]
	for shot: Array in shots:
		for avatar: Avatar in avatars:
			avatar.rotation.y = float(shot[5])
			avatar.set_motion(float(shot[3]), true)
		camera.global_position = shot[1]
		camera.look_at(shot[2], Vector3.UP)
		var end: int = Time.get_ticks_msec() + int((0.6 + float(shot[4])) * 1000.0)
		while Time.get_ticks_msec() < end:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("%s.jpg" % shot[0]), 0.9)
		print("saved ", shot[0])
	get_tree().quit()
