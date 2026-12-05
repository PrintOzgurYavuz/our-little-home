extends CanvasLayer
class_name FurnishPanel
## Furnish: choose which library model stands at each furniture place. Pick a
## room and a place, browse the models that suit it (filtered by style), see
## each one in the house at once, then keep the look or go back. "Whole room"
## tries one style on every place of the room. Opened from the pause menu;
## the panel sits at the side so the room stays visible behind it. Nothing is
## saved until "Keep this look".

const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.96)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)
const THUMBNAIL_DIR: String = "res://assets/thumbnails/models/"
const ORIGINAL: String = ""

var is_open: bool = false
var room_id: String = ""
var place_id: String = ""
var _places: FurniturePlaces
var _room_select: OptionButton
var _place_select: OptionButton
var _style_select: OptionButton
var _room_style_select: OptionButton
var _grid: GridContainer
var _status_label: Label
var _keep_button: Button
var _undo_button: Button
var _materials_button: Button
var _close_button: Button
var _icons: Dictionary = {}
var _opened_from_pause: bool = false
## Pressing Try again with the same style in the same room shows its next variant.
var _room_style_round: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_interface()
	hide()


## Opens on a room (the one the player stands in) and, if given, a place.
func open_panel(start_room: String = "", start_place: String = "") -> void:
	if is_open:
		return
	_places = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	if _places == null:
		push_warning("Furnish needs the villa (no FurniturePlaces in the scene).")
		return
	_places.collect_places()
	_opened_from_pause = AppManager.is_paused
	UIManager.set_pause_menu_visible(false)
	is_open = true
	show()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_fill_room_menu()
	var rooms: Array = _places.rooms()
	var wanted: String = start_room
	if start_place != "" and _places.has_place(start_place):
		wanted = _places.place_room(start_place)
	var found: bool = false
	for room: Array in rooms:
		if str(room[0]) == wanted:
			found = true
	if not found and not rooms.is_empty():
		wanted = str(rooms[0][0])
	set_room(wanted)
	if start_place != "" and _places.has_place(start_place):
		set_place(start_place)
	_close_button.grab_focus()


## Closing without keeping puts every previewed place back the way it was saved.
func close_panel() -> void:
	if not is_open:
		return
	if is_instance_valid(_places):
		_places.discard_preview()
	is_open = false
	hide()
	if _opened_from_pause and AppManager.is_paused:
		UIManager.set_pause_menu_visible(true)
	elif not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func has_unsaved_changes() -> bool:
	return is_instance_valid(_places) and _places.has_unsaved_changes()


func set_room(new_room: String) -> void:
	if not is_instance_valid(_places):
		return
	var place_list: Array[String] = _places.places_in_room(new_room)
	if place_list.is_empty():
		return
	room_id = new_room
	for index: int in _room_select.item_count:
		if str(_room_select.get_item_metadata(index)) == room_id and _room_select.selected != index:
			_room_select.select(index)
	_place_select.clear()
	for id: String in place_list:
		_place_select.add_item(_place_label(id))
		_place_select.set_item_metadata(_place_select.item_count - 1, id)
	_fill_room_style_menu()
	set_place(place_list[0])


func set_place(new_place: String) -> void:
	if not is_instance_valid(_places) or not _places.has_place(new_place):
		return
	place_id = new_place
	for index: int in _place_select.item_count:
		if str(_place_select.get_item_metadata(index)) == place_id and _place_select.selected != index:
			_place_select.select(index)
	_fill_style_menu()
	_refresh_grid()
	_refresh_status()


## Shows a model at the current place without saving it.
func preview_model(asset_id: String) -> String:
	var error: String = _places.preview(place_id, asset_id)
	if error != "":
		_status_label.text = error
		return error
	_refresh_place_labels()
	_refresh_grid_selection()
	_refresh_status()
	return ""


## Tries one style on every place of the room. The first try gives each place
## its first model of that style; trying the same style again moves every place
## on to its next model of the style (variant 2, 3, then back to 1). Places with
## no model of the style keep what they show.
func preview_room_style(style: String) -> int:
	var key: String = "%s/%s" % [room_id, style]
	var round_index: int = int(_room_style_round.get(key, -1)) + 1
	_room_style_round[key] = round_index
	var changed: int = 0
	for id: String in _places.places_in_room(room_id):
		var of_style: Array[String] = []
		for asset_id: String in _places.candidates(id):
			if FurniturePlaces.style_of(asset_id) == style:
				of_style.append(asset_id)
		if of_style.is_empty():
			continue
		if _places.preview(id, of_style[round_index % of_style.size()]) == "":
			changed += 1
	_refresh_place_labels()
	_refresh_grid_selection()
	_refresh_status()
	_status_label.text = "%s style on %d pieces. %s" % [FurniturePlaces.style_name(style), changed, _status_label.text]
	return changed


## Puts the original piece back on every place of the room (still needs Keep).
func preview_room_original() -> void:
	for id: String in _places.places_in_room(room_id):
		_places.preview(id, ORIGINAL)
	_refresh_place_labels()
	_refresh_grid_selection()
	_refresh_status()


## Saves every previewed place. Returns "" or the error.
func keep_changes() -> String:
	var error: String = _places.keep_changes()
	if error != "":
		_status_label.text = error
		return error
	_refresh_place_labels()
	_refresh_status()
	_status_label.text = "Kept. %s" % _status_label.text
	return ""


func undo_changes() -> void:
	_places.discard_preview()
	_refresh_place_labels()
	_refresh_grid_selection()
	_refresh_status()


## Opens the material panel for the model at this place; Furnish comes back
## when it closes.
func open_materials() -> void:
	var object: CustomizableObject = _places.customizable_at(place_id)
	if object == null or has_unsaved_changes():
		return
	var back_room: String = room_id
	var back_place: String = place_id
	var from_pause: bool = _opened_from_pause
	is_open = false
	hide()
	var panel: MaterialPanel = UIManager.get_material_panel()
	if panel == null:
		return
	var come_back: Callable = func() -> void:
		if from_pause and AppManager.is_paused and not UIManager.is_furnish_open():
			open_panel(back_room, back_place)
	panel.closed.connect(come_back, CONNECT_ONE_SHOT)
	UIManager.open_material_panel(object)


# --- Interface -----------------------------------------------------------------


func _build_interface() -> void:
	var dock: MarginContainer = MarginContainer.new()
	dock.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	dock.offset_left = -500
	dock.offset_right = 0
	dock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	dock.add_theme_constant_override("margin_top", 18)
	dock.add_theme_constant_override("margin_bottom", 18)
	dock.add_theme_constant_override("margin_right", 18)
	add_child(dock)

	var card: PanelContainer = PanelContainer.new()
	card.name = "FurnishCard"
	card.add_theme_stylebox_override("panel", _panel_style())
	dock.add_child(card)

	var contents: VBoxContainer = VBoxContainer.new()
	contents.add_theme_constant_override("separation", 8)
	card.add_child(contents)
	contents.add_child(_make_label("Furnish", 26, TEXT_COLOR))
	var hint: Label = _make_label("Pick a room and a place, then try pieces from the library. They show at once; nothing is kept until you press Keep.", 13, MUTED_COLOR)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(hint)

	_room_select = OptionButton.new()
	_room_select.name = "RoomSelect"
	_room_select.item_selected.connect(func(index: int) -> void: set_room(str(_room_select.get_item_metadata(index))))
	contents.add_child(_room_select)

	_place_select = OptionButton.new()
	_place_select.name = "PlaceSelect"
	_place_select.clip_text = true
	_place_select.item_selected.connect(func(index: int) -> void: set_place(str(_place_select.get_item_metadata(index))))
	contents.add_child(_place_select)

	_style_select = OptionButton.new()
	_style_select.name = "StyleSelect"
	_style_select.item_selected.connect(func(_index: int) -> void: _refresh_grid())
	contents.add_child(_style_select)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contents.add_child(scroll)
	_grid = GridContainer.new()
	_grid.name = "ModelGrid"
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	var room_row: HBoxContainer = HBoxContainer.new()
	room_row.add_theme_constant_override("separation", 6)
	contents.add_child(room_row)
	var room_label: Label = _make_label("Whole room:", 13, MUTED_COLOR)
	room_row.add_child(room_label)
	_room_style_select = OptionButton.new()
	_room_style_select.name = "RoomStyleSelect"
	_room_style_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room_row.add_child(_room_style_select)
	var try_button: Button = _make_button("Try", func() -> void:
		var style: String = str(_room_style_select.get_item_metadata(_room_style_select.selected)) if _room_style_select.item_count > 0 else ""
		if style == "original":
			preview_room_original()
		elif style != "":
			preview_room_style(style))
	try_button.name = "TryRoomStyle"
	try_button.custom_minimum_size = Vector2(70, 36)
	room_row.add_child(try_button)

	_status_label = _make_label("", 13, MUTED_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(_status_label)

	var buttons: GridContainer = GridContainer.new()
	buttons.columns = 2
	buttons.add_theme_constant_override("h_separation", 8)
	buttons.add_theme_constant_override("v_separation", 8)
	contents.add_child(buttons)
	_keep_button = _make_button("Keep this look", func() -> void: keep_changes())
	_undo_button = _make_button("Undo", undo_changes)
	_materials_button = _make_button("Change materials", open_materials)
	_close_button = _make_button("Close", close_panel)
	for button: Button in [_keep_button, _undo_button, _materials_button, _close_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(button)


func _fill_room_menu() -> void:
	_room_select.clear()
	for room: Array in _places.rooms():
		_room_select.add_item(str(room[1]))
		_room_select.set_item_metadata(_room_select.item_count - 1, str(room[0]))


func _fill_style_menu() -> void:
	_style_select.clear()
	_style_select.add_item("All styles")
	_style_select.set_item_metadata(0, "")
	var present: Dictionary = {}
	for asset_id: String in _places.candidates(place_id):
		present[FurniturePlaces.style_of(asset_id)] = true
	for style: String in FurniturePlaces.STYLE_ORDER:
		if present.has(style):
			_style_select.add_item(FurniturePlaces.style_name(style))
			_style_select.set_item_metadata(_style_select.item_count - 1, style)
	_style_select.select(0)


func _fill_room_style_menu() -> void:
	_room_style_select.clear()
	var present: Dictionary = {}
	for id: String in _places.places_in_room(room_id):
		for asset_id: String in _places.candidates(id):
			present[FurniturePlaces.style_of(asset_id)] = true
	for style: String in FurniturePlaces.STYLE_ORDER:
		if present.has(style):
			_room_style_select.add_item(FurniturePlaces.style_name(style))
			_room_style_select.set_item_metadata(_room_style_select.item_count - 1, style)
	_room_style_select.add_item("Original pieces")
	_room_style_select.set_item_metadata(_room_style_select.item_count - 1, "original")
	_room_style_select.select(0)


func _refresh_grid() -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	var wanted: String = str(_style_select.get_item_metadata(_style_select.selected)) if _style_select.item_count > 0 else ""
	_grid.add_child(_make_tile(ORIGINAL, "Original"))
	for asset_id: String in _places.candidates(place_id):
		if wanted != "" and FurniturePlaces.style_of(asset_id) != wanted:
			continue
		_grid.add_child(_make_tile(asset_id, ASSET_CATALOG.display_name(asset_id)))
	_refresh_grid_selection()


func _make_tile(asset_id: String, title: String) -> Button:
	var button: Button = Button.new()
	button.name = "Model_%s" % (asset_id if asset_id != "" else "original")
	button.set_meta("asset_id", asset_id)
	button.toggle_mode = true
	button.text = title
	button.tooltip_text = title if asset_id == "" else "%s\n%s" % [title, FurniturePlaces.style_name(FurniturePlaces.style_of(asset_id))]
	button.icon = _thumbnail(asset_id)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.clip_text = true
	button.custom_minimum_size = Vector2(136, 168)
	button.add_theme_font_size_override("font_size", 11)
	button.pressed.connect(func() -> void: preview_model(asset_id))
	return button


func _refresh_grid_selection() -> void:
	var active: String = _places.current_choice(place_id)
	for child: Node in _grid.get_children():
		if child is Button:
			(child as Button).set_pressed_no_signal(str(child.get_meta("asset_id", "")) == active)


func _refresh_place_labels() -> void:
	for index: int in _place_select.item_count:
		_place_select.set_item_text(index, _place_label(str(_place_select.get_item_metadata(index))))


func _place_label(id: String) -> String:
	var choice: String = _places.current_choice(id)
	var piece: String = "original" if choice == ORIGINAL else ASSET_CATALOG.display_name(choice)
	return "%s  ·  %s" % [_places.place_name(id), piece]


func _refresh_status() -> void:
	var choice: String = _places.current_choice(place_id)
	var text: String = "%s: %s." % [_places.place_name(place_id), "original piece" if choice == ORIGINAL else ASSET_CATALOG.display_name(choice)]
	var unsaved: int = _places.unsaved_places().size()
	if unsaved > 0:
		text += " %d not kept yet." % unsaved if unsaved > 1 else " Not kept yet."
	_status_label.text = text
	_keep_button.disabled = unsaved == 0
	_undo_button.disabled = unsaved == 0
	_materials_button.disabled = unsaved > 0 or _places.customizable_at(place_id) == null
	_materials_button.tooltip_text = "Keep the look first." if unsaved > 0 else ("Choose a library piece first." if _places.customizable_at(place_id) == null else "Change the colours and fabrics of this piece.")


## A picture of the model made by tools/thumbnails.tscn, or a plain tile.
func _thumbnail(asset_id: String) -> Texture2D:
	if _icons.has(asset_id):
		return _icons[asset_id]
	var texture: Texture2D = null
	var path: String = THUMBNAIL_DIR + asset_id + ".png"
	if asset_id != "" and ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	if texture == null:
		var image: Image = Image.create(96, 96, false, Image.FORMAT_RGB8)
		image.fill(Color(0.85, 0.8, 0.72) if asset_id == "" else Color(0.32, 0.38, 0.34))
		if asset_id == "":
			for x: int in range(0, 96, 8):
				image.fill_rect(Rect2i(x, 0, 4, 96), Color(0.75, 0.68, 0.58))
		texture = ImageTexture.create_from_image(image)
	_icons[asset_id] = texture
	return texture


func _make_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size.y = 40
	button.pressed.connect(action)
	return button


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
	style.set_content_margin_all(18)
	return style
