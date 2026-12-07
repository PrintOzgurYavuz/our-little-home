extends Interactable
class_name LetterEnvelope

@export var letter_id: String = ""


func _ready() -> void:
	FurniturePlaces.add_rider(self, 0.0)
	_refresh_label()
	SaveManager.letters_changed.connect(_refresh_label)


func _exit_tree() -> void:
	if SaveManager.letters_changed.is_connected(_refresh_label):
		SaveManager.letters_changed.disconnect(_refresh_label)


func _refresh_label() -> void:
	if letter_id == "":
		display_name = "Envelope"
		interaction_prompt = "Read envelope"
		return
	var letter: LetterRecord = SaveManager.get_letter(letter_id)
	if letter == null:
		display_name = "Empty envelope"
		interaction_prompt = "Read envelope"
		return
	display_name = letter.title
	interaction_prompt = "Read %s" % letter.title


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	if letter_id == "" or SaveManager.get_letter(letter_id) == null:
		UIManager.open_letter_mailbox()
		return
	UIManager.open_letter_viewer(letter_id)
