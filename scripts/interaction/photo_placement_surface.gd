extends Interactable
class_name PhotoPlacementSurface

const EDGE_CLEARANCE: float = 0.035
const PLACEMENT_COLLISION_MASK: int = 5
const FRAME_SAME_FACE_DEPTH: float = 0.12

@export var surface_id: String = ""
@export var usable_size: Vector2 = Vector2(1.0, 3.0)

var _placed_photos: Dictionary = {}
var _photo_size_cache: Dictionary = {}


func _ready() -> void:
	add_to_group("photo_placement_surfaces")
	display_name = "Wall"
	interaction_prompt = "Place photo"
	collision_layer = 0
	collision_mask = 0
	SaveManager.memories_changed.connect(_sync_placed_photos)
	_sync_placed_photos()


func _exit_tree() -> void:
	if SaveManager.memories_changed.is_connected(_sync_placed_photos):
		SaveManager.memories_changed.disconnect(_sync_placed_photos)


func get_prompt_text() -> String:
	var player: PlayerController = _find_player(get_tree().get_first_node_in_group("player"))
	if player == null or not player.photo_carry_controller.is_carrying():
		return ""
	return "Place photo" if _preview_error == "" else "Cannot place here"


var _preview_error: String = ""


func validate_photo_placement(
	memory_id: String,
	position_data: Array,
	rotation_data: Array,
	scale_data: Array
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

	for memory: MemoryRecord in SaveManager.get_all_memories():
		if memory.id == memory_id or memory.placement.get("surface_id", "") != surface_id:
			continue
		if not SaveManager.is_valid_surface_placement_data(memory.placement):
			continue
		var other_position: Vector3 = _array_to_vector3(memory.placement["position"])
		var other_rotation: Vector3 = _array_to_vector3(
			memory.placement.get("rotation", [0.0, 0.0, 0.0])
		)
		var other_scale: Vector3 = _array_to_vector3(
			memory.placement.get("scale", [1.0, 1.0, 1.0])
		)
		var other_half_extents: Vector2 = _photo_half_extents(
			memory.id, other_rotation.z, other_scale
		)
		if (
			absf(other_position.x - position.x) < half_extents.x + other_half_extents.x + EDGE_CLEARANCE
			and absf(other_position.y - position.y) < half_extents.y + other_half_extents.y + EDGE_CLEARANCE
		):
			return "Another photo already occupies that space."
	if _overlaps_obstacle(memory_id, position, rotation, photo_scale):
		return "Something is blocking that part of the wall."
	return ""


func placement_from_world_position(
	world_position: Vector3,
	rotation_z: float = 0.0,
	memory_id: String = ""
) -> Dictionary:
	var local_position: Vector3 = to_local(world_position)
	local_position.z = 0.013
	var rotation: Vector3 = Vector3(0.0, 0.0, wrapf(rotation_z, -PI, PI))
	var photo_scale: Vector3 = Vector3.ONE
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
	var memory_id: String = player.photo_carry_controller.carried_memory_id
	var placement: Dictionary = placement_from_world_position(
		world_position,
		player.photo_carry_controller.get_placement_rotation(),
		memory_id
	)
	if _preview_error != "":
		if interactor is InteractionController:
			(interactor as InteractionController).show_info_panel("Cannot place photo", _preview_error)
		return
	var result: Dictionary = SaveManager.place_memory_on_surface(memory_id, placement)
	if result.has("error"):
		if interactor is InteractionController:
			(interactor as InteractionController).show_info_panel("Could not place photo", str(result["error"]))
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
		var scale_data: Array = memory.placement.get("scale", [1.0, 1.0, 1.0])
		photo.transform = Transform3D(
			Basis.from_euler(_array_to_vector3(
				memory.placement.get("rotation", [0.0, 0.0, 0.0])
			))
				.scaled(_array_to_vector3(scale_data)),
			_array_to_vector3(memory.placement["position"])
		)
		_placed_photos[memory.id] = photo

	for memory_id: String in _placed_photos.keys():
		if desired_ids.has(memory_id):
			continue
		var old_photo: Node = _placed_photos[memory_id]
		_placed_photos.erase(memory_id)
		if is_instance_valid(old_photo):
			old_photo.queue_free()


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
