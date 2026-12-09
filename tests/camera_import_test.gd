extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []
var _memory_file_snapshot: Dictionary
var _memory_backup_snapshot: Dictionary
var _memory_temp_snapshot: Dictionary
var _media_files_before: Array[String] = []
var _source_image_path: String = "user://cache/camera_import_test.png"
var _created_memory_id: String = ""
var _game: Node
var _camera: PhotoCamera
var _player: PlayerController
var _interaction: InteractionController
var _memory_ui: MemoryUI
## The house as built (no saved furniture or finishes): the player's own
## choices must not stand between the test and the camera.
const TEST_DIR: String = "user://cache/camera_import_test"
var _saved_files: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	_memory_file_snapshot = _snapshot_file(SaveManager.DATA_FILE)
	_memory_backup_snapshot = _snapshot_file(SaveManager.DATA_FILE + ".bak")
	_memory_temp_snapshot = _snapshot_file(SaveManager.DATA_FILE + ".tmp")
	if (
		not bool(_memory_file_snapshot["readable"])
		or not bool(_memory_backup_snapshot["readable"])
		or not bool(_memory_temp_snapshot["readable"])
		or not SaveManager._memory_store_writable
	):
		push_error("Could not safely preserve the local memory store; aborting camera import tests.")
		get_tree().quit(1)
		return

	_saved_files = [SaveManager._furniture_file, SaveManager._object_materials_file, SaveManager._decor_file]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR.path_join(file_name)))
	SaveManager._furniture_file = TEST_DIR.path_join("furniture_choices.json")
	SaveManager._object_materials_file = TEST_DIR.path_join("object_materials.json")
	SaveManager._decor_file = TEST_DIR.path_join("decor.json")
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	SaveManager._load_room_finishes()
	_media_files_before = _media_file_names()
	var image_directory_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("user://cache")
	)
	_check(image_directory_error == OK, "Could not create the isolated camera image directory.")
	if image_directory_error != OK:
		await _finish()
		return
	var source_image: Image = Image.create(32, 24, false, Image.FORMAT_RGBA8)
	source_image.fill(Color(0.82, 0.47, 0.28, 1.0))
	var source_image_error: Error = source_image.save_png(_source_image_path)
	_check(source_image_error == OK, "Could not create the valid camera import image.")
	if source_image_error != OK:
		await _finish()
		return

	_game = GAME_SCENE.instantiate()
	get_tree().root.add_child(_game)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_player = _game.get_node("Player")
	_interaction = _player.get_node("Camera3D/InteractionController")
	_memory_ui = _game.get_node("MemoryUI")
	_camera = _game.get_node("House/LivingRoom/PhotoCamera")
	var carry: PhotoCarryController = _player.photo_carry_controller
	var original_memory_count: int = SaveManager.get_all_memories().size()
	var initial_media_files: Array[String] = _media_file_names()

	# Stand on the ground floor 2.5 m south of the camera.
	_player.global_position = Vector3(_camera.global_position.x, 0.05, _camera.global_position.z + 2.5)
	var aim_direction: Vector3 = _player.camera.global_position.direction_to(_camera.global_position)
	_player.rotation.y = atan2(-aim_direction.x, -aim_direction.z)
	_player.camera.rotation.x = asin(aim_direction.y)
	# Let the physics server see the moved player before casting the ray.
	await get_tree().physics_frame
	_interaction._process(0.0)
	_check(
		_interaction.current_target == _camera,
		"The living-room camera should be targetable through the existing interaction ray; hit: %s"
		% str(_interaction.ray_cast.get_collider())
	)
	var interact_event: InputEventAction = InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	_interaction._unhandled_input(interact_event)
	_check(UIManager.is_camera_import_open(), "Interacting with the camera should open the image picker.")
	_check(
		_memory_ui._file_dialog.visible,
		"The camera should open the existing MemoryUI FileDialog."
	)
	_check(
		Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE,
		"The cursor should be visible while the picker is open."
	)
	_player.velocity = Vector3(3.0, 2.0, -4.0)
	_player._physics_process(1.0 / 60.0)
	_check(
		_player.velocity == Vector3.ZERO,
		"Player movement and velocity should be blocked while the picker is open."
	)
	_interaction.current_target = _camera
	_interaction._process(0.0)
	_check(
		_interaction.current_target == null,
		"Gameplay targeting should be disabled while the picker is open."
	)
	_interaction._unhandled_input(interact_event)
	_check(
		UIManager.is_camera_import_open(),
		"Gameplay interaction input should not dismiss or activate targets while the picker is open."
	)

	var pause_event: InputEventAction = InputEventAction.new()
	pause_event.action = "pause"
	pause_event.pressed = true
	AppManager._unhandled_input(pause_event)
	_check(not UIManager.is_camera_import_open(), "Cancelling should close camera import mode.")
	_check(
		SaveManager.get_all_memories().size() == original_memory_count
		and _media_file_names() == initial_media_files,
		"Cancel should create neither a memory nor a copied image."
	)
	if DisplayServer.get_name() != "headless":
		_check(
			Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED,
			"Cancel should restore gameplay mouse capture."
		)

	_camera.interact(_interaction)
	_memory_ui._file_dialog.hide()
	_memory_ui._on_image_selected("user://cache/missing_camera_image.png")
	_check(
		not carry.is_carrying()
		and SaveManager.get_all_memories().size() == original_memory_count
		and _media_file_names() == initial_media_files,
		"An invalid import should not create a record or start carrying."
	)
	_check(
		_interaction.interaction_hud.is_panel_open
		and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE,
		"Import errors should be reported with the cursor available."
	)
	_interaction.interaction_hud.close_panel()

	_camera.interact(_interaction)
	_memory_ui._file_dialog.hide()
	_memory_ui._on_image_selected(_source_image_path)
	_check(not UIManager.is_camera_import_open(), "Successful selection should close camera import mode.")
	_check(
		carry.is_carrying(),
		"Successful import should start carrying the new memory. Import status: %s"
		% _interaction.interaction_hud.message.text
	)
	if carry.is_carrying():
		_created_memory_id = carry.carried_memory_id
		var imported: MemoryRecord = SaveManager.get_memory(_created_memory_id)
		_check(imported != null, "Successful import should create a memory record.")
		if imported != null:
			_check(imported.frame_id == "", "Camera import must not assign a prepared frame.")
			_check(imported.image_ref.begins_with("local://"), "The imported image should use managed local storage.")
			_check(
				FileAccess.file_exists(
					SaveManager.MEDIA_DIRECTORY.path_join(imported.image_ref.trim_prefix("local://"))
				),
				"The selected image should be copied by SaveManager."
			)
	if DisplayServer.get_name() != "headless":
		_check(
			Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED,
			"Successful import should restore gameplay mouse capture."
		)

	var count_while_carrying: int = SaveManager.get_all_memories().size()
	_camera.interact(_interaction)
	_check(
		not UIManager.is_camera_import_open()
		and SaveManager.get_all_memories().size() == count_while_carrying,
		"Interacting with the camera while carrying must not open another import or create a memory."
	)
	_check(
		_interaction.interaction_hud.is_panel_open,
		"An attempt to import while carrying should explain why it was blocked."
	)
	_interaction.interaction_hud.close_panel()

	await _finish()


func _finish() -> void:
	if is_instance_valid(_player):
		_player.photo_carry_controller.clear_carry()
	if _created_memory_id != "" and SaveManager.get_memory(_created_memory_id) != null:
		var delete_result: Dictionary = SaveManager.delete_memory(_created_memory_id)
		if delete_result.has("error"):
			_failures.append("Could not remove the camera import test record: %s" % delete_result["error"])
	if FileAccess.file_exists(_source_image_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_source_image_path))
	if is_instance_valid(_game):
		_game.queue_free()
		await get_tree().process_frame
	_restore_file(SaveManager.DATA_FILE, _memory_file_snapshot)
	_restore_file(SaveManager.DATA_FILE + ".bak", _memory_backup_snapshot)
	_restore_file(SaveManager.DATA_FILE + ".tmp", _memory_temp_snapshot)
	SaveManager._load_memories()
	if not _saved_files.is_empty():
		SaveManager._furniture_file = _saved_files[0]
		SaveManager._object_materials_file = _saved_files[1]
		SaveManager._decor_file = _saved_files[2]
		SaveManager._load_furniture_choices()
		SaveManager._load_object_materials()
		SaveManager._load_room_finishes()
	if _failures.is_empty():
		print("Camera import tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)


func _snapshot_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "readable": true, "text": ""}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"exists": true, "readable": false, "text": ""}
	var text: String = file.get_as_text()
	file.close()
	return {"exists": true, "readable": true, "text": text}


func _restore_file(path: String, snapshot: Dictionary) -> void:
	if not bool(snapshot.get("readable", false)):
		return
	if not bool(snapshot.get("exists", false)):
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_failures.append("Could not restore a local memory file after camera import testing.")
		return
	file.store_string(str(snapshot["text"]))
	file.flush()
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		_failures.append("Could not finish restoring a local memory file after camera import testing.")


func _media_file_names() -> Array[String]:
	var result: Array[String] = []
	var directory: DirAccess = DirAccess.open(SaveManager.MEDIA_DIRECTORY)
	if directory == null:
		return result
	for file_name: String in directory.get_files():
		result.append(file_name)
	result.sort()
	return result
