extends Interactable
class_name InfoInteractable

@export_multiline var information_text: String = "A quiet moment at home."


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	if interactor is InteractionController:
		(interactor as InteractionController).show_info_panel(display_name, information_text)
