extends CanvasLayer
class_name MaterialPanel
## Change the materials of one object: pick a surface (slot), browse the
## materials that suit it, see each one on the object at once, then keep the
## look or go back. Opened by aiming at a customisable object and interacting.
## Nothing is saved until "Keep this look"; closing puts the saved look back.

const MATERIAL_LIBRARY = preload("res://scripts/customization/material_library.gd")
const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.96)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)
const SWATCH_SIZE: Vector2i = Vector2i(96, 40)

signal closed

var is_open: bool = false
var target: CustomizableObject
var slot_id: String = ""
var _title: Label
var _slot_select: OptionButton
var _category_select: OptionButton
var _grid: GridContainer
var _status_label: Label
var _keep_button: Button
var _undo_button: Button
var _original_button: Button
var _close_button: Button
var _swatch_icons: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_interface()
	hide()


func open_for(object: CustomizableObject) -> void:
	if not is_instance_valid(object):
		return
	if is_open:
		close_panel()
	MATERIAL_LIBRARY.ensure_loaded()
	target = object
	_title.text = object.display_name
	_slot_select.clear()
	for id: String in object.slot_ids():
		var count: int = object.surface_count(id)
		_slot_select.add_item("%s%s" % [object.slot_label(id), "" if count == 1 else "  ·  %d parts" % count])
		_slot_select.set_item_metadata(_slot_select.item_count - 1, id)
	is_open = true
	show()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if object.slot_ids().is_empty():
		slot_id = ""
		_refresh_categories()
		_refresh_grid()
		_status_label.text = "This object has no surfaces that can change."
		_set_buttons()
	else:
		set_slot(object.slot_ids()[0])
	_close_button.grab_focus()


## Closing without keeping puts the saved look back.
func close_panel() -> void:
	if not is_open:
		return
	if is_instance_valid(target):
		target.discard_preview()
	is_open = false
	target = null
	hide()
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	closed.emit()


func set_slot(new_slot: String) -> void:
	if not is_instance_valid(target) or not target.has_slot(new_slot):
		return
	slot_id = new_slot
	for index: int in _slot_select.item_count:
		if str(_slot_select.get_item_metadata(index)) == new_slot and _slot_select.selected != index:
			_slot_select.select(index)
	_refresh_categories()
	_refresh_grid()
	_refresh_status()


## Shows a material on the current slot without saving. Returns "" or an error.
func preview_material(material_id: String) -> String:
	if not is_instance_valid(target):
		return "Nothing is selected."
	var error: String = target.preview_material(slot_id, material_id)
	if error != "":
		_status_label.text = error
		return error
	_refresh_grid_selection()
	_refresh_status()
	return ""


func keep_changes() -> String:
	if not is_instance_valid(target):
		return "Nothing is selected."
	var error: String = target.keep_changes()
	if error != "":
		_status_label.text = error
		return error
	_refresh_grid_selection()
	_refresh_status()
	_status_label.text = "Kept. %s" % _status_label.text
	return ""


func undo_changes() -> void:
	if is_instance_valid(target):
		target.discard_preview()
	_refresh_grid_selection()
	_refresh_status()


## Previews the original look on every surface (Keep saves it).
func preview_original() -> void:
	if is_instance_valid(target):
		target.preview_all_original()
	_refresh_grid_selection()
	_refresh_status()


# --- Interface -----------------------------------------------------------------


func _build_interface() -> void:
	var dock: MarginContainer = MarginContainer.new()
	dock.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	dock.offset_left = -470
	dock.offset_right = 0
	dock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	for side: String in ["margin_top", "margin_bottom", "margin_right"]:
		dock.add_theme_constant_override(side, 18)
	add_child(dock)

	var card: PanelContainer = PanelContainer.new()
	card.name = "MaterialCard"
	card.add_theme_stylebox_override("panel", _panel_style())
	dock.add_child(card)
	var contents: VBoxContainer = VBoxContainer.new()
	contents.add_theme_constant_override("separation", 10)
	card.add_child(contents)

	_title = _make_label("", 26, TEXT_COLOR)
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	contents.add_child(_title)
	var hint: Label = _make_label("Pick a surface, then try materials that suit it. They show at once; nothing is kept until you press Keep.", 13, MUTED_COLOR)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(hint)

	_slot_select = OptionButton.new()
	_slot_select.name = "SlotSelect"
	_slot_select.item_selected.connect(func(index: int) -> void: set_slot(str(_slot_select.get_item_metadata(index))))
	contents.add_child(_slot_select)

	_category_select = OptionButton.new()
	_category_select.name = "CategorySelect"
	_category_select.item_selected.connect(func(_index: int) -> void: _refresh_grid())
	contents.add_child(_category_select)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contents.add_child(scroll)
	_grid = GridContainer.new()
	_grid.name = "MaterialGrid"
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_status_label = _make_label("", 13, MUTED_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(_status_label)

	var row_one: HBoxContainer = HBoxContainer.new()
	row_one.add_theme_constant_override("separation", 8)
	contents.add_child(row_one)
	_keep_button = _make_button("Keep this look", func() -> void: keep_changes())
	_undo_button = _make_button("Undo", undo_changes)
	row_one.add_child(_keep_button)
	row_one.add_child(_undo_button)
	var row_two: HBoxContainer = HBoxContainer.new()
	row_two.add_theme_constant_override("separation", 8)
	contents.add_child(row_two)
	_original_button = _make_button("All original", preview_original)
	_close_button = _make_button("Close", close_panel)
	row_two.add_child(_original_button)
	row_two.add_child(_close_button)


func _make_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size.y = 40
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	return button


func _refresh_categories() -> void:
	_category_select.clear()
	_category_select.add_item("All suitable materials")
	_category_select.set_item_metadata(0, "")
	if is_instance_valid(target) and slot_id != "":
		for category: String in MATERIAL_LIBRARY.compatible_categories(target.slot_category(slot_id)):
			_category_select.add_item(MATERIAL_LIBRARY.category_name(category))
			_category_select.set_item_metadata(_category_select.item_count - 1, category)
	_category_select.select(0)


func _refresh_grid() -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	if not is_instance_valid(target) or slot_id == "":
		return
	var wanted: String = str(_category_select.get_item_metadata(_category_select.selected)) if _category_select.item_count > 0 else ""
	_grid.add_child(_make_swatch(CustomizableObject.ORIGINAL, "Original"))
	for entry: Dictionary in target.compatible_materials(slot_id):
		if wanted != "" and str(entry["category"]) != wanted:
			continue
		_grid.add_child(_make_swatch(str(entry["id"]), str(entry["name"])))
	_refresh_grid_selection()


func _make_swatch(material_id: String, title: String) -> Button:
	var button: Button = Button.new()
	button.name = "Swatch_%s" % (material_id if material_id != "" else "original")
	button.set_meta("material_id", material_id)
	button.toggle_mode = true
	button.text = title
	button.tooltip_text = title
	button.icon = _swatch_icon(material_id)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.clip_text = true
	button.custom_minimum_size = Vector2(96, 92)
	button.add_theme_font_size_override("font_size", 11)
	button.pressed.connect(func() -> void: preview_material(material_id))
	return button


func _refresh_grid_selection() -> void:
	var active: String = target.current_choice(slot_id) if is_instance_valid(target) and slot_id != "" else ""
	for child: Node in _grid.get_children():
		if child is Button:
			(child as Button).set_pressed_no_signal(str(child.get_meta("material_id", "")) == active)


func _refresh_status() -> void:
	if not is_instance_valid(target) or slot_id == "":
		_set_buttons()
		return
	var choice: String = target.current_choice(slot_id)
	var shown: String = "original" if choice == "" else str(MATERIAL_LIBRARY.get_entry(choice).get("name", choice)).to_lower()
	var text: String = "%s: %s." % [target.slot_label(slot_id), shown]
	if target.has_unsaved_changes():
		text += " Not kept yet."
	_status_label.text = text
	_set_buttons()


func _set_buttons() -> void:
	var dirty: bool = is_instance_valid(target) and target.has_unsaved_changes()
	_keep_button.disabled = not dirty
	_undo_button.disabled = not dirty
	_original_button.disabled = not is_instance_valid(target) or target.slot_ids().is_empty()


## A small picture of the material: its colour with a lighter band for sheen.
func _swatch_icon(material_id: String) -> Texture2D:
	if _swatch_icons.has(material_id):
		return _swatch_icons[material_id]
	var image: Image = Image.create(SWATCH_SIZE.x, SWATCH_SIZE.y, false, Image.FORMAT_RGB8)
	if material_id == "":
		image.fill(Color(0.85, 0.8, 0.72))
		for x: int in range(0, SWATCH_SIZE.x, 8):
			image.fill_rect(Rect2i(x, 0, 4, SWATCH_SIZE.y), Color(0.75, 0.68, 0.58))
	else:
		var colour: Color = MATERIAL_LIBRARY.swatch_color(material_id)
		image.fill(colour)
		var entry: Dictionary = MATERIAL_LIBRARY.get_entry(material_id)
		var shine: float = (1.0 - float(entry.get("roughness", 0.7))) * 0.35 + float(entry.get("metallic", 0.0)) * 0.25
		image.fill_rect(Rect2i(0, 6, SWATCH_SIZE.x, 6), colour.lightened(shine))
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_swatch_icons[material_id] = texture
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
