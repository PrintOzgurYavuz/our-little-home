extends Node
## One screenshot of the game from a given place and direction (first person,
## real light). Only looks; saves nothing.
##   godot --path . --scene res://tools/view_shot.tscn -- <file.jpg> x y z yaw_deg [pitch_deg]

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 10:
		await get_tree().process_frame
	if args[0] == "where":
		for node: Node in game.find_children(args[1], "", true, false):
			print("node ", node.name, " ", (node as Node3D).global_position if node is Node3D else "")
		get_tree().quit()
		return
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	player.set_physics_process(false)
	player.global_position = Vector3(float(args[1]), float(args[2]), float(args[3]))
	player.rotation.y = deg_to_rad(float(args[4]))
	player.camera.rotation.x = deg_to_rad(float(args[5])) if args.size() > 5 else 0.0
	for i: int in 30:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(args[0], 0.9)
	print("saved ", args[0])
	get_tree().quit()
