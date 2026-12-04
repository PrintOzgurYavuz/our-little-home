extends StaticBody3D
class_name Interactable

signal interacted(interactable: Interactable, interactor: Node)

@export var can_interact: bool = true
@export var display_name: String = "Object"
@export var interaction_prompt: String = "Take a closer look"


func get_prompt_text() -> String:
	return interaction_prompt if interaction_prompt.strip_edges() != "" else display_name


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	interacted.emit(self, interactor)
