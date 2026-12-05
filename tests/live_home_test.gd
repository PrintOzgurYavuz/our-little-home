extends Node
## Live togetherness without the network: LiveChannel and LiveHome against a
## fake Realtime server that behaves like Supabase's (join replies, private
## channel refusal, presence state and diffs, broadcast to everyone else).
## The real server is checked by tools/live_together_probe.tscn.

const HOME: String = "home:11111111-2222-3333-4444-555555555555"

var _failures: int = 0
var _hub: FakeHub


class FakeHub:
	extends RefCounted
	## token -> topics it may join
	var allowed: Dictionary = {}
	## socket -> {"topic", "key", "meta", "joined"}
	var clients: Dictionary = {}

	func make_socket() -> LiveSocket:
		var socket: FakeSocket = FakeSocket.new()
		socket.hub = self
		return socket

	func handle(socket: FakeSocket, text: String) -> void:
		var message: Dictionary = JSON.parse_string(text)
		var topic: String = str(message.get("topic", ""))
		var event_name: String = str(message.get("event", ""))
		var payload: Dictionary = message.get("payload", {})
		match event_name:
			"heartbeat":
				socket.inbox.append(JSON.stringify({"topic": "phoenix", "event": "phx_reply", "payload": {"status": "ok", "response": {}}, "ref": message["ref"]}))
			"phx_join":
				var token: String = str(payload.get("access_token", ""))
				var short_topic: String = topic.trim_prefix("realtime:")
				var private: bool = bool((payload.get("config", {}) as Dictionary).get("private", false))
				if not private or not short_topic in allowed.get(token, []):
					socket.inbox.append(JSON.stringify({"topic": topic, "event": "phx_reply", "payload": {"status": "error", "response": {"reason": "Unauthorized: You do not have permissions to read from this Channel topic"}}, "ref": message["ref"]}))
					return
				var key: String = str(((payload["config"] as Dictionary)["presence"] as Dictionary)["key"])
				clients[socket] = {"topic": topic, "key": key, "meta": {}, "joined": true}
				socket.inbox.append(JSON.stringify({"topic": topic, "event": "phx_reply", "payload": {"status": "ok", "response": {"postgres_changes": []}}, "ref": message["ref"]}))
			"presence":
				var client: Dictionary = clients.get(socket, {})
				if client.is_empty():
					return
				client["meta"] = payload.get("payload", {})
				var state: Dictionary = {}
				for other: Variant in clients:
					var info: Dictionary = clients[other]
					if info["topic"] == topic and not (info["meta"] as Dictionary).is_empty():
						state[info["key"]] = {"metas": [info["meta"]]}
				socket.inbox.append(JSON.stringify({"topic": topic, "event": "presence_state", "payload": state}))
				_to_others(socket, topic, "presence_diff", {"joins": {client["key"]: {"metas": [client["meta"]]}}, "leaves": {}})
			"broadcast":
				if clients.has(socket):
					_to_others(socket, topic, "broadcast", payload)
			"phx_leave":
				drop(socket)

	func drop(socket: FakeSocket) -> void:
		var client: Dictionary = clients.get(socket, {})
		if client.is_empty():
			return
		clients.erase(socket)
		_to_others(socket, client["topic"], "presence_diff", {"joins": {}, "leaves": {client["key"]: {"metas": [client["meta"]]}}})

	func _to_others(socket: FakeSocket, topic: String, event_name: String, payload: Dictionary) -> void:
		for other: Variant in clients:
			if other != socket and clients[other]["topic"] == topic:
				(other as FakeSocket).inbox.append(JSON.stringify({"topic": topic, "event": event_name, "payload": payload, "ref": null}))


class FakeSocket:
	extends LiveSocket
	var hub: FakeHub
	var inbox: Array[String] = []
	var state: int = CLOSED

	func open(_url: String) -> Error:
		state = OPEN
		return OK

	func poll() -> void:
		pass

	func get_state() -> int:
		return state

	func send_text(text: String) -> Error:
		if state != OPEN:
			return ERR_UNAVAILABLE
		hub.handle(self, text)
		return OK

	func receive() -> Array[String]:
		var result: Array[String] = inbox.duplicate()
		inbox.clear()
		return result

	func close() -> void:
		if state == OPEN:
			hub.drop(self)
		state = CLOSED


func _ready() -> void:
	print("Starting live home tests.")
	LiveHome.enabled = false
	await _run()
	print("Live home tests %s." % ("passed" if _failures == 0 else "FAILED (%d)" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)


func _run() -> void:
	_hub = FakeHub.new()
	_hub.allowed = {"token-a": [HOME], "token-b": [HOME], "token-stranger": []}
	var a: LiveChannel = _channel()
	var b: LiveChannel = _channel()

	# 1. Both join the home's private channel and see each other.
	a.open("wss://test", "token-a", HOME.trim_prefix(""), "key-a", {"name": "Özgür", "kind": "male"})
	b.open("wss://test", "token-b", HOME, "key-b", {"name": "Naz", "kind": "female"})
	await _frames(4)
	_check(a.is_joined() and b.is_joined(), "Both should join (a %s, b %s)." % [a.state, b.state])
	_check(a.others().has("key-b") and str(a.others()["key-b"]["name"]) == "Naz", "A should see B on the channel.")
	_check(b.others().has("key-a") and not b.others().has("key-b"), "B should see A and not itself among the others.")

	# 2. A broadcast reaches only the other side, with who sent it.
	var got: Array = []
	b.broadcast_received.connect(func(event_name: String, payload: Dictionary, from_key: String) -> void: got.append([event_name, payload, from_key]))
	var own: Array = []
	a.broadcast_received.connect(func(event_name: String, _payload: Dictionary, _from: String) -> void: own.append(event_name))
	_check(a.broadcast("move", {"position": [1, 0, 2]}), "A should be able to send.")
	await _frames(2)
	_check(got.size() == 1 and got[0][0] == "move" and got[0][2] == "key-a", "B should get A's move once (%s)." % str(got))
	_check(own.is_empty(), "A should not get its own message back.")

	# 3. Someone who is not a member of the home is refused and does not retry.
	var stranger: LiveChannel = _channel()
	var refusals: Array = []
	stranger.join_failed.connect(func(reason: String) -> void: refusals.append(reason))
	stranger.open("wss://test", "token-stranger", HOME, "key-s", {"name": "Stranger"})
	await _frames(4)
	_check(stranger.state == "refused" and refusals.size() == 1, "A stranger should be refused (state %s)." % stranger.state)
	_check(not a.others().has("key-s"), "A stranger should never appear on the channel.")
	_check(not stranger.broadcast("move", {}), "A refused channel cannot send.")
	await _frames(3)
	_check(stranger.state == "refused", "A refusal should not be retried on its own.")

	# 4. A lost connection comes back by itself.
	(a._socket as FakeSocket).state = LiveSocket.CLOSED
	_hub.drop(a._socket)
	await _frames(2)
	_check(a.state == "retrying", "A dropped connection should retry (state %s)." % a.state)
	_check(not b.others().has("key-a"), "B should see A leave when the connection drops.")
	await get_tree().create_timer(LiveChannel.RETRY_MIN_SECONDS + 0.5).timeout
	await _frames(3)
	_check(a.is_joined() and b.others().has("key-a"), "A should be back after the pause (state %s)." % a.state)

	# 5. Heartbeats keep the connection; silence makes it reconnect.
	a._since_heartbeat = LiveChannel.HEARTBEAT_SECONDS
	await _frames(2)
	_check(a.is_joined() and a._since_heard < 1.0, "A heartbeat should be answered.")

	# 6. Closing leaves the channel: the other side sees it at once.
	b.close()
	await _frames(2)
	_check(not a.others().has("key-b"), "A should see B leave when B closes.")
	stranger.close()
	await _check_live_home(a)
	a.close()


## LiveHome with the fake server: the partner's character, our moves, the
## "changed" hint and notices.
func _check_live_home(partner: LiveChannel) -> void:
	var world: Node = Node.new()  # like the game scene, whose root is a plain Node
	add_child(world)
	LiveHome.world_override = world
	var own_position: Array = [3.0, 0.0, 4.0]
	LiveHome.state_override = func() -> Dictionary: return {"kind": "male", "position": own_position.duplicate(), "yaw": 0.0, "facing": 0.0, "speed": 0.0, "on_floor": true, "holding": false}
	LiveHome.channel.socket_factory = _hub.make_socket
	LiveHome.home_id = "11111111-2222-3333-4444-555555555555"
	LiveHome.channel.open("wss://test", "token-a", HOME, "key-home", {"name": "Özgür", "kind": "male"})
	await _frames(4)
	_check(LiveHome.is_connected_live(), "LiveHome should join (state %s)." % LiveHome.channel.state)
	_check(LiveHome.partners.has("key-a") and LiveHome.last_notice == "Özgür is home", "The partner on the channel should be known, with a notice (%s)." % LiveHome.last_notice)
	_check(LiveHome.status_text().begins_with("Together now:"), "The menu line should say who is home (%s)." % LiveHome.status_text())

	# The partner walks: their character appears where they are, with their name.
	partner.broadcast("move", {"kind": "female", "position": [1.0, 0.0, 2.0], "yaw": 0.5, "facing": 0.0, "speed": 1.2, "on_floor": true, "holding": false})
	await _frames(3)
	var avatar: Avatar = LiveHome.partners["key-a"]["avatar"] as Avatar if is_instance_valid(LiveHome.partners["key-a"]["avatar"]) else null
	_check(avatar != null and avatar.get_parent() == world, "The partner's character should be in the house.")
	if avatar != null:
		_check(avatar.global_position.distance_to(Vector3(1.0, 0.0, 2.0)) < 0.01, "The character should stand where the partner is (%s)." % avatar.global_position)
		_check(avatar.kind == "female" and avatar.visible, "The character should be the partner's own, visible.")
		var label: Label3D = avatar.get_node_or_null("NameLabel") as Label3D
		_check(label != null and label.text == "Özgür", "The partner's name should float above them.")
		partner.broadcast("move", {"kind": "female", "position": [2.0, 0.0, 2.0], "yaw": 0.5, "facing": 0.0, "speed": 1.2, "on_floor": true, "holding": true})
		await _frames(30)
		_check(avatar.global_position.x > 1.5, "The character should walk smoothly to the new place (%s)." % avatar.global_position)
		_check(avatar.holding, "Holding a photo should show on the partner too.")
		# The partner is solid: walking into them stops us; the interaction
		# ray does not hit them.
		var solid: AnimatableBody3D = avatar.get_node_or_null("SolidBody") as AnimatableBody3D
		_check(solid != null and solid.collision_layer == LiveHome.PARTNER_LAYER, "The partner should have a solid body.")
		var walker: CharacterBody3D = CharacterBody3D.new()
		var walker_shape: CollisionShape3D = CollisionShape3D.new()
		var walker_capsule: CapsuleShape3D = CapsuleShape3D.new()
		walker_capsule.radius = 0.35
		walker_capsule.height = 1.8
		walker_shape.shape = walker_capsule
		walker_shape.position = Vector3(0.0, 0.9, 0.0)
		walker.add_child(walker_shape)
		walker.collision_layer = 0
		walker.collision_mask = 1 | LiveHome.PARTNER_LAYER
		add_child(walker)
		walker.global_position = avatar.global_position + Vector3(-2.0, 0.0, 0.0)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var hit: KinematicCollision3D = walker.move_and_collide(Vector3(3.0, 0.0, 0.0))
		_check(hit != null and hit.get_collider() == solid, "Walking into the partner should stop at their body.")
		_check(walker.global_position.distance_to(avatar.global_position) > 0.5, "We should stop beside the partner, not inside (%.2f m)." % walker.global_position.distance_to(avatar.global_position))
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(avatar.global_position + Vector3(-2.0, 1.0, 0.0), avatar.global_position + Vector3(2.0, 1.0, 0.0), 3)
		_check(get_viewport().world_3d.direct_space_state.intersect_ray(ray).is_empty(), "The interaction ray should pass the partner.")
		avatar.visible = false
		await get_tree().physics_frame
		_check(solid.collision_layer == 0, "A hidden partner should not block the way.")
		avatar.visible = true
		walker.queue_free()

	# We walk: the partner gets our moves, a few times a second, not every frame.
	var moves: Array = []
	partner.broadcast_received.connect(func(event_name: String, payload: Dictionary, _from: String) -> void:
		if event_name == "move":
			moves.append(payload))
	await get_tree().create_timer(0.3).timeout
	var after_still: int = moves.size()
	_check(after_still <= 1, "Standing still, our position is only repeated now and then (%d)." % after_still)
	own_position[0] = 5.0
	await get_tree().create_timer(0.3).timeout
	_check(moves.size() > after_still and float(moves.back()["position"][0]) == 5.0, "A move should be sent soon after we move.")
	var before_quiet: int = moves.size()
	await get_tree().create_timer(1.0).timeout
	_check(moves.size() - before_quiet <= 1, "Standing still should not flood the channel (%d messages)." % (moves.size() - before_quiet))

	# A change here, once synced, tells the partner to fetch now; and theirs us.
	var hints: Array = []
	partner.broadcast_received.connect(func(event_name: String, _payload: Dictionary, _from: String) -> void:
		if event_name == "changed":
			hints.append(1))
	LiveHome._on_local_change()
	SyncManager.status = "idle"
	LiveHome._on_sync_status_changed()
	await _frames(2)
	_check(hints.size() == 1, "A synced change should send one 'changed' hint (%d)." % hints.size())
	LiveHome._on_sync_status_changed()
	await _frames(2)
	_check(hints.size() == 1, "The hint should go only once per change.")
	var asked: int = LiveHome.sync_requests
	partner.broadcast("changed", {})
	await _frames(2)
	_check(LiveHome.sync_requests == asked + 1, "The partner's hint should start a sync here.")

	# In a menu: still there, with "Paused" above the head; back: the label goes.
	if avatar != null:
		var label: Label3D = avatar.get_node("NameLabel") as Label3D
		partner.broadcast("move", {"kind": "female", "position": [2.0, 0.0, 2.0], "yaw": 0.5, "facing": 0.0, "speed": 0.0, "on_floor": true, "holding": false, "paused": true})
		await _frames(3)
		_check(avatar.visible and label.text == "Özgür
Paused", "A partner in the pause menu should stay visible with Paused (%s)." % label.text)
		partner.broadcast("move", {"kind": "female", "position": [2.0, 0.0, 2.0], "yaw": 0.5, "facing": 0.0, "speed": 0.0, "on_floor": true, "holding": false, "paused": false})
		await _frames(3)
		_check(label.text == "Özgür", "Back in the game, Paused should go (%s)." % label.text)
		partner.broadcast("bye", {})
		await _frames(3)
		_check(avatar.visible and label.text.ends_with("Paused"), "In the main menu the partner should stay, marked Paused.")
		partner.broadcast("move", {"kind": "female", "position": [2.0, 0.0, 2.0], "yaw": 0.5, "facing": 0.0, "speed": 0.0, "on_floor": true, "holding": false})
		await _frames(3)
		LiveHome.partners["key-a"]["quiet"] = LiveHome.PARTNER_QUIET_SECONDS + 1.0
		await _frames(2)
		_check(avatar.visible and LiveHome.is_partner_paused("key-a"), "A quiet partner should stay visible and show Paused.")
	# A home holds up to five people: with three more members there, all four
	# others are home at once, each with their own character.
	var extra: Array[LiveChannel] = []
	for index: int in SessionManager.MAX_HOME_MEMBERS - 2:
		var key: String = "key-extra-%d" % index
		_hub.allowed["token-extra-%d" % index] = [HOME]
		var channel: LiveChannel = _channel()
		channel.open("wss://test", "token-extra-%d" % index, HOME, key, {"name": "Guest %d" % index, "kind": "kenji"})
		extra.append(channel)
	await _frames(4)
	for index: int in extra.size():
		extra[index].broadcast("move", {"kind": "kenji", "position": [4.0 + index, 0.0, 2.0], "yaw": 0.0, "facing": 0.0, "speed": 0.0, "on_floor": true, "holding": false})
	await _frames(3)
	_check(LiveHome.partners.size() == SessionManager.MAX_HOME_MEMBERS - 1, "Four others should be home together (%d)." % LiveHome.partners.size())
	var shown: Array = world.get_children().filter(func(node: Node) -> bool: return node is Avatar and node.visible)
	_check(shown.size() == SessionManager.MAX_HOME_MEMBERS - 1, "Each of the four should have a character (%d)." % shown.size())
	_check(LiveHome.partner_names().size() == 4 and LiveHome.status_text().contains("Guest 2"), "The menu line should name everyone (%s)." % LiveHome.status_text())
	for channel: LiveChannel in extra:
		channel.close()
	await _frames(3)
	_check(LiveHome.partners.size() == 1, "The three guests should be gone again (%d)." % LiveHome.partners.size())
	partner.close()
	await _frames(3)
	_check(not LiveHome.partners.has("key-a") and LiveHome.last_notice == "Özgür left the home", "A partner who leaves should be removed with a notice (%s)." % LiveHome.last_notice)
	await _frames(2)
	_check(world.get_children().filter(func(node: Node) -> bool: return node is Avatar).is_empty(), "The partner's character should be gone.")
	LiveHome.channel.close()
	LiveHome.home_id = ""
	LiveHome.state_override = Callable()
	LiveHome.world_override = null


func _channel() -> LiveChannel:
	var channel: LiveChannel = LiveChannel.new()
	channel.socket_factory = _hub.make_socket
	add_child(channel)
	return channel


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures += 1
		print("FAIL: " + failure)
