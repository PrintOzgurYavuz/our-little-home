extends Node

signal session_changed

const SESSION_DIRECTORY: String = "user://auth"
const SESSION_FILE: String = "user://auth/session.json"
const AUTH_SIGN_UP_PATH: String = "/auth/v1/signup"
const AUTH_PASSWORD_PATH: String = "/auth/v1/token?grant_type=password"
const AUTH_REFRESH_PATH: String = "/auth/v1/token?grant_type=refresh_token"
const AUTH_LOGOUT_PATH: String = "/auth/v1/logout"
const REFRESH_BEFORE_EXPIRY_SECONDS: int = 45
const MIN_PASSWORD_LENGTH: int = 6
const MAX_PASSWORD_LENGTH: int = 72
## Most people in one shared home, the owner included. The server enforces it
## (supabase/migrations/20261210000000_home_member_limit.sql); this is for texts.
const MAX_HOME_MEMBERS: int = 5

var auth_state: String = "loading"
var status_message: String = "Checking account configuration..."
var session_restore_enabled: bool = true
var _session: Dictionary = {}
var _remember_device: bool = false
var _active_home: Dictionary = {}
## Every shared home of the signed-in account, oldest membership first.
var _homes: Array[Dictionary] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_restore_saved_session")


func is_authenticated() -> bool:
	return (
		not _session.is_empty()
		and str(_session.get("access_token", "")) != ""
		and int(_session.get("expires_at", 0)) > int(Time.get_unix_time_from_system())
	)


func get_user() -> Dictionary:
	var user: Variant = _session.get("user", {})
	return user.duplicate(true) if user is Dictionary else {}


func get_current_home() -> Dictionary:
	return _active_home.duplicate(true)


## All shared homes of the account: [{home_id, name, role, joined_at}].
func get_shared_homes() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for home: Dictionary in _homes:
		result.append(home.duplicate(true))
	return result


func get_shared_home(home_id: String) -> Dictionary:
	for home: Dictionary in _homes:
		if str(home.get("home_id", "")) == home_id:
			return home.duplicate(true)
	return {}


## Makes one of the account's homes the current one (for invitations).
func select_home(home_id: String) -> void:
	var home: Dictionary = get_shared_home(home_id)
	if not home.is_empty():
		_active_home = home
		session_changed.emit()


func _remember_home(home: Dictionary) -> void:
	var home_id: String = str(home.get("home_id", ""))
	for index: int in range(_homes.size()):
		if str(_homes[index].get("home_id", "")) == home_id:
			_homes[index] = home.duplicate(true)
			return
	_homes.append(home.duplicate(true))


func ensure_session_valid() -> bool:
	if _session.is_empty() or not BackendClient.is_configured:
		return false
	var expires_at: int = int(_session.get("expires_at", 0))
	if expires_at > int(Time.get_unix_time_from_system()) + REFRESH_BEFORE_EXPIRY_SECONDS:
		return true
	_set_state("loading", "Refreshing your sign-in...")
	var result: Dictionary = await _refresh_session()
	if bool(result.get("ok", false)):
		var warning: String = str(result.get("warning", ""))
		_set_state(
			"authenticated",
			"Your session is active." if warning == "" else "Your session is active, but %s" % warning
		)
		return true
	_set_state(
		"offline" if int(result.get("status", 0)) == 0 else "signed_out",
		str(result.get("error", "Your session expired. Sign in again."))
	)
	return false


func register_account(
	email: String,
	password: String,
	display_name: String,
	remember_device: bool
) -> Dictionary:
	if display_name.strip_edges() == "":
		return {"ok": false, "error": "Not accepted: enter your name (it is shown to the people you share a home with)."}
	if display_name.strip_edges().length() > 80:
		return {"ok": false, "error": "Not accepted: your name must be 80 characters or fewer."}
	var validation_error: String = _validate_credentials(email, password)
	if validation_error != "":
		return {"ok": false, "error": validation_error}
	_set_state("loading", "Creating your account...")
	var response: Dictionary = await BackendClient.request_json(
		AUTH_SIGN_UP_PATH,
		HTTPClient.METHOD_POST,
		{
			"email": email.strip_edges(),
			"password": password,
			"data": {"display_name": display_name.strip_edges()},
		}
	)
	if not bool(response.get("ok", false)):
		response["error"] = _friendly_auth_error(response, "sign_up")
		_set_state(_offline_or_signed_out_state(), str(response["error"]))
		return response
	var response_data: Variant = response.get("data")
	if not response_data is Dictionary:
		_set_state("signed_out", "Supabase returned an unexpected registration response.")
		return {"ok": false, "error": status_message}
	if not _apply_auth_response(response_data, {}):
		_set_state(
			"signed_out",
			"Account created. Check your email to confirm it, then sign in."
		)
		return {
			"ok": true,
			"confirmation_required": true,
			"message": status_message,
		}
	_remember_device = remember_device
	var storage_message: String = await _persist_or_clear_session()
	_set_state(
		"authenticated",
		"Account created and signed in."
		if storage_message == ""
		else "Account created and signed in, but %s" % storage_message
	)
	await refresh_home()
	return {"ok": true, "user": get_user()}


func sign_in(email: String, password: String, remember_device: bool) -> Dictionary:
	var validation_error: String = _validate_credentials(email, password)
	if validation_error != "":
		return {"ok": false, "error": validation_error}
	_set_state("loading", "Signing in...")
	var response: Dictionary = await BackendClient.request_json(
		AUTH_PASSWORD_PATH,
		HTTPClient.METHOD_POST,
		{"email": email.strip_edges(), "password": password}
	)
	if not bool(response.get("ok", false)):
		response["error"] = _friendly_auth_error(response, "sign_in")
		_set_state(_offline_or_signed_out_state(), str(response["error"]))
		return response
	var response_data: Variant = response.get("data")
	if not response_data is Dictionary or not _apply_auth_response(response_data, {}):
		_set_state("signed_out", "Supabase returned an unexpected sign-in response.")
		return {"ok": false, "error": status_message}
	_remember_device = remember_device
	var storage_message: String = await _persist_or_clear_session()
	_set_state(
		"authenticated",
		"Signed in." if storage_message == "" else "Signed in, but %s" % storage_message
	)
	await refresh_home()
	return {"ok": true, "user": get_user()}


func sign_out() -> Dictionary:
	var remote_result: Dictionary = {"ok": true}
	if not _session.is_empty():
		if BackendClient.is_configured:
			remote_result = await BackendClient.request_json(
				AUTH_LOGOUT_PATH,
				HTTPClient.METHOD_POST,
				{},
				str(_session.get("access_token", ""))
			)
		else:
			remote_result = {
				"ok": false,
				"error": "Supabase is not configured, so server token revocation could not be attempted.",
			}
	var storage_error: String = _clear_saved_session()
	_session.clear()
	_active_home.clear()
	_homes.clear()
	_remember_device = false
	if bool(remote_result.get("ok", false)):
		var message: String = "Signed out on this device."
		if storage_error != "":
			message += " " + storage_error
		_set_state("signed_out" if BackendClient.is_configured else "offline", message)
		return {"ok": storage_error == "", "error": storage_error}
	var logout_error: String = (
		"Signed out locally, but the server could not confirm token revocation: %s"
		% str(remote_result.get("error", "unknown network error"))
	)
	if storage_error != "":
		logout_error += " " + storage_error
	_set_state(
		"signed_out",
		logout_error
	)
	return {"ok": false, "error": status_message}


## Current access token after refreshing it if it is about to expire, or ""
## when signed out/offline. For SyncManager; never log or store it.
func get_valid_access_token() -> String:
	if not await ensure_session_valid():
		return ""
	return str(_session.get("access_token", ""))


## RPC with the same refresh/retry rules as the home functions.
func call_rpc(function_name: String, payload: Dictionary) -> Dictionary:
	return await _authenticated_rpc(function_name, payload)


## Reloads every shared home the account belongs to. Kept under its old name
## because many screens call it.
func refresh_home() -> Dictionary:
	var user_id: String = str(get_user().get("id", ""))
	var response: Dictionary = await _authenticated_request(
		"/rest/v1/home_members?select=home_id,role,joined_at,homes(name)&user_id=eq.%s&order=joined_at.asc" % user_id.uri_encode(),
		HTTPClient.METHOD_GET,
		{}
	)
	if not bool(response.get("ok", false)):
		if not _session.is_empty():
			_set_state(
				"authenticated",
				"Signed in, but your shared homes could not be loaded: %s"
				% str(response.get("error", "unknown server response"))
			)
		return response
	var homes: Array[Dictionary] = []
	var rows: Variant = response.get("data")
	if rows is Array:
		for row: Variant in rows:
			if not row is Dictionary:
				continue
			var home_info: Variant = (row as Dictionary).get("homes")
			homes.append({
				"home_id": str(row.get("home_id", "")),
				"name": str((home_info as Dictionary).get("name", "Shared home")) if home_info is Dictionary else "Shared home",
				"role": str(row.get("role", "member")),
				"joined_at": str(row.get("joined_at", "")),
			})
	_homes = homes
	var previous_id: String = str(_active_home.get("home_id", ""))
	_active_home = get_shared_home(previous_id)
	if _active_home.is_empty() and not _homes.is_empty():
		_active_home = _homes[0].duplicate(true)
	if status_message.begins_with("Signed in, but"):
		status_message = "Signed in."
	session_changed.emit()
	return {"ok": true, "home": get_current_home(), "homes": get_shared_homes()}


func create_home(home_name: String) -> Dictionary:
	if home_name.strip_edges() == "":
		return {"ok": false, "error": "Enter a name for your shared home."}
	if home_name.strip_edges().length() > 80:
		return {"ok": false, "error": "Home name must be 80 characters or fewer."}
	var response: Dictionary = await _authenticated_rpc(
		"create_home",
		{"p_name": home_name.strip_edges()}
	)
	if bool(response.get("ok", false)) and response.get("data") is Dictionary:
		_active_home = response["data"].duplicate(true)
		_remember_home(_active_home)
		session_changed.emit()
	return response


func create_home_invitation(home_id: String) -> Dictionary:
	if home_id == "":
		return {"ok": false, "error": "Create or select a shared home first."}
	return await _authenticated_rpc(
		"create_home_invitation",
		{"p_home_id": home_id}
	)


func join_home_invitation(invitation_code: String) -> Dictionary:
	if invitation_code.strip_edges() == "":
		return {"ok": false, "error": "Enter the invitation code."}
	var response: Dictionary = await _authenticated_rpc(
		"join_home_with_invitation",
		{"p_token": invitation_code.strip_edges().to_lower()}
	)
	if bool(response.get("ok", false)) and response.get("data") is Dictionary:
		_active_home = response["data"].duplicate(true)
		_remember_home(_active_home)
		# Replace any older "could not load the home" message.
		_set_state("authenticated", "You joined %s." % str(_active_home.get("name", "the shared home")))
	return response


## Owner only. Renames a shared home on the server and in the local list.
func rename_home(home_id: String, home_name: String) -> Dictionary:
	var clean_name: String = home_name.strip_edges()
	if clean_name == "":
		return {"ok": false, "error": "Enter a name for the home."}
	if clean_name.length() > 80:
		return {"ok": false, "error": "Home name must be 80 characters or fewer."}
	var response: Dictionary = await _authenticated_rpc("rename_home", {"p_home_id": home_id, "p_name": clean_name})
	if bool(response.get("ok", false)):
		for home: Dictionary in _homes:
			if str(home.get("home_id", "")) == home_id:
				home["name"] = clean_name
		if str(_active_home.get("home_id", "")) == home_id:
			_active_home["name"] = clean_name
		session_changed.emit()
	return response


## Leaves a shared home. The home and its photos and letters stay on the
## server for the other members; only this account's membership goes.
func leave_home(home_id: String) -> Dictionary:
	var response: Dictionary = await _authenticated_rpc("leave_home", {"p_home_id": home_id})
	if bool(response.get("ok", false)):
		var kept: Array[Dictionary] = []
		for home: Dictionary in _homes:
			if str(home.get("home_id", "")) != home_id:
				kept.append(home)
		_homes = kept
		if str(_active_home.get("home_id", "")) == home_id:
			_active_home = _homes[0].duplicate(true) if not _homes.is_empty() else {}
		session_changed.emit()
	return response


func revoke_home_invitation(invitation_id: String) -> Dictionary:
	if invitation_id == "":
		return {"ok": false, "error": "There is no invitation to revoke."}
	return await _authenticated_rpc(
		"revoke_home_invitation",
		{"p_invitation_id": invitation_id}
	)


func _restore_saved_session() -> void:
	if not session_restore_enabled:
		return
	if not BackendClient.is_configured:
		_set_state("offline", BackendClient.configuration_error)
		return
	var saved_session: Dictionary = await _read_saved_session()
	if saved_session.has("_error"):
		_set_state("signed_out", str(saved_session["_error"]))
		return
	if saved_session.is_empty():
		_set_state("signed_out", "Online services are configured. Sign in or continue offline.")
		return
	_remember_device = true
	_session = {"refresh_token": str(saved_session.get("refresh_token", ""))}
	var saved_user: Variant = saved_session.get("user", {})
	if saved_user is Dictionary:
		_session["user"] = saved_user.duplicate(true)
	var refresh_token: String = str(_session.get("refresh_token", ""))
	if refresh_token == "":
		_set_state("signed_out", "No reusable session was found. Sign in again.")
		return
	_set_state("loading", "Restoring your session...")
	var refresh_result: Dictionary = await _refresh_session()
	if bool(refresh_result.get("ok", false)):
		var warning: String = str(refresh_result.get("warning", ""))
		_set_state(
			"authenticated",
			"Your session has been restored."
			if warning == ""
			else "Your session was restored, but %s" % warning
		)
		await refresh_home()
	elif int(refresh_result.get("status", 0)) == 0:
		_set_state("offline", str(refresh_result.get("error", "Could not connect to Supabase.")))
	else:
		_set_state("signed_out", str(refresh_result.get("error", "Your session expired. Sign in again.")))


func _authenticated_rpc(function_name: String, payload: Dictionary) -> Dictionary:
	return await _authenticated_request("/rest/v1/rpc/" + function_name, HTTPClient.METHOD_POST, payload)


func _authenticated_request(path: String, method: HTTPClient.Method, payload: Dictionary) -> Dictionary:
	if not BackendClient.is_configured:
		return {"ok": false, "status": 0, "error": BackendClient.configuration_error}
	if _session.is_empty():
		return {"ok": false, "status": 401, "error": "Sign in to use shared-home features."}
	var expires_at: int = int(_session.get("expires_at", 0))
	if expires_at <= int(Time.get_unix_time_from_system()) + REFRESH_BEFORE_EXPIRY_SECONDS:
		var refresh_result: Dictionary = await _refresh_session()
		if not bool(refresh_result.get("ok", false)):
			_set_state(
				_offline_or_signed_out_state(),
				str(refresh_result.get("error", "Your session could not be refreshed."))
			)
			return refresh_result
		var refresh_warning: String = str(refresh_result.get("warning", ""))
		if refresh_warning != "":
			_set_state("authenticated", refresh_warning)
	var result: Dictionary = await BackendClient.request_json(
		path,
		method,
		payload,
		str(_session.get("access_token", ""))
	)
	if int(result.get("status", 0)) == 401:
		var retry_refresh: Dictionary = await _refresh_session()
		if not bool(retry_refresh.get("ok", false)):
			_set_state(
				_offline_or_signed_out_state(),
				str(retry_refresh.get("error", "Your session could not be refreshed."))
			)
			return retry_refresh
		var retry_warning: String = str(retry_refresh.get("warning", ""))
		if retry_warning != "":
			_set_state("authenticated", retry_warning)
		result = await BackendClient.request_json(
			path,
			method,
			payload,
			str(_session.get("access_token", ""))
		)
	if int(result.get("status", 0)) == 401:
		var clear_error: String = _clear_saved_session()
		_session.clear()
		_active_home.clear()
		_homes.clear()
		_remember_device = false
		_set_state(
			"signed_out",
			"Your session expired. Sign in again."
			if clear_error == ""
			else "Your session expired. Sign in again. " + clear_error
		)
	return result


func _refresh_session() -> Dictionary:
	var refresh_token: String = str(_session.get("refresh_token", ""))
	if refresh_token == "":
		return {"ok": false, "status": 401, "error": "Sign in again to restore your session."}
	var response: Dictionary = await BackendClient.request_json(
		AUTH_REFRESH_PATH,
		HTTPClient.METHOD_POST,
		{"refresh_token": refresh_token}
	)
	if not bool(response.get("ok", false)):
		if int(response.get("status", 0)) in [400, 401, 403]:
			var clear_error: String = _clear_saved_session()
			_session.clear()
			_remember_device = false
			if clear_error != "":
				response["error"] = str(response.get("error", "Session expired.")) + " " + clear_error
		return response
	var response_data: Variant = response.get("data")
	if not response_data is Dictionary or not _apply_auth_response(response_data, get_user()):
		var clear_error: String = _clear_saved_session()
		_session.clear()
		_remember_device = false
		var error_message: String = "Supabase returned an invalid refresh response."
		if clear_error != "":
			error_message += " " + clear_error
		return {"ok": false, "status": 502, "error": error_message}
	var storage_warning: String = await _persist_or_clear_session()
	return {"ok": true, "warning": storage_warning}


func _apply_auth_response(response_data: Dictionary, previous_user: Dictionary) -> bool:
	var access_token: String = str(response_data.get("access_token", ""))
	var refresh_token: String = str(response_data.get("refresh_token", ""))
	var user_data: Variant = response_data.get("user", previous_user)
	if access_token == "" or refresh_token == "" or not user_data is Dictionary:
		return false
	var user_id: String = str(user_data.get("id", ""))
	if user_id == "":
		return false
	var expiration: int = int(response_data.get("expires_at", 0))
	if expiration <= 0:
		expiration = int(Time.get_unix_time_from_system()) + int(response_data.get("expires_in", 3600))
	_session = {
		"access_token": access_token,
		"refresh_token": refresh_token,
		"expires_at": expiration,
		"user": user_data.duplicate(true),
	}
	return true


func _persist_or_clear_session() -> String:
	if not _remember_device:
		return _clear_saved_session()
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(SESSION_DIRECTORY)
	)
	if directory_error != OK:
		push_warning("Could not create session storage directory (error %d)." % directory_error)
		return "the remembered session could not be stored for restart."
	if not SecureStore.is_available():
		# Never write the token in plain text; the player signs in next time.
		_clear_saved_session()
		return "this computer has no secure storage, so you will need to sign in again next time."
	var protected_token: String = await _in_background(SecureStore.protect.bind(str(_session.get("refresh_token", ""))))
	if protected_token == "":
		_clear_saved_session()
		return "the sign-in could not be stored securely, so you will need to sign in again next time."
	var user_data: Dictionary = get_user()
	var document: Dictionary = {
		"version": 2,
		"protection": SecureStore.method(),
		"refresh_token_protected": protected_token,
		"user": {
			"id": str(user_data.get("id", "")),
			"email": str(user_data.get("email", "")),
		},
	}
	var file: FileAccess = FileAccess.open(SESSION_FILE, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write the local session file (error %d)." % FileAccess.get_open_error())
		return "the remembered session could not be stored for restart."
	file.store_string(JSON.stringify(document))
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK:
		push_warning("Could not finish writing the local session file (error %d)." % write_error)
		return "the remembered session could not be stored for restart."
	return ""


func _read_saved_session() -> Dictionary:
	if not FileAccess.file_exists(SESSION_FILE):
		return {}
	var file: FileAccess = FileAccess.open(SESSION_FILE, FileAccess.READ)
	if file == null:
		return {"_error": "Could not read the saved session. The file was preserved; sign in again."}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or int(parsed.get("version", 0)) not in [1, 2]:
		return {"_error": "The saved session is unreadable. Sign in again; the file was preserved."}
	if int(parsed.get("version", 0)) == 2:
		var stored: String = str(parsed.get("refresh_token_protected", ""))
		if str(parsed.get("protection", "")) != SecureStore.method() or stored == "":
			return {"_error": "The saved sign-in belongs to another kind of computer. Sign in again."}
		var token: String = await _in_background(SecureStore.unprotect.bind(stored))
		if token == "":
			return {"_error": "The saved sign-in could not be unlocked on this computer. Sign in again."}
		parsed["refresh_token"] = token
	return parsed


## Runs a slow, blocking call (PowerShell/Keychain) on a thread so the game
## does not stutter, and waits for it without blocking frames.
func _in_background(call: Callable) -> String:
	var thread: Thread = Thread.new()
	if thread.start(call) != OK:
		return str(call.call())
	_threads.append(thread)
	while thread.is_alive():
		await get_tree().process_frame
	_threads.erase(thread)
	return str(thread.wait_to_finish())


## Threads still running; quitting waits for them (a Thread freed while it
## runs crashes the engine on exit).
var _threads: Array[Thread] = []


func _exit_tree() -> void:
	for thread: Thread in _threads:
		thread.wait_to_finish()
	_threads.clear()


func _clear_saved_session() -> String:
	SecureStore.forget()
	if FileAccess.file_exists(SESSION_FILE):
		var remove_error: Error = DirAccess.remove_absolute(
			ProjectSettings.globalize_path(SESSION_FILE)
		)
		if remove_error != OK:
			push_warning("Could not remove the saved session file (error %d)." % remove_error)
			return "The saved local session file could not be removed (error %d)." % remove_error
	return ""


func _validate_credentials(email: String, password: String) -> String:
	var normalized_email: String = email.strip_edges()
	if normalized_email == "":
		return "Not accepted: enter your email address."
	var email_pattern: RegEx = RegEx.new()
	email_pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")
	if email_pattern.search(normalized_email) == null:
		return "Not accepted: \"%s\" is not a complete email address (like name@example.com)." % normalized_email
	if normalized_email.length() > 254:
		return "Not accepted: the email address is longer than 254 characters."
	if password == "":
		return "Not accepted: enter your password."
	if password.length() < MIN_PASSWORD_LENGTH:
		return "Not accepted: the password is too short (%d characters; at least %d are needed)." % [password.length(), MIN_PASSWORD_LENGTH]
	if password.length() > MAX_PASSWORD_LENGTH:
		return "Not accepted: the password is too long (%d characters; at most %d are allowed)." % [password.length(), MAX_PASSWORD_LENGTH]
	return ""


## Turns Supabase Auth errors into a sentence that says why it was refused.
## Supabase does not reveal whether an email has an account on a failed
## sign-in (so strangers cannot probe addresses); the message says so plainly.
func _friendly_auth_error(response: Dictionary, action: String) -> String:
	var status: int = int(response.get("status", 0))
	if status == 0:
		return str(response.get("error", "Could not reach the server. Check your internet connection."))
	var data: Variant = response.get("data")
	var code: String = ""
	var raw: String = str(response.get("error", ""))
	if data is Dictionary:
		code = str((data as Dictionary).get("error_code", (data as Dictionary).get("code", "")))
	var lowered: String = (code + " " + raw).to_lower()
	if "invalid_credentials" in lowered or "invalid login credentials" in lowered:
		return "Not signed in: no account matches this email and password. Check both, or choose \"Create an account\" if you do not have one yet."
	if "email_not_confirmed" in lowered:
		return "Not signed in: this account's email address has not been confirmed yet."
	if "user_already_exists" in lowered or "already registered" in lowered or "email_exists" in lowered:
		return "Not created: an account with this email already exists. Sign in instead."
	if "weak_password" in lowered or "password should" in lowered:
		return "Not accepted: the server says the password is too weak (%s)." % raw
	if "email_address_invalid" in lowered or "unable to validate email" in lowered or "invalid format" in lowered:
		return "Not accepted: the server did not accept this email address."
	if "signup_disabled" in lowered or "signups not allowed" in lowered:
		return "Not created: creating new accounts is turned off on the server."
	if status == 429 or "rate_limit" in lowered:
		return "Too many attempts in a short time. Wait a minute and try again."
	var prefix: String = "Not signed in" if action == "sign_in" else "Not created"
	return "%s: %s" % [prefix, raw if raw != "" else "the server refused the request (HTTP %d)." % status]


func _offline_or_signed_out_state() -> String:
	return "offline" if not BackendClient.is_configured else "signed_out"


func _set_state(next_state: String, message: String) -> void:
	auth_state = next_state
	status_message = message
	session_changed.emit()
