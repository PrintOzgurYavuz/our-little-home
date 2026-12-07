extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []
var _created_ids: Array[String] = []
var _letter_file_snapshot: Dictionary
var _letter_backup_snapshot: Dictionary


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	# The birthday letters are sealed until their unlock date; most checks run "on" that day.
	SaveManager.letter_clock_override = "2026-12-16"
	print("Starting local letter system tests.")
	_letter_file_snapshot = _snapshot_file(SaveManager.LETTER_DATA_FILE)
	_letter_backup_snapshot = _snapshot_file(SaveManager.LETTER_DATA_FILE + ".bak")
	if not bool(_letter_file_snapshot["readable"]) or not bool(_letter_backup_snapshot["readable"]):
		push_error("Could not preserve the local letter store before testing; aborting without changes.")
		get_tree().quit(1)
		return
	var categories: Array[Dictionary] = SaveManager.get_letter_categories()
	_check(categories.size() == 9, "The data file should provide the regular and eight Open When categories.")
	var expected_category_ids: Array[String] = [
		"regular", "sad", "miss_me", "happy", "motivation", "can't_sleep", "birthday", "smile", "whenever"
	]
	for category_id: String in expected_category_ids:
		_check(_has_category(categories, category_id), "The category catalog is missing '%s'." % category_id)
	_check(_has_category(categories, "birthday"), "The birthday category should be data-driven.")
	_check(
		SaveManager._validate_letter_fields(" ", "Body", "regular") != "",
		"An empty letter title must be rejected."
	)
	_check(
		SaveManager._validate_letter_fields("Title", " ", "regular") != "",
		"An empty letter body must be rejected."
	)
	_check(
		SaveManager._validate_letter_fields("Title", "Body", "missing") != "",
		"Unknown letter categories must be rejected."
	)
	_check(
		SaveManager._parse_letter_record({"id": [], "title": "Bad", "body": "Invalid"}) == null,
		"Malformed letter records must be skipped safely."
	)
	var future_condition_record: LetterRecord = SaveManager._parse_letter_record({
		"id": "letter_future_condition_test",
		"title": "Future condition",
		"body": "Condition metadata stays extensible.",
		"created_at": "2026-12-01T00:00:00",
		"updated_at": "2026-12-01T00:00:00",
		"category_id": "regular",
		"opening_condition": {"type": "future_condition"},
	})
	_check(
		future_condition_record != null,
		"Unknown condition metadata should remain loadable for future extensions."
	)

	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var created_result: Dictionary = SaveManager.create_letter(
		"Test note",
		"A first local letter.",
		"regular",
		"Someone at home",
		"Someone loved"
	)
	_check(not created_result.has("error"), "A regular letter should be created.")
	var created: LetterRecord = created_result.get("record") as LetterRecord
	if created == null:
		await _finish(game)
		return
	_created_ids.append(created.id)
	_check(created.id.begins_with("letter_"), "Letters should use stable generated IDs.")
	_check(not created.opened, "New letters should begin unread.")
	_check(created.opening_condition.get("type") == "manual", "Regular letters should allow manual opening.")
	_check(created.sender_label == "Someone at home", "Sender labels should persist.")
	_check(created.recipient_label == "Someone loved", "Recipient labels should persist.")

	var birthday_result: Dictionary = SaveManager.create_letter(
		"Birthday note",
		"A warm birthday message.",
		"birthday"
	)
	_check(not birthday_result.has("error"), "A birthday-category letter should be created.")
	var birthday: LetterRecord = birthday_result.get("record") as LetterRecord
	if birthday != null:
		_created_ids.append(birthday.id)
		_check(
			birthday.opening_condition.get("type") == "birthday",
			"Birthday letters should carry a birthday condition without a date lock."
		)

	var sad_before: int = SaveManager.get_letters_for_category("sad").size()
	var update_result: Dictionary = SaveManager.update_letter(
		created.id,
		"An edited note",
		"The words have been updated.",
		"sad",
		"From home",
		"For you"
	)
	_check(not update_result.has("error"), "Existing letters should be editable.")
	_check(
		SaveManager.get_letters_for_category("sad").size() == sad_before + 1,
		"Letters should be grouped using their selected category."
	)
	SaveManager._load_letters()
	var reloaded: LetterRecord = SaveManager.get_letter(created.id)
	_check(reloaded != null and reloaded.title == "An edited note", "Letter edits should persist after reloading the JSON store.")
	_check(not reloaded.opened, "Unread state should persist through reload.")

	var game_player: CharacterBody3D = game.get_node("Player")
	var camera: Camera3D = game_player.get_node("Camera3D")
	var controller: InteractionController = camera.get_node("InteractionController")
	game_player.set_physics_process(false)
	# Stand in the study, south of the writing paper on the letters desk
	# (north wall), looking down at it.
	var study_mailbox: Node3D = game.get_node("House/Study/LetterMailbox")
	var paper_top: Vector3 = study_mailbox.global_position + Vector3(0.0, 0.03, 0.0)
	game_player.global_position = Vector3(paper_top.x, 0.05, paper_top.z + 0.82)
	game_player.rotation = Vector3(0.0, 0.0, 0.0)
	var eye: Vector3 = game_player.global_position + Vector3(0.0, 1.6, 0.0)
	camera.rotation = Vector3(-atan2(eye.y - paper_top.y, eye.z - paper_top.z), 0.0, 0.0)
	await _refresh_target(controller)
	_check(
		controller.current_target is LetterMailbox,
		"Looking at the study mailbox should target the reusable mailbox interactable."
	)
	var mailbox: LetterMailbox = controller.current_target as LetterMailbox
	if mailbox != null:
		controller._unhandled_input(_interact_key())
	var letter_ui: LetterUI = game.get_node("LetterUI")
	_check(letter_ui.is_open, "Interacting with the study mailbox should open the letter list.")
	_check(not letter_ui.is_viewer_open, "The mailbox should initially show grouped letters.")
	_check(
		letter_ui._letter_list.get_child_count() > 0,
		"Letters should appear in category groups in the mailbox."
	)
	if birthday != null:
		_check(
			_mailbox_has_status(letter_ui, birthday.title, "Unread"),
			"Unread letters should be visibly identified in the mailbox."
		)

	letter_ui._new_letter()
	letter_ui._save_letter()
	_check(
		letter_ui._status_label.text.contains("title"),
		"The editor should show validation feedback for an empty title."
	)
	letter_ui._title_edit.text = "Editor-created note"
	letter_ui._body_edit.text = "Saved through the mailbox editor."
	for category_index: int in range(letter_ui._category_option.item_count):
		if str(letter_ui._category_option.get_item_metadata(category_index)) == "happy":
			letter_ui._category_option.select(category_index)
			break
	letter_ui._save_letter()
	var editor_created_id: String = letter_ui._selected_id
	var editor_created: LetterRecord = SaveManager.get_letter(editor_created_id)
	_created_ids.append(editor_created_id)
	_check(
		editor_created != null and editor_created.category_id == "happy",
		"Creating a letter in the UI should save its selected category."
	)

	letter_ui._select_letter(created.id)
	letter_ui._title_edit.text = "Updated in the editor"
	letter_ui._body_edit.text = "The UI edit should persist."
	letter_ui._save_letter()
	var edited_letter: LetterRecord = SaveManager.get_letter(created.id)
	_check(
		edited_letter != null and edited_letter.title == "Updated in the editor",
		"Editing a letter through the UI should persist the changes."
	)
	letter_ui._preview_letter()
	_check(letter_ui.is_viewer_open, "The editor should preview a letter before it is saved.")
	_check(not SaveManager.get_letter(created.id).opened, "Previewing should not mark the saved letter as opened.")
	letter_ui._edit_viewed_letter()
	_check(not letter_ui.is_viewer_open, "Returning from preview should restore the editor.")

	if birthday != null:
		letter_ui._open_mailbox_letter(birthday.id)
		_check(letter_ui.is_viewer_open, "Selecting a mailbox item should open the dedicated letter viewer.")
		_check(letter_ui.is_sealed_view and not SaveManager.get_letter(birthday.id).opened, "An unread letter should wait sealed for Open.")
		letter_ui._ask_to_open()
		letter_ui._break_seal()
		_check(SaveManager.get_letter(birthday.id).opened, "Reading a letter should mark it opened.")
		_check(
			_mailbox_has_status(letter_ui, birthday.title, "Opened"),
			"Read letters should be visibly identified as opened."
		)
		_check(
			SaveManager.get_letter(birthday.id).opened_at != "",
			"The opened timestamp should be stored."
		)
		letter_ui._back_from_viewer()
		_check(letter_ui.is_open and not letter_ui.is_viewer_open, "Mailbox viewers should return to the grouped mailbox.")
		SaveManager._load_letters()
		_check(SaveManager.get_letter(birthday.id).opened, "Opened state should persist after reloading the store.")
		var child_arguments: PackedStringArray = [
			"--headless",
			"--path",
			ProjectSettings.globalize_path("res://"),
			"--scene",
			"res://tests/letter_restart_probe.tscn",
			"--",
			birthday.id,
		]
		var child_output: Array = []
		var restart_exit_code: int = OS.execute(
			OS.get_executable_path(), child_arguments, child_output, true
		)
		_check(
			restart_exit_code == 0,
			"A separate Godot process should reload the saved opened letter."
		)

	letter_ui._select_letter(created.id)
	letter_ui._request_delete()
	letter_ui._delete_dialog.confirmed.emit()
	_check(SaveManager.get_letter(created.id) == null, "Confirming deletion should remove the letter.")
	_created_ids.erase(created.id)

	# The pause menu's Letters: titles only, reading only.
	letter_ui.close_ui()
	var letters_button: Button = game.get_node("PauseMenu/CenterContainer/PausePanel/PauseContents/LettersButton")
	letters_button.pressed.emit()
	_check(letter_ui.is_open and letter_ui._titles_panel.visible and not letter_ui._mailbox_panel.visible, "Letters in the pause menu should open the list of titles, not the writing desk.")
	var title_buttons: Array[Node] = letter_ui._titles_list.find_children("Title_*", "Button", false, false)
	_check(not title_buttons.is_empty(), "The Letters list should show the letters' titles.")
	var only_titles: bool = true
	for node: Node in title_buttons:
		var title_button: Button = node
		var letter_for: LetterRecord = SaveManager.get_letter(str(title_button.name).trim_prefix("Title_"))
		if letter_for == null or title_button.text != letter_for.title:
			only_titles = false
	_check(only_titles, "Each line should be just the letter's title.")
	_check(letter_ui._titles_panel.find_children("*", "LineEdit", true, false).is_empty() and letter_ui._titles_panel.find_children("*", "TextEdit", true, false).is_empty(), "The Letters list should have nothing to write in.")
	if not title_buttons.is_empty():
		(title_buttons[0] as Button).pressed.emit()
		_check(letter_ui.is_viewer_open and not letter_ui._viewer_edit_button.visible and not letter_ui._viewer_take_button.visible, "A letter from the list should only be read.")
		_check(letter_ui._viewer_back_button.visible and not letter_ui._viewer_close_button.visible, "A letter from the list offers only Return to letters.")
		letter_ui._back_from_viewer()
		_check(letter_ui._titles_panel.visible and not letter_ui.is_viewer_open, "Back should return to the titles.")
		(title_buttons[0] as Button).pressed.emit()
		UIManager.close_topmost_overlay()
		_check(letter_ui.is_open and letter_ui._titles_panel.visible and not letter_ui.is_viewer_open, "Esc on a letter from the list should return to the titles.")
	letter_ui.close_ui()
	letter_ui.close_ui()
	AppManager.set_paused(true)
	letter_ui.open_mailbox()
	_check(letter_ui.is_open, "The letter manager should also open from the paused game.")
	AppManager.set_paused(false)
	letter_ui.close_ui()

	var envelope: LetterEnvelope = game.get_node("House/Study/LetterEnvelope")
	envelope.letter_id = birthday.id if birthday != null else ""
	envelope._refresh_label()
	_check(envelope.get_prompt_text().begins_with("Read "), "Assigned envelopes should show a contextual read prompt.")
	if birthday != null:
		envelope.interact(controller)
		_check(letter_ui.is_viewer_open, "An assigned physical envelope should open its specific letter.")
		_check(letter_ui._viewer_title.text == birthday.title, "The envelope should display its assigned letter.")
		letter_ui.close_ui()

	await _test_pinning(game, letter_ui)

	for letter_id: String in _created_ids:
		SaveManager.delete_letter(letter_id)
	_created_ids.clear()
	SaveManager.letter_clock_override = ""
	await _finish(game)


func _test_pinning(game: Node, letter_ui: LetterUI) -> void:
	var fridge: LetterBoard = game.get_node("House/Kitchen/FridgeLetters")
	var corkboard: LetterBoard = game.get_node("House/Study/LetterCorkboard")
	_check(fridge != null and corkboard != null, "The fridge and the study corkboard should both be letter boards.")
	var spots: Dictionary = {}
	for board: Node in get_tree().get_nodes_in_group("letter_boards"):
		spots[(board as LetterBoard).spot_id] = true
	for spot: String in ["fridge", "corkboard", "hallway", "bedroom"]:
		_check(spots.has(spot), "The '%s' letter board should exist in the house." % spot)
		_check(SaveManager.get_letter_pin_capacity(spot) > 0, "The '%s' spot should accept letters." % spot)
	if fridge == null or corkboard == null:
		return
	var before_fridge: int = fridge.get_pinned_letter_nodes().size()
	var pinned_ids: Array[String] = []
	for index: int in range(fridge.get_slot_count() + 1):
		var made: Dictionary = SaveManager.create_letter("Fridge note %d" % index, "Body %d" % index, "sad")
		if made.has("record"):
			var record: LetterRecord = made["record"] as LetterRecord
			_created_ids.append(record.id)
			pinned_ids.append(record.id)
	var capacity_left: int = fridge.get_slot_count() - SaveManager.get_letters_pinned_at("fridge").size()
	var pin_errors: int = 0
	for letter_id: String in pinned_ids:
		if SaveManager.set_letter_pin(letter_id, "fridge").has("error"):
			pin_errors += 1
	_check(pin_errors == pinned_ids.size() - capacity_left, "A full fridge should refuse extra letters instead of overlapping them.")
	_check(
		SaveManager.get_letter(pinned_ids[-1]) != null,
		"A letter that could not be pinned must never be deleted."
	)
	_check(
		fridge.get_pinned_letter_nodes().size() == fridge.get_slot_count(),
		"Every pinned fridge letter should appear on the fridge (%d before)." % before_fridge
	)
	# The house may already hold the reader's own fridge letters: use the first
	# test letter that actually went up.
	var note: PinnedLetter = null
	for node: PinnedLetter in fridge.get_pinned_letter_nodes():
		if pinned_ids.has(node.letter_id) and (note == null or pinned_ids.find(node.letter_id) < pinned_ids.find(note.letter_id)):
			note = node
	if note == null and capacity_left == 0:
		# The fridge is full of the reader's own letters: hang a test letter
		# on another board instead.
		for board: Node in get_tree().get_nodes_in_group("letter_boards"):
			var other: LetterBoard = board as LetterBoard
			if other == fridge or SaveManager.set_letter_pin(pinned_ids[0], other.spot_id).has("error"):
				continue
			for node: PinnedLetter in other.get_pinned_letter_nodes():
				if node.letter_id == pinned_ids[0]:
					note = node
			break
	if note != null:
		pinned_ids.erase(note.letter_id)
		pinned_ids.push_front(note.letter_id)
	_check(note != null, "A pinned test letter should be on a board.")
	if note != null:
		var title_label: Label3D = note.get_node("FrontFlap/Title")
		var category_label: Label3D = note.get_node("FrontFlap/Category")
		_check(
			category_label.text == "Open When You're Sad" and title_label.text == SaveManager.get_letter(note.letter_id).title,
			"A pinned letter should show its open-when label and title."
		)
		_check(note.has_node("FrontFlap/WaxSeal"), "Unread pinned letters should carry a wax seal.")
		note.interact(null)
		_check(letter_ui.is_viewer_open, "Interacting with a pinned letter should show it.")
		_check(letter_ui.is_sealed_view, "An unread letter should be shown sealed, not opened.")
		await get_tree().create_timer(1.6, true).timeout
		_check(letter_ui.get_fold_amount() > 0.99, "A sealed letter should stay folded on its own.")
		_check(not SaveManager.get_letter(pinned_ids[0]).opened, "Looking at a sealed letter should not mark it opened.")
		_check(letter_ui._seal_cover.visible and letter_ui._seal_cover_label.text == "Open When You're Sad", "The folded letter should show its open-when text.")
		var open_button: Button = letter_ui.find_child("OpenSealedLetterButton", true, false)
		_check(open_button != null and open_button.visible, "A sealed letter should offer an Open button.")
		open_button.pressed.emit()
		_check(letter_ui._open_confirm.visible, "Open should ask 'are you sure?' first.")
		_check(not SaveManager.get_letter(pinned_ids[0]).opened, "Asking should not open the letter yet.")
		(letter_ui.find_child("CancelOpenButton", true, false) as Button).pressed.emit()
		_check(not letter_ui._open_confirm.visible and letter_ui.is_sealed_view, "Not yet should keep the seal.")
		_check(letter_ui.get_fold_amount() > 0.99, "Not yet should leave the letter folded.")
		open_button.pressed.emit()
		(letter_ui.find_child("ConfirmOpenButton", true, false) as Button).pressed.emit()
		_check(SaveManager.get_letter(pinned_ids[0]).opened, "Confirming should mark the letter opened.")
		_check(not letter_ui.is_sealed_view and not letter_ui._seal_cover.visible, "Confirming should break the seal.")
		await get_tree().create_timer(1.6, true).timeout
		_check(letter_ui.get_fold_amount() < 0.01, "The letter should unfold once opened.")
		letter_ui.close_ui()
		# Already read: it unfolds straight away next time. (Breaking the seal
		# rebuilds the board, so open it by id rather than through the old node.)
		letter_ui.open_letter_viewer(pinned_ids[0])
		_check(not letter_ui.is_sealed_view, "A letter already read should not be sealed again.")
		await get_tree().create_timer(1.6, true).timeout
		_check(letter_ui.get_fold_amount() < 0.01, "A read letter should unfold straight away.")
		letter_ui.close_ui()

	# The desk editor no longer picks a spot: it offers "take it in hand",
	# and the letter is then carried and hung by hand like a photo.
	letter_ui.open_mailbox()
	letter_ui._select_letter(pinned_ids[0])
	var spot_choices: Array[String] = []
	for index: int in range(letter_ui._pin_option.item_count):
		spot_choices.append(str(letter_ui._pin_option.get_item_metadata(index)))
	_check(not spot_choices.has("corkboard") and not spot_choices.has("fridge"), "The editor should not offer fixed pin spots any more.")
	_check(spot_choices.has(LetterUI.HAND_CHOICE), "The editor should offer to take the letter in hand.")
	letter_ui._pin_option.select(spot_choices.find(LetterUI.HAND_CHOICE))
	letter_ui._save_letter()
	var hand_carry: PhotoCarryController = (get_tree().get_first_node_in_group("player") as PlayerController).photo_carry_controller
	_check(hand_carry.is_carrying_letter() and hand_carry.get_carried_id() == pinned_ids[0], "Saving with 'take it in hand' should put the letter in the hands.")
	_check(not letter_ui.is_open, "The editor should close when the letter is taken in hand.")
	_check(SaveManager.get_letter(pinned_ids[0]).pin_spot == "", "A letter taken in hand is off its board.")
	hand_carry.clear_carry()
	# Older letters can still be pinned to a spot (saved data from before).
	SaveManager.set_letter_pin(pinned_ids[0], "corkboard")
	_check(SaveManager.get_letter(pinned_ids[0]).pin_spot == "corkboard", "Letters pinned to a spot should still work.")
	SaveManager._load_letters()
	_check(SaveManager.get_letter(pinned_ids[0]).pin_spot == "corkboard", "Pin spots should persist through reload.")
	var on_corkboard: bool = false
	for node: PinnedLetter in corkboard.get_pinned_letter_nodes():
		on_corkboard = on_corkboard or node.letter_id == pinned_ids[0]
	_check(on_corkboard, "The corkboard should show letters pinned to it.")
	var parsed: LetterRecord = SaveManager._parse_letter_record({
		"id": "x", "title": "t", "body": "b", "created_at": "c", "updated_at": "u",
		"category_id": "sad", "pin_spot": "moon", "pin_slot": 3,
	})
	_check(parsed != null and parsed.pin_spot == "" and parsed.pin_slot == -1, "Unknown pin spots should fall back to the drawer, not drop the letter.")
	for letter_id: String in pinned_ids:
		SaveManager.set_letter_pin(letter_id, "")

	# No date seals any more: the writer's "open when" sentence is a wish, not a lock.
	var wish_result: Dictionary = SaveManager.create_letter("For your birthday", "Happy birthday!", "birthday", "", "", "", "", "Open on your birthday")
	var wish: LetterRecord = wish_result.get("record") as LetterRecord
	_check(wish != null, "A letter with an open-when sentence should save.")
	if wish != null:
		_created_ids.append(wish.id)
		SaveManager.letter_clock_override = "2026-12-04"
		_check(not SaveManager.is_letter_locked(wish), "Birthday letters are not sealed by date any more.")
		_check(SaveManager.get_letter_open_when(wish) == "Open on your birthday", "The envelope should show the writer's sentence.")
		letter_ui.open_letter_viewer(wish.id)
		_check(not letter_ui.is_locked_view, "The letter opens whenever the reader wants.")
		_check(letter_ui._viewer_body.text.contains("Happy birthday"), "The opened letter shows its text.")
		letter_ui.close_ui()
		SaveManager.letter_clock_override = ""
		var reloaded: LetterRecord = SaveManager._parse_letter_record(wish.to_dictionary())
		_check(reloaded != null and reloaded.open_when_text == "Open on your birthday", "The open-when sentence should be saved with the letter.")
		var no_sentence: Dictionary = SaveManager.create_letter("Plain", "Hi", "sad")
		if no_sentence.has("record"):
			_created_ids.append((no_sentence["record"] as LetterRecord).id)
			_check(SaveManager.get_letter_open_when(no_sentence["record"]) == "Open When You're Sad", "Without a sentence the category label is used.")


func _refresh_target(controller: InteractionController) -> void:
	await get_tree().physics_frame
	controller._process(0.0)


func _interact_key() -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	return event


func _has_category(categories: Array[Dictionary], category_id: String) -> bool:
	for category: Dictionary in categories:
		if str(category.get("id", "")) == category_id:
			return true
	return false


func _mailbox_has_status(letter_ui: LetterUI, title: String, status: String) -> bool:
	for child: Node in letter_ui._letter_list.get_children():
		if child is Button:
			var button: Button = child as Button
			if button.text.begins_with(title + "\n") and button.text.ends_with(status):
				return true
	return false


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)


func _finish(game: Node) -> void:
	for letter_id: String in _created_ids:
		SaveManager.delete_letter(letter_id)
	_created_ids.clear()
	await get_tree().process_frame
	game.queue_free()
	await get_tree().process_frame
	_restore_file(SaveManager.LETTER_DATA_FILE, _letter_file_snapshot)
	_restore_file(SaveManager.LETTER_DATA_FILE + ".bak", _letter_backup_snapshot)
	SaveManager._load_letters()
	if _failures.is_empty():
		print("Local letter system tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Local letter system tests failed with %d error(s)." % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _snapshot_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "readable": true, "text": ""}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"exists": true, "readable": false, "text": ""}
	var text: String = file.get_as_text()
	file.close()
	return {"exists": true, "readable": true, "text": text}


func _restore_file(path: String, snapshot: Dictionary) -> void:
	if not bool(snapshot.get("readable", false)):
		return
	if not bool(snapshot.get("exists", false)):
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_failures.append("Could not restore a local letter file after testing.")
		return
	file.store_string(str(snapshot["text"]))
	file.flush()
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		_failures.append("Could not finish restoring a local letter file after testing.")
