extends HBoxContainer
class_name AvatarChooser
## The characters to play as, in two sides: Women on the left, Men on the
## right. One card per character, with only a small turning 3D preview (no
## name: the look is enough). Used on the main menu's character screen, when
## creating a home and in Settings. A third side, "Yours", holds the player's
## own character from the character creator and a button to make or change it.

signal kind_selected(kind: String)
## The "Create" / "Edit" button under the player's own character.
signal create_requested

const CARD_SIZE: Vector2 = Vector2(124, 160)
## Cards per row on each side.
const COLUMNS_PER_SIDE: int = 3
const SIDES: Array[Dictionary] = [
	{"name": "WomenSide", "title": "Women", "kinds": ["female", "amara", "mei", "priya", "freya", "sofie"]},
	{"name": "MenSide", "title": "Men", "kinds": ["male", "kwame", "kenji", "omar", "mateo", "lukas"]},
	{"name": "OwnSide", "title": "Yours", "kinds": ["custom"]},
]

var selected_kind: String = Avatar.DEFAULT_KIND
var _buttons: Dictionary = {}
var _previews: Array[Avatar] = []
var _card_size: Vector2 = CARD_SIZE
var _create_button: Button


func _init(start_kind: String = Avatar.DEFAULT_KIND, card_size: Vector2 = CARD_SIZE, columns_per_side: int = COLUMNS_PER_SIDE) -> void:
	_card_size = card_size
	selected_kind = Avatar.clean_kind(start_kind)
	name = "AvatarChooser"
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 18)
	var placed: Array[String] = []
	for index: int in SIDES.size():
		var side: Dictionary = SIDES[index]
		if index > 0:
			add_child(VSeparator.new())
		var column: VBoxContainer = VBoxContainer.new()
		column.name = side["name"]
		column.add_theme_constant_override("separation", 8)
		add_child(column)
		var title: Label = Label.new()
		title.name = "Title"
		title.text = side["title"]
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 18)
		column.add_child(title)
		var grid: GridContainer = GridContainer.new()
		grid.name = "Cards"
		grid.columns = columns_per_side
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		column.add_child(grid)
		if side["name"] == "OwnSide":
			grid.columns = 1
		for kind: String in side["kinds"]:
			if Avatar.KINDS.has(kind):
				grid.add_child(_card(kind))
				placed.append(kind)
		if side["name"] == "OwnSide":
			var create: Button = Button.new()
			create.name = "CreateButton"
			create.tooltip_text = "Make your own character: body, face, hair and clothes"
			create.pressed.connect(func() -> void: create_requested.emit())
			column.add_child(create)
			_create_button = create
	# A character added to Avatar.KINDS but not to a side still shows up.
	for kind: String in Avatar.KINDS:
		if not placed.has(kind):
			push_warning("AvatarChooser: %s is on no side." % kind)
			(get_child(get_child_count() - 1).get_node("Cards") as GridContainer).add_child(_card(kind))
	_refresh()


func select(kind: String) -> void:
	selected_kind = Avatar.clean_kind(kind)
	_refresh()


## Rebuilds the "Yours" preview after the look was saved.
func refresh_custom() -> void:
	for preview: Avatar in _previews:
		if preview.kind == Avatar.CUSTOM_KIND:
			preview.set_kind(Avatar.CUSTOM_KIND)
	_refresh()


func _process(delta: float) -> void:
	for preview: Avatar in _previews:
		preview.rotation.y += delta * 0.6


func _card(kind: String) -> Control:
	var button: Button = Button.new()
	button.name = "Choose_%s" % kind
	button.toggle_mode = true
	button.custom_minimum_size = _card_size
	button.tooltip_text = "Play as your own character" if kind == Avatar.CUSTOM_KIND else "Play as this character"
	button.pressed.connect(_on_card_pressed.bind(kind))
	_buttons[kind] = button

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 4
	box.offset_top = 4
	box.offset_right = -4
	box.offset_bottom = -4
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

	return button


func _on_card_pressed(kind: String) -> void:
	if kind == Avatar.CUSTOM_KIND and not SaveManager.has_custom_look():
		# Nothing made yet: open the creator first.
		_refresh()
		create_requested.emit()
		return
	selected_kind = kind
	_refresh()
	kind_selected.emit(kind)


func _refresh() -> void:
	for kind: String in _buttons:
		(_buttons[kind] as Button).set_pressed_no_signal(kind == selected_kind)
	if _create_button != null:
		_create_button.text = "Edit" if SaveManager.has_custom_look() else "Create"
