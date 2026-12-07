extends CanvasLayer
class_name LetterUI

## Two screens:
## - The writing desk: list of letters on the left, a sheet of paper on the
##   right to write or edit a letter and choose where it is pinned.
## - The letter viewer: a folded letter that unfolds and is read.

signal closed

const DESK_COLOR: Color = Color(0.25, 0.17, 0.12, 0.98)
const DESK_DARK_COLOR: Color = Color(0.17, 0.11, 0.08, 0.95)
const PAPER_COLOR: Color = Color(0.97, 0.93, 0.84, 1.0)
const PAPER_BACK_COLOR: Color = Color(0.88, 0.82, 0.70, 1.0)
const INK_COLOR: Color = Color(0.20, 0.16, 0.12, 1.0)
const INK_MUTED_COLOR: Color = Color(0.48, 0.40, 0.31, 1.0)
const LIGHT_TEXT_COLOR: Color = Color(0.95, 0.90, 0.80, 1.0)
const MUTED_COLOR: Color = Color(0.78, 0.68, 0.52, 1.0)
const VIEWER_PAPER_SIZE: Vector2 = Vector2(600, 580)
const FOLD_SHADER = preload("res://shaders/letter_fold.gdshader")
const HANDWRITING_FONT = preload("res://assets/fonts/Caveat.ttf")
const PAPER_TEXTURE = preload("res://assets/textures/Paper001/color.jpg")
## Editor choice that leaves a letter where it already is (hanging on a
## wall or pinned to a board).
const HANGING_CHOICE: String = "@hanging"
## Editor choice that saves the letter and puts it in the player's hands, to
## carry and hang up anywhere, like a photo.
const HAND_CHOICE: String = "@hand"
const PIN_CHOICES: Array[Array] = [
	["", "Keep it in the desk drawer"],
	[HAND_CHOICE, "Take it in hand and hang it up"],
]

var is_open: bool = false
var is_viewer_open: bool = false
var opened_from_pause_menu: bool = false
var _selected_id: String = ""
var _pending_delete_id: String = ""
var _return_to_mailbox: bool = false
## Opened from the Letters list (pause menu): reading only, back to the list.
var _return_to_titles: bool = false
var _titles_panel: PanelContainer
var _titles_list: VBoxContainer
var _previewing_editor: bool = false

var _backdrop: ColorRect
var _mailbox_panel: PanelContainer
var _viewer_panel: Control
var _letter_list: VBoxContainer
var _status_label: Label
var _title_edit: LineEdit
var _body_edit: TextEdit
var _sender_edit: LineEdit
var _recipient_edit: LineEdit
var _open_when_edit: LineEdit
var _category_option: OptionButton
var _pin_option: OptionButton
var _viewer_paper: SubViewportContainer
var _fold_material: ShaderMaterial
var _viewer_title: Label
var _viewer_category: Label
var _viewer_sender: Label
var _viewer_body: Label
var _viewer_scroll: ScrollContainer
var _viewer_edit_button: Button
var _viewer_back_button: Button
var _viewer_close_button: Button
var _viewer_take_button: Button
var _viewer_drawer_button: Button
var _viewer_tween: Tween
var _lock_label: Label
## True while a sealed (not yet openable) letter is shown.
var is_locked_view: bool = false
## True while an unread letter is shown folded with its seal unbroken.
var is_sealed_view: bool = false
## The outside of the folded letter: what it says on it, and its seal.
var _seal_cover: Control
var _seal_cover_label: Label
var _seal_cover_to: Label
var _viewer_open_button: Button
var _open_confirm: Control
var _delete_dialog: ConfirmationDialog


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	SaveManager.letters_changed.connect(_refresh_mailbox)
	hide()


func _exit_tree() -> void:
	if SaveManager.letters_changed.is_connected(_refresh_mailbox):
		SaveManager.letters_changed.disconnect(_refresh_mailbox)


func open_mailbox() -> void:
	is_open = true
	is_viewer_open = false
	_return_to_titles = false
	opened_from_pause_menu = AppManager.is_paused
	_previewing_editor = false
	_selected_id = ""
	_status_label.text = ""
	_reset_editor()
	_show_screen(_mailbox_panel)
	_refresh_mailbox()
	AudioManager.play_effect(ProceduralAudio.paper(), AudioManager.SFX_BUS, "paper", 0.2, 1.1, -4.0)


## The Letters list from the pause menu: only the titles of the letters;
## clicking one reads it. Writing stays at the writing paper in the study.
func open_letter_titles() -> void:
	is_open = true
	is_viewer_open = false
	_return_to_titles = false
	opened_from_pause_menu = AppManager.is_paused
	_previewing_editor = false
	_show_screen(_titles_panel)
	_refresh_titles()
	AudioManager.play_effect(ProceduralAudio.paper(), AudioManager.SFX_BUS, "paper", 0.2, 1.1, -4.0)


func _refresh_titles() -> void:
	if _titles_list == null:
		return
	for child: Node in _titles_list.get_children():
		_titles_list.remove_child(child)
		child.queue_free()
	var any_letters: bool = false
	for category: Dictionary in SaveManager.get_letter_categories():
		for letter: LetterRecord in SaveManager.get_letters_for_category(str(category["id"])):
			any_letters = true
			var button: Button = Button.new()
			button.name = "Title_%s" % letter.id.validate_node_name()
			button.text = letter.title
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			button.custom_minimum_size.y = 44
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_read_from_titles.bind(letter.id))
			_titles_list.add_child(button)
	if not any_letters:
		_titles_list.add_child(_make_label("No letters yet.", 15, MUTED_COLOR))


func _read_from_titles(letter_id: String) -> void:
	_return_to_titles = true
	open_letter_viewer(letter_id, true)


## From the Letters list the letter is only read: no editing, taking or
## putting away there.
func _apply_titles_mode() -> void:
	_viewer_edit_button.visible = not _return_to_titles
	# From the list there is one way out: back to the list.
	_viewer_close_button.visible = not _return_to_titles
	if _return_to_titles:
		_viewer_back_button.text = "Esc   Return to letters"
		_viewer_take_button.hide()
		_viewer_drawer_button.hide()


func open_letter_viewer(letter_id: String, from_mailbox: bool = false) -> void:
	var result: Dictionary = {}
	if not from_mailbox:
		_return_to_titles = false
	var letter: LetterRecord = SaveManager.get_letter(letter_id)
	if letter == null:
		push_error("The selected letter is no longer available.")
		return
	if SaveManager.is_letter_locked(letter):
		_show_locked_letter(letter, from_mailbox)
		return
	if not letter.opened:
		# Unread: it stays folded and sealed until the reader chooses Open.
		_show_sealed_letter(letter, from_mailbox)
		return
	result = SaveManager.mark_letter_opened(letter_id)
	if result.has("error"):
		push_error(str(result["error"]))
		return
	_return_to_mailbox = from_mailbox
	_previewing_editor = false
	_select_letter(letter.id)
	_show_letter(letter.title, letter.body, SaveManager.get_letter_open_when(letter), letter.sender_label, letter.recipient_label)
	_viewer_edit_button.text = "F   Edit"
	_viewer_back_button.text = "Back to the desk"
	_viewer_back_button.visible = from_mailbox
	_update_place_buttons(letter)
	_apply_titles_mode()
	_lock_label.hide()
	is_locked_view = false
	_set_seal_cover(false, letter)
	_show_screen(_viewer_panel)
	is_open = true
	is_viewer_open = true
	_play_unfold()


## An unread letter: folded, wax seal unbroken, "Open when..." (or its
## title) written on the outside. Nothing is marked read until the reader
## presses Open and confirms.
func _show_sealed_letter(letter: LetterRecord, from_mailbox: bool) -> void:
	_return_to_mailbox = from_mailbox
	_previewing_editor = false
	_select_letter(letter.id)
	_show_letter(letter.title, letter.body, SaveManager.get_letter_open_when(letter), letter.sender_label, letter.recipient_label)
	_viewer_edit_button.text = "F   Edit"
	_viewer_back_button.text = "Back to the desk"
	_viewer_back_button.visible = from_mailbox
	_update_place_buttons(letter)
	_apply_titles_mode()
	_lock_label.hide()
	is_locked_view = false
	_set_seal_cover(true, letter)
	_viewer_open_button.visible = true
	_show_screen(_viewer_panel)
	is_open = true
	is_viewer_open = true
	_hold_folded()
	AudioManager.play_effect(ProceduralAudio.paper(), AudioManager.SFX_BUS, "paper", 0.2, 1.1, -6.0)


## Shows or hides the outside of the folded letter.
func _set_seal_cover(sealed: bool, letter: LetterRecord) -> void:
	is_sealed_view = sealed
	_open_confirm.hide()
	_viewer_open_button.visible = false
	_seal_cover.visible = sealed or is_locked_view
	if letter == null or not _seal_cover.visible:
		return
	# Its "Open when..." sentence or Open When category; a plain letter
	# shows its title.
	var outside: String = letter.open_when_text.strip_edges()
	if outside == "" and letter.category_id != "regular":
		outside = SaveManager.get_letter_open_when(letter)
	if outside == "":
		outside = letter.title.strip_edges()
	_seal_cover_label.text = outside
	_seal_cover_to.text = "To " + letter.recipient_label if letter.recipient_label.strip_edges() != "" else ""
	_seal_cover_to.visible = _seal_cover_to.text != ""


## The folded letter settles in without opening.
func _hold_folded() -> void:
	if _viewer_tween != null:
		_viewer_tween.kill()
	_fold_material.set_shader_parameter("fold", 1.0)
	_viewer_paper.pivot_offset = VIEWER_PAPER_SIZE * 0.5
	_viewer_paper.scale = Vector2(0.9, 0.9)
	_viewer_paper.rotation_degrees = -4.0
	_viewer_tween = create_tween()
	_viewer_tween.tween_property(_viewer_paper, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## "Open" pressed: ask first, the seal cannot be put back.
func _ask_to_open() -> void:
	if not is_sealed_view:
		return
	_viewer_open_button.visible = false
	_open_confirm.show()


func _cancel_open() -> void:
	_open_confirm.hide()
	_viewer_open_button.visible = is_sealed_view


## Confirmed: the seal breaks with a small chime and the letter unfolds.
func _break_seal() -> void:
	if not is_sealed_view or _selected_id == "":
		return
	var result: Dictionary = SaveManager.mark_letter_opened(_selected_id)
	if result.has("error"):
		_open_confirm.hide()
		_lock_label.text = "Could not open the letter: %s" % str(result["error"])
		_lock_label.show()
		return
	AudioManager.play_effect(ProceduralAudio.chime(), AudioManager.SFX_BUS, "chime", 0.5, 1.0, -8.0)
	_set_seal_cover(false, null)
	_play_unfold()


## A sealed letter stays folded and says when it may be opened.
func _show_locked_letter(letter: LetterRecord, from_mailbox: bool) -> void:
	_return_to_mailbox = from_mailbox
	_previewing_editor = false
	_selected_id = letter.id
	_show_letter(letter.title, "", _category_label(letter.category_id), letter.sender_label, letter.recipient_label)
	var days: int = SaveManager.days_until_letter_unlocks(letter)
	var unlock: Dictionary = Time.get_datetime_dict_from_datetime_string(SaveManager.get_letter_unlock_date(letter), false)
	var month_names: PackedStringArray = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
	var date_text: String = "%d %s" % [int(unlock.get("day", 1)), month_names[clampi(int(unlock.get("month", 1)) - 1, 0, 11)]]
	_lock_label.text = "%s\nSealed until %s  ·  %s" % [letter.title, date_text, "tomorrow!" if days == 1 else "%d days to go" % days]
	_lock_label.show()
	_viewer_edit_button.text = "F   Edit"
	_viewer_back_button.text = "Back to the desk"
	_viewer_back_button.visible = from_mailbox
	_update_place_buttons(letter)
	_apply_titles_mode()
	is_locked_view = true
	_set_seal_cover(false, letter)
	_show_screen(_viewer_panel)
	is_open = true
	is_viewer_open = true
	if _viewer_tween != null:
		_viewer_tween.kill()
	_fold_material.set_shader_parameter("fold", 1.0)
	_viewer_paper.pivot_offset = VIEWER_PAPER_SIZE * 0.5
	_viewer_paper.scale = Vector2(0.9, 0.9)
	_viewer_paper.rotation_degrees = -4.0
	_viewer_tween = create_tween()
	_viewer_tween.tween_property(_viewer_paper, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_ui() -> void:
	if not is_open:
		return
	is_open = false
	is_viewer_open = false
	opened_from_pause_menu = false
	if _viewer_tween != null:
		_viewer_tween.kill()
	hide()
	closed.emit()


## Esc: a letter opened from the Letters list goes back to the list;
## anything else closes.
func go_back() -> void:
	if is_viewer_open and _return_to_titles and not _open_confirm.visible:
		_back_from_viewer()
	elif is_viewer_open and _open_confirm.visible:
		_cancel_open()
	else:
		close_ui()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_viewer_open or not event is InputEventKey:
		return
	var key: InputEventKey = event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_F and not _return_to_titles:
		_edit_viewed_letter()
		get_viewport().set_input_as_handled()
	elif key.physical_keycode == KEY_O and is_sealed_view and not _open_confirm.visible:
		_ask_to_open()
		get_viewport().set_input_as_handled()


# --- Building ---------------------------------------------------------------

func _build_interface() -> void:
	_backdrop = ColorRect.new()
	_backdrop.color = Color(0.03, 0.02, 0.02, 0.78)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_backdrop)
	_build_desk()
	_build_titles()
	_build_viewer()

	_delete_dialog = ConfirmationDialog.new()
	_delete_dialog.title = "Delete this letter?"
	_delete_dialog.dialog_text = "This letter will be removed from this device."
	_delete_dialog.confirmed.connect(_confirm_delete)
	add_child(_delete_dialog)

	_mailbox_panel.hide()
	_viewer_panel.hide()
	_titles_panel.hide()
	_backdrop.hide()
	_populate_categories()


func _build_desk() -> void:
	_mailbox_panel = _make_panel("LetterMailbox", Vector2(1120, 650), DESK_COLOR)
	var contents: VBoxContainer = _make_column(_mailbox_panel, 12)
	var heading: Label = _make_label("The Writing Desk", 28, LIGHT_TEXT_COLOR)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contents.add_child(heading)
	var subheading: Label = _make_label("Write a letter, keep it in the drawer, or pin it somewhere they will find it.", 14, MUTED_COLOR)
	subheading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contents.add_child(subheading)

	var body_row: HBoxContainer = HBoxContainer.new()
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override("separation", 18)
	contents.add_child(body_row)

	var list_panel: PanelContainer = PanelContainer.new()
	list_panel.custom_minimum_size.x = 320
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.add_theme_stylebox_override("panel", _panel_style(DESK_DARK_COLOR, 10, 14))
	body_row.add_child(list_panel)
	var list_column: VBoxContainer = _make_column(list_panel, 8)
	list_column.add_child(_make_label("Your letters", 16, LIGHT_TEXT_COLOR))
	var list_scroll: ScrollContainer = ScrollContainer.new()
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_column.add_child(list_scroll)
	_letter_list = VBoxContainer.new()
	_letter_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_letter_list.add_theme_constant_override("separation", 6)
	list_scroll.add_child(_letter_list)

	var paper: PanelContainer = PanelContainer.new()
	paper.name = "WritingPaper"
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper.add_theme_stylebox_override("panel", _paper_texture_style(26))
	body_row.add_child(paper)
	var editor: VBoxContainer = _make_column(paper, 8)

	_title_edit = _make_paper_line_edit("Title of the letter", 34)
	_title_edit.add_theme_font_override("font", HANDWRITING_FONT)
	editor.add_child(_title_edit)

	var meta_row: HBoxContainer = HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 12)
	editor.add_child(meta_row)
	var category_column: VBoxContainer = _make_field_column(meta_row, "Open when")
	_category_option = _make_paper_option()
	category_column.add_child(_category_option)
	var sender_column: VBoxContainer = _make_field_column(meta_row, "From")
	_sender_edit = _make_paper_line_edit("optional", 16)
	sender_column.add_child(_sender_edit)
	var recipient_column: VBoxContainer = _make_field_column(meta_row, "To")
	_recipient_edit = _make_paper_line_edit("optional", 16)
	recipient_column.add_child(_recipient_edit)

	var open_when_row: HBoxContainer = HBoxContainer.new()
	open_when_row.add_theme_constant_override("separation", 10)
	editor.add_child(open_when_row)
	open_when_row.add_child(_make_label("On the envelope:", 14, INK_MUTED_COLOR))
	_open_when_edit = _make_paper_line_edit("Open when... (e.g. on your birthday, when you feel sad)", 16)
	_open_when_edit.name = "OpenWhenEdit"
	_open_when_edit.max_length = SaveManager.MAX_OPEN_WHEN_LENGTH
	_open_when_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open_when_row.add_child(_open_when_edit)

	_body_edit = TextEdit.new()
	_body_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_edit.custom_minimum_size.y = 220
	_body_edit.placeholder_text = "Write something you want them to read..."
	_body_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_body_edit.add_theme_font_override("font", HANDWRITING_FONT)
	_body_edit.add_theme_font_size_override("font_size", 26)
	_body_edit.add_theme_color_override("font_color", INK_COLOR)
	_body_edit.add_theme_color_override("font_placeholder_color", Color(INK_MUTED_COLOR, 0.7))
	_body_edit.add_theme_color_override("caret_color", INK_COLOR)
	_body_edit.add_theme_color_override("selection_color", Color(0.80, 0.66, 0.45, 0.5))
	_body_edit.add_theme_constant_override("line_spacing", 6)
	_body_edit.add_theme_stylebox_override("normal", _paper_field_style(false))
	_body_edit.add_theme_stylebox_override("focus", _paper_field_style(true))
	editor.add_child(_body_edit)

	var pin_row: HBoxContainer = HBoxContainer.new()
	pin_row.add_theme_constant_override("separation", 10)
	editor.add_child(pin_row)
	pin_row.add_child(_make_label("Where should it wait?", 14, INK_MUTED_COLOR))
	_pin_option = _make_paper_option()
	_pin_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for choice: Array in PIN_CHOICES:
		_pin_option.add_item(str(choice[1]))
		_pin_option.set_item_metadata(_pin_option.item_count - 1, str(choice[0]))
	pin_row.add_child(_pin_option)

	_status_label = _make_label("", 14, INK_MUTED_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	editor.add_child(_status_label)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 8)
	contents.add_child(buttons)
	_add_button(buttons, "New letter", _new_letter)
	_add_button(buttons, "Read it folded", _preview_letter)
	_add_button(buttons, "Delete…", _request_delete)
	_add_button(buttons, "Save", _save_letter)
	_add_button(buttons, "Close", close_ui)


func _build_titles() -> void:
	_titles_panel = _make_panel("LetterTitles", Vector2(560, 560), DESK_COLOR)
	var contents: VBoxContainer = _make_column(_titles_panel, 12)
	var heading: Label = _make_label("Letters", 28, LIGHT_TEXT_COLOR)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contents.add_child(heading)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contents.add_child(scroll)
	_titles_list = VBoxContainer.new()
	_titles_list.name = "TitleList"
	_titles_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titles_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_titles_list)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	contents.add_child(buttons)
	_add_button(buttons, "Close", close_ui)


func _build_viewer() -> void:
	_viewer_panel = Control.new()
	_viewer_panel.name = "LetterViewer"
	_viewer_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_viewer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_viewer_panel)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewer_panel.add_child(center)

	_viewer_paper = SubViewportContainer.new()
	_viewer_paper.name = "FoldedLetter"
	_viewer_paper.stretch = true
	_viewer_paper.custom_minimum_size = VIEWER_PAPER_SIZE
	_fold_material = ShaderMaterial.new()
	_fold_material.shader = FOLD_SHADER
	_fold_material.set_shader_parameter("back_color", PAPER_BACK_COLOR)
	_fold_material.set_shader_parameter("fold", 0.0)
	_viewer_paper.material = _fold_material
	center.add_child(_viewer_paper)

	var viewport: SubViewport = SubViewport.new()
	viewport.transparent_bg = true
	viewport.size = Vector2i(VIEWER_PAPER_SIZE)
	viewport.gui_embed_subwindows = true
	_viewer_paper.add_child(viewport)

	var paper: PanelContainer = PanelContainer.new()
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.add_theme_stylebox_override("panel", _paper_texture_style(44))
	viewport.add_child(paper)
	var column: VBoxContainer = _make_column(paper, 8)
	_viewer_category = _make_label("", 14, INK_MUTED_COLOR)
	_viewer_category.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_viewer_category)
	_viewer_title = _make_label("", 44, INK_COLOR)
	_viewer_title.add_theme_font_override("font", HANDWRITING_FONT)
	_viewer_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_viewer_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_viewer_title)
	_viewer_sender = _make_label("", 14, INK_MUTED_COLOR)
	_viewer_sender.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_viewer_sender)
	var rule: ColorRect = ColorRect.new()
	rule.color = Color(INK_MUTED_COLOR, 0.35)
	rule.custom_minimum_size = Vector2(0, 1)
	column.add_child(rule)
	_viewer_scroll = ScrollContainer.new()
	_viewer_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_viewer_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_viewer_scroll)
	_viewer_body = _make_label("", 27, INK_COLOR)
	_viewer_body.add_theme_font_override("font", HANDWRITING_FONT)
	_viewer_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_viewer_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_viewer_body.add_theme_constant_override("line_spacing", 2)
	_viewer_scroll.add_child(_viewer_body)

	_lock_label = _make_label("", 22, LIGHT_TEXT_COLOR)
	_lock_label.name = "SealedNotice"
	_lock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Sits in the empty space above the folded (half-height) letter.
	_lock_label.set_anchors_preset(Control.PRESET_CENTER)
	_lock_label.offset_left = -400
	_lock_label.offset_right = 400
	_lock_label.offset_top = -190
	_lock_label.offset_bottom = -40
	_lock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lock_label.hide()
	_viewer_panel.add_child(_lock_label)
	_build_seal_cover()

	var hints: HBoxContainer = HBoxContainer.new()
	hints.name = "ViewerButtons"
	hints.add_theme_constant_override("separation", 10)
	hints.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hints.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hints.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hints.offset_right = -36
	hints.offset_bottom = -30
	_viewer_panel.add_child(hints)
	_viewer_open_button = _add_key_hint(hints, "O   Open", _ask_to_open)
	_viewer_open_button.name = "OpenSealedLetterButton"
	_viewer_open_button.visible = false
	_viewer_back_button = _add_key_hint(hints, "Back to the desk", _back_from_viewer)
	_viewer_take_button = _add_key_hint(hints, "Take it to hang up", _take_viewed_letter)
	_viewer_drawer_button = _add_key_hint(hints, "Put it in the drawer", _drawer_viewed_letter)
	_viewer_edit_button = _add_key_hint(hints, "F   Edit", _edit_viewed_letter)
	_viewer_close_button = _add_key_hint(hints, "E   Close", close_ui)


## The outside of the folded letter (its lower half on screen): the "Open
## when..." line in handwriting, who it is for, and a red wax seal. Below
## it, the "Are you sure?" question shown after Open, above the letter.
func _build_seal_cover() -> void:
	_seal_cover = Control.new()
	_seal_cover.name = "SealCover"
	_seal_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seal_cover.set_anchors_preset(Control.PRESET_CENTER)
	_seal_cover.offset_left = -VIEWER_PAPER_SIZE.x / 2.0 + 40.0
	_seal_cover.offset_right = VIEWER_PAPER_SIZE.x / 2.0 - 40.0
	_seal_cover.offset_top = 24.0
	_seal_cover.offset_bottom = VIEWER_PAPER_SIZE.y / 2.0 - 20.0
	_seal_cover.hide()
	_viewer_panel.add_child(_seal_cover)
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seal_cover.add_child(column)
	_seal_cover_label = _make_label("", 40, INK_COLOR)
	_seal_cover_label.name = "SealCoverText"
	_seal_cover_label.add_theme_font_override("font", HANDWRITING_FONT)
	_seal_cover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_seal_cover_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_seal_cover_label)
	_seal_cover_to = _make_label("", 18, INK_MUTED_COLOR)
	_seal_cover_to.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_seal_cover_to)
	var seal_row: CenterContainer = CenterContainer.new()
	seal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(seal_row)
	var seal: Panel = Panel.new()
	seal.name = "WaxSeal"
	seal.custom_minimum_size = Vector2(58, 58)
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wax: StyleBoxFlat = StyleBoxFlat.new()
	wax.bg_color = Color(0.62, 0.11, 0.12)
	wax.set_corner_radius_all(29)
	wax.border_color = Color(0.45, 0.06, 0.07)
	wax.set_border_width_all(4)
	wax.shadow_color = Color(0, 0, 0, 0.25)
	wax.shadow_size = 3
	seal.add_theme_stylebox_override("panel", wax)
	seal_row.add_child(seal)
	var heart: Label = _make_label("♥", 26, Color(0.85, 0.45, 0.42))
	heart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heart.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heart.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal.add_child(heart)

	_open_confirm = PanelContainer.new()
	_open_confirm.name = "OpenConfirm"
	_open_confirm.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.08, 0.07, 0.92), 14, 18))
	_open_confirm.set_anchors_preset(Control.PRESET_CENTER)
	_open_confirm.offset_left = -260
	_open_confirm.offset_right = 260
	# In the empty space above the folded letter.
	_open_confirm.offset_top = -150.0
	_open_confirm.offset_bottom = -30.0
	_open_confirm.hide()
	_viewer_panel.add_child(_open_confirm)
	var confirm_column: VBoxContainer = _make_column(_open_confirm, 10)
	var question: Label = _make_label("Are you sure you want to open it?\nOnce the seal is broken it cannot be sealed again.", 17, LIGHT_TEXT_COLOR)
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirm_column.add_child(question)
	var answers: HBoxContainer = HBoxContainer.new()
	answers.alignment = BoxContainer.ALIGNMENT_CENTER
	answers.add_theme_constant_override("separation", 12)
	confirm_column.add_child(answers)
	var yes: Button = _add_key_hint(answers, "Yes, open it", _break_seal)
	yes.name = "ConfirmOpenButton"
	var no: Button = _add_key_hint(answers, "Not yet", _cancel_open)
	no.name = "CancelOpenButton"


# --- Small builders ---------------------------------------------------------

func _make_panel(panel_name: String, minimum_size: Vector2, color: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	panel.custom_minimum_size = minimum_size
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -minimum_size.x / 2.0
	panel.offset_right = minimum_size.x / 2.0
	panel.offset_top = -minimum_size.y / 2.0
	panel.offset_bottom = minimum_size.y / 2.0
	panel.add_theme_stylebox_override("panel", _panel_style(color, 14, 22))
	add_child(panel)
	return panel


func _make_column(parent: Control, separation: int) -> VBoxContainer:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	parent.add_child(column)
	return column


func _make_field_column(parent: HBoxContainer, caption: String) -> VBoxContainer:
	var column: VBoxContainer = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 2)
	parent.add_child(column)
	column.add_child(_make_label(caption, 12, INK_MUTED_COLOR))
	return column


func _panel_style(color: Color, radius: int, margin: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	style.shadow_color = Color(0, 0, 0, 0.30)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 4)
	return style


## Paper texture (CC0, assets/CREDITS.md) tinted to the cream paper colour.
func _paper_texture_style(margin: int) -> StyleBoxTexture:
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = PAPER_TEXTURE
	style.modulate_color = PAPER_COLOR
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	style.set_content_margin_all(margin)
	return style


## Transparent field with a pencil line underneath, so it reads as paper.
func _paper_field_style(focused: bool) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.18 if focused else 0.0)
	style.border_color = Color(INK_MUTED_COLOR, 0.75 if focused else 0.35)
	style.border_width_bottom = 1
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style


func _make_paper_line_edit(placeholder: String, font_size: int) -> LineEdit:
	var edit: LineEdit = LineEdit.new()
	edit.placeholder_text = placeholder
	edit.custom_minimum_size.y = font_size + 18
	edit.add_theme_font_size_override("font_size", font_size)
	edit.add_theme_color_override("font_color", INK_COLOR)
	edit.add_theme_color_override("font_placeholder_color", Color(INK_MUTED_COLOR, 0.7))
	edit.add_theme_color_override("caret_color", INK_COLOR)
	edit.add_theme_color_override("selection_color", Color(0.80, 0.66, 0.45, 0.5))
	edit.add_theme_stylebox_override("normal", _paper_field_style(false))
	edit.add_theme_stylebox_override("focus", _paper_field_style(true))
	return edit


func _make_paper_option() -> OptionButton:
	var option: OptionButton = OptionButton.new()
	option.custom_minimum_size.y = 34
	option.add_theme_color_override("font_color", INK_COLOR)
	option.add_theme_color_override("font_hover_color", INK_COLOR)
	option.add_theme_color_override("font_pressed_color", INK_COLOR)
	option.add_theme_color_override("font_focus_color", INK_COLOR)
	var normal: StyleBoxFlat = _paper_field_style(false)
	normal.border_color = Color(INK_MUTED_COLOR, 0.5)
	option.add_theme_stylebox_override("normal", normal)
	option.add_theme_stylebox_override("hover", _paper_field_style(true))
	option.add_theme_stylebox_override("pressed", _paper_field_style(true))
	option.add_theme_stylebox_override("focus", _paper_field_style(true))
	return option


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _add_button(parent: Control, label: String, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(96, 40)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _add_key_hint(parent: HBoxContainer, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.text = text
	button.add_theme_color_override("font_color", LIGHT_TEXT_COLOR.darkened(0.1))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 17)
	var key_style: StyleBoxFlat = StyleBoxFlat.new()
	key_style.bg_color = Color(1, 1, 1, 0.0)
	key_style.border_color = Color(LIGHT_TEXT_COLOR, 0.35)
	key_style.set_border_width_all(1)
	key_style.set_corner_radius_all(14)
	key_style.content_margin_left = 14
	key_style.content_margin_right = 14
	key_style.content_margin_top = 5
	key_style.content_margin_bottom = 5
	button.add_theme_stylebox_override("normal", key_style)
	var hover_style: StyleBoxFlat = key_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(1, 1, 1, 0.08)
	hover_style.border_color = Color(LIGHT_TEXT_COLOR, 0.7)
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_stylebox_override("pressed", hover_style)
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _populate_categories() -> void:
	_category_option.clear()
	for category: Dictionary in SaveManager.get_letter_categories():
		_category_option.add_item(str(category["label"]))
		_category_option.set_item_metadata(_category_option.item_count - 1, str(category["id"]))
	if _category_option.item_count > 0:
		_category_option.select(0)


# --- Screens ----------------------------------------------------------------

func _show_screen(screen: Control) -> void:
	show()
	_backdrop.show()
	_mailbox_panel.hide()
	_viewer_panel.hide()
	_titles_panel.hide()
	if screen != _viewer_panel:
		is_sealed_view = false
		_open_confirm.hide()
	screen.show()
	_backdrop.color = Color(0.03, 0.02, 0.02, 0.86 if screen == _viewer_panel else 0.78)
	var tween: Tween = create_tween()
	screen.modulate.a = 0.0
	tween.tween_property(screen, "modulate:a", 1.0, 0.16)


## The letter appears folded in half, then opens.
func _play_unfold() -> void:
	if _viewer_tween != null:
		_viewer_tween.kill()
	AudioManager.play_effect(ProceduralAudio.paper(), AudioManager.SFX_BUS, "paper", 0.2)
	_viewer_scroll.scroll_vertical = 0
	_fold_material.set_shader_parameter("fold", 1.0)
	_viewer_paper.pivot_offset = VIEWER_PAPER_SIZE * 0.5
	_viewer_paper.scale = Vector2(0.9, 0.9)
	_viewer_paper.rotation_degrees = -4.0
	_viewer_tween = create_tween()
	_viewer_tween.set_parallel(true)
	_viewer_tween.tween_property(_viewer_paper, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_viewer_tween.tween_property(_viewer_paper, "rotation_degrees", -0.8, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_viewer_tween.tween_method(_set_fold, 1.0, 0.0, 0.85).set_delay(0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _set_fold(value: float) -> void:
	_fold_material.set_shader_parameter("fold", value)


func get_fold_amount() -> float:
	return float(_fold_material.get_shader_parameter("fold"))


func _refresh_mailbox() -> void:
	if _letter_list == null:
		return
	for child: Node in _letter_list.get_children():
		_letter_list.remove_child(child)
		child.queue_free()
	var any_letters: bool = false
	for category: Dictionary in SaveManager.get_letter_categories():
		var letters: Array[LetterRecord] = SaveManager.get_letters_for_category(str(category["id"]))
		if letters.is_empty():
			continue
		any_letters = true
		var heading: Label = _make_label(str(category["label"]), 13, MUTED_COLOR)
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_letter_list.add_child(heading)
		for letter: LetterRecord in letters:
			var button: Button = Button.new()
			var place: String = _letter_place_label(letter)
			button.text = "%s\n%s%s" % [letter.title, (place + "  ·  ") if place != "" else "", "Opened" if letter.opened else "Unread"]
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			button.custom_minimum_size.y = 58
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_select_letter.bind(letter.id))
			_letter_list.add_child(button)
	if not any_letters:
		_letter_list.add_child(_make_label("No letters yet.\nWrite one on the paper.", 15, MUTED_COLOR))


func _letter_place_label(letter: LetterRecord) -> String:
	if not letter.placement.is_empty():
		return "Hanging on a wall"
	return _pin_place_label(letter.pin_spot)


## Adds or removes the "leave it hanging" choice for a letter on a wall, so
## saving its words never takes it down.
func _set_hanging_choice(present: bool) -> void:
	var last: int = _pin_option.item_count - 1
	var has_choice: bool = last >= 0 and str(_pin_option.get_item_metadata(last)) == HANGING_CHOICE
	if present and not has_choice:
		_pin_option.add_item("Leave it where it is")
		_pin_option.set_item_metadata(_pin_option.item_count - 1, HANGING_CHOICE)
	elif not present and has_choice:
		_pin_option.remove_item(last)


func _update_place_buttons(letter: LetterRecord) -> void:
	_viewer_take_button.visible = letter != null
	_viewer_drawer_button.visible = letter != null and (letter.pin_spot != "" or not letter.placement.is_empty())


## Takes the open letter into the player's hands to hang on a wall or board.
func _take_viewed_letter() -> void:
	var error: String = _take_letter_in_hand(_selected_id)
	if error != "":
		_lock_label.text = error
		_lock_label.show()
		return
	close_ui()


## Puts a letter in the player's hands (taking it off its wall or board).
## Returns "" or why it could not; the letter is never lost.
func _take_letter_in_hand(letter_id: String) -> String:
	var letter: LetterRecord = SaveManager.get_letter(letter_id)
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	if letter == null or player == null:
		return "The letter could not be taken in hand here."
	var carry: PhotoCarryController = player.photo_carry_controller
	if carry.is_carrying():
		if carry.get_carried_id() == letter.id:
			return ""
		return "Your hands are full. Place what you are carrying first."
	var rotation_z: float = 0.0
	if not letter.placement.is_empty():
		rotation_z = float((letter.placement.get("rotation", [0.0, 0.0, 0.0]) as Array)[2])
	var previous_spot: String = letter.pin_spot
	if previous_spot != "" or not letter.placement.is_empty():
		var previous_placement: Dictionary = letter.placement.duplicate(true)
		var take_result: Dictionary = SaveManager.set_letter_pin(letter.id, "")
		if take_result.has("error"):
			return "Could not take the letter: %s" % str(take_result["error"])
		var carry_result: Dictionary = carry.start_letter_carry(letter.id, rotation_z)
		if carry_result.has("error"):
			# Put it back where it was; the letter is never lost.
			if not previous_placement.is_empty():
				SaveManager.place_letter_on_surface(letter.id, previous_placement)
			else:
				SaveManager.set_letter_pin(letter.id, previous_spot)
			return str(carry_result["error"])
		return ""
	var drawer_result: Dictionary = carry.start_letter_carry(letter.id, rotation_z)
	if drawer_result.has("error"):
		return str(drawer_result["error"])
	return ""


func _drawer_viewed_letter() -> void:
	var result: Dictionary = SaveManager.set_letter_pin(_selected_id, "")
	if result.has("error"):
		_lock_label.text = "Could not put it away: %s" % str(result["error"])
		_lock_label.show()
		return
	close_ui()


func _pin_place_label(spot_id: String) -> String:
	match spot_id:
		"fridge":
			return "On the fridge"
		"corkboard":
			return "On the corkboard"
		"hallway":
			return "By the front door"
		"bedroom":
			return "In the bedroom"
	return ""


# --- Editing ----------------------------------------------------------------

func _new_letter() -> void:
	_selected_id = ""
	_reset_editor()
	_status_label.text = "A fresh sheet, just for them."


func _reset_editor() -> void:
	if _title_edit == null:
		return
	_title_edit.text = ""
	_body_edit.text = ""
	_sender_edit.text = ""
	_recipient_edit.text = ""
	_open_when_edit.text = ""
	_set_words_editable(true)
	if _category_option.item_count > 0:
		_category_option.select(0)
	_set_hanging_choice(false)
	_pin_option.select(0)


func _select_letter(letter_id: String) -> void:
	var letter: LetterRecord = SaveManager.get_letter(letter_id)
	if letter == null:
		_status_label.text = "That letter is no longer available."
		return
	_selected_id = letter.id
	_title_edit.text = letter.title
	_body_edit.text = letter.body
	_sender_edit.text = letter.sender_label
	_recipient_edit.text = letter.recipient_label
	_open_when_edit.text = letter.open_when_text
	_set_words_editable(SaveManager.is_letter_editable_by_me(letter))
	for index: int in range(_category_option.item_count):
		if str(_category_option.get_item_metadata(index)) == letter.category_id:
			_category_option.select(index)
			break
	var is_up: bool = not letter.placement.is_empty() or letter.pin_spot != ""
	_set_hanging_choice(is_up)
	_pin_option.select(0)
	for index: int in range(_pin_option.item_count):
		if str(_pin_option.get_item_metadata(index)) == (HANGING_CHOICE if is_up else ""):
			_pin_option.select(index)
			break
	_status_label.text = "Opened" if letter.opened else "Unread"
	if not SaveManager.is_letter_editable_by_me(letter):
		_status_label.text += "  ·  Written by someone else: you can move or delete it, not change its words."


## Someone else's letter in a shared home: the words stay theirs.
func _set_words_editable(editable: bool) -> void:
	for edit: LineEdit in [_title_edit, _sender_edit, _recipient_edit, _open_when_edit]:
		edit.editable = editable
	_body_edit.editable = editable
	_category_option.disabled = not editable


func _open_mailbox_letter(letter_id: String) -> void:
	open_letter_viewer(letter_id, true)


func _save_letter() -> void:
	var category_id: String = _selected_category_id()
	var result: Dictionary
	if _selected_id == "":
		result = SaveManager.create_letter(
			_title_edit.text,
			_body_edit.text,
			category_id,
			_sender_edit.text,
			_recipient_edit.text,
			"",
			"",
			_open_when_edit.text
		)
	elif not SaveManager.is_letter_editable_by_me(SaveManager.get_letter(_selected_id)):
		# Only the place can change; the words are the writer's.
		var others_letter: LetterRecord = SaveManager.get_letter(_selected_id)
		result = {"record": others_letter} if others_letter != null else {"error": "That letter no longer exists."}
	else:
		result = SaveManager.update_letter(
			_selected_id,
			_title_edit.text,
			_body_edit.text,
			category_id,
			_sender_edit.text,
			_recipient_edit.text,
			_open_when_edit.text
		)
	if result.has("error"):
		_status_label.text = str(result["error"])
		return
	var letter: LetterRecord = result["record"] as LetterRecord
	_selected_id = letter.id
	if _selected_pin_spot() == HAND_CHOICE:
		var hand_error: String = _take_letter_in_hand(letter.id)
		if hand_error == "":
			close_ui()
			return
		_status_label.text = "Letter saved, but not taken in hand: %s" % hand_error
		_refresh_mailbox()
		return
	var pin_result: Dictionary = (
		{"record": letter} if _selected_pin_spot() == HANGING_CHOICE
		else SaveManager.set_letter_pin(letter.id, _selected_pin_spot())
	)
	if pin_result.has("error"):
		# The letter text is saved either way; only the pinning failed.
		_status_label.text = "Letter saved, but it could not be pinned: %s" % str(pin_result["error"])
	else:
		var place: String = _letter_place_label(letter)
		_status_label.text = "Letter saved. %s" % (place + "." if place != "" else "It waits in the desk drawer.")
	_refresh_mailbox()


func _preview_letter() -> void:
	if _title_edit.text.strip_edges() == "" or _body_edit.text.strip_edges() == "":
		_status_label.text = "Add a title and write the letter before reading it."
		return
	_previewing_editor = true
	_return_to_mailbox = false
	_viewer_edit_button.text = "F   Keep writing"
	_viewer_edit_button.visible = true
	_viewer_close_button.visible = true
	_viewer_take_button.visible = false
	_viewer_drawer_button.visible = false
	_viewer_back_button.visible = false
	_show_letter(
		_title_edit.text.strip_edges(),
		_body_edit.text.strip_edges(),
		_open_when_edit.text.strip_edges() if _open_when_edit.text.strip_edges() != "" else _selected_category_label(),
		_sender_edit.text.strip_edges(),
		_recipient_edit.text.strip_edges()
	)
	_show_screen(_viewer_panel)
	is_open = true
	is_viewer_open = true
	_play_unfold()


func _show_letter(title: String, body: String, category: String, sender: String, recipient: String) -> void:
	_viewer_title.text = title
	_viewer_category.text = category.to_upper() if category != "Regular letter" else ""
	_viewer_category.visible = _viewer_category.text != ""
	var labels: PackedStringArray = []
	if recipient != "":
		labels.append("To " + recipient)
	if sender != "":
		labels.append("from " + sender)
	_viewer_sender.text = ", ".join(labels)
	_viewer_sender.visible = not labels.is_empty()
	_viewer_body.text = body


func _edit_viewed_letter() -> void:
	if _previewing_editor:
		_previewing_editor = false
		is_viewer_open = false
		_show_screen(_mailbox_panel)
		return
	if _selected_id == "":
		return
	var letter: LetterRecord = SaveManager.get_letter(_selected_id)
	if letter == null:
		return
	_previewing_editor = false
	is_viewer_open = false
	_show_screen(_mailbox_panel)
	_refresh_mailbox()
	_select_letter(letter.id)


func _back_from_viewer() -> void:
	if _return_to_titles:
		_return_to_titles = false
		is_viewer_open = false
		_show_screen(_titles_panel)
		_refresh_titles()
	elif _previewing_editor:
		_previewing_editor = false
		is_viewer_open = false
		_show_screen(_mailbox_panel)
	elif _return_to_mailbox:
		is_viewer_open = false
		_show_screen(_mailbox_panel)
	else:
		close_ui()


func _request_delete() -> void:
	if _selected_id == "":
		_status_label.text = "Choose a saved letter first."
		return
	_pending_delete_id = _selected_id
	_delete_dialog.popup_centered()


func _confirm_delete() -> void:
	var result: Dictionary = SaveManager.delete_letter(_pending_delete_id)
	_pending_delete_id = ""
	if result.has("error"):
		_status_label.text = str(result["error"])
		return
	_selected_id = ""
	_reset_editor()
	_status_label.text = "Letter deleted."
	_refresh_mailbox()


func _selected_category_id() -> String:
	if _category_option.item_count == 0:
		return ""
	return str(_category_option.get_item_metadata(_category_option.selected))


func _selected_pin_spot() -> String:
	if _pin_option.selected < 0:
		return ""
	return str(_pin_option.get_item_metadata(_pin_option.selected))


func _selected_category_label() -> String:
	if _category_option.item_count == 0:
		return ""
	return _category_option.get_item_text(_category_option.selected)


func _category_label(category_id: String) -> String:
	for category: Dictionary in SaveManager.get_letter_categories():
		if str(category.get("id", "")) == category_id:
			return str(category.get("label", ""))
	return ""
