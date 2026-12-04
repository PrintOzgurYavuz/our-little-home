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
	_update_pin()
	if is_instance_valid(collision_shape) and collision_shape.shape is BoxShape3D:
		var box_shape: BoxShape3D = collision_shape.shape as BoxShape3D
		var card_size: Vector2 = polaroid.get_card_size()
		box_shape.size = Vector3(
			card_size.x, card_size.y, PolaroidPhoto.CARD_THICKNESS + 0.01
		)


## Shows a push pin at the top centre, for photos on a corkboard.
## style "pin" (corkboard push pin) or "magnet" (fridge door).
func set_pinned(pinned: bool, style: String = "pin") -> void:
	_pinned = pinned
	if style != _pin_style and is_instance_valid(_pin):
		_pin.queue_free()
		_pin = null
	_pin_style = style
	_update_pin()


var _pinned: bool = false
var _pin_style: String = "pin"
var _pin: MeshInstance3D


func _update_pin() -> void:
	if not is_node_ready():
		return
	if not _pinned:
		if is_instance_valid(_pin):
			_pin.queue_free()
		_pin = null
		return
	if not is_instance_valid(_pin):
		_pin = MeshInstance3D.new()
		if _pin_style == "magnet":
			_pin.name = "Magnet"
			var disc: CylinderMesh = CylinderMesh.new()
			disc.top_radius = 0.02
			disc.bottom_radius = 0.02
			disc.height = 0.012
			_pin.mesh = disc
			_pin.rotation.x = PI / 2.0
			_pin.material_override = load("res://scripts/house/house_materials.gd").get_material("magnet")
		else:
			_pin.name = "PushPin"
			var head: SphereMesh = SphereMesh.new()
			head.radius = 0.012
			head.height = 0.02
			head.radial_segments = 10
			head.rings = 5
			_pin.mesh = head
			var material: StandardMaterial3D = StandardMaterial3D.new()
			material.albedo_color = Color(0.78, 0.16, 0.14)
			material.roughness = 0.35
			_pin.material_override = material
		_pin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_pin)
	var card_size: Vector2 = polaroid.get_card_size()
	_pin.position = Vector3(0.0, card_size.y / 2.0 - 0.028, PolaroidPhoto.CARD_THICKNESS + 0.008)


func _find_player(node: Node) -> PlayerController:
	var current: Node = node
	while current != null:
		if current is PlayerController:
			return current as PlayerController
		current = current.get_parent()
	return null
