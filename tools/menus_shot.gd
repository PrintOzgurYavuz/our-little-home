extends Node
## Screenshots of the Memory Shelf gallery and the Letters list (pause menu)
## in the real game. Only looks; saves nothing. Run windowed:
##   godot --path . --scene res://tools/menus_shot.tscn -- <output folder>

func _ready() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 30:
		await get_tree().process_frame
	AppManager.set_paused(true)
	game.get_node("PauseMenu/CenterContainer/PausePanel/PauseContents/MemoriesButton").pressed.emit()
	await _shot(out_dir, "memory_gallery")
	UIManager.close_memory_ui()
	await get_tree().process_frame
	game.get_node("PauseMenu/CenterContainer/PausePanel/PauseContents/LettersButton").pressed.emit()
	await _shot(out_dir, "letters_titles")
	get_tree().quit()


func _shot(out_dir: String, shot_name: String) -> void:
	for i: int in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join(shot_name + ".png"))
	print("saved ", shot_name)
