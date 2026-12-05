extends Node
## Two real game windows in one shared home, each signed in to its own test
## account, as two computers would be. Run two copies at once, each with its
## own APPDATA folder (so each has its own saves and sign-in):
##   APPDATA=<folder A> godot --path . --scene res://tools/live_two_windows.tscn -- <accounts.json> a walker <out>
##   APPDATA=<folder B> godot --path . --scene res://tools/live_two_windows.tscn -- <accounts.json> b watcher <out>
## The walker walks in the living room and, after a while, changes the living
## room walls in the Home Studio (then puts them back). The watcher stands and
## looks. Both print what they see of the other and take screenshots.
## Never run it with the real APPDATA: it signs in to a test account.

const RUN_SECONDS: float = 40.0
const CHANGE_AT_SECONDS: float = 16.0

var _out: String
var _role: String
var _account: String
var _home_id: String = ""
var _clock: float = 0.0
var _player: PlayerController
var _base: Vector3
var _changed: bool = false
var _watch_wall: String = "?"
var _shots: Dictionary = {}


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 4:
		_log("Usage: -- <accounts.json> a|b walker|watcher <out folder>")
		get_tree().quit(1)
		return
	if not OS.get_user_data_dir().contains("live_profile"):
		_log("Refusing to run: APPDATA must point to a test profile folder (user dir %s)." % OS.get_user_data_dir())
		get_tree().quit(1)
		return
	_account = args[1]
	_role = args[2]
	_out = args[3]
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(960, 540)
	get_window().title = "Our Little Home - test %s (%s)" % [_account.to_upper(), _role]
	if _role == "watcher":
		get_window().position = Vector2i(980, 40)
	else:
		get_window().position = Vector2i(10, 40)
	SessionManager.session_restore_enabled = false
	var accounts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var credentials: Dictionary = accounts[_account]
	await get_tree().process_frame
	var result: Dictionary = await SessionManager.sign_in(str(credentials["email"]), str(credentials["password"]), false)
	_log("signed in: %s" % bool(result.get("ok", false)))
	await SessionManager.refresh_home()
	for home: Dictionary in SessionManager.get_shared_homes():
		if str(home.get("name", "")) == "Test home A":
			_home_id = str(home["home_id"])
	if _home_id == "":
		_log("FAIL no Test home A")
		get_tree().quit(1)
		return
	SessionManager.select_home(_home_id)
	SaveManager.set_active_home(_home_id)
	SyncManager.start(_home_id)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	await get_tree().create_timer(1.0).timeout
	_player = get_tree().get_first_node_in_group("player") as PlayerController
	var living: Dictionary = {}
	for room: Dictionary in DesignRooms.collect(get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces):
		if str(room["id"]) == "living":
			living = room
	var rect: Rect2 = living["rect"]
	var floor_y: float = float(living["floor_y"]) + 0.1
	_base = Vector3(rect.get_center().x, floor_y, rect.get_center().y)
	if _role == "walker":
		_player.global_position = _base
	else:
		_player.global_position = Vector3(rect.position.x + 0.7, floor_y, rect.end.y - 0.7)
		_player.look_at(Vector3(_base.x, _player.global_position.y, _base.z), Vector3.UP)
		_player.camera.rotation.x = deg_to_rad(-8.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_watch_wall = str(SaveManager.get_room_finish("living")["wall"])
	SaveManager.room_finishes_changed.connect(_on_finishes_changed)
	_log("ready; live state %s; wall now '%s'" % [LiveHome.channel.state, _watch_wall])


func _process(delta: float) -> void:
	if _player == null:
		return
	_clock += delta
	if _role == "walker":
		# Walk forward while slowly turning: a circle in the living room.
		if _clock > 3.0 and _clock < CHANGE_AT_SECONDS - 2.0:
			Input.action_press("move_forward")
			_player.rotation.y += delta * 1.6
		else:
			Input.action_release("move_forward")
		if _clock >= CHANGE_AT_SECONDS and not _changed:
			_changed = true
			_change_walls()
	if _role == "watcher":
		_face_partner()
	for at: float in [8.0, 12.0, 22.0]:
		if _clock >= at and not _shots.has(at):
			_shots[at] = true
			_report("%ds" % int(at))
			_shot("%s_%s_%02ds" % [_account, _role, int(at)])
	if _clock >= RUN_SECONDS:
		_player = null
		_finish()


## The watcher keeps the partner's character in view, as a person would.
func _face_partner() -> void:
	for key: Variant in LiveHome.partners:
		var avatar: Variant = LiveHome.partners[key]["avatar"]
		if is_instance_valid(avatar) and (avatar as Avatar).visible:
			var target: Vector3 = (avatar as Avatar).global_position
			target.y = _player.global_position.y
			if target.distance_to(_player.global_position) > 0.3:
				_player.look_at(target, Vector3.UP)
			return


func _report(label: String) -> void:
	var names: Array[String] = LiveHome.partner_names()
	var parts: Array[String] = []
	for key: Variant in LiveHome.partners:
		var avatar: Variant = LiveHome.partners[key]["avatar"]
		if is_instance_valid(avatar):
			var partner: Avatar = avatar
			parts.append("%s at %s visible %s anim %s" % [LiveHome.partners[key]["meta"].get("name", "?"), partner.global_position.snapped(Vector3.ONE * 0.01), partner.visible, partner.get_animation_name()])
		else:
			parts.append("%s (no character yet)" % LiveHome.partners[key]["meta"].get("name", "?"))
	_log("%s: live %s; partners %s; me at %s; %s" % [label, LiveHome.channel.state, names, _player.global_position.snapped(Vector3.ONE * 0.01), "; ".join(parts)])


func _change_walls() -> void:
	var studio: DesignStudio = UIManager.get_design_studio()
	UIManager.open_design_studio()
	var waited: float = 0.0
	while not studio.lock.is_editing() and waited < 10.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if not studio.lock.is_editing():
		_log("FAIL could not get the design lock: %s" % studio.lock.message)
		return
	var original: Dictionary = SaveManager.get_room_finish("living")
	var walls: Array[Dictionary] = preload("res://scripts/house/finish_library.gd").walls()
	var next_wall: String = str(walls[5]["id"]) if str(walls[5]["id"]) != str(original["wall"]) else str(walls[6]["id"])
	studio.choose_finish("living", "walls", next_wall)
	var error: String = await studio.apply_changes()
	_log("APPLIED wall '%s' at %d (error '%s')" % [next_wall, Time.get_unix_time_from_system() * 1000.0, error])
	await get_tree().create_timer(8.0).timeout
	studio.choose_finish("living", "walls", str(original["wall"]))
	error = await studio.apply_changes()
	_log("PUT BACK wall '%s' at %d (error '%s')" % [original["wall"], Time.get_unix_time_from_system() * 1000.0, error])
	await studio._close_now()


func _on_finishes_changed() -> void:
	var wall: String = str(SaveManager.get_room_finish("living")["wall"])
	if wall != _watch_wall:
		_log("SAW wall '%s' at %d" % [wall, Time.get_unix_time_from_system() * 1000.0])
		_watch_wall = wall
		if _role == "watcher":
			await get_tree().create_timer(0.5).timeout
			_shot("%s_watcher_wall_%s" % [_account, wall])


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(_out.path_join(shot_name + ".jpg"), 0.85)


func _finish() -> void:
	Input.action_release("move_forward")
	_log("finishing: sync")
	await SyncManager.sync_now()
	_log("finishing: sign out")
	await SessionManager.sign_out()
	_log("done")
	get_tree().quit()


func _log(text: String) -> void:
	print("[%s %s] %s" % [_account.to_upper(), _role, text])
