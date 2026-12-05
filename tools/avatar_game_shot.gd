extends Node
## Screenshots of the player's character in the real house: third person
## standing and walking, first person looking down (shadow only), the
## Settings panel and the "new home" screen. Only shows; saves nothing.
## Run windowed:
##   godot --path . --scene res://tools/avatar_game_shot.tscn -- <output folder>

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
	player.set_physics_process(false)
	player.global_position = Vector3(6.0, 0.05, 5.0)
	player.rotation.y = deg_to_rad(40.0)
	player.set_third_person(true)
	await _shot("third_person_living")
	player.avatar.set_motion(4.5, true, Vector3(0.0, 0.0, -1.0))
	await _frames(25)
	await _shot("third_person_walk")
	player.avatar.set_motion(1.4, true, Vector3(1.0, 0.0, 0.0))
	await _frames(40)
	await _shot("third_person_walk_right")
	player.avatar.set_motion(0.0, true)
	var memories: Array[MemoryRecord] = SaveManager.get_all_memories()
	if not memories.is_empty():
		player.photo_carry_controller.start_carry(memories[0].id)
		await _frames(30)
		await _shot("third_person_holding")
		player.avatar.set_motion(1.4, true, Vector3(0.0, 0.0, -1.0))
		await _frames(20)
		await _shot("third_person_holding_walk")
		player.avatar.set_motion(0.0, true)
		player.photo_carry_controller.clear_carry()
	player.avatar.set_kind("male")
	await _frames(20)
	await _shot("third_person_male")
	player.global_position = Vector3(8.0, 0.05, 20.0)
	player.rotation.y = deg_to_rad(180.0)
	await _frames(20)
	await _shot("third_person_garden")
	player.set_third_person(false)
	player.global_position = Vector3(6.0, 0.05, 5.0)
	player.camera.rotation.x = deg_to_rad(-70.0)
	await _frames(10)
	await _shot("first_person_down")
	player.camera.rotation.x = 0.0
	player.avatar.set_kind(SaveManager.get_avatar_kind())
	AppManager.set_paused(true)
	UIManager.open_settings()
	await _frames(30)
	await _shot("settings_panel")
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _frames(6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(_out.path_join(shot_name + ".jpg"), 0.85)
	print("saved ", shot_name)
