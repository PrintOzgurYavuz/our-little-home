extends Control
class_name HomesPanel

## "My Homes" screen of the main menu. Lists the homes saved so far (homes
## kept only on this computer and the shared homes of the signed-in account)
## and has an "Add a home" flow: just for me (offline) or shared, and for a
## shared home either create a new one or join with an invitation code.
## No home is created automatically.

signal back_requested

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.97)
const CARD_COLOR: Color = Color(0.17, 0.23, 0.20, 1.0)
const TEXT_COLOR: Color = Color(0.93, 0.88, 0.76, 1.0)
const MUTED_COLOR: Color = Color(0.70, 0.72, 0.64, 1.0)
const ACCENT_COLOR: Color = Color(0.85, 0.66, 0.42, 1.0)

## "list", "add_kind", "add_offline", "add_shared" or "manage".
var view: String = "list"
## The home whose "⋯" settings are open: {"id", "name", "kind": "offline"|"shared", "role"}.
var _manage_home: Dictionary = {}
var _confirm_remove: bool = false
var _rename_edit: LineEdit
var _title: Label
var _subtitle: Label
var _cards: VBoxContainer
var _status_label: Label
var _back_button: Button
var _name_edit: LineEdit
var _join_code_edit: LineEdit
var _invitation_code: String = ""
var _invitation_home_id: String = ""
var _busy: bool = false


func _ready() -> void:
	name = "HomesPanel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build()
	SessionManager.session_changed.connect(_on_session_changed)
	SyncManager.sync_status_changed.connect(_on_sync_status_changed)


func _exit_tree() -> void:
	if SyncManager.sync_status_changed.is_connected(_on_sync_status_changed):
		SyncManager.sync_status_changed.disconnect(_on_sync_status_changed)
	if SessionManager.session_changed.is_connected(_on_session_changed):
		SessionManager.session_changed.disconnect(_on_session_changed)


func _on_sync_status_changed() -> void:
	if visible and not _busy and view == "list":
		_refresh()


func _on_session_changed() -> void:
	if visible and not _busy:
		_refresh()


func open_panel() -> void:
	visible = true
	view = "list"
	_status_label.text = ""
	_refresh()
	if BackendClient.is_configured and SessionManager.auth_state != "loading":
		if await SessionManager.ensure_session_valid():
			await SessionManager.refresh_home()
		_refresh()


func close_panel() -> void:
	visible = false


func show_view(next_view: String) -> void:
	view = next_view
	_status_label.text = ""
	_refresh()


func _build() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 0)
	panel.add_theme_stylebox_override("panel", _style(PANEL_COLOR, 16, 34, true))
	center.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	_title = _label("My Homes", 32, TEXT_COLOR)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_title)
	_subtitle = _label("", 15, MUTED_COLOR)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_subtitle)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_cards = VBoxContainer.new()
	_cards.name = "HomeCards"
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards.add_theme_constant_override("separation", 10)
	scroll.add_child(_cards)

	_status_label = _label("", 14, ACCENT_COLOR)
	_status_label.name = "HomesStatus"
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status_label)

	var footer: HBoxContainer = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(footer)
	_back_button = _button("Back", _on_back_pressed)
	_back_button.name = "BackButton"
	footer.add_child(_back_button)


func _refresh() -> void:
	if _cards == null:
		return
	for child: Node in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	match view:
		"add_kind":
			_build_add_kind()
		"add_offline":
			_build_add_offline()
		"add_shared":
			_build_add_shared()
		"add_join":
			_build_add_join()
		"manage":
			_build_manage()
		_:
			_build_list()


# --- Saved homes --------------------------------------------------------------

func _build_list() -> void:
	_title.text = "My Homes"
	_subtitle.text = "Choose a home to walk into, or add a new one."
	var count: int = 0
	for home: Dictionary in SaveManager.get_offline_homes():
		var home_id: String = str(home["id"])
		var enter: Button = _add_home_card(
			"OfflineHomeCard",
			str(home["name"]),
			"Just for you. Kept only on this computer.",
			"Enter"
		)
		enter.name = "EnterLocalHomeButton" if home_id == "" else "EnterOfflineHomeButton"
		enter.pressed.connect(_enter_offline_home.bind(home_id))
		_add_menu_button(enter, {"id": home_id, "name": str(home["name"]), "kind": "offline", "role": "owner"})
		count += 1

	if not BackendClient.is_configured:
		_add_note("Shared homes need the online service, which is not set up in this build. Homes on this computer still work.")
	elif not SessionManager.is_authenticated():
		var sign_in: Button = _add_home_card(
			"SignInCard",
			"Shared homes",
			"Sign in to see the homes you share with someone.",
			"Sign in"
		)
		sign_in.name = "SignInButton"
		sign_in.pressed.connect(UIManager.open_account_panel)
	else:
		for home: Dictionary in SessionManager.get_shared_homes():
			_add_shared_home_card(home)
			count += 1

	if count == 0:
		var empty: Label = _label("No homes yet. Add your first one below.", 15, TEXT_COLOR)
		empty.name = "NoHomesYet"
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_cards.add_child(empty)
	var add: Button = _button("+  Add a home", show_view.bind("add_kind"))
	add.name = "AddHomeButton"
	add.custom_minimum_size.y = 48
	_cards.add_child(add)
	_back_button.text = "Back"


func _add_shared_home_card(home: Dictionary) -> void:
	var home_id: String = str(home.get("home_id", ""))
	var role: String = str(home.get("role", "member"))
	var description: String = "Shared with someone (you are the %s). Photos and letters reach every member's computer." % ("owner" if role == "owner" else "member")
	if SyncManager.get_home_id() == home_id:
		description += " " + _sync_line()
	var enter: Button = _add_home_card("SharedHomeCard", str(home.get("name", "Shared home")), description, "Enter")
	enter.name = "EnterSharedHomeButton"
	enter.pressed.connect(_enter_shared_home.bind(home_id))
	_add_menu_button(enter, {"id": home_id, "name": str(home.get("name", "Shared home")), "kind": "shared", "role": role})
	if role == "owner":
		var invite_row: HBoxContainer = HBoxContainer.new()
		invite_row.add_theme_constant_override("separation", 8)
		_cards.add_child(invite_row)
		var invite: Button = _button("Invite someone", _on_invite_pressed.bind(home_id))
		invite.name = "InviteButton"
		invite.disabled = _busy
		invite_row.add_child(invite)
		if _invitation_home_id == home_id and _invitation_code != "":
			var code_label: Label = _label("One-time code (valid 7 days, share it privately):\n%s" % _invitation_code, 13, TEXT_COLOR)
			code_label.name = "InvitationCode"
			code_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
			code_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			invite_row.add_child(code_label)
			var copy: Button = _button("Copy", _on_copy_code_pressed)
			copy.name = "CopyInvitationButton"
			invite_row.add_child(copy)


# --- Home settings ("⋯") ------------------------------------------------------

## Puts a small "⋯" button beside a card's Enter button.
func _add_menu_button(enter: Button, home: Dictionary) -> void:
	var menu: Button = Button.new()
	menu.name = "HomeMenuButton"
	menu.text = "⋯"
	menu.tooltip_text = "Rename or remove this home"
	menu.custom_minimum_size = Vector2(40, 44)
	menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu.pressed.connect(open_manage.bind(home))
	enter.get_parent().add_child(menu)


func open_manage(home: Dictionary) -> void:
	_manage_home = home.duplicate(true)
	_confirm_remove = false
	show_view("manage")


func _build_manage() -> void:
	var is_shared: bool = str(_manage_home.get("kind", "")) == "shared"
	var is_owner: bool = str(_manage_home.get("role", "")) == "owner"
	var home_id: String = str(_manage_home.get("id", ""))
	_title.text = str(_manage_home.get("name", "Home"))
	_subtitle.text = "Shared home settings" if is_shared else "Settings of a home on this computer"
	_back_button.text = "Back"

	_add_section_title("Name")
	var rename_row: HBoxContainer = HBoxContainer.new()
	rename_row.add_theme_constant_override("separation", 8)
	_cards.add_child(rename_row)
	_rename_edit = _line_edit("New name", 80)
	_rename_edit.name = "RenameHomeField"
	_rename_edit.text = str(_manage_home.get("name", ""))
	_rename_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rename_row.add_child(_rename_edit)
	var rename: Button = _button("Rename", _on_rename_pressed)
	rename.name = "RenameHomeButton"
	rename.disabled = _busy
	rename_row.add_child(rename)
	if is_shared and not is_owner:
		_rename_edit.editable = false
		rename.disabled = true
		_add_note("Only the owner of a shared home can rename it.")

	_add_section_title("Leave this home" if is_shared else "Remove")
	if not is_shared and home_id == "":
		_add_note("This home holds your first photos and letters, so it cannot be removed. You can rename it.")
		return
	var explain: String
	if is_shared:
		explain = "You stop being a member. The home, its photos and letters stay for the others; to come back you need a new invitation. The copy on this computer is moved aside, not deleted."
	else:
		explain = "The home leaves this list. Nothing is deleted: its folder is moved to \"homes_removed\" in the game's data folder, so the photos and letters can still be recovered."
	_add_note(explain)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_cards.add_child(row)
	if not _confirm_remove:
		var remove: Button = _button("Leave home" if is_shared else "Remove home", _on_remove_pressed)
		remove.name = "RemoveHomeButton"
		remove.disabled = _busy
		row.add_child(remove)
	else:
		var sure: Label = _label("Are you sure?", 15, ACCENT_COLOR)
		sure.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(sure)
		var yes: Button = _button("Yes, leave" if is_shared else "Yes, remove", _on_confirm_remove_pressed)
		yes.name = "ConfirmRemoveHomeButton"
		yes.disabled = _busy
		row.add_child(yes)
		var keep: Button = _button("Keep it", _on_keep_pressed)
		keep.name = "KeepHomeButton"
		row.add_child(keep)


func _on_rename_pressed() -> void:
	if _busy:
		return
	var home_id: String = str(_manage_home.get("id", ""))
	var new_name: String = _rename_edit.text.strip_edges()
	if str(_manage_home.get("kind", "")) == "shared":
		_busy = true
		_status_label.text = "Renaming..."
		var result: Dictionary = await SessionManager.rename_home(home_id, new_name)
		_busy = false
		if not bool(result.get("ok", false)):
			_status_label.text = "Not renamed: %s" % str(result.get("error", "the server refused it."))
			return
	else:
		var error: String = SaveManager.rename_offline_home(home_id, new_name)
		if error != "":
			_status_label.text = error
			return
	_manage_home["name"] = new_name
	_refresh()
	_status_label.text = "Renamed to \"%s\"." % new_name


func _on_remove_pressed() -> void:
	_confirm_remove = true
	_refresh()


func _on_keep_pressed() -> void:
	_confirm_remove = false
	_refresh()


func _on_confirm_remove_pressed() -> void:
	if _busy:
		return
	var home_id: String = str(_manage_home.get("id", ""))
	var home_name: String = str(_manage_home.get("name", "The home"))
	if str(_manage_home.get("kind", "")) == "shared":
		_busy = true
		_status_label.text = "Leaving..."
		var result: Dictionary = await SessionManager.leave_home(home_id)
		_busy = false
		if not bool(result.get("ok", false)):
			_confirm_remove = false
			_refresh()
			_status_label.text = "Not left: %s" % str(result.get("error", "the server refused it."))
			return
		if SyncManager.get_home_id() == home_id:
			SyncManager.stop()
		if SaveManager.active_home_id == home_id:
			SaveManager.set_active_home("")
		var move_error: String = SaveManager.archive_home_folder(home_id)
		show_view("list")
		_status_label.text = ("You left \"%s\"." % home_name) + ("" if move_error == "" else " " + move_error)
		return
	var error: String = SaveManager.remove_offline_home(home_id)
	if error != "":
		_confirm_remove = false
		_refresh()
		_status_label.text = error
		return
	show_view("list")
	_status_label.text = "\"%s\" was removed from the list (its folder was kept in homes_removed)." % home_name


# --- Add a home ---------------------------------------------------------------

func _build_add_kind() -> void:
	_title.text = "Add a home"
	_subtitle.text = "Who is this home for?"
	var offline: Button = _add_home_card(
		"AddOfflineCard",
		"Just for me",
		"A home only on this computer. No account needed; nothing goes online.",
		"Choose"
	)
	offline.name = "AddOfflineButton"
	offline.pressed.connect(show_view.bind("add_offline"))
	var shared: Button = _add_home_card(
		"AddSharedCard",
		"A new shared home",
		"Start a home up to %d people walk into from their own computers, then invite them. Needs an account." % SessionManager.MAX_HOME_MEMBERS,
		"Choose"
	)
	shared.name = "AddSharedButton"
	shared.pressed.connect(show_view.bind("add_shared"))
	var join: Button = _add_home_card(
		"AddJoinCard",
		"I have an invitation code",
		"Someone shared their home with you. Enter the code they sent to walk into it.",
		"Enter code"
	)
	join.name = "AddJoinButton"
	join.pressed.connect(show_view.bind("add_join"))
	_back_button.text = "Cancel"


func _build_add_offline() -> void:
	_title.text = "A home just for me"
	_subtitle.text = "Give it a name. You can add as many homes as you like."
	_name_edit = _line_edit("Name of the home", 80)
	_name_edit.name = "OfflineHomeNameField"
	_cards.add_child(_name_edit)
	var create: Button = _button("Create home", _on_create_offline_pressed)
	create.name = "CreateOfflineHomeButton"
	_cards.add_child(create)
	_back_button.text = "Back"


func _build_add_shared() -> void:
	_title.text = "A new shared home"
	_back_button.text = "Back"
	if not _shared_homes_ready():
		return
	_subtitle.text = "Give it a name. Afterwards, \"Invite someone\" on its card gives a code for each person (up to %d)." % (SessionManager.MAX_HOME_MEMBERS - 1)
	var create_row: HBoxContainer = HBoxContainer.new()
	create_row.add_theme_constant_override("separation", 8)
	_cards.add_child(create_row)
	_name_edit = _line_edit("Name of the home", 80)
	_name_edit.name = "SharedHomeNameField"
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create_row.add_child(_name_edit)
	var create: Button = _button("Create", _on_create_shared_pressed)
	create.name = "CreateHomeButton"
	create_row.add_child(create)


func _build_add_join() -> void:
	_title.text = "Join a home"
	_back_button.text = "Back"
	if not _shared_homes_ready():
		return
	_subtitle.text = "Paste the invitation code someone sent you."
	var join_row: HBoxContainer = HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 8)
	_cards.add_child(join_row)
	_join_code_edit = _line_edit("Invitation code", 128)
	_join_code_edit.name = "InvitationField"
	_join_code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	join_row.add_child(_join_code_edit)
	var join: Button = _button("Join", _on_join_pressed)
	join.name = "JoinHomeButton"
	join_row.add_child(join)
	_join_code_edit.call_deferred("grab_focus")


## Shared homes need the online service and an account; otherwise this
## explains why and offers to sign in. Returns true when ready.
func _shared_homes_ready() -> bool:
	if not BackendClient.is_configured:
		_subtitle.text = ""
		_add_note("Shared homes need the online service, which is not set up in this build.")
		return false
	if not SessionManager.is_authenticated():
		_subtitle.text = "Shared homes belong to an account, so everyone in them can open them."
		var sign_in: Button = _add_home_card(
			"SignInCard",
			"Sign in first",
			"Sign in or create an account, then come back here.",
			"Sign in"
		)
		sign_in.name = "SignInButton"
		sign_in.pressed.connect(UIManager.open_account_panel)
		return false
	return true


# --- Actions ------------------------------------------------------------------

func _enter_offline_home(home_id: String) -> void:
	SyncManager.stop()
	# Letters in a home on this computer have no account author.
	SaveManager.current_user_id = ""
	var error: String = SaveManager.set_active_home(home_id)
	if error != "":
		_status_label.text = error
		return
	AppManager.start_game()


func _enter_shared_home(home_id: String) -> void:
	SessionManager.select_home(home_id)
	var error: String = SaveManager.set_active_home(home_id)
	if error != "":
		_status_label.text = error
		return
	SyncManager.start(home_id)
	AppManager.start_game()


func _on_create_offline_pressed() -> void:
	var result: Dictionary = SaveManager.create_offline_home(_name_edit.text)
	if result.has("error"):
		_status_label.text = str(result["error"])
		return
	view = "list"
	_refresh()
	_status_label.text = "\"%s\" was added. Press Enter to walk in." % str(result["name"])


func _on_create_shared_pressed() -> void:
	if _busy:
		return
	_busy = true
	_status_label.text = "Creating the home..."
	var result: Dictionary = await SessionManager.create_home(_name_edit.text)
	_busy = false
	if not bool(result.get("ok", false)):
		_status_label.text = "Not created: %s" % str(result.get("error", "the server refused it."))
		return
	view = "list"
	_refresh()
	_status_label.text = "Shared home created. Use \"Invite someone\" to get a code for the other person."


func _on_join_pressed() -> void:
	if _busy:
		return
	_busy = true
	_status_label.text = "Joining..."
	var result: Dictionary = await SessionManager.join_home_invitation(_join_code_edit.text)
	_busy = false
	if not bool(result.get("ok", false)):
		_status_label.text = "Not joined: %s" % str(result.get("error", "the code was not accepted."))
		return
	view = "list"
	_refresh()
	_status_label.text = "You joined the home. Press Enter to walk in."


func _on_invite_pressed(home_id: String) -> void:
	if _busy:
		return
	_busy = true
	_status_label.text = "Making an invitation code..."
	var result: Dictionary = await SessionManager.create_home_invitation(home_id)
	_busy = false
	var data: Variant = result.get("data")
	if not bool(result.get("ok", false)) or not data is Dictionary or str((data as Dictionary).get("token", "")) == "":
		_status_label.text = "No code was made: %s" % str(result.get("error", "unexpected server answer."))
		_refresh()
		return
	_invitation_code = str(data["token"])
	_invitation_home_id = home_id
	_refresh()
	_status_label.text = "Give this code to one person (a new code for each, up to %d people in a home). They choose Add a home → Shared with someone → Join." % SessionManager.MAX_HOME_MEMBERS


func _on_copy_code_pressed() -> void:
	DisplayServer.clipboard_set(_invitation_code)
	_status_label.text = "Code copied."


func _on_back_pressed() -> void:
	if view == "add_offline" or view == "add_shared" or view == "add_join":
		show_view("add_kind")
		return
	if view == "add_kind" or view == "manage":
		show_view("list")
		return
	close_panel()
	back_requested.emit()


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


# --- Small builders -----------------------------------------------------------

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


func _line_edit(placeholder: String, max_length: int) -> LineEdit:
	var edit: LineEdit = LineEdit.new()
	edit.placeholder_text = placeholder
	edit.max_length = max_length
	edit.custom_minimum_size.y = 40
	return edit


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
