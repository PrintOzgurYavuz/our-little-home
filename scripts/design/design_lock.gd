extends Node
class_name DesignLock
## The home design lock: only one person at a time may change the home's
## furniture, wall and floor finishes and materials (the Study computer).
##
## A lease, not a flag: whoever holds it renews it every HEARTBEAT_SECONDS; a
## game that crashes or loses its connection stops renewing, and after
## LEASE_SECONDS the lock frees itself. An expired lease never authorises a
## change again: renew refuses it and the editor has to take the lock anew,
## which only works if nobody else took it meanwhile.
##
## Two backends:
## - A shared home (signed in): the Supabase functions of
##   supabase/migrations/20261208000000_home_design_lock.sql. The server also
##   refuses choice writes (put_home_choices) while someone else holds the lock.
## - A home kept only on this computer: a folder in the home's save folder,
##   created atomically (make_dir fails when it exists), with the lease inside.
##   This guards against two copies of the game on one computer.
##
## SaveManager.design_write_guard calls write_guard(), so a write that does not
## come through an active editing session is refused too (old panels, tools).

signal changed

const LEASE_SECONDS: int = 45
const HEARTBEAT_SECONDS: float = 12.0
## Our own view of the lease ends this much earlier than the server's, for
## network time and clock differences.
const SAFETY_SECONDS: float = 6.0
const LOCAL_FOLDER: String = "design_lock.d"
const LOCAL_FILE: String = "lease.json"

const BUSY_TEXT: String = "Home customization is currently being used by another player. You can browse the rooms, but editing is temporarily unavailable."
const OFFLINE_TEXT: String = "Changing a shared home needs a connection, so that only one of you edits at a time. You can browse the rooms."
const EXPIRED_TEXT: String = "Your editing time ran out (the connection was lost for a while). Nothing more can be applied until editing is taken again."
const CLOSED_TEXT: String = "Change the home's furniture and colours at the computer in the Study."

## idle: no session. checking: asking. editing: we hold the lock.
## read_only: someone else holds it. offline: a shared home without a server.
## expired: our lease ran out.
var state: String = "idle"
var message: String = ""
var holder_name: String = ""
var session_id: String = ""
## "" while editing a home kept on this computer.
var remote_home_id: String = ""
## The lease asked for (the server keeps it between 15 and 120 s).
var lease_seconds: int = LEASE_SECONDS

## Tests: func(name: String, payload: Dictionary) -> Dictionary like SessionManager.call_rpc.
var rpc_override: Callable
## Tests: func() -> float, the unix time.
var clock_override: Callable
## Tests: where the local lease folder lives (default: the home's save folder).
var local_root_override: String = ""

var _lease_until: float = 0.0
var _timer: Timer
var _busy: bool = false


func _init() -> void:
	name = "DesignLock"
	session_id = _new_session_id()


func _ready() -> void:
	_timer = Timer.new()
	_timer.wait_time = HEARTBEAT_SECONDS
	_timer.timeout.connect(_on_heartbeat)
	add_child(_timer)


func _exit_tree() -> void:
	# A game that quits releases a local lease at once; a remote one expires.
	if state == "editing" and remote_home_id == "":
		_release_local()


static func _new_session_id() -> String:
	var bytes: PackedByteArray = Crypto.new().generate_random_bytes(16)
	var hex: String = bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4), hex.substr(16, 4), hex.substr(20, 12)]


func now() -> float:
	return float(clock_override.call()) if clock_override.is_valid() else Time.get_unix_time_from_system()


func is_editing() -> bool:
	return state == "editing" and now() < _lease_until


func seconds_left() -> float:
	return maxf(_lease_until - now(), 0.0) if state == "editing" else 0.0


## "" when a change may be saved now, else why not.
func commit_error() -> String:
	if is_editing():
		return ""
	match state:
		"editing", "expired":
			return EXPIRED_TEXT
		"read_only":
			return BUSY_TEXT
		"offline":
			return OFFLINE_TEXT
		"checking":
			return "Still checking whether the home can be edited."
	return CLOSED_TEXT


## SaveManager asks this before writing a furniture, finish or material choice.
func write_guard() -> String:
	if state != "idle":
		return commit_error()
	# No editing session: a home kept on this computer may still be changed
	# (tools, old panels) unless another copy of the game holds its lease.
	if _shared_home_id() != "":
		return CLOSED_TEXT
	var lease: Dictionary = _read_local_lease()
	if not lease.is_empty() and float(lease.get("expires_at", 0.0)) > now() and str(lease.get("session_id", "")) != session_id:
		return BUSY_TEXT
	return ""


## Starts an editing session for the active home. Returns true when this
## session may edit; otherwise state says why (read_only, offline).
func open_session() -> bool:
	remote_home_id = _shared_home_id()
	_set_state("checking", "")
	var acquired: bool = await acquire()
	_timer.start()
	return acquired


## Ends the session and gives the lock back.
func close_session() -> void:
	_timer.stop()
	if state == "editing" or state == "expired":
		if remote_home_id != "":
			await _rpc("release_home_design_lock", {"p_home_id": remote_home_id, "p_session_id": session_id})
		else:
			_release_local()
	_lease_until = 0.0
	holder_name = ""
	_set_state("idle", "")


## Takes the lock if it is free, expired or already ours.
func acquire() -> bool:
	if remote_home_id != "":
		var started: float = now()
		var response: Dictionary = await _rpc("acquire_home_design_lock", {
			"p_home_id": remote_home_id, "p_session_id": session_id, "p_lease_seconds": lease_seconds,
		})
		if not bool(response.get("ok", false)):
			_set_state("offline", OFFLINE_TEXT)
			return false
		var data: Dictionary = response.get("data", {}) if response.get("data") is Dictionary else {}
		if bool(data.get("acquired", false)):
			_lease_until = started + float(data.get("expires_in", lease_seconds)) - SAFETY_SECONDS
			holder_name = ""
			_set_state("editing", "")
			return true
		holder_name = str(data.get("holder_name", ""))
		var text: String = BUSY_TEXT
		if bool(data.get("same_person", false)):
			text = "This home is being changed in another copy of the game signed in to your account. You can browse the rooms here."
		_set_state("read_only", text)
		return false
	return _acquire_local()


## Renews our lease. Returns false (and the state becomes expired) when the
## lease is gone; a network error keeps the state until the lease runs out.
func renew() -> bool:
	if state != "editing":
		return false
	if not is_editing():
		_set_state("expired", EXPIRED_TEXT)
		return false
	if remote_home_id != "":
		var started: float = now()
		var response: Dictionary = await _rpc("renew_home_design_lock", {
			"p_home_id": remote_home_id, "p_session_id": session_id, "p_lease_seconds": lease_seconds,
		})
		if not bool(response.get("ok", false)):
			return is_editing()
		var data: Dictionary = response.get("data", {}) if response.get("data") is Dictionary else {}
		if not bool(data.get("renewed", false)):
			_set_state("expired", EXPIRED_TEXT)
			return false
		_lease_until = started + float(data.get("expires_in", lease_seconds)) - SAFETY_SECONDS
		return true
	var lease: Dictionary = _read_local_lease()
	if str(lease.get("session_id", "")) != session_id or float(lease.get("expires_at", 0.0)) <= now():
		_set_state("expired", EXPIRED_TEXT)
		return false
	return _write_local_lease()


func _on_heartbeat() -> void:
	if _busy:
		return
	_busy = true
	if state == "editing":
		await renew()
	elif state in ["read_only", "offline", "expired"]:
		# Someone else may have finished: take the lock as soon as it is free.
		await acquire()
	_busy = false


func _set_state(next_state: String, next_message: String) -> void:
	var different: bool = next_state != state or next_message != message
	state = next_state
	message = next_message
	if different:
		changed.emit()


func _shared_home_id() -> String:
	var home_id: String = SaveManager.active_home_id
	if home_id == "" or SaveManager.is_offline_home(home_id):
		return ""
	return home_id


func _rpc(function_name: String, payload: Dictionary) -> Dictionary:
	if rpc_override.is_valid():
		return await rpc_override.call(function_name, payload)
	return await SessionManager.call_rpc(function_name, payload)


# --- The lease of a home kept on this computer ----------------------------------

func _local_folder() -> String:
	var root: String = local_root_override
	if root == "":
		root = SaveManager.get_home_directory(SaveManager.active_home_id)
		if root == "":
			root = "user://"
	return root.path_join(LOCAL_FOLDER)


func _read_local_lease() -> Dictionary:
	var path: String = _local_folder().path_join(LOCAL_FILE)
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {"expires_at": 0.0}


func _acquire_local() -> bool:
	var folder: String = _local_folder()
	for attempt: int in 2:
		var error: Error = DirAccess.make_dir_recursive_absolute(folder.get_base_dir())
		error = DirAccess.make_dir_absolute(folder)
		if error == OK:
			if _write_local_lease():
				holder_name = ""
				_set_state("editing", "")
				return true
			_set_state("offline", "The editing lock could not be written to the save folder.")
			return false
		var lease: Dictionary = _read_local_lease()
		if str(lease.get("session_id", "")) == session_id and float(lease.get("expires_at", 0.0)) > now():
			_write_local_lease()
			_set_state("editing", "")
			return true
		if not lease.is_empty() and float(lease.get("expires_at", 0.0)) > now():
			break
		if lease.is_empty() and attempt == 0 and _folder_is_new(folder):
			# Another game is creating it right now (no lease file yet).
			break
		# Expired, or left behind by a crash: move it away atomically, then retry.
		var stale: String = folder + ".stale-" + _new_session_id().substr(0, 8)
		if DirAccess.rename_absolute(folder, stale) == OK:
			_remove_folder(stale)
	holder_name = ""
	_set_state("read_only", BUSY_TEXT)
	return false


func _folder_is_new(folder: String) -> bool:
	var modified: int = FileAccess.get_modified_time(folder)
	return modified > 0 and now() - float(modified) < 5.0


func _write_local_lease() -> bool:
	var path: String = _local_folder().path_join(LOCAL_FILE)
	var expires: float = now() + float(lease_seconds)
	var file: FileAccess = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"session_id": session_id, "expires_at": expires}))
	file.close()
	if DirAccess.rename_absolute(path + ".tmp", path) != OK:
		return false
	_lease_until = expires - SAFETY_SECONDS
	return true


func _release_local() -> void:
	var lease: Dictionary = _read_local_lease()
	if str(lease.get("session_id", "")) != session_id:
		return
	var folder: String = _local_folder()
	var gone: String = folder + ".released-" + _new_session_id().substr(0, 8)
	if DirAccess.rename_absolute(folder, gone) == OK:
		_remove_folder(gone)


static func _remove_folder(folder: String) -> void:
	for file_name: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file_name))
	DirAccess.remove_absolute(folder)
