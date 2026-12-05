extends CanvasLayer

var _sync_label: Label


func _ready() -> void:
	$CenterContainer/PausePanel/PauseContents/ResumeButton.pressed.connect(_resume)
	$CenterContainer/PausePanel/PauseContents/MainMenuButton.pressed.connect(AppManager.return_to_menu)
	$CenterContainer/PausePanel/PauseContents/MemoriesButton.pressed.connect(UIManager.open_memory_library)
	$CenterContainer/PausePanel/PauseContents/LettersButton.pressed.connect(UIManager.open_letter_mailbox)
	$CenterContainer/PausePanel/PauseContents/SettingsButton.pressed.connect(UIManager.open_settings)
	_build_decorate_button()
	_build_sync_row()
	SyncManager.sync_status_changed.connect(_refresh_sync)
	_refresh_sync()


func _exit_tree() -> void:
	if SyncManager.sync_status_changed.is_connected(_refresh_sync):
		SyncManager.sync_status_changed.disconnect(_refresh_sync)


## Decorate sits under Letters: pick wall and floor finishes for each room.
func _build_decorate_button() -> void:
	var contents: VBoxContainer = $CenterContainer/PausePanel/PauseContents
	var button: Button = Button.new()
	button.name = "DecorateButton"
	button.text = "Decorate"
	button.custom_minimum_size = Vector2(0, 44)
	button.pressed.connect(UIManager.open_decorate)
	contents.add_child(button)
	contents.move_child(button, $CenterContainer/PausePanel/PauseContents/LettersButton.get_index() + 1)
	# Furnish sits under Decorate: choose the furniture at each place.
	var furnish: Button = Button.new()
	furnish.name = "FurnishButton"
	furnish.text = "Furnish"
	furnish.custom_minimum_size = Vector2(0, 44)
	furnish.pressed.connect(UIManager.open_furnish)
	contents.add_child(furnish)
	contents.move_child(furnish, button.get_index() + 1)


func _resume() -> void:
	AppManager.set_paused(false)


## Shared homes only: one quiet line about the sync. Syncing itself is
## automatic (right after every change and every few seconds).
func _build_sync_row() -> void:
	var contents: VBoxContainer = $CenterContainer/PausePanel/PauseContents
	_sync_label = Label.new()
	_sync_label.name = "SyncStatusLabel"
	_sync_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sync_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sync_label.custom_minimum_size.x = 280
	_sync_label.add_theme_font_size_override("font_size", 13)
	_sync_label.modulate = Color(1, 1, 1, 0.75)
	contents.add_child(_sync_label)
	contents.move_child(_sync_label, 1)


func _refresh_sync() -> void:
	var shared: bool = SyncManager.get_home_id() != ""
	_sync_label.visible = shared
	if not shared:
		return
	match SyncManager.status:
		"syncing":
			_sync_label.text = "Syncing with your shared home..."
		"offline":
			_sync_label.text = "Offline. %s" % _waiting_text("Your changes are safe here and will be sent later.")
		"error":
			_sync_label.text = "Sync problem: %s" % SyncManager.detail
		_:
			_sync_label.text = _waiting_text("Everything is in sync%s." % (" (last at %s)" % SyncManager.last_synced_at if SyncManager.last_synced_at != "" else ""))


func _waiting_text(fallback: String) -> String:
	if SyncManager.pending_count > 0:
		return "%d change(s) waiting to be sent." % SyncManager.pending_count
	return fallback
