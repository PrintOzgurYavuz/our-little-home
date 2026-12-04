extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	preload("res://tests/test_frame_fixture.gd").add_living_room_frames(game)
	await get_tree().process_frame
	await get_tree().process_frame

	var memory_ui: MemoryUI = game.get_node("MemoryUI")
	var close_button: Button = memory_ui._library_close_button
	_check(is_instance_valid(close_button), "The library close button should exist.")
	if is_instance_valid(close_button):
		_check(close_button.is_inside_tree(), "The library close button should be in the scene tree.")

	var memories_button: Button = game.get_node(
		"PauseMenu/CenterContainer/PausePanel/PauseContents/MemoriesButton"
	)
	AppManager.set_paused(true)
	memories_button.pressed.emit()
	_check(memory_ui.is_open, "Selecting Memory Shelf should open the library.")
	_check(
		Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE,
		"Opening the library from pause should keep the cursor visible."
	)
	if is_instance_valid(close_button):
		close_button.pressed.emit()
	await get_tree().process_frame
	_check(not memory_ui.is_open, "The library close button should close the UI.")
	_check(
		AppManager.is_paused and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE,
		"Closing the library should preserve pause and leave the cursor visible."
	)
	AppManager.set_paused(false)
	_check(
		_mouse_captured_or_headless(),
		"Resuming after closing the library should recapture the mouse."
	)

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	memory_ui.open_memory_library()
	_check(memory_ui.is_open, "The library should be reusable after closing.")
	UIManager.close_memory_ui()
	await get_tree().process_frame
	_check(not memory_ui.is_open, "The library should close through UIManager.")
	_check(
		_mouse_captured_or_headless(),
		"Closing through UIManager should restore mouse capture."
	)

	game.queue_free()
	await get_tree().process_frame
	if _failures.is_empty():
		print("Memory UI open/close tests passed.")
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error(failure)
	get_tree().quit(1)


## Without a window (headless runs) the OS cannot capture the mouse, so the
## capture checks only count when the test runs in a real window.
func _mouse_captured_or_headless() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	return Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
