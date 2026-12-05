extends Node
class_name LiveChannel
## One private Supabase Realtime channel (the Phoenix protocol, version 1.0.0,
## over a WebSocket): join with the user's access token, presence (who is
## here) and broadcast (small messages to everyone else on the channel).
##
## Only members of the home may join "home:<home id>": the policies of
## supabase/migrations/20261209000000_live_home_channel.sql. Nothing sent here
## is stored on the server.
##
## The socket is a LiveSocket, so tests can put a fake server behind it.
## A lost connection is retried with a growing pause (2, 4, 8 ... 30 s).

signal joined
signal join_failed(reason: String)
signal presence_changed
signal broadcast_received(event_name: String, payload: Dictionary, from_key: String)
signal connection_changed

const HEARTBEAT_SECONDS: float = 25.0
## No answer to a heartbeat for this long: the connection is treated as lost.
const SILENCE_LIMIT_SECONDS: float = 60.0
const RETRY_MIN_SECONDS: float = 2.0
const RETRY_MAX_SECONDS: float = 30.0
const JOIN_TIMEOUT_SECONDS: float = 15.0

## idle, connecting, joining, joined, retrying, refused
var state: String = "idle"
var last_error: String = ""
var topic: String = ""
var presence_key: String = ""
var presence_meta: Dictionary = {}
## key -> the latest meta of everyone on the channel (ourselves included).
var members: Dictionary = {}
## Tests: func() -> LiveSocket.
var socket_factory: Callable

var _url: String = ""
var _token: String = ""
var _socket: LiveSocket
var _ref: int = 0
var _join_ref: String = ""
var _since_heartbeat: float = 0.0
var _since_heard: float = 0.0
var _since_join: float = 0.0
var _retry_in: float = -1.0
var _retry_pause: float = RETRY_MIN_SECONDS


func _init() -> void:
	name = "LiveChannel"


## Opens the connection and joins the channel. url is the realtime WebSocket
## address with the public key; token the user's access token.
func open(url: String, token: String, channel_topic: String, key: String, meta: Dictionary) -> void:
	close()
	_url = url
	_token = token
	topic = channel_topic
	presence_key = key
	presence_meta = meta.duplicate(true)
	_retry_pause = RETRY_MIN_SECONDS
	_connect_now()


## Leaves the channel and closes the connection. No retry.
func close() -> void:
	if _socket != null:
		if state == "joined":
			_send(topic, "phx_leave", {})
		_socket.close()
	_socket = null
	_retry_in = -1.0
	members = {}
	_set_state("idle")


func is_joined() -> bool:
	return state == "joined"


## Everyone on the channel except this connection: key -> meta.
func others() -> Dictionary:
	var result: Dictionary = {}
	for key: Variant in members:
		if str(key) != presence_key:
			result[key] = members[key]
	return result


## Sends a broadcast to everyone else on the channel. False when not joined.
func broadcast(event_name: String, payload: Dictionary) -> bool:
	if state != "joined":
		return false
	var body: Dictionary = payload.duplicate()
	body["_from"] = presence_key
	return _send(topic, "broadcast", {"type": "broadcast", "event": event_name, "payload": body})


## Changes what the others see about us (presence).
func update_meta(meta: Dictionary) -> void:
	presence_meta = meta.duplicate(true)
	if state == "joined":
		_track()


## A refreshed access token: the server checks it again.
func update_token(token: String) -> void:
	if token == "" or token == _token:
		return
	_token = token
	if state == "joined":
		_send(topic, "access_token", {"access_token": token})


func _process(delta: float) -> void:
	if _retry_in >= 0.0:
		_retry_in -= delta
		if _retry_in < 0.0:
			_connect_now()
		return
	if _socket == null:
		return
	_socket.poll()
	var socket_state: int = _socket.get_state()
	if socket_state == LiveSocket.CLOSED:
		_lost("The connection closed.")
		return
	if socket_state != LiveSocket.OPEN:
		_since_join += delta
		if _since_join > JOIN_TIMEOUT_SECONDS:
			_lost("Could not connect.")
		return
	if state == "connecting":
		_join()
	for text: String in _socket.receive():
		_since_heard = 0.0
		_on_message(text)
		if _socket == null:
			return
	_since_heartbeat += delta
	_since_heard += delta
	if state == "joining":
		_since_join += delta
		if _since_join > JOIN_TIMEOUT_SECONDS:
			_lost("The home channel did not answer.")
			return
	if _since_heartbeat >= HEARTBEAT_SECONDS:
		_since_heartbeat = 0.0
		_send("phoenix", "heartbeat", {})
	if _since_heard > SILENCE_LIMIT_SECONDS:
		_lost("The connection went quiet.")


func _connect_now() -> void:
	_retry_in = -1.0
	_socket = socket_factory.call() if socket_factory.is_valid() else LiveSocket.new()
	_since_join = 0.0
	_since_heard = 0.0
	_since_heartbeat = 0.0
	members = {}
	_set_state("connecting")
	var error: Error = _socket.open(_url)
	if error != OK:
		_lost("Could not open the connection (%d)." % error)


func _join() -> void:
	_ref += 1
	_join_ref = str(_ref)
	_since_join = 0.0
	_set_state("joining")
	var payload: Dictionary = {
		"config": {
			"broadcast": {"self": false, "ack": false},
			"presence": {"key": presence_key, "enabled": true},
			"postgres_changes": [],
			"private": true,
		},
		"access_token": _token,
	}
	_socket.send_text(JSON.stringify({"topic": _wire_topic(), "event": "phx_join", "payload": payload, "ref": _join_ref, "join_ref": _join_ref}))


func _track() -> void:
	_send(topic, "presence", {"type": "presence", "event": "track", "payload": presence_meta})


func _send(message_topic: String, event_name: String, payload: Dictionary) -> bool:
	if _socket == null or _socket.get_state() != LiveSocket.OPEN:
		return false
	_ref += 1
	var message: Dictionary = {
		"topic": "phoenix" if message_topic == "phoenix" else _wire_topic(),
		"event": event_name,
		"payload": payload,
		"ref": str(_ref),
	}
	if message_topic != "phoenix":
		message["join_ref"] = _join_ref
	return _socket.send_text(JSON.stringify(message)) == OK


func _wire_topic() -> String:
	return "realtime:" + topic


func _on_message(text: String) -> void:
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		return
	var message: Dictionary = parsed
	if str(message.get("topic", "")) == "phoenix":
		return
	if str(message.get("topic", "")) != _wire_topic():
		return
	var event_name: String = str(message.get("event", ""))
	var payload: Dictionary = message.get("payload", {}) if message.get("payload") is Dictionary else {}
	match event_name:
		"phx_reply":
			if state == "joining" and str(message.get("ref", "")) == _join_ref:
				if str(payload.get("status", "")) == "ok":
					_retry_pause = RETRY_MIN_SECONDS
					_set_state("joined")
					_track()
					joined.emit()
				else:
					_refuse_or_retry(_reason(payload))
		"system":
			if str(payload.get("status", "")) == "error":
				_refuse_or_retry(str(payload.get("message", "The home channel refused us.")))
		"phx_error", "phx_close":
			_lost("The home channel closed.")
		"presence_state":
			members = {}
			_merge_presence(payload)
			presence_changed.emit()
		"presence_diff":
			var joins: Dictionary = payload.get("joins", {}) if payload.get("joins") is Dictionary else {}
			var leaves: Dictionary = payload.get("leaves", {}) if payload.get("leaves") is Dictionary else {}
			for key: Variant in leaves:
				members.erase(str(key))
			_merge_presence(joins)
			presence_changed.emit()
		"broadcast":
			var inner: Dictionary = payload.get("payload", {}) if payload.get("payload") is Dictionary else {}
			var from_key: String = str(inner.get("_from", ""))
			if from_key == presence_key:
				return
			broadcast_received.emit(str(payload.get("event", "")), inner, from_key)


func _merge_presence(entries: Dictionary) -> void:
	for key: Variant in entries:
		var entry: Variant = entries[key]
		if not entry is Dictionary:
			continue
		var metas: Variant = (entry as Dictionary).get("metas", [])
		if metas is Array and not (metas as Array).is_empty() and (metas as Array).back() is Dictionary:
			members[str(key)] = ((metas as Array).back() as Dictionary).duplicate(true)


func _reason(payload: Dictionary) -> String:
	var response: Variant = payload.get("response", {})
	if response is Dictionary:
		return str((response as Dictionary).get("reason", "The home channel refused us."))
	return "The home channel refused us."


## Not allowed (not a member, a bad or old token): stop. Anything else the
## server reports (for example "MissingPartition", seen once on a project's
## first connection of the day) is retried like a lost connection.
func _refuse_or_retry(reason: String) -> void:
	var lowered: String = reason.to_lower()
	if lowered.contains("unauthorized") or lowered.contains("jwt") or lowered.contains("token") or lowered.contains("permission"):
		_refused(reason)
	else:
		_lost(reason)


## The server said no (not a member, or a bad token): no retry until opened again.
func _refused(reason: String) -> void:
	last_error = reason
	if _socket != null:
		_socket.close()
	_socket = null
	members = {}
	_set_state("refused")
	join_failed.emit(reason)


func _lost(reason: String) -> void:
	last_error = reason
	if _socket != null:
		_socket.close()
	_socket = null
	var had_members: bool = not members.is_empty()
	members = {}
	_retry_in = _retry_pause
	_retry_pause = minf(_retry_pause * 2.0, RETRY_MAX_SECONDS)
	_set_state("retrying")
	if had_members:
		presence_changed.emit()


func _set_state(next_state: String) -> void:
	if next_state == state:
		return
	state = next_state
	connection_changed.emit()
