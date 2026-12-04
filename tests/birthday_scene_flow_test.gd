extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	reparent(get_tree().root)
	get_tree().current_scene = null
	call_deferred("_run")


func _run() -> void:
	AppManager.start_game()
	await get_tree().process_frame
	await get_tree().process_frame
	if get_tree().current_scene == null or get_tree().current_scene.scene_file_path != AppManager.GAME_SCENE:
		push_error("The birthday experience could not enter the game scene.")
		get_tree().quit(1)
		return

	var ending: BirthdayEndingUI = get_tree().current_scene.get_node("BirthdayEndingUI")
	ending.open_ending()
	var menu_button: Button = ending.get_node("CenterContainer/BirthdayCard/BirthdayContents/Buttons/MainMenuButton")
	menu_button.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	if get_tree().current_scene == null or get_tree().current_scene.scene_file_path != AppManager.MAIN_MENU_SCENE:
		push_error("The birthday experience did not return to the main menu.")
		get_tree().quit(1)
		return

	AppManager.start_game()
	await get_tree().process_frame
	await get_tree().process_frame
	if get_tree().current_scene == null or get_tree().current_scene.scene_file_path != AppManager.GAME_SCENE:
		push_error("The main menu could not start the game after the birthday ending.")
		get_tree().quit(1)
		return
	print("Birthday scene transition tests passed.")
	get_tree().quit(0)
