extends Interactable
class_name CustomizeTarget
## The aimable box of a CustomizableObject: interacting opens the material panel.

var customizable: CustomizableObject


func interact(interactor: Node) -> void:
	if not can_interact or not is_instance_valid(customizable):
		return
	super.interact(interactor)
	UIManager.open_material_panel(customizable)
