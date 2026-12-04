extends Interactable
class_name PhotoFrame

@export var frame_id: String = ""

@onready var photograph: MeshInstance3D = $Photograph


func _ready() -> void:
	add_to_group("photo_frames")
	display_name = "Photo frame"
	interaction_prompt = "View photo"
	SaveManager.memories_changed.connect(_refresh_photo)
	_refresh_photo()


func _exit_tree() -> void:
	if SaveManager.memories_changed.is_connected(_refresh_photo):
		SaveManager.memories_changed.disconnect(_refresh_photo)


func get_prompt_text() -> String:
	var memory: MemoryRecord = SaveManager.get_memory_for_frame(frame_id)
	if memory == null:
		return "Add a memory"
	return "View %s" % memory.title


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	var memory: MemoryRecord = SaveManager.get_memory_for_frame(frame_id)
	var player: PlayerController = _find_player(interactor)
	if player != null and player.photo_carry_controller.is_carrying():
		if player.photo_carry_controller.is_carrying_letter():
			_show_message(interactor, "Frames are for photos", "Hang the letter on a wall or pin it to a corkboard.")
			return
		if memory != null:
			_show_message(
				interactor,
				"Frame occupied",
				"Pick up or move the photo already in this frame before placing another."
			)
			return
		var memory_id: String = player.photo_carry_controller.carried_memory_id
		var placement_result: Dictionary = SaveManager.assign_memory_to_frame(memory_id, frame_id)
		if placement_result.has("error"):
			_show_message(interactor, "Could not place photo", str(placement_result["error"]))
			return
		player.photo_carry_controller.clear_carry()
		return
	UIManager.open_photo_viewer(
		memory,
		frame_id,
		player.photo_carry_controller if player != null else null
	)


func _find_player(interactor: Node) -> PlayerController:
	var node: Node = interactor
	while node != null:
		if node is PlayerController:
			return node as PlayerController
		node = node.get_parent()
	return null


func _show_message(interactor: Node, title: String, message: String) -> void:
	if interactor is InteractionController:
		(interactor as InteractionController).show_info_panel(title, message)


func _refresh_photo() -> void:
	if not is_node_ready():
		return
	var memory: MemoryRecord = SaveManager.get_memory_for_frame(frame_id)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.76, 0.68, 0.52, 1)
	if memory != null:
		var texture: ImageTexture = SaveManager.load_memory_image(memory)
		if texture != null:
			material.albedo_texture = texture
			material.albedo_color = Color.WHITE
	photograph.material_override = material
