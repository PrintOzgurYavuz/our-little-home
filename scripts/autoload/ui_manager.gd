extends Node

signal memory_ui_closed
signal letter_ui_closed
signal birthday_ending_closed

var _pause_menu: CanvasLayer
var _memory_ui: MemoryUI
var _letter_ui: LetterUI
var _birthday_ending_ui: BirthdayEndingUI
var _settings_panel: SettingsPanel
var _interaction_hud: InteractionHUD
var _account_panel: Control
var _decorate_panel: DecoratePanel
var _material_panel: MaterialPanel
var _furnish_panel: FurnishPanel


func register_pause_menu(pause_menu: CanvasLayer) -> void:
	_pause_menu = pause_menu
	_pause_menu.visible = AppManager.is_paused


func unregister_pause_menu(pause_menu: CanvasLayer) -> void:
	if _pause_menu == pause_menu:
		_pause_menu = null


func set_pause_menu_visible(visible: bool) -> void:
	if is_instance_valid(_pause_menu):
		_pause_menu.visible = visible


func register_settings_panel(settings_panel: SettingsPanel) -> void:
	_settings_panel = settings_panel


func unregister_settings_panel(settings_panel: SettingsPanel) -> void:
	if _settings_panel == settings_panel:
		_settings_panel = null


func open_settings() -> void:
	close_account_panel()
	if is_instance_valid(_settings_panel):
		_settings_panel.open_panel()


func close_settings() -> void:
	if is_instance_valid(_settings_panel):
		_settings_panel.close_panel()


func is_settings_open() -> bool:
	return is_instance_valid(_settings_panel) and _settings_panel.is_open


func register_decorate_panel(decorate_panel: DecoratePanel) -> void:
	_decorate_panel = decorate_panel


func unregister_decorate_panel(decorate_panel: DecoratePanel) -> void:
	if _decorate_panel == decorate_panel:
		_decorate_panel = null


## Opens Decorate on the room the player stands in.
func open_decorate() -> void:
	if not is_instance_valid(_decorate_panel):
		return
	var start_room: String = ""
	var villa: Node = get_tree().get_first_node_in_group("villa_ground_floor")
	var player: Node = get_tree().get_first_node_in_group("player")
	if villa != null and player is Node3D:
		start_room = preload("res://scripts/house/villa_decor.gd").room_at(villa.get("layout_data"), (player as Node3D).global_position)
	_decorate_panel.open_panel(start_room)


func close_decorate() -> void:
	if is_instance_valid(_decorate_panel):
		_decorate_panel.close_panel()


func is_decorate_open() -> bool:
	return is_instance_valid(_decorate_panel) and _decorate_panel.is_open


func register_material_panel(material_panel: MaterialPanel) -> void:
	_material_panel = material_panel


func unregister_material_panel(material_panel: MaterialPanel) -> void:
	if _material_panel == material_panel:
		_material_panel = null


## Opens the material panel for one customisable object.
func open_material_panel(object: CustomizableObject) -> void:
	if is_instance_valid(_material_panel) and is_instance_valid(object):
		_material_panel.open_for(object)


func close_material_panel() -> void:
	if is_instance_valid(_material_panel):
		_material_panel.close_panel()


func is_material_panel_open() -> bool:
	return is_instance_valid(_material_panel) and _material_panel.is_open


func get_material_panel() -> MaterialPanel:
	return _material_panel if is_instance_valid(_material_panel) else null


func register_furnish_panel(furnish_panel: FurnishPanel) -> void:
	_furnish_panel = furnish_panel


func unregister_furnish_panel(furnish_panel: FurnishPanel) -> void:
	if _furnish_panel == furnish_panel:
		_furnish_panel = null


## Opens Furnish on the room the player stands in.
func open_furnish() -> void:
	if not is_instance_valid(_furnish_panel):
		return
	var start_room: String = ""
	var villa: Node = get_tree().get_first_node_in_group("villa_ground_floor")
	var player: Node = get_tree().get_first_node_in_group("player")
	if villa != null and player is Node3D:
		start_room = preload("res://scripts/house/villa_decor.gd").room_at(villa.get("layout_data"), (player as Node3D).global_position)
	_furnish_panel.open_panel(start_room)


func close_furnish() -> void:
	if is_instance_valid(_furnish_panel):
		_furnish_panel.close_panel()


func is_furnish_open() -> bool:
	return is_instance_valid(_furnish_panel) and _furnish_panel.is_open


var _design_studio: DesignStudio


func register_design_studio(design_studio: DesignStudio) -> void:
	_design_studio = design_studio


func unregister_design_studio(design_studio: DesignStudio) -> void:
	if _design_studio == design_studio:
		_design_studio = null


## Opens the Home Studio (the Study computer), optionally on one furniture place.
func open_design_studio(focus_place: String = "") -> void:
	if is_instance_valid(_design_studio) and not AppManager.is_paused:
		_design_studio.open_studio(focus_place)


func is_design_studio_open() -> bool:
	return is_instance_valid(_design_studio) and _design_studio.is_open


func get_design_studio() -> DesignStudio:
	return _design_studio


func register_account_panel(account_panel: Control) -> void:
	_account_panel = account_panel


func unregister_account_panel(account_panel: Control) -> void:
	if _account_panel == account_panel:
		_account_panel = null


func open_account_panel() -> void:
	close_settings()
	if is_instance_valid(_account_panel):
		_account_panel.call("open_panel")


func close_account_panel() -> void:
	if is_instance_valid(_account_panel) and _account_panel.visible:
		_account_panel.call("close_panel")


func is_account_panel_open() -> bool:
	return is_instance_valid(_account_panel) and _account_panel.visible


func register_interaction_hud(interaction_hud: InteractionHUD) -> void:
	_interaction_hud = interaction_hud


func unregister_interaction_hud(interaction_hud: InteractionHUD) -> void:
	if _interaction_hud == interaction_hud:
		_interaction_hud = null


func close_topmost_overlay() -> bool:
	if is_birthday_ending_open():
		close_birthday_ending()
	elif is_camera_import_open():
		cancel_camera_import()
	elif is_design_studio_open():
		_design_studio.go_back()
	elif is_account_panel_open():
		close_account_panel()
	elif is_decorate_open():
		close_decorate()
	elif is_furnish_open():
		close_furnish()
	elif is_material_panel_open():
		close_material_panel()
	elif is_settings_open():
		close_settings()
	elif is_memory_ui_open():
		close_memory_ui()
	elif is_letter_ui_open():
		close_letter_ui()
	elif is_instance_valid(_interaction_hud) and _interaction_hud.is_panel_open:
		_interaction_hud.close_panel()
	else:
		return false
	return true


func register_memory_ui(memory_ui: MemoryUI) -> void:
	_memory_ui = memory_ui
	if not _memory_ui.closed.is_connected(_on_memory_ui_closed):
		_memory_ui.closed.connect(_on_memory_ui_closed)


func unregister_memory_ui(memory_ui: MemoryUI) -> void:
	if _memory_ui == memory_ui:
		if _memory_ui.closed.is_connected(_on_memory_ui_closed):
			_memory_ui.closed.disconnect(_on_memory_ui_closed)
		_memory_ui = null


func open_memory_library() -> void:
	if is_instance_valid(_memory_ui):
		_memory_ui.open_memory_library()


func open_camera_import(
	carry_controller: PhotoCarryController,
	interactor: InteractionController
) -> Dictionary:
	if not is_instance_valid(_memory_ui):
		return {"ok": false, "error": "The photo library is unavailable."}
	return _memory_ui.open_camera_import(carry_controller, interactor)


func is_camera_import_open() -> bool:
	return is_instance_valid(_memory_ui) and _memory_ui.is_camera_import_open()


func cancel_camera_import() -> void:
	if is_instance_valid(_memory_ui):
		_memory_ui.cancel_camera_import()


func open_photo_viewer(
	memory: MemoryRecord,
	frame_id: String = "",
	carry_controller: PhotoCarryController = null,
	surface_id: String = ""
) -> void:
	if is_instance_valid(_memory_ui):
		_memory_ui.open_photo_viewer(memory, frame_id, carry_controller, surface_id)


func close_memory_ui() -> void:
	if is_instance_valid(_memory_ui):
		_memory_ui.close_ui()


func is_photo_viewer_open() -> bool:
	return is_instance_valid(_memory_ui) and _memory_ui.is_viewer_open


func is_memory_ui_open() -> bool:
	return is_instance_valid(_memory_ui) and _memory_ui.is_open


## True while a window is open over the house or a text box has the keyboard:
## then W/A/S/D and Space belong to the window (typing a letter or a photo's
## words must never walk the player around).
func blocks_player_movement() -> bool:
	if (
		is_memory_ui_open()
		or is_photo_viewer_open()
		or is_letter_ui_open()
		or is_birthday_ending_open()
		or is_settings_open()
		or is_account_panel_open()
		or is_decorate_open()
		or is_furnish_open()
		or is_material_panel_open()
		or is_design_studio_open()
	):
		return true
	var focus: Control = get_viewport().gui_get_focus_owner()
	return focus is LineEdit or focus is TextEdit


func _on_memory_ui_closed() -> void:
	memory_ui_closed.emit()


func register_letter_ui(letter_ui: LetterUI) -> void:
	_letter_ui = letter_ui
	if not _letter_ui.closed.is_connected(_on_letter_ui_closed):
		_letter_ui.closed.connect(_on_letter_ui_closed)


func unregister_letter_ui(letter_ui: LetterUI) -> void:
	if _letter_ui == letter_ui:
		if _letter_ui.closed.is_connected(_on_letter_ui_closed):
			_letter_ui.closed.disconnect(_on_letter_ui_closed)
		_letter_ui = null


func open_letter_mailbox() -> void:
	if is_instance_valid(_letter_ui):
		_letter_ui.open_mailbox()


func open_letter_viewer(letter_id: String) -> void:
	if is_instance_valid(_letter_ui):
		_letter_ui.open_letter_viewer(letter_id)


func close_letter_ui() -> void:
	if is_instance_valid(_letter_ui):
		_letter_ui.close_ui()


func is_letter_ui_open() -> bool:
	return is_instance_valid(_letter_ui) and _letter_ui.is_open


func is_letter_ui_opened_from_pause_menu() -> bool:
	return is_instance_valid(_letter_ui) and _letter_ui.opened_from_pause_menu


func _on_letter_ui_closed() -> void:
	letter_ui_closed.emit()


func register_birthday_ending_ui(birthday_ending_ui: BirthdayEndingUI) -> void:
	_birthday_ending_ui = birthday_ending_ui
	if not _birthday_ending_ui.closed.is_connected(_on_birthday_ending_closed):
		_birthday_ending_ui.closed.connect(_on_birthday_ending_closed)


func unregister_birthday_ending_ui(birthday_ending_ui: BirthdayEndingUI) -> void:
	if _birthday_ending_ui == birthday_ending_ui:
		if _birthday_ending_ui.closed.is_connected(_on_birthday_ending_closed):
			_birthday_ending_ui.closed.disconnect(_on_birthday_ending_closed)
		_birthday_ending_ui = null


func open_birthday_ending() -> void:
	if is_instance_valid(_birthday_ending_ui):
		_birthday_ending_ui.open_ending()


func close_birthday_ending() -> void:
	if is_instance_valid(_birthday_ending_ui):
		_birthday_ending_ui.close_ending()


func is_birthday_ending_open() -> bool:
	return is_instance_valid(_birthday_ending_ui) and _birthday_ending_ui.is_open


func _on_birthday_ending_closed() -> void:
	birthday_ending_closed.emit()
