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
## Shares of the screen the catalogue (left) and the details (right) take;
## the character stands in the middle.
const LEFT_SHARE: float = 0.36
const RIGHT_SHARE: float = 0.25
const ZOOM_MIN: float = 0.4
const ZOOM_MAX: float = 1.2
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
## card key -> {"button", "status", and "item" (a style), "garment" or "hair"}
var _cards: Dictionary = {}
var _subs: HFlowContainer
## The subcategory shown ("" for all).
var _sub: String = ""
var _detail_panel: PanelContainer
var _detail: VBoxContainer
var _outfits_box: VBoxContainer
## The garment shown on the right ({} for none).
var _selected: Dictionary = {}
var _zoom: float = 1.0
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
		"Click a piece to try it on, then choose its colours on the right."
		if kind == Avatar.CUSTOM_KIND
		else "Click a piece to try it on. Wearing them makes this your own character (same face and hair)."
	)
	_previous_mouse_mode = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	visible = true
	_set_panels(false)
	_zoom = 1.0
	await _fade_to(1.0)
	_enter_stage()
	_show_category(category)
	_set_panels(true)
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
	_set_panels(false)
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


func _set_panels(shown: bool) -> void:
	_panel.visible = shown
	_detail_panel.visible = shown
	_turn_area.visible = shown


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
	if category != "":
		_show_category(category)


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


## In front of the character, pulled in before a wall, aimed so the
## character stands in the middle of the screen between the two panels.
## Zooming in brings the camera closer and up towards the face.
func _place_camera() -> void:
	var focus_height: float = lerpf(1.0, 1.5, clampf((1.0 - _zoom) / (1.0 - ZOOM_MIN), 0.0, 1.0))
	var chest: Vector3 = _stand + Vector3.UP * focus_height
	var wanted: Vector3 = chest + _front * CAMERA_DISTANCE * _zoom + Vector3.UP * 0.3 * _zoom
	var position: Vector3 = wanted
	if _camera.is_inside_tree():
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(chest, wanted)
		if _player != null:
			query.exclude = [_player.get_rid()]
		var hit: Dictionary = _camera.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			position = (hit["position"] as Vector3) - (wanted - chest).normalized() * 0.2
	var distance: float = maxf(chest.distance_to(position), 0.5)
	# A wider view when the room is small.
	_camera.fov = CAMERA_FOV if distance > 2.0 or _zoom < 0.9 else lerpf(72.0, CAMERA_FOV, clampf((distance - 0.8) / 1.2, 0.0, 1.0))
	var view: Vector3 = (chest - position).normalized()
	var right: Vector3 = view.cross(Vector3.UP).normalized()
	var size: Vector2 = Vector2(get_viewport().get_visible_rect().size)
	var aspect: float = size.x / maxf(size.y, 1.0)
	var half_width: float = distance * tan(deg_to_rad(_camera.fov) / 2.0) * aspect
	# Where the middle of the free space is, across the screen (0..1).
	var middle: float = (LEFT_SHARE + 1.0 - RIGHT_SHARE) / 2.0
	var shift: float = -(middle - 0.5) * 2.0 * half_width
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
	# The pieces shown: a hidden built-in wardrobe under a chosen model keeps
	# its own hinges, so take the hinges of the visible one.
	var fallback: Node3D = null
	for node: Node in wardrobe.find_children("DoorHinge*", "Node3D", true, false):
		var body: Node3D = node.get_parent() as Node3D
		if body != null and body.is_visible_in_tree():
			return body
		if fallback == null:
			fallback = body
	return fallback


static func _flat(direction: Vector3) -> Vector3:
	direction.y = 0.0
	return direction.normalized() if direction.length() > 0.01 else Vector3.BACK


## Shows the wardrobe's inside (built on first use) instead of its solid
## carcass, or the carcass again.
func _inside(show_it: bool) -> void:
	if _body == null or not is_instance_valid(_body):
		return
	var carcass: Node3D = _body.get_node_or_null("Carcass") as Node3D
	if carcass == null and _body.has_meta("carcass") and is_instance_valid(_body.get_meta("carcass")):
		# A library model: hide it while its own door leaves swing.
		carcass = _body.get_meta("carcass") as Node3D
	for node: Node in _body.get_children():
		if node.has_meta("model_door"):
			(node as Node3D).visible = show_it
			if show_it:
				_match_leaf_materials(node as Node3D, carcass)
	var inside: Node3D = _body.get_node_or_null("WardrobeInside") as Node3D
	if show_it and inside == null:
		inside = _build_inside()
	if inside != null:
		inside.visible = show_it
	if carcass != null:
		carcass.visible = not show_it


## Door leaves wear what the model wears (its chosen colours and materials),
## matched by material name.
static func _match_leaf_materials(hinge: Node3D, model: Node3D) -> void:
	if model == null:
		return
	var by_name: Dictionary = {}
	for found: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = found
		if mesh_instance.mesh == null:
			continue
		for surface: int in mesh_instance.mesh.get_surface_count():
			var source: Material = mesh_instance.mesh.surface_get_material(surface)
			if source == null:
				continue
			var shown: Material = mesh_instance.get_surface_override_material(surface)
			if shown == null and mesh_instance.material_override != null:
				shown = mesh_instance.material_override
			by_name[source.resource_name] = shown if shown != null else source
	for found: Node in hinge.find_children("*", "MeshInstance3D", true, false):
		var leaf: MeshInstance3D = found
		if leaf.mesh == null:
			continue
		for surface: int in leaf.mesh.get_surface_count():
			var source: Material = leaf.mesh.surface_get_material(surface)
			if source != null and by_name.has(source.resource_name):
				leaf.set_surface_override_material(surface, by_name[source.resource_name])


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
## The boutique: on the left the categories, their subcategories and one
## card per garment design (never one per colour); in the middle the
## character, large, turned by dragging or A / D, zoomed with the wheel,
## with front / side / back views; on the right the chosen garment: its
## picture, what it is, its variants (pattern or finish) and its colours,
## tried on at once, then the saved outfits and Undo / Cancel / Wear.

func _build() -> void:
	var root: Control = Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiStyle.theme()
	add_child(root)
	# Middle: drag to turn, wheel to zoom, the view buttons below.
	_turn_area = Control.new()
	_turn_area.name = "TurnArea"
	_turn_area.anchor_left = LEFT_SHARE
	_turn_area.anchor_right = 1.0 - RIGHT_SHARE
	_turn_area.anchor_bottom = 1.0
	_turn_area.mouse_filter = Control.MOUSE_FILTER_STOP
	_turn_area.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_turn_area.gui_input.connect(_on_turn_input)
	root.add_child(_turn_area)
	var view_row: HBoxContainer = HBoxContainer.new()
	view_row.name = "ViewButtons"
	view_row.anchor_left = 0.5
	view_row.anchor_right = 0.5
	view_row.anchor_top = 1.0
	view_row.anchor_bottom = 1.0
	view_row.offset_left = -230
	view_row.offset_right = 230
	view_row.offset_top = -60
	view_row.offset_bottom = -22
	view_row.alignment = BoxContainer.ALIGNMENT_CENTER
	view_row.add_theme_constant_override("separation", 5)
	_turn_area.add_child(view_row)
	view_row.add_child(_small_button("TurnLeft", "<", func() -> void: _turn_by(-PI / 4.0)))
	view_row.add_child(_small_button("ViewFront", "Front", func() -> void: set_view(0.0)))
	view_row.add_child(_small_button("ViewSide", "Side", func() -> void: set_view(PI / 2.0)))
	view_row.add_child(_small_button("ViewBack", "Back", func() -> void: set_view(PI)))
	view_row.add_child(_small_button("ZoomIn", "+", func() -> void: zoom_by(-0.15)))
	view_row.add_child(_small_button("ZoomOut", "-", func() -> void: zoom_by(0.15)))
	view_row.add_child(_small_button("ViewReset", "Reset", reset_view))
	view_row.add_child(_small_button("TurnRight", ">", func() -> void: _turn_by(PI / 4.0)))
	for button: Node in view_row.get_children():
		(button as Button).custom_minimum_size = Vector2(40, 34)
		(button as Button).add_theme_font_size_override("font_size", 14)
	var hint: Label = _label("Drag to turn  -  wheel to zoom", 14, HINT_COLOR)
	hint.name = "TurnHint"
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	hint.add_theme_constant_override("outline_size", 5)
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -160
	hint.offset_right = 160
	hint.offset_top = -86
	hint.offset_bottom = -64
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_area.add_child(hint)
	_panel = _side_panel("Catalogue", 0.0, LEFT_SHARE)
	root.add_child(_panel)
	_detail_panel = _side_panel("Details", 1.0 - RIGHT_SHARE, 1.0)
	root.add_child(_detail_panel)
	_build_catalogue(_panel)
	_build_details(_detail_panel)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0.02, 0.02, 0.03)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	root.add_child(_fade)


func _side_panel(node_name: String, from: float, to: float) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = node_name
	panel.anchor_left = from
	panel.anchor_right = to
	panel.anchor_bottom = 1.0
	panel.offset_left = 14 if from == 0.0 else 6
	panel.offset_right = -6 if from == 0.0 else -14
	panel.offset_top = 14
	panel.offset_bottom = -14
	panel.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.PANEL, 16, 0, UiStyle.LINE, 16))
	return panel


func _build_catalogue(panel: PanelContainer) -> void:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var header: VBoxContainer = VBoxContainer.new()
	header.add_theme_constant_override("separation", 0)
	column.add_child(header)
	header.add_child(UiStyle.heading("Our little boutique"))
	header.add_child(UiStyle.title("Wardrobe", 26))
	_status = _label("", 13, MUTED_COLOR)
	_status.name = "Status"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	var tabs: HFlowContainer = HFlowContainer.new()
	tabs.name = "Categories"
	tabs.add_theme_constant_override("h_separation", 5)
	tabs.add_theme_constant_override("v_separation", 5)
	column.add_child(tabs)
	for key: String in WardrobeCatalogue.SHOP_CATEGORIES:
		var button: Button = Button.new()
		button.name = "Category_" + key
		button.text = str(WardrobeCatalogue.CATEGORY_LABELS[key])
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(0, 32)
		button.add_theme_font_size_override("font_size", 14)
		button.pressed.connect(func() -> void: _show_category(key))
		tabs.add_child(button)
		_category_buttons[key] = button
	_subs = HFlowContainer.new()
	_subs.name = "Subcategories"
	_subs.add_theme_constant_override("h_separation", 4)
	_subs.add_theme_constant_override("v_separation", 4)
	column.add_child(_subs)
	column.add_child(HSeparator.new())
	_scroll = ScrollContainer.new()
	_scroll.name = "Items"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.name = "Grid"
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_scroll.add_child(_grid)


func _build_details(panel: PanelContainer) -> void:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_detail = VBoxContainer.new()
	_detail.name = "Detail"
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.add_theme_constant_override("separation", 6)
	scroll.add_child(_detail)
	_outfits_box = VBoxContainer.new()
	_outfits_box.name = "Outfits"
	_outfits_box.add_theme_constant_override("separation", 5)
	column.add_child(HSeparator.new())
	column.add_child(_outfits_box)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	column.add_child(buttons)
	buttons.add_child(_small_button("UndoButton", "Undo", undo))
	buttons.add_child(_small_button("CancelButton", "Cancel", func() -> void: close(false)))
	var wear_button: Button = _small_button("WearButton", "Wear these", func() -> void: save())
	UiStyle.primary(wear_button)
	wear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(wear_button)


func _frame() -> String:
	return str(look.get("frame", "woman"))


func _show_category(key: String) -> void:
	category = key
	_sub = ""
	for other: String in _category_buttons:
		(_category_buttons[other] as Button).set_pressed_no_signal(other == key)
	_fill_subcategories()
	# The detail panel shows what is worn here now (or the first garment).
	var shown: Dictionary = {}
	if key != "styles" and key != "hair":
		for entry: Dictionary in WardrobeCatalogue.garments_in(key, _frame()):
			if WardrobeCatalogue.worn_variant(look, entry) != "":
				shown = entry
				break
		if shown.is_empty():
			var first: Array[Dictionary] = WardrobeCatalogue.garments_in(key, _frame())
			if not first.is_empty():
				shown = first[0]
	_selected = shown
	_fill_grid()


func _fill_subcategories() -> void:
	for child: Node in _subs.get_children():
		_subs.remove_child(child)
		child.queue_free()
	var subs: PackedStringArray = WardrobeCatalogue.subcategories(category, _frame())
	_subs.visible = subs.size() > 1
	if subs.size() <= 1:
		return
	var names: Array = ["All"]
	names.append_array(Array(subs))
	for sub: Variant in names:
		var sub_name: String = str(sub)
		var chip: Button = Button.new()
		chip.name = "Sub_" + sub_name
		chip.text = sub_name
		chip.toggle_mode = true
		chip.button_pressed = (sub_name == "All" and _sub == "") or sub_name == _sub
		chip.custom_minimum_size = Vector2(0, 26)
		chip.add_theme_font_size_override("font_size", 12)
		chip.add_theme_stylebox_override("normal", UiStyle.box(UiStyle.PANEL_DEEP, 13, 0, UiStyle.LINE, 10, 2))
		chip.add_theme_stylebox_override("hover", UiStyle.box(UiStyle.CARD_HOVER, 13, 1, UiStyle.ACCENT, 10, 2))
		chip.add_theme_stylebox_override("pressed", UiStyle.box(UiStyle.ACCENT, 13, 0, UiStyle.ACCENT, 10, 2))
		chip.add_theme_stylebox_override("hover_pressed", UiStyle.box(UiStyle.ACCENT_DARK, 13, 0, UiStyle.ACCENT, 10, 2))
		chip.add_theme_color_override("font_pressed_color", UiStyle.ON_ACCENT)
		chip.add_theme_color_override("font_hover_pressed_color", UiStyle.ON_ACCENT)
		chip.pressed.connect(func() -> void:
			_sub = "" if sub_name == "All" else sub_name
			_fill_subcategories()
			_fill_grid())
		_subs.add_child(chip)


func _fill_grid() -> void:
	_thumbnails.clear_queue()
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cards.clear()
	if category == "hair":
		for style: String in CharacterLook.HAIR_STYLES:
			if WardrobeCatalogue.fits(str(WardrobeCatalogue.HAIR_FOR.get(style, "both")), _frame()):
				_grid.add_child(_hair_card(style))
	elif category == "styles":
		for item: Dictionary in WardrobeCatalogue.items_for("styles", _frame()):
			_grid.add_child(_card(item, item))
	else:
		for entry: Dictionary in WardrobeCatalogue.garments_in(category, _frame()):
			if _sub != "" and str(entry["sub"]) != _sub:
				continue
			var variant: String = str((WardrobeCatalogue.variants(entry, _frame())[0] as Array)[0])
			var picture_item: Dictionary = WardrobeCatalogue.garment_item(entry, variant, WardrobeCatalogue.default_colours(entry))
			_grid.add_child(_card(picture_item, entry))
	_scroll.scroll_vertical = 0
	_refresh_cards()


## A card: a garment design (or a style), pictured in its first colourway.
func _card(picture_item: Dictionary, entry: Dictionary) -> Button:
	var is_style: bool = str(entry.get("slot", "")) == "set"
	var key: String = str(entry["id"])
	var button: Button = _card_button(("Item_" if is_style else "Garment_") + key, str(entry["name"]))
	var box: VBoxContainer = button.get_child(0) as VBoxContainer
	var picture: TextureRect = TextureRect.new()
	picture.name = "Picture"
	picture.custom_minimum_size = Vector2(96, 96)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)
	_thumbnails.request(picture_item, look, func(texture: Texture2D) -> void:
		if is_instance_valid(picture):
			picture.texture = texture)
	var title: Label = _label(str(entry["name"]), 12, TEXT_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = 96
	box.add_child(title)
	var status: Label = _label("", 10, MUTED_COLOR)
	status.name = "State"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.x = 96
	box.add_child(status)
	button.pressed.connect(func() -> void:
		if _busy:
			_refresh_cards()
			return
		if is_style:
			_selected = {}
			wear(entry)
		else:
			try_garment(entry))
	_cards[key] = {"button": button, "status": status, "item": entry if is_style else {}, "garment": {} if is_style else entry}
	return button


func _hair_card(style: String) -> Button:
	var button: Button = _card_button("Hair_" + style, str(CharacterLook.HAIR_LABELS[style]))
	button.custom_minimum_size = Vector2(0, 54)
	var box: VBoxContainer = button.get_child(0) as VBoxContainer
	var title: Label = _label(str(CharacterLook.HAIR_LABELS[style]), 14, TEXT_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var status: Label = _label("", 10, MUTED_COLOR)
	status.name = "State"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status)
	button.pressed.connect(func() -> void:
		if not _busy:
			set_hair("hair", style))
	_cards["hair_" + style] = {"button": button, "status": status, "hair": style}
	return button


func _card_button(node_name: String, tooltip: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(0, 150)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.tooltip_text = tooltip
	var normal: StyleBoxFlat = UiStyle.box(CARD_COLOR, 12, 1, UiStyle.LINE, 5)
	var worn: StyleBoxFlat = UiStyle.box(Color(0.93, 0.96, 0.92), 12, 2, WORN_COLOR, 5)
	var hover: StyleBoxFlat = UiStyle.box(UiStyle.CARD_HOVER, 12, 2, UiStyle.ACCENT, 5)
	normal.shadow_color = Color(0.3, 0.2, 0.1, 0.07)
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", worn)
	button.add_theme_stylebox_override("hover_pressed", worn)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 1)
	button.add_child(box)
	return button


func _refresh_cards() -> void:
	for id: String in _cards:
		var card: Dictionary = _cards[id]
		var status: Label = card["status"]
		var worn: bool = false
		var off: PackedStringArray = []
		var note: String = ""
		if card.has("hair"):
			worn = str(look["hair"]) == str(card["hair"])
		elif not (card["item"] as Dictionary).is_empty():
			var item: Dictionary = card["item"]
			worn = WardrobeCatalogue.is_worn(look, item)
			off = WardrobeCatalogue.takes_off(look, item)
			note = str(item.get("note", ""))
		else:
			var entry: Dictionary = card["garment"]
			worn = WardrobeCatalogue.worn_variant(look, entry) != ""
			var variant: String = str((WardrobeCatalogue.variants(entry, _frame())[0] as Array)[0])
			off = WardrobeCatalogue.takes_off(look, WardrobeCatalogue.garment_item(entry, variant))
			note = str(WardrobeCatalogue.NOTES.get(variant, WardrobeCatalogue.NOTES.get(str(entry["slot"]), "")))
		(card["button"] as Button).set_pressed_no_signal(worn)
		if worn:
			status.text = "Wearing"
			status.add_theme_color_override("font_color", WORN_COLOR)
		elif not off.is_empty():
			status.text = "Takes off: " + ", ".join(off)
			status.add_theme_color_override("font_color", WARN_COLOR)
		else:
			status.text = note
			status.add_theme_color_override("font_color", MUTED_COLOR)
	_refresh_details()


# --- The chosen garment ---------------------------------------------------------------

## Puts a garment on in the colours worn in its place now when it is worn
## already (a new variant), else in its first colourway, and shows it on
## the right.
func try_garment(entry: Dictionary, variant: String = "") -> void:
	if entry.is_empty():
		return
	var choices: Array = WardrobeCatalogue.variants(entry, _frame())
	if choices.is_empty():
		return
	var worn_now: String = WardrobeCatalogue.worn_variant(look, entry)
	if variant == "":
		variant = worn_now if worn_now != "" else str((choices[0] as Array)[0])
	var colours: Dictionary = {} if worn_now != "" else WardrobeCatalogue.default_colours(entry)
	_selected = entry
	wear(WardrobeCatalogue.garment_item(entry, variant, colours))


## Changes one colour of the chosen garment and shows it at once.
func set_garment_colour(key: String, hex: String) -> void:
	if _selected.is_empty():
		return
	var variant: String = WardrobeCatalogue.worn_variant(look, _selected)
	if variant == "":
		try_garment(_selected)
		variant = WardrobeCatalogue.worn_variant(look, _selected)
	wear(WardrobeCatalogue.garment_item(_selected, variant, {key: hex}))


## Takes the chosen garment off (only where a slot may be empty).
func take_off_selected() -> void:
	if _selected.is_empty():
		return
	var empty: Dictionary = WardrobeCatalogue.empty_item(str(_selected["slot"]))
	if not empty.is_empty():
		wear(empty)


## Hair and beard from the Hair section ("hair" or "beard"), and the hair
## colour ("colour").
func set_hair(key: String, value: String) -> void:
	if key == "colour":
		(look["colours"] as Dictionary)["hair"] = value
	else:
		look[key] = value
	look = CharacterLook.clean(look)
	if is_instance_valid(preview):
		preview.set_look(look)
	_refresh_cards()


func _refresh_details() -> void:
	if _detail == null:
		return
	for child: Node in _detail.get_children():
		_detail.remove_child(child)
		child.queue_free()
	if category == "hair":
		_hair_details()
	elif _selected.is_empty():
		_detail.add_child(UiStyle.heading("Complete styles" if category == "styles" else "Details"))
		var hint: Label = _label("Each style is a whole outfit chosen to go together. Wear one, then change any piece in its own category." if category == "styles" else "Pick a piece on the left.", 13, MUTED_COLOR)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_detail.add_child(hint)
	else:
		_garment_details(_selected)
	_refresh_outfits()


func _garment_details(entry: Dictionary) -> void:
	var worn_variant: String = WardrobeCatalogue.worn_variant(look, entry)
	var choices: Array = WardrobeCatalogue.variants(entry, _frame())
	if choices.is_empty():
		return
	var shown_variant: String = worn_variant if worn_variant != "" else str((choices[0] as Array)[0])
	var defaults: Dictionary = WardrobeCatalogue.default_colours(entry)
	var colours: Dictionary = {}
	for key: Variant in (entry["keys"] as Array):
		colours[key] = str((look["colours"] as Dictionary)[key]) if worn_variant != "" else str(defaults.get(key, (look["colours"] as Dictionary)[key]))
	var picture: TextureRect = TextureRect.new()
	picture.name = "DetailPicture"
	picture.custom_minimum_size = Vector2(0, 140)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail.add_child(picture)
	_thumbnails.request(WardrobeCatalogue.garment_item(entry, shown_variant, colours), look, func(texture: Texture2D) -> void:
		if is_instance_valid(picture):
			picture.texture = texture)
	_detail.add_child(UiStyle.heading(str(entry["sub"])))
	var name_label: Label = UiStyle.title(str(entry["name"]), 22)
	name_label.name = "GarmentName"
	_detail.add_child(name_label)
	var about: Label = _label(str(entry.get("about", "")), 13, MUTED_COLOR)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_child(about)
	var state: Label = _label("", 12, WORN_COLOR)
	state.name = "DetailState"
	state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var off: PackedStringArray = WardrobeCatalogue.takes_off(look, WardrobeCatalogue.garment_item(entry, shown_variant))
	if worn_variant != "":
		state.text = "Wearing"
	elif not off.is_empty():
		state.text = "Takes off: " + ", ".join(off)
		state.add_theme_color_override("font_color", WARN_COLOR)
	_detail.add_child(state)
	if choices.size() > 1:
		_detail.add_child(_small_heading("Style"))
		var row: HFlowContainer = HFlowContainer.new()
		row.name = "Variants"
		row.add_theme_constant_override("h_separation", 4)
		row.add_theme_constant_override("v_separation", 4)
		_detail.add_child(row)
		for variant: Array in choices:
			var value: String = str(variant[0])
			var button: Button = Button.new()
			button.name = "Variant_" + value
			button.text = str(variant[1])
			button.toggle_mode = true
			button.button_pressed = value == worn_variant
			button.custom_minimum_size = Vector2(0, 30)
			button.add_theme_font_size_override("font_size", 13)
			button.pressed.connect(func() -> void: try_garment(entry, value))
			row.add_child(button)
	var keys: Array = entry["keys"]
	for index: int in keys.size():
		var key: String = str(keys[index])
		if index > 0 and not TRIMMED.has(shown_variant):
			continue
		_detail.add_child(_small_heading("Colour" if index == 0 else str(TRIMMED[shown_variant])))
		_detail.add_child(_colour_swatches(key, str(colours.get(key, ""))))
	if worn_variant == "":
		var try_button: Button = _small_button("TryOn", "Try on", func() -> void: try_garment(entry))
		UiStyle.primary(try_button)
		_detail.add_child(try_button)
	elif not WardrobeCatalogue.empty_item(str(entry["slot"])).is_empty():
		_detail.add_child(_small_button("TakeOff", "Take off", take_off_selected))


## Variants with a second colour, and what it colours.
const TRIMMED: Dictionary = {
	"stripes": "Stripes", "festive": "Pattern", "shirt_tie": "Tie", "shirt_bow": "Bow tie",
	"flannel": "Check", "corset": "Corset", "track": "Stripes",
}


func _colour_swatches(key: String, current: String) -> Control:
	var flow: HFlowContainer = HFlowContainer.new()
	flow.name = "Colours_" + key
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 4)
	for colour_name: String in WardrobeCatalogue.COLOURS:
		var hex: String = str(WardrobeCatalogue.COLOURS[colour_name])
		flow.add_child(_swatch("Swatch_" + colour_name, hex, str(WardrobeCatalogue.COLOUR_NAMES.get(colour_name, colour_name)),
			current.to_lower() == hex.to_lower(), func() -> void: set_garment_colour(key, hex)))
	return flow


func _swatch(node_name: String, hex: String, tip: String, chosen: bool, action: Callable) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(24, 24)
	button.tooltip_text = tip
	button.button_pressed = chosen
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var ring: bool = state == "pressed" or state == "hover_pressed"
		var border: int = 3 if ring else (2 if state == "hover" else 1)
		var edge: Color = UiStyle.ACCENT_DARK if ring else (UiStyle.ACCENT if state == "hover" else UiStyle.LINE)
		button.add_theme_stylebox_override(state, UiStyle.box(Color.html(hex), 12, border, edge, 0))
	button.pressed.connect(action)
	return button


func _hair_details() -> void:
	_detail.add_child(UiStyle.heading("Hair"))
	_detail.add_child(UiStyle.title(str(CharacterLook.HAIR_LABELS[look["hair"]]), 22))
	_detail.add_child(_small_heading("Hair colour (brows and beard too)"))
	var flow: HFlowContainer = HFlowContainer.new()
	flow.name = "HairColours"
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 4)
	_detail.add_child(flow)
	for hex: String in CharacterLook.HAIR_COLOURS:
		flow.add_child(_swatch("HairColour_" + hex.trim_prefix("#"), hex, hex,
			str((look["colours"] as Dictionary)["hair"]).to_lower() == hex.to_lower(), func() -> void: set_hair("colour", hex)))
	if _frame() == "man":
		_detail.add_child(_small_heading("Beard"))
		var row: HFlowContainer = HFlowContainer.new()
		row.name = "Beards"
		row.add_theme_constant_override("h_separation", 4)
		row.add_theme_constant_override("v_separation", 4)
		_detail.add_child(row)
		for beard: String in CharacterLook.BEARDS:
			var button: Button = Button.new()
			button.name = "Beard_" + beard
			button.text = str(CharacterLook.BEARD_LABELS[beard])
			button.toggle_mode = true
			button.button_pressed = str(look["beard"]) == beard
			button.custom_minimum_size = Vector2(0, 30)
			button.pressed.connect(func() -> void: set_hair("beard", beard))
			row.add_child(button)


func _small_heading(text: String) -> Label:
	return _label(text.to_upper(), 11, MUTED_COLOR)


# --- Saved outfits ----------------------------------------------------------------------

## Saves what is worn now as a new outfit; returns "" or an error.
func save_outfit(outfit_name: String = "") -> String:
	var outfits: Array[Dictionary] = SaveManager.get_outfits()
	if outfit_name.strip_edges() == "":
		outfit_name = "Outfit %d" % (outfits.size() + 1)
	outfits.append({"name": outfit_name.strip_edges(), "frame": _frame(), "clothes": CharacterLook.clothes_of(look)})
	var error: String = SaveManager.set_outfits(outfits)
	_status.text = error if error != "" else "Saved \"%s\"." % outfit_name.strip_edges()
	_refresh_outfits()
	return error


## Wears a saved outfit (by its place in SaveManager.get_outfits()).
func apply_outfit(index: int) -> void:
	var outfits: Array[Dictionary] = SaveManager.get_outfits()
	if index < 0 or index >= outfits.size():
		return
	look = CharacterLook.with_clothes(look, outfits[index]["clothes"])
	if is_instance_valid(preview):
		preview.set_look(look)
	_refresh_cards()


func rename_outfit(index: int, outfit_name: String) -> String:
	var outfits: Array[Dictionary] = SaveManager.get_outfits()
	if index < 0 or index >= outfits.size() or outfit_name.strip_edges() == "":
		return "Give the outfit a name."
	outfits[index]["name"] = outfit_name.strip_edges()
	var error: String = SaveManager.set_outfits(outfits)
	_refresh_outfits()
	return error


func duplicate_outfit(index: int) -> String:
	var outfits: Array[Dictionary] = SaveManager.get_outfits()
	if index < 0 or index >= outfits.size():
		return "No such outfit."
	var copy: Dictionary = outfits[index].duplicate(true)
	copy["name"] = (str(copy["name"]) + " copy").left(SaveManager.MAX_OUTFIT_NAME_LENGTH)
	outfits.insert(index + 1, copy)
	var error: String = SaveManager.set_outfits(outfits)
	_refresh_outfits()
	return error


func remove_outfit(index: int) -> String:
	var outfits: Array[Dictionary] = SaveManager.get_outfits()
	if index < 0 or index >= outfits.size():
		return "No such outfit."
	outfits.remove_at(index)
	var error: String = SaveManager.set_outfits(outfits)
	_refresh_outfits()
	return error


func _refresh_outfits() -> void:
	if _outfits_box == null:
		return
	for child: Node in _outfits_box.get_children():
		_outfits_box.remove_child(child)
		child.queue_free()
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	_outfits_box.add_child(top)
	var heading: Label = _small_heading("My outfits")
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(heading)
	var save_button: Button = _small_button("SaveOutfit", "Save this outfit", func() -> void: save_outfit())
	save_button.custom_minimum_size = Vector2(0, 30)
	save_button.add_theme_font_size_override("font_size", 13)
	top.add_child(save_button)
	var outfits: Array[Dictionary] = SaveManager.get_outfits()
	var list: VBoxContainer = VBoxContainer.new()
	list.name = "OutfitList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	var shown: int = 0
	for index: int in outfits.size():
		if str(outfits[index]["frame"]) != _frame():
			continue
		shown += 1
		var saved_name: String = str(outfits[index]["name"])
		var row: HBoxContainer = HBoxContainer.new()
		row.name = "Outfit_%d" % index
		row.add_theme_constant_override("separation", 3)
		var field: LineEdit = LineEdit.new()
		field.name = "Name"
		field.text = saved_name
		field.max_length = SaveManager.MAX_OUTFIT_NAME_LENGTH
		field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		field.add_theme_font_size_override("font_size", 13)
		field.tooltip_text = "Type a new name and press Enter"
		field.text_submitted.connect(func(text: String) -> void: rename_outfit(index, text))
		row.add_child(field)
		for action: Array in [["Wear", "Wear", func() -> void: apply_outfit(index)], ["Copy", "Copy", func() -> void: duplicate_outfit(index)], ["Remove", "X", func() -> void: remove_outfit(index)]]:
			var button: Button = _small_button(str(action[0]), str(action[1]), action[2])
			button.custom_minimum_size = Vector2(0, 28)
			button.add_theme_font_size_override("font_size", 12)
			row.add_child(button)
		list.add_child(row)
	if shown == 0:
		var empty: Label = _label("Save a look you like to come back to it.", 12, MUTED_COLOR)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(empty)
	var holder: ScrollContainer = ScrollContainer.new()
	holder.name = "OutfitScroll"
	holder.custom_minimum_size = Vector2(0, 30 if shown == 0 else mini(shown, 4) * 33)
	holder.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(list)
	_outfits_box.add_child(holder)


# --- The view ---------------------------------------------------------------------------

## Turns the character to face the camera (0), side on (PI / 2) or away (PI).
func set_view(angle: float) -> void:
	if _busy or not is_instance_valid(preview):
		return
	var target: float = atan2(-_front.x, -_front.z) + angle
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(preview, "rotation:y", preview.rotation.y + wrapf(target - preview.rotation.y, -PI, PI), 0.3)


## Zooms in (negative) or out; the view rises to the face as it closes in.
func zoom_by(amount: float) -> void:
	_zoom = clampf(_zoom + amount, ZOOM_MIN, ZOOM_MAX)
	if is_instance_valid(_camera):
		_place_camera()


func reset_view() -> void:
	_zoom = 1.0
	set_view(0.0)
	if is_instance_valid(_camera):
		_place_camera()


func _on_turn_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			_dragging = button.pressed
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_by(-0.08)
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_by(0.08)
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
	button.custom_minimum_size = Vector2(44, 36)
	button.pressed.connect(action)
	return button


func _label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
