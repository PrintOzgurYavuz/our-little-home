extends Interactable
class_name PhotoCamera


func _ready() -> void:
	display_name = "Camera"
	interaction_prompt = "Choose a photo"


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	var player: PlayerController = _find_player(interactor)
	if player == null:
		push_error("The photo camera could not find its player controller.")
		return
	if player.photo_carry_controller.is_carrying():
		_show_message(interactor, "Hands full", "Place or put away the photo you are carrying first.")
		return
	var result: Dictionary = UIManager.open_camera_import(
		player.photo_carry_controller,
		interactor as InteractionController
	)
	if not bool(result.get("ok", false)):
		_show_message(interactor, "Photo camera", str(result.get("error", "Could not open the photo picker.")))


func _find_player(interactor: Node) -> PlayerController:
	var player: Node = interactor.get_parent().get_parent() if interactor.get_parent() != null else null
	return player as PlayerController if player is PlayerController else null


func _show_message(interactor: Node, title: String, message: String) -> void:
	if interactor is InteractionController:
		(interactor as InteractionController).show_info_panel(title, message)
