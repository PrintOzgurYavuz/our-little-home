extends Node
## Live togetherness in a shared home (autoload LiveHome).
##
## While a shared home is open, the game joins that home's private Realtime
## channel (LiveChannel). Then:
## - presence says who else is home right now;
## - while walking in the house, where we are and how we move is sent a few
##   times a second, and the partner is shown as their own character, with
##   their name above the head ("Paused" under it while they are in a menu);
## - after one of us changes something and it is synced, a short "changed"
##   message makes the other game fetch it at once instead of within 10 s.
##
## The normal sync (SyncManager) stays the source of truth: the channel only
## carries positions and "fetch now" hints, nothing is stored through it.

signal partners_changed

## How often our position is sent while it changes.
const MOVE_INTERVAL_SECONDS: float = 0.12
## Standing still: a reminder that we are still here this often.
const KEEPALIVE_SECONDS: float = 2.0
## No position for this long: the partner's character shows "Paused" (the
## connection paused, or their game is busy).
const PARTNER_QUIET_SECONDS: float = 8.0
const TOKEN_CHECK_SECONDS: float = 60.0
const NAME_HEIGHT: float = 2.05
## Physics layer of the partner's body. The player collides with it; the
## interaction ray (layers 1 and 2) and the Home Studio's picking do not.
const PARTNER_LAYER: int = 1 << 5
const BODY_RADIUS: float = 0.28
const BODY_HEIGHT: float = 1.7

## Tests turn it off and drive a LiveChannel themselves.
var enabled: bool = true
var channel: LiveChannel
var home_id: String = ""
## key -> {"meta": Dictionary, "avatar": Avatar or null, "quiet": float}
var partners: Dictionary = {}
## Tests: where partner characters go (default: beside the player).
var world_override: Node
## Tests: func() -> Dictionary, our own character's state.
var state_override: Callable
## How many times a partner's "changed" asked for a sync (tests read it).
var sync_requests: int = 0

var _session_key: String = ""
var _since_move: float = 0.0
var _since_sent: float = 0.0
var _last_sent: Dictionary = {}
var _changes_waiting: bool = false
var _since_token_check: float = 0.0
var _opening: bool = false
var _notice_layer: CanvasLayer
var _notice_label: Label
var _notice_left: float = 0.0
## The last line shown (tests read it).
var last_notice: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_session_key = _new_key()
	channel = LiveChannel.new()
	add_child(channel)
	channel.presence_changed.connect(_on_presence_changed)
	channel.broadcast_received.connect(_on_broadcast)
	SyncManager.sync_status_changed.connect(_on_sync_status_changed)
	SessionManager.session_changed.connect(_check_home)
	SaveManager.memories_changed.connect(_on_local_change)
	SaveManager.letters_changed.connect(_on_local_change)
	SaveManager.room_finishes_changed.connect(_on_local_change)
	SaveManager.furniture_choices_changed.connect(_on_local_id_change)
	SaveManager.object_materials_changed.connect(_on_local_id_change)
	SaveManager.avatar_changed.connect(_on_avatar_changed)


static func _new_key() -> String:
	return Crypto.new().generate_random_bytes(8).hex_encode()


func is_connected_live() -> bool:
	return channel != null and channel.is_joined()


## The names of everyone else home right now.
func partner_names() -> Array[String]:
	var names: Array[String] = []
	for key: Variant in partners:
		names.append(str((partners[key]["meta"] as Dictionary).get("name", "Partner")))
	return names


## A short line for menus: "Live: Naz is home", "Live: connecting" and so on.
func status_text() -> String:
	if home_id == "":
		return ""
	match channel.state:
		"joined":
			var names: Array[String] = partner_names()
			return "Together now: %s is home" % " and ".join(names) if not names.is_empty() else "Live: nobody else is home right now"
		"connecting", "joining":
			return "Live: connecting"
		"retrying":
			return "Live: reconnecting"
		"refused":
			return "Live: not allowed (%s)" % channel.last_error
	return ""


# --- Joining and leaving the home's channel --------------------------------------

func _on_sync_status_changed() -> void:
	_check_home()
	if SyncManager.status == "idle" and _changes_waiting and channel.is_joined():
		_changes_waiting = false
		channel.broadcast("changed", {})


func _check_home() -> void:
	if not enabled:
		return
	var wanted: String = SyncManager.get_home_id() if SessionManager.is_authenticated() else ""
	if wanted == home_id:
		return
	_leave()
	home_id = wanted
	if home_id != "":
		_open()


func _open() -> void:
	var url: String = BackendClient.realtime_url()
	if url == "" or _opening:
		return
	_opening = true
	var opening_home: String = home_id
	var token: String = await SessionManager.get_valid_access_token()
	_opening = false
	if token == "" or opening_home != home_id:
		return
	channel.open(url, token, "home:" + home_id, _session_key, _meta())


func _leave() -> void:
	channel.close()
	_clear_partners()
	home_id = ""


func _meta() -> Dictionary:
	var user: Dictionary = SessionManager.get_user()
	var metadata: Dictionary = user.get("user_metadata", {}) if user.get("user_metadata") is Dictionary else {}
	var display: String = str(metadata.get("display_name", "")).strip_edges()
	if display == "":
		display = str(user.get("email", "Partner")).get_slice("@", 0)
	var meta: Dictionary = {"user_id": str(user.get("id", "")), "name": display.left(40), "kind": SaveManager.get_avatar_kind()}
	if meta["kind"] == Avatar.CUSTOM_KIND:
		# The partner builds the same character from these choices.
		meta["look"] = SaveManager.get_custom_look()
	return meta


func _on_avatar_changed(_kind: String) -> void:
	if channel.is_joined():
		channel.update_meta(_meta())


# --- Changes: "fetch now" hints ------------------------------------------------

func _on_local_change() -> void:
	if not SyncManager.is_applying():
		_changes_waiting = true


func _on_local_id_change(_id: String) -> void:
	_on_local_change()


# --- Partners -----------------------------------------------------------------

func _on_presence_changed() -> void:
	var others: Dictionary = channel.others()
	for key: Variant in partners.keys():
		if not others.has(key):
			show_notice("%s left the home" % str((partners[key]["meta"] as Dictionary).get("name", "Your partner")))
			_remove_partner(str(key))
	for key: Variant in others:
		var meta: Dictionary = others[key]
		if not partners.has(key):
			partners[key] = {"meta": meta, "avatar": null, "quiet": PARTNER_QUIET_SECONDS}
			show_notice("%s is home" % str(meta.get("name", "Your partner")))
		else:
			partners[key]["meta"] = meta
			var avatar: Variant = partners[key]["avatar"]
			if is_instance_valid(avatar):
				if meta.get("look") is Dictionary:
					(avatar as Avatar).set_look(meta["look"])
				(avatar as Avatar).set_kind(str(meta.get("kind", Avatar.DEFAULT_KIND)))
				_set_name_label(avatar as Avatar, _label_text(partners[key]))
	partners_changed.emit()


func _on_broadcast(event_name: String, payload: Dictionary, from_key: String) -> void:
	match event_name:
		"changed":
			sync_requests += 1
			SyncManager.sync_now()
		"move":
			if not partners.has(from_key):
				# A position may arrive just before presence does.
				partners[from_key] = {"meta": {"name": "Partner", "kind": str(payload.get("kind", Avatar.DEFAULT_KIND))}, "avatar": null, "quiet": 0.0}
				partners_changed.emit()
			var entry: Dictionary = partners[from_key]
			entry["quiet"] = 0.0
			var avatar: Avatar = _partner_avatar(from_key)
			if avatar != null:
				avatar.visible = true
				avatar.apply_network_state(payload)
			_set_paused(from_key, bool(payload.get("paused", false)))
		"bye":
			# Back in the main menu: they stay where they were, marked paused.
			if partners.has(from_key):
				_set_paused(from_key, true)


## The partner's character in the house, made on first use. null when no house
## is open.
func _partner_avatar(key: String) -> Avatar:
	var entry: Dictionary = partners[key]
	if is_instance_valid(entry["avatar"]):
		return entry["avatar"]
	var world: Node = _world()
	if world == null:
		return null
	var meta: Dictionary = entry["meta"]
	var partner_look: Dictionary = meta["look"] if meta.get("look") is Dictionary else {}
	var avatar: Avatar = Avatar.new(str(meta.get("kind", Avatar.DEFAULT_KIND)), partner_look)
	# Never the local player's saved look, even before their look arrives.
	avatar.use_saved_look = false
	avatar.name = "Partner_%s" % key
	avatar.add_to_group("live_partner")
	world.add_child(avatar)
	avatar.set_shadow_only(false)
	_set_name_label(avatar, _label_text(entry))
	_add_body(avatar)
	entry["avatar"] = avatar
	return avatar


## A solid capsule that moves with the partner, so you cannot walk through
## each other. Switched off while their character is hidden.
func _add_body(avatar: Avatar) -> void:
	var body: AnimatableBody3D = AnimatableBody3D.new()
	body.name = "SolidBody"
	body.sync_to_physics = false
	body.collision_layer = PARTNER_LAYER
	body.collision_mask = 0
	var shape: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = BODY_RADIUS
	capsule.height = BODY_HEIGHT
	shape.shape = capsule
	shape.position = Vector3(0.0, BODY_HEIGHT * 0.5, 0.0)
	body.add_child(shape)
	avatar.add_child(body)
	avatar.visibility_changed.connect(func() -> void:
		body.collision_layer = PARTNER_LAYER if avatar.visible else 0)


## The partner is in a menu (pause menu, main menu) or has gone quiet: their
## character stays where it is, with "Paused" under the name.
func _set_paused(key: String, paused: bool) -> void:
	var entry: Dictionary = partners[key]
	if bool(entry.get("paused", false)) == paused:
		return
	entry["paused"] = paused
	if is_instance_valid(entry["avatar"]):
		_set_name_label(entry["avatar"] as Avatar, _label_text(entry))


func is_partner_paused(key: String) -> bool:
	return partners.has(key) and bool(partners[key].get("paused", false))


func _label_text(entry: Dictionary) -> String:
	var name_text: String = str((entry["meta"] as Dictionary).get("name", "Partner"))
	return name_text + "
Paused" if bool(entry.get("paused", false)) else name_text


func _set_name_label(avatar: Avatar, text: String) -> void:
	var label: Label3D = avatar.get_node_or_null("NameLabel") as Label3D
	if label == null:
		label = Label3D.new()
		label.name = "NameLabel"
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = false
		label.font_size = 40
		label.pixel_size = 0.004
		label.outline_size = 10
		label.modulate = Color(1.0, 0.95, 0.88)
		label.outline_modulate = Color(0.15, 0.1, 0.08, 0.85)
		label.position = Vector3(0.0, NAME_HEIGHT, 0.0)
		avatar.add_child(label)
	label.text = text


## Where the partner's character goes: beside our player (the game scene's
## root is a plain Node), or null when no house is open.
func _world() -> Node:
	if is_instance_valid(world_override):
		return world_override
	var player: Node = get_tree().get_first_node_in_group("player")
	if player == null or not player.is_inside_tree():
		return null
	return player.get_parent()


func _remove_partner(key: String) -> void:
	var entry: Variant = partners.get(key)
	if entry is Dictionary and is_instance_valid((entry as Dictionary)["avatar"]):
		((entry as Dictionary)["avatar"] as Node).queue_free()
	partners.erase(key)


func _clear_partners() -> void:
	for key: Variant in partners.keys():
		_remove_partner(str(key))
	partners_changed.emit()


## A short line at the top of the screen for a few seconds.
func show_notice(text: String) -> void:
	last_notice = text
	if _notice_layer == null:
		_notice_layer = CanvasLayer.new()
		_notice_layer.layer = 30
		add_child(_notice_layer)
		var panel: PanelContainer = PanelContainer.new()
		panel.name = "Notice"
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = Color(0.12, 0.1, 0.09, 0.82)
		box.set_corner_radius_all(14)
		box.content_margin_left = 18
		box.content_margin_right = 18
		box.content_margin_top = 8
		box.content_margin_bottom = 8
		panel.add_theme_stylebox_override("panel", box)
		panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		panel.offset_top = 24
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_notice_layer.add_child(panel)
		_notice_label = Label.new()
		_notice_label.add_theme_font_size_override("font_size", 20)
		_notice_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.86))
		panel.add_child(_notice_label)
	_notice_label.text = text
	_notice_layer.visible = true
	_notice_left = 4.0


# --- Every frame: send where we are, mark quiet partners paused -------------------

func _process(delta: float) -> void:
	if _notice_left > 0.0:
		_notice_left -= delta
		if _notice_left <= 0.0 and _notice_layer != null:
			_notice_layer.visible = false
	for key: Variant in partners:
		var entry: Dictionary = partners[key]
		entry["quiet"] = float(entry["quiet"]) + delta
		if float(entry["quiet"]) > PARTNER_QUIET_SECONDS:
			_set_paused(str(key), true)
	if home_id == "":
		return
	_since_token_check += delta
	if enabled and _since_token_check >= TOKEN_CHECK_SECONDS:
		_since_token_check = 0.0
		_refresh_token()
	if not channel.is_joined():
		return
	_since_move += delta
	_since_sent += delta
	if _since_move < MOVE_INTERVAL_SECONDS:
		return
	_since_move = 0.0
	var state: Dictionary = _own_state()
	if state.is_empty():
		if not _last_sent.is_empty():
			channel.broadcast("bye", {})
			_last_sent = {}
		return
	if state != _last_sent or _since_sent >= KEEPALIVE_SECONDS:
		if channel.broadcast("move", state):
			_last_sent = state
			_since_sent = 0.0


## Our character's state, or {} when no house is open (menus).
func _own_state() -> Dictionary:
	if state_override.is_valid():
		return state_override.call()
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	if player == null or not is_instance_valid(player.avatar) or not player.is_inside_tree():
		return {}
	var state: Dictionary = player.avatar.get_network_state()
	# In the pause menu (or another menu over the house) the partner sees "Paused".
	state["paused"] = AppManager.is_paused
	return state


func _refresh_token() -> void:
	var token: String = await SessionManager.get_valid_access_token()
	if token == "":
		return
	if channel.state == "refused":
		# Refused with an old token, or before joining the home: try again.
		channel.open(BackendClient.realtime_url(), token, "home:" + home_id, _session_key, _meta())
	else:
		channel.update_token(token)
