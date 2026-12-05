extends Node
## Live check of live togetherness against the real Supabase project, with
## the two test accounts. Each account has its own token and its own
## WebSocket, as two computers would.
## Not part of the normal tests (needs the network and real accounts).
##
## Run: godot --headless --path . --scene res://tools/live_together_probe.tscn -- <accounts.json>
##
## Checks: both join the home's private channel; each sees the other
## (presence); a move and a "changed" hint arrive on the other side; a
## channel of a home the account is not in is refused; the public key alone
## (no sign-in) is refused; leaving shows on the other side.

const WAIT_SECONDS: float = 15.0

var _failures: int = 0
var _home_id: String = ""


func _ready() -> void:
	SessionManager.session_restore_enabled = false
	SyncManager.automatic = false
	LiveHome.enabled = false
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
	var url: String = BackendClient.realtime_url()
	var topic: String = "home:" + _home_id
	var a: LiveChannel = _channel()
	var b: LiveChannel = _channel()
	var started: int = Time.get_ticks_msec()
	a.open(url, token_a, topic, "probe-a", {"name": "Probe A", "kind": "male"})
	b.open(url, token_b, topic, "probe-b", {"name": "Probe B", "kind": "female"})
	await _until(func() -> bool: return a.is_joined() and b.is_joined() or a.state == "refused" or b.state == "refused")
	_check(a.is_joined() and b.is_joined(), "1. both accounts join the home's private channel (a %s %s, b %s %s) in %d ms" % [a.state, a.last_error, b.state, b.last_error, Time.get_ticks_msec() - started])
	await _until(func() -> bool: return a.others().has("probe-b") and b.others().has("probe-a"))
	_check(a.others().has("probe-b") and str(a.others().get("probe-b", {}).get("name", "")) == "Probe B", "2. A sees B is home (presence)")
	_check(b.others().has("probe-a"), "2. B sees A is home (presence)")

	var at_b: Array = []
	b.broadcast_received.connect(func(event_name: String, payload: Dictionary, from_key: String) -> void: at_b.append([event_name, payload, from_key, Time.get_ticks_msec()]))
	var at_a: Array = []
	a.broadcast_received.connect(func(event_name: String, payload: Dictionary, from_key: String) -> void: at_a.append([event_name, payload, from_key]))
	var sent_at: int = Time.get_ticks_msec()
	a.broadcast("move", {"position": [1.5, 0.0, 2.5], "speed": 1.2, "kind": "male"})
	await _until(func() -> bool: return not at_b.is_empty())
	_check(not at_b.is_empty() and at_b[0][0] == "move" and at_b[0][2] == "probe-a", "3. A's move reaches B")
	if not at_b.is_empty():
		print("   move took %d ms" % (int(at_b[0][3]) - sent_at))
		_check(float((at_b[0][1] as Dictionary)["position"][0]) == 1.5, "3. the position arrives unchanged")
	b.broadcast("changed", {})
	await _until(func() -> bool: return not at_a.is_empty())
	_check(not at_a.is_empty() and at_a[0][0] == "changed", "4. B's 'changed' hint reaches A")
	await _frames(20)
	_check(at_a.size() == 1 and at_b.size() == 1, "4. nobody gets their own messages back")

	var stranger_home: LiveChannel = _channel()
	stranger_home.open(url, token_a, "home:00000000-0000-4000-8000-000000000000", "probe-s", {"name": "Stranger"})
	var anonymous: LiveChannel = _channel()
	anonymous.open(url, "", topic, "probe-anon", {"name": "Nobody"})
	await _until(func() -> bool: return stranger_home.state in ["refused", "retrying"] and anonymous.state in ["refused", "retrying"] or stranger_home.is_joined() or anonymous.is_joined())
	await _frames(30)
	_check(not stranger_home.is_joined(), "5. a home the account is not in is refused (%s: %s)" % [stranger_home.state, stranger_home.last_error])
	_check(not anonymous.is_joined(), "5. the public key alone (no sign-in) is refused (%s: %s)" % [anonymous.state, anonymous.last_error])
	_check(not a.others().has("probe-anon") and not a.others().has("probe-s"), "5. neither appears in the home")
	stranger_home.close()
	anonymous.close()

	b.close()
	await _until(func() -> bool: return not a.others().has("probe-b"))
	_check(not a.others().has("probe-b"), "6. B leaving shows on A's side")
	a.close()
	await SessionManager.sign_out()
	_finish("")


func _channel() -> LiveChannel:
	var channel: LiveChannel = LiveChannel.new()
	add_child(channel)
	return channel


func _until(condition: Callable) -> void:
	var waited: float = 0.0
	while waited < WAIT_SECONDS and not condition.call():
		await get_tree().process_frame
		waited += get_process_delta_time()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _token_for(credentials: Dictionary) -> String:
	var result: Dictionary = await SessionManager.sign_in(str(credentials["email"]), str(credentials["password"]), false)
	_check(bool(result.get("ok", false)), "sign in %s" % str(credentials["email"]).get_slice("@", 0))
	await SessionManager.refresh_home()
	_home_id = ""
	for home: Dictionary in SessionManager.get_shared_homes():
		if str(home.get("name", "")) == "Test home A":
			_home_id = str(home["home_id"])
	return await SessionManager.get_valid_access_token()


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
