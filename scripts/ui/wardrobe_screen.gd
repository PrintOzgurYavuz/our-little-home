extends CanvasLayer
class_name WardrobeScreen
## The wardrobe: E on a wardrobe in the house. The screen fades, the
## player's character appears standing in front of the wardrobe facing the
## room, and the wardrobe's doors swing open (its inside, with a rail of
## hanging clothes and folded piles, is built the first time). A camera in
## the room shows the character and the wardrobe on the left; on the right
## a window holds the catalogue (WardrobeCatalogue) by category, each item
## pictured on its own (WardrobeThumbnails). Clicking an item puts it on;
## items that would take something else off say so first ("Takes off:
## Dress"), and the ones that never go with something carry a note. The
## character is turned with A / D, the arrow buttons or by dragging, not by
## moving the camera. "Wear these" saves the look (a ready-made character
## becomes the player's own one, same face and hair); the doors close and
## the screen fades back to the game.
##
## Works without a wardrobe too (tests, or one opened from elsewhere): then
## the character stands where the player is.

signal opened
signal closed(saved: bool)

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")

## Colours come from UiStyle (shared with the character creator).
const CARD_COLOR: Color = UiStyle.CARD
const TEXT_COLOR: Color = UiStyle.TEXT
const MUTED_COLOR: Color = UiStyle.MUTED
const WORN_COLOR: Color = UiStyle.WORN
const WARN_COLOR: Color = UiStyle.WARN
## The turn hint sits on the 3D room, so it stays light with an outline.
const HINT_COLOR: Color = Color(0.98, 0.95, 0.9, 1.0)
## How far the doors open (radians) and how long it takes.
const DOOR_ANGLE: float = 1.85
const DOOR_TIME: float = 0.8
const FADE_TIME: float = 0.25
## The character stands this far in front of the doors.
const STAND_DISTANCE: float = 0.72
const CAMERA_DISTANCE: float = 2.75
const CAMERA_FOV: float = 50.0
## Share of the screen the window on the right takes.
const PANEL_SHARE: float = 0.44
const TURN_SPEED: float = 2.6
const DRAG_TURN: float = 0.012

var look: Dictionary = {}
var is_open: bool = false
var preview: Avatar
var category: String = "tops"

var _start_look: Dictionary = {}
var _wardrobe: Node3D
var _body: Node3D
var _hinges: Array[Node3D] = []
var _camera: Camera3D
var _player: PlayerController
var _stand: Vector3 = Vector3.ZERO
var _front: Vector3 = Vector3.BACK
var _previous_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_VISIBLE
var _busy: bool = false
## Esc came while the doors were still opening: close once they are open.
var _close_when_open: bool = false
var _dragging: bool = false

var _fade: ColorRect
var _panel: PanelContainer
var _turn_area: Control
var _grid: GridContainer
var _scroll: ScrollContainer
var _status: Label
var _category_buttons: Dictionary = {}
## item id -> {"button": Button, "status": Label, "item": Dictionary}
var _cards: Dictionary = {}
var _thumbnails: WardrobeThumbnails


func _init() -> void:
	name = "WardrobeScreen"
	layer = 72
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_thumbnails = WardrobeThumbnails.new()
	_thumbnails.name = "Thumbnails"
	add_child(_thumbnails)
	_build()


## Opens the wardrobe at `wardrobe` (a wardrobe furniture node), or where the
## player stands without one. Resolves once the doors are open.
func open(wardrobe: Node3D = null) -> void:
	if is_open or _busy:
		return
	is_open = true
	_busy = true
	_close_when_open = false
	_wardrobe = wardrobe
	var kind: String = SaveManager.get_avatar_kind()
	var start: Dictionary = SaveManager.get_custom_look() if kind == Avatar.CUSTOM_KIND else CharacterLook.preset(kind)
	_start_look = CharacterLook.clean(start)
	look = _start_look.duplicate(true)
	_status.text = (
		"Click a piece to try it on. Turn with A / D or drag."
		if kind == Avatar.CUSTOM_KIND
		else "Click a piece to try it on. Wearing them makes this your own character (same face and hair)."
	)
	_previous_mouse_mode = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	visible = true
	_panel.visible = false
	_turn_area.visible = false
	await _fade_to(1.0)
	_enter_stage()
	_show_category(category)
	_panel.visible = true
	_turn_area.visible = true
	await _fade_to(0.0)
	await _swing_doors(true)
	_busy = false
	opened.emit()
	if _close_when_open:
		_close_when_open = false
		close(false)


func close(saved: bool = false) -> void:
	if not is_open or _busy:
		return
	_busy = true
	_panel.visible = false
	_turn_area.visible = false
	_thumbnails.clear_queue()
	await _swing_doors(false)
	await _fade_to(1.0)
	_leave_stage()
	await _fade_to(0.0)
	visible = false
	is_open = false
	_busy = false
	Input.set_mouse_mode(_previous_mouse_mode)
	closed.emit(saved)


## Saves the look and closes. Returns "" or an error.
func save() -> String:
	if _busy:
		return "Wait a moment."
	var error: String = SaveManager.set_custom_look(look)
	if error != "":
		_status.text = error
		return error
	close(true)
	return ""


## Puts `item` on (and takes off what does not go with it).
func wear(item: Dictionary) -> void:
	look = WardrobeCatalogue.wear(look, item)
	if is_instance_valid(preview):
		preview.set_look(look)
	_refresh_cards()


func undo() -> void:
	look = _start_look.duplicate(true)
	if is_instance_valid(preview):
		preview.set_look(look)
	_refresh_cards()


## Turns the character on the spot (radians, positive to its left).
func turn(amount: float) -> void:
	if is_instance_valid(preview):
		preview.rotation.y += amount


func is_busy() -> bool:
	return _busy


func door_angles() -> Array[float]:
	var angles: Array[float] = []
	for hinge: Node3D in _hinges:
		if is_instance_valid(hinge):
			angles.append(hinge.rotation.y)
	return angles


func camera() -> Camera3D:
	return _camera


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	# Esc always belongs to the wardrobe while it is on screen (also while
	# the doors swing), so the pause menu never opens over it.
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if not _busy:
			close(false)
		elif _panel.visible:
			_close_when_open = true


func _process(delta: float) -> void:
	if not is_open or _busy or not is_instance_valid(preview):
		return
	var direction: float = 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction += 1.0
	if direction != 0.0:
		turn(direction * TURN_SPEED * delta)


# --- The room: character, camera, doors ----------------------------------------------

func _enter_stage() -> void:
	_player = get_tree().get_first_node_in_group("player") as PlayerController
	_body = _wardrobe_body(_wardrobe)
	_hinges.clear()
	var world_parent: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	if _body != null:
		var size: Vector3 = _body.get_meta("wardrobe_size", Vector3(1.2, 2.1, 0.6))
		_front = _flat(_body.global_basis.z)
		var face: Vector3 = _body.global_transform * Vector3(0.0, 0.0, size.z / 2.0)
		_stand = Vector3(face.x, _body.global_position.y, face.z) + _front * STAND_DISTANCE
		for node: Node in _body.get_children():
			if node is Node3D and String(node.name).begins_with("DoorHinge"):
				_hinges.append(node as Node3D)
		_inside(true)
	elif _player != null:
		_front = _flat(_player.global_basis.z)
		_stand = _player.global_position
	if _player != null:
		_player.velocity = Vector3.ZERO
		_player.global_position = _stand + Vector3.UP * 0.05
		_player.rotation.y = atan2(-_front.x, -_front.z)
		if is_instance_valid(_player.avatar):
			_player.avatar.visible = false
	preview = Avatar.new(Avatar.CUSTOM_KIND, look)
	preview.name = "WardrobePreview"
	world_parent.add_child(preview)
	preview.global_position = _stand
	# The character faces the room (Avatar faces its -Z).
	preview.rotation.y = atan2(-_front.x, -_front.z)
	_camera = Camera3D.new()
	_camera.name = "WardrobeCamera"
	_camera.fov = CAMERA_FOV
	world_parent.add_child(_camera)
	_place_camera()
	_camera.make_current()


func _leave_stage() -> void:
	if is_instance_valid(preview):
		preview.queue_free()
	preview = null
	if is_instance_valid(_camera):
		_camera.clear_current(false)
		_camera.queue_free()
	_camera = null
	if is_instance_valid(_player):
		if is_instance_valid(_player.avatar):
			_player.avatar.visible = true
		if is_instance_valid(_player.camera):
			_player.camera.make_current()
	_inside(false)


## In front of the character and a little above its chest, pulled in before
## a wall, aimed to the right of it so the character and the wardrobe stand
## on the left of the screen, beside the window.
func _place_camera() -> void:
	var chest: Vector3 = _stand + Vector3.UP * 1.0
	var wanted: Vector3 = chest + _front * CAMERA_DISTANCE + Vector3.UP * 0.32
	var position: Vector3 = wanted
	if _camera.is_inside_tree():
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(chest, wanted)
		if _player != null:
			query.exclude = [_player.get_rid()]
		var hit: Dictionary = _camera.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			position = (hit["position"] as Vector3) - (wanted - chest).normalized() * 0.2
	var distance: float = maxf(chest.distance_to(position), 0.6)
	# A wider view when the room is small.
	_camera.fov = CAMERA_FOV if distance > 2.0 else lerpf(72.0, CAMERA_FOV, clampf((distance - 0.8) / 1.2, 0.0, 1.0))
	var view: Vector3 = (chest - position).normalized()
	var right: Vector3 = view.cross(Vector3.UP).normalized()
	var size: Vector2 = Vector2(get_viewport().get_visible_rect().size)
	var aspect: float = size.x / maxf(size.y, 1.0)
	var half_width: float = distance * tan(deg_to_rad(_camera.fov) / 2.0) * aspect
	var shift: float = half_width * (PANEL_SHARE + 0.04)
	_camera.look_at_from_position(position, chest + right * shift - Vector3.UP * 0.05, Vector3.UP)


func _swing_doors(open_them: bool) -> void:
	if _hinges.is_empty():
		return
	var tween: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT if open_them else Tween.EASE_IN_OUT)
	for hinge: Node3D in _hinges:
		var target: float = float(hinge.get_meta("swing", 1.0)) * DOOR_ANGLE if open_them else 0.0
		tween.tween_property(hinge, "rotation:y", target, DOOR_TIME if open_them else DOOR_TIME * 0.7)
	await tween.finished


func _fade_to(alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, FADE_TIME)
	await tween.finished


static func _wardrobe_body(wardrobe: Node3D) -> Node3D:
	if wardrobe == null:
		return null
	for node: Node in wardrobe.find_children("DoorHinge*", "Node3D", true, false):
		return node.get_parent() as Node3D
	return null


static func _flat(direction: Vector3) -> Vector3:
	direction.y = 0.0
	return direction.normalized() if direction.length() > 0.01 else Vector3.BACK


## Shows the wardrobe's inside (built on first use) instead of its solid
## carcass, or the carcass again.
func _inside(show_it: bool) -> void:
	if _body == null or not is_instance_valid(_body):
		return
	var carcass: Node3D = _body.get_node_or_null("Carcass") as Node3D
	var inside: Node3D = _body.get_node_or_null("WardrobeInside") as Node3D
	if show_it and inside == null:
		inside = _build_inside()
	if inside != null:
		inside.visible = show_it
	if carcass != null:
		carcass.visible = not show_it


## A hollow carcass with a shelf, a rail of hanging clothes, folded piles on
## the shelf, shoes on the floor and a small warm light.
func _build_inside() -> Node3D:
	var size: Vector3 = _body.get_meta("wardrobe_size", Vector3(1.2, 2.1, 0.6))
	var style: Array = _body.get_meta("wardrobe_style", ["wood_plank_dark", "wood_plank_light"])
	var shell: Material = HOUSE_MATERIALS.get_material(str(style[0]))
	var back_material: StandardMaterial3D = (shell as StandardMaterial3D).duplicate() as StandardMaterial3D if shell is StandardMaterial3D else StandardMaterial3D.new()
	back_material.albedo_color = back_material.albedo_color.darkened(0.3)
	var inside: Node3D = Node3D.new()
	inside.name = "WardrobeInside"
	_body.add_child(inside)
	var t: float = 0.02
	var bottom: float = 0.08
	var top: float = size.y - 0.02
	var height: float = top - bottom
	var depth: float = size.z - 0.02
	var z_mid: float = -0.01
	var back_z: float = -size.z / 2.0 + t / 2.0
	_part(inside, BoxMesh.new(), Vector3(size.x, height, t), Vector3(0.0, bottom + height / 2.0, back_z), back_material)
	for side: float in [-1.0, 1.0]:
		_part(inside, BoxMesh.new(), Vector3(t, height, depth), Vector3(side * (size.x / 2.0 - t / 2.0), bottom + height / 2.0, z_mid), shell)
	_part(inside, BoxMesh.new(), Vector3(size.x, t, depth), Vector3(0.0, top - t / 2.0, z_mid), shell)
	_part(inside, BoxMesh.new(), Vector3(size.x, t, depth), Vector3(0.0, bottom + t / 2.0, z_mid), shell)
	var shelf_y: float = top - 0.34
	_part(inside, BoxMesh.new(), Vector3(size.x - 2.0 * t, t, depth - 0.04), Vector3(0.0, shelf_y, z_mid - 0.01), shell)
	var rail_y: float = shelf_y - 0.08
	var rail: CylinderMesh = CylinderMesh.new()
	rail.top_radius = 0.012
	rail.bottom_radius = 0.012
	rail.height = size.x - 2.0 * t
	var rail_node: MeshInstance3D = _part(inside, rail, Vector3.ONE, Vector3(0.0, rail_y, z_mid), _plain(Color(0.75, 0.75, 0.78), 0.3, 0.8))
	rail_node.rotation.z = PI / 2.0
	# Hanging clothes, nearly side on as in a real wardrobe, so many colours show.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(str(_body.get_path()))
	var palette: Array = WardrobeCatalogue.COLOURS.values()
	var count: int = maxi(3, int((size.x - 0.16) / 0.13))
	for index: int in count:
		var x: float = -size.x / 2.0 + 0.1 + (float(index) + 0.5) * (size.x - 0.2) / float(count)
		var long_one: bool = rng.randf() < 0.3
		var length: float = (0.95 if long_one else 0.62) * minf(1.0, (rail_y - bottom - 0.25) / 0.95)
		var colour: Color = Color.html(str(palette[rng.randi() % palette.size()]))
		var cloth: MeshInstance3D = _part(inside, BoxMesh.new(), Vector3(0.36, length, 0.035),
			Vector3(x, rail_y - 0.05 - length / 2.0, z_mid), _plain(colour, 0.9, 0.0))
		cloth.rotation.y = deg_to_rad(68.0 + rng.randf_range(-6.0, 6.0))
		var hanger: MeshInstance3D = _part(inside, BoxMesh.new(), Vector3(0.34, 0.012, 0.012),
			Vector3(x, rail_y - 0.04, z_mid), _plain(Color(0.55, 0.4, 0.28), 0.6, 0.0))
		hanger.rotation.y = cloth.rotation.y
	# Folded piles on the shelf and pairs of shoes on the floor.
	var piles: int = maxi(1, int(size.x / 0.42))
	for pile: int in piles:
		var x: float = -size.x / 2.0 + (float(pile) + 0.5) * size.x / float(piles)
		for layer: int in 3:
			var colour: Color = Color.html(str(palette[rng.randi() % palette.size()]))
			_part(inside, BoxMesh.new(), Vector3(0.28, 0.055, 0.24), Vector3(x + rng.randf_range(-0.015, 0.015), shelf_y + t / 2.0 + 0.03 + layer * 0.058, z_mid), _plain(colour, 0.9, 0.0))
	for pair: int in maxi(1, int(size.x / 0.5)):
		var x: float = -size.x / 2.0 + 0.2 + pair * 0.45
		var colour: Color = Color.html(str(palette[rng.randi() % palette.size()])).darkened(0.3)
		for side: float in [-0.05, 0.05]:
			_part(inside, BoxMesh.new(), Vector3(0.08, 0.07, 0.24), Vector3(x + side, bottom + t + 0.035, z_mid + 0.06), _plain(colour, 0.7, 0.0))
	var light: OmniLight3D = OmniLight3D.new()
	light.name = "WardrobeLight"
	light.position = Vector3(0.0, shelf_y - 0.12, size.z / 2.0 - 0.08)
	light.omni_range = maxf(1.4, size.x)
	light.light_energy = 0.45
	light.light_color = Color(1.0, 0.9, 0.76)
	inside.add_child(light)
	return inside


static func _part(parent: Node3D, mesh: PrimitiveMesh, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	if mesh is BoxMesh:
		(mesh as BoxMesh).size = size
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


static func _plain(colour: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = roughness
	material.metallic = metallic
	return material


# --- The window -----------------------------------------------------------------------

func _build() -> void:
	var root: Control = Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	# Left: drag to turn, and the turn buttons.
	_turn_area = Control.new()
	_turn_area.name = "TurnArea"
	_turn_area.anchor_right = 1.0 - PANEL_SHARE
	_turn_area.anchor_bottom = 1.0
	_turn_area.mouse_filter = Control.MOUSE_FILTER_STOP
	_turn_area.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_turn_area.gui_input.connect(_on_turn_input)
	root.add_child(_turn_area)
	var turn_row: HBoxContainer = HBoxContainer.new()
	turn_row.name = "TurnButtons"
	turn_row.anchor_left = 0.5
	turn_row.anchor_right = 0.5
	turn_row.anchor_top = 1.0
	turn_row.anchor_bottom = 1.0
	turn_row.offset_left = -150
	turn_row.offset_right = 150
	turn_row.offset_top = -64
	turn_row.offset_bottom = -22
	turn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	turn_row.add_theme_constant_override("separation", 10)
	_turn_area.add_child(turn_row)
	turn_row.add_child(_small_button("TurnLeft", "<", func() -> void: _turn_by(-PI / 4.0)))
	var hint: Label = _label("Turn: A / D or drag", 15, HINT_COLOR)
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	hint.add_theme_constant_override("outline_size", 5)
	turn_row.add_child(hint)
	turn_row.add_child(_small_button("TurnRight", ">", func() -> void: _turn_by(PI / 4.0)))
	# Right: the catalogue.
	_panel = PanelContainer.new()
	_panel.name = "Catalogue"
	_panel.anchor_left = 1.0 - PANEL_SHARE
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 8
	_panel.offset_top = 14
	_panel.offset_right = -14
	_panel.offset_bottom = -14
	_panel.theme = UiStyle.theme()
	_panel.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.PANEL, 16, 0, UiStyle.LINE, 18))
	root.add_child(_panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_panel.add_child(column)
	var header: VBoxContainer = VBoxContainer.new()
	header.add_theme_constant_override("separation", 0)
	column.add_child(header)
	header.add_child(UiStyle.heading("Our little boutique"))
	header.add_child(UiStyle.title("Wardrobe", 28))
	_status = _label("", 14, MUTED_COLOR)
	_status.name = "Status"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	var tabs: HFlowContainer = HFlowContainer.new()
	tabs.name = "Categories"
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	column.add_child(tabs)
	for key: String in WardrobeCatalogue.CATEGORIES:
		var button: Button = Button.new()
		button.name = "Category_" + key
		button.text = str(WardrobeCatalogue.CATEGORY_LABELS[key])
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(0, 34)
		button.pressed.connect(func() -> void: _show_category(key))
		tabs.add_child(button)
		_category_buttons[key] = button
	_scroll = ScrollContainer.new()
	_scroll.name = "Items"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.name = "Grid"
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_grid)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	column.add_child(buttons)
	buttons.add_child(_small_button("UndoButton", "Undo changes", undo))
	buttons.add_child(_small_button("CancelButton", "Cancel", func() -> void: close(false)))
	var wear_button: Button = _small_button("WearButton", "Wear these", func() -> void: save())
	UiStyle.primary(wear_button)
	wear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(wear_button)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0.02, 0.02, 0.03)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	root.add_child(_fade)


func _show_category(key: String) -> void:
	category = key
	for other: String in _category_buttons:
		(_category_buttons[other] as Button).set_pressed_no_signal(other == key)
	_thumbnails.clear_queue()
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cards.clear()
	for item: Dictionary in WardrobeCatalogue.items_in(key):
		_grid.add_child(_card(item))
	_scroll.scroll_vertical = 0
	_refresh_cards()


func _card(item: Dictionary) -> Button:
	var button: Button = Button.new()
	button.name = "Item_" + str(item["id"])
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(150, 192)
	button.tooltip_text = str(item["name"]) + (("\n" + str(item["note"])) if item.has("note") else "")
	# Shop cards: ivory with a fine line, the accent on hover, a sage frame
	# and a light tint on what is worn.
	var normal: StyleBoxFlat = UiStyle.box(CARD_COLOR, 12, 1, UiStyle.LINE, 6)
	var worn: StyleBoxFlat = UiStyle.box(Color(0.93, 0.96, 0.92), 12, 3, WORN_COLOR, 6)
	var hover: StyleBoxFlat = UiStyle.box(UiStyle.CARD_HOVER, 12, 2, UiStyle.ACCENT, 6)
	normal.shadow_color = Color(0.3, 0.2, 0.1, 0.08)
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(0, 2)
	hover.shadow_color = Color(0.3, 0.2, 0.1, 0.14)
	hover.shadow_size = 5
	hover.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", worn)
	button.add_theme_stylebox_override("hover_pressed", worn)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	button.add_child(box)
	var picture: TextureRect = TextureRect.new()
	picture.name = "Picture"
	picture.custom_minimum_size = Vector2(118, 118)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)
	var parts: Dictionary = WardrobeCatalogue.parts(item)
	if (parts["meshes"] as Array).is_empty() and (parts["surfaces"] as Array).is_empty():
		var none: Label = _label("None", 20, MUTED_COLOR)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		none.set_anchors_preset(Control.PRESET_FULL_RECT)
		picture.add_child(none)
	else:
		_thumbnails.request(item, look, func(texture: Texture2D) -> void:
			if is_instance_valid(picture):
				picture.texture = texture)
	var title: Label = _label(str(item["name"]), 13, TEXT_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = 136
	box.add_child(title)
	var status: Label = _label("", 11, MUTED_COLOR)
	status.name = "State"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.x = 136
	box.add_child(status)
	button.pressed.connect(func() -> void:
		if not _busy:
			wear(item)
		else:
			_refresh_cards())
	_cards[str(item["id"])] = {"button": button, "status": status, "item": item}
	return button


func _refresh_cards() -> void:
	for id: String in _cards:
		var card: Dictionary = _cards[id]
		var item: Dictionary = card["item"]
		var worn: bool = WardrobeCatalogue.is_worn(look, item)
		(card["button"] as Button).set_pressed_no_signal(worn)
		var status: Label = card["status"]
		var off: PackedStringArray = WardrobeCatalogue.takes_off(look, item)
		if worn:
			status.text = "Wearing"
			status.add_theme_color_override("font_color", WORN_COLOR)
		elif not off.is_empty():
			status.text = "Takes off: " + ", ".join(off)
			status.add_theme_color_override("font_color", WARN_COLOR)
		else:
			status.text = str(item.get("note", ""))
			status.add_theme_color_override("font_color", MUTED_COLOR)


func _on_turn_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_dragging = (event as InputEventMouseButton).pressed
	elif event is InputEventMouseMotion and _dragging and not _busy:
		turn((event as InputEventMouseMotion).relative.x * DRAG_TURN)


func _turn_by(amount: float) -> void:
	if _busy or not is_instance_valid(preview):
		return
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(preview, "rotation:y", preview.rotation.y + amount, 0.25)


func _small_button(node_name: String, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(44, 38)
	button.pressed.connect(action)
	return button


func _label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
