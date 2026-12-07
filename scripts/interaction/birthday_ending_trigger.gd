extends Interactable
class_name BirthdayEndingTrigger


func _ready() -> void:
	display_name = "Birthday gift"
	interaction_prompt = "Open your birthday gift"
	# It stands on the kitchen dining table and follows it when the table
	# is changed in the Home Studio.
	FurniturePlaces.add_rider(self, 0.0)


func interact(interactor: Node) -> void:
	if not can_interact or UIManager.is_birthday_ending_open():
		return
	super.interact(interactor)
	UIManager.open_birthday_ending()
