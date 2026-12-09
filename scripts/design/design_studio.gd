extends CanvasLayer
class_name DesignStudio
## The Home Studio: the house's customisation, opened from the computer in the
## Study (DesignComputer). Replaces the pause-menu Furnish and Decorate panels
## as the way to change the home (those stay in the code, unused by the menu).
##
## Screens:
##   rooms  - a card for every room (DesignRooms) with a live picture of it.
##   room   - the real room seen by an orbit camera (DesignCamera) with the
##            walls on the camera's side cut away (DesignRoomView). Hover
##            highlights a piece, a click opens its panel. A room with areas
##            (the garden: pool, pergola, lounge, dog house) first offers the
##            areas; a click on one zooms in and its pieces become pickable.
##   panel  - what that piece offers: other models (FurniturePlaces), its
##            materials (CustomizableObject), or wall and floor finishes.
##
## Every choice is a preview in the real house until Apply; Discard (or
## leaving without applying) puts the saved look back. Apply needs the design
## lock (DesignLock): only one person edits at a time, everyone else browses.
## The player stays in the Study the whole time; only the camera changes.

signal closed

const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
const MATERIAL_LIBRARY = preload("res://scripts/customization/material_library.gd")
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const THUMBNAIL_DIR: String = "res://assets/thumbnails/models/"
## Pictures of the house's own original pieces, per place
## (tools/thumbnails.tscn -- originals).
const ORIGINALS_DIR: String = "res://assets/thumbnails/originals/"
const ORIGINAL_PREFIX: String = "original:"

const BACKGROUND: Color = Color(0.075, 0.09, 0.085, 1.0)
const PANEL: Color = Color(0.11, 0.135, 0.125, 0.97)
const CARD: Color = Color(0.15, 0.18, 0.165, 1.0)
const CARD_HOVER: Color = Color(0.2, 0.24, 0.215, 1.0)
const ACCENT: Color = Color(0.93, 0.74, 0.47, 1.0)
const TEXT: Color = Color(0.95, 0.92, 0.85, 1.0)
const MUTED: Color = Color(0.7, 0.68, 0.6, 1.0)
const WARNING: Color = Color(0.95, 0.62, 0.42, 1.0)
const ROOM_PICTURE_SIZE: Vector2i = Vector2i(400, 225)
const DRAG_THRESHOLD: float = 5.0
## Garden areas: how far above the ground their names float, and their tint.
const ZONE_LABEL_HEIGHT: float = 2.3
const ZONE_FILL: Color = Color(1.0, 0.86, 0.55, 0.16)
const ZONE_FILL_HOVER: Color = Color(1.0, 0.86, 0.55, 0.5)

var is_open: bool = false
## "rooms" or "room".
var screen: String = "rooms"
var lock: DesignLock
var room_view: DesignRoomView
var camera: DesignCamera
var places: FurniturePlaces
var rooms: Array[Dictionary] = []
var current_room: Dictionary = {}
## The open panel's target ({} when none): {"type", "id", "name"}.
var selected: Dictionary = {}
## The room whose areas are offered (the garden), {} in other rooms; while an
## area is open current_room is that area and current_zone says which.
var zone_room: Dictionary = {}
var current_zone: Dictionary = {}
var hovered_zone: String = ""

var _world: Node3D
var _player_camera: Camera3D
var _rooms_screen: Control
var _room_screen: Control
var _card_grid: GridContainer
var _room_pictures: Dictionary = {}
var _card_pictures: Dictionary = {}
var _lock_banner: PanelContainer
var _lock_label: Label
var _room_title: Label
var _room_lock_chip: Label
var _pending_label: Label
var _apply_button: Button
var _discard_button: Button
var _hover_tip: PanelContainer
var _hover_label: Label
var _status_label: Label
var _object_panel: PanelContainer
var _object_title: Label
var _object_subtitle: Label
var _tab_row: HBoxContainer
var _tab_content: VBoxContainer
var _object_note: Label
var _undo_piece_button: Button
var _confirm: PanelContainer
var _view_input: Control
var _active_tab: String = ""
var _style_filter: String = ""
## Material previews: CustomizableObjects with a preview, and finish previews.
var _touched_objects: Array = []
## True while the saved look is shown for comparison (the preview is kept aside).
var comparing: bool = false
var _compare_snapshot: Dictionary = {}
var _compare_button: Button
var _finish_preview: Dictionary = {}
var _dirty_rooms: Dictionary = {}
var _drag_button: int = 0
var _drag_distance: float = 0.0
var _press_position: Vector2 = Vector2.ZERO
var _busy: bool = false
var _icons: Dictionary = {}
var _picture_job_running: bool = false
var _picture_view: DesignRoomView
## "room/style" -> how many times that style was tried (next variant each time).
var _room_style_round: Dictionary = {}
var _room_style_button: Button
var _zone_back_button: Button
var _zone_marks: Node3D
## zone id -> the StandardMaterial3D of its ground tint.
var _zone_fills: Dictionary = {}


func _ready() -> void:
	name = "DesignStudio"
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	lock = DesignLock.new()
	add_child(lock)
	lock.changed.connect(_refresh_lock)
	SaveManager.design_write_guard = lock.write_guard
	_world = Node3D.new()
	_world.name = "StudioWorld"
	add_child(_world)
	camera = DesignCamera.new()
	_world.add_child(camera)
	room_view = DesignRoomView.new()
	_world.add_child(room_view)
	room_view.hover_changed.connect(_on_hover_changed)
	_build_interface()
	hide()


func _exit_tree() -> void:
	if SaveManager.design_write_guard == Callable(lock, "write_guard"):
		SaveManager.design_write_guard = Callable()


# --- Opening and closing ----------------------------------------------------------

## Opens the studio on the room cards, or straight on a piece (place id).
const TOWN_GROUP: String = "villa_neighbourhood"
## The only studio room that shows the town around it.
const TOWN_ROOM: String = "garden"


func open_studio(focus_place: String = "") -> void:
	if is_open:
		return
	places = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	room_view.places = places
	room_view.scene_root = get_tree().current_scene if get_tree().current_scene != null else get_parent()
	var player: Node = get_tree().get_first_node_in_group("player")
	room_view.skip_root = player
	_player_camera = get_viewport().get_camera_3d()
	rooms = DesignRooms.collect(places)
	is_open = true
	_set_town_hidden(true)
	show()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_touched_objects = []
	_finish_preview = {}
	_dirty_rooms = {}
	_status_label.text = ""
	_show_rooms_screen()
	_refresh_lock()
	await lock.open_session()
	if not is_open:
		return
	if focus_place != "" and places != null and places.has_place(focus_place):
		var room: Dictionary = _room_by_id(places.place_room(focus_place))
		if not room.is_empty():
			open_room(room)
			for zone: Dictionary in room.get("zones", []):
				if focus_place in (zone["places"] as Array):
					open_zone(str(zone["id"]))
			_select({"type": "place", "id": focus_place, "name": places.place_name(focus_place)})
			return
	_make_room_pictures()


## Esc: closes the panel, then the room, then the studio.
func go_back() -> void:
	if not is_open:
		return
	if _confirm.visible:
		_confirm.hide()
		return
	if not selected.is_empty():
		_select({})
	elif screen == "room" and not current_zone.is_empty():
		show_whole_room()
	elif screen == "room":
		_show_rooms_screen()
	else:
		request_close()


func request_close() -> void:
	if pending_count() > 0:
		_confirm.show()
		return
	await _close_now()


func _close_now() -> void:
	if not is_open or _busy:
		return
	_busy = true
	_confirm.hide()
	discard_changes()
	if is_instance_valid(_picture_view):
		_picture_view.leave()
	_leave_room()
	_set_town_hidden(false)
	camera.current = false
	if is_instance_valid(_player_camera):
		_player_camera.current = true
	is_open = false
	hide()
	# Applied changes reach the partner before the lock is let go.
	if lock.remote_home_id != "" and SyncManager.get_home_id() != "":
		await SyncManager.sync_now()
	await lock.close_session()
	_busy = false
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	closed.emit()


func _room_by_id(room_id: String) -> Dictionary:
	for room: Dictionary in rooms:
		if str(room["id"]) == room_id:
			return room
	return {}


# --- Screens --------------------------------------------------------------------

func _show_rooms_screen() -> void:
	_select({})
	_leave_room()
	screen = "rooms"
	_rooms_screen.show()
	_room_screen.hide()
	_rebuild_cards()
	_make_room_pictures()


## Enters a room's 3D view. A room with areas (the garden) shows them first.
func open_room(room: Dictionary, glide: bool = false) -> void:
	# A room picture may be half taken: give its meshes back first, so the
	# two views never hold the same meshes' layers.
	if is_instance_valid(_picture_view):
		_picture_view.leave()
	_select({})
	zone_room = room if room.has("zones") else {}
	current_zone = {}
	_enter_view(room, glide)
	_show_zone_marks()


## Zooms into one area of the garden; only its pieces can be picked there.
func open_zone(zone_id: String) -> void:
	var zone: Dictionary = _zone_by_id(zone_id)
	if zone.is_empty():
		return
	_select({})
	_clear_zone_marks()
	current_zone = zone
	var area: Dictionary = zone_room.duplicate()
	area.erase("zones")
	area["name"] = "%s · %s" % [zone_room["name"], zone["name"]]
	area["rect"] = zone["rect"]
	area["places"] = zone["places"]
	area["view_yaw"] = zone["view_yaw"]
	area["zone"] = zone_id
	_enter_view(area, true)


## Back from an area to the whole garden.
func show_whole_room() -> void:
	if not zone_room.is_empty():
		open_room(zone_room, true)


func in_zone_overview() -> bool:
	return screen == "room" and not zone_room.is_empty() and current_zone.is_empty()


## What the camera frames: a room with areas frames the areas (not the far
## corners where only trees stand).
func _frame_rect(room: Dictionary) -> Rect2:
	var rect: Rect2 = room["rect"]
	if not room.has("zones"):
		return rect
	var areas: Rect2 = Rect2()
	var first: bool = true
	for zone: Dictionary in room["zones"]:
		areas = zone["rect"] if first else areas.merge(zone["rect"])
		first = false
	return rect if first else areas.grow(1.0)


func _zone_by_id(zone_id: String) -> Dictionary:
	for zone: Dictionary in zone_room.get("zones", []):
		if str(zone["id"]) == zone_id:
			return zone
	return {}


func _enter_view(room: Dictionary, glide: bool) -> void:
	current_room = room
	screen = "room"
	hovered_zone = ""
	_rooms_screen.hide()
	_room_screen.show()
	# In an area the back button already names the garden.
	_room_title.text = str(room["name"]) if current_zone.is_empty() else str(current_zone.get("name", room["name"]))
	_room_title.tooltip_text = str(room["name"])
	_zone_back_button.visible = not current_zone.is_empty()
	_zone_back_button.text = "‹  %s" % zone_room.get("name", "")
	camera.current = true
	camera.frame_room(_frame_rect(room), float(room["floor_y"]), float(room["height"]), bool(room["outdoor"]), float(room.get("view_yaw", deg_to_rad(35.0))), glide)
	if room.has("zones"):
		# The view frames the areas; the camera may still move over the whole garden.
		camera.bounds = (room["rect"] as Rect2).grow(1.0)
		camera.max_distance = maxf(camera.max_distance, maxf((room["rect"] as Rect2).size.x, (room["rect"] as Rect2).size.y) * 1.6)
	_hover_tip.hide()
	# The town shows only around the garden; indoors it looked absurd.
	_set_town_hidden(str(room.get("id", "")) != TOWN_ROOM)
	room_view.enter(room, camera)
	_refresh_pending()
	_refresh_lock()


func _leave_room() -> void:
	room_view.leave()
	_set_town_hidden(true)
	_clear_zone_marks()
	current_room = {}
	zone_room = {}
	current_zone = {}
	hovered_zone = ""
	_hover_tip.hide()


# --- Garden areas -----------------------------------------------------------------

## A faint tint on the ground and a floating name for every area.
func _show_zone_marks() -> void:
	_clear_zone_marks()
	if zone_room.is_empty():
		return
	_zone_marks = Node3D.new()
	_zone_marks.name = "ZoneMarks"
	_world.add_child(_zone_marks)
	var ground: float = float(zone_room["floor_y"])
	for zone: Dictionary in zone_room["zones"]:
		var rect: Rect2 = zone["rect"]
		var fill: StandardMaterial3D = StandardMaterial3D.new()
		fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fill.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fill.albedo_color = ZONE_FILL
		fill.cull_mode = BaseMaterial3D.CULL_DISABLED
		fill.render_priority = 1
		var plane: PlaneMesh = PlaneMesh.new()
		plane.size = rect.size
		var tint: MeshInstance3D = MeshInstance3D.new()
		tint.name = "ZoneTint_%s" % zone["id"]
		tint.mesh = plane
		tint.material_override = fill
		tint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tint.position = Vector3(rect.get_center().x, ground + 0.1, rect.get_center().y)
		_zone_marks.add_child(tint)
		_zone_fills[str(zone["id"])] = fill
		var label: Label3D = Label3D.new()
		label.name = "ZoneLabel_%s" % zone["id"]
		label.text = str(zone["name"])
		label.font_size = 30
		label.pixel_size = 0.0011
		label.outline_size = 10
		label.fixed_size = true
		label.modulate = TEXT
		label.outline_modulate = Color(0.08, 0.07, 0.06, 0.9)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.position = Vector3(rect.get_center().x, ground + ZONE_LABEL_HEIGHT, rect.get_center().y)
		_zone_marks.add_child(label)


func _clear_zone_marks() -> void:
	if is_instance_valid(_zone_marks):
		_world.remove_child(_zone_marks)
		_zone_marks.queue_free()
	_zone_marks = null
	_zone_fills = {}
	room_view.set_hovered_group([])


## The area under a screen point in the garden overview: the area of the piece
## under it, else the area of the ground under it. "" for none (a piece that
## belongs to no area, such as a tree, stays pickable on its own).
func zone_at(screen_point: Vector2) -> String:
	if not in_zone_overview():
		return ""
	var target: Dictionary = room_view.pick(screen_point)
	if str(target.get("type", "")) == "place":
		for zone: Dictionary in zone_room["zones"]:
			if str(target["id"]) in (zone["places"] as Array):
				return str(zone["id"])
		return ""
	var from: Vector3 = camera.project_ray_origin(screen_point)
	var direction: Vector3 = camera.project_ray_normal(screen_point)
	if direction.y > -0.001:
		return ""
	var ground: Vector3 = from + direction * ((float(zone_room["floor_y"]) - from.y) / direction.y)
	for zone: Dictionary in zone_room["zones"]:
		if (zone["rect"] as Rect2).grow(0.3).has_point(Vector2(ground.x, ground.z)):
			return str(zone["id"])
	return ""


func _set_hovered_zone(zone_id: String) -> void:
	if zone_id == hovered_zone:
		return
	hovered_zone = zone_id
	for id: String in _zone_fills:
		(_zone_fills[id] as StandardMaterial3D).albedo_color = ZONE_FILL_HOVER if id == zone_id else ZONE_FILL
	var keys: Array[String] = []
	for place_id: Variant in _zone_by_id(zone_id).get("places", []):
		keys.append(DesignRoomView.key_of({"type": "place", "id": str(place_id)}))
	room_view.set_hovered_group(keys)


## Screen point of an area's middle (for tests and tools).
func zone_screen_point(zone_id: String) -> Vector2:
	var zone: Dictionary = _zone_by_id(zone_id)
	if zone.is_empty():
		return Vector2(-1.0, -1.0)
	var centre: Vector2 = (zone["rect"] as Rect2).get_center()
	return camera.unproject_position(Vector3(centre.x, float(zone_room["floor_y"]), centre.y))


# --- Room cards ---------------------------------------------------------------

func _rebuild_cards() -> void:
	for child: Node in _card_grid.get_children():
		child.queue_free()
	_card_pictures = {}
	for room: Dictionary in rooms:
		_card_grid.add_child(_make_card(room))


func _make_card(room: Dictionary) -> Control:
	var button: Button = Button.new()
	button.name = "Room_%s" % room["id"]
	button.custom_minimum_size = Vector2(300, 236)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("normal", _box(CARD, 12, 0))
	button.add_theme_stylebox_override("hover", _box(CARD_HOVER, 12, 0, ACCENT))
	button.add_theme_stylebox_override("pressed", _box(CARD_HOVER, 12, 0, ACCENT))
	button.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0), 12, 0, ACCENT))
	button.pressed.connect(open_room.bind(room))
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 8
	box.offset_top = 8
	box.offset_right = -8
	box.offset_bottom = -8
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	button.add_child(box)
	var picture: TextureRect = TextureRect.new()
	picture.name = "Picture"
	picture.custom_minimum_size = Vector2(284, 160)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.texture = _room_pictures.get(str(room["id"]), _placeholder_picture())
	box.add_child(picture)
	_card_pictures[str(room["id"])] = picture
	box.add_child(_label(str(room["name"]), 19, TEXT))
	box.add_child(_label(DesignRooms.summary(room), 13, MUTED))
	return button


func _placeholder_picture() -> Texture2D:
	if _icons.has("_room_placeholder"):
		return _icons["_room_placeholder"]
	var image: Image = Image.create(16, 9, false, Image.FORMAT_RGB8)
	image.fill(Color(0.2, 0.23, 0.21))
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_icons["_room_placeholder"] = texture
	return texture


## Takes a picture of every room that has none (or changed), one after the
## other, with a second camera in a small viewport that shares the world.
func _make_room_pictures() -> void:
	if _picture_job_running or places == null:
		return
	_picture_job_running = true
	var viewport: SubViewport = SubViewport.new()
	viewport.size = ROOM_PICTURE_SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_4X
	add_child(viewport)
	var picture_camera: DesignCamera = DesignCamera.new()
	picture_camera.set_process(false)
	viewport.add_child(picture_camera)
	var picture_view: DesignRoomView = DesignRoomView.new()
	picture_view.places = places
	picture_view.scene_root = room_view.scene_root
	picture_view.skip_root = room_view.skip_root
	picture_view.set_process(false)
	viewport.add_child(picture_view)
	_picture_view = picture_view
	picture_camera.current = true
	for room: Dictionary in rooms:
		var room_id: String = str(room["id"])
		if _room_pictures.has(room_id) and not _dirty_rooms.has(room_id):
			continue
		if not is_open or screen != "rooms":
			break
		picture_camera.frame_room(room["rect"], float(room["floor_y"]), float(room["height"]), bool(room["outdoor"]), float(room.get("view_yaw", deg_to_rad(35.0))))
		picture_view.room = room
		_set_town_hidden(room_id != TOWN_ROOM)
		picture_view._camera = picture_camera
		picture_camera.cull_mask = 0xFFFFF & ~DesignRoomView.HIDDEN_LAYER
		picture_view._collect_meshes()
		picture_view.update_cutaway(true)
		for i: int in 3:
			await RenderingServer.frame_post_draw
		if picture_view.room.is_empty() or not is_open or screen != "rooms":
			break
		var image: Image = viewport.get_texture().get_image()
		picture_view.leave()
		if image == null:
			continue
		var texture: ImageTexture = ImageTexture.create_from_image(image)
		_room_pictures[room_id] = texture
		_dirty_rooms.erase(room_id)
		if _card_pictures.has(room_id) and is_instance_valid(_card_pictures[room_id]):
			(_card_pictures[room_id] as TextureRect).texture = texture
	picture_view.leave()
	_set_town_hidden(true)
	_picture_view = null
	viewport.queue_free()
	_picture_job_running = false


func has_room_picture(room_id: String) -> bool:
	return _room_pictures.has(room_id)


# --- Mouse in the room view -------------------------------------------------------

func _on_view_input(event: InputEvent) -> void:
	if screen != "room":
		return
	if event is InputEventMouseButton:
		var button: InputEventMouseButton = event
		if button.button_index == MOUSE_BUTTON_WHEEL_UP and button.pressed:
			camera.zoom(-1.0)
		elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN and button.pressed:
			camera.zoom(1.0)
		elif button.pressed:
			_drag_button = button.button_index
			_drag_distance = 0.0
			_press_position = button.position
		else:
			if button.button_index == MOUSE_BUTTON_LEFT and _drag_distance < DRAG_THRESHOLD:
				click_at(button.position)
			_drag_button = 0
		_view_input.accept_event()
	elif event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		if _drag_button == MOUSE_BUTTON_RIGHT:
			camera.orbit(motion.relative)
			_drag_distance += motion.relative.length()
		elif _drag_button == MOUSE_BUTTON_MIDDLE:
			camera.pan(motion.relative)
			_drag_distance += motion.relative.length()
		elif _drag_button == MOUSE_BUTTON_LEFT:
			_drag_distance += motion.relative.length()
		else:
			hover_at(motion.position)
		_view_input.accept_event()


## Nothing under the mouse any more (it went onto a panel).
func clear_hover() -> void:
	if _drag_button != 0:
		return
	room_view.set_hovered("")
	if in_zone_overview():
		_set_hovered_zone("")
	_hover_tip.hide()


## The town around the plot is not part of the house: hidden in the Home
## Studio except while the garden is edited.
func _set_town_hidden(hidden: bool) -> void:
	for node: Node in get_tree().get_nodes_in_group(TOWN_GROUP):
		if node is Node3D:
			(node as Node3D).visible = not hidden


func hover_at(screen_point: Vector2) -> void:
	if in_zone_overview():
		var zone_id: String = zone_at(screen_point)
		_set_hovered_zone(zone_id)
		if zone_id != "":
			room_view.set_hovered("")
			var count: int = (_zone_by_id(zone_id)["places"] as Array).size()
			_show_hover_tip("%s\n%d piece%s · click to look closer" % [_zone_by_id(zone_id)["name"], count, "" if count == 1 else "s"], screen_point)
			return
	var target: Dictionary = room_view.pick(screen_point)
	room_view.set_hovered(DesignRoomView.key_of(target))
	if target.is_empty():
		_hover_tip.hide()
		return
	_show_hover_tip("%s\n%s" % [target["name"], "Click to change it" if lock.is_editing() else "Click to look at the options"], screen_point)


func _show_hover_tip(text: String, screen_point: Vector2) -> void:
	_hover_label.text = text
	_hover_tip.show()
	_hover_tip.reset_size()
	var place_at: Vector2 = screen_point + Vector2(18, 14)
	var limit: Vector2 = get_viewport().get_visible_rect().size - _hover_tip.size - Vector2(8, 8)
	_hover_tip.position = place_at.clamp(Vector2(8, 8), limit)


func click_at(screen_point: Vector2) -> void:
	_hover_tip.hide()
	if in_zone_overview():
		var zone_id: String = zone_at(screen_point)
		if zone_id != "":
			open_zone(zone_id)
			return
	var target: Dictionary = room_view.pick(screen_point)
	_select(target)


func _on_hover_changed(_target: Dictionary) -> void:
	pass


# --- The object panel -------------------------------------------------------------

func _select(target: Dictionary) -> void:
	selected = target
	room_view.set_selected(DesignRoomView.key_of(target))
	if target.is_empty():
		_object_panel.hide()
		return
	_object_panel.show()
	_style_filter = ""
	var tabs: Array[String] = capabilities(target)
	_active_tab = tabs[0] if not tabs.is_empty() else ""
	_refresh_object_panel()


## What a target offers, in panel order. Each piece defines its own: models
## when the library has pieces of its kind that fit, materials when the shown
## piece has customisable surfaces; walls and floors take finishes.
func capabilities(target: Dictionary) -> Array[String]:
	var result: Array[String] = []
	match str(target.get("type", "")):
		"place":
			var place_id: String = str(target["id"])
			if places != null and not places.candidates(place_id).is_empty():
				result.append("models")
			result.append("materials")
		"wall":
			result.append("wall")
		"floor":
			result.append("floor")
		"room":
			result.append("room")
	return result


func _refresh_object_panel() -> void:
	if selected.is_empty():
		return
	var type: String = str(selected["type"])
	_object_title.text = str(selected["name"])
	match type:
		"place":
			var place_id: String = str(selected["id"])
			var kind_text: String = FurniturePlaces.kind_name(places.place_kind(place_id))
			var shown: String = places.current_choice(place_id)
			_object_subtitle.text = "%s · %s" % [kind_text, "original piece" if shown == "" else ASSET_CATALOG.display_name(shown)]
		"wall":
			_object_subtitle.text = "%s · walls" % current_room.get("name", "")
		"floor":
			_object_subtitle.text = "%s · floor" % current_room.get("name", "")
		"room":
			_object_subtitle.text = "%s · every piece at once" % current_room.get("name", "")
	for child: Node in _tab_row.get_children():
		child.queue_free()
	var tabs: Array[String] = capabilities(selected)
	var titles: Dictionary = {"models": "Models", "materials": "Materials", "wall": "Wall finish", "floor": "Floor finish", "room": "Styles"}
	for tab: String in tabs:
		var tab_button: Button = Button.new()
		tab_button.name = "Tab_%s" % tab
		tab_button.text = str(titles[tab])
		tab_button.toggle_mode = true
		tab_button.button_pressed = tab == _active_tab
		tab_button.pressed.connect(_on_tab.bind(tab))
		_tab_row.add_child(tab_button)
	_object_note.visible = not lock.is_editing()
	_object_note.text = lock.commit_error() if not lock.is_editing() else ""
	_undo_piece_button.disabled = not _has_preview(selected)
	_fill_tab()


func _on_tab(tab: String) -> void:
	_active_tab = tab
	_refresh_object_panel()


func _fill_tab() -> void:
	for child: Node in _tab_content.get_children():
		child.queue_free()
	match _active_tab:
		"models":
			_fill_models()
		"materials":
			_fill_materials()
		"wall":
			_fill_finishes("walls")
		"floor":
			_fill_finishes("floors")
		"room":
			_fill_room_styles()


func _fill_models() -> void:
	var place_id: String = str(selected["id"])
	var models: Array[String] = places.candidates(place_id)
	var styles: Array[String] = []
	for asset_id: String in models:
		var style: String = FurniturePlaces.style_of(asset_id)
		if style != "" and not style in styles:
			styles.append(style)
	if styles.size() > 1:
		var filter: OptionButton = OptionButton.new()
		filter.name = "StyleFilter"
		filter.add_item("All styles")
		filter.set_item_metadata(0, "")
		var ordered: Array[String] = []
		for style: String in FurniturePlaces.STYLE_ORDER:
			if style in styles:
				ordered.append(style)
		for style: String in styles:
			if not style in ordered:
				ordered.append(style)
		for style: String in ordered:
			filter.add_item(FurniturePlaces.style_name(style))
			filter.set_item_metadata(filter.item_count - 1, style)
			if style == _style_filter:
				filter.select(filter.item_count - 1)
		filter.item_selected.connect(func(index: int) -> void:
			_style_filter = str(filter.get_item_metadata(index))
			_fill_tab())
		_tab_content.add_child(filter)
	var grid: GridContainer = GridContainer.new()
	grid.name = "Models"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_tab_content.add_child(grid)
	var current: String = places.current_choice(place_id)
	for asset_id: String in models:
		if _style_filter != "" and FurniturePlaces.style_of(asset_id) != _style_filter:
			continue
		grid.add_child(_model_tile(place_id, asset_id, ASSET_CATALOG.display_name(asset_id), current == asset_id))


func _model_tile(place_id: String, asset_id: String, title: String, chosen: bool) -> Button:
	var tile: Button = Button.new()
	tile.name = "Model_%s" % (asset_id if asset_id != "" else "original")
	tile.toggle_mode = true
	tile.button_pressed = chosen
	tile.custom_minimum_size = Vector2(112, 128)
	tile.icon = _thumbnail(asset_id) if asset_id != "" else _original_thumbnail(place_id)
	tile.expand_icon = true
	tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tile.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	tile.text = title
	tile.clip_text = true
	tile.tooltip_text = title
	tile.add_theme_font_size_override("font_size", 11)
	tile.add_theme_stylebox_override("normal", _box(CARD, 8, 4))
	tile.add_theme_stylebox_override("hover", _box(CARD_HOVER, 8, 4, ACCENT))
	tile.add_theme_stylebox_override("pressed", _box(CARD_HOVER, 8, 4, ACCENT))
	tile.disabled = not lock.is_editing()
	tile.pressed.connect(choose_model.bind(place_id, asset_id))
	return tile


## Shows a model at a place (preview until Apply).
func choose_model(place_id: String, asset_id: String) -> String:
	set_comparing(false)
	var error: String = lock.commit_error()
	if error == "":
		error = places.preview(place_id, asset_id)
	_status_label.text = error
	_dirty_rooms[places.place_room(place_id)] = true
	_refresh_pending()
	if not selected.is_empty() and str(selected.get("id", "")) == place_id:
		_refresh_object_panel()
	return error


func _fill_materials() -> void:
	var place_id: String = str(selected["id"])
	var object: CustomizableObject = places.materials_object(place_id)
	if object == null or object.slot_ids().is_empty():
		var note: Label = _label("This piece has no surfaces whose colour can change.", 14, MUTED)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_tab_content.add_child(note)
		return
	var seen: Dictionary = {}
	for slot_id: String in object.slot_ids():
		var category: String = MATERIAL_LIBRARY.category_name(object.slot_category(slot_id))
		seen[category] = int(seen.get(category, 0)) + 1
		var heading: String = category if int(seen[category]) == 1 else "%s %d" % [category, int(seen[category])]
		_tab_content.add_child(_label(heading, 14, TEXT))
		var flow: HFlowContainer = HFlowContainer.new()
		flow.name = "Slot_%s" % slot_id
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		_tab_content.add_child(flow)
		var current: String = object.current_choice(slot_id)
		flow.add_child(_swatch("Original", _original_swatch_icon(place_id, object, slot_id), current == "", choose_material.bind(place_id, slot_id, "")))
		for entry: Dictionary in object.compatible_materials(slot_id):
			var material_id: String = str(entry.get("id", ""))
			flow.add_child(_swatch(str(entry.get("name", material_id)), _colour_icon(MATERIAL_LIBRARY.swatch_color(material_id)), current == material_id, choose_material.bind(place_id, slot_id, material_id)))


## Shows a material on one surface of the piece at a place (preview until Apply).
func choose_material(place_id: String, slot_id: String, material_id: String) -> String:
	set_comparing(false)
	var error: String = lock.commit_error()
	var object: CustomizableObject = places.materials_object(place_id) if places != null else null
	if error == "" and object == null:
		error = "This piece has no surfaces to change."
	if error == "":
		error = object.preview_material(slot_id, material_id)
	if error == "" and not object in _touched_objects:
		_touched_objects.append(object)
	_status_label.text = error
	_dirty_rooms[places.place_room(place_id)] = true
	_refresh_pending()
	if not selected.is_empty():
		_refresh_object_panel()
	return error


## Styles that at least one piece of the room has a model of, in style order.
func room_styles() -> Array[String]:
	var found: Dictionary = {}
	for place_id: String in current_room.get("places", []):
		for asset_id: String in places.candidates(place_id):
			var style: String = FurniturePlaces.style_of(asset_id)
			if style != "":
				found[style] = int(found.get(style, 0)) + 1
	var result: Array[String] = []
	# A kids' room is styled with its own pieces only.
	var own_kid: Array[String] = FurniturePlaces.kid_styles(str(current_room.get("id", "")))
	if not own_kid.is_empty():
		for style: String in own_kid:
			if found.has(style):
				result.append(style)
		if not result.is_empty():
			return result
	for style: String in FurniturePlaces.STYLE_ORDER:
		if found.has(style):
			result.append(style)
	for style: Variant in found:
		if not str(style) in result:
			result.append(str(style))
	return result


func _fill_room_styles() -> void:
	var note: Label = _label("Gives every piece of the room a model of one style. Click the same style again for its next variant. Each piece can still be changed on its own afterwards.", 13, MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tab_content.add_child(note)
	var grid: GridContainer = GridContainer.new()
	grid.name = "RoomStyles"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_tab_content.add_child(grid)
	for style: String in room_styles():
		var examples: Array[String] = []
		for place_id: String in current_room.get("places", []):
			for asset_id: String in places.candidates(place_id):
				if FurniturePlaces.style_of(asset_id) == style:
					examples.append(asset_id)
					break
			if examples.size() >= 3:
				break
		grid.add_child(_style_card(style, FurniturePlaces.style_name(style), examples))


func _style_card(style: String, title: String, examples: Array[String]) -> Button:
	var card: Button = Button.new()
	card.name = "Style_%s" % style
	card.custom_minimum_size = Vector2(176, 104)
	card.tooltip_text = title
	card.add_theme_stylebox_override("normal", _box(CARD, 10, 6))
	card.add_theme_stylebox_override("hover", _box(CARD_HOVER, 10, 6, ACCENT))
	card.add_theme_stylebox_override("pressed", _box(CARD_HOVER, 10, 6, ACCENT))
	card.disabled = not lock.is_editing()
	card.pressed.connect(func() -> void:
		if style == "original":
			preview_room_original()
		else:
			preview_room_style(style))
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 6
	column.offset_top = 6
	column.offset_right = -6
	column.offset_bottom = -6
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 2)
	column.add_child(row)
	for asset_id: String in examples:
		var picture: TextureRect = TextureRect.new()
		picture.texture = _thumbnail(asset_id)
		picture.custom_minimum_size = Vector2(52, 52)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(picture)
	var label: Label = _label(title, 14, TEXT)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(label)
	return card


## Every piece of the room gets a model of the style (the next variant each
## time the same style is tried). Pieces with no model of it keep theirs.
## Returns how many pieces changed.
func preview_room_style(style: String) -> int:
	if lock.commit_error() != "" or current_room.is_empty():
		_status_label.text = lock.commit_error()
		return 0
	var key: String = "%s/%s" % [current_room["id"], style]
	var round_index: int = int(_room_style_round.get(key, -1)) + 1
	_room_style_round[key] = round_index
	var changed: int = 0
	# The pictures of a room take different prints; matching chairs stay alike.
	var seen: Dictionary = {}
	for place_id: String in current_room.get("places", []):
		var of_style: Array[String] = []
		for asset_id: String in places.candidates(place_id):
			if FurniturePlaces.style_of(asset_id) == style:
				of_style.append(asset_id)
		if of_style.is_empty():
			continue
		var kind: String = places.place_kind(place_id)
		var offset: int = int(seen.get(kind, 0)) if kind == "wall_art" else 0
		seen[kind] = offset + 1
		if places.preview(place_id, of_style[(round_index + offset) % of_style.size()]) == "":
			changed += 1
	_dirty_rooms[str(current_room["id"])] = true
	_status_label.text = "%s style on %d piece%s (variant %d). Apply keeps it." % [FurniturePlaces.style_name(style), changed, "" if changed == 1 else "s", round_index + 1]
	_refresh_pending()
	_refresh_object_panel()
	return changed


## Every piece of the room back to the house's original piece (preview).
func preview_room_original() -> void:
	if lock.commit_error() != "" or current_room.is_empty():
		_status_label.text = lock.commit_error()
		return
	for place_id: String in current_room.get("places", []):
		places.preview(place_id, "")
	_dirty_rooms[str(current_room["id"])] = true
	_status_label.text = "Original pieces everywhere in the room. Apply keeps it."
	_refresh_pending()
	_refresh_object_panel()


func _fill_finishes(surface: String) -> void:
	var room_id: String = str(selected["id"])
	var choice: Dictionary = _finish_choice(room_id)
	var current: String = str(choice["wall"] if surface == "walls" else choice["floor"])
	var groups: Dictionary = FINISH_LIBRARY.group_names(surface)
	var entries: Array[Dictionary] = FINISH_LIBRARY.walls() if surface == "walls" else FINISH_LIBRARY.floors()
	var by_group: Dictionary = {}
	var group_order: Array[String] = []
	# A kids' room shows its own papers and play mats first; other rooms never.
	var own_kid: Array[String] = FurniturePlaces.kid_styles(room_id)
	var kid_entries: Array[Dictionary] = []
	for entry: Dictionary in entries:
		var kid_of: Array[String] = []
		for style: Variant in entry.get("styles", []):
			if FurniturePlaces.is_kid_style(str(style)):
				kid_of.append(str(style))
		if kid_of.is_empty():
			continue
		var mine: bool = false
		for style: String in kid_of:
			mine = mine or style in own_kid
		if mine:
			kid_entries.append(entry)
	if not kid_entries.is_empty():
		by_group["kids"] = kid_entries
		group_order.append("kids")
	for entry: Dictionary in entries:
		if _is_kid_finish(entry):
			continue
		var group: String = str(entry.get("group", ""))
		if not by_group.has(group):
			by_group[group] = []
			group_order.append(group)
		(by_group[group] as Array).append(entry)
	var original_flow: HFlowContainer = HFlowContainer.new()
	_tab_content.add_child(original_flow)
	original_flow.add_child(_swatch("Original", _stripes(), current == "", choose_finish.bind(room_id, surface, "")))
	for group: String in group_order:
		var group_title: String = "For this kid's room" if group == "kids" else str(groups.get(group, group.capitalize()))
		_tab_content.add_child(_label(group_title, 14, TEXT))
		var flow: HFlowContainer = HFlowContainer.new()
		flow.name = "Group_%s" % group
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		_tab_content.add_child(flow)
		for entry: Dictionary in by_group[group]:
			var finish_id: String = str(entry["id"])
			flow.add_child(_swatch(str(entry.get("name", finish_id)), _finish_icon(finish_id), current == finish_id, choose_finish.bind(room_id, surface, finish_id)))


static func _is_kid_finish(entry: Dictionary) -> bool:
	for style: Variant in entry.get("styles", []):
		if FurniturePlaces.is_kid_style(str(style)):
			return true
	return false


func _finish_choice(room_id: String) -> Dictionary:
	if _finish_preview.has(room_id):
		return (_finish_preview[room_id] as Dictionary).duplicate()
	return SaveManager.get_room_finish(room_id).duplicate()


## Shows a wall or floor finish in a room (preview until Apply).
func choose_finish(room_id: String, surface: String, finish_id: String) -> String:
	set_comparing(false)
	var error: String = lock.commit_error()
	if error == "" and finish_id != "" and not FINISH_LIBRARY.has_finish(finish_id, surface):
		error = "Unknown finish."
	if error == "":
		var choice: Dictionary = _finish_choice(room_id)
		choice["wall" if surface == "walls" else "floor"] = finish_id
		_finish_preview[room_id] = choice
		VILLA_DECOR.apply_room(get_tree(), room_id, str(choice["wall"]), str(choice["floor"]))
		_dirty_rooms[room_id] = true
	_status_label.text = error
	_refresh_pending()
	if not selected.is_empty():
		_refresh_object_panel()
	return error


func _has_preview(target: Dictionary) -> bool:
	match str(target.get("type", "")):
		"place":
			var place_id: String = str(target["id"])
			if place_id in places.unsaved_places():
				return true
			var object: CustomizableObject = places.materials_object(place_id)
			return object != null and object.has_unsaved_changes()
		"wall", "floor":
			return _finish_differs(str(target["id"]))
		"room":
			for place_id: String in current_room.get("places", []):
				if place_id in places.unsaved_places():
					return true
	return false


func _finish_differs(room_id: String) -> bool:
	if not _finish_preview.has(room_id):
		return false
	var saved: Dictionary = SaveManager.get_room_finish(room_id)
	var preview: Dictionary = _finish_preview[room_id]
	return str(saved["wall"]) != str(preview["wall"]) or str(saved["floor"]) != str(preview["floor"])


## Puts the selected piece back to its saved look (other previews stay).
func undo_selected() -> void:
	if selected.is_empty():
		return
	match str(selected["type"]):
		"place":
			var place_id: String = str(selected["id"])
			var object: CustomizableObject = places.materials_object(place_id)
			if object != null:
				object.discard_preview()
			if place_id in places.unsaved_places():
				places.preview(place_id, places.saved_choice(place_id) if places.can_use(place_id, places.saved_choice(place_id)) else "")
		"room":
			for place_id: String in current_room.get("places", []):
				if place_id in places.unsaved_places():
					var saved: String = places.saved_choice(place_id)
					places.preview(place_id, saved if places.can_use(place_id, saved) else "")
		"wall", "floor":
			var room_id: String = str(selected["id"])
			_finish_preview.erase(room_id)
			var saved: Dictionary = SaveManager.get_room_finish(room_id)
			VILLA_DECOR.apply_room(get_tree(), room_id, str(saved["wall"]), str(saved["floor"]))
	_refresh_pending()
	_refresh_object_panel()


# --- Apply and discard ------------------------------------------------------------

## Shows the saved look (on) or the changes again (off). The changes are kept
## aside meanwhile, models, materials and finishes alike, and come back as they
## were. Nothing is saved either way.
func set_comparing(on: bool) -> void:
	if on == comparing:
		return
	if on:
		if pending_count() == 0:
			return
		var models: Dictionary = {}
		for place_id: String in places.unsaved_places():
			models[place_id] = places.current_choice(place_id)
		var materials: Dictionary = {}
		for object: Variant in _touched_objects:
			if is_instance_valid(object) and (object as CustomizableObject).has_unsaved_changes():
				var custom: CustomizableObject = object
				materials[custom.object_id] = custom.preview_choices()
		_compare_snapshot = {"models": models, "materials": materials, "finishes": _finish_preview.duplicate(true)}
		places.discard_preview()
		for object: Variant in _touched_objects:
			if is_instance_valid(object):
				(object as CustomizableObject).discard_preview()
		for room_id: String in _finish_preview:
			var saved: Dictionary = SaveManager.get_room_finish(room_id)
			VILLA_DECOR.apply_room(get_tree(), room_id, str(saved["wall"]), str(saved["floor"]))
		comparing = true
		_status_label.text = "This is the saved look. Let go to see your changes."
	else:
		comparing = false
		var models: Dictionary = _compare_snapshot.get("models", {})
		for place_id: String in models:
			places.preview(place_id, str(models[place_id]))
		var materials: Dictionary = _compare_snapshot.get("materials", {})
		for object_id: String in materials:
			var place_id: String = object_id.get_slice(":", 0)
			var object: CustomizableObject = places.materials_object(place_id)
			if object == null or object.object_id != object_id:
				continue
			var slots: Dictionary = materials[object_id]
			for slot_id: String in slots:
				object.preview_material(slot_id, str(slots[slot_id]))
			if not object in _touched_objects:
				_touched_objects.append(object)
		_finish_preview = _compare_snapshot.get("finishes", {})
		for room_id: String in _finish_preview:
			var choice: Dictionary = _finish_preview[room_id]
			VILLA_DECOR.apply_room(get_tree(), room_id, str(choice["wall"]), str(choice["floor"]))
		_compare_snapshot = {}
		_status_label.text = ""
	_compare_button.text = "Showing the saved look" if comparing else "Hold to see before"
	_refresh_pending()


func pending_count() -> int:
	if comparing:
		return (_compare_snapshot["models"] as Dictionary).size() + (_compare_snapshot["materials"] as Dictionary).size() + (_compare_snapshot["finishes"] as Dictionary).size()
	var count: int = 0
	if places != null:
		count += places.unsaved_places().size()
	for object: Variant in _touched_objects:
		if is_instance_valid(object) and (object as CustomizableObject).has_unsaved_changes():
			count += 1
	for room_id: String in _finish_preview:
		if _finish_differs(room_id):
			count += 1
	return count


## Saves every preview. Only the lock holder can; the lock is renewed first,
## so an expired lease never saves anything. Returns "" or the error.
func apply_changes() -> String:
	if _busy:
		return "Busy."
	set_comparing(false)
	_busy = true
	if lock.state == "editing":
		await lock.renew()
	var error: String = lock.commit_error()
	if error != "":
		_busy = false
		_status_label.text = error
		_refresh_lock()
		return error
	var errors: Array[String] = []
	for object: Variant in _touched_objects:
		if is_instance_valid(object) and (object as CustomizableObject).has_unsaved_changes():
			var object_error: String = (object as CustomizableObject).keep_changes()
			if object_error != "":
				errors.append(object_error)
	_touched_objects = _touched_objects.filter(func(object: Variant) -> bool: return is_instance_valid(object) and (object as CustomizableObject).has_unsaved_changes())
	if places != null and places.has_unsaved_changes():
		var furniture_error: String = places.keep_changes()
		if furniture_error != "":
			errors.append(furniture_error)
	for room_id: String in _finish_preview.keys():
		if not _finish_differs(room_id):
			_finish_preview.erase(room_id)
			continue
		var choice: Dictionary = _finish_preview[room_id]
		var finish_error: String = SaveManager.set_room_finish(room_id, str(choice["wall"]), str(choice["floor"]))
		if finish_error != "":
			errors.append(finish_error)
		else:
			_finish_preview.erase(room_id)
	if lock.remote_home_id != "" and SyncManager.get_home_id() != "":
		SyncManager.sync_now()
	_busy = false
	error = "\n".join(errors)
	_status_label.text = error if error != "" else "Saved. The house keeps this look."
	_refresh_pending()
	if not selected.is_empty():
		_refresh_object_panel()
	return error


## Drops every preview and shows the saved look.
func discard_changes() -> void:
	set_comparing(false)
	if places != null:
		places.discard_preview()
	for object: Variant in _touched_objects:
		if is_instance_valid(object):
			(object as CustomizableObject).discard_preview()
	_touched_objects = []
	for room_id: String in _finish_preview.keys():
		var saved: Dictionary = SaveManager.get_room_finish(room_id)
		VILLA_DECOR.apply_room(get_tree(), room_id, str(saved["wall"]), str(saved["floor"]))
	_finish_preview = {}
	_refresh_pending()
	if not selected.is_empty():
		_refresh_object_panel()


func _refresh_pending() -> void:
	var count: int = pending_count()
	_pending_label.text = "No changes yet" if count == 0 else "%d change%s not applied" % [count, "" if count == 1 else "s"]
	_apply_button.disabled = count == 0 or not lock.is_editing()
	_discard_button.disabled = count == 0
	_compare_button.disabled = count == 0 and not comparing


func _refresh_lock() -> void:
	if _lock_label == null:
		return
	var editing: bool = lock.is_editing()
	var text: String = ""
	match lock.state:
		"checking":
			text = "Checking whether the home is free to edit…"
		"editing":
			text = "You are editing. Changes show at once; Apply keeps them."
		"idle":
			text = ""
		_:
			text = lock.message
	_lock_label.text = text
	_lock_banner.visible = text != ""
	_lock_banner.add_theme_stylebox_override("panel", _box(Color(0.17, 0.22, 0.18) if editing or lock.state == "checking" else Color(0.32, 0.2, 0.14), 10, 10))
	_room_lock_chip.text = "Editing" if editing else ("Checking…" if lock.state == "checking" else "Browsing only")
	_room_lock_chip.add_theme_color_override("font_color", ACCENT if editing else WARNING)
	_room_lock_chip.tooltip_text = "" if editing else lock.commit_error()
	_refresh_pending()
	if not selected.is_empty():
		_refresh_object_panel()


# --- Building the interface ------------------------------------------------------

func _build_interface() -> void:
	# Rooms screen: opaque, like an application on the computer.
	_rooms_screen = Control.new()
	_rooms_screen.name = "RoomsScreen"
	_rooms_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_rooms_screen)
	var background: ColorRect = ColorRect.new()
	background.color = BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rooms_screen.add_child(background)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	_rooms_screen.add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	var titles: VBoxContainer = VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(titles)
	titles.add_child(_label("Home Studio", 30, TEXT))
	titles.add_child(_label("Choose a room to see it in 3D and change its furniture, colours, walls and floor.", 15, MUTED))
	var leave: Button = _button("Leave the computer", "LeaveButton")
	leave.pressed.connect(request_close)
	header.add_child(leave)
	_lock_banner = PanelContainer.new()
	_lock_banner.name = "LockBanner"
	column.add_child(_lock_banner)
	_lock_label = _label("", 14, TEXT)
	_lock_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lock_banner.add_child(_lock_label)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var center: CenterContainer = CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	_card_grid = GridContainer.new()
	_card_grid.name = "RoomCards"
	_card_grid.columns = 3
	_card_grid.add_theme_constant_override("h_separation", 18)
	_card_grid.add_theme_constant_override("v_separation", 18)
	center.add_child(_card_grid)

	# Room screen: the 3D room fills the window; bars float over it.
	_room_screen = Control.new()
	_room_screen.name = "RoomScreen"
	_room_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_room_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_room_screen)
	_view_input = Control.new()
	_view_input.name = "ViewInput"
	_view_input.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view_input.mouse_filter = Control.MOUSE_FILTER_STOP
	_view_input.gui_input.connect(_on_view_input)
	# Moving onto a panel (the piece's options) leaves the room: no glow stays.
	_view_input.mouse_exited.connect(clear_hover)
	_room_screen.add_child(_view_input)
	var top: PanelContainer = PanelContainer.new()
	top.name = "TopBar"
	top.add_theme_stylebox_override("panel", _box(PANEL, 0, 10))
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 60
	_room_screen.add_child(top)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	top.add_child(bar)
	var back: Button = _button("‹  All rooms", "BackButton")
	back.pressed.connect(_show_rooms_screen)
	bar.add_child(back)
	_zone_back_button = _button("‹  Whole garden", "ZoneBackButton")
	_zone_back_button.pressed.connect(show_whole_room)
	_zone_back_button.hide()
	bar.add_child(_zone_back_button)
	_room_title = _label("", 22, TEXT)
	# The title gives way (cut with "...") so Apply never leaves the bar.
	_room_title.clip_text = true
	_room_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_room_title.custom_minimum_size.x = 90
	_room_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_room_title.size_flags_stretch_ratio = 3.0
	bar.add_child(_room_title)
	_room_style_button = _button("Style the whole room", "RoomStyleButton")
	_room_style_button.pressed.connect(func() -> void:
		if not current_room.is_empty():
			_select({"type": "room", "id": str(current_room["id"]), "name": "Whole room"}))
	bar.add_child(_room_style_button)
	_room_lock_chip = _label("", 14, ACCENT)
	_room_lock_chip.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.add_child(_room_lock_chip)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	_pending_label = _label("", 14, MUTED)
	bar.add_child(_pending_label)
	_compare_button = _button("Hold to see before", "CompareButton")
	_compare_button.tooltip_text = "Shows the saved look while held, then your changes again."
	_compare_button.button_down.connect(set_comparing.bind(true))
	_compare_button.button_up.connect(set_comparing.bind(false))
	bar.add_child(_compare_button)
	_discard_button = _button("Discard", "DiscardButton")
	_discard_button.pressed.connect(discard_changes)
	bar.add_child(_discard_button)
	_apply_button = _button("Apply", "ApplyButton")
	_apply_button.add_theme_color_override("font_color", ACCENT)
	_apply_button.pressed.connect(apply_changes)
	bar.add_child(_apply_button)
	var hint: Label = _label("Left click: choose   ·   Right drag: turn   ·   Wheel: zoom   ·   Middle drag: move   ·   Esc: back", 13, TEXT)
	hint.name = "Controls"
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	hint.add_theme_constant_override("outline_size", 4)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = 18
	hint.offset_top = -34
	hint.offset_bottom = -12
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_screen.add_child(hint)
	_status_label = _label("", 14, ACCENT)
	_status_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_status_label.add_theme_constant_override("outline_size", 4)
	_status_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_status_label.offset_left = 18
	_status_label.offset_top = -62
	_status_label.offset_bottom = -38
	_status_label.offset_right = 760
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_screen.add_child(_status_label)
	_hover_tip = PanelContainer.new()
	_hover_tip.name = "HoverTip"
	_hover_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover_tip.add_theme_stylebox_override("panel", _box(Color(0.08, 0.1, 0.09, 0.92), 8, 8, ACCENT))
	_hover_label = _label("", 14, TEXT)
	_hover_tip.add_child(_hover_label)
	_hover_tip.hide()
	_room_screen.add_child(_hover_tip)

	_object_panel = PanelContainer.new()
	_object_panel.name = "ObjectPanel"
	_object_panel.add_theme_stylebox_override("panel", _box(PANEL, 12, 16))
	_object_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_object_panel.offset_left = -410
	_object_panel.offset_right = -12
	_object_panel.offset_top = 72
	_object_panel.offset_bottom = -12
	_object_panel.hide()
	_room_screen.add_child(_object_panel)
	var panel_column: VBoxContainer = VBoxContainer.new()
	panel_column.add_theme_constant_override("separation", 10)
	_object_panel.add_child(panel_column)
	var panel_header: HBoxContainer = HBoxContainer.new()
	panel_column.add_child(panel_header)
	var name_column: VBoxContainer = VBoxContainer.new()
	name_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_header.add_child(name_column)
	_object_title = _label("", 21, TEXT)
	name_column.add_child(_object_title)
	_object_subtitle = _label("", 13, MUTED)
	_object_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_column.add_child(_object_subtitle)
	var close_panel: Button = _button("×", "ClosePanel")
	close_panel.pressed.connect(_select.bind({}))
	panel_header.add_child(close_panel)
	_object_note = _label("", 13, WARNING)
	_object_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_column.add_child(_object_note)
	_tab_row = HBoxContainer.new()
	_tab_row.name = "Tabs"
	panel_column.add_child(_tab_row)
	var tab_scroll: ScrollContainer = ScrollContainer.new()
	tab_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel_column.add_child(tab_scroll)
	_tab_content = VBoxContainer.new()
	_tab_content.name = "TabContent"
	_tab_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_content.add_theme_constant_override("separation", 8)
	tab_scroll.add_child(_tab_content)
	_undo_piece_button = _button("Undo changes to this piece", "UndoPiece")
	_undo_piece_button.pressed.connect(undo_selected)
	panel_column.add_child(_undo_piece_button)

	_confirm = PanelContainer.new()
	_confirm.name = "ConfirmLeave"
	_confirm.add_theme_stylebox_override("panel", _box(PANEL, 14, 22, ACCENT))
	_confirm.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_confirm.hide()
	add_child(_confirm)
	var confirm_column: VBoxContainer = VBoxContainer.new()
	confirm_column.add_theme_constant_override("separation", 12)
	_confirm.add_child(confirm_column)
	confirm_column.add_child(_label("Some changes are not applied yet.", 18, TEXT))
	var confirm_row: HBoxContainer = HBoxContainer.new()
	confirm_row.add_theme_constant_override("separation", 10)
	confirm_column.add_child(confirm_row)
	var apply_leave: Button = _button("Apply and leave", "ApplyAndLeave")
	apply_leave.pressed.connect(func() -> void:
		if await apply_changes() == "":
			await _close_now())
	confirm_row.add_child(apply_leave)
	var discard_leave: Button = _button("Discard and leave", "DiscardAndLeave")
	discard_leave.pressed.connect(_close_now)
	confirm_row.add_child(discard_leave)
	var stay: Button = _button("Keep editing", "KeepEditing")
	stay.pressed.connect(_confirm.hide)
	confirm_row.add_child(stay)


func _label(text: String, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, node_name: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(0, 38)
	button.add_theme_stylebox_override("normal", _box(CARD, 8, 10))
	button.add_theme_stylebox_override("hover", _box(CARD_HOVER, 8, 10, ACCENT))
	button.add_theme_stylebox_override("pressed", _box(CARD_HOVER, 8, 10, ACCENT))
	button.add_theme_stylebox_override("disabled", _box(Color(0.12, 0.14, 0.13, 0.8), 8, 10))
	return button


func _box(color: Color, radius: int, padding: int, border: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(padding)
	if border.a > 0.0:
		style.border_color = border
		style.set_border_width_all(2)
	return style


func _swatch(title: String, icon: Texture2D, chosen: bool, action: Callable) -> Button:
	var button: Button = Button.new()
	button.name = "Swatch_" + title.validate_node_name()
	button.toggle_mode = true
	button.button_pressed = chosen
	button.icon = icon
	button.expand_icon = true
	button.custom_minimum_size = Vector2(46, 46)
	button.tooltip_text = title
	button.add_theme_stylebox_override("normal", _box(CARD, 8, 4))
	button.add_theme_stylebox_override("hover", _box(CARD_HOVER, 8, 4, ACCENT))
	button.add_theme_stylebox_override("pressed", _box(CARD_HOVER, 8, 4, ACCENT))
	button.disabled = not lock.is_editing()
	button.pressed.connect(func() -> void: action.call())
	return button


## A small piece of the finish itself (tools/thumbnails.tscn -- finishes), or
## its colours when there is no picture yet.
func _finish_icon(finish_id: String) -> Texture2D:
	var path: String = "res://assets/thumbnails/finishes/%s.png" % finish_id
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return _colour_icon(FINISH_LIBRARY.swatch_color(finish_id), FINISH_LIBRARY.swatch_accent(finish_id))


func _colour_icon(color: Color, accent: Color = Color(0, 0, 0, 0)) -> Texture2D:
	var key: String = "c_%s_%s" % [color.to_html(), accent.to_html()]
	if _icons.has(key):
		return _icons[key]
	var image: Image = Image.create(32, 32, false, Image.FORMAT_RGB8)
	image.fill(color)
	if accent.a > 0.0:
		image.fill_rect(Rect2i(0, 22, 32, 10), accent)
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_icons[key] = texture
	return texture


func _stripes() -> Texture2D:
	if _icons.has("_stripes"):
		return _icons["_stripes"]
	var image: Image = Image.create(32, 32, false, Image.FORMAT_RGB8)
	image.fill(Color(0.85, 0.8, 0.72))
	for x: int in range(0, 32, 8):
		image.fill_rect(Rect2i(x, 0, 4, 32), Color(0.7, 0.63, 0.53))
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_icons["_stripes"] = texture
	return texture


## What "Original" looks like on one surface: its own colour, a textured
## surface's average colour, or (for models coloured from a palette picture)
## the piece itself.
func _original_swatch_icon(place_id: String, object: CustomizableObject, slot_id: String) -> Texture2D:
	var material: BaseMaterial3D = object.original_material(slot_id) as BaseMaterial3D
	if material != null:
		if material.albedo_texture == null:
			return _colour_icon(material.albedo_color)
		if material.uv1_triplanar:
			return _colour_icon(material.albedo_color * _average_colour(material.albedo_texture))
	var shown: String = places.shown_choice(place_id) if places != null else ""
	return _thumbnail(shown) if shown != "" else _original_thumbnail(place_id)


func _average_colour(texture: Texture2D) -> Color:
	var key: String = "avg_%d" % texture.get_instance_id()
	if _icons.has(key):
		return _icons[key]
	var colour: Color = Color(0.8, 0.8, 0.8)
	var image: Image = texture.get_image()
	if image != null:
		if image.is_compressed():
			image.decompress()
		image.resize(1, 1, Image.INTERPOLATE_BILINEAR)
		colour = image.get_pixel(0, 0)
	_icons[key] = colour
	return colour


## The original piece at a place, as the house builds it.
func _original_thumbnail(place_id: String) -> Texture2D:
	return _thumbnail(ORIGINAL_PREFIX + place_id)


func _thumbnail(asset_id: String) -> Texture2D:
	if _icons.has("m_" + asset_id):
		return _icons["m_" + asset_id]
	if asset_id.begins_with(ORIGINAL_PREFIX):
		var original_path: String = ORIGINALS_DIR + asset_id.trim_prefix(ORIGINAL_PREFIX) + ".png"
		var original: Texture2D = load(original_path) as Texture2D if ResourceLoader.exists(original_path) else _stripes()
		_icons["m_" + asset_id] = original
		return original
	var texture: Texture2D = null
	var path: String = THUMBNAIL_DIR + asset_id + ".png"
	if asset_id != "" and ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	if texture == null:
		texture = _stripes() if asset_id == "" else _colour_icon(Color(0.32, 0.38, 0.34))
	_icons["m_" + asset_id] = texture
	return texture
