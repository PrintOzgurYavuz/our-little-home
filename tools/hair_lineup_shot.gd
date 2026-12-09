extends Node3D
## Every hair style and facial hair of the creator bodies in a row, front
## and back, lit like the game. To judge the hair library. Run windowed:
##   godot --path . --scene res://tools/hair_lineup_shot.tscn -- <output folder>

const SPACING: float = 0.62


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	get_window().size = Vector2i(1800, 560)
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
	add_child(sun)
	var rows: Array = [
		["woman", "hair", ["long_layers", "lob", "pixie", "curly_long", "ponytail", "bun"], "none"],
		["man", "hair", ["buzz", "crew", "undercut", "slick_back", "man_bun", "curly_top"], "none"],
		["man", "beard", ["stubble", "short", "boxed", "full", "goatee", "moustache", "sideburns"], "short"],
	]
	var camera: Camera3D = Camera3D.new()
	camera.fov = 24.0
	add_child(camera)
	camera.make_current()
	var colours: Array[String] = ["#3d2417", "#dbb266", "#120d0a", "#7a3a22"]
	for row_index: int in rows.size():
		var row: Array = rows[row_index]
		var made: Array[Node3D] = []
		var styles: Array = row[2]
		for i: int in styles.size():
			var look: Dictionary = CharacterLook.default_look(str(row[0]))
			look["colours"]["hair"] = colours[i % colours.size()]
			if str(row[1]) == "hair":
				look["hair"] = styles[i]
			else:
				look["hair"] = "crew"
				look["beard"] = styles[i]
			var model: Node3D = (load(CharacterLook.scene_path(str(row[0]))) as PackedScene).instantiate()
			add_child(model)
			CharacterLook.apply(model, look)
			model.position = Vector3((i - (styles.size() - 1) * 0.5) * SPACING, 0.0, 0.0)
			made.append(model)
		for view: String in ["front", "back", "side"]:
			for model: Node3D in made:
				model.rotation.y = 0.0 if view == "front" else (PI if view == "back" else PI / 2.0)
			camera.global_position = Vector3(0.0, 1.5, 6.5)
			camera.look_at(Vector3(0.0, 1.45, 0.0), Vector3.UP)
			for f: int in 8:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("hair_%d_%s.jpg" % [row_index, view]), 0.9)
		for model: Node3D in made:
			model.queue_free()
	print("saved hair lineup")
	get_tree().quit()
