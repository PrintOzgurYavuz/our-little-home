extends HBoxContainer
class_name AvatarChooser
## Two cards, one per character kind, each with a small turning 3D preview.
## Used when creating a home and in Settings.

signal kind_selected(kind: String)

const CARD_SIZE: Vector2 = Vector2(150, 190)
const LABELS: Dictionary = {"female": "Woman", "male": "Man"}

var selected_kind: String = Avatar.DEFAULT_KIND
var _buttons: Dictionary = {}
var _previews: Array[Avatar] = []


var _card_size: Vector2 = CARD_SIZE


func _init(start_kind: String = Avatar.DEFAULT_KIND, card_size: Vector2 = CARD_SIZE) -> void:
	_card_size = card_size
	selected_kind = Avatar.clean_kind(start_kind)
	name = "AvatarChooser"
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 14)
	for kind: String in Avatar.KINDS:
		add_child(_card(kind))
	_refresh()


func select(kind: String) -> void:
	selected_kind = Avatar.clean_kind(kind)
	_refresh()


func _process(delta: float) -> void:
	for preview: Avatar in _previews:
		preview.rotation.y += delta * 0.6


func _card(kind: String) -> Control:
	var button: Button = Button.new()
	button.name = "Choose_%s" % kind
	button.toggle_mode = true
	button.custom_minimum_size = _card_size
	button.tooltip_text = "Play as this character"
	button.pressed.connect(_on_card_pressed.bind(kind))
	_buttons[kind] = button

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 6
	box.offset_top = 6
	box.offset_right = -6
	box.offset_bottom = -6
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)

	var view_container: SubViewportContainer = SubViewportContainer.new()
	view_container.stretch = true
	view_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(view_container)
	var viewport: SubViewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	view_container.add_child(viewport)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35.0, -30.0, 0.0)
	light.light_energy = 1.1
	viewport.add_child(light)
	var environment: WorldEnvironment = WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.95, 0.9, 0.85)
	environment.environment.ambient_light_energy = 0.6
	viewport.add_child(environment)
	var avatar: Avatar = Avatar.new(kind)
	avatar.name = "Preview"
	avatar.rotation.y = PI
	viewport.add_child(avatar)
	_previews.append(avatar)
	var camera: Camera3D = Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0.0, 1.0, 4.0)
	camera.look_at_from_position(Vector3(0.0, 1.05, 4.0), Vector3(0.0, 0.92, 0.0), Vector3.UP)
	viewport.add_child(camera)

	var label: Label = Label.new()
	label.text = str(LABELS[kind])
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	return button


func _on_card_pressed(kind: String) -> void:
	selected_kind = kind
	_refresh()
	kind_selected.emit(kind)


func _refresh() -> void:
	for kind: String in _buttons:
		(_buttons[kind] as Button).set_pressed_no_signal(kind == selected_kind)
