extends Interactable
class_name BirthdayEndingTrigger


func _ready() -> void:
	display_name = "Birthday gift"
	interaction_prompt = "Open your birthday gift"
	# It stands on the kitchen island beside the fruit bowl (until 8 Dec
	# 2026 it was on the dining table). If it stands on a movable piece it
	# follows that piece when it is changed in the Home Studio.
	FurniturePlaces.add_rider(self, 0.0)


func interact(interactor: Node) -> void:
	if not can_interact or UIManager.is_birthday_ending_open():
		return
	super.interact(interactor)
	UIManager.open_birthday_ending()
