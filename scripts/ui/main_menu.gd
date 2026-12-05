extends Control

const HOMES_PANEL_SCRIPT = preload("res://scripts/ui/homes_panel.gd")
const MENU_BACKDROP_SCRIPT = preload("res://scripts/ui/menu_backdrop.gd")

var _homes_panel: HomesPanel
var _character_screen: CharacterScreen


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	AudioManager.start_background_music()
	if DisplayServer.get_name() != "headless":
		var backdrop: Control = MENU_BACKDROP_SCRIPT.new()
		add_child(backdrop)
		move_child(backdrop, $Background.get_index() + 1)
	UIManager.register_settings_panel($SettingsPanel)
	UIManager.register_account_panel($AccountPanel)
	_homes_panel = HOMES_PANEL_SCRIPT.new()
	add_child(_homes_panel)
	# Keep settings and account dialogs drawn above the homes screen.
	move_child(_homes_panel, $SettingsPanel.get_index())
	_homes_panel.back_requested.connect(_show_menu)
	_character_screen = CharacterScreen.new()
	add_child(_character_screen)
	move_child(_character_screen, $SettingsPanel.get_index())
	_character_screen.back_requested.connect(_show_menu)
	var character_button: Button = Button.new()
	character_button.name = "CharacterButton"
	character_button.text = "Choose Character"
	character_button.custom_minimum_size = Vector2(0, 44)
	character_button.pressed.connect(_show_characters)
	var contents: VBoxContainer = $CenterContainer/MenuPanel/MenuContents
	contents.add_child(character_button)
	contents.move_child(character_button, $CenterContainer/MenuPanel/MenuContents/HomesButton.get_index() + 1)
	$CenterContainer/MenuPanel/MenuContents/HomesButton.pressed.connect(_show_homes)
	$CenterContainer/MenuPanel/MenuContents/SettingsButton.pressed.connect(UIManager.open_settings)
	$CenterContainer/MenuPanel/MenuContents/AccountButton.pressed.connect(UIManager.open_account_panel)
	$CenterContainer/MenuPanel/MenuContents/QuitButton.pressed.connect(get_tree().quit)


func _exit_tree() -> void:
	UIManager.unregister_settings_panel($SettingsPanel)
	UIManager.unregister_account_panel($AccountPanel)


func get_homes_panel() -> HomesPanel:
	return _homes_panel


func _show_homes() -> void:
	$CenterContainer.visible = false
	_homes_panel.open_panel()


func get_character_screen() -> CharacterScreen:
	return _character_screen


func _show_characters() -> void:
	$CenterContainer.visible = false
	_character_screen.open_screen()


func _show_menu() -> void:
	_homes_panel.close_panel()
	_character_screen.close_screen()
	$CenterContainer.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (_homes_panel.visible or _character_screen.visible) and not UIManager.is_account_panel_open() and not UIManager.is_settings_open():
		_show_menu()
		get_viewport().set_input_as_handled()
