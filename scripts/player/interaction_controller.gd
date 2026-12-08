extends Node3D
class_name InteractionController

const INTERACTION_DISTANCE: float = 3.0
## Layers 1 and 2, plus the dog (which the player walks through).
const INTERACTION_COLLISION_MASK: int = 3 | FamilyDog.PET_LAYER

@onready var ray_cast: RayCast3D = $RayCast3D
@onready var interaction_hud: InteractionHUD = $InteractionHUD

var current_target: Interactable
var _surface_hit_position: Vector3 = Vector3.ZERO
## Whether the prompt shown now was made while the player sat or lay.
var _prompt_seated: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ray_cast.target_position = Vector3(0.0, 0.0, -INTERACTION_DISTANCE)
	ray_cast.collision_mask = INTERACTION_COLLISION_MASK
	ray_cast.collide_with_areas = false
	interaction_hud.panel_closed.connect(_on_panel_closed)
	UIManager.register_interaction_hud(interaction_hud)
	UIManager.memory_ui_closed.connect(_on_memory_ui_closed)
	UIManager.letter_ui_closed.connect(_on_letter_ui_closed)
	UIManager.birthday_ending_closed.connect(_on_birthday_ending_closed)


func _exit_tree() -> void:
	UIManager.unregister_interaction_hud(interaction_hud)


func _process(_delta: float) -> void:
	var carry_controller: PhotoCarryController = _get_carry_controller()
	var surfaces_active: bool = (
		not _is_gameplay_input_blocked()
		and not interaction_hud.is_panel_open
		and is_instance_valid(carry_controller)
		and carry_controller.is_carrying()
	)
	interaction_hud.set_crosshair_state(not _is_gameplay_input_blocked())
	for surface_node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		if surface_node is PhotoPlacementSurface:
			(surface_node as PhotoPlacementSurface).collision_layer = 2 if surfaces_active else 0
	for photo_node: Node in get_tree().get_nodes_in_group("free_placed_photos"):
		if photo_node is FreePlacedPhoto:
			(photo_node as FreePlacedPhoto).collision_layer = 4 if surfaces_active else 2

	if AppManager.is_paused:
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		# A photo looked at on a wall closes on pause; one opened from the
		# Memory Shelf (in the pause menu) stays.
		if UIManager.is_photo_viewer_open() and not UIManager.is_gallery_photo_open():
			UIManager.close_memory_ui()
		if UIManager.is_letter_ui_open() and not UIManager.is_letter_ui_opened_from_pause_menu():
			UIManager.close_letter_ui()
		if interaction_hud.is_panel_open:
			interaction_hud.close_panel()
		_update_target(null)
		return

	if UIManager.is_camera_import_open():
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		if Input.get_mouse_mode() != Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_update_target(null)
		return

	if UIManager.is_photo_viewer_open():
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		if Input.get_mouse_mode() != Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_update_target(null)
		return

	if UIManager.is_letter_ui_open():
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		if Input.get_mouse_mode() != Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_update_target(null)
		return

	if UIManager.is_birthday_ending_open():
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		if Input.get_mouse_mode() != Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_update_target(null)
		return

	if UIManager.is_design_studio_open():
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		_update_target(null)
		return
	if UIManager.is_material_panel_open() or interaction_hud.is_panel_open:
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		if Input.get_mouse_mode() != Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_update_target(null)
		return
	if UIManager.is_memory_ui_open() or UIManager.is_settings_open() or UIManager.is_account_panel_open() or UIManager.is_wardrobe_open():
		if is_instance_valid(carry_controller):
			carry_controller.clear_placement_preview()
		_update_target(null)
		return

	ray_cast.force_raycast_update()
	var collider: Object = ray_cast.get_collider()
	if collider is PhotoPlacementSurface and is_instance_valid(carry_controller) and carry_controller.is_carrying():
		var surface: PhotoPlacementSurface = collider as PhotoPlacementSurface
		_surface_hit_position = ray_cast.get_collision_point()
		var placement_error: String = carry_controller.update_placement_preview(
			surface, _surface_hit_position
		)
		_update_target(surface)
		interaction_hud.set_crosshair_state(true, -1 if placement_error != "" else 1)
		interaction_hud.set_prompt("%s  ·  Q/R rotate" % surface.get_prompt_text())
		return
	if is_instance_valid(carry_controller):
		carry_controller.clear_placement_preview()
	interaction_hud.set_crosshair_state(
		true,
		-1 if is_instance_valid(carry_controller)
			and carry_controller.is_carrying()
			and collider != null
			else 0
	)
	if collider is Interactable:
		var interactable: Interactable = collider as Interactable
		if (
			is_instance_valid(interactable)
			and not interactable.is_queued_for_deletion()
			and interactable.can_interact
		):
			_update_target(interactable)
			return
	_update_target(null)


func _unhandled_input(event: InputEvent) -> void:
	if UIManager.is_camera_import_open():
		get_viewport().set_input_as_handled()
		return
	if AppManager.is_paused:
		return
	if not event.is_action_pressed("interact"):
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if UIManager.is_settings_open() or UIManager.is_account_panel_open() or UIManager.is_material_panel_open() or UIManager.is_design_studio_open() or UIManager.is_wardrobe_open():
		return

	if UIManager.is_photo_viewer_open():
		UIManager.close_memory_ui()
	elif UIManager.is_letter_ui_open():
		UIManager.close_letter_ui()
	elif UIManager.is_birthday_ending_open():
		UIManager.close_birthday_ending()
	elif interaction_hud.is_panel_open:
		interaction_hud.close_panel()
	elif UIManager.is_memory_ui_open():
		return
	elif _seated_player() != null and (not is_instance_valid(current_target) or current_target == _seated_player().current_seat()):
		_seated_player().stand_up()
	elif is_instance_valid(current_target) and not current_target.is_queued_for_deletion():
		if current_target is PhotoPlacementSurface:
			(current_target as PhotoPlacementSurface).interact_at(self, _surface_hit_position)
		else:
			current_target.interact(self)
	get_viewport().set_input_as_handled()


func show_info_panel(title: String, message: String) -> void:
	interaction_hud.show_panel(title, message, "A small detail from around the house.")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func show_test_panel(title: String, message: String) -> void:
	interaction_hud.show_panel(title, message, "Interaction test")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _update_target(target: Interactable) -> void:
	var seated: bool = _seated_player() != null and not _is_gameplay_input_blocked()
	if is_instance_valid(current_target) and current_target == target and seated == _prompt_seated:
		return
	if target == null and current_target == null and seated == _prompt_seated:
		return
	current_target = target
	_prompt_seated = seated
	if is_instance_valid(target):
		interaction_hud.set_prompt(target.get_prompt_text())
	else:
		interaction_hud.set_prompt("Stand up" if seated else "")


## The player while sitting or lying on a seat, else null.
func _seated_player() -> PlayerController:
	var player_node: Node = get_tree().get_first_node_in_group("player")
	if player_node is PlayerController and (player_node as PlayerController).is_seated():
		return player_node as PlayerController
	return null


func _get_carry_controller() -> PhotoCarryController:
	var player_node: Node = get_tree().get_first_node_in_group("player")
	if player_node is PlayerController:
		return (player_node as PlayerController).photo_carry_controller
	return null


func _is_gameplay_input_blocked() -> bool:
	return (
		AppManager.is_paused
		or UIManager.is_camera_import_open()
		or UIManager.is_memory_ui_open()
		or UIManager.is_letter_ui_open()
		or UIManager.is_birthday_ending_open()
		or UIManager.is_settings_open()
		or UIManager.is_account_panel_open()
		or UIManager.is_material_panel_open()
		or UIManager.is_design_studio_open()
		or UIManager.is_wardrobe_open()
		or interaction_hud.is_panel_open
	)


func _on_panel_closed() -> void:
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_memory_ui_closed() -> void:
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_letter_ui_closed() -> void:
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_birthday_ending_closed() -> void:
	if not AppManager.is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
