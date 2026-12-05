extends Node
## Live check of the home design lock against the real Supabase project, with
## the two test accounts (like tools/live_sync_probe.gd). Each account keeps
## its own access token, so they act as two separate computers.
## Not part of the normal tests (needs the network and real accounts).
##
## Run: godot --headless --path . --scene res://tools/live_lock_probe.tscn -- <accounts.json>
##
## Scenarios: 1 A gets the lock; 2 B is read-only; 3 B's direct write is
## refused by the server; 4 A leaves and releases; 5 B gets it; 6 A stops
## renewing and the lease expires; 7 the expired lease cannot renew or write.

var _failures: int = 0
var _home_id: String = ""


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
	var token_a: String = await _token_for(accounts["a"])
	var home_a: String = _home_id
	var token_b: String = await _token_for(accounts["b"])
	if token_a == "" or token_b == "" or home_a == "" or home_a != _home_id:
		_finish("Both test accounts must sign in and share 'Test home A'.")
		return
	var a: DesignLock = DesignLock.new()
	var b: DesignLock = DesignLock.new()
	add_child(a)
	add_child(b)
	for lock: DesignLock in [a, b]:
		lock.remote_home_id = _home_id
		lock.lease_seconds = 15
	a.rpc_override = _rpc.bind(token_a)
	b.rpc_override = _rpc.bind(token_b)
	# A clean start: whatever an earlier run left behind is released or expires.
	await _rpc("release_home_design_lock", {"p_home_id": _home_id, "p_session_id": a.session_id}, token_a)

	_check(await a.acquire(), "1. A gets the editing lock (state %s %s)" % [a.state, a.message])
	_check(not await b.acquire() and b.state == "read_only", "2. B is read-only while A edits (state %s)" % b.state)
	_check(b.message == DesignLock.BUSY_TEXT, "2. B sees the busy message")
	var write_b: Dictionary = await _put_choice(token_b, "probe_lock_b")
	_check(not bool(write_b.get("ok", false)) and str(write_b.get("error", "")).contains("Someone else"), "3. the server refuses B's direct write (%s)" % str(write_b.get("error", "ok")))
	var write_a: Dictionary = await _put_choice(token_a, "probe_lock_a")
	_check(bool(write_a.get("ok", false)), "3. A's write goes through (%s)" % str(write_a.get("error", "ok")))
	_check(await a.renew(), "A renews its lease")
	await a.close_session()
	_check(a.state == "idle", "4. A leaves and releases the lock")
	_check(await b.acquire(), "5. B then gets the lock (state %s)" % b.state)
	var write_b2: Dictionary = await _put_choice(token_b, "probe_lock_b")
	_check(bool(write_b2.get("ok", false)), "5. B can now write (%s)" % str(write_b2.get("error", "ok")))
	await b.close_session()
	_check(await a.acquire(), "6. A gets the lock again")
	print("Waiting for A's 15 s lease to run out (A stops renewing, like a crash)...")
	await get_tree().create_timer(19.0).timeout
	_check(not a.is_editing() and a.commit_error() == DesignLock.EXPIRED_TEXT, "6. A's lease has expired on its own")
	_check(not await a.renew() and a.state == "expired", "7. an expired lease cannot be renewed")
	_check(await b.acquire(), "7. B takes the expired lock")
	var write_a2: Dictionary = await _put_choice(token_a, "probe_lock_a")
	_check(not bool(write_a2.get("ok", false)), "7. A's late write is refused while B holds it (%s)" % str(write_a2.get("error", "ok")))
	await b.close_session()
	# Leave the probe rows as "original" (null) and sign out.
	await _put_choice(token_a, "probe_lock_a", true)
	await _put_choice(token_a, "probe_lock_b", true)
	await SessionManager.sign_out()
	_finish("")


func _token_for(credentials: Dictionary) -> String:
	var result: Dictionary = await SessionManager.sign_in(str(credentials["email"]), str(credentials["password"]), false)
	_check(bool(result.get("ok", false)), "sign in %s" % str(credentials["email"]).get_slice("@", 0))
	await SessionManager.refresh_home()
	_home_id = ""
	for home: Dictionary in SessionManager.get_shared_homes():
		if str(home.get("name", "")) == "Test home A":
			_home_id = str(home["home_id"])
	return await SessionManager.get_valid_access_token()


func _rpc(function_name: String, payload: Dictionary, token: String) -> Dictionary:
	return await BackendClient.request_json("/rest/v1/rpc/" + function_name, HTTPClient.METHOD_POST, payload, token)


func _put_choice(token: String, key: String, clear: bool = false) -> Dictionary:
	return await _rpc("put_home_choices", {
		"p_home_id": _home_id,
		"p_changes": [{"store": "finishes", "key": key, "value": null if clear else {"wall": "", "floor": ""}}],
	}, token)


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
