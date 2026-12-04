extends Node

var _failures: int = 0


func _enter_tree() -> void:
	SessionManager.session_restore_enabled = false


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting backend foundation tests.")
	var main_menu: PackedScene = load("res://scenes/main/main_menu.tscn")
	var menu: Node = main_menu.instantiate()
	get_tree().root.add_child(menu)
	await get_tree().process_frame

	var account_button: Button = menu.get_node(
		"CenterContainer/MenuPanel/MenuContents/AccountButton"
	)
	account_button.pressed.emit()
	_check(UIManager.is_account_panel_open(), "The main menu opens the account panel.")
	UIManager.close_topmost_overlay()
	_check(not UIManager.is_account_panel_open(), "Escape overlay handling closes the account panel.")

	var configured_before: bool = BackendClient.is_configured
	var configuration_error_before: String = BackendClient.configuration_error
	BackendClient.is_configured = false
	BackendClient.configuration_error = (
		"Supabase is not configured. The game will continue in offline mode."
	)
	var offline_result: Dictionary = await BackendClient.request_json(
		"/auth/v1/token",
		HTTPClient.METHOD_POST,
		{"email": "not-a-real-user@example.invalid"}
	)
	BackendClient.is_configured = configured_before
	BackendClient.configuration_error = configuration_error_before
	_check(not bool(offline_result.get("ok", false)), "Unconfigured backend requests fail closed.")
	_check(int(offline_result.get("status", -1)) == 0, "Offline mode does not start an HTTP request.")
	_check(
		str(offline_result.get("error", "")).contains("offline mode"),
		"Offline mode provides a clear configuration status."
	)
	_check(
		not SupabaseConfig._is_allowed_url("http://example.com", "development"),
		"Remote development URLs must use HTTPS."
	)
	_check(
		SupabaseConfig._is_allowed_url("http://127.0.0.1:54321", "development"),
		"Local Supabase development URLs may use HTTP."
	)
	_check(
		not SupabaseConfig._is_allowed_url("http://127.0.0.1:54321", "production"),
		"Production URLs must use HTTPS."
	)
	_check(
		not SupabaseConfig._is_allowed_url("https://example.com/extra-path", "production"),
		"Project URLs must be an origin, without an untrusted path."
	)
	_check(
		SupabaseConfig._looks_like_private_key("sb" + "_secret_do_not_use"),
		"Supabase secret-key format is rejected."
	)
	var migration_file: FileAccess = FileAccess.open(
		"res://supabase/migrations/20261202000000_shared_home_foundation.sql",
		FileAccess.READ
	)
	_check(migration_file != null, "The shared-home migration is present.")
	if migration_file != null:
		var migration: String = migration_file.get_as_text()
		migration_file.close()
		for required_sql: String in [
			"create table public.profiles",
			"create table public.homes",
			"create table public.home_members",
			"create table public.home_invitations",
			"alter table public.home_members enable row level security",
			"unique (home_id, user_id)",
			"home_members_single_owner_idx",
			"create policy \"profiles are editable by their owner\"",
			"revoke all on public.home_members from anon, authenticated",
			"join_home_with_invitation",
			"token_hash",
			"expires_at",
		]:
			_check(
				migration.to_lower().contains(required_sql.to_lower()),
				"Migration includes %s." % required_sql
			)

	# "Keep me signed in": the token is encrypted by the system, never plain.
	if SecureStore.is_available():
		var secret: String = "test-refresh-" + str(Time.get_ticks_usec())
		var stored: String = SecureStore.protect(secret)
		_check(stored != "" and not stored.contains(secret), "The sign-in token is stored encrypted, not as plain text.")
		_check(SecureStore.unprotect(stored) == secret, "The encrypted sign-in token can be read back on this computer.")
		_check(SecureStore.unprotect("bm90IGEgcmVhbCBibG9i") == "", "A damaged or foreign token is refused, not returned.")
		SecureStore.forget()
	else:
		print("Secure storage is not available on this OS; tokens are not saved.")

	menu.queue_free()
	await get_tree().process_frame
	if _failures == 0:
		print("Backend foundation tests passed.")
	else:
		push_error("%d backend foundation test(s) failed." % _failures)
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("FAILED: %s" % message)
