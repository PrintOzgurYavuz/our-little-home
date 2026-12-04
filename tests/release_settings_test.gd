extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const MAIN_MENU_SCENE: PackedScene = preload("res://scenes/main/main_menu.tscn")
const TEST_STORE: String = "user://cache/release_store_recovery_test.json"

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting release settings and recovery tests.")
	var settings_file_before: Dictionary = _snapshot_file(SaveManager.SETTINGS_FILE)
	var settings_backup_before: Dictionary = _snapshot_file(SaveManager.SETTINGS_FILE + ".bak")
	_check(AudioServer.get_bus_index(&"Music") >= 0, "A music audio bus should be available.")
	_check(AudioServer.get_bus_index(&"Ambience") >= 0, "An ambience audio bus should be available.")
	_check(AudioServer.get_bus_index(&"SFX") >= 0, "An effects audio bus should be available.")
	_check(
		ProjectSettings.get_setting("gui/theme/custom") == "res://assets/themes/cozy_theme.tres",
		"The shared cozy theme should be configured project-wide."
	)

	var original_settings: Dictionary = SaveManager.get_user_settings()
	var changed_settings: Dictionary = original_settings.duplicate(true)
	changed_settings["mouse_sensitivity"] = 0.0031
	changed_settings["master_volume"] = 0.65
	changed_settings["music_volume"] = 0.42
	changed_settings["sfx_volume"] = 0.53
	changed_settings["audio_muted"] = true
	var save_result: Dictionary = SaveManager.save_user_settings(changed_settings)
	_check(not save_result.has("error"), "Valid settings should save.")
	SaveManager._load_user_settings()
	var reloaded: Dictionary = SaveManager.get_user_settings()
	for setting_name: String in changed_settings:
		_check(
			reloaded.get(setting_name) == changed_settings[setting_name],
			"Setting '%s' should survive a reload." % setting_name
		)
	var invalid_settings: Dictionary = changed_settings.duplicate(true)
	invalid_settings["music_volume"] = 1.5
	_check(
		SaveManager.save_user_settings(invalid_settings).has("error"),
		"Out-of-range settings should be rejected."
	)
	AudioManager.apply_settings(changed_settings)
	_check(
		AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Master")),
		"The mute preference should apply to the master audio bus."
	)
	_check(
		is_equal_approx(
			AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"SFX")),
			linear_to_db(float(changed_settings["sfx_volume"]))
		),
		"The SFX volume slider value should reach its bus."
	)
	var memory_writable_before: bool = SaveManager._memory_store_writable
	SaveManager._memory_store_writable = false
	_check(
		SaveManager.create_memory("Read-only check", "", "", 0, "", "").has("error"),
		"Memory changes should be refused when the store is not safely writable."
	)
	SaveManager._memory_store_writable = memory_writable_before
	var letters_writable_before: bool = SaveManager._letter_store_writable
	SaveManager._letter_store_writable = false
	_check(
		SaveManager.create_letter("Read-only check", "Body", "regular").has("error"),
		"Letter changes should be refused when the store is not safely writable."
	)
	SaveManager._letter_store_writable = letters_writable_before
	var cache_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("user://cache")
	)
	_check(cache_error == OK, "A temporary recovery-test directory should be available.")
	_remove_test_store_files()
	var first_store: String = SaveManager._write_document_store(
		TEST_STORE,
		{"schema_version": 1, "records": [{"id": "preserved"}]},
		"test"
	)
	var second_store: String = SaveManager._write_document_store(
		TEST_STORE,
		{"schema_version": 1, "records": [{"id": "newer"}]},
		"test"
	)
	_check(first_store == "" and second_store == "", "Atomic test stores should write successfully.")
	var malformed_file: FileAccess = FileAccess.open(TEST_STORE, FileAccess.WRITE)
	_check(malformed_file != null, "The malformed-store test file should open.")
	if malformed_file != null:
		malformed_file.store_string("{ malformed JSON")
		malformed_file.close()
	var recovered: Dictionary = SaveManager._read_store_with_backup(TEST_STORE, "records", "test")
	_check(bool(recovered.get("ok", false)), "A valid backup should load when the primary file is malformed.")
	_check(not bool(recovered.get("writable", true)), "Recovered data should remain read-only until reviewed.")
	_check(
		FileAccess.file_exists(TEST_STORE) and FileAccess.file_exists(TEST_STORE + ".bak"),
		"Recovery must preserve both the malformed primary and its valid backup."
	)
	if bool(recovered.get("ok", false)):
		var recovered_records: Array = recovered["records"]
		_check(
			recovered_records.size() == 1 and str(recovered_records[0].get("id", "")) == "preserved",
			"The last valid copy should be selected for recovery."
		)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_STORE + ".bak"))
	var unrecoverable: Dictionary = SaveManager._read_store_with_backup(TEST_STORE, "records", "test")
	_check(
		not bool(unrecoverable.get("ok", false)) and str(unrecoverable.get("error", "")) != "",
		"Malformed stores without a valid backup should return a clear error."
	)
	_check(
		FileAccess.file_exists(TEST_STORE),
		"The unrecoverable primary file must not be deleted or replaced."
	)
	_remove_test_store_files()

	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame
	var player: PlayerController = game.get_node("Player")
	_check(
		is_equal_approx(player.mouse_sensitivity, SaveManager.get_setting_float("mouse_sensitivity", 0.002)),
		"The player should use the saved mouse sensitivity."
	)
	AppManager.set_paused(true)
	UIManager.open_settings()
	_check(UIManager.is_settings_open(), "Settings should open from the paused game.")
	var settings_panel: SettingsPanel = game.get_node("SettingsPanel")
	settings_panel._sensitivity_slider.value = 0.0041
	await get_tree().create_timer(0.5).timeout
	_check(
		is_equal_approx(player.mouse_sensitivity, 0.0041),
		"Changing the settings UI should update player mouse sensitivity immediately."
	)
	_check(
		is_equal_approx(SaveManager.get_setting_float("mouse_sensitivity", 0.002), 0.0041),
		"Changing settings in the UI should persist after its save delay."
	)
	_check(UIManager.close_topmost_overlay(), "Escape-style close should dismiss the settings overlay first.")
	await get_tree().create_timer(0.2).timeout
	_check(not UIManager.is_settings_open(), "Settings should be closed after handling Escape.")
	_check(AppManager.is_paused, "Closing settings should leave the pause menu open.")
	AppManager.set_paused(false)
	game.queue_free()
	await get_tree().process_frame

	var menu: Node = MAIN_MENU_SCENE.instantiate()
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	var settings_button: Button = menu.get_node("CenterContainer/MenuPanel/MenuContents/SettingsButton")
	settings_button.pressed.emit()
	_check(UIManager.is_settings_open(), "The main menu Settings button should open the shared panel.")
	UIManager.close_topmost_overlay()
	await get_tree().create_timer(0.2).timeout
	_check(not UIManager.is_settings_open(), "Main menu settings should close cleanly.")
	menu.queue_free()
	await get_tree().process_frame

	_restore_file(SaveManager.SETTINGS_FILE, settings_file_before)
	_restore_file(SaveManager.SETTINGS_FILE + ".bak", settings_backup_before)
	SaveManager._load_user_settings()
	var restored_settings: Dictionary = SaveManager.get_user_settings()
	for setting_name: String in ["mouse_sensitivity", "master_volume", "music_volume", "sfx_volume"]:
		_check(
			is_equal_approx(
				float(restored_settings[setting_name]),
				float(original_settings[setting_name])
			),
			"Setting '%s' should be restored after the test." % setting_name
		)
	_check(
		restored_settings["audio_muted"] == original_settings["audio_muted"],
		"The mute setting should be restored after the test."
	)
	AudioManager.apply_settings(restored_settings)

	if _failures.is_empty():
		print("Release settings and recovery tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Release settings and recovery tests failed with %d error(s)." % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _remove_test_store_files() -> void:
	for path: String in [TEST_STORE, TEST_STORE + ".bak", TEST_STORE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _snapshot_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "text": ""}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"exists": false, "text": ""}
	var text: String = file.get_as_text()
	file.close()
	return {"exists": true, "text": text}


func _restore_file(path: String, snapshot: Dictionary) -> void:
	if not bool(snapshot.get("exists", false)):
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_check(false, "Could not restore the test's original settings file.")
		return
	file.store_string(str(snapshot["text"]))
	file.flush()
	var error: Error = file.get_error()
	file.close()
	_check(error == OK, "Could not finish restoring a settings file after the test.")


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
