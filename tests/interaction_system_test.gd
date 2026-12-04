extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting interaction system tests.")
	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	preload("res://tests/test_frame_fixture.gd").add_living_room_frames(game)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var player: CharacterBody3D = game.get_node("Player")
	var camera: Camera3D = player.get_node("Camera3D")
	var controller: InteractionController = camera.get_node("InteractionController")
	var hud: InteractionHUD = controller.interaction_hud
	var first_frame: PhotoFrame = game.get_node("House/LivingRoom/living_frame_01")
	var second_frame: PhotoFrame = game.get_node("House/LivingRoom/living_frame_02")

	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	_aim_at(player, first_frame.global_position + Vector3(2.0, 0.0, 0.0), first_frame.global_position)
	await _refresh_target(controller)
	_check(
		controller.current_target is PhotoFrame,
		"Looking at a photo frame should target its photo interactable."
	)
	_check(hud.prompt.visible, "A targeted interactable should show its prompt.")
	_check(hud.prompt_label.text.begins_with("Add a memory") or hud.prompt_label.text.begins_with("View "), "The photo frame should show its current memory state.")

	first_frame = controller.current_target as PhotoFrame
	if first_frame != null:
		controller._unhandled_input(_interact_key())
		_check(UIManager.is_photo_viewer_open(), "Pressing E should open the photo viewer.")
		controller._unhandled_input(_interact_key(true))
		_check(UIManager.is_photo_viewer_open(), "A repeated key event must not close the photo viewer.")
		controller._unhandled_input(_interact_key())
		_check(not UIManager.is_photo_viewer_open(), "Pressing E again should close the photo viewer.")

	_aim_at(player, second_frame.global_position + Vector3(2.0, 0.0, 0.0), second_frame.global_position)
	await _refresh_target(controller)
	_check(
		controller.current_target is PhotoFrame and controller.current_target != first_frame,
		"A second reusable photo frame should be independently targetable."
	)
	controller._unhandled_input(_interact_key())
	_check(UIManager.is_photo_viewer_open(), "The second photo frame should open the viewer.")
	controller._unhandled_input(_interact_key())

	camera.rotation.y += PI / 2.0
	await _refresh_target(controller)
	_check(controller.current_target == null, "Looking away should clear the current target.")
	_check(not hud.prompt.visible, "Looking away should hide the interaction prompt.")
	_aim_at(player, first_frame.global_position + Vector3(4.0, 0.0, 0.0), first_frame.global_position)
	await _refresh_target(controller)
	_check(controller.current_target == null, "Targets beyond interaction range must not be detected.")

	_aim_at(player, first_frame.global_position + Vector3(2.0, 0.0, 0.0), first_frame.global_position)
	await _refresh_target(controller)
	var availability_target: PhotoFrame = controller.current_target as PhotoFrame
	if availability_target != null:
		availability_target.can_interact = false
		await _refresh_target(controller)
		_check(controller.current_target == null, "Unavailable interactables must not remain targeted.")
		_check(not hud.prompt.visible, "Unavailable interactables must hide their prompt.")
		availability_target.can_interact = true
		await _refresh_target(controller)
	else:
		_check(false, "A photo frame should be targetable before checking availability.")

	_aim_at(player, second_frame.global_position + Vector3(2.0, 0.0, 0.0), second_frame.global_position)
	await _refresh_target(controller)
	var removable_target: Interactable = controller.current_target
	if removable_target != null:
		removable_target.queue_free()
		await _refresh_target(controller)
		_check(controller.current_target == null, "Removing a target should safely clear it.")

	_aim_at(player, Vector3(2.0, 0.15, 2.0), Vector3(0.0, 1.0, 2.0))
	await _refresh_target(controller)
	var wall_hit: Object = controller.ray_cast.get_collider()
	var hit_house_wall: bool = (
		wall_hit is StaticBody3D
		and (wall_hit as StaticBody3D).name.begins_with("VillaWall_03")
	)
	_check(
		controller.current_target == null and hit_house_wall,
		"The house wall collision must block interaction through the wall."
	)

	_aim_at(player, first_frame.global_position + Vector3(2.0, 0.0, 0.0), first_frame.global_position)
	await _refresh_target(controller)
	_check(
		controller.current_target is PhotoFrame,
		"Returning inside the room should restore interactable detection."
	)

	if is_instance_valid(controller.current_target):
		controller.current_target.interact(controller)
	AppManager.set_paused(true)
	controller._process(0.0)
	_check(not hud.prompt.visible, "Pausing should hide the interaction prompt.")
	_check(not hud.is_panel_open, "Pausing should close an open interaction panel.")
	_check(game.get_node("PauseMenu").visible, "The existing pause menu should still open.")
	AppManager.set_paused(false)
	_check(not game.get_node("PauseMenu").visible, "Resuming should hide the pause menu.")

	if _failures.is_empty():
		print("Interaction system tests passed.")
		game.queue_free()
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error(failure)
	print("Interaction system tests failed with %d error(s)." % _failures.size())
	game.queue_free()
	get_tree().quit(1)


func _refresh_target(controller: InteractionController) -> void:
	await get_tree().physics_frame
	controller._process(0.0)


func _aim_at(player: CharacterBody3D, position: Vector3, target: Vector3) -> void:
	var camera: Camera3D = player.get_node("Camera3D")
	# Place the camera (not the feet) at the requested point, so the villa's
	# upper-floor slab never sits between the eye and a ground-floor target.
	player.global_position = position - Vector3(0.0, camera.position.y, 0.0)
	camera.rotation.y = 0.0
	var direction: Vector3 = camera.global_position.direction_to(target)
	player.rotation.y = atan2(-direction.x, -direction.z)
	camera.rotation.x = asin(clampf(direction.y, -1.0, 1.0))


func _interact_key(is_echo: bool = false) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	event.echo = is_echo
	return event


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
