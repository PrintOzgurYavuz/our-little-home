extends Node
## One first-person screenshot with a furniture place previewing a model
## (nothing is saved).
##   godot --path . --scene res://tools/place_preview_shot.tscn -- <file.jpg> <place_id> <asset_id|list> x y z yaw_deg pitch_deg

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 10:
		await get_tree().process_frame
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	if args[2] == "list":
		print("candidates ", places.candidates(args[1]))
		get_tree().quit()
		return
	if args[2] != "original":
		print("preview ", places.preview(args[1], args[2]))
		print("top ", places._top_surface(places.place_node(args[1])), " fill ", places._last_top_fill)
	else:
		print("preview ", places.preview(args[1], FurniturePlaces.ORIGINAL))
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	player.set_physics_process(false)
	player.global_position = Vector3(float(args[3]), float(args[4]), float(args[5]))
	player.rotation.y = deg_to_rad(float(args[6]))
	player.camera.rotation.x = deg_to_rad(float(args[7]))
	for i: int in 30:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(args[0], 0.9)
	print("saved ", args[0])
	places.discard_preview()
	get_tree().quit()
