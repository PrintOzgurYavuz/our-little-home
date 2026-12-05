extends Node
## Live end-to-end sync check against a real Supabase project, using the two
## throw-away test accounts from tools/live_backend_check.py. Not part of the
## normal test suite (needs the network and real accounts).
##
## Run: godot --headless --path . --scene res://tools/live_sync_probe.tscn -- <accounts.json>
##
## It only touches the test accounts' own home and its local folder
## user://homes/<that home>/, which it wipes between steps to act like a second
## computer. The device home and any other home are never touched.

var _failures: int = 0
var _home_id: String = ""


const PROBE_PLACEMENT: Dictionary = {
	"surface_id": "villa.floor0.wall.00.segment.00.side_0",
	"position": [0.25, 0.1, 0.006],
	"rotation": [0.0, 0.0, 0.1],
	"scale": [1.0, 1.0, 1.0],
}


func _ready() -> void:
	SessionManager.session_restore_enabled = false
	SyncManager.automatic = false
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		_finish("Pass the accounts JSON path after --.")
		return
	var accounts: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	if not accounts is Dictionary:
		_finish("Could not read the accounts file.")
		return
	await get_tree().process_frame

	# --- Sign-in and sign-up messages say why they were refused ------------
	var wrong: Dictionary = await SessionManager.sign_in(str(accounts["a"]["email"]), "definitely-wrong-password", false)
	_check(not bool(wrong.get("ok", true)) and str(wrong.get("error", "")).contains("no account matches"), "wrong password explains itself (%s)" % wrong.get("error", ""))
	var taken: Dictionary = await SessionManager.register_account(str(accounts["a"]["email"]), "another-password-123", "Probe", false)
	_check(not bool(taken.get("ok", true)) and str(taken.get("error", "")).contains("already exists"), "existing email explains itself (%s)" % taken.get("error", ""))
	var short: Dictionary = await SessionManager.register_account("someone@example.com", "abc", "Probe", false)
	_check(str(short.get("error", "")).contains("too short"), "short password explains itself (%s)" % short.get("error", ""))

	# --- Computer 1: A adds a photo memory and a letter ---------------------
	await _sign_in(accounts["a"])
	if _home_id == "":
		_finish("Test account A has no home.")
		return
	_wipe_home_folder()
	SaveManager.set_active_home(_home_id)
	SyncManager.start(_home_id)
	await _wait_sync()
	_check(SyncManager.status == "idle", "A: first sync finishes (status %s %s)" % [SyncManager.status, SyncManager.detail])

	var image_path: String = "user://probe_photo.png"
	var image: Image = Image.create(64, 48, false, Image.FORMAT_RGB8)
	image.fill(Color(0.85, 0.4, 0.5))
	image.save_png(image_path)
	var stamp: String = str(Time.get_unix_time_from_system())
	var memory_result: Dictionary = SaveManager.create_memory("Probe photo " + stamp, "from A", "Test", 0, "", image_path)
	_check(memory_result.has("record"), "A: memory with photo created locally")
	var memory_id: String = (memory_result["record"] as MemoryRecord).id if memory_result.has("record") else ""
	var letter_result: Dictionary = SaveManager.create_letter("Probe letter " + stamp, "Dear B", "regular", "A", "B", "", "", "Open when you test")
	_check(letter_result.has("record"), "A: letter created locally")
	var letter_id: String = (letter_result["record"] as LetterRecord).id if letter_result.has("record") else ""
	SaveManager.set_letter_pin(letter_id, "fridge")
	# Furnish, Decorate and material choices.
	var assets: Array = SaveManager.ASSET_CATALOG.all_ids()
	var asset_a: String = str(assets[0])
	var asset_b: String = str(assets[1])
	SaveManager.FINISH_LIBRARY.ensure_loaded()
	var wall_id: String = str(SaveManager.FINISH_LIBRARY.walls()[0]["id"])
	SaveManager.MATERIAL_LIBRARY.ensure_loaded()
	var material_id: String = str(SaveManager.MATERIAL_LIBRARY.all_materials()[0]["id"])
	_check(SaveManager.set_furniture_choice("sofa", asset_a) == "", "A: furniture choice saved locally")
	_check(SaveManager.set_room_finish("living", wall_id, "") == "", "A: room finish saved locally")
	_check(SaveManager.set_object_materials("sofa:" + asset_a, asset_a, {"body": material_id}) == "", "A: object materials saved locally")
	_check(SyncManager.pending_count >= 2, "A: changes are counted as waiting (%d)" % SyncManager.pending_count)
	await _wait_sync()
	_check(SyncManager.status == "idle" and SyncManager.pending_count == 0, "A: changes sent (status %s, waiting %d, %s)" % [SyncManager.status, SyncManager.pending_count, SyncManager.detail])
	_check(not SyncManager.choices_unavailable, "A: the server has the choice functions")
	SyncManager.stop()
	await SessionManager.sign_out()

	# --- Computer 2: B starts with an empty folder and gets everything -------
	_wipe_home_folder()
	await _sign_in(accounts["b"])
	_check(SessionManager.get_shared_homes().size() >= 2, "B sees both of B's shared homes (%d)" % SessionManager.get_shared_homes().size())
	SaveManager.set_active_home("")
	SaveManager.set_active_home(_home_id)
	SyncManager.start(_home_id)
	await _wait_sync()
	var pulled: MemoryRecord = SaveManager.get_memory(memory_id)
	_check(pulled != null and pulled.title == "Probe photo " + stamp, "B: sees A's memory")
	_check(pulled != null and SaveManager.load_memory_image(pulled) != null, "B: A's photo was downloaded and loads")
	var pulled_letter: LetterRecord = SaveManager.get_letter(letter_id)
	_check(pulled_letter != null and pulled_letter.open_when_text == "Open when you test" and pulled_letter.pin_spot == "fridge", "B: sees A's letter on the fridge with its sentence")
	_check(pulled_letter != null and not SaveManager.is_letter_editable_by_me(pulled_letter), "B: A's letter words are read-only for B")
	_check(SaveManager.update_letter(letter_id, "hacked", "hacked", "regular", "", "").has("error"), "B: changing A's words is refused locally")
	_check(SaveManager.get_furniture_choice("sofa") == asset_a, "B: sees A's sofa choice")
	_check(SaveManager.get_room_finish("living")["wall"] == wall_id, "B: sees A's living-room wall")
	_check(SaveManager.get_object_materials("sofa:" + asset_a).get("body", "") == material_id, "B: sees A's sofa material")
	SaveManager.set_furniture_choice("sofa", asset_b)
	# B edits the memory, moves and reads the letter.
	SaveManager.update_memory(memory_id, "Probe photo " + stamp + " (B)", "edited by B", "Test", 0, "", "")
	# B hangs A's letter on a wall (no house is loaded here, so set it directly).
	var to_hang: LetterRecord = SaveManager.get_letter(letter_id)
	if to_hang != null:
		to_hang.pin_spot = ""
		to_hang.pin_slot = -1
		to_hang.placement = PROBE_PLACEMENT.duplicate(true)
		SaveManager._write_letters()
		SaveManager.letters_changed.emit()
	SaveManager.mark_letter_opened(letter_id)
	await _wait_sync()
	_check(SyncManager.status == "idle" and SyncManager.pending_count == 0, "B: edits sent (status %s, %s)" % [SyncManager.status, SyncManager.detail])
	SyncManager.stop()
	await SessionManager.sign_out()

	# --- Back on computer 1 (fresh folder): A sees B's changes ---------------
	_wipe_home_folder()
	await _sign_in(accounts["a"])
	SaveManager.set_active_home("")
	SaveManager.set_active_home(_home_id)
	SyncManager.start(_home_id)
	await _wait_sync()
	var edited: MemoryRecord = SaveManager.get_memory(memory_id)
	_check(edited != null and edited.description == "edited by B", "A: sees B's edit")
	_check(SaveManager.get_furniture_choice("sofa") == asset_b, "A: sees B's sofa change")
	SaveManager.set_furniture_choice("sofa", "")
	SaveManager.set_room_finish("living", "", "")
	SaveManager.set_object_materials("sofa:" + asset_a, asset_a, {})
	var moved: LetterRecord = SaveManager.get_letter(letter_id)
	_check(
		moved != null and moved.pin_spot == "" and JSON.stringify(moved.placement, "", true) == JSON.stringify(PROBE_PLACEMENT, "", true),
		"A: sees the letter B hung on the wall (%s)" % (str(moved.placement) if moved != null else "missing")
	)
	_check(moved != null and not moved.opened, "A: B's reading does not mark it read for A")
	# A, the writer, puts it back in the drawer: the wall place is cleared on the server.
	SaveManager.set_letter_pin(letter_id, "")
	await _wait_sync()
	SyncManager.stop()
	_wipe_home_folder()
	SaveManager.set_active_home("")
	SaveManager.set_active_home(_home_id)
	SyncManager.start(_home_id)
	await _wait_sync()
	var drawer: LetterRecord = SaveManager.get_letter(letter_id)
	_check(drawer != null and drawer.placement.is_empty() and drawer.pin_spot == "", "A: the letter is back in the drawer after a fresh download")
	_check(
		SaveManager.get_all_furniture_choices().is_empty() and SaveManager.get_room_finishes().is_empty() and SaveManager.get_all_object_materials().is_empty(),
		"A: back-to-original choices stay original after a fresh download"
	)
	# A deletes both; they disappear from the server copy too.
	SaveManager.delete_memory(memory_id)
	SaveManager.delete_letter(letter_id)
	await _wait_sync()
	_check(SyncManager.status == "idle" and SyncManager.pending_count == 0, "A: deletes sent")
	SyncManager.stop()
	_wipe_home_folder()
	SaveManager.set_active_home("")
	SaveManager.set_active_home(_home_id)
	SyncManager.start(_home_id)
	await _wait_sync()
	_check(SaveManager.get_memory(memory_id) == null and SaveManager.get_letter(letter_id) == null, "A: deleted items stay deleted after a fresh download")
	SyncManager.stop()
	SaveManager.set_active_home("")
	_wipe_home_folder()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(image_path))
	await SessionManager.sign_out()
	_finish("")


func _sign_in(credentials: Dictionary) -> void:
	var result: Dictionary = await SessionManager.sign_in(str(credentials["email"]), str(credentials["password"]), false)
	_check(bool(result.get("ok", false)), "sign in %s" % str(credentials["email"]).get_slice("@", 0))
	await SessionManager.refresh_home()
	# The two-person test home is the one named "Test home A".
	_home_id = ""
	for home: Dictionary in SessionManager.get_shared_homes():
		if str(home.get("name", "")) == "Test home A":
			_home_id = str(home["home_id"])


func _wait_sync() -> void:
	await SyncManager.sync_now()
	while SyncManager.is_running():
		await get_tree().process_frame


func _wipe_home_folder() -> void:
	if not SaveManager.is_valid_home_id(_home_id):
		return
	SaveManager.set_active_home("")
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(_home_id))
	_remove_tree(folder)


func _remove_tree(path: String) -> void:
	var directory: DirAccess = DirAccess.open(path)
	if directory == null:
		return
	for sub: String in directory.get_directories():
		_remove_tree(path.path_join(sub))
	for file_name: String in directory.get_files():
		DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(path)


func _check(condition: bool, message: String) -> void:
	print(("PASS " if condition else "FAIL ") + message)
	if not condition:
		_failures += 1


func _finish(error: String) -> void:
	if error != "":
		print("FAIL " + error)
		_failures += 1
	print("%d failure(s)" % _failures)
	get_tree().quit(1 if _failures > 0 else 0)
