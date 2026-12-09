extends Node
## Each bedroom's wardrobe from the room, closed and with its doors open.
## Run windowed:
##   godot --path . --scene res://tools/wardrobe_doors_shot.tscn -- <output folder>


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 10:
		await get_tree().process_frame
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	player.set_physics_process(false)
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	for place_id: String in ["wardrobe_master", "wardrobe_girl", "wardrobe_boy"]:
		var node: Node3D = places.place_node(place_id)
		var frame: Node3D = node.find_child("WardrobeFrame", true, false) as Node3D
		if frame == null:
			print("NO FRAME ", place_id)
			continue
		var size: Vector3 = frame.get_meta("wardrobe_size")
		var front: Vector3 = frame.global_basis.z.normalized()
		var centre: Vector3 = frame.global_transform * Vector3(0.0, size.y * 0.5, 0.0)
		var side: Vector3 = front.cross(Vector3.UP).normalized()
		var camera: Camera3D = Camera3D.new()
		camera.fov = 70.0
		add_child(camera)
		camera.global_position = centre + front * (2.6 if size.x > 2.0 else 1.75) + side * 0.4 + Vector3.UP * 0.1
		camera.look_at(centre, Vector3.UP)
		player.global_position = centre + front * 6.0 + Vector3.DOWN * size.y * 0.5
		camera.make_current()
		await _shot(out, "%s_closed" % place_id)
		var screen: WardrobeScreen = UIManager.open_wardrobe(node)
		await screen.opened
		if is_instance_valid(screen.preview):
			screen.preview.visible = false
		camera.make_current()
		await _shot(out, "%s_open" % place_id)
		screen.close()
		await screen.closed
		camera.queue_free()
	print("saved wardrobe doors")
	get_tree().quit()


func _shot(out: String, name: String) -> void:
	for i: int in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.88)
