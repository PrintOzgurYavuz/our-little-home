extends Interactable
class_name PhotoPlacementSurface

const EDGE_CLEARANCE: float = 0.035
const PLACEMENT_COLLISION_MASK: int = 5
const FRAME_SAME_FACE_DEPTH: float = 0.12
## The pin must stay at least this far inside the cork (the owner's rule:
## the pin goes into the cork, the photo itself may hang over the edge).
const BOARD_PIN_MARGIN: float = 0.02
## Where the pin sits, measured down from the top edge of a photo.
const PHOTO_PIN_FROM_TOP: float = 0.028
## A photo that hangs over the frame lies just in front of it, so the frame
## never covers it (frame front is 0.032 in the board's local Z).
const BOARD_OVERHANG_Z: float = 0.036
const BOARD_OUTSIDE_GAP: float = 0.01
## Local Z of a photo lying flat on the wall.
const WALL_PHOTO_Z: float = 0.013
## Photos further out than this are pinned onto a corkboard.
const PINNED_PHOTO_MIN_Z: float = 0.02
## A folded letter hung on a wall (taped) or a corkboard (pinned).
const LETTER_CARD_SIZE: Vector2 = Vector2(0.24, 0.175)
## A letter is a thin sheet whose origin is its back, so it sits closer.
const WALL_LETTER_Z: float = 0.006
const LETTER_ID_PREFIX: String = "letter_"

@export var surface_id: String = ""
@export var usable_size: Vector2 = Vector2(1.0, 3.0)

var _placed_photos: Dictionary = {}
var _placed_letters: Dictionary = {}
var _photo_size_cache: Dictionary = {}


func _ready() -> void:
	add_to_group("photo_placement_surfaces")
	display_name = "Wall"
	interaction_prompt = "Place photo"
	collision_layer = 0
	collision_mask = 0
	SaveManager.memories_changed.connect(_sync_placed_photos)
	SaveManager.letters_changed.connect(_sync_placed_letters)
	_sync_placed_photos()
	_sync_placed_letters()


func _exit_tree() -> void:
	if SaveManager.memories_changed.is_connected(_sync_placed_photos):
		SaveManager.memories_changed.disconnect(_sync_placed_photos)
	if SaveManager.letters_changed.is_connected(_sync_placed_letters):
		SaveManager.letters_changed.disconnect(_sync_placed_letters)


## A fridge door: things are held by magnets instead of tape or pins.
func is_magnetic() -> bool:
	return bool(get_meta("magnet", false))


static func is_letter_id(item_id: String) -> bool:
	return item_id.begins_with(LETTER_ID_PREFIX)


func get_prompt_text() -> String:
	var player: PlayerController = _find_player(get_tree().get_first_node_in_group("player"))
	if player == null or not player.photo_carry_controller.is_carrying():
		return ""
	if _preview_error != "":
		return "Cannot place here"
	return "Hang letter" if player.photo_carry_controller.is_carrying_letter() else "Place photo"


var _preview_error: String = ""


func validate_photo_placement(
	memory_id: String,
	position_data: Array,
	rotation_data: Array,
	scale_data: Array,
	check_board_rule: bool = true
) -> String:
	var position: Vector3 = _array_to_vector3(position_data)
	var rotation: Vector3 = _array_to_vector3(rotation_data)
	var photo_scale: Vector3 = _array_to_vector3(scale_data)
	if absf(rotation.x) > 0.001 or absf(rotation.y) > 0.001:
		return "Photos must lie flat against the wall."
	if position.z < 0.005 or position.z > 0.2:
		return "The photo is too far from the wall."

	var half_extents: Vector2 = _photo_half_extents(memory_id, rotation.z, photo_scale)
	var allowed_half_size: Vector2 = usable_size / 2.0 - Vector2.ONE * EDGE_CLEARANCE
	if (
		absf(position.x) + half_extents.x > allowed_half_size.x
		or absf(position.y) + half_extents.y > allowed_half_size.y
	):
		return "The photo does not fit on this part of the wall."

	for frame_node: Node in get_tree().get_nodes_in_group("photo_frames"):
		if not frame_node is PhotoFrame:
			continue
		var frame: PhotoFrame = frame_node as PhotoFrame
		var frame_local: Vector3 = to_local(frame.global_position)
		# Only frames mounted on this face count; a frame on the other side of
		# the wall (or far in front of it) must not block this surface.
		if absf(frame_local.z) > FRAME_SAME_FACE_DEPTH:
			continue
		if (
			absf(frame_local.x - position.x) < half_extents.x + 0.41
			and absf(frame_local.y - position.y) < half_extents.y + 0.38
		):
			return "A prepared photo frame already occupies that space."

	var others: Array[Array] = []
	for memory: MemoryRecord in SaveManager.get_all_memories():
		others.append([memory.id, memory.placement])
	for letter: LetterRecord in SaveManager.get_letters_on_surface(surface_id):
		others.append([letter.id, letter.placement])
	for other: Array in others:
		var other_id: String = other[0]
		var other_placement: Dictionary = other[1]
		if other_id == memory_id or other_placement.get("surface_id", "") != surface_id:
			continue
		if not SaveManager.is_valid_surface_placement_data(other_placement):
			continue
		var other_position: Vector3 = _array_to_vector3(other_placement["position"])
		var other_rotation: Vector3 = _array_to_vector3(
			other_placement.get("rotation", [0.0, 0.0, 0.0])
		)
		var other_scale: Vector3 = _array_to_vector3(
			other_placement.get("scale", [1.0, 1.0, 1.0])
		)
		var other_half_extents: Vector2 = _photo_half_extents(
			other_id, other_rotation.z, other_scale
		)
		if (
			absf(other_position.x - position.x) < half_extents.x + other_half_extents.x + EDGE_CLEARANCE
			and absf(other_position.y - position.y) < half_extents.y + other_half_extents.y + EDGE_CLEARANCE
		):
			return "A letter already hangs there." if is_letter_id(other_id) else "Another photo already occupies that space."
	var board_error: String = _board_rule_error(memory_id, position, rotation.z, photo_scale, half_extents) if check_board_rule else ""
	if board_error != "":
		return board_error
	if _overlaps_obstacle(memory_id, position, rotation, photo_scale):
		return "Something is blocking that part of the wall."
	return ""


## Corkboards on this face, as {board, center (surface-local), inner, outer}
## where inner/outer are half sizes of the cork and of the framed board.
func _boards_on_face() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node: Node in get_tree().get_nodes_in_group("photo_pin_boards"):
		if not node is LetterBoard:
			continue
		var board: LetterBoard = node as LetterBoard
		var center: Vector3 = to_local(board.global_position)
		if absf(center.z) > FRAME_SAME_FACE_DEPTH:
			continue
		# Collinear wall pieces share a plane; only the piece the board hangs on counts.
		if absf(center.x) > usable_size.x / 2.0 or absf(center.y) > usable_size.y / 2.0:
			continue
		if board.global_transform.basis.z.normalized().dot(global_transform.basis.z.normalized()) < 0.9:
			continue
		result.append({
			"board": board,
			"center": center,
			"inner": board.board_size / 2.0,
			"outer": board.get_outer_size() / 2.0,
		})
	return result


## Where the pin of a photo or letter at this spot goes (surface-local XY).
func pin_point(memory_id: String, position: Vector3, rotation_z: float, photo_scale: Vector3) -> Vector2:
	var offset: float
	if is_letter_id(memory_id):
		offset = LETTER_CARD_SIZE.y * 0.42
	else:
		offset = _get_photo_size(memory_id).y * absf(photo_scale.y) / 2.0 - PHOTO_PIN_FROM_TOP
	return Vector2(position.x, position.y) + Vector2(0.0, offset).rotated(rotation_z)


## The corkboard whose cork holds the pin of a photo at this spot, or {}.
func _board_holding(memory_id: String, position: Vector3, rotation_z: float, photo_scale: Vector3) -> Dictionary:
	var pin: Vector2 = pin_point(memory_id, position, rotation_z, photo_scale)
	for entry: Dictionary in _boards_on_face():
		var center: Vector3 = entry["center"]
		var room: Vector2 = (entry["inner"] as Vector2) - Vector2.ONE * BOARD_PIN_MARGIN
		if absf(pin.x - center.x) <= room.x and absf(pin.y - center.y) <= room.y:
			return entry
	return {}


## True when a photo pinned on this board reaches over its cork edge.
func _overhangs_cork(entry: Dictionary, position: Vector3, half_extents: Vector2) -> bool:
	var center: Vector3 = entry["center"]
	var inner: Vector2 = entry["inner"]
	return (
		absf(position.x - center.x) + half_extents.x > inner.x
		or absf(position.y - center.y) + half_extents.y > inner.y
	)


## A photo touching a corkboard must have its pin in the cork; the photo
## itself may hang over the frame. Beside the board it must stay clear.
func _board_rule_error(memory_id: String, position: Vector3, rotation_z: float, photo_scale: Vector3, half_extents: Vector2) -> String:
	var holding: Dictionary = _board_holding(memory_id, position, rotation_z, photo_scale)
	for entry: Dictionary in _boards_on_face():
		var center: Vector3 = entry["center"]
		var outer: Vector2 = entry["outer"]
		var dx: float = absf(position.x - center.x)
		var dy: float = absf(position.y - center.y)
		if dx >= outer.x + half_extents.x + BOARD_OUTSIDE_GAP or dy >= outer.y + half_extents.y + BOARD_OUTSIDE_GAP:
			continue
		if holding != entry:
			if not holding.is_empty():
				# Pinned on a neighbouring board and hanging over this one.
				continue
			return "The pin must go into the cork. The photo may hang over the edge, but not the pin."
		var board: LetterBoard = entry["board"]
		for note: PinnedLetter in board.get_pinned_letter_nodes():
			var note_center: Vector3 = to_local(note.global_position)
			if (
				absf(note_center.x - position.x) < half_extents.x + board.note_size.x / 2.0
				and absf(note_center.y - position.y) < half_extents.y + board.note_size.y / 2.0
			):
				return "A letter is already pinned there."
	return ""


func placement_from_world_position(
	world_position: Vector3,
	rotation_z: float = 0.0,
	memory_id: String = ""
) -> Dictionary:
	var local_position: Vector3 = to_local(world_position)
	var is_letter: bool = is_letter_id(memory_id)
	local_position.z = WALL_LETTER_Z if is_letter else WALL_PHOTO_Z
	var rotation: Vector3 = Vector3(0.0, 0.0, wrapf(rotation_z, -PI, PI))
	var photo_scale: Vector3 = Vector3.ONE
	# On a corkboard the photo lies on the cork, in front of the wall; one
	# that hangs over the edge lies in front of the frame so it shows on top.
	var board: Dictionary = _board_holding(memory_id, local_position, rotation.z, photo_scale)
	if not board.is_empty():
		var half_extents: Vector2 = _photo_half_extents(memory_id, rotation.z, photo_scale)
		var lift: float = BOARD_OVERHANG_Z if _overhangs_cork(board, local_position, half_extents) else LetterBoard.CORK_FRONT_Z + 0.004
		local_position.z = (board["center"] as Vector3).z + lift
	_preview_error = validate_photo_placement(
		memory_id,
		_vector3_to_array(local_position),
		_vector3_to_array(rotation),
		_vector3_to_array(photo_scale)
	)
	return {
		"surface_id": surface_id,
		"position": _vector3_to_array(local_position),
		"rotation": _vector3_to_array(rotation),
		"scale": _vector3_to_array(photo_scale),
	}


## Local transform of a photo on this surface. Some wall surfaces were built
## with a left-handed basis (tangent and normal in the "wrong" order), which
## shows the picture mirrored; flipping the card's own X undoes that without
## moving photos that are already saved on those walls.
func photo_local_transform(position_data: Array, rotation_data: Array, scale_data: Array) -> Transform3D:
	var photo_basis: Basis = Basis.from_euler(_array_to_vector3(rotation_data)).scaled(
		_array_to_vector3(scale_data)
	)
	if global_transform.basis.determinant() < 0.0:
		photo_basis = photo_basis * Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
	return Transform3D(photo_basis, _array_to_vector3(position_data))


func get_preview_error() -> String:
	return _preview_error


func interact(interactor: Node) -> void:
	interact_at(interactor, global_position)


func interact_at(interactor: Node, world_position: Vector3) -> void:
	if not can_interact:
		return
	var player: PlayerController = _find_player(interactor)
	if player == null or not player.photo_carry_controller.is_carrying():
		return
	var memory_id: String = player.photo_carry_controller.get_carried_id()
	var is_letter: bool = is_letter_id(memory_id)
	var placement: Dictionary = placement_from_world_position(
		world_position,
		player.photo_carry_controller.get_placement_rotation(),
		memory_id
	)
	if _preview_error != "":
		if interactor is InteractionController:
			(interactor as InteractionController).show_info_panel(
				"Cannot hang the letter" if is_letter else "Cannot place photo",
				_preview_error.replace("The photo", "The letter").replace("the photo", "the letter") if is_letter else _preview_error
			)
		return
	var result: Dictionary = (
		SaveManager.place_letter_on_surface(memory_id, placement) if is_letter
		else SaveManager.place_memory_on_surface(memory_id, placement)
	)
	if result.has("error"):
		if interactor is InteractionController:
			(interactor as InteractionController).show_info_panel(
				"Could not hang the letter" if is_letter else "Could not place photo", str(result["error"])
			)
		return
	AudioManager.play_effect(ProceduralAudio.photo_place(), AudioManager.SFX_BUS, "photo_place", 0.1)
	player.photo_carry_controller.clear_carry()


func update_preview_error(
	world_position: Vector3,
	memory_id: String,
	rotation_z: float = 0.0
) -> String:
	placement_from_world_position(world_position, rotation_z, memory_id)
	return _preview_error


func _sync_placed_photos() -> void:
	if not is_inside_tree():
		return
	_photo_size_cache.clear()
	var desired_ids: Dictionary = {}
	for memory: MemoryRecord in SaveManager.get_all_memories():
		if memory.placement.get("surface_id", "") != surface_id:
			continue
		desired_ids[memory.id] = true
		if _placed_photos.has(memory.id):
			continue
		var photo_scene: PackedScene = load("res://scenes/interaction/free_placed_photo.tscn") as PackedScene
		if photo_scene == null:
			push_error("Could not load the free-placed photo scene.")
			return
		var photo: FreePlacedPhoto = photo_scene.instantiate() as FreePlacedPhoto
		photo.memory_id = memory.id
		add_child(photo)
		photo.transform = photo_local_transform(
			memory.placement["position"],
			memory.placement.get("rotation", [0.0, 0.0, 0.0]),
			memory.placement.get("scale", [1.0, 1.0, 1.0])
		)
		if is_magnetic():
			photo.set_pinned(true, "magnet")
		else:
			photo.set_pinned(float(memory.placement["position"][2]) > PINNED_PHOTO_MIN_Z)
		_placed_photos[memory.id] = photo

	for memory_id: String in _placed_photos.keys():
		if desired_ids.has(memory_id):
			continue
		var old_photo: Node = _placed_photos[memory_id]
		_placed_photos.erase(memory_id)
		if is_instance_valid(old_photo):
			old_photo.queue_free()


func _sync_placed_letters() -> void:
	if not is_inside_tree():
		return
	var desired: Dictionary = {}
	for letter: LetterRecord in SaveManager.get_letters_on_surface(surface_id):
		if not SaveManager.is_valid_surface_placement_data(letter.placement):
			continue
		# Rebuild when anything shown on the sheet changes (title, seal, place).
		var signature: String = JSON.stringify([
			letter.title, letter.open_when_text, letter.category_id, letter.opened, letter.placement
		])
		desired[letter.id] = signature
		var existing: Array = _placed_letters.get(letter.id, [])
		if not existing.is_empty() and str(existing[1]) == signature and is_instance_valid(existing[0]):
			continue
		if not existing.is_empty() and is_instance_valid(existing[0]):
			(existing[0] as Node).queue_free()
		var note: PinnedLetter = PinnedLetter.new()
		note.name = "HungLetter_%s" % letter.id
		var on_board: bool = float(letter.placement["position"][2]) > PINNED_PHOTO_MIN_Z
		var label: String = letter.open_when_text.strip_edges()
		if label == "":
			label = _category_label(letter.category_id)
		note.setup(letter, label, LETTER_CARD_SIZE, "magnet" if is_magnetic() else ("pin" if on_board else "tape"))
		add_child(note)
		# PinnedLetter is drawn from its middle; the placement is the sheet's centre.
		note.transform = photo_local_transform(
			letter.placement["position"],
			letter.placement.get("rotation", [0.0, 0.0, 0.0]),
			letter.placement.get("scale", [1.0, 1.0, 1.0])
		)
		_placed_letters[letter.id] = [note, signature]
	for letter_id: String in _placed_letters.keys():
		if desired.has(letter_id):
			continue
		var old_note: Variant = (_placed_letters[letter_id] as Array)[0]
		_placed_letters.erase(letter_id)
		if is_instance_valid(old_note):
			(old_note as Node).queue_free()


func _category_label(category_id: String) -> String:
	for category: Dictionary in SaveManager.get_letter_categories():
		if str(category.get("id", "")) == category_id:
			return str(category.get("label", ""))
	return ""


func _photo_half_extents(
	memory_id: String,
	rotation_z: float,
	photo_scale: Vector3
) -> Vector2:
	var photo_size: Vector2 = _get_photo_size(memory_id)
	var half_width: float = photo_size.x * absf(photo_scale.x) / 2.0
	var half_height: float = photo_size.y * absf(photo_scale.y) / 2.0
	return Vector2(
		absf(cos(rotation_z)) * half_width + absf(sin(rotation_z)) * half_height,
		absf(sin(rotation_z)) * half_width + absf(cos(rotation_z)) * half_height
	)


func _get_photo_size(memory_id: String) -> Vector2:
	if is_letter_id(memory_id):
		return LETTER_CARD_SIZE
	if _photo_size_cache.has(memory_id):
		return _photo_size_cache[memory_id]
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	var texture: Texture2D = SaveManager.load_memory_image(memory) if memory != null else null
	var size: Vector2 = Vector2(0.34, 0.34)
	if texture != null:
		size = PolaroidPhoto.calculate_card_size(
			Vector2i(texture.get_width(), texture.get_height())
		)
	_photo_size_cache[memory_id] = size
	return size


func _overlaps_obstacle(
	memory_id: String,
	position: Vector3,
	rotation: Vector3,
	photo_scale: Vector3
) -> bool:
	var photo_size: Vector2 = _get_photo_size(memory_id)
	var query_shape: BoxShape3D = BoxShape3D.new()
	query_shape.size = Vector3(
		photo_size.x * absf(photo_scale.x),
		photo_size.y * absf(photo_scale.y),
		PolaroidPhoto.CARD_THICKNESS * absf(photo_scale.z)
	)
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = query_shape
	query.transform = global_transform * Transform3D(
		Basis.from_euler(rotation).scaled(photo_scale),
		position
	)
	query.collision_mask = PLACEMENT_COLLISION_MASK
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var player_node: Node = get_tree().get_first_node_in_group("player")
	if player_node is CollisionObject3D:
		query.exclude = [(player_node as CollisionObject3D).get_rid()]
	query.exclude.append(get_rid())
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for hit: Dictionary in space.intersect_shape(query, 16):
		var collider: Object = hit.get("collider")
		if collider is FreePlacedPhoto and (collider as FreePlacedPhoto).memory_id == memory_id:
			continue
		if collider is PinnedLetter and (collider as PinnedLetter).letter_id == memory_id:
			continue
		if collider is Node and (collider as Node).is_in_group("photo_wall_geometry"):
			continue
		return true
	return false


func _find_player(node: Node) -> PlayerController:
	var current: Node = node
	while current != null:
		if current is PlayerController:
			return current as PlayerController
		current = current.get_parent()
	return null


func _array_to_vector3(values: Array) -> Vector3:
	return Vector3(float(values[0]), float(values[1]), float(values[2]))


func _vector3_to_array(value: Vector3) -> Array[float]:
	return [value.x, value.y, value.z]
