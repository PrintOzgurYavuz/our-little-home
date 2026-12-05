extends Node
## Keeps the open shared home's photos, memories and letters in step with
## Supabase. Local-first: the game only ever reads and writes SaveManager;
## this node compares the local records with what it last saw on the server
## (sync_state.json) and sends or fetches the difference. Offline edits simply
## stay "different" until the next successful sync, so no separate queue is
## needed. Design: docs/sync_design.md.
##
## Conflict rule (two people rarely edit the same thing at once):
## - both changed the same record: the local version is sent (last one to sync
##   wins) and the other version is saved in conflicts/ so nothing is lost;
## - edit against delete: the edit wins and the record comes back.

signal sync_status_changed

## How often the other computer's changes are fetched (one small request).
const SYNC_INTERVAL_SECONDS: float = 10.0
const CHANGE_DELAY_SECONDS: float = 2.0
const MAX_IMAGE_SIDE: int = 2048
const JPEG_QUALITY: float = 0.85
const PAGE_SIZE: int = 200
const BUCKET_PATH: String = "/storage/v1/object/home-media/"
const BUCKET_READ_PATH: String = "/storage/v1/object/authenticated/home-media/"

## off / idle / syncing / offline / error
var status: String = "off"
var detail: String = ""
var pending_count: int = 0
## Local time of the last successful sync, "HH:MM".
var last_synced_at: String = ""
## Tests turn the timers off and call sync_now() themselves.
var automatic: bool = true

var _home_id: String = ""
var _state: Dictionary = {}
var _running: bool = false
var _again: bool = false
var _applying: bool = false
var _interval_timer: Timer
var _change_timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_interval_timer = Timer.new()
	_interval_timer.wait_time = SYNC_INTERVAL_SECONDS
	_interval_timer.timeout.connect(_on_timer)
	add_child(_interval_timer)
	_change_timer = Timer.new()
	_change_timer.one_shot = true
	_change_timer.wait_time = CHANGE_DELAY_SECONDS
	_change_timer.timeout.connect(_on_timer)
	add_child(_change_timer)
	SaveManager.memories_changed.connect(_on_local_change)
	SaveManager.letters_changed.connect(_on_local_change)
	SaveManager.furniture_choices_changed.connect(_on_local_choice_change)
	SaveManager.room_finishes_changed.connect(_on_local_change)
	SaveManager.object_materials_changed.connect(_on_local_choice_change)
	SessionManager.session_changed.connect(_on_session_changed)


func get_home_id() -> String:
	return _home_id


## Starts syncing a shared home (SaveManager must already have it active).
func start(home_id: String) -> void:
	if not SaveManager.is_valid_home_id(home_id):
		return
	if _home_id != home_id:
		_save_state()
		_home_id = home_id
		_state = _load_state()
	SaveManager.current_user_id = str(SessionManager.get_user().get("id", ""))
	_refresh_pending()
	_set_status("idle", "")
	if automatic:
		_interval_timer.start()
	sync_now()


func stop() -> void:
	_save_state()
	_interval_timer.stop()
	_change_timer.stop()
	_home_id = ""
	_state = {}
	pending_count = 0
	_set_status("off", "")


## Runs one sync now (or right after the running one). Returns when done.
func sync_now() -> void:
	if _home_id == "":
		return
	if _running:
		_again = true
		return
	_running = true
	_again = true
	while _again and _home_id != "":
		_again = false
		await _sync_once()
	_running = false


## True while changes from the server are being written into the saves.
func is_applying() -> bool:
	return _applying


func is_running() -> bool:
	return _running


func _on_timer() -> void:
	sync_now()


func _on_local_change() -> void:
	if _home_id == "" or _applying:
		return
	_refresh_pending()
	if automatic:
		_change_timer.start()


func _on_local_choice_change(_id: String) -> void:
	_on_local_change()


func _on_session_changed() -> void:
	if _home_id != "" and not SessionManager.is_authenticated() and SessionManager.auth_state == "signed_out":
		_set_status("offline", "Signed out. Changes stay on this computer until you sign in again.")


func _set_status(next_status: String, next_detail: String) -> void:
	status = next_status
	detail = next_detail
	sync_status_changed.emit()


# --- One round: pull, then push ---------------------------------------------

func _sync_once() -> void:
	var home_id: String = _home_id
	_set_status("syncing", "")
	var token: String = await SessionManager.get_valid_access_token()
	if home_id != _home_id:
		return
	if token == "":
		_set_status("offline", "Not connected. Changes are kept on this computer.")
		return
	var user_id: String = str(SessionManager.get_user().get("id", ""))
	SaveManager.current_user_id = user_id
	var pull_error: String = await _pull(home_id)
	if home_id != _home_id:
		return
	if pull_error != "":
		_save_state()
		_set_status("offline" if pull_error.begins_with("network:") else "error", pull_error.trim_prefix("network:"))
		return
	var choices_pull_error: String = await _pull_choices(home_id)
	if home_id != _home_id:
		return
	if choices_pull_error != "":
		_save_state()
		_set_status("offline" if choices_pull_error.begins_with("network:") else "error", choices_pull_error.trim_prefix("network:"))
		return
	var push_error: String = await _push(home_id, user_id)
	if home_id != _home_id:
		return
	if push_error == "":
		push_error = await _push_choices(home_id)
		if home_id != _home_id:
			return
	_save_state()
	_refresh_pending()
	if push_error != "":
		_set_status("offline" if push_error.begins_with("network:") else "error", push_error.trim_prefix("network:"))
		return
	last_synced_at = Time.get_time_string_from_system().left(5)
	_set_status("idle", "")


func _pull(home_id: String) -> String:
	while true:
		var response: Dictionary = await SessionManager.call_rpc("get_home_changes", {
			"p_home_id": home_id,
			"p_since": int(_state.get("last_revision", 0)),
			"p_limit": PAGE_SIZE,
		})
		if not bool(response.get("ok", false)):
			return _error_text(response)
		var data: Dictionary = response.get("data", {}) if response.get("data") is Dictionary else {}
		var memory_upserts: Array = []
		var memory_removed: Array = []
		var letter_upserts: Array = []
		var letter_removed: Array = []
		for row: Variant in data.get("memories", []):
			if row is Dictionary:
				await _merge_memory_row(home_id, row, memory_upserts, memory_removed)
		var read_ids: Dictionary = _state.get("reads", {})
		for read: Variant in data.get("reads", []):
			if read is Dictionary:
				read_ids[str(read.get("letter_id", ""))] = true
		_state["reads"] = read_ids
		for row: Variant in data.get("letters", []):
			if row is Dictionary:
				_merge_letter_row(home_id, row, letter_upserts, letter_removed)
		# Read receipts from another device of mine: mark those letters opened.
		for letter: LetterRecord in SaveManager.get_all_letters():
			if read_ids.has(letter.id) and not letter.opened:
				var opened: Dictionary = letter.to_dictionary()
				opened["opened"] = true
				opened["opened_at"] = Time.get_datetime_string_from_system(true, true)
				letter_upserts.append(opened)
		await _retry_missing_media(home_id, memory_upserts)
		if home_id != _home_id:
			return ""
		if not (memory_upserts.is_empty() and memory_removed.is_empty() and letter_upserts.is_empty() and letter_removed.is_empty()):
			_applying = true
			var apply_error: String = SaveManager.apply_remote_changes(memory_upserts, memory_removed, letter_upserts, letter_removed)
			_applying = false
			if apply_error != "":
				return apply_error
			_refresh_known_hashes(memory_upserts, letter_upserts)
		_state["last_revision"] = int(data.get("max_revision", _state.get("last_revision", 0)))
		if not bool(data.get("has_more", false)):
			break
	return ""


func _merge_memory_row(home_id: String, row: Dictionary, upserts: Array, removed: Array) -> void:
	var memory_id: String = str(row.get("id", ""))
	var known_map: Dictionary = _state["memories"]
	var known: Dictionary = known_map.get(memory_id, {})
	var local: MemoryRecord = SaveManager.get_memory(memory_id)
	var locally_changed: bool = local != null and (known.is_empty() or bool(known.get("deleted", false)) or _memory_hash(local) != str(known.get("hash", "")))
	var locally_deleted: bool = local == null and not known.is_empty() and not bool(known.get("deleted", false))
	var revision: int = int(row.get("revision", 0))
	if row.get("deleted_at") != null:
		if locally_changed:
			# Edited here while deleted there: the edit wins on push.
			known_map[memory_id] = {"rev": revision, "hash": "", "deleted": true, "media_path": "", "media_ref": ""}
			return
		if local != null:
			removed.append(memory_id)
		known_map[memory_id] = {"rev": revision, "hash": "", "deleted": true, "media_path": "", "media_ref": ""}
		return
	if locally_changed:
		_save_conflict_copy(home_id, "memory", row)
		known["rev"] = revision
		known_map[memory_id] = known
		return
	# Not changed here (or deleted here but edited there: the edit wins).
	var media_path: String = str(row.get("media_path", "")) if row.get("media_path") != null else ""
	var image_ref: String = local.image_ref if local != null else ""
	var known_media: String = str(known.get("media_path", ""))
	if locally_deleted:
		known_media = ""
		image_ref = ""
	var missing: Dictionary = _state["missing_media"]
	missing.erase(memory_id)
	if media_path == "":
		image_ref = ""
	elif media_path != known_media or image_ref == "":
		var downloaded: String = await _download_photo(home_id, media_path)
		if downloaded == "":
			missing[memory_id] = media_path
		else:
			image_ref = downloaded
	var data: Dictionary = {
		"id": memory_id,
		"title": str(row.get("title", "")),
		"description": str(row.get("description", "")),
		"category": str(row.get("category", "")),
		"display_order": int(row.get("display_order", 0)),
		"frame_id": str(row.get("frame_id", "")),
		"placement": row.get("placement") if row.get("placement") is Dictionary else {},
		"image_ref": image_ref,
		"created_at": local.created_at if local != null else str(row.get("created_at", "")),
		"updated_at": str(row.get("updated_at", "")),
	}
	upserts.append(data)
	known_map[memory_id] = {
		"rev": revision,
		"hash": "",  # filled after apply in _refresh_known_hashes
		"deleted": false,
		"media_path": media_path if not missing.has(memory_id) else "",
		"media_ref": image_ref,
	}


func _merge_letter_row(home_id: String, row: Dictionary, upserts: Array, removed: Array) -> void:
	var letter_id: String = str(row.get("id", ""))
	var known_map: Dictionary = _state["letters"]
	var known: Dictionary = known_map.get(letter_id, {})
	var local: LetterRecord = SaveManager.get_letter(letter_id)
	var locally_changed: bool = local != null and (known.is_empty() or bool(known.get("deleted", false)) or _letter_hash(local) != str(known.get("hash", "")))
	var revision: int = int(row.get("revision", 0))
	if row.get("deleted_at") != null:
		if locally_changed:
			known_map[letter_id] = {"rev": revision, "hash": "", "deleted": true}
			return
		if local != null:
			removed.append(letter_id)
		known_map[letter_id] = {"rev": revision, "hash": "", "deleted": true}
		return
	if locally_changed:
		_save_conflict_copy(home_id, "letter", row)
		known["rev"] = revision
		known_map[letter_id] = known
		return
	var reads: Dictionary = _state.get("reads", {})
	var opened: bool = (local != null and local.opened) or reads.has(letter_id)
	upserts.append({
		"id": letter_id,
		"title": str(row.get("title", "")),
		"body": str(row.get("body", "")),
		"category_id": str(row.get("category_id", "regular")),
		"open_when_text": str(row.get("open_when_text", "")),
		"sender_label": str(row.get("sender_label", "")),
		"recipient_label": str(row.get("recipient_label", "")),
		"pin_spot": str(row.get("pin_spot", "")),
		"pin_slot": int(row.get("pin_slot", -1)),
		"placement": row.get("placement") if row.get("placement") is Dictionary else {},
		"author_id": str(row.get("author_id", "")) if row.get("author_id") != null else "",
		"owner_id": "",
		"opening_condition": {"type": "manual"},
		"opened": opened,
		"opened_at": local.opened_at if local != null else "",
		"created_at": local.created_at if local != null else str(row.get("created_at", "")),
		"updated_at": str(row.get("updated_at", "")),
	})
	known_map[letter_id] = {"rev": revision, "hash": "", "deleted": false}


func _refresh_known_hashes(memory_upserts: Array, letter_upserts: Array) -> void:
	for data: Variant in memory_upserts:
		var memory: MemoryRecord = SaveManager.get_memory(str(data["id"]))
		var known: Dictionary = (_state["memories"] as Dictionary).get(str(data["id"]), {})
		if memory != null and not known.is_empty():
			known["hash"] = _memory_hash(memory)
	for data: Variant in letter_upserts:
		var letter: LetterRecord = SaveManager.get_letter(str(data["id"]))
		var known_letter: Dictionary = (_state["letters"] as Dictionary).get(str(data["id"]), {})
		if letter != null and not known_letter.is_empty():
			known_letter["hash"] = _letter_hash(letter)


func _retry_missing_media(home_id: String, upserts: Array) -> void:
	var missing: Dictionary = _state["missing_media"]
	for memory_id: String in missing.keys():
		var local: MemoryRecord = SaveManager.get_memory(memory_id)
		if local == null:
			missing.erase(memory_id)
			continue
		var media_path: String = str(missing[memory_id])
		var downloaded: String = await _download_photo(home_id, media_path)
		if downloaded == "":
			continue
		missing.erase(memory_id)
		var data: Dictionary = local.to_dictionary()
		data["image_ref"] = downloaded
		upserts.append(data)
		var known: Dictionary = (_state["memories"] as Dictionary).get(memory_id, {})
		known["media_path"] = media_path
		known["media_ref"] = downloaded


func _push(home_id: String, user_id: String) -> String:
	var memories_known: Dictionary = _state["memories"]
	for memory: MemoryRecord in SaveManager.get_all_memories():
		if home_id != _home_id:
			return ""
		var known: Dictionary = memories_known.get(memory.id, {})
		var hash_value: String = _memory_hash(memory)
		if not known.is_empty() and not bool(known.get("deleted", false)) and str(known.get("hash", "")) == hash_value:
			continue
		var error: String = await _push_memory(home_id, memory, known, hash_value)
		if error != "":
			return error
	for memory_id: String in memories_known.keys():
		var known_entry: Dictionary = memories_known[memory_id]
		if bool(known_entry.get("deleted", false)) or SaveManager.get_memory(memory_id) != null:
			continue
		var delete_error: String = await _push_memory_delete(home_id, memory_id, known_entry)
		if delete_error != "":
			return delete_error

	var letters_known: Dictionary = _state["letters"]
	var reads: Dictionary = _state["reads"]
	for letter: LetterRecord in SaveManager.get_all_letters():
		if home_id != _home_id:
			return ""
		var known_letter: Dictionary = letters_known.get(letter.id, {})
		var letter_hash: String = _letter_hash(letter)
		if known_letter.is_empty() or bool(known_letter.get("deleted", false)) or str(known_letter.get("hash", "")) != letter_hash:
			var letter_error: String = await _push_letter(home_id, letter, known_letter, letter_hash, user_id)
			if letter_error != "":
				return letter_error
		if letter.opened and not reads.has(letter.id) and letters_known.has(letter.id):
			var read_response: Dictionary = await SessionManager.call_rpc("mark_letter_read", {"p_home_id": home_id, "p_letter_id": letter.id})
			if not bool(read_response.get("ok", false)):
				return _error_text(read_response)
			reads[letter.id] = true
	for letter_id: String in letters_known.keys():
		var known_deleted: Dictionary = letters_known[letter_id]
		if bool(known_deleted.get("deleted", false)) or SaveManager.get_letter(letter_id) != null:
			continue
		var letter_delete_error: String = await _push_letter_delete(home_id, letter_id, known_deleted)
		if letter_delete_error != "":
			return letter_delete_error
	return ""


func _push_memory(home_id: String, memory: MemoryRecord, known: Dictionary, hash_value: String) -> String:
	var media_path: String = ""
	if memory.image_ref != "":
		if str(known.get("media_ref", "")) == memory.image_ref and str(known.get("media_path", "")) != "":
			media_path = str(known["media_path"])
		else:
			var upload: Dictionary = await _upload_photo(home_id, memory)
			if upload.has("error"):
				return str(upload["error"])
			media_path = str(upload["path"])
	var record: Dictionary = {
		"id": memory.id,
		"title": memory.title,
		"description": memory.description,
		"category": memory.category,
		"display_order": memory.display_order,
		"frame_id": memory.frame_id,
		"placement": memory.placement,
		"media_path": media_path if media_path != "" else null,
	}
	var base: int = int(known.get("rev", 0))
	var response: Dictionary = await SessionManager.call_rpc("put_memory", {"p_home_id": home_id, "p_record": record, "p_base_revision": base})
	if not bool(response.get("ok", false)):
		return _error_text(response)
	var result: Dictionary = response.get("data", {})
	if bool(result.get("conflict", false)):
		var server_row: Dictionary = result.get("row", {})
		_save_conflict_copy(home_id, "memory", server_row)
		response = await SessionManager.call_rpc("put_memory", {"p_home_id": home_id, "p_record": record, "p_base_revision": int(server_row.get("revision", 0))})
		if not bool(response.get("ok", false)):
			return _error_text(response)
		result = response.get("data", {})
		if bool(result.get("conflict", false)):
			return "Someone else is changing \"%s\" right now; it will be tried again." % memory.title
	var old_media: String = str(known.get("media_path", ""))
	(_state["memories"] as Dictionary)[memory.id] = {
		"rev": int((result.get("row", {}) as Dictionary).get("revision", 0)),
		"hash": hash_value,
		"deleted": false,
		"media_path": media_path,
		"media_ref": memory.image_ref,
	}
	if old_media != "" and old_media != media_path:
		await _delete_photo(old_media)
	return ""


func _push_memory_delete(home_id: String, memory_id: String, known: Dictionary) -> String:
	var response: Dictionary = await SessionManager.call_rpc("delete_memory", {"p_home_id": home_id, "p_id": memory_id, "p_base_revision": int(known.get("rev", 0))})
	if not bool(response.get("ok", false)):
		return _error_text(response)
	var result: Dictionary = response.get("data", {})
	var row: Variant = result.get("row")
	if bool(result.get("conflict", false)) and row is Dictionary and row.get("deleted_at") == null:
		# Edited elsewhere meanwhile: the edit wins, bring it back here.
		known["deleted"] = true
		var upserts: Array = []
		await _merge_memory_row(home_id, row, upserts, [])
		_applying = true
		SaveManager.apply_remote_changes(upserts, [], [], [])
		_applying = false
		_refresh_known_hashes(upserts, [])
		return ""
	var media_path: String = str(known.get("media_path", ""))
	(_state["memories"] as Dictionary)[memory_id] = {
		"rev": int((row as Dictionary).get("revision", known.get("rev", 0))) if row is Dictionary else int(known.get("rev", 0)),
		"hash": "", "deleted": true, "media_path": "", "media_ref": "",
	}
	if media_path != "":
		await _delete_photo(media_path)
	return ""


func _push_letter(home_id: String, letter: LetterRecord, known: Dictionary, hash_value: String, user_id: String) -> String:
	var base: int = int(known.get("rev", 0))
	var exists_remotely: bool = not known.is_empty() and not bool(known.get("deleted", false))
	var mine: bool = letter.author_id == "" or letter.author_id == user_id
	var response: Dictionary
	if exists_remotely and not mine:
		response = await _set_letter_pin(home_id, letter, base)
	else:
		response = await SessionManager.call_rpc("put_letter", {"p_home_id": home_id, "p_record": _letter_payload(letter), "p_base_revision": base})
		if bool(response.get("ok", false)) and bool((response.get("data", {}) as Dictionary).get("conflict", false)):
			var server_row: Dictionary = (response["data"] as Dictionary).get("row", {})
			_save_conflict_copy(home_id, "letter", server_row)
			response = await SessionManager.call_rpc("put_letter", {"p_home_id": home_id, "p_record": _letter_payload(letter), "p_base_revision": int(server_row.get("revision", 0))})
	if not bool(response.get("ok", false)):
		if int(response.get("status", 0)) in [400, 403] and exists_remotely:
			# Not the author: only the place on the board can change.
			response = await _set_letter_pin(home_id, letter, base)
			if not bool(response.get("ok", false)):
				return _error_text(response)
		else:
			return _error_text(response)
	var result: Dictionary = response.get("data", {})
	if bool(result.get("conflict", false)):
		return "A letter is being changed on another device; it will be tried again."
	(_state["letters"] as Dictionary)[letter.id] = {
		"rev": int((result.get("row", {}) as Dictionary).get("revision", 0)),
		"hash": hash_value,
		"deleted": false,
	}
	return ""


## Moves someone else's letter: a pin spot, a free place on a wall or board,
## or back into the drawer.
func _set_letter_pin(home_id: String, letter: LetterRecord, base: int) -> Dictionary:
	var payload: Dictionary = {"p_home_id": home_id, "p_id": letter.id, "p_pin_spot": letter.pin_spot, "p_pin_slot": letter.pin_slot, "p_placement": letter.placement, "p_base_revision": base}
	var response: Dictionary = await SessionManager.call_rpc("set_letter_place", payload)
	if bool(response.get("ok", false)) and bool((response.get("data", {}) as Dictionary).get("conflict", false)):
		var row: Variant = (response["data"] as Dictionary).get("row")
		if row is Dictionary:
			payload["p_base_revision"] = int((row as Dictionary).get("revision", 0))
			response = await SessionManager.call_rpc("set_letter_place", payload)
	return response


func _push_letter_delete(home_id: String, letter_id: String, known: Dictionary) -> String:
	var response: Dictionary = await SessionManager.call_rpc("delete_letter", {"p_home_id": home_id, "p_id": letter_id, "p_base_revision": int(known.get("rev", 0))})
	if not bool(response.get("ok", false)):
		return _error_text(response)
	var result: Dictionary = response.get("data", {})
	var row: Variant = result.get("row")
	if bool(result.get("conflict", false)) and row is Dictionary and row.get("deleted_at") == null:
		known["deleted"] = true
		var upserts: Array = []
		_merge_letter_row(home_id, row, upserts, [])
		_applying = true
		SaveManager.apply_remote_changes([], [], upserts, [])
		_applying = false
		_refresh_known_hashes([], upserts)
		return ""
	(_state["letters"] as Dictionary)[letter_id] = {
		"rev": int((row as Dictionary).get("revision", known.get("rev", 0))) if row is Dictionary else int(known.get("rev", 0)),
		"hash": "", "deleted": true,
	}
	return ""


func _letter_payload(letter: LetterRecord) -> Dictionary:
	return {
		"id": letter.id,
		"title": letter.title,
		"body": letter.body,
		"category_id": letter.category_id,
		"open_when_text": letter.open_when_text,
		"sender_label": letter.sender_label,
		"recipient_label": letter.recipient_label,
		"pin_spot": letter.pin_spot,
		"pin_slot": letter.pin_slot,
		"placement": letter.placement,
	}


# --- Photos -----------------------------------------------------------------

func _upload_photo(home_id: String, memory: MemoryRecord) -> Dictionary:
	var source_path: String = SaveManager.get_memory_image_path(memory)
	if source_path == "" or not FileAccess.file_exists(source_path):
		return {"error": "The photo for \"%s\" is missing on this computer." % memory.title}
	var image: Image = Image.new()
	if image.load(source_path) != OK or image.is_empty():
		return {"error": "The photo for \"%s\" could not be read." % memory.title}
	var longest: int = maxi(image.get_width(), image.get_height())
	if longest > MAX_IMAGE_SIDE:
		var factor: float = float(MAX_IMAGE_SIDE) / float(longest)
		image.resize(maxi(1, int(image.get_width() * factor)), maxi(1, int(image.get_height() * factor)), Image.INTERPOLATE_LANCZOS)
	var use_png: bool = image.detect_alpha() != Image.ALPHA_NONE
	if image.get_format() != Image.FORMAT_RGBA8 and image.get_format() != Image.FORMAT_RGB8:
		image.convert(Image.FORMAT_RGBA8 if use_png else Image.FORMAT_RGB8)
	var bytes: PackedByteArray = image.save_png_to_buffer() if use_png else image.save_jpg_to_buffer(JPEG_QUALITY)
	var extension: String = "png" if use_png else "jpg"
	var object_path: String = "%s/%s/%s.%s" % [home_id, memory.id, Crypto.new().generate_random_bytes(16).hex_encode(), extension]
	var token: String = await SessionManager.get_valid_access_token()
	if token == "":
		return {"error": "network:Not connected. Photos will be sent later."}
	var response: Dictionary = await BackendClient.request_raw(
		BUCKET_PATH + object_path, HTTPClient.METHOD_POST, bytes, "image/png" if use_png else "image/jpeg", token
	)
	if not bool(response.get("ok", false)):
		return {"error": _error_text(response)}
	return {"path": object_path}


## Downloads a photo into the active home's media folder; returns its
## local:// ref, or "" on failure (retried on the next sync).
func _download_photo(home_id: String, media_path: String) -> String:
	var pattern: RegEx = RegEx.new()
	pattern.compile("^" + home_id + "/memory_[0-9a-f]{32}/([0-9a-f]{32})\\.(jpg|png|webp)$")
	var match_result: RegExMatch = pattern.search(media_path)
	if match_result == null:
		return ""
	var file_name: String = "memory_%s.%s" % [match_result.get_string(1), match_result.get_string(2)]
	var target: String = SaveManager.get_media_directory().path_join(file_name)
	if FileAccess.file_exists(target):
		return "local://" + file_name
	var token: String = await SessionManager.get_valid_access_token()
	if token == "":
		return ""
	var response: Dictionary = await BackendClient.request_raw(BUCKET_READ_PATH + media_path, HTTPClient.METHOD_GET, PackedByteArray(), "", token)
	if not bool(response.get("ok", false)):
		push_warning("Could not download a shared photo: %s" % str(response.get("error", "")))
		return ""
	if home_id != _home_id:
		return ""
	var file: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if file == null:
		return ""
	file.store_buffer(response["body"])
	file.close()
	return "local://" + file_name


func _delete_photo(media_path: String) -> void:
	var token: String = await SessionManager.get_valid_access_token()
	if token == "":
		return
	var response: Dictionary = await BackendClient.request_raw(BUCKET_PATH + media_path, HTTPClient.METHOD_DELETE, PackedByteArray(), "", token)
	if not bool(response.get("ok", false)):
		push_warning("Could not remove an old shared photo: %s" % str(response.get("error", "")))


# --- State ------------------------------------------------------------------

func _memory_hash(memory: MemoryRecord) -> String:
	return JSON.stringify({
		"title": memory.title, "description": memory.description, "category": memory.category,
		"display_order": memory.display_order, "frame_id": memory.frame_id,
		"placement": memory.placement, "image_ref": memory.image_ref,
	}, "", true).md5_text()


func _letter_hash(letter: LetterRecord) -> String:
	return JSON.stringify({
		"title": letter.title, "body": letter.body, "category_id": letter.category_id,
		"open_when_text": letter.open_when_text, "sender_label": letter.sender_label,
		"recipient_label": letter.recipient_label, "pin_spot": letter.pin_spot, "pin_slot": letter.pin_slot,
		"placement": letter.placement,
	}, "", true).md5_text()


func _refresh_pending() -> void:
	if _home_id == "" or _state.is_empty():
		pending_count = 0
		return
	var count: int = 0
	var memories_known: Dictionary = _state["memories"]
	for memory: MemoryRecord in SaveManager.get_all_memories():
		var known: Dictionary = memories_known.get(memory.id, {})
		if known.is_empty() or bool(known.get("deleted", false)) or str(known.get("hash", "")) != _memory_hash(memory):
			count += 1
	for memory_id: String in memories_known.keys():
		if not bool((memories_known[memory_id] as Dictionary).get("deleted", false)) and SaveManager.get_memory(memory_id) == null:
			count += 1
	var letters_known: Dictionary = _state["letters"]
	for letter: LetterRecord in SaveManager.get_all_letters():
		var known_letter: Dictionary = letters_known.get(letter.id, {})
		if known_letter.is_empty() or bool(known_letter.get("deleted", false)) or str(known_letter.get("hash", "")) != _letter_hash(letter):
			count += 1
	for letter_id: String in letters_known.keys():
		if not bool((letters_known[letter_id] as Dictionary).get("deleted", false)) and SaveManager.get_letter(letter_id) == null:
			count += 1
	count += _dirty_choices().size()
	if count != pending_count:
		pending_count = count
		sync_status_changed.emit()


# --- Furnish, Decorate and object-material choices -------------------------------
# One row per choice on the server (home_choices). Per key: if this computer has
# no unsent change, the server's value is taken; otherwise this computer's
# value is sent (last to sync wins). Values: see SaveManager.get_choice_snapshot.

const CHOICE_PAGE_SIZE: int = 300


## True while the server has no home_choices functions yet (an older
## database): memories and letters keep syncing, choices stay local.
var choices_unavailable: bool = false
## Tests put a fake server here: func(name: String, payload: Dictionary) -> Dictionary.
var choice_rpc_override: Callable


func _choice_rpc(function_name: String, payload: Dictionary) -> Dictionary:
	if choice_rpc_override.is_valid():
		return await choice_rpc_override.call(function_name, payload)
	return await SessionManager.call_rpc(function_name, payload)


func _pull_choices(home_id: String) -> String:
	if choices_unavailable:
		return ""
	while true:
		var response: Dictionary = await _choice_rpc("get_home_choices", {
			"p_home_id": home_id,
			"p_since": int(_state.get("choice_revision", 0)),
			"p_limit": CHOICE_PAGE_SIZE,
		})
		if home_id != _home_id:
			return ""
		if not bool(response.get("ok", false)):
			if _is_missing_function(response):
				choices_unavailable = true
				push_warning("The server has no choice sync yet; Furnish, Decorate and material choices stay on this computer.")
				return ""
			return _error_text(response)
		var data: Dictionary = response.get("data", {}) if response.get("data") is Dictionary else {}
		var known: Dictionary = _state["choices"]
		var snapshots: Dictionary = {}
		var changes: Dictionary = {}
		for row: Variant in data.get("choices", []):
			if not row is Dictionary:
				continue
			var store: String = str(row.get("store", ""))
			var key: String = str(row.get("key", ""))
			if not SaveManager.CHOICE_STORES.has(store) or key == "":
				continue
			if not snapshots.has(store):
				snapshots[store] = SaveManager.get_choice_snapshot(store)
			var choice_id: String = store + "/" + key
			var value: Variant = row.get("value")
			var remote_hash: String = _choice_hash(value)
			var local_hash: String = _choice_hash((snapshots[store] as Dictionary).get(key))
			var entry: Dictionary = known.get(choice_id, {})
			var local_dirty: bool = local_hash != str(entry.get("hash", ""))
			entry["rev"] = int(row.get("revision", 0))
			if local_dirty and local_hash != remote_hash:
				# Changed here too, but the partner's change was confirmed on
				# the server after ours was made: theirs wins (a confirmed
				# change is never overwritten). Ours is kept as a conflict copy.
				_save_conflict_copy(home_id, "choice", {
					"id": choice_id.replace("/", "_"), "store": store, "key": key,
					"ours": (snapshots[store] as Dictionary).get(key), "theirs": value,
				})
			entry["hash"] = remote_hash
			known[choice_id] = entry
			if local_hash != remote_hash:
				if not changes.has(store):
					changes[store] = {}
				(changes[store] as Dictionary)[key] = value
		for store: String in changes:
			_applying = true
			var apply_error: String = SaveManager.apply_remote_choices(store, changes[store])
			_applying = false
			if apply_error != "":
				return apply_error
			# Store what was really kept (malformed values are dropped).
			var applied: Dictionary = SaveManager.get_choice_snapshot(store)
			for key: String in (changes[store] as Dictionary):
				(known[store + "/" + key] as Dictionary)["hash"] = _choice_hash(applied.get(key))
		_state["choice_revision"] = int(data.get("max_revision", _state.get("choice_revision", 0)))
		if not bool(data.get("has_more", false)):
			break
	return ""


func _push_choices(home_id: String) -> String:
	if choices_unavailable:
		return ""
	var dirty: Array[Dictionary] = _dirty_choices()
	var known: Dictionary = _state["choices"]
	var start: int = 0
	while start < dirty.size():
		var batch: Array[Dictionary] = dirty.slice(start, start + CHOICE_PAGE_SIZE)
		var payload: Array = []
		for change: Dictionary in batch:
			payload.append({"store": change["store"], "key": change["key"], "value": change["value"]})
		var response: Dictionary = await _choice_rpc("put_home_choices", {"p_home_id": home_id, "p_changes": payload})
		if home_id != _home_id:
			return ""
		if not bool(response.get("ok", false)):
			if _is_missing_function(response):
				choices_unavailable = true
				return ""
			return _error_text(response)
		var revisions: Dictionary = {}
		var data: Dictionary = response.get("data", {}) if response.get("data") is Dictionary else {}
		for written: Variant in data.get("written", []):
			if written is Dictionary:
				revisions[str(written.get("store", "")) + "/" + str(written.get("key", ""))] = int(written.get("revision", 0))
		for change: Dictionary in batch:
			var choice_id: String = str(change["store"]) + "/" + str(change["key"])
			known[choice_id] = {"rev": int(revisions.get(choice_id, 0)), "hash": str(change["hash"])}
		start += CHOICE_PAGE_SIZE
	return ""


## Local choices that differ from what was last sent or received.
func _dirty_choices() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if choices_unavailable or _state.is_empty() or not _state.get("choices") is Dictionary:
		return result
	var known: Dictionary = _state["choices"]
	for store: String in SaveManager.CHOICE_STORES:
		var snapshot: Dictionary = SaveManager.get_choice_snapshot(store)
		var keys: Dictionary = {}
		for key: String in snapshot:
			keys[key] = true
		for choice_id: String in known:
			if choice_id.begins_with(store + "/"):
				keys[choice_id.trim_prefix(store + "/")] = true
		for key: String in keys:
			var value: Variant = snapshot.get(key)
			var hash_value: String = _choice_hash(value)
			if hash_value != str((known.get(store + "/" + key, {}) as Dictionary).get("hash", "")):
				result.append({"store": store, "key": key, "value": value, "hash": hash_value})
	return result


## "" for "no choice" (the original), otherwise a hash of the value.
func _choice_hash(value: Variant) -> String:
	if value == null or (value is String and value == ""):
		return ""
	return JSON.stringify(value, "", true).md5_text()


func _is_missing_function(response: Dictionary) -> bool:
	var status_code: int = int(response.get("status", 0))
	var text: String = str(response.get("error", "")) + " " + str(response.get("code", ""))
	return status_code == 404 or text.contains("PGRST202") or text.contains("Could not find the function")


func _state_path() -> String:
	return SaveManager.get_home_directory(_home_id).path_join("sync_state.json")


func _load_state() -> Dictionary:
	var state: Dictionary = {}
	var path: String = _state_path()
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			state = parsed
	for key: String in ["memories", "letters", "reads", "missing_media", "choices"]:
		if not state.get(key) is Dictionary:
			state[key] = {}
	state["last_revision"] = int(state.get("last_revision", 0))
	state["choice_revision"] = int(state.get("choice_revision", 0))
	return state


func _save_state() -> void:
	if _home_id == "" or _state.is_empty():
		return
	var path: String = _state_path()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var temporary: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save sync state (error %d)." % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(_state, "\t"))
	file.close()
	var rename_error: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))
	if rename_error != OK:
		push_warning("Could not replace sync state (error %d)." % rename_error)


func _save_conflict_copy(home_id: String, kind: String, row: Dictionary) -> void:
	var directory: String = SaveManager.get_home_directory(home_id).path_join("conflicts")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var file_name: String = "%s_%s_%d.json" % [kind, str(row.get("id", "unknown")), int(Time.get_unix_time_from_system())]
	var file: FileAccess = FileAccess.open(directory.path_join(file_name), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(row, "\t"))
		file.close()


func _error_text(response: Dictionary) -> String:
	var message: String = str(response.get("error", "Unknown server response."))
	return ("network:" + message) if int(response.get("status", 0)) == 0 else message
