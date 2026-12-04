extends CanvasLayer


func _ready() -> void:
	$CenterContainer/PausePanel/PauseContents/ResumeButton.pressed.connect(_resume)
	$CenterContainer/PausePanel/PauseContents/MainMenuButton.pressed.connect(AppManager.return_to_menu)
	$CenterContainer/PausePanel/PauseContents/MemoriesButton.pressed.connect(UIManager.open_memory_library)
	$CenterContainer/PausePanel/PauseContents/LettersButton.pressed.connect(UIManager.open_letter_mailbox)
	$CenterContainer/PausePanel/PauseContents/SettingsButton.pressed.connect(UIManager.open_settings)


func _resume() -> void:
	AppManager.set_paused(false)
