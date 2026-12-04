extends Interactable
class_name TestPanelInteractable

@export_multiline var panel_text: String = "This panel is opened by a reusable interactable."


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	if interactor is InteractionController:
		(interactor as InteractionController).show_test_panel(display_name, panel_text)
