extends Node


func _ready() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.is_empty():
		push_error("The letter restart probe needs a letter ID.")
		get_tree().quit(1)
		return
	var letter: LetterRecord = SaveManager.get_letter(arguments[0])
	if letter == null or not letter.opened:
		push_error("The saved letter or opened state was not available after restart.")
		get_tree().quit(1)
		return
	print("Letter restart persistence probe passed.")
	get_tree().quit(0)
