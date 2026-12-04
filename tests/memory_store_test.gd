extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []
var _memory_file_snapshot: Dictionary
var _memory_backup_snapshot: Dictionary
var _memory_temp_snapshot: Dictionary


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting local memory persistence tests.")
	_memory_file_snapshot = _snapshot_file(SaveManager.DATA_FILE)
	_memory_backup_snapshot = _snapshot_file(SaveManager.DATA_FILE + ".bak")
	_memory_temp_snapshot = _snapshot_file(SaveManager.DATA_FILE + ".tmp")
	if (
		not bool(_memory_file_snapshot["readable"])
		or not bool(_memory_backup_snapshot["readable"])
		or not bool(_memory_temp_snapshot["readable"])
	):
		push_error("Could not preserve the local memory store before testing; aborting without changes.")
		get_tree().quit(1)
		return
	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	preload("res://tests/test_frame_fixture.gd").add_living_room_frames(game)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var invalid_result: Dictionary = SaveManager.create_memory(
		"   ", "Should fail", "", 0, "", ""
	)
	_check(invalid_result.has("error"), "An empty title must be rejected.")

	var frames: Array[Node] = get_tree().get_nodes_in_group("photo_frames")
	_check(frames.size() >= 2, "At least two reusable photo frames should be present.")
	if frames.size() < 2:
		await _finish(game)
		return
	var available_frame_ids: Array[String] = []
	for frame_node: Node in frames:
		var candidate_frame_id: String = str(frame_node.get("frame_id"))
		if (
			candidate_frame_id != ""
			and not available_frame_ids.has(candidate_frame_id)
			and SaveManager.get_memory_for_frame(candidate_frame_id) == null
		):
			available_frame_ids.append(candidate_frame_id)
	_check(
		available_frame_ids.size() >= 2,
		"At least two unique, unoccupied photo frames should be available for the test."
	)
	if available_frame_ids.size() < 2:
		await _finish(game)
		return
	var frame_id: String = available_frame_ids[0]
	var second_frame_id: String = available_frame_ids[1]
	var source_image_path: String = "user://cache/memory_store_test.png"
	var cache_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("user://cache")
	)
	_check(cache_error == OK, "The temporary image directory should be available.")
	var source_image: Image = Image.create(16, 12, false, Image.FORMAT_RGBA8)
	source_image.fill(Color(0.82, 0.47, 0.28, 1.0))
	var image_error: Error = source_image.save_png(source_image_path)
	_check(image_error == OK, "A temporary test photo should be created.")
	if image_error != OK:
		await _finish(game)
		return

	var create_result: Dictionary = SaveManager.create_memory(
		"Test memory",
		"A local persistence check.",
		"Testing",
		900000,
		frame_id,
		ProjectSettings.globalize_path(source_image_path)
	)
	if create_result.has("error"):
		_check(false, "Creating a memory failed: %s" % create_result["error"])
		await _finish(game)
		return
	var created: MemoryRecord = create_result["record"] as MemoryRecord
	_check(created.id.begins_with("memory_"), "New records should receive a stable ID.")
	_check(created.created_at != "" and created.updated_at != "", "New records should have timestamps.")
	_check(created.image_ref.begins_with("local://"), "Image references should be portable local URIs.")
	_check(not created.image_ref.contains(ProjectSettings.globalize_path(source_image_path)), "Image references must not store device paths.")
	var stored_image_path: String = SaveManager.MEDIA_DIRECTORY.path_join(
		created.image_ref.trim_prefix("local://")
	)
	_check(FileAccess.file_exists(stored_image_path), "The chosen image should be copied to managed storage.")
	_check(SaveManager.get_memory_for_frame(frame_id).id == created.id, "The frame should resolve its assigned memory.")
	var cached_image: ImageTexture = SaveManager.load_memory_image(created)
	_check(cached_image != null, "A copied image should load for display.")
	_check(
		SaveManager.load_memory_image(created) == cached_image,
		"Repeated photo views should reuse the bounded image cache."
	)
	var player: PlayerController = game.get_node("Player")
	var carry_controller: PhotoCarryController = player.photo_carry_controller
	var memory_before_carry: Dictionary = created.to_dictionary()
	var start_carry_result: Dictionary = carry_controller.start_carry(created.id)
	_check(not start_carry_result.has("error"), "A valid memory should start carrying.")
	_check(
		carry_controller.is_carrying() and carry_controller.carried_memory_id == created.id,
		"The carry controller should retain the memory ID."
	)
	_check(
		carry_controller.has_loaded_texture() and not carry_controller.is_placeholder_visible(),
		"A readable photo should render on the physical Polaroid."
	)
	var carried_photo: PolaroidPhoto = carry_controller.get_child(0) as PolaroidPhoto
	var carried_quad: QuadMesh = carried_photo.get_node("Photograph").mesh as QuadMesh
	_check(
		is_equal_approx(carried_quad.size.x / carried_quad.size.y, 16.0 / 12.0),
		"The carried photo must preserve its source aspect ratio."
	)
	_check(
		player.is_physics_processing(),
		"Carrying a photo must not disable player movement processing."
	)
	_check(
		carried_photo.find_children("*", "CollisionObject3D", true, false).is_empty(),
		"The held Polaroid must not add collision objects to the interaction ray path."
	)
	_check(
		carry_controller.start_carry(created.id).has("error")
		and carry_controller.start_carry("memory_missing_carry_test").has("error"),
		"Carrying a second photo or a missing memory ID must be rejected."
	)
	_check(
		SaveManager.get_memory(created.id).to_dictionary() == memory_before_carry,
		"Starting carry must not modify the source memory record."
	)
	carry_controller.clear_carry()
	_check(
		not carry_controller.is_carrying() and not carried_photo.visible,
		"Clearing carry must clear its ID and hide the Polaroid."
	)

	var placement_memory_result: Dictionary = SaveManager.create_memory(
		"Placement test memory", "Keeps another frame occupied.", "Test category", 900001, "", ""
	)
	if placement_memory_result.has("error"):
		_check(false, "Could not create an unplaced placement test memory.")
		await _finish(game)
		return
	var placement_memory: MemoryRecord = placement_memory_result["record"] as MemoryRecord
	var missing_image_ref: String = placement_memory.image_ref
	placement_memory.image_ref = "local://memory_missing_carry_texture_test.png"
	var missing_texture_result: Dictionary = carry_controller.start_carry(placement_memory.id)
	_check(
		not missing_texture_result.has("error")
		and carry_controller.is_carrying()
		and carry_controller.is_placeholder_visible(),
		"A memory with an unavailable image should display the neutral Polaroid placeholder."
	)
	carry_controller.clear_carry()
	placement_memory.image_ref = missing_image_ref
	var unreadable_image_path: String = SaveManager.MEDIA_DIRECTORY.path_join(
		"memory_unreadable_carry_texture_test.png"
	)
	var unreadable_image: FileAccess = FileAccess.open(unreadable_image_path, FileAccess.WRITE)
	_check(unreadable_image != null, "Could not create an unreadable image fixture.")
	if unreadable_image != null:
		unreadable_image.store_string("not a valid image")
		unreadable_image.close()
	placement_memory.image_ref = "local://memory_unreadable_carry_texture_test.png"
	var unreadable_texture_result: Dictionary = carry_controller.start_carry(placement_memory.id)
	_check(
		not unreadable_texture_result.has("error")
		and carry_controller.is_placeholder_visible(),
		"An unreadable image should display the neutral Polaroid placeholder."
	)
	carry_controller.clear_carry()
	placement_memory.image_ref = missing_image_ref
	if FileAccess.file_exists(unreadable_image_path):
		var unreadable_remove_error: Error = DirAccess.remove_absolute(
			ProjectSettings.globalize_path(unreadable_image_path)
		)
		_check(unreadable_remove_error == OK, "Could not remove the unreadable image fixture.")
	var image_count_before_placement: int = _media_file_count()
	var original_metadata: Dictionary = created.to_dictionary()
	_check(
		SaveManager.assign_memory_to_frame("memory_missing_placement_test", frame_id).has("error"),
		"Assignment should reject an unknown memory ID."
	)
	_check(
		SaveManager.unassign_memory_from_frame("memory_missing_placement_test").has("error"),
		"Unassignment should reject an unknown memory ID."
	)
	_check(
		SaveManager.move_memory_to_frame("memory_missing_placement_test", frame_id).has("error"),
		"Moving should reject an unknown memory ID."
	)
	_check(
		SaveManager.assign_memory_to_frame(placement_memory.id, "").has("error")
		and SaveManager.assign_memory_to_frame(placement_memory.id, "missing_frame").has("error"),
		"Assignment should reject empty and unknown frame IDs."
	)
	_check(
		SaveManager.move_memory_to_frame(created.id, "").has("error")
		and SaveManager.move_memory_to_frame(created.id, "missing_frame").has("error"),
		"Moving should reject empty and unknown frame IDs."
	)
	var unassign_result: Dictionary = SaveManager.unassign_memory_from_frame(created.id)
	_check(not unassign_result.has("error"), "An assigned memory should be unassignable.")
	_check(SaveManager.get_memory(created.id) != null, "Unassigning must retain the memory record.")
	_check(FileAccess.file_exists(stored_image_path), "Unassigning must retain the copied image.")
	_check(
		SaveManager.assign_memory_to_frame(created.id, frame_id).has("record"),
		"An unplaced memory should assign to an empty frame."
	)
	_check(
		SaveManager.assign_memory_to_frame(placement_memory.id, frame_id).has("error"),
		"An occupied frame must reject another memory."
	)
	_check(
		SaveManager.move_memory_to_frame(created.id, second_frame_id).has("record"),
		"A memory should move from its frame to another empty frame."
	)
	_check(
		SaveManager.assign_memory_to_frame(placement_memory.id, frame_id).has("record"),
		"A second memory should be assignable to the newly empty frame."
	)
	_check(
		SaveManager.move_memory_to_frame(placement_memory.id, second_frame_id).has("error"),
		"A move must reject an occupied destination."
	)
	var moved_record: MemoryRecord = SaveManager.get_memory(created.id)
	_check(moved_record.frame_id == second_frame_id, "The moved frame ID should be retained.")
	for field: String in [
		"id", "title", "description", "image_ref", "created_at", "category", "display_order",
	]:
		_check(
			moved_record.to_dictionary()[field] == original_metadata[field],
			"Placement changes must preserve memory field '%s'." % field
		)
	_check(
		FileAccess.file_exists(stored_image_path) and _media_file_count() == image_count_before_placement,
		"Placement changes must not copy or delete image files."
	)
	_check(
		SaveManager.unassign_memory_from_frame(placement_memory.id).has("record"),
		"The second memory should be unassigned before testing a failed save."
	)
	var moved_updated_at: String = moved_record.updated_at
	_test_failed_placement_save(created.id, frame_id, second_frame_id, moved_updated_at, stored_image_path)
	SaveManager._load_memories()
	created = SaveManager.get_memory(created.id)
	_check(
		created != null and created.frame_id == second_frame_id,
		"The moved frame assignment should persist after reloading the store."
	)
	if created == null:
		await _finish(game)
		return
	_check(
		created.image_ref == original_metadata["image_ref"],
		"Reloading should preserve the existing image reference."
	)

	var old_created_at: String = created.created_at
	var update_result: Dictionary = SaveManager.update_memory(
		created.id,
		"Edited test memory",
		"Edited locally.",
		"Home",
		900000,
		frame_id,
		""
	)
	_check(not update_result.has("error"), "Editing an existing memory should succeed.")
	SaveManager._load_memories()
	var reloaded: MemoryRecord = SaveManager.get_memory(created.id)
	_check(reloaded != null, "Saved data should survive reloading the JSON store.")
	if reloaded != null:
		_check(reloaded.title == "Edited test memory", "The edited title should persist.")
		_check(reloaded.description == "Edited locally.", "The edited description should persist.")
		_check(reloaded.created_at == old_created_at, "Editing should preserve the creation date.")
		_check(reloaded.updated_at != "", "The updated date should be present.")
		var missing_image_record: MemoryRecord = MemoryRecord.new({
			"id": "memory_missing_test",
			"title": "Missing image test",
			"image_ref": "local://memory_missing_image_test.png",
		})
		_check(
			SaveManager.load_memory_image(missing_image_record) == null,
			"Missing media should return no texture instead of crashing."
		)

	var delete_result: Dictionary = SaveManager.delete_memory(created.id)
	_check(not delete_result.has("error"), "Deleting the test memory should succeed.")
	var placement_delete_result: Dictionary = SaveManager.delete_memory(placement_memory.id)
	_check(not placement_delete_result.has("error"), "The placement test memory should be removed after checks.")
	SaveManager._load_memories()
	_check(SaveManager.get_memory(created.id) == null, "Deleted data should remain deleted after reload.")
	_check(not FileAccess.file_exists(stored_image_path), "Deleting a memory should remove its copied photo.")

	var empty_image_result: Dictionary = SaveManager.create_memory(
		"Text only memory", "A memory without an image.", "", 900001, "", ""
	)
	if empty_image_result.has("error"):
		_check(false, "Text-only memories should be allowed: %s" % empty_image_result["error"])
	else:
		var text_record: MemoryRecord = empty_image_result["record"] as MemoryRecord
		_check(
			SaveManager.load_memory_image(text_record) == null,
			"An optional image should be safely absent."
		)
		var text_delete_result: Dictionary = SaveManager.delete_memory(text_record.id)
		_check(not text_delete_result.has("error"), "The text-only test record should be removed.")

	_test_duplicate_frame_assignments(frame_id)

	if FileAccess.file_exists(source_image_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(source_image_path))
	SaveManager._load_memories()
	if _failures.is_empty():
		print("Local memory persistence tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Local memory persistence tests failed with %d error(s)." % _failures.size())
	await _finish(game)


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)


func _finish(game: Node) -> void:
	await get_tree().process_frame
	game.queue_free()
	await get_tree().process_frame
	_restore_file(SaveManager.DATA_FILE, _memory_file_snapshot)
	_restore_file(SaveManager.DATA_FILE + ".bak", _memory_backup_snapshot)
	_restore_file(SaveManager.DATA_FILE + ".tmp", _memory_temp_snapshot)
	SaveManager._load_memories()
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
		_failures.append("Could not restore a local memory file after testing.")
		return
	file.store_string(str(snapshot["text"]))
	file.flush()
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		_failures.append("Could not finish restoring a local memory file after testing.")


func _test_failed_placement_save(
	memory_id: String,
	original_frame_id: String,
	target_frame_id: String,
	original_updated_at: String,
	stored_image_path: String
) -> void:
	var temporary_path: String = SaveManager.DATA_FILE + ".tmp"
	var absolute_temporary_path: String = ProjectSettings.globalize_path(temporary_path)
	if (
		FileAccess.file_exists(temporary_path)
		or DirAccess.dir_exists_absolute(absolute_temporary_path)
	):
		print("Skipping forced placement-save failure test because a temporary save path already exists.")
		return
	var directory_error: Error = DirAccess.make_dir_absolute(absolute_temporary_path)
	_check(directory_error == OK, "Could not create the isolated save-failure blocker.")
	if directory_error != OK:
		return
	var result: Dictionary = SaveManager.move_memory_to_frame(memory_id, original_frame_id)
	_check(result.has("error"), "A blocked temporary save should report a placement error.")
	var record: MemoryRecord = SaveManager.get_memory(memory_id)
	_check(
		record != null
		and record.frame_id == target_frame_id
		and record.updated_at == original_updated_at,
		"A failed placement save must roll back the in-memory fields."
	)
	_check(
		FileAccess.file_exists(stored_image_path),
		"A failed placement save must leave the existing image untouched."
	)
	var remove_error: Error = DirAccess.remove_absolute(absolute_temporary_path)
	_check(remove_error == OK, "Could not remove the isolated save-failure blocker.")


func _media_file_count() -> int:
	var directory: DirAccess = DirAccess.open(SaveManager.MEDIA_DIRECTORY)
	if directory == null:
		return -1
	return directory.get_files().size()


func _test_duplicate_frame_assignments(frame_id: String) -> void:
	var base_result: Dictionary = SaveManager.create_memory(
		"Duplicate slot source", "Used to validate legacy duplicate assignments.", "", 900002, frame_id, ""
	)
	if base_result.has("error"):
		_check(false, "Could not prepare the duplicate-slot compatibility test.")
		return
	var base_record: MemoryRecord = base_result["record"] as MemoryRecord
	var file: FileAccess = FileAccess.open(SaveManager.DATA_FILE, FileAccess.READ)
	if file == null:
		_check(false, "Could not read the store for the duplicate-slot compatibility test.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or not (parsed as Dictionary).get("memories", []) is Array:
		_check(false, "The memory store has an unexpected shape in the duplicate-slot test.")
		return
	var document: Dictionary = parsed as Dictionary
	var records: Array = document["memories"]
	var duplicate: Dictionary = base_record.to_dictionary()
	duplicate["id"] = "memory_legacy_duplicate_slot_test"
	duplicate["title"] = "Legacy duplicate slot"
	records.append(duplicate)
	var write_file: FileAccess = FileAccess.open(SaveManager.DATA_FILE, FileAccess.WRITE)
	if write_file == null:
		_check(false, "Could not write the duplicate-slot compatibility fixture.")
		return
	write_file.store_string(JSON.stringify(document, "\t"))
	write_file.flush()
	var write_error: Error = write_file.get_error()
	write_file.close()
	if write_error != OK:
		_check(false, "Could not finish writing the duplicate-slot fixture.")
		return

	SaveManager._load_memories()
	_check(
		SaveManager.get_memory(base_record.id) != null
		and SaveManager.get_memory("memory_legacy_duplicate_slot_test") != null,
		"Loading duplicate legacy assignments must preserve both records."
	)
	_check(
		SaveManager.get_memory_for_frame(frame_id) == null,
		"A conflicted slot must not arbitrarily select one saved memory."
	)
	_check(
		SaveManager.assign_memory_to_frame("memory_legacy_duplicate_slot_test", frame_id).has("error"),
		"A conflicted slot must reject another placement."
	)
	var repair_result: Dictionary = SaveManager.unassign_memory_from_frame(base_record.id)
	_check(not repair_result.has("error"), "Explicitly unassigning a selected conflicting record should resolve the slot.")
	_check(
		SaveManager.get_memory(base_record.id) != null
		and SaveManager.get_memory("memory_legacy_duplicate_slot_test") != null
		and SaveManager.get_memory_for_frame(frame_id) != null,
		"Resolving a duplicate must preserve both records and leave the remaining assignment usable."
	)
