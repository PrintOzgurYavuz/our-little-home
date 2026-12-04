extends Node3D
class_name PhotoCarryController

const POLAROID_SCENE: PackedScene = preload("res://scenes/player/polaroid_photo.tscn")

@export_range(30.0, 360.0, 5.0) var rotation_speed_degrees: float = 120.0

var carried_memory_id: String = ""
## A letter taken off a wall, a board or out of the desk drawer to hang up.
var carried_letter_id: String = ""
var _letter_in_hand: PinnedLetter
var _letter_preview: PinnedLetter
var _polaroid: PolaroidPhoto
var _placement_preview: PolaroidPhoto
var _placement_rotation: float = 0.0
var _target_placement_rotation: float = 0.0


func _ready() -> void:
	_polaroid = POLAROID_SCENE.instantiate() as PolaroidPhoto
	add_child(_polaroid)
	_polaroid.position = Vector3(0.32, -0.28, -0.82)
	_polaroid.rotation_degrees = Vector3(-8.0, -12.0, 7.0)
	_polaroid.scale = Vector3.ONE * 0.72
	_polaroid.hide()
	_placement_preview = POLAROID_SCENE.instantiate() as PolaroidPhoto
	add_child(_placement_preview)
	_placement_preview.top_level = true
	_placement_preview.hide()


func _process(delta: float) -> void:
	if (
		not is_carrying()
		or AppManager.is_paused
		or UIManager.is_camera_import_open()
		or UIManager.is_memory_ui_open()
		or UIManager.is_letter_ui_open()
		or UIManager.is_birthday_ending_open()
		or UIManager.is_settings_open()
		or UIManager.is_account_panel_open()
	):
		return
	var rotation_direction: float = 0.0
	if Input.is_action_pressed("photo_rotate_clockwise"):
		rotation_direction += 1.0
	if Input.is_action_pressed("photo_rotate_counterclockwise"):
		rotation_direction -= 1.0
	if not is_zero_approx(rotation_direction):
		_target_placement_rotation += deg_to_rad(rotation_speed_degrees) * rotation_direction * delta
	_placement_rotation = move_toward(
		_placement_rotation,
		_target_placement_rotation,
		deg_to_rad(rotation_speed_degrees) * delta
	)


func start_carry(memory_id: String, initial_rotation: float = 0.0) -> Dictionary:
	if is_carrying():
		return {"error": "You are already carrying something."}
	if not is_instance_valid(_polaroid):
		return {"error": "The carried photo visual is unavailable."}
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	if memory == null:
		return {"error": "That memory no longer exists."}
	var texture: ImageTexture = SaveManager.load_memory_image(memory)
	_polaroid.show_memory(memory.title, texture)
	carried_memory_id = memory.id
	_placement_rotation = wrapf(initial_rotation, -PI, PI)
	_target_placement_rotation = _placement_rotation
	_placement_preview.show_memory(memory.title, texture)
	_placement_preview.hide()
	return {"ok": true, "memory_id": carried_memory_id}


## Carries a letter so it can be hung on a wall (taped) or a corkboard (pinned).
func start_letter_carry(letter_id: String, initial_rotation: float = 0.0) -> Dictionary:
	if is_carrying():
		return {"error": "Your hands are full. Place what you are carrying first."}
	var letter: LetterRecord = SaveManager.get_letter(letter_id)
	if letter == null:
		return {"error": "That letter no longer exists."}
	carried_letter_id = letter.id
	_placement_rotation = wrapf(initial_rotation, -PI, PI)
	_target_placement_rotation = _placement_rotation
	_letter_in_hand = _make_letter_visual(letter, "LetterInHand")
	add_child(_letter_in_hand)
	_letter_in_hand.position = Vector3(0.3, -0.26, -0.7)
	_letter_in_hand.rotation_degrees = Vector3(-14.0, -12.0, 6.0)
	_letter_preview = _make_letter_visual(letter, "LetterPreview")
	add_child(_letter_preview)
	_letter_preview.top_level = true
	_letter_preview.hide()
	return {"ok": true, "letter_id": carried_letter_id}


func _make_letter_visual(letter: LetterRecord, node_name: String) -> PinnedLetter:
	var visual: PinnedLetter = PinnedLetter.new()
	visual.name = node_name
	visual.setup(letter, letter.open_when_text.strip_edges(), PhotoPlacementSurface.LETTER_CARD_SIZE, "tape")
	# Only a picture: it must not catch the interaction ray or block placement.
	visual.collision_layer = 0
	visual.can_interact = false
	visual.remove_from_group("pinned_letters")
	return visual


func _set_letter_preview_look(valid: bool) -> void:
	if not is_instance_valid(_letter_preview):
		return
	var faded: float = 0.35 if valid else 0.75
	for node: Node in _letter_preview.find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).transparency = faded


func get_carried_id() -> String:
	return carried_letter_id if carried_letter_id != "" else carried_memory_id


func is_carrying_letter() -> bool:
	return carried_letter_id != ""


func clear_carry() -> void:
	carried_memory_id = ""
	carried_letter_id = ""
	for visual: PinnedLetter in [_letter_in_hand, _letter_preview]:
		if is_instance_valid(visual):
			visual.queue_free()
	_letter_in_hand = null
	_letter_preview = null
	_placement_rotation = 0.0
	_target_placement_rotation = 0.0
	if is_instance_valid(_polaroid):
		_polaroid.clear_memory()
	clear_placement_preview()


func update_placement_preview(surface: PhotoPlacementSurface, hit_position: Vector3) -> String:
	if not is_carrying() or not is_instance_valid(surface) or not is_instance_valid(_placement_preview):
		clear_placement_preview()
		return ""
	if is_carrying_letter():
		var letter_placement: Dictionary = surface.placement_from_world_position(
			hit_position, _placement_rotation, carried_letter_id
		)
		var letter_error: String = surface.get_preview_error()
		if is_instance_valid(_letter_preview):
			_letter_preview.global_transform = surface.global_transform * surface.photo_local_transform(
				letter_placement["position"], letter_placement["rotation"], letter_placement["scale"]
			)
			_set_letter_preview_look(letter_error == "")
			_letter_preview.show()
		return letter_error
	var memory: MemoryRecord = SaveManager.get_memory(carried_memory_id)
	if memory == null:
		clear_placement_preview()
		return ""
	var placement: Dictionary = surface.placement_from_world_position(
		hit_position, _placement_rotation, carried_memory_id
	)
	var placement_error: String = surface.get_preview_error()
	var photo_transform: Transform3D = surface.photo_local_transform(
		placement["position"], placement["rotation"], placement["scale"]
	)
	_placement_preview.global_transform = surface.global_transform * photo_transform
	_placement_preview.set_preview_mode(true, placement_error == "")
	_placement_preview.show()
	return placement_error


func clear_placement_preview() -> void:
	if is_instance_valid(_letter_preview):
		_letter_preview.hide()
	if is_instance_valid(_placement_preview):
		_placement_preview.hide()
		_placement_preview.set_preview_mode(false, true)


func is_carrying() -> bool:
	return carried_memory_id != "" or carried_letter_id != ""


func get_placement_rotation() -> float:
	return wrapf(_placement_rotation, -PI, PI)


func has_loaded_texture() -> bool:
	return is_instance_valid(_polaroid) and _polaroid.has_loaded_texture()


func is_placeholder_visible() -> bool:
	return is_instance_valid(_polaroid) and _polaroid.is_placeholder_visible()
