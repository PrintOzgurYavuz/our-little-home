extends CanvasLayer
class_name SettingsPanel

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.98)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)

var is_open: bool = false
var _is_closing: bool = false
var _sensitivity_slider: HSlider
var _master_slider: HSlider
var _music_slider: HSlider
var _sfx_slider: HSlider
var _mute_toggle: CheckButton
var _avatar_chooser: AvatarChooser
var _close_button: Button
var _status_label: Label
var _save_timer: Timer
var _shade: ColorRect
var _card: PanelContainer
var _previous_focus: Control
var _settings: Dictionary
var _creator: CharacterCreator


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	_settings = SaveManager.get_user_settings()
	_load_controls()
	AudioManager.apply_settings(_settings)
	hide()


func open_panel() -> void:
	if is_open:
		return
	_settings = SaveManager.get_user_settings()
	_load_controls()
	_previous_focus = get_viewport().gui_get_focus_owner()
	is_open = true
	_is_closing = false
	show()
	_shade.modulate.a = 0.0
	_card.modulate.a = 0.0
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_shade, "modulate:a", 1.0, 0.18)
	tween.tween_property(_card, "modulate:a", 1.0, 0.18)
	if is_instance_valid(_close_button):
		_close_button.grab_focus()


func close_panel() -> void:
	if not is_open or _is_closing:
		return
	_save_timer.stop()
	_persist_settings()
	_is_closing = true
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_shade, "modulate:a", 0.0, 0.14)
	tween.tween_property(_card, "modulate:a", 0.0, 0.14)
	tween.chain().tween_callback(_finish_close)


func _finish_close() -> void:
	is_open = false
	_is_closing = false
	hide()
	if is_instance_valid(_previous_focus):
		_previous_focus.grab_focus()
	_previous_focus = null


func _build_interface() -> void:
	_shade = ColorRect.new()
	_shade.name = "Shade"
	_shade.color = Color(0.025, 0.035, 0.03, 0.82)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.name = "SettingsCard"
	_card.custom_minimum_size = Vector2(560, 0)
	_card.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(_card)

	var contents: VBoxContainer = VBoxContainer.new()
	contents.name = "Contents"
	contents.add_theme_constant_override("separation", 9)
	_card.add_child(contents)
	var heading: Label = _make_label("Settings", 28, TEXT_COLOR)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contents.add_child(heading)
	var subtitle: Label = _make_label("Make this home feel comfortable to explore.", 14, MUTED_COLOR)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contents.add_child(subtitle)

	_sensitivity_slider = _add_slider(contents, "Mouse sensitivity", 0.001, 0.006, 0.0001)
	_master_slider = _add_slider(contents, "Master volume", 0.0, 1.0, 0.01)
	_music_slider = _add_slider(contents, "Music volume", 0.0, 1.0, 0.01)
	_sfx_slider = _add_slider(contents, "Sound effects volume", 0.0, 1.0, 0.01)
	_mute_toggle = CheckButton.new()
	_mute_toggle.text = "Mute all audio"
	_mute_toggle.toggled.connect(_on_mute_toggled)
	contents.add_child(_mute_toggle)
	contents.add_child(_make_label("Your character (V in the house shows you from behind)", 14, MUTED_COLOR))
	_avatar_chooser = AvatarChooser.new(SaveManager.get_avatar_kind(), Vector2(58, 88), 5)
	_avatar_chooser.kind_selected.connect(_on_avatar_selected)
	_avatar_chooser.create_requested.connect(open_creator)
	contents.add_child(_avatar_chooser)
	_status_label = _make_label("", 13, MUTED_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(_status_label)
	_close_button = Button.new()
	_close_button.name = "CloseButton"
	_close_button.text = "Done"
	_close_button.custom_minimum_size.y = 44
	_close_button.pressed.connect(close_panel)
	contents.add_child(_close_button)

	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.4
	_save_timer.timeout.connect(_persist_settings)
	add_child(_save_timer)


func _add_slider(parent: VBoxContainer, title: String, minimum: float, maximum: float, step: float) -> HSlider:
	var row: VBoxContainer = VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	row.add_child(_make_label(title, 14, MUTED_COLOR))
	var slider: HSlider = HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.custom_minimum_size.y = 24
	slider.value_changed.connect(_on_slider_changed)
	row.add_child(slider)
	return slider


func _load_controls() -> void:
	if _sensitivity_slider == null:
		return
	_sensitivity_slider.set_value_no_signal(float(_settings.get("mouse_sensitivity", 0.002)))
	_master_slider.set_value_no_signal(float(_settings.get("master_volume", 1.0)))
	_music_slider.set_value_no_signal(float(_settings.get("music_volume", 0.7)))
	_sfx_slider.set_value_no_signal(float(_settings.get("sfx_volume", 0.8)))
	_mute_toggle.set_pressed_no_signal(bool(_settings.get("audio_muted", false)))
	_avatar_chooser.select(str(_settings.get("avatar", Avatar.DEFAULT_KIND)))


func open_creator() -> void:
	if _creator == null:
		_creator = CharacterCreator.new()
		_creator.closed.connect(_on_creator_closed)
		add_child(_creator)
	_creator.open_creator()


func _on_creator_closed(saved: bool) -> void:
	if saved:
		_avatar_chooser.refresh_custom()
		_avatar_chooser.select(SaveManager.get_avatar_kind())
		_status_label.text = "Your own character is saved and in use."
	if is_instance_valid(_close_button):
		_close_button.grab_focus()


func _on_avatar_selected(kind: String) -> void:
	_save_timer.stop()
	_persist_settings()
	var error: String = SaveManager.set_avatar_kind(kind)
	_status_label.text = error if error != "" else "Character changed."
	_settings = SaveManager.get_user_settings()


func _on_slider_changed(_value: float) -> void:
	_update_settings_from_controls()
	_apply_settings()


func _on_mute_toggled(_pressed: bool) -> void:
	_update_settings_from_controls()
	_apply_settings()
	_save_timer.stop()
	_persist_settings()


func _update_settings_from_controls() -> void:
	_settings = {
		"mouse_sensitivity": _sensitivity_slider.value,
		"master_volume": _master_slider.value,
		"music_volume": _music_slider.value,
		"sfx_volume": _sfx_slider.value,
		"audio_muted": _mute_toggle.button_pressed,
	}


func _apply_settings() -> void:
	AudioManager.apply_settings(_settings)
	for node: Node in get_tree().get_nodes_in_group("player"):
		if node is PlayerController:
			(node as PlayerController).mouse_sensitivity = float(_settings["mouse_sensitivity"])
	_save_timer.start()


func _persist_settings() -> void:
	_update_settings_from_controls()
	var result: Dictionary = SaveManager.save_user_settings(_settings)
	if result.has("error"):
		_status_label.text = str(result["error"])
		return
	_settings = result["settings"]
	_status_label.text = "Settings saved on this device."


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
	style.set_content_margin_all(22)
	return style
