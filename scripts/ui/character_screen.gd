extends Control
class_name CharacterScreen
## "Choose your character" from the main screen: every character with a
## turning preview. The choice is saved at once (the same setting as in
## Settings and when creating a home) and is used in every home.

signal back_requested

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.97)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)

var chooser: AvatarChooser
var _status_label: Label
var creator: CharacterCreator


func _init() -> void:
	name = "CharacterScreen"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_corner_radius_all(14)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var contents: VBoxContainer = VBoxContainer.new()
	contents.add_theme_constant_override("separation", 12)
	panel.add_child(contents)
	contents.add_child(_label("Choose your character", 28, TEXT_COLOR))
	contents.add_child(_label("Who you are in every home. Your partner sees this character too.", 15, MUTED_COLOR))
	chooser = AvatarChooser.new(SaveManager.get_avatar_kind(), Vector2(140, 182))
	chooser.kind_selected.connect(_on_selected)
	chooser.create_requested.connect(open_creator)
	contents.add_child(chooser)
	_status_label = _label("", 14, MUTED_COLOR)
	contents.add_child(_status_label)
	var back: Button = Button.new()
	back.name = "BackButton"
	back.text = "Done"
	back.custom_minimum_size = Vector2(160, 44)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: back_requested.emit())
	contents.add_child(back)


func open_screen() -> void:
	chooser.select(SaveManager.get_avatar_kind())
	_status_label.text = "Pick a look; it is saved at once."
	visible = true


func open_creator() -> void:
	if creator == null:
		creator = CharacterCreator.new()
		creator.closed.connect(_on_creator_closed)
		add_child(creator)
	creator.open_creator()


func _on_creator_closed(saved: bool) -> void:
	if saved:
		chooser.refresh_custom()
		chooser.select(SaveManager.get_avatar_kind())
		_status_label.text = "Your own character is saved and in use."


func close_screen() -> void:
	visible = false


func _on_selected(kind: String) -> void:
	var error: String = SaveManager.set_avatar_kind(kind)
	_status_label.text = error if error != "" else "Saved."


func _label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
