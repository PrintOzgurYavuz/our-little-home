extends Interactable
class_name CustomizeTarget
## The aimable box of a CustomizableObject. In the house, a piece placed by
## Furnish (object id "<place>:<asset>") opens the Home Studio on that piece;
## other customisable objects (the showroom, tools) open the material panel.

var customizable: CustomizableObject


func interact(interactor: Node) -> void:
	if not can_interact or not is_instance_valid(customizable):
		return
	super.interact(interactor)
	var place_id: String = customizable.object_id.get_slice(":", 0) if ":" in customizable.object_id else ""
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	if place_id != "" and places != null and places.has_place(place_id) and UIManager.get_design_studio() != null:
		UIManager.open_design_studio(place_id)
		return
	UIManager.open_material_panel(customizable)
