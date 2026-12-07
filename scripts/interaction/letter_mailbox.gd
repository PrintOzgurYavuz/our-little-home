extends Interactable
class_name LetterMailbox

## The stack of writing paper on the study desk. Opens the writing desk UI,
## where letters are written, edited and pinned around the house.


func _ready() -> void:
	display_name = "Writing paper"
	interaction_prompt = "Write a letter"
	FurniturePlaces.add_rider(self, 0.0)


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	UIManager.open_letter_mailbox()
