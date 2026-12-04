extends Node

## Walks (and keeps jumping) from several spots in the garden and the park in
## many directions and reports any walk that ends outside the plot and park,
## or below the ground. Throwaway home folder.
## Run: godot --headless --path . --scene res://tools/escape_probe.tscn

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const TEST_HOME_ID: String = "0e7700aa-4b4b-4b4b-8b4b-4b4b4b4b4b4b"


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
	var plot: Rect2 = Rect2(-8.0, -20.0, 36.0, 38.0)
	var park: Rect2 = VillaGardenExtras._park_rect(plot)
	var allowed: Array[Rect2] = [plot.grow(0.6), park.grow(0.6)]
	var starts: Array[Vector3] = [
		Vector3(-5.0, 0.2, 15.0), Vector3(10.0, 0.2, 16.0), Vector3(22.0, 0.2, 15.0), Vector3(26.0, 0.2, 0.0),
		Vector3(-6.0, 0.2, -5.0), Vector3(10.0, 0.2, -17.0), Vector3(26.3, 0.2, -18.5), Vector3(-30.0, 0.2, -30.0),
		Vector3(55.0, 0.2, -30.0), Vector3(13.0, 0.2, -44.0), Vector3(26.3, 0.2, -22.0),
	]
	var escapes: int = 0
	var walks: int = 0
	for start: Vector3 in starts:
		for step: int in 16:
			var yaw: float = TAU * float(step) / 16.0
			player.global_position = start
			player.velocity = Vector3.ZERO
			player.rotation.y = yaw
			await get_tree().physics_frame
			Input.action_press("move_forward")
			var lowest: float = INF
			for frame: int in 420:
				if frame % 30 == 0:
					Input.action_press("jump")
				elif frame % 30 == 2:
					Input.action_release("jump")
				await get_tree().physics_frame
				lowest = minf(lowest, player.global_position.y)
			Input.action_release("move_forward")
			Input.action_release("jump")
			walks += 1
			var p: Vector3 = player.global_position
			var inside: bool = false
			for rect: Rect2 in allowed:
				if rect.has_point(Vector2(p.x, p.z)):
					inside = true
			if not inside or lowest < -1.0:
				escapes += 1
				print("ESCAPE from %s yaw %.0f ended at %s lowest y %.2f" % [start, rad_to_deg(yaw), p, lowest])
	print("ESCAPE_PROBE_DONE %d walks, %d escapes" % [walks, escapes])
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(TEST_HOME_ID))
	if DirAccess.dir_exists_absolute(folder):
		for sub: String in ["media", ""]:
			var path: String = folder.path_join(sub) if sub != "" else folder
			for file_name: String in DirAccess.get_files_at(path):
				DirAccess.remove_absolute(path.path_join(file_name))
		DirAccess.remove_absolute(folder.path_join("media"))
		DirAccess.remove_absolute(folder)
	get_tree().quit(0)
