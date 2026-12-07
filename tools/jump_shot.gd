extends Node3D
## The jump, frame by frame: one character at five moments of Jump (side
## view, lifted along a jump arc), then the same for HoldJump and a second
## character. To judge the jump animation. Run windowed:
##   godot --path . --scene res://tools/jump_shot.tscn -- <output folder>

const MOMENTS: Array[float] = [0.0, 0.2, 0.42, 0.65, 0.88]
const SPACING: float = 0.9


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
	var camera: Camera3D = Camera3D.new()
	camera.fov = 34.0
	add_child(camera)
	camera.make_current()
	camera.position = Vector3(0.0, 1.3, -9.5)
	camera.look_at(Vector3(0.0, 1.1, 0.0))
	# [file, kind, animation, turn]
	var shots: Array = [
		["jump_side_woman", "female", "Jump", PI / 2.0],
		["jump_side_man", "male", "Jump", PI / 2.0],
		["jump_front_kwame", "kwame", "Jump", 0.0],
		["jump_holding_mei", "mei", "HoldJump", PI / 2.0],
	]
	for shot: Array in shots:
		var avatars: Array[Avatar] = []
		for i: int in MOMENTS.size():
			var avatar: Avatar = Avatar.new(str(shot[1]))
			avatar.set_process(false)
			add_child(avatar)
			avatars.append(avatar)
			var t: float = MOMENTS[i]
			# Height on a jump of 4.5 m/s up (about 1 m at the top).
			var seconds: float = t * 0.92
			avatar.position = Vector3((i - (MOMENTS.size() - 1) * 0.5) * SPACING, maxf(4.5 * seconds - 4.9 * seconds * seconds, 0.0), 0.0)
			avatar.rotation.y = float(shot[3])
		await _frames(2)
		for i: int in avatars.size():
			var player: AnimationPlayer = avatars[i].find_children("*", "AnimationPlayer", true, false).front() as AnimationPlayer
			player.play(str(shot[2]))
			player.seek(MOMENTS[i] * player.current_animation_length, true)
			player.pause()
		await _frames(8)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join(str(shot[0]) + ".jpg"), 0.88)
		print("saved ", shot[0])
		for avatar: Avatar in avatars:
			avatar.queue_free()
		await _frames(2)
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
