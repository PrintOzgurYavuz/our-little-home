extends Node

## Walks the real player across the staircase in several lanes, down from the
## upper hall and up from the ground floor, and reports any lane where the
## player stalls, with what it touched. Throwaway home folder.
## Run: godot --headless --path . --scene res://tools/stair_probe.tscn

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const TEST_HOME_ID: String = "0e7700aa-3a3a-4a3a-8a3a-3a3a3a3a3a3a"

var _problems: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	SaveManager.set_active_home(TEST_HOME_ID)
	SaveManager.current_user_id = ""
	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	for i: int in 4:
		await get_tree().physics_frame
	for door: Node in get_tree().get_nodes_in_group("house_doors"):
		if door.has_method("set_open"):
			door.set_open(true, false)
	var player: PlayerController = game.get_node("Player")
	var lanes: Array[float] = [11.2, 11.4, 11.6, 11.75, 11.9, 12.1, 12.3]
	for z: float in lanes:
		# Down: from the upper hall (west of the top step) to the foot.
		await _walk(player, Vector3(6.8, 3.1, z), -PI / 2.0, 16.6, "down z=%.2f" % z)
		# Up: from the hall east of the foot to the upper hall.
		await _walk(player, Vector3(16.8, 0.1, z), PI / 2.0, 7.0, "up z=%.2f" % z)
	# Across the top landing (north-south along x=8.6 and x=9.2).
	for x: float in [8.4, 8.8, 9.2]:
		await _walk_z(player, Vector3(x, 3.1, 9.0), 12.1, "landing x=%.1f" % x)
	# The owner's videos: off the foot of the stairs towards the WC corner,
	# and along the hall beside the stairs towards the east wall.
	for z: float in [11.3, 11.5, 11.75, 12.0]:
		await _walk_to(player, Vector3(14.6, 0.6, z), Vector3(17.0, 0.1, 9.9), "video1 foot z=%.2f" % z)
		await _walk_to(player, Vector3(14.6, 0.6, z), Vector3(17.0, 0.1, 10.9), "video1b foot z=%.2f" % z)
	for z: float in [10.2, 10.4, 10.6, 10.8, 10.95]:
		await _walk_to(player, Vector3(10.0, 0.1, z), Vector3(17.1, 0.1, z), "video2 hall z=%.2f" % z)
	if OS.get_cmdline_user_args().has("video-only"):
		for line: String in _problems:
			print("STAIR_PROBLEM ", line)
		print("STAIR_PROBE_DONE %d problems" % _problems.size())
		get_tree().quit(0)
		return
	# From all around the upper hall, walk straight at the top of the stairs.
	var target: Vector3 = Vector3(10.2, 2.9, 11.75)
	for start_x: float in [5.8, 6.6, 7.4, 8.2]:
		for start_z: float in [8.2, 9.0, 9.8, 10.6, 11.2]:
			await _walk_to(player, Vector3(start_x, 3.1, start_z), target, "hall (%.1f,%.1f)" % [start_x, start_z])
	for line: String in _problems:
		print("STAIR_PROBLEM ", line)
	print("STAIR_PROBE_DONE %d problems" % _problems.size())
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	_remove_test_home()
	get_tree().quit(0)


func _walk(player: PlayerController, start: Vector3, yaw: float, target_x: float, label: String) -> void:
	player.global_position = start
	player.velocity = Vector3.ZERO
	player.rotation.y = yaw
	await get_tree().physics_frame
	Input.action_press("move_forward")
	var direction: float = signf(target_x - start.x)
	var best: float = start.x
	var stalled: int = 0
	for frame: int in 600:
		await get_tree().physics_frame
		var x: float = player.global_position.x
		if (x - best) * direction > 0.01:
			best = x
			stalled = 0
		else:
			stalled += 1
		if (x - target_x) * direction >= 0.0:
			break
		if stalled > 40:
			_problems.append("%s stalled at %s touching %s" % [label, player.global_position, _touching(player)])
			break
	Input.action_release("move_forward")
	await get_tree().physics_frame


func _walk_to(player: PlayerController, start: Vector3, target: Vector3, label: String) -> void:
	player.global_position = start
	player.velocity = Vector3.ZERO
	var flat: Vector2 = Vector2(target.x - start.x, target.z - start.z)
	# Forward is local -Z: yaw so that -Z points along flat.
	player.rotation.y = atan2(-flat.x, -flat.y)
	await get_tree().physics_frame
	Input.action_press("move_forward")
	var best: float = INF
	var stalled: int = 0
	for frame: int in 600:
		await get_tree().physics_frame
		var distance: float = Vector2(player.global_position.x - target.x, player.global_position.z - target.z).length()
		if distance < best - 0.01:
			best = distance
			stalled = 0
		else:
			stalled += 1
		if distance < 0.3:
			break
		if stalled > 40:
			_problems.append("%s stalled at %s touching %s" % [label, player.global_position, _touching(player)])
			break
	Input.action_release("move_forward")
	await get_tree().physics_frame


func _walk_z(player: PlayerController, start: Vector3, target_z: float, label: String) -> void:
	player.global_position = start
	player.velocity = Vector3.ZERO
	player.rotation.y = PI  # forward (-Z local) becomes +Z
	await get_tree().physics_frame
	Input.action_press("move_forward")
	var best: float = start.z
	var stalled: int = 0
	for frame: int in 600:
		await get_tree().physics_frame
		var z: float = player.global_position.z
		if z - best > 0.01:
			best = z
			stalled = 0
		else:
			stalled += 1
		if z >= target_z:
			break
		if stalled > 40:
			_problems.append("%s stalled at %s touching %s" % [label, player.global_position, _touching(player)])
			break
	Input.action_release("move_forward")
	await get_tree().physics_frame


func _touching(player: PlayerController) -> String:
	var names: Array[String] = []
	for index: int in player.get_slide_collision_count():
		var collision: KinematicCollision3D = player.get_slide_collision(index)
		var collider: Object = collision.get_collider()
		var shape_index: int = collision.get_collider_shape_index()
		var text: String = str(collider.get_path()) if collider is Node else str(collider)
		if collider is CollisionObject3D:
			var owner_id: int = (collider as CollisionObject3D).shape_find_owner(shape_index)
			var owner_node: Object = (collider as CollisionObject3D).shape_owner_get_owner(owner_id)
			if owner_node is Node:
				text += " / " + str((owner_node as Node).name)
		names.append("%s @ %s n=%s" % [text, collision.get_position(), collision.get_normal()])
	return ", ".join(names)


func _remove_test_home() -> void:
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(TEST_HOME_ID))
	if not DirAccess.dir_exists_absolute(folder):
		return
	for sub: String in ["media", ""]:
		var path: String = folder.path_join(sub) if sub != "" else folder
		for file_name: String in DirAccess.get_files_at(path):
			DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(folder.path_join("media"))
	DirAccess.remove_absolute(folder)
