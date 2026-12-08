extends Node
## Screenshots of the Christmas Santas in the real villa: the one in the
## front garden and the one stuck in the chimney, from the garden and from
## the street. Only shows; saves nothing. Run windowed:
##   godot --path . --scene res://tools/santa_shot.tscn -- <output folder>

var _out: String


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_out = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	await _frames(10)
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	var camera: Camera3D = Camera3D.new()
	add_child(camera)
	camera.make_current()
	player.global_position = Vector3(7.5, 0.05, 30.0)
	await _frames(60)
	var views: Array = [
		["santa_garden", Vector3(6.0, 1.6, 17.5), Vector3(4.0, 1.0, 14.0)],
		["santa_front", Vector3(3.6, 1.4, 16.4), Vector3(3.6, 1.0, 14.1)],
		["santa_house_from_path", Vector3(7.5, 1.6, 17.0), Vector3(9.5, 4.0, 11.0)],
		["santa_house_from_street", Vector3(8.5, 1.6, 26.0), Vector3(10.0, 5.0, 11.0)],
		["chimney_close", Vector3(14.3, 8.0, 16.0), Vector3(14.3, 8.0, 11.0)],
	]
	for view: Array in views:
		camera.look_at_from_position(view[1], view[2], Vector3.UP)
		await _shot(view[0])
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var path: String = _out.path_join(shot_name + ".jpg")
	get_viewport().get_texture().get_image().save_jpg(path, 0.9)
	print("SHOT ", path)
