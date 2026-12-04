extends Node
## Renders a few fixed views of the house to PNG files, for checking changes.
## Run windowed: godot --path . --scene res://tools/shot_capture.tscn -- <output folder>
## Reads the device home like the game does but never saves anything.

const SHOTS: Array = [
	["tv_unit", Vector3(2.4, 1.2, 3.75), Vector3(0.4, 0.35, 3.75)],
	["tv_unit_close", Vector3(1.4, 0.8, 3.75), Vector3(0.4, 0.3, 3.75)],
	["under_stair_hall", Vector3(12.0, 1.6, 8.6), Vector3(12.0, 1.0, 11.5)],
	["under_stair_end", Vector3(6.6, 1.6, 10.4), Vector3(9.0, 1.2, 11.8)],
	["stair_top", Vector3(8.0, 4.6, 10.2), Vector3(10.5, 3.2, 11.7)],
]

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	get_window().size = Vector2i(1280, 720)
	for i: int in 10:
		await get_tree().process_frame
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null:
		player.process_mode = Node.PROCESS_MODE_DISABLED
	var camera: Camera3D = Camera3D.new()
	camera.fov = 70.0
	game.add_child(camera)
	var extra: Array = []
	for arg: String in args.slice(1):
		var parts: PackedStringArray = arg.split(",")
		if parts.size() == 7:
			extra.append([parts[0] if false else "extra_%d" % extra.size(), Vector3(float(parts[1]), float(parts[2]), float(parts[3])), Vector3(float(parts[4]), float(parts[5]), float(parts[6]))])
	for shot: Array in SHOTS + extra:
		camera.global_position = shot[1]
		camera.look_at(shot[2], Vector3.UP)
		camera.make_current()
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		image.save_png(out_dir.path_join("%s.png" % shot[0]))
		print("saved ", shot[0])
	get_tree().quit()
