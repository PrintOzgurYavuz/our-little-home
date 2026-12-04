extends Interactable
class_name FreePlacedPhoto

@onready var polaroid: PolaroidPhoto = $PolaroidPhoto
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var memory_id: String = ""


func _ready() -> void:
	add_to_group("free_placed_photos")
	display_name = "Photograph"
	interaction_prompt = "View photo"
	collision_layer = 2
	collision_mask = 0
	collision_shape.shape = (collision_shape.shape as BoxShape3D).duplicate()
	SaveManager.memories_changed.connect(_refresh_photo)
	_refresh_photo()


func _exit_tree() -> void:
	if SaveManager.memories_changed.is_connected(_refresh_photo):
		SaveManager.memories_changed.disconnect(_refresh_photo)


func get_prompt_text() -> String:
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	return "View %s" % memory.title if memory != null else "Photograph"


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	var player: PlayerController = _find_player(interactor)
	if player == null:
		return
	if player.photo_carry_controller.is_carrying():
		if interactor is InteractionController:
			(interactor as InteractionController).show_info_panel(
				"Photo already placed",
				"Pick up or move the photo on this wall before placing another."
			)
		return
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	if memory == null:
		if interactor is InteractionController:
			(interactor as InteractionController).show_info_panel(
				"Photo unavailable", "This memory is no longer available."
			)
		return
	var surface: PhotoPlacementSurface = get_parent() as PhotoPlacementSurface
	UIManager.open_photo_viewer(
		memory,
		"",
		player.photo_carry_controller,
		surface.surface_id if surface != null else ""
	)


func _refresh_photo() -> void:
	if not is_node_ready():
		return
	var memory: MemoryRecord = SaveManager.get_memory(memory_id)
	if memory == null:
		return
	polaroid.show_memory(memory.title, SaveManager.load_memory_image(memory))
	if is_instance_valid(collision_shape) and collision_shape.shape is BoxShape3D:
		var box_shape: BoxShape3D = collision_shape.shape as BoxShape3D
		var card_size: Vector2 = polaroid.get_card_size()
		box_shape.size = Vector3(
			card_size.x, card_size.y, PolaroidPhoto.CARD_THICKNESS + 0.01
		)


func _find_player(node: Node) -> PlayerController:
	var current: Node = node
	while current != null:
		if current is PlayerController:
			return current as PlayerController
		current = current.get_parent()
	return null
