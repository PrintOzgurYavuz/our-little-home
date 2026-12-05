extends Node
## Screenshots of the main menu, its "Choose Character" screen and Settings. Saves
## nothing (it only opens the screen). Run windowed:
##   godot --path . --scene res://tools/character_screen_shot.tscn -- <output folder>


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1280, 720)
	var menu: Control = (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await _wait(1.0)
	await _shot(out_dir, "main_menu")
	menu.call("_show_characters")
	await _wait(1.5)
	await _shot(out_dir, "choose_character")
	menu.call("_show_menu")
	UIManager.open_settings()
	await _wait(1.0)
	await _shot(out_dir, "settings_character")
	get_tree().quit()


func _wait(seconds: float) -> void:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame


func _shot(out_dir: String, shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out_dir.path_join(shot_name + ".jpg"), 0.9)
	print("saved ", shot_name)
