extends Node
## Measures the game's cost at several places: frame time, draw calls,
## objects and primitives drawn, plus load time, node count and memory.
## Run windowed (vsync is turned off for the run):
##   godot --path . --scene res://tools/perf_probe.tscn -- <output file.json>

const SPOTS: Array = [
	["living", Vector3(7.6, 0.05, 6.6), 225.0],
	["kitchen", Vector3(9.6, 0.05, 6.6), 135.0],
	["hall", Vector3(16.8, 0.05, 10.6), 90.0],
	["upstairs", Vector3(7.6, 3.05, 6.6), 225.0],
	["garden_to_house", Vector3(8.0, 0.05, 24.0), 0.0],
	["garden_pool", Vector3(4.0, 0.05, 20.0), 270.0],
	["street", Vector3(8.0, 0.05, 32.0), 180.0],
]


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_file: String = args[0] if not args.is_empty() else OS.get_user_data_dir().path_join("perf.json")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	get_window().size = Vector2i(1600, 900)
	var started: int = Time.get_ticks_usec()
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	var load_ms: float = (Time.get_ticks_usec() - started) / 1000.0
	await _frames(30)
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	player.set_physics_process(false)
	for arg: String in args.slice(1):
		_experiment(arg)
	await _frames(5)
	var results: Dictionary = {
		"load_ms": snappedf(load_ms, 0.1),
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"static_memory_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"video_memory_mb": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1),
		"mesh_instances": get_tree().root.find_children("*", "MeshInstance3D", true, false).size(),
		"lights": get_tree().root.find_children("*", "Light3D", true, false).size(),
		"shadow_lights": _shadow_lights(),
		"spots": {},
	}
	for spot: Array in SPOTS:
		player.global_position = spot[1]
		player.rotation.y = deg_to_rad(float(spot[2]))
		await _frames(20)
		var times: Array[float] = []
		var last: int = Time.get_ticks_usec()
		for i: int in 120:
			await get_tree().process_frame
			var now: int = Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
		times.sort()
		var average: float = 0.0
		for value: float in times:
			average += value
		average /= times.size()
		results["spots"][spot[0]] = {
			"avg_ms": snappedf(average, 0.01),
			"p95_ms": snappedf(times[int(times.size() * 0.95)], 0.01),
			"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"objects": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
			"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		}
		print(spot[0], " ", results["spots"][spot[0]])
	var file: FileAccess = FileAccess.open(out_file, FileAccess.WRITE)
	file.store_string(JSON.stringify(results, "  "))
	file.close()
	print(JSON.stringify(results))
	get_tree().quit()


## Temporary changes to see what costs what (never saved).
func _experiment(what: String) -> void:
	var meshes: Array[Node] = get_tree().root.find_children("*", "MeshInstance3D", true, false)
	match what:
		"noshadow":
			for light: Node in get_tree().root.find_children("*", "DirectionalLight3D", true, false):
				(light as Light3D).shadow_enabled = false
		"split2":
			for light: Node in get_tree().root.find_children("*", "DirectionalLight3D", true, false):
				(light as DirectionalLight3D).directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		"smallnoshadow":
			for node: Node in meshes:
				var mesh: MeshInstance3D = node as MeshInstance3D
				if mesh.get_aabb().size.length() * mesh.global_transform.basis.get_scale().x < 0.6:
					mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"smallcull":
			for node: Node in meshes:
				var mesh: MeshInstance3D = node as MeshInstance3D
				var size: float = mesh.get_aabb().size.length() * mesh.global_transform.basis.get_scale().x
				if size < 0.6:
					mesh.visibility_range_end = 14.0
				elif size < 1.5:
					mesh.visibility_range_end = 30.0
		"budget":
			RenderBudget.tune_tree(get_tree().root)
	print("experiment ", what)


func _shadow_lights() -> int:
	var count: int = 0
	for node: Node in get_tree().root.find_children("*", "Light3D", true, false):
		if (node as Light3D).shadow_enabled and (node as Light3D).visible:
			count += 1
	return count


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
