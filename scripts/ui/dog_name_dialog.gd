extends CanvasLayer
class_name DogNameDialog
## A small "Your dog" box: the breed (changes at once) and a name field
## with Save and Cancel. Enter saves the name, Esc cancels it. While it is open the text field has the focus, so
## the player does not move (UIManager.blocks_player_movement).

signal closed(saved: bool)

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.97)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)

var name_field: LineEdit
var status_label: Label
var breed_buttons: Dictionary = {}
var _previous_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED


func _init() -> void:
	name = "DogNameDialog"
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_corner_radius_all(14)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title: Label = Label.new()
	title.text = "Your dog"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", TEXT_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var breeds: GridContainer = GridContainer.new()
	breeds.name = "Breeds"
	breeds.columns = 3
	breeds.add_theme_constant_override("h_separation", 6)
	breeds.add_theme_constant_override("v_separation", 6)
	box.add_child(breeds)
	var group: ButtonGroup = ButtonGroup.new()
	for breed: String in SaveManager.DOG_BREEDS:
		var button: Button = Button.new()
		button.name = "Breed_%s" % breed
		button.text = str(FamilyDog.BREED_LABELS.get(breed, breed.capitalize()))
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size = Vector2(150, 34)
		button.button_pressed = breed == SaveManager.get_dog_breed()
		button.pressed.connect(choose_breed.bind(breed))
		breeds.add_child(button)
		breed_buttons[breed] = button
	var name_title: Label = Label.new()
	name_title.text = "Name"
	name_title.add_theme_color_override("font_color", MUTED_COLOR)
	box.add_child(name_title)
	name_field = LineEdit.new()
	name_field.name = "NameField"
	name_field.placeholder_text = "Biscuit, Luna, Max ..."
	name_field.max_length = SaveManager.MAX_PET_NAME_LENGTH
	name_field.custom_minimum_size = Vector2(300, 40)
	name_field.text = SaveManager.get_dog_name()
	name_field.text_submitted.connect(func(_text: String) -> void: save())
	box.add_child(name_field)
	status_label = Label.new()
	status_label.add_theme_color_override("font_color", MUTED_COLOR)
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.text = "Enter to save, Esc to cancel."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status_label)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	var cancel: Button = Button.new()
	cancel.name = "CancelButton"
	cancel.text = "Cancel"
	cancel.custom_minimum_size = Vector2(120, 38)
	cancel.pressed.connect(close.bind(false))
	buttons.add_child(cancel)
	var save_button: Button = Button.new()
	save_button.name = "SaveButton"
	save_button.text = "Save"
	save_button.custom_minimum_size = Vector2(120, 38)
	save_button.pressed.connect(save)
	buttons.add_child(save_button)
	_previous_mouse_mode = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	name_field.grab_focus.call_deferred()
	name_field.select_all.call_deferred()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close(false)


func choose_breed(breed: String) -> void:
	var error: String = SaveManager.set_dog_breed(breed)
	status_label.text = error if error != "" else "Breed changed."
	name_field.grab_focus()


func save() -> void:
	var error: String = SaveManager.set_dog_name(name_field.text)
	if error != "":
		status_label.text = error
		return
	close(true)


func close(saved: bool) -> void:
	if is_queued_for_deletion():
		return
	Input.set_mouse_mode(_previous_mouse_mode)
	closed.emit(saved)
	queue_free()
