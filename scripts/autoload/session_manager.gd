extends Node

signal session_changed

const SESSION_DIRECTORY: String = "user://auth"
const SESSION_FILE: String = "user://auth/session.json"
const AUTH_SIGN_UP_PATH: String = "/auth/v1/signup"
const AUTH_PASSWORD_PATH: String = "/auth/v1/token?grant_type=password"
const AUTH_REFRESH_PATH: String = "/auth/v1/token?grant_type=refresh_token"
const AUTH_LOGOUT_PATH: String = "/auth/v1/logout"
const REFRESH_BEFORE_EXPIRY_SECONDS: int = 45

var auth_state: String = "loading"
var status_message: String = "Checking account configuration..."
var session_restore_enabled: bool = true
var _session: Dictionary = {}
var _remember_device: bool = false
var _active_home: Dictionary = {}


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
	var validation_error: String = _validate_credentials(email, password)
	if validation_error != "":
		return {"ok": false, "error": validation_error}
	if display_name.strip_edges().length() > 80:
		return {"ok": false, "error": "Display name must be 80 characters or fewer."}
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
		_set_state(_offline_or_signed_out_state(), str(response.get("error", "Registration failed.")))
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
		_set_state(_offline_or_signed_out_state(), str(response.get("error", "Sign-in failed.")))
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


func refresh_home() -> Dictionary:
	var response: Dictionary = await _authenticated_rpc("get_my_home", {})
	if not bool(response.get("ok", false)):
		_active_home.clear()
		if not _session.is_empty():
			_set_state(
				"authenticated",
				"Signed in, but the shared home could not be loaded: %s"
				% str(response.get("error", "unknown server response"))
			)
		return response
	var home_data: Variant = response.get("data")
	if home_data is Array:
		home_data = home_data[0] if not home_data.is_empty() else null
	if home_data is Dictionary:
		_active_home = home_data.duplicate(true)
	else:
		_active_home.clear()
	if status_message.begins_with("Signed in, but the shared home could not be loaded"):
		status_message = "Signed in."
	session_changed.emit()
	return {"ok": true, "home": get_current_home()}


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
		# Replace any older "could not load the home" message.
		_set_state("authenticated", "You joined %s." % str(_active_home.get("name", "the shared home")))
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
		"/rest/v1/rpc/" + function_name,
		HTTPClient.METHOD_POST,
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
			"/rest/v1/rpc/" + function_name,
			HTTPClient.METHOD_POST,
			payload,
			str(_session.get("access_token", ""))
		)
	if int(result.get("status", 0)) == 401:
		var clear_error: String = _clear_saved_session()
		_session.clear()
		_active_home.clear()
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
	while thread.is_alive():
		await get_tree().process_frame
	return str(thread.wait_to_finish())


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
	if normalized_email == "" or not normalized_email.contains("@"):
		return "Enter a valid email address."
	if normalized_email.length() > 254:
		return "Email address must be 254 characters or fewer."
	if password.length() < 6:
		return "Password must contain at least 6 characters."
	if password.length() > 256:
		return "Password must be 256 characters or fewer."
	return ""


func _offline_or_signed_out_state() -> String:
	return "offline" if not BackendClient.is_configured else "signed_out"


func _set_state(next_state: String, message: String) -> void:
	auth_state = next_state
	status_message = message
	session_changed.emit()
