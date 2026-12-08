extends CanvasLayer
class_name CharacterCreator
## "Make your own character": a turning 3D preview on the left (drag to turn,
## Face / Full body camera) and four tabs on the right, as most character
## creators do it: start from a ready-made character, then change the body,
## face, hair and clothes. Saving stores the look (SaveManager.set_custom_look)
## and plays as it; the partner sees the same character.
##
## Opened from the character screen (main menu) and from Settings. The
## wardrobes in the house have their own screen (WardrobeScreen) with the
## whole clothes catalogue.

signal closed(saved: bool)

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.98)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)
const SWATCH_SIZE: Vector2 = Vector2(30, 30)
const PRESET_ORDER: PackedStringArray = ["female", "amara", "mei", "priya", "freya", "sofie", "male", "kwame", "kenji", "omar", "mateo", "lukas"]
const BODY_CAMERA: Array[Vector3] = [Vector3(0.0, 1.0, 4.4), Vector3(0.0, 0.9, 0.0)]
const FACE_CAMERA: Array[Vector3] = [Vector3(0.0, 1.66, 1.75), Vector3(0.0, 1.58, 0.0)]

var look: Dictionary = {}
var is_open: bool = false
var preview: Avatar

var _start_look: Dictionary = {}
var _camera: Camera3D
var _camera_target: Array[Vector3] = BODY_CAMERA
var _turn: float = 0.0
var _sliders: Dictionary = {}
## group -> {value -> Button}: frame, hair, beard, outfit and each colour key.
var _choices: Dictionary = {}
var _pickers: Dictionary = {}
## look key -> CheckButton for the on/off parts (glasses, jacket, scarf).
var _toggles: Dictionary = {}
var _title: Label
var _tabs: TabContainer
var _save_button: Button
var _previous_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_VISIBLE
var _height: HSlider
var _status: Label
var _face_button: Button
var _syncing: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	name = "CharacterCreator"
	layer = 70
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()


func _ready() -> void:
	_build()


func open_creator(start_look: Dictionary = {}) -> void:
	_open(start_look)
	_status.text = "Start from someone below, or change anything you like."


func _open(start_look: Dictionary) -> void:
	_start_look = CharacterLook.clean(start_look if not start_look.is_empty() else SaveManager.get_custom_look())
	look = _start_look.duplicate(true)
	_turn = 0.0
	_set_camera(false)
	visible = true
	is_open = true
	_previous_mouse_mode = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_apply()


func close_creator(saved: bool = false) -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	Input.set_mouse_mode(_previous_mouse_mode)
	closed.emit(saved)


func save() -> String:
	var error: String = SaveManager.set_custom_look(look)
	if error != "":
		_status.text = error
		return error
	close_creator(true)
	return ""


## Changes one part of the look ("hair", "colours/skin", "shapes/jaw", ...)
## and updates the preview.
func set_value(path: String, value: Variant) -> void:
	var parts: PackedStringArray = path.split("/")
	if parts.size() == 2:
		(look[parts[0]] as Dictionary)[parts[1]] = value
	else:
		look[path] = value
		# The newest choice wins where two things take the same place.
		if path == "neckwear" and str(value) != "none":
			look["scarf"] = false
		elif path == "scarf" and bool(value):
			look["neckwear"] = "none"
		elif path == "top" and CharacterLook.DRESSES.has(str(look.get("outfit", ""))):
			look["outfit"] = "skirt" if str(look.get("frame", "")) == "woman" else "trousers"
	look = CharacterLook.clean(look)
	_apply()


func use_preset(id: String) -> void:
	look = CharacterLook.preset(id)
	_apply()


func randomize_look() -> void:
	look = CharacterLook.random_look(_rng)
	_apply()


func reset_look() -> void:
	look = _start_look.duplicate(true)
	_apply()


func _input(event: InputEvent) -> void:
	if is_open and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close_creator(false)


func _process(delta: float) -> void:
	if not is_open or preview == null:
		return
	preview.rotation.y = lerp_angle(preview.rotation.y, PI + _turn, clampf(delta * 12.0, 0.0, 1.0))
	if _camera != null:
		var weight: float = clampf(delta * 8.0, 0.0, 1.0)
		var eye: Vector3 = _camera.position.lerp(_camera_target[0] * _camera_height(), weight)
		var focus: Vector3 = _camera_target[1] * Vector3(1.0, CharacterLook.height_scale(look), 1.0)
		_camera.look_at_from_position(eye, focus, Vector3.UP)


func _camera_height() -> Vector3:
	return Vector3(1.0, CharacterLook.height_scale(look), 1.0)


# --- Layout ---------------------------------------------------------------------

func _build() -> void:
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card: PanelContainer = PanelContainer.new()
	card.name = "Card"
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_corner_radius_all(14)
	style.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	card.add_child(rows)
	_title = _label("Make your own character", 26, TEXT_COLOR, true)
	_title.name = "Title"
	rows.add_child(_title)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	rows.add_child(columns)
	columns.add_child(_build_preview())
	columns.add_child(_build_tabs())
	_status = _label("", 14, MUTED_COLOR, true)
	_status.name = "Status"
	rows.add_child(_status)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	rows.add_child(buttons)
	buttons.add_child(_button("RandomButton", "Surprise me", randomize_look))
	buttons.add_child(_button("ResetButton", "Undo changes", reset_look))
	buttons.add_child(_button("CancelButton", "Cancel", func() -> void: close_creator(false)))
	_save_button = _button("SaveButton", "Save and play as this", func() -> void: save())
	_save_button.custom_minimum_size.x = 220
	buttons.add_child(_save_button)


func _build_preview() -> Control:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	var view_container: SubViewportContainer = SubViewportContainer.new()
	view_container.name = "Preview"
	view_container.stretch = true
	view_container.custom_minimum_size = Vector2(360, 500)
	view_container.tooltip_text = "Drag to turn"
	view_container.gui_input.connect(_on_preview_input)
	column.add_child(view_container)
	var viewport: SubViewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	view_container.add_child(viewport)
	var environment: WorldEnvironment = WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.2, 0.26, 0.24)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.95, 0.9, 0.85)
	environment.environment.ambient_light_energy = 0.65
	viewport.add_child(environment)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30.0, -25.0, 0.0)
	light.light_energy = 1.05
	viewport.add_child(light)
	var floor_disc: MeshInstance3D = MeshInstance3D.new()
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 0.7
	disc.bottom_radius = 0.7
	disc.height = 0.02
	floor_disc.mesh = disc
	floor_disc.position.y = -0.01
	var disc_material: StandardMaterial3D = StandardMaterial3D.new()
	disc_material.albedo_color = Color(0.3, 0.37, 0.33)
	floor_disc.material_override = disc_material
	viewport.add_child(floor_disc)
	preview = Avatar.new(Avatar.CUSTOM_KIND, CharacterLook.default_look())
	preview.name = "PreviewAvatar"
	preview.rotation.y = PI
	viewport.add_child(preview)
	_camera = Camera3D.new()
	_camera.fov = 30.0
	viewport.add_child(_camera)
	_camera.look_at_from_position(BODY_CAMERA[0], BODY_CAMERA[1], Vector3.UP)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	row.add_child(_button("TurnLeft", "<", func() -> void: _turn -= PI / 4.0))
	_face_button = _button("FaceButton", "Face", func() -> void: _set_camera(_camera_target != FACE_CAMERA))
	row.add_child(_face_button)
	row.add_child(_button("TurnRight", ">", func() -> void: _turn += PI / 4.0))
	return column


func _build_tabs() -> Control:
	var tabs: TabContainer = TabContainer.new()
	tabs.name = "Tabs"
	tabs.custom_minimum_size = Vector2(520, 540)
	tabs.add_child(_tab("Body", _build_body_tab))
	tabs.add_child(_tab("Face", _build_face_tab))
	tabs.add_child(_tab("Hair", _build_hair_tab))
	tabs.add_child(_tab("Clothes", _build_clothes_tab))
	_tabs = tabs
	return tabs


func _tab(title: String, filler: Callable) -> Control:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var margin: MarginContainer = MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["margin_left", "margin_right", "margin_top"]:
		margin.add_theme_constant_override(side, 10 if side != "margin_right" else 18)
	scroll.add_child(margin)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	filler.call(box)
	return scroll


func _build_body_tab(box: VBoxContainer) -> void:
	box.add_child(_heading("Start from"))
	var presets: GridContainer = GridContainer.new()
	presets.columns = 6
	presets.add_theme_constant_override("h_separation", 6)
	presets.add_theme_constant_override("v_separation", 6)
	box.add_child(presets)
	for id: String in PRESET_ORDER:
		var button: Button = _button("Preset_" + id, str(Avatar.LABELS.get(id, id)), use_preset.bind(id))
		button.custom_minimum_size = Vector2(74, 34)
		presets.add_child(button)
	box.add_child(_heading("Body"))
	box.add_child(_choice_row("frame", CharacterLook.FRAMES, CharacterLook.FRAME_LABELS))
	_height = _slider_row(box, "Height", func(value: float) -> void: set_value("height", value))
	_sliders["build"] = _slider_row(box, "Build", func(value: float) -> void: set_value("shapes/build", value))
	box.add_child(_heading("Skin"))
	box.add_child(_swatches("skin", CharacterLook.SKIN_TONES))


func _build_face_tab(box: VBoxContainer) -> void:
	for key: String in CharacterLook.FACE_SLIDERS:
		_sliders[key] = _slider_row(box, str(CharacterLook.SLIDER_LABELS[key]), func(value: float) -> void: set_value("shapes/" + key, value))
	box.add_child(_button("ResetFace", "Reset the face sliders", _reset_face))
	box.add_child(_heading("Eyes"))
	box.add_child(_swatches("eyes", CharacterLook.EYE_COLOURS))
	box.add_child(_heading("Lips"))
	box.add_child(_swatches("lips", CharacterLook.LIP_COLOURS))


func _build_hair_tab(box: VBoxContainer) -> void:
	box.add_child(_heading("Hair"))
	box.add_child(_choice_row("hair", CharacterLook.HAIR_STYLES, CharacterLook.HAIR_LABELS, 5))
	box.add_child(_heading("Hair colour (also brows and beard)"))
	box.add_child(_swatches("hair", CharacterLook.HAIR_COLOURS))
	box.add_child(_heading("Beard"))
	box.add_child(_choice_row("beard", CharacterLook.BEARDS, CharacterLook.BEARD_LABELS))
	box.add_child(_toggle("glasses", "Glasses"))
	box.add_child(_toggle("sunglasses", "Sunglasses"))


## Every garment with free colours (the wardrobes in the house offer the
## same clothes as a catalogue).
func _build_clothes_tab(box: VBoxContainer) -> void:
	box.add_child(_heading("Top"))
	box.add_child(_choice_row("top", CharacterLook.TOPS, CharacterLook.TOP_LABELS, 4))
	box.add_child(_swatches("top", CharacterLook.CLOTH_COLOURS))
	box.add_child(_heading("Stripes, checks, corset, tie"))
	box.add_child(_swatches("accent", CharacterLook.CLOTH_COLOURS))
	box.add_child(_heading("Below (a dress takes the top's colour)"))
	box.add_child(_choice_row("outfit", CharacterLook.OUTFITS, CharacterLook.OUTFIT_LABELS, 4))
	box.add_child(_swatches("bottom", CharacterLook.CLOTH_COLOURS))
	box.add_child(_heading("Over the top"))
	box.add_child(_choice_row("outer", CharacterLook.OUTERS, CharacterLook.OUTER_LABELS, 4))
	box.add_child(_swatches("jacket", CharacterLook.CLOTH_COLOURS))
	box.add_child(_heading("Hat"))
	box.add_child(_choice_row("hat", CharacterLook.HATS, CharacterLook.HAT_LABELS, 4))
	box.add_child(_swatches("hat", CharacterLook.CLOTH_COLOURS))
	box.add_child(_toggle("scarf", "Scarf"))
	box.add_child(_toggle("scarf_stripes", "Striped scarf"))
	box.add_child(_heading("Necklace or bandana (instead of a scarf)"))
	box.add_child(_choice_row("neckwear", CharacterLook.NECKWEAR, CharacterLook.NECKWEAR_LABELS, 4))
	box.add_child(_swatches("scarf", CharacterLook.CLOTH_COLOURS))
	box.add_child(_heading("Shoes"))
	box.add_child(_toggle("boots", "Boots"))
	box.add_child(_choice_row("soles", CharacterLook.SOLES, CharacterLook.SOLE_LABELS, 4))
	box.add_child(_swatches("shoes", CharacterLook.CLOTH_COLOURS))
	box.add_child(_toggle("mittens", "Mittens"))
	box.add_child(_swatches("gloves", CharacterLook.CLOTH_COLOURS))


func _toggle(key: String, text: String) -> CheckButton:
	var toggle: CheckButton = CheckButton.new()
	toggle.name = "Toggle_" + key
	toggle.text = text
	toggle.add_theme_font_size_override("font_size", 16)
	toggle.toggled.connect(func(pressed: bool) -> void:
		if not _syncing:
			set_value(key, pressed))
	_toggles[key] = toggle
	return toggle


# --- Controls -------------------------------------------------------------------

func _choice_row(group: String, values: PackedStringArray, labels: Dictionary, columns: int = 0) -> Control:
	var container: Container
	if columns > 0:
		var grid: GridContainer = GridContainer.new()
		grid.columns = columns
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		container = grid
	else:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		container = row
	var buttons: Dictionary = {}
	for value: String in values:
		var button: Button = Button.new()
		button.name = "Choice_%s_%s" % [group, value]
		button.text = str(labels.get(value, value))
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(86, 34)
		button.pressed.connect(func() -> void: set_value(group, value))
		container.add_child(button)
		buttons[value] = button
	_choices[group] = buttons
	return container


func _swatches(key: String, colours: PackedStringArray) -> Control:
	var flow: HFlowContainer = HFlowContainer.new()
	flow.name = "Colours_" + key
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	var buttons: Dictionary = {}
	for hex: String in colours:
		var button: Button = Button.new()
		button.toggle_mode = true
		button.custom_minimum_size = SWATCH_SIZE
		button.tooltip_text = hex
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			var box: StyleBoxFlat = StyleBoxFlat.new()
			box.bg_color = Color.html(hex)
			box.set_corner_radius_all(15)
			var selected: bool = state.contains("pressed")
			box.set_border_width_all(3 if selected else (1 if state == "hover" else 0))
			box.border_color = TEXT_COLOR if selected else Color(1, 1, 1, 0.5)
			if state == "focus":
				box.draw_center = false
			button.add_theme_stylebox_override(state, box)
		button.pressed.connect(func() -> void: set_value("colours/" + key, hex))
		flow.add_child(button)
		buttons[hex] = button
	_choices["colours/" + key] = buttons
	var picker: ColorPickerButton = ColorPickerButton.new()
	picker.name = "Picker_" + key
	picker.text = "Other"
	picker.edit_alpha = false
	picker.custom_minimum_size = Vector2(64, SWATCH_SIZE.y)
	picker.tooltip_text = "Any colour"
	picker.color_changed.connect(func(colour: Color) -> void:
		if not _syncing:
			set_value("colours/" + key, "#" + colour.to_html(false)))
	flow.add_child(picker)
	_pickers[key] = picker
	return flow


func _slider_row(box: VBoxContainer, title: String, on_change: Callable) -> HSlider:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var label: Label = _label(title, 14, MUTED_COLOR, false)
	label.custom_minimum_size.x = 110
	row.add_child(label)
	var slider: HSlider = HSlider.new()
	slider.name = "Slider_" + title.replace(" ", "")
	slider.min_value = -1.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 26
	slider.value_changed.connect(func(value: float) -> void:
		if not _syncing:
			on_change.call(value))
	row.add_child(slider)
	return slider


func _reset_face() -> void:
	for key: String in CharacterLook.FACE_SLIDERS:
		(look["shapes"] as Dictionary)[key] = 0.0
	_apply()


func _set_camera(face: bool) -> void:
	_camera_target = FACE_CAMERA if face else BODY_CAMERA
	if _face_button != null:
		_face_button.text = "Full body" if face else "Face"


func _on_preview_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and ((event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_turn += (event as InputEventMouseMotion).relative.x * 0.012


# --- Updating ---------------------------------------------------------------------

func _apply() -> void:
	if preview != null:
		preview.set_look(look)
	_sync_controls()


func _sync_controls() -> void:
	_syncing = true
	for group: String in _choices:
		var current: String
		if group.begins_with("colours/"):
			current = str((look["colours"] as Dictionary)[group.get_slice("/", 1)])
		else:
			current = str(look.get(group, ""))
		var buttons: Dictionary = _choices[group]
		for value: String in buttons:
			(buttons[value] as Button).set_pressed_no_signal(value == current)
	for key: String in _pickers:
		(_pickers[key] as ColorPickerButton).color = Color.html(str((look["colours"] as Dictionary)[key]))
	for key: String in _sliders:
		(_sliders[key] as HSlider).set_value_no_signal(float((look["shapes"] as Dictionary)[key]))
	if _height != null:
		_height.set_value_no_signal(float(look["height"]))
	for key: String in _toggles:
		(_toggles[key] as CheckButton).set_pressed_no_signal(bool(look[key]))
	_syncing = false


func _heading(text: String) -> Label:
	var label: Label = _label(text, 16, TEXT_COLOR, false)
	return label


func _label(text: String, font_size: int, color: Color, centred: bool) -> Label:
	var label: Label = Label.new()
	label.text = text
	if centred:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(node_name: String, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size.y = 38
	button.pressed.connect(action)
	return button
