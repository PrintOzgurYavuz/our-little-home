extends CanvasLayer
class_name DecoratePanel
## Decorate: pick a wall and a floor finish for each room, see it live, then keep
## it or go back. Opened from the pause menu. The panel sits at the side so the
## room stays visible behind it. Nothing is saved until "Keep this look".

const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.96)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)
const ORIGINAL_ID: String = ""
const SWATCH_SIZE: Vector2i = Vector2i(96, 52)

var is_open: bool = false
var room_id: String = "living"
var surface: String = "walls"
## room_id -> {"wall": id, "floor": id}: what is on screen, saved or not.
var _preview: Dictionary = {}
var _card: PanelContainer
var _room_select: OptionButton
var _walls_button: Button
var _floors_button: Button
var _group_select: OptionButton
var _grid: GridContainer
var _status_label: Label
var _keep_button: Button
var _undo_button: Button
var _close_button: Button
var _swatch_icons: Dictionary = {}
var _opened_from_pause: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_interface()
	hide()


func open_panel(start_room: String = "") -> void:
	if is_open:
		return
	FINISH_LIBRARY.ensure_loaded()
	_preview = {}
	if start_room in VILLA_DECOR.room_ids():
		room_id = start_room
	_select_room_in_menu()
	_opened_from_pause = AppManager.is_paused
	UIManager.set_pause_menu_visible(false)
	is_open = true
	show()
	_refresh_group_menu()
	_refresh_grid()
	_refresh_status()
	_close_button.grab_focus()


## Closing without keeping puts every previewed room back the way it was saved.
func close_panel() -> void:
	if not is_open:
		return
	_revert_preview()
	is_open = false
	hide()
	if _opened_from_pause and AppManager.is_paused:
		UIManager.set_pause_menu_visible(true)


func has_unsaved_changes() -> bool:
	for id: String in _preview:
		var saved: Dictionary = SaveManager.get_room_finish(id)
		if saved["wall"] != _preview[id]["wall"] or saved["floor"] != _preview[id]["floor"]:
			return true
	return false


## Shows a finish in the current room without saving it.
func preview_finish(finish_id: String) -> void:
	var current: Dictionary = _current_choice()
	if surface == "walls":
		current["wall"] = finish_id
	else:
		current["floor"] = finish_id
	_preview[room_id] = current
	VILLA_DECOR.apply_room(get_tree(), room_id, str(current["wall"]), str(current["floor"]))
	_refresh_grid_selection()
	_refresh_status()


## Saves every previewed room. Returns "" or the first error.
func keep_changes() -> String:
	for id: String in _preview.keys():
		var choice: Dictionary = _preview[id]
		var error: String = SaveManager.set_room_finish(id, str(choice["wall"]), str(choice["floor"]))
		if error != "":
			_status_label.text = error
			return error
	_preview = {}
	_refresh_status()
	_status_label.text = "Kept. %s" % _status_label.text
	return ""


func undo_changes() -> void:
	_revert_preview()
	_refresh_grid_selection()
	_refresh_status()


func set_room(new_room: String) -> void:
	if not new_room in VILLA_DECOR.room_ids():
		return
	room_id = new_room
	_select_room_in_menu()
	_refresh_grid_selection()
	_refresh_status()


func set_surface(new_surface: String) -> void:
	if new_surface not in ["walls", "floors"]:
		return
	surface = new_surface
	_walls_button.set_pressed_no_signal(surface == "walls")
	_floors_button.set_pressed_no_signal(surface == "floors")
	_refresh_group_menu()
	_refresh_grid()
	_refresh_status()


func _current_choice() -> Dictionary:
	if _preview.has(room_id):
		return (_preview[room_id] as Dictionary).duplicate()
	return SaveManager.get_room_finish(room_id)


func _revert_preview() -> void:
	for id: String in _preview.keys():
		var saved: Dictionary = SaveManager.get_room_finish(id)
		VILLA_DECOR.apply_room(get_tree(), id, str(saved["wall"]), str(saved["floor"]))
	_preview = {}


# --- Interface -----------------------------------------------------------------


func _build_interface() -> void:
	var dock: MarginContainer = MarginContainer.new()
	dock.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	dock.offset_left = -470
	dock.offset_right = 0
	# If the contents ever need more room, grow into the screen, not off it.
	dock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	dock.add_theme_constant_override("margin_top", 18)
	dock.add_theme_constant_override("margin_bottom", 18)
	dock.add_theme_constant_override("margin_right", 18)
	add_child(dock)

	_card = PanelContainer.new()
	_card.name = "DecorateCard"
	_card.add_theme_stylebox_override("panel", _panel_style())
	dock.add_child(_card)

	var contents: VBoxContainer = VBoxContainer.new()
	contents.add_theme_constant_override("separation", 10)
	_card.add_child(contents)
	contents.add_child(_make_label("Decorate", 26, TEXT_COLOR))
	var hint: Label = _make_label("Pick a room, then try wall and floor finishes. They show at once; nothing is kept until you press Keep.", 13, MUTED_COLOR)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(hint)

	_room_select = OptionButton.new()
	_room_select.name = "RoomSelect"
	for room: Array in VILLA_DECOR.ROOMS:
		_room_select.add_item(str(room[1]))
	_room_select.item_selected.connect(func(index: int) -> void: set_room(str(VILLA_DECOR.ROOMS[index][0])))
	contents.add_child(_room_select)

	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	contents.add_child(tabs)
	var group: ButtonGroup = ButtonGroup.new()
	_walls_button = _make_tab("Walls", group, "walls")
	_floors_button = _make_tab("Floors", group, "floors")
	tabs.add_child(_walls_button)
	tabs.add_child(_floors_button)
	_walls_button.set_pressed_no_signal(true)

	_group_select = OptionButton.new()
	_group_select.name = "GroupSelect"
	_group_select.item_selected.connect(func(_index: int) -> void: _refresh_grid())
	contents.add_child(_group_select)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contents.add_child(scroll)
	_grid = GridContainer.new()
	_grid.name = "SwatchGrid"
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_status_label = _make_label("", 13, MUTED_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(_status_label)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	contents.add_child(buttons)
	_keep_button = _make_button("Keep this look", func() -> void: keep_changes())
	_undo_button = _make_button("Undo", undo_changes)
	_close_button = _make_button("Close", close_panel)
	for button: Button in [_keep_button, _undo_button, _close_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(button)


func _make_tab(text: String, group: ButtonGroup, value: String) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.toggle_mode = true
	button.button_group = group
	button.custom_minimum_size.y = 36
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func() -> void: set_surface(value))
	return button


func _make_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size.y = 42
	button.pressed.connect(action)
	return button


func _select_room_in_menu() -> void:
	var index: int = VILLA_DECOR.room_ids().find(room_id)
	if index >= 0 and _room_select.selected != index:
		_room_select.select(index)


func _refresh_group_menu() -> void:
	_group_select.clear()
	_group_select.add_item("All finishes")
	_group_select.set_item_metadata(0, "")
	var groups: Dictionary = FINISH_LIBRARY.group_names(surface)
	for key: String in groups:
		_group_select.add_item(str(groups[key]))
		_group_select.set_item_metadata(_group_select.item_count - 1, key)
	_group_select.select(0)


func _refresh_grid() -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	var wanted_group: String = str(_group_select.get_item_metadata(_group_select.selected)) if _group_select.item_count > 0 else ""
	_grid.add_child(_make_swatch(ORIGINAL_ID, "Original", null))
	var finishes: Array[Dictionary] = FINISH_LIBRARY.walls() if surface == "walls" else FINISH_LIBRARY.floors()
	for entry: Dictionary in finishes:
		if wanted_group != "" and str(entry["group"]) != wanted_group:
			continue
		_grid.add_child(_make_swatch(str(entry["id"]), str(entry["name"]), entry))
	_refresh_grid_selection()


func _make_swatch(finish_id: String, title: String, entry: Variant) -> Button:
	var button: Button = Button.new()
	button.name = "Swatch_%s" % (finish_id if finish_id != "" else "original")
	button.set_meta("finish_id", finish_id)
	button.toggle_mode = true
	button.text = title
	button.tooltip_text = title
	button.icon = _swatch_icon(finish_id)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# The icon scales into the button, so it does not widen the grid.
	button.expand_icon = true
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	# Names wrap onto a second line so similar finishes stay tell-apart.
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.clip_text = true
	button.custom_minimum_size = Vector2(96, 104)
	button.add_theme_font_size_override("font_size", 11)
	button.pressed.connect(func() -> void: preview_finish(finish_id))
	return button


func _refresh_grid_selection() -> void:
	var current: Dictionary = _current_choice()
	var active: String = str(current["wall"] if surface == "walls" else current["floor"])
	for child: Node in _grid.get_children():
		if child is Button:
			(child as Button).set_pressed_no_signal(str(child.get_meta("finish_id", "")) == active)


func _refresh_status() -> void:
	var current: Dictionary = _current_choice()
	var wall: String = _finish_name(str(current["wall"]))
	var floor_name: String = _finish_name(str(current["floor"]))
	var text: String = "%s: walls %s, floor %s." % [VILLA_DECOR.room_name(room_id), wall, floor_name]
	if has_unsaved_changes():
		text += " Not kept yet."
	_status_label.text = text
	_keep_button.disabled = not has_unsaved_changes()
	_undo_button.disabled = not has_unsaved_changes()


func _finish_name(finish_id: String) -> String:
	if finish_id == "":
		return "original"
	var entry: Dictionary = FINISH_LIBRARY.get_finish(finish_id)
	return str(entry.get("name", finish_id)).to_lower()


## A small picture of the finish: its main colour with a band of its second one.
func _swatch_icon(finish_id: String) -> Texture2D:
	if _swatch_icons.has(finish_id):
		return _swatch_icons[finish_id]
	var image: Image = Image.create(SWATCH_SIZE.x, SWATCH_SIZE.y, false, Image.FORMAT_RGB8)
	if finish_id == "":
		image.fill(Color(0.85, 0.8, 0.72))
		for x: int in range(0, SWATCH_SIZE.x, 8):
			image.fill_rect(Rect2i(x, 0, 4, SWATCH_SIZE.y), Color(0.75, 0.68, 0.58))
	else:
		var main: Color = FINISH_LIBRARY.swatch_color(finish_id)
		var accent: Color = FINISH_LIBRARY.swatch_accent(finish_id)
		image.fill(main)
		var entry: Dictionary = FINISH_LIBRARY.get_finish(finish_id)
		if str(entry.get("kind", "")) == "pattern":
			for x: int in range(0, SWATCH_SIZE.x, 12):
				image.fill_rect(Rect2i(x, 0, 5, SWATCH_SIZE.y), accent)
		else:
			image.fill_rect(Rect2i(0, SWATCH_SIZE.y - 10, SWATCH_SIZE.x, 10), accent)
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_swatch_icons[finish_id] = texture
	return texture


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _panel_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.border_color = Color(0.67, 0.61, 0.48, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(20)
	return style
