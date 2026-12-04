extends Node

const MAIN_MENU_SCENE: String = "res://scenes/main/main_menu.tscn"
const GAME_SCENE: String = "res://scenes/main/game.tscn"

var is_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("pause"):
		return
	if UIManager.close_topmost_overlay():
		get_viewport().set_input_as_handled()
		return

	var current_scene: Node = get_tree().current_scene
	if not is_paused and (
		current_scene == null or current_scene.scene_file_path != GAME_SCENE
	):
		return

	toggle_pause()
	get_viewport().set_input_as_handled()


## F11: switch between fullscreen (the default) and a normal window.
func toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN 			or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func start_game() -> void:
	set_paused(false)
	_change_scene(GAME_SCENE)


func return_to_menu() -> void:
	set_paused(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_change_scene(MAIN_MENU_SCENE)


func toggle_pause() -> void:
	set_paused(not is_paused)


func set_paused(paused: bool) -> void:
	is_paused = paused
	get_tree().paused = paused
	Input.set_mouse_mode(
		Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	)
	UIManager.set_pause_menu_visible(paused)


func _change_scene(scene_path: String) -> void:
	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Could not change scene to '%s' (error %d)." % [scene_path, error])
