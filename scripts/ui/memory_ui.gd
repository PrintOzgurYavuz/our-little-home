extends CanvasLayer
class_name MemoryUI

signal closed

const PANEL_COLOR: Color = Color(0.12, 0.17, 0.15, 0.98)
const TEXT_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const MUTED_COLOR: Color = Color(0.76, 0.69, 0.53, 1.0)
const CARD_COLOR: Color = Color(0.96, 0.94, 0.89, 1.0)
const INK_COLOR: Color = Color(0.20, 0.17, 0.15, 1.0)
const VIEWER_IMAGE_MAX: Vector2 = Vector2(620, 440)
const VIEWER_REST_TILT: float = -2.2
const VIEWER_ROTATE_SPEED: float = 55.0
const GALLERY_COLUMNS: int = 4
const GALLERY_CARD: Vector2 = Vector2(205, 185)
const GALLERY_PICTURE_WIDTH: int = 360

var is_open: bool = false
var is_viewer_open: bool = false
var _selected_id: String = ""
var _selected_image_path: String = ""
var _pending_delete_id: String = ""
var _camera_import_open: bool = false
var _camera_import_carry: PhotoCarryController
var _camera_import_interactor: InteractionController
var _viewer_memory_id: String = ""
var _viewer_frame_id: String = ""
var _viewer_surface_id: String = ""
var _viewer_carry_controller: PhotoCarryController

var _backdrop: ColorRect
var _library_panel: PanelContainer
var _viewer_panel: PanelContainer
var _editor_panel: PanelContainer
var _memory_list: VBoxContainer
var _gallery: GridContainer
## "id|image_ref" -> small photo texture for the gallery.
var _gallery_cache: Dictionary = {}
var _status_label: Label
var _title_edit: LineEdit
var _description_edit: TextEdit
var _category_edit: LineEdit
var _frame_option: OptionButton
var _image_label: Label
var _viewer_image: TextureRect
var _viewer_title: Label
var _viewer_description: Label
var _viewer_empty: Label
var _viewer_status: Label
var _pickup_photo_button: Button
var _library_close_button: Button
var _file_dialog: FileDialog
var _viewer_card: PanelContainer
var _viewer_card_rotation: float = 0.0
var _viewer_tween: Tween
var _delete_dialog: ConfirmationDialog
var is_viewer_editing: bool = false
var _viewer_hints: HBoxContainer
var _edit_photo_button: Button
var _manage_button: Button
var _close_button: Button
var _return_button: Button
## True while a photo opened from the Memory Shelf gallery is shown: Esc and
## the Return button go back to the gallery instead of closing.
var _viewer_from_gallery: bool = false
var _viewer_edit_box: VBoxContainer
var _viewer_title_edit: LineEdit
var _viewer_description_edit: TextEdit


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	SaveManager.memories_changed.connect(_refresh_library)
	hide()


func _exit_tree() -> void:
	if SaveManager.memories_changed.is_connected(_refresh_library):
		SaveManager.memories_changed.disconnect(_refresh_library)


func open_memory_library() -> void:
	is_open = true
	is_viewer_open = false
	_viewer_from_gallery = false
	_set_viewer_editing(false)
	_backdrop.color = Color(0.02, 0.04, 0.03, 0.78)
	if is_instance_valid(_viewer_card):
		_viewer_card.rotation_degrees = 0.0
	_selected_id = ""
	_selected_image_path = ""
	_status_label.text = ""
	_show_screen(_library_panel)
	_refresh_library()
	_refresh_frame_options("")
	if is_instance_valid(_library_close_button) and _library_close_button.is_inside_tree():
		_library_close_button.grab_focus()


func open_photo_viewer(
	memory: MemoryRecord,
	frame_id: String = "",
	carry_controller: PhotoCarryController = null,
	surface_id: String = ""
) -> void:
	is_open = true
	is_viewer_open = true
	_viewer_memory_id = memory.id if memory != null else ""
	_viewer_frame_id = frame_id
	_viewer_surface_id = surface_id
	_viewer_carry_controller = carry_controller
	_viewer_from_gallery = false
	_set_viewer_return(false)
	_viewer_status.text = ""
	_set_viewer_editing(false)
	_edit_photo_button.visible = memory != null
	_pickup_photo_button.visible = (
		memory != null
		and (frame_id != "" or surface_id != "")
		and is_instance_valid(carry_controller)
		and not carry_controller.is_carrying()
	)
	_show_screen(_viewer_panel)
	_viewer_image.texture = null
	_viewer_title.text = "An empty frame"
	_viewer_description.text = "This frame is waiting for a memory."
	_viewer_empty.show()
	if memory != null:
		_viewer_title.text = memory.title
		_viewer_description.text = memory.description
		if memory.description.strip_edges() == "":
			_viewer_description.text = "A moment kept close to home."
		var texture: ImageTexture = SaveManager.load_memory_image(memory)
		if texture != null:
			_viewer_image.texture = texture
			_viewer_empty.hide()
		elif memory.image_ref != "":
			_viewer_description.text += "\n\nThe original photo is unavailable, but this memory is still saved."
	# Do not repeat the title as the description.
	_viewer_description.visible = _viewer_description.text.strip_edges() != _viewer_title.text.strip_edges()
	_fit_viewer_image()
	_play_viewer_intro()


func close_ui() -> void:
	if not is_open:
		return
	is_open = false
	is_viewer_open = false
	_set_viewer_editing(false)
	_backdrop.color = Color(0.02, 0.04, 0.03, 0.78)
	_viewer_memory_id = ""
	_viewer_frame_id = ""
	_viewer_surface_id = ""
	_viewer_carry_controller = null
	hide()
	closed.emit()


func _pick_up_viewed_photo() -> void:
	if (
		_viewer_memory_id == ""
		or (_viewer_frame_id == "" and _viewer_surface_id == "")
		or not is_instance_valid(_viewer_carry_controller)
	):
		_viewer_status.text = "This photo can no longer be picked up here."
		return
	if _viewer_carry_controller.is_carrying():
		_viewer_status.text = "Your hands are full. Place the photo you are carrying first."
		return
	var memory: MemoryRecord = SaveManager.get_memory(_viewer_memory_id)
	if memory == null:
		_viewer_status.text = "This frame has changed. Close the viewer and try again."
		return
	var previous_surface_placement: Dictionary = memory.placement.duplicate(true)
	if _viewer_surface_id != "":
		if memory.placement.get("surface_id", "") != _viewer_surface_id:
			_viewer_status.text = "This wall has changed. Close the viewer and try again."
			return
		var clear_result: Dictionary = SaveManager.clear_memory_surface_placement(memory.id)
		if clear_result.has("error"):
			_viewer_status.text = "Could not pick up photo: %s" % str(clear_result["error"])
			return
	else:
		if (
			memory.frame_id != _viewer_frame_id
			or SaveManager.get_memory_for_frame(_viewer_frame_id) != memory
		):
			_viewer_status.text = "This frame has changed. Close the viewer and try again."
			return
		var unassign_result: Dictionary = SaveManager.unassign_memory_from_frame(memory.id)
		if unassign_result.has("error"):
			_viewer_status.text = "Could not pick up photo: %s" % str(unassign_result["error"])
			return

	var carried_rotation: float = 0.0
	if _viewer_surface_id != "":
		var rotation_data: Array = previous_surface_placement.get(
			"rotation", [0.0, 0.0, 0.0]
		)
		carried_rotation = float(rotation_data[2])
	var carry_result: Dictionary = _viewer_carry_controller.start_carry(
		memory.id, carried_rotation
	)
	if carry_result.has("error"):
		var restore_result: Dictionary
		if _viewer_surface_id != "":
			restore_result = SaveManager.place_memory_on_surface(memory.id, previous_surface_placement)
		else:
			restore_result = SaveManager.assign_memory_to_frame(memory.id, _viewer_frame_id)
		if restore_result.has("error"):
			_viewer_status.text = (
				"Could not carry the photo (%s), and restoring its previous placement also failed (%s)."
				% [str(carry_result["error"]), str(restore_result["error"])]
			)
		else:
			_viewer_status.text = (
				"Could not carry the photo; its previous placement has been restored. %s"
				% str(carry_result["error"])
			)
		return
	close_ui()


func _build_interface() -> void:
	_backdrop = ColorRect.new()
	_backdrop.name = "Backdrop"
	_backdrop.color = Color(0.02, 0.04, 0.03, 0.78)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_backdrop)

	_library_panel = _make_panel("MemoryLibrary", Vector2(940, 560))
	var library_contents: VBoxContainer = _make_column(_library_panel, 16)
	_add_heading(library_contents, "The Memory Shelf", "Your photos. Click one to see it large.")
	var library_body: HBoxContainer = HBoxContainer.new()
	library_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	library_body.add_theme_constant_override("separation", 20)
	library_contents.add_child(library_body)

	# A gallery: every photo as a small picture with its title under it.
	var gallery_scroll: ScrollContainer = ScrollContainer.new()
	gallery_scroll.name = "GalleryScroll"
	gallery_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gallery_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gallery_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	library_body.add_child(gallery_scroll)
	_gallery = GridContainer.new()
	_gallery.name = "Gallery"
	_gallery.columns = GALLERY_COLUMNS
	_gallery.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gallery.add_theme_constant_override("h_separation", 14)
	_gallery.add_theme_constant_override("v_separation", 14)
	gallery_scroll.add_child(_gallery)

	# The old form stays built (the camera import reports through it) but is
	# not shown: titles and stories are edited on the large photo (T).
	var editor_side: VBoxContainer = VBoxContainer.new()
	editor_side.name = "HiddenEditor"
	editor_side.hide()
	_memory_list = VBoxContainer.new()
	editor_side.add_child(_memory_list)
	editor_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	editor_side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor_side.add_theme_constant_override("separation", 10)
	library_body.add_child(editor_side)
	_status_label = _make_label("", 15, MUTED_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	editor_side.add_child(_status_label)
	_add_form_field(editor_side, "Title")
	_title_edit = _make_line_edit("A name for this memory")
	editor_side.add_child(_title_edit)
	_add_form_field(editor_side, "Description")
	_description_edit = TextEdit.new()
	_description_edit.custom_minimum_size.y = 96
	_description_edit.placeholder_text = "Write a few words to keep with the photo..."
	_description_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	editor_side.add_child(_description_edit)
	_add_form_field(editor_side, "Category (optional)")
	_category_edit = _make_line_edit("For example, Family or Holidays")
	editor_side.add_child(_category_edit)
	_add_form_field(editor_side, "Display in frame")
	_frame_option = OptionButton.new()
	editor_side.add_child(_frame_option)
	_image_label = _make_label("No new image selected.", 14, MUTED_COLOR)
	_image_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	editor_side.add_child(_image_label)
	var form_buttons: HBoxContainer = HBoxContainer.new()
	form_buttons.add_theme_constant_override("separation", 8)
	editor_side.add_child(form_buttons)
	_add_button(form_buttons, "Choose photo…", _choose_image)
	_add_button(form_buttons, "Save memory", _save_editor)
	_add_button(form_buttons, "Delete…", _request_delete)
	_library_close_button = _add_button(library_contents, "Close", close_ui)

	_build_photo_inspector()

	_editor_panel = _make_panel("MemoryEditor", Vector2(500, 300))
	_file_dialog = FileDialog.new()
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.add_filter("*.png, *.jpg, *.jpeg, *.webp, *.bmp", "Image files")
	# Use the operating system's own picker (Explorer on Windows) when the
	# platform supports it; headless/test runs fall back to Godot's dialog.
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		_file_dialog.use_native_dialog = true
	var pictures_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if pictures_dir != "" and DirAccess.dir_exists_absolute(pictures_dir):
		_file_dialog.current_dir = pictures_dir
	_file_dialog.title = "Choose a photo"
	_file_dialog.file_selected.connect(_on_image_selected)
	_file_dialog.canceled.connect(_on_file_dialog_canceled)
	add_child(_file_dialog)

	_delete_dialog = ConfirmationDialog.new()
	_delete_dialog.title = "Delete this memory?"
	_delete_dialog.dialog_text = "This removes the memory and its copied photo from this device."
	_delete_dialog.confirmed.connect(_confirm_delete)
	add_child(_delete_dialog)

	for screen: Control in [_library_panel, _viewer_panel, _editor_panel]:
		screen.hide()
	_backdrop.hide()


## Full-screen "inspect" view: a dimmed room, the photo as a physical
## polaroid card in the middle, the story under it and key hints in a corner.
func _build_photo_inspector() -> void:
	_viewer_panel = PanelContainer.new()
	_viewer_panel.name = "Viewer"
	_viewer_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_viewer_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_viewer_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_viewer_panel)
	var layer: Control = Control.new()
	layer.name = "ViewerContents"
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewer_panel.add_child(layer)

	var center: VBoxContainer = VBoxContainer.new()
	center.name = "InspectColumn"
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -70
	center.add_theme_constant_override("separation", 26)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(center)

	var card_holder: CenterContainer = CenterContainer.new()
	card_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(card_holder)
	_viewer_card = PanelContainer.new()
	_viewer_card.name = "PolaroidCard"
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = CARD_COLOR
	card_style.content_margin_left = 22
	card_style.content_margin_right = 22
	card_style.content_margin_top = 22
	card_style.content_margin_bottom = 16
	card_style.set_corner_radius_all(3)
	card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	card_style.shadow_size = 28
	card_style.shadow_offset = Vector2(6, 12)
	_viewer_card.add_theme_stylebox_override("panel", card_style)
	card_holder.add_child(_viewer_card)
	var card_column: VBoxContainer = VBoxContainer.new()
	card_column.add_theme_constant_override("separation", 14)
	_viewer_card.add_child(card_column)
	_viewer_image = TextureRect.new()
	_viewer_image.name = "Photo"
	_viewer_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_viewer_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_viewer_image.custom_minimum_size = Vector2(480, 360)
	card_column.add_child(_viewer_image)
	_viewer_empty = _make_label("No photo has been placed in this frame yet.", 16, INK_COLOR.lightened(0.3))
	_viewer_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_column.add_child(_viewer_empty)
	# The title is "written" on the wide bottom margin of the polaroid.
	_viewer_title = _make_label("A memory", 26, INK_COLOR)
	_viewer_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_viewer_title.custom_minimum_size.y = 46
	card_column.add_child(_viewer_title)

	_viewer_description = _make_label("", 18, TEXT_COLOR)
	_viewer_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_viewer_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_viewer_description.custom_minimum_size.x = 640
	_viewer_description.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_viewer_description.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_viewer_description.add_theme_constant_override("shadow_offset_y", 2)
	center.add_child(_viewer_description)
	_build_viewer_edit_box(center)
	_viewer_status = _make_label("", 15, MUTED_COLOR)
	_viewer_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_viewer_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_viewer_status.custom_minimum_size.x = 640
	_viewer_status.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(_viewer_status)

	var hints: HBoxContainer = HBoxContainer.new()
	hints.name = "ViewerButtons"
	_viewer_hints = hints
	hints.add_theme_constant_override("separation", 18)
	hints.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hints.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hints.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hints.offset_right = -36
	hints.offset_bottom = -28
	layer.add_child(hints)
	_add_key_hint(hints, "Q / R", "Rotate", Callable())
	_pickup_photo_button = _add_key_hint(hints, "F", "Pick up", _pick_up_viewed_photo)
	_pickup_photo_button.hide()
	_edit_photo_button = _add_key_hint(hints, "T", "Edit", _start_viewer_edit)
	_edit_photo_button.name = "EditPhotoButton"
	_edit_photo_button.hide()
	_manage_button = _add_key_hint(hints, "M", "Memories", open_memory_library)
	_manage_button.name = "ManageButton"
	_return_button = _add_key_hint(hints, "Esc", "Return to Memory Shelf", go_back)
	_return_button.name = "ReturnToShelfButton"
	_return_button.hide()
	_close_button = _add_key_hint(hints, "E", "Close", close_ui)


## Shows "Return to Memory Shelf" in place of Memories / Close when the photo
## was opened from the gallery.
func _set_viewer_return(from_gallery: bool) -> void:
	if not is_instance_valid(_return_button):
		return
	_return_button.visible = from_gallery
	_manage_button.visible = not from_gallery
	_close_button.visible = not from_gallery


func is_gallery_photo() -> bool:
	return _viewer_from_gallery


## Esc: leave the current step. A photo opened from the gallery goes back to
## the gallery; anything else closes.
func go_back() -> void:
	if is_viewer_editing:
		_set_viewer_editing(false)
	elif is_viewer_open and _viewer_from_gallery:
		open_memory_library()
	else:
		close_ui()


func _add_key_hint(parent: HBoxContainer, key_text: String, action_text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.text = "%s   %s" % [key_text, action_text]
	button.add_theme_color_override("font_color", TEXT_COLOR.darkened(0.1))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", TEXT_COLOR.darkened(0.1))
	button.add_theme_font_size_override("font_size", 17)
	var key_style: StyleBoxFlat = StyleBoxFlat.new()
	key_style.bg_color = Color(1, 1, 1, 0.0)
	key_style.border_color = Color(TEXT_COLOR, 0.35)
	key_style.set_border_width_all(1)
	key_style.set_corner_radius_all(14)
	key_style.content_margin_left = 14
	key_style.content_margin_right = 14
	key_style.content_margin_top = 5
	key_style.content_margin_bottom = 5
	button.add_theme_stylebox_override("normal", key_style)
	button.add_theme_stylebox_override("disabled", key_style)
	var hover_style: StyleBoxFlat = key_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(1, 1, 1, 0.08)
	hover_style.border_color = Color(TEXT_COLOR, 0.7)
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_stylebox_override("pressed", hover_style)
	if action.is_valid():
		button.pressed.connect(action)
	else:
		button.disabled = true
	parent.add_child(button)
	return button


## Inline editor under the polaroid: change the title and story of the
## photo being viewed without leaving the wall.
func _build_viewer_edit_box(parent: VBoxContainer) -> void:
	_viewer_edit_box = VBoxContainer.new()
	_viewer_edit_box.name = "EditBox"
	_viewer_edit_box.custom_minimum_size.x = 640
	_viewer_edit_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_viewer_edit_box.add_theme_constant_override("separation", 8)
	_viewer_edit_box.hide()
	parent.add_child(_viewer_edit_box)
	_viewer_title_edit = _make_line_edit("Title")
	_viewer_title_edit.name = "TitleEdit"
	_viewer_title_edit.max_length = 80
	_viewer_title_edit.text_submitted.connect(func(_text: String) -> void: _save_viewer_edit())
	_viewer_edit_box.add_child(_viewer_title_edit)
	_viewer_description_edit = TextEdit.new()
	_viewer_description_edit.name = "DescriptionEdit"
	_viewer_description_edit.placeholder_text = "What do you remember about this moment?"
	_viewer_description_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_viewer_description_edit.custom_minimum_size = Vector2(640, 110)
	_viewer_edit_box.add_child(_viewer_description_edit)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	_viewer_edit_box.add_child(row)
	var cancel: Button = _add_button(row, "Cancel", func() -> void: _set_viewer_editing(false))
	cancel.name = "CancelEditButton"
	var save: Button = _add_button(row, "Save", _save_viewer_edit)
	save.name = "SaveEditButton"


func _start_viewer_edit() -> void:
	var memory: MemoryRecord = SaveManager.get_memory(_viewer_memory_id)
	if memory == null:
		return
	_viewer_title_edit.text = memory.title
	_viewer_description_edit.text = memory.description
	_set_viewer_editing(true)
	_viewer_title_edit.grab_focus()
	_viewer_title_edit.caret_column = _viewer_title_edit.text.length()


func _set_viewer_editing(editing: bool) -> void:
	is_viewer_editing = editing
	if _viewer_edit_box == null:
		return
	_viewer_edit_box.visible = editing
	_viewer_title.visible = not editing
	# The key hints sit where Cancel/Save appear, and their keys type letters
	# while editing, so they step aside until the edit is done.
	if is_instance_valid(_viewer_hints):
		_viewer_hints.visible = not editing
	if editing:
		_viewer_description.visible = false
	elif _viewer_description.text.strip_edges() != "":
		_viewer_description.visible = _viewer_description.text.strip_edges() != _viewer_title.text.strip_edges()
	if not editing and is_instance_valid(_viewer_title_edit):
		_viewer_title_edit.release_focus()
		_viewer_description_edit.release_focus()


func _save_viewer_edit() -> void:
	var memory: MemoryRecord = SaveManager.get_memory(_viewer_memory_id)
	if memory == null:
		_viewer_status.text = "This memory is no longer available."
		_set_viewer_editing(false)
		return
	var result: Dictionary = SaveManager.update_memory(
		memory.id,
		_viewer_title_edit.text,
		_viewer_description_edit.text,
		memory.category,
		memory.display_order,
		memory.frame_id,
		""
	)
	if result.has("error"):
		_viewer_status.text = str(result["error"])
		return
	var saved: MemoryRecord = SaveManager.get_memory(memory.id)
	_viewer_title.text = saved.title
	_viewer_description.text = saved.description if saved.description.strip_edges() != "" else "A moment kept close to home."
	_viewer_status.text = "Saved."
	_set_viewer_editing(false)


## Sizes the photo to its real aspect ratio within VIEWER_IMAGE_MAX.
func _fit_viewer_image() -> void:
	var size: Vector2 = Vector2(480, 360)
	if _viewer_image.texture != null:
		var texture_size: Vector2 = _viewer_image.texture.get_size()
		if texture_size.x > 0.0 and texture_size.y > 0.0:
			var fit: float = minf(VIEWER_IMAGE_MAX.x / texture_size.x, VIEWER_IMAGE_MAX.y / texture_size.y)
			size = texture_size * fit
	_viewer_image.custom_minimum_size = size
	_viewer_title.custom_minimum_size.x = size.x


func _play_viewer_intro() -> void:
	_backdrop.color = Color(0.0, 0.0, 0.0, 0.93)
	_viewer_card_rotation = VIEWER_REST_TILT
	if _viewer_tween != null and _viewer_tween.is_valid():
		_viewer_tween.kill()
	# Wait one frame so the card has its final size before setting the pivot.
	await get_tree().process_frame
	if not is_viewer_open or not is_instance_valid(_viewer_card):
		return
	_viewer_card.pivot_offset = _viewer_card.size / 2.0
	_viewer_card.rotation_degrees = VIEWER_REST_TILT - 5.0
	_viewer_card.scale = Vector2(0.9, 0.9)
	_viewer_card.modulate.a = 0.0
	_viewer_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_viewer_tween.tween_property(_viewer_card, "rotation_degrees", VIEWER_REST_TILT, 0.35)
	_viewer_tween.tween_property(_viewer_card, "scale", Vector2.ONE, 0.35)
	_viewer_tween.tween_property(_viewer_card, "modulate:a", 1.0, 0.25)


func _process(delta: float) -> void:
	if not is_viewer_open or not is_instance_valid(_viewer_card):
		return
	if _viewer_tween != null and _viewer_tween.is_running():
		return
	var direction: float = 0.0
	if Input.is_physical_key_pressed(KEY_R):
		direction += 1.0
	if Input.is_physical_key_pressed(KEY_Q):
		direction -= 1.0
	if direction != 0.0 and not is_viewer_editing:
		_viewer_card_rotation = clampf(_viewer_card_rotation + direction * VIEWER_ROTATE_SPEED * delta, -40.0, 40.0)
		_viewer_card.pivot_offset = _viewer_card.size / 2.0
		_viewer_card.rotation_degrees = _viewer_card_rotation


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_viewer_open or not event is InputEventKey:
		return
	var key: InputEventKey = event as InputEventKey
	if not key.pressed or key.echo:
		return
	if is_viewer_editing:
		if key.physical_keycode == KEY_ESCAPE:
			_set_viewer_editing(false)
			get_viewport().set_input_as_handled()
		return
	match key.physical_keycode:
		KEY_T:
			if _edit_photo_button.visible:
				_start_viewer_edit()
				get_viewport().set_input_as_handled()
		KEY_F:
			if _pickup_photo_button.visible:
				_pick_up_viewed_photo()
				get_viewport().set_input_as_handled()
		KEY_M:
			open_memory_library()
			get_viewport().set_input_as_handled()


func _make_panel(panel_name: String, minimum_size: Vector2) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	panel.custom_minimum_size = minimum_size
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -minimum_size.x / 2.0
	panel.offset_top = -minimum_size.y / 2.0
	panel.offset_right = minimum_size.x / 2.0
	panel.offset_bottom = minimum_size.y / 2.0
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)
	return panel


func _make_column(parent: Control, separation: int) -> VBoxContainer:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	parent.add_child(column)
	return column


func _add_heading(parent: VBoxContainer, title: String, subtitle: String) -> void:
	var heading: Label = _make_label(title, 28, TEXT_COLOR)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(heading)
	var subheading: Label = _make_label(subtitle, 14, MUTED_COLOR)
	subheading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(subheading)


func _add_form_field(parent: VBoxContainer, label_text: String) -> void:
	parent.add_child(_make_label(label_text, 14, MUTED_COLOR))


func _make_line_edit(placeholder: String) -> LineEdit:
	var line_edit: LineEdit = LineEdit.new()
	line_edit.placeholder_text = placeholder
	line_edit.custom_minimum_size.y = 38
	return line_edit


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _add_button(parent: Control, label: String, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.custom_minimum_size.y = 40
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _panel_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.border_color = Color(0.67, 0.61, 0.48, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(24)
	return style


func _show_screen(screen: Control) -> void:
	show()
	_backdrop.show()
	_library_panel.hide()
	_viewer_panel.hide()
	_editor_panel.hide()
	_backdrop.color = Color(0.0, 0.0, 0.0, 0.93) if screen == _viewer_panel else Color(0.02, 0.04, 0.03, 0.78)
	screen.show()


func _refresh_library() -> void:
	_refresh_gallery()
	if _memory_list == null:
		return
	for child: Node in _memory_list.get_children():
		child.queue_free()
	var memories: Array[MemoryRecord] = SaveManager.get_all_memories()
	if memories.is_empty():
		var empty: Label = _make_label("No memories yet.\nAdd a photo or story to begin.", 16, MUTED_COLOR)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_memory_list.add_child(empty)
	else:
		for memory: MemoryRecord in memories:
			var row: HBoxContainer = HBoxContainer.new()
			_memory_list.add_child(row)
			var select: Button = Button.new()
			select.text = memory.title
			select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			select.alignment = HORIZONTAL_ALIGNMENT_LEFT
			select.pressed.connect(_edit_memory.bind(memory.id))
			row.add_child(select)
			var placement_label: String = "In frame" if memory.frame_id != "" else (
				"On wall" if not memory.placement.is_empty() else "Unplaced"
			)
			row.add_child(_make_label(placement_label, 12, MUTED_COLOR))
	_refresh_frame_options(_current_frame_id())


func _refresh_gallery() -> void:
	if _gallery == null:
		return
	for child: Node in _gallery.get_children():
		_gallery.remove_child(child)
		child.queue_free()
	var memories: Array[MemoryRecord] = SaveManager.get_all_memories()
	if memories.is_empty():
		var empty: Label = _make_label("No photos yet.
Use a photo camera in the house to add one.", 16, MUTED_COLOR)
		empty.name = "GalleryEmpty"
		_gallery.add_child(empty)
		return
	for memory: MemoryRecord in memories:
		var card: Button = Button.new()
		card.name = "Photo_%s" % memory.id.validate_node_name()
		card.custom_minimum_size = GALLERY_CARD
		card.text = memory.title
		card.clip_text = true
		card.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		card.icon = _gallery_picture(memory)
		card.expand_icon = true
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.tooltip_text = memory.title
		card.pressed.connect(_open_from_gallery.bind(memory.id))
		_gallery.add_child(card)


## A small copy of a memory's photo for the gallery (cached by id).
func _gallery_picture(memory: MemoryRecord) -> Texture2D:
	var key: String = "%s|%s" % [memory.id, memory.image_ref]
	if _gallery_cache.has(key):
		return _gallery_cache[key]
	var texture: ImageTexture = SaveManager.load_memory_image(memory)
	if texture == null:
		return null
	var image: Image = texture.get_image()
	if image != null and image.get_width() > GALLERY_PICTURE_WIDTH:
		image.resize(GALLERY_PICTURE_WIDTH, maxi(1, roundi(float(image.get_height()) * GALLERY_PICTURE_WIDTH / float(image.get_width()))), Image.INTERPOLATE_BILINEAR)
		texture = ImageTexture.create_from_image(image)
	_gallery_cache[key] = texture
	return texture


func _open_from_gallery(memory_id: String) -> void:
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	if memory != null:
		open_photo_viewer(memory)
		_viewer_from_gallery = true
		_set_viewer_return(true)


func _refresh_frame_options(selected_frame_id: String) -> void:
	if _frame_option == null:
		return
	_frame_option.clear()
	_frame_option.add_item("Keep on the memory shelf")
	_frame_option.set_item_metadata(0, "")
	var frames: Array[PhotoFrame] = _find_photo_frames()
	for frame: PhotoFrame in frames:
		var occupied: MemoryRecord = SaveManager.get_memory_for_frame(frame.frame_id)
		if occupied != null and occupied.id != _selected_id:
			continue
		_frame_option.add_item(frame.display_name)
		_frame_option.set_item_metadata(_frame_option.item_count - 1, frame.frame_id)
	for index: int in range(_frame_option.item_count):
		if str(_frame_option.get_item_metadata(index)) == selected_frame_id:
			_frame_option.select(index)
			return
	_frame_option.select(0)


func _find_photo_frames() -> Array[PhotoFrame]:
	var result: Array[PhotoFrame] = []
	for node: Node in get_tree().get_nodes_in_group("photo_frames"):
		if node is PhotoFrame:
			result.append(node as PhotoFrame)
	return result


func _current_frame_id() -> String:
	if _frame_option == null or _frame_option.item_count == 0:
		return ""
	return str(_frame_option.get_item_metadata(_frame_option.selected))


func _new_memory() -> void:
	_selected_id = ""
	_selected_image_path = ""
	_title_edit.text = ""
	_description_edit.text = ""
	_category_edit.text = ""
	_image_label.text = "No new image selected."
	_status_label.text = ""
	_refresh_frame_options("")


func _edit_memory(memory_id: String) -> void:
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	if memory == null:
		_status_label.text = "That memory is no longer available."
		return
	_selected_id = memory.id
	_selected_image_path = ""
	_title_edit.text = memory.title
	_description_edit.text = memory.description
	_category_edit.text = memory.category
	_image_label.text = "Keeping the current photo unless you choose another."
	_status_label.text = "Editing “%s”" % memory.title
	_refresh_frame_options(memory.frame_id)


func _choose_image() -> void:
	_file_dialog.popup_centered_ratio(0.75)


func open_camera_import(
	carry_controller: PhotoCarryController,
	interactor: InteractionController
) -> Dictionary:
	if _camera_import_open or _file_dialog.visible:
		return {"ok": false, "error": "The photo picker is already open."}
	if not is_instance_valid(carry_controller):
		return {"ok": false, "error": "The player's photo carry system is unavailable."}
	if carry_controller.is_carrying():
		return {"ok": false, "error": "You are already carrying a photo."}
	_camera_import_carry = carry_controller
	_camera_import_interactor = interactor
	_camera_import_open = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_file_dialog.popup_centered_ratio(0.75)
	return {"ok": true}


func is_camera_import_open() -> bool:
	return _camera_import_open


func cancel_camera_import() -> void:
	if not _camera_import_open:
		return
	if _file_dialog.visible:
		_file_dialog.hide()
	_finish_camera_import()


func _on_file_dialog_canceled() -> void:
	if _camera_import_open:
		_finish_camera_import()


func _finish_camera_import(restore_mouse_capture: bool = true) -> void:
	_camera_import_open = false
	_camera_import_carry = null
	_camera_import_interactor = null
	if restore_mouse_capture and not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_image_selected(path: String) -> void:
	var validation: String = SaveManager.validate_memory_image(path)
	if validation != "":
		if _camera_import_open:
			_report_camera_import_error(validation)
			_finish_camera_import(false)
			return
		_status_label.text = validation
		return
	if _camera_import_open:
		_import_camera_photo(path)
		return
	_selected_image_path = path
	_image_label.text = "Ready to copy: %s" % path.get_file()
	_status_label.text = ""


func _import_camera_photo(path: String) -> void:
	if not is_instance_valid(_camera_import_carry) or _camera_import_carry.is_carrying():
		_report_camera_import_error("You are already carrying a photo or the carry system is unavailable.")
		_finish_camera_import(false)
		return
	var result: Dictionary = SaveManager.create_memory(
		path.get_file().get_basename(),
		"",
		"",
		SaveManager.get_all_memories().size(),
		"",
		path
	)
	if result.has("error"):
		_report_camera_import_error(str(result["error"]))
		_finish_camera_import(false)
		return
	var record: MemoryRecord = result["record"] as MemoryRecord
	var carry_result: Dictionary = _camera_import_carry.start_carry(record.id)
	if carry_result.has("error"):
		_report_camera_import_error(
			"The photo was saved to your Memory Shelf, but could not be picked up: %s"
			% str(carry_result["error"])
		)
		_finish_camera_import(false)
		return
	_finish_camera_import()


func _report_camera_import_error(message: String) -> void:
	if is_instance_valid(_camera_import_interactor):
		_camera_import_interactor.show_info_panel("Photo import", message)


func _save_editor() -> void:
	var frame_id: String = _current_frame_id()
	var result: Dictionary
	if _selected_id == "":
		result = SaveManager.create_memory(
			_title_edit.text,
			_description_edit.text,
			_category_edit.text,
			SaveManager.get_all_memories().size(),
			frame_id,
			_selected_image_path
		)
	else:
		var existing: MemoryRecord = SaveManager.get_memory(_selected_id)
		if existing == null:
			_status_label.text = "That memory no longer exists. Start a new memory instead."
			_selected_id = ""
			return
		result = SaveManager.update_memory(
			_selected_id,
			_title_edit.text,
			_description_edit.text,
			_category_edit.text,
			existing.display_order,
			frame_id,
			_selected_image_path
		)
	if result.has("error"):
		_status_label.text = str(result["error"])
		return
	_selected_id = ""
	_selected_image_path = ""
	_status_label.text = "Memory saved on this device."
	_image_label.text = "No new image selected."
	_refresh_library()


func _request_delete() -> void:
	if _selected_id == "":
		_status_label.text = "Choose a saved memory first."
		return
	_pending_delete_id = _selected_id
	_delete_dialog.popup_centered()


func _confirm_delete() -> void:
	var result: Dictionary = SaveManager.delete_memory(_pending_delete_id)
	_pending_delete_id = ""
	if result.has("error"):
		_status_label.text = str(result["error"])
		return
	_new_memory()
	_status_label.text = "Memory deleted."
	_refresh_library()
