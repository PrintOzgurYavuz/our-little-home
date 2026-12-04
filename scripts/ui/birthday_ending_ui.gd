extends CanvasLayer
class_name BirthdayEndingUI

signal closed

const SHADE_COLOR: Color = Color(0.035, 0.045, 0.035, 0.88)
const PAPER_COLOR: Color = Color(0.92, 0.86, 0.74, 1.0)
const INK_COLOR: Color = Color(0.20, 0.17, 0.13, 1.0)
const MUTED_COLOR: Color = Color(0.48, 0.39, 0.27, 1.0)

var is_open: bool = false
var _is_closing: bool = false
var _player: CharacterBody3D
var _player_was_processing: bool = true
var _shade: ColorRect
var _card: PanelContainer
var _title_label: Label
var _subtitle_label: Label
var _image: TextureRect
var _image_fallback: Label
var _message_label: Label
var _dedication_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	hide()


func open_ending() -> void:
	if is_open:
		return
	var content: BirthdayContent = BirthdayContent.load_from_file()
	_apply_content(content)
	is_open = true
	_is_closing = false
	_player = get_parent().get_node_or_null("Player") as CharacterBody3D
	if is_instance_valid(_player):
		_player_was_processing = _player.is_physics_processing()
		_player.velocity = Vector3.ZERO
		_player.set_physics_process(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	show()
	_shade.modulate.a = 0.0
	_card.modulate.a = 0.0
	var initial_position: Vector2 = _card.position + Vector2(0, 28)
	_card.position = initial_position
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_shade, "modulate:a", 1.0, 0.3)
	tween.tween_property(_card, "modulate:a", 1.0, 0.3)
	tween.tween_property(_card, "position", initial_position - Vector2(0, 28), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var return_button: Button = get_node("CenterContainer/BirthdayCard/BirthdayContents/Buttons/ReturnButton")
	return_button.grab_focus()


func close_ending() -> void:
	if not is_open or _is_closing:
		return
	_is_closing = true
	var tween: Tween = create_tween()
	tween.tween_property(_shade, "modulate:a", 0.0, 0.16)
	tween.parallel().tween_property(_card, "modulate:a", 0.0, 0.16)
	tween.tween_callback(_finish_close)


func return_to_main_menu() -> void:
	is_open = false
	_is_closing = false
	_restore_player()
	hide()
	closed.emit()
	AppManager.return_to_menu()


func _build_interface() -> void:
	_shade = ColorRect.new()
	_shade.name = "Shade"
	_shade.color = SHADE_COLOR
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)

	var center: CenterContainer = CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.name = "BirthdayCard"
	_card.custom_minimum_size = Vector2(760, 620)
	_card.add_theme_stylebox_override("panel", _paper_style())
	center.add_child(_card)

	var contents: VBoxContainer = VBoxContainer.new()
	contents.name = "BirthdayContents"
	contents.add_theme_constant_override("separation", 14)
	_card.add_child(contents)
	_title_label = _make_label("", 34, INK_COLOR)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contents.add_child(_title_label)
	_subtitle_label = _make_label("", 16, MUTED_COLOR)
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(_subtitle_label)

	_image = TextureRect.new()
	_image.custom_minimum_size = Vector2(0, 230)
	_image.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	contents.add_child(_image)
	_image_fallback = _make_label("A moment at home, held close.", 14, MUTED_COLOR)
	_image_fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_image_fallback.visible = false
	contents.add_child(_image_fallback)

	_message_label = _make_label("", 20, INK_COLOR)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message_label.custom_minimum_size.y = 110
	contents.add_child(_message_label)
	_dedication_label = _make_label("", 16, MUTED_COLOR)
	_dedication_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dedication_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(_dedication_label)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	contents.add_child(buttons)
	var return_button: Button = Button.new()
	return_button.name = "ReturnButton"
	return_button.text = "Return to the house"
	return_button.custom_minimum_size = Vector2(220, 48)
	return_button.pressed.connect(close_ending)
	buttons.add_child(return_button)
	var menu_button: Button = Button.new()
	menu_button.name = "MainMenuButton"
	menu_button.text = "Main menu"
	menu_button.custom_minimum_size = Vector2(150, 48)
	menu_button.pressed.connect(return_to_main_menu)
	buttons.add_child(menu_button)
	_shade.modulate.a = 0.0
	_card.modulate.a = 0.0


func _apply_content(content: BirthdayContent) -> void:
	_title_label.text = content.title
	_subtitle_label.text = content.subtitle
	_subtitle_label.visible = content.subtitle != ""
	_message_label.text = content.main_message
	_dedication_label.text = content.dedication
	_dedication_label.visible = content.dedication != ""
	_image.texture = null
	_image.visible = false
	_image_fallback.visible = false

	var texture: Texture2D = _load_content_image(content)
	if texture != null:
		_image.texture = texture
		_image.visible = true
	elif content.image_path != "" or content.memory_id != "":
		_image_fallback.text = "The photograph is not available, but this message is here for you."
		_image_fallback.visible = true


func _load_content_image(content: BirthdayContent) -> Texture2D:
	if content.memory_id != "":
		var memory: MemoryRecord = SaveManager.get_memory(content.memory_id)
		if memory == null:
			return null
		return SaveManager.load_memory_image(memory)
	if content.image_path == "":
		return null
	if not (content.image_path.begins_with("res://content/birthday/") or content.image_path.begins_with("user://")):
		push_warning("Birthday image path must be under content/birthday or user data.")
		return null
	if content.image_path.begins_with("res://"):
		if not ResourceLoader.exists(content.image_path):
			return null
		var resource: Resource = ResourceLoader.load(content.image_path)
		return resource as Texture2D
	if not FileAccess.file_exists(content.image_path):
		return null
	var image: Image = Image.new()
	var error: Error = image.load(content.image_path)
	if error != OK or image.is_empty():
		push_warning("Could not load optional birthday image (error %d)." % error)
		return null
	return ImageTexture.create_from_image(image)


func _paper_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PAPER_COLOR
	style.border_color = Color(0.75, 0.63, 0.43, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(34)
	return style


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _finish_close() -> void:
	is_open = false
	_is_closing = false
	hide()
	_restore_player()
	closed.emit()


func _restore_player() -> void:
	if is_instance_valid(_player):
		_player.set_physics_process(_player_was_processing)
		_player.velocity = Vector3.ZERO
	_player = null
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
