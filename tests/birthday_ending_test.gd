extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting birthday ending tests.")
	var configured: BirthdayContent = BirthdayContent.load_from_file()
	_check(configured.title != "", "Configured birthday title should be available.")
	_check(configured.main_message != "", "Configured birthday message should be available.")
	_check(
		configured.main_message.contains("deeply"),
		"The ending should load its personal copy from the content file."
	)
	_check(configured.subtitle != "", "Configured subtitle should be available.")
	_check(configured.dedication != "", "Configured dedication should be available.")
	_check(
		configured.image_path == "" and configured.memory_id == "",
		"The sample ending should work without an optional photo or created memory."
	)

	var missing_fields: BirthdayContent = BirthdayContent.from_dictionary({})
	_check(missing_fields.title == BirthdayContent.FALLBACK_TITLE, "A missing title should use the safe fallback.")
	_check(missing_fields.main_message == BirthdayContent.FALLBACK_MESSAGE, "A missing main message should use the safe fallback.")
	_check(missing_fields.subtitle == "" and missing_fields.dedication == "", "Missing optional text should remain hidden.")
	var blank_fields: BirthdayContent = BirthdayContent.from_dictionary({
		"title": "  ",
		"main_message": "",
		"subtitle": 42,
		"image_path": 42,
	})
	_check(blank_fields.title == BirthdayContent.FALLBACK_TITLE, "Blank titles should use the safe fallback.")
	_check(blank_fields.main_message == BirthdayContent.FALLBACK_MESSAGE, "Blank main text should use the safe fallback.")
	_check(blank_fields.image_path == "", "Invalid optional image values should be ignored.")

	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var player: CharacterBody3D = game.get_node("Player")
	var camera: Camera3D = player.get_node("Camera3D")
	var controller: InteractionController = camera.get_node("InteractionController")
	var trigger: BirthdayEndingTrigger = game.get_node("House/Kitchen/BirthdayEndingTrigger")
	var ending: BirthdayEndingUI = game.get_node("BirthdayEndingUI")

	_check(not ending.is_open, "The birthday moment should not start automatically.")
	# Stand on the kitchen floor, south of the gift on the dining table.
	player.global_position = Vector3(trigger.global_position.x, 0.05, trigger.global_position.z + 1.2)
	player.velocity = Vector3.ZERO
	player.rotation = Vector3.ZERO
	var eye: Vector3 = camera.global_position
	var gift_center: Vector3 = trigger.global_position + Vector3(0.0, 0.3, 0.0)
	camera.rotation = Vector3(-atan2(eye.y - gift_center.y, eye.z - gift_center.z), 0.0, 0.0)
	await _refresh_target(controller)
	_check(
		controller.current_target == trigger,
		"The kitchen birthday gift should be reachable with the interaction ray."
	)
	_check(
		controller.interaction_hud.prompt_label.text == "Open your birthday gift",
		"The trigger should communicate that activation is intentional."
	)
	controller._unhandled_input(_interact_key())
	_check(ending.is_open, "Pressing E while targeting the gift should open the ending.")
	_check(not player.is_physics_processing(), "Player movement should pause during the final presentation.")
	_check(ending._title_label.text == configured.title, "The ending should display the configured title.")
	_check(ending._message_label.text == configured.main_message, "The ending should display the configured message.")
	_check(ending._subtitle_label.text == configured.subtitle, "The ending should display the configured subtitle.")
	_check(ending._dedication_label.text == configured.dedication, "The ending should display the configured dedication.")
	_check(
		not ending._image.visible and not ending._image_fallback.visible,
		"An unconfigured optional image should be omitted cleanly."
	)
	trigger.interact(controller)
	_check(ending.is_open, "Activating the trigger twice should not duplicate the ending.")

	var missing_image: BirthdayContent = BirthdayContent.from_dictionary({
		"title": "A calm moment",
		"main_message": "The text remains even when its optional image is unavailable.",
		"image_path": "res://content/birthday/not-present.png",
	})
	ending._apply_content(missing_image)
	_check(not ending._image.visible, "A missing optional image should not be displayed.")
	_check(ending._image_fallback.visible, "A missing optional image should show a gentle fallback.")
	_check(
		ending._message_label.text == missing_image.main_message,
		"A missing image must not remove the birthday message."
	)
	ending._apply_content(configured)

	controller._unhandled_input(_interact_key())
	_check(ending.is_open, "The ending should be able to reopen after closing begins only once the close completes.")
	await get_tree().create_timer(0.45).timeout
	_check(not ending.is_open, "Pressing E should finish closing the ending.")
	_check(player.is_physics_processing(), "Closing the ending should restore player movement.")

	trigger.interact(controller)
	_check(ending.is_open, "The player may intentionally reopen the ending.")
	var escape: InputEventKey = InputEventKey.new()
	escape.physical_keycode = KEY_ESCAPE
	escape.pressed = true
	AppManager._unhandled_input(escape)
	_check(ending.is_open, "Escape should start the gentle close rather than duplicate or pause the ending.")
	await get_tree().create_timer(0.25).timeout
	_check(not ending.is_open, "Escape should return the player to the house.")
	_check(not AppManager.is_paused, "Dismissing the ending with Escape should not leave the game paused.")

	AppManager.set_paused(true)
	_check(game.get_node("PauseMenu").visible, "The existing pause menu should still open.")
	AppManager.set_paused(false)
	_check(not game.get_node("PauseMenu").visible, "The existing pause menu should still resume.")

	await _finish(game)


func _refresh_target(controller: InteractionController) -> void:
	await get_tree().physics_frame
	controller._process(0.0)


func _interact_key() -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	return event


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)


func _finish(game: Node) -> void:
	AppManager.set_paused(false)
	if UIManager.is_birthday_ending_open():
		game.get_node("BirthdayEndingUI").is_open = false
		game.get_node("BirthdayEndingUI")._restore_player()
		game.get_node("BirthdayEndingUI").hide()
	await get_tree().process_frame
	game.queue_free()
	await get_tree().process_frame
	if _failures.is_empty():
		print("Birthday ending tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Birthday ending tests failed with %d error(s)." % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)
