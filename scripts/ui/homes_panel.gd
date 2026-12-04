extends Control
class_name HomesPanel

## "My Homes" screen of the main menu: the home on this device, the shared
## home of the signed-in account, and ways to create or join a shared home.
## Playing on this device never needs an account.

signal back_requested

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.97)
const CARD_COLOR: Color = Color(0.17, 0.23, 0.20, 1.0)
const TEXT_COLOR: Color = Color(0.93, 0.88, 0.76, 1.0)
const MUTED_COLOR: Color = Color(0.70, 0.72, 0.64, 1.0)
const ACCENT_COLOR: Color = Color(0.85, 0.66, 0.42, 1.0)

var _cards: VBoxContainer
var _status_label: Label
var _create_name_edit: LineEdit
var _join_code_edit: LineEdit
var _busy: bool = false


func _ready() -> void:
	name = "HomesPanel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build()
	SessionManager.session_changed.connect(_refresh)
	SyncManager.sync_status_changed.connect(_on_sync_status_changed)


func _on_sync_status_changed() -> void:
	if visible and not _busy:
		_refresh()


func _exit_tree() -> void:
	if SyncManager.sync_status_changed.is_connected(_on_sync_status_changed):
		SyncManager.sync_status_changed.disconnect(_on_sync_status_changed)
	if SessionManager.session_changed.is_connected(_refresh):
		SessionManager.session_changed.disconnect(_refresh)


func open_panel() -> void:
	visible = true
	_status_label.text = ""
	_refresh()
	if BackendClient.is_configured and SessionManager.auth_state != "loading":
		if await SessionManager.ensure_session_valid():
			await SessionManager.refresh_home()
		_refresh()


func close_panel() -> void:
	visible = false


func _build() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	panel.add_theme_stylebox_override("panel", _style(PANEL_COLOR, 16, 34, true))
	center.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	var title: Label = _label("My Homes", 32, TEXT_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var subtitle: Label = _label("Choose a home to walk into.", 15, MUTED_COLOR)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)

	_cards = VBoxContainer.new()
	_cards.name = "HomeCards"
	_cards.add_theme_constant_override("separation", 10)
	column.add_child(_cards)

	_status_label = _label("", 14, ACCENT_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status_label)

	var footer: HBoxContainer = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(footer)
	var back: Button = _button("Back", _on_back_pressed)
	back.name = "BackButton"
	footer.add_child(back)


func _refresh() -> void:
	if _cards == null:
		return
	for child: Node in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()

	var local_enter: Button = _add_home_card(
		"LocalHomeCard",
		"Our Little Home",
		"Saved on this computer. Photos and letters stay here.",
		"Enter"
	)
	local_enter.name = "EnterLocalHomeButton"
	local_enter.pressed.connect(_enter_local_home)

	if not BackendClient.is_configured:
		_add_note(
			"Shared homes need the online service, which is not set up in this build yet. "
			+ "Everything still works on this device."
		)
		return
	if not SessionManager.is_authenticated():
		var sign_in_card: Button = _add_home_card(
			"SignInCard",
			"Shared homes",
			"Sign in to open a home you share with someone, or to create one.",
			"Sign in"
		)
		sign_in_card.name = "SignInButton"
		sign_in_card.pressed.connect(UIManager.open_account_panel)
		return

	var home: Dictionary = SessionManager.get_current_home()
	if not home.is_empty():
		var role: String = str(home.get("role", "member"))
		var shared_enter: Button = _add_home_card(
			"SharedHomeCard",
			str(home.get("name", "Shared home")),
			"Shared home (%s). Photos and letters you add here are kept in step between your computers. %s" % [role, _sync_line()],
			"Enter"
		)
		shared_enter.name = "EnterSharedHomeButton"
		shared_enter.pressed.connect(_enter_shared_home.bind(str(home.get("home_id", ""))))
		var manage: Button = _button("Invite someone / manage", UIManager.open_account_panel)
		_cards.add_child(manage)
		return

	_add_section_title("Create a shared home")
	var create_row: HBoxContainer = HBoxContainer.new()
	create_row.add_theme_constant_override("separation", 8)
	_cards.add_child(create_row)
	_create_name_edit = LineEdit.new()
	_create_name_edit.placeholder_text = "Name of the home"
	_create_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_create_name_edit.custom_minimum_size.y = 40
	create_row.add_child(_create_name_edit)
	var create_button: Button = _button("Create", _on_create_pressed)
	create_button.name = "CreateHomeButton"
	create_row.add_child(create_button)

	_add_section_title("Join with an invitation code")
	var join_row: HBoxContainer = HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 8)
	_cards.add_child(join_row)
	_join_code_edit = LineEdit.new()
	_join_code_edit.placeholder_text = "Invitation code"
	_join_code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_join_code_edit.custom_minimum_size.y = 40
	join_row.add_child(_join_code_edit)
	var join_button: Button = _button("Join", _on_join_pressed)
	join_button.name = "JoinHomeButton"
	join_row.add_child(join_button)


func _add_home_card(card_name: String, title: String, description: String, action_text: String) -> Button:
	var card: PanelContainer = PanelContainer.new()
	card.name = card_name
	card.add_theme_stylebox_override("panel", _style(CARD_COLOR, 12, 18, false))
	_cards.add_child(card)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var icon: Label = _label("⌂", 34, ACCENT_COLOR)
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(icon)
	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_column)
	text_column.add_child(_label(title, 20, TEXT_COLOR))
	var description_label: Label = _label(description, 13, MUTED_COLOR)
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_column.add_child(description_label)
	var action: Button = Button.new()
	action.text = action_text
	action.custom_minimum_size = Vector2(110, 44)
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(action)
	return action


func _add_section_title(text: String) -> void:
	_cards.add_child(_label(text, 15, TEXT_COLOR))


func _add_note(text: String) -> void:
	var note: Label = _label(text, 13, MUTED_COLOR)
	note.name = "OfflineNote"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cards.add_child(note)


func _enter_local_home() -> void:
	SyncManager.stop()
	SaveManager.set_active_home("")
	AppManager.start_game()


func _enter_shared_home(home_id: String) -> void:
	var error: String = SaveManager.set_active_home(home_id)
	if error != "":
		_status_label.text = error
		return
	SyncManager.start(home_id)
	AppManager.start_game()


func _sync_line() -> String:
	match SyncManager.status:
		"syncing":
			return "Syncing now..."
		"offline":
			return "Offline right now; changes wait on this computer."
		"error":
			return "Last sync had a problem: %s" % SyncManager.detail
		"idle":
			return "Up to date." if SyncManager.pending_count == 0 else "%d change(s) waiting to be sent." % SyncManager.pending_count
	return ""


func _on_back_pressed() -> void:
	close_panel()
	back_requested.emit()


func _on_create_pressed() -> void:
	if _busy:
		return
	_busy = true
	_status_label.text = "Creating the home..."
	var result: Dictionary = await SessionManager.create_home(_create_name_edit.text)
	_busy = false
	if not bool(result.get("ok", false)):
		_status_label.text = str(result.get("error", "Could not create the home."))
		_refresh()
		return
	# The photos and letters already on this computer move into the new home
	# as copies; the files on this computer stay as they are.
	var home_id: String = str((result.get("data", {}) as Dictionary).get("home_id", ""))
	SaveManager.current_user_id = str(SessionManager.get_user().get("id", ""))
	var copied: Dictionary = SaveManager.copy_device_home_into(home_id)
	if copied.has("error"):
		_status_label.text = "Home created, but your photos could not be copied into it: %s" % str(copied["error"])
	else:
		_status_label.text = "Home created. %d photo(s) and %d letter(s) from this computer will be uploaded when you enter it." % [int(copied["memories"]), int(copied["letters"])]
	_refresh()


func _on_join_pressed() -> void:
	if _busy:
		return
	_busy = true
	_status_label.text = "Joining..."
	var result: Dictionary = await SessionManager.join_home_invitation(_join_code_edit.text)
	_busy = false
	_status_label.text = "You joined the home." if bool(result.get("ok", false)) else str(result.get("error", "Could not join the home."))
	_refresh()


func _style(color: Color, radius: int, margin: int, border: bool) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	if border:
		style.border_color = Color(0.67, 0.61, 0.48, 0.65)
		style.set_border_width_all(1)
	return style


func _label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(110, 40)
	button.pressed.connect(callback)
	return button
