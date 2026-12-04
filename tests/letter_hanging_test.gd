extends Node

## Letters can be carried and hung like photos: taped on a wall, pinned on a
## corkboard, moved back to a pin spot or the drawer. Runs in a throwaway
## home folder so the real letters and photos are never touched.

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const TEST_HOME_ID: String = "0e7700aa-1e77-4e77-8e77-1e771e771e77"

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	_remove_test_home()
	var home_error: String = SaveManager.set_active_home(TEST_HOME_ID)
	_check(home_error == "", "The throwaway home should open: %s" % home_error)
	SaveManager.current_user_id = ""
	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var player: PlayerController = game.get_node("Player")
	var interactor: InteractionController = player.get_node("Camera3D/InteractionController")
	var carry: PhotoCarryController = player.photo_carry_controller
	var category_id: String = str(SaveManager.get_letter_categories()[0]["id"])

	var first: LetterRecord = SaveManager.create_letter("Hang me", "A letter for the wall.", category_id, "", "", "", "", "Open when you miss me")["record"]
	var second: LetterRecord = SaveManager.create_letter("Second", "Another letter.", category_id)["record"]
	_check(first != null and second != null, "Test letters should be created.")
	if first == null or second == null:
		await _finish(game)
		return

	# --- Taped on a plain wall ---------------------------------------------
	var wall: PhotoPlacementSurface = null
	var wall_point: Vector3 = Vector3.ZERO
	_check(not carry.start_letter_carry(first.id).has("error"), "A letter should start carrying.")
	_check(carry.is_carrying_letter() and carry.get_carried_id() == first.id, "The carried id should be the letter.")
	_check(carry.start_carry("memory_anything").has("error"), "Hands full: a photo cannot be picked up as well.")
	for surface: PhotoPlacementSurface in _surfaces():
		if not surface._boards_on_face().is_empty():
			continue
		var point: Vector3 = _free_point(surface, first.id)
		if point != Vector3.INF:
			wall = surface
			wall_point = point
			break
	_check(wall != null, "Some plain wall should have room for a letter.")
	if wall == null:
		await _finish(game)
		return
	_check(wall.get_prompt_text() == "Hang letter", "The prompt should say Hang letter, got '%s'." % wall.get_prompt_text())
	_check(carry.update_placement_preview(wall, wall_point) == "", "The preview should accept a free spot.")
	wall.interact_at(interactor, wall_point)
	first = SaveManager.get_letter(first.id)
	_check(not first.placement.is_empty() and str(first.placement["surface_id"]) == wall.surface_id, "The letter should be saved on the wall.")
	_check(first.pin_spot == "" and first.pin_slot == -1, "A hung letter is not in a pin spot.")
	_check(not carry.is_carrying(), "Hanging the letter should empty the hands.")
	var hung: Node = wall.get_node_or_null("HungLetter_%s" % first.id)
	_check(hung is PinnedLetter, "The wall should show the hung letter.")
	if hung is PinnedLetter:
		_check(hung.get_node_or_null("Tape") != null and hung.get_node_or_null("Pin") == null, "A letter on a bare wall should be taped, not pinned.")
		_check((hung as PinnedLetter).collision_layer != 0, "A hung letter can be clicked to open it.")

	# Another letter cannot go on top of it.
	_check(not carry.start_letter_carry(second.id).has("error"), "The second letter should start carrying.")
	var overlap_error: String = wall.update_preview_error(wall_point, second.id)
	_check(overlap_error == "A letter already hangs there.", "Overlapping letters should be refused, got '%s'." % overlap_error)
	carry.clear_carry()

	# --- Pinned on a corkboard ----------------------------------------------
	var board_surface: PhotoPlacementSurface = null
	var board_point: Vector3 = Vector3.INF
	for surface: PhotoPlacementSurface in _surfaces():
		for entry: Dictionary in surface._boards_on_face():
			var board: LetterBoard = entry["board"]
			var center: Vector3 = entry["center"]
			var inner: Vector2 = entry["inner"]
			# Try spots on the cork away from fixed pinned letters.
			for fx: float in [-0.3, 0.0, 0.3]:
				for fy: float in [-0.3, 0.0, 0.3]:
					var local: Vector3 = Vector3(center.x + inner.x * fx, center.y + inner.y * fy, 0.0)
					var world: Vector3 = surface.to_global(local)
					if surface.update_preview_error(world, second.id) == "":
						board_surface = surface
						board_point = world
						break
				if board_surface != null:
					break
			if board_surface != null or board == null:
				break
		if board_surface != null:
			break
	_check(board_surface != null, "Some corkboard should have room for a letter.")
	if board_surface != null:
		_check(not carry.start_letter_carry(second.id).has("error"), "The second letter should start carrying again.")
		board_surface.interact_at(interactor, board_point)
		second = SaveManager.get_letter(second.id)
		_check(not second.placement.is_empty(), "The letter should be saved on the corkboard.")
		_check(float(second.placement["position"][2]) > PhotoPlacementSurface.PINNED_PHOTO_MIN_Z, "A letter on a board sits on the cork.")
		var pinned: Node = board_surface.get_node_or_null("HungLetter_%s" % second.id)
		_check(pinned is PinnedLetter and pinned.get_node_or_null("Pin") != null, "A letter on a corkboard should get a pin.")
		# Owner's rule: the pin stays in the cork, the sheet may hang over the
		# frame, and then it lies in front of the frame (never under it).
		var entry: Dictionary = board_surface._boards_on_face()[0]
		var center: Vector3 = entry["center"]
		var inner: Vector2 = entry["inner"]
		var overhang_ok: bool = false
		for spot: Vector3 in [
			Vector3(center.x + inner.x - 0.03, center.y, 0.0),
			Vector3(center.x - inner.x + 0.03, center.y, 0.0),
			Vector3(center.x, center.y - inner.y + 0.02, 0.0),
		]:
			var spot_world: Vector3 = board_surface.to_global(spot)
			if board_surface.update_preview_error(spot_world, second.id) != "":
				continue
			var spot_placement: Dictionary = board_surface.placement_from_world_position(spot_world, 0.0, second.id)
			overhang_ok = float(spot_placement["position"][2]) >= center.z + PhotoPlacementSurface.BOARD_OVERHANG_Z - 0.0001
			break
		_check(overhang_ok, "A letter may hang over the board edge when its pin is in the cork, lying in front of the frame.")
		var pin_out: Vector3 = board_surface.to_global(Vector3(center.x + inner.x + 0.03, center.y, 0.0))
		var pin_out_error: String = board_surface.update_preview_error(pin_out, second.id)
		_check(pin_out_error.begins_with("The pin must go into the cork"), "A pin outside the cork is refused, got '%s'." % pin_out_error)

	# --- Saved, synced, reloaded ------------------------------------------------
	var payload: Dictionary = SyncManager._letter_payload(first)
	_check(payload.get("placement", {}) == first.placement, "The sync payload should carry the placement.")
	var hash_before: String = SyncManager._letter_hash(first)
	SaveManager.set_active_home("")
	SaveManager.set_active_home(TEST_HOME_ID)
	var reloaded: LetterRecord = SaveManager.get_letter(first.id)
	_check(reloaded != null and JSON.stringify(reloaded.placement, "", true) == JSON.stringify(first.placement, "", true), "The wall place should survive a restart.")
	if reloaded != null:
		_check(SyncManager._letter_hash(reloaded) == hash_before, "Reloading should not look like a change to sync.")

	# --- Moving it to a pin spot or the drawer -----------------------------------
	var pin_result: Dictionary = SaveManager.set_letter_pin(first.id, "fridge")
	first = SaveManager.get_letter(first.id)
	_check(not pin_result.has("error") and first.pin_spot == "fridge" and first.placement.is_empty(), "Pinning to the fridge takes it off the wall.")
	await get_tree().process_frame
	var old_node: Node = wall.get_node_or_null("HungLetter_%s" % first.id)
	_check(old_node == null or old_node.is_queued_for_deletion(), "The wall should no longer show the moved letter.")
	SaveManager.set_letter_pin(second.id, "")
	_check(SaveManager.get_letter(second.id).placement.is_empty(), "Putting it in the drawer takes it off the board.")

	# --- From the letter viewer ---------------------------------------------------
	var letter_ui: LetterUI = game.get_node("LetterUI")
	UIManager.open_letter_viewer(first.id)
	_check(letter_ui._viewer_take_button.visible and letter_ui._viewer_drawer_button.visible, "A pinned letter can be taken or put away from the viewer.")
	letter_ui._take_viewed_letter()
	_check(carry.is_carrying_letter() and SaveManager.get_letter(first.id).pin_spot == "", "Taking it from the viewer puts it in the hands.")
	_check(not letter_ui.is_open, "The viewer closes when the letter is taken.")
	wall.interact_at(interactor, wall_point)
	_check(not SaveManager.get_letter(first.id).placement.is_empty(), "The taken letter can be hung again.")
	# Editing its words keeps it hanging.
	letter_ui._select_letter(first.id)
	_check(letter_ui._selected_pin_spot() == LetterUI.HANGING_CHOICE, "The editor should offer to leave it hanging.")
	letter_ui._save_letter()
	_check(not SaveManager.get_letter(first.id).placement.is_empty(), "Saving the words should not take it down.")
	letter_ui._new_letter()
	_check(letter_ui._pin_option.item_count == LetterUI.PIN_CHOICES.size(), "A new letter has no 'leave it hanging' choice.")
	letter_ui.close_ui()

	# --- Fridge doors: held by a magnet -------------------------------------
	var fridge_doors: Array[PhotoPlacementSurface] = []
	for surface: PhotoPlacementSurface in _surfaces():
		if surface.surface_id.begins_with("villa.fridge.door."):
			fridge_doors.append(surface)
	_check(fridge_doors.size() == 2, "Both fridge doors should take photos and letters, found %d." % fridge_doors.size())
	if not fridge_doors.is_empty():
		var door: PhotoPlacementSurface = fridge_doors[0]
		_check(door.is_magnetic(), "A fridge door holds things with magnets.")
		_check(not carry.start_letter_carry(second.id).has("error"), "The second letter should start carrying.")
		var door_point: Vector3 = _free_point(door, second.id)
		_check(door_point != Vector3.INF, "The fridge door should have room for a letter.")
		if door_point != Vector3.INF:
			door.interact_at(interactor, door_point)
			var on_fridge: LetterRecord = SaveManager.get_letter(second.id)
			_check(str(on_fridge.placement.get("surface_id", "")) == door.surface_id, "The letter should be saved on the fridge door.")
			var fridge_note: Node = door.get_node_or_null("HungLetter_%s" % second.id)
			_check(fridge_note is PinnedLetter and fridge_note.get_node_or_null("Magnet") != null, "A letter on the fridge should be held by a magnet.")
		carry.clear_carry()

	await _finish(game)


func _surfaces() -> Array[PhotoPlacementSurface]:
	var result: Array[PhotoPlacementSurface] = []
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		if node is PhotoPlacementSurface:
			result.append(node as PhotoPlacementSurface)
	return result


func _free_point(surface: PhotoPlacementSurface, item_id: String) -> Vector3:
	for fx: float in [0.0, -0.25, 0.25]:
		for fy: float in [0.0, 0.2, -0.2]:
			var local: Vector3 = Vector3(surface.usable_size.x * fx, surface.usable_size.y * fy, 0.0)
			var world: Vector3 = surface.to_global(local)
			if surface.update_preview_error(world, item_id) == "":
				return world
	return Vector3.INF


func _finish(game: Node) -> void:
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	_remove_test_home()
	if _failures.is_empty():
		print("Letter hanging tests passed.")
		get_tree().quit(0)
	else:
		for failure: String in _failures:
			push_error(failure)
		get_tree().quit(1)


func _remove_test_home() -> void:
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(TEST_HOME_ID))
	if not DirAccess.dir_exists_absolute(folder):
		return
	for sub: String in ["media", ""]:
		var path: String = folder.path_join(sub) if sub != "" else folder
		for file_name: String in DirAccess.get_files_at(path):
			DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(folder.path_join("media"))
	DirAccess.remove_absolute(folder)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
