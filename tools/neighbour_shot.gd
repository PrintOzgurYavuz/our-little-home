extends Node
## Screenshots of the neighbours' chores and the park walkers with their
## dogs, from a free camera beside each. Only shows; saves nothing. Run
## windowed:
##   godot --path . --scene res://tools/neighbour_shot.tscn -- <output folder>

var _out: String


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_out = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	await _frames(10)
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	var camera: Camera3D = Camera3D.new()
	add_child(camera)
	camera.fov = 55.0
	var done: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group("neighbours"):
		var person: Neighbour = node as Neighbour
		var key: String = person.chore if person.chore != "" else ("dogwalk" if person.dog != null else "")
		if key == "" or done.get(key, 0) >= (2 if key in ["dogwalk", "mow", "read"] else 1):
			continue
		done[key] = int(done.get(key, 0)) + 1
		# The player stays a little away (no wave), so they are shown.
		player.global_position = person.global_position + Vector3(9.0, 0.3, 9.0)
		await _frames(150 if key != "dogwalk" else 60)
		var at: Vector3 = person.global_position
		# Three-quarters from the front of the person (or the dog walker's side).
		var body: Node3D = person.avatar.get_body()
		var ahead: Vector3 = -body.global_transform.basis.z if body != null else Vector3.FORWARD
		ahead.y = 0.0
		ahead = ahead.normalized()
		var right: Vector3 = ahead.cross(Vector3.UP)
		var view: Vector3 = (ahead * 0.75 + right * 0.65).normalized()
		var distance: float = 3.4 if key != "dogwalk" else 5.5
		camera.look_at_from_position(at + view * distance + Vector3(0.0, 1.3, 0.0), at + Vector3(0.0, 0.75, 0.0), Vector3.UP)
		camera.make_current()
		await _shot("%s_%d" % [key, done[key]])
	# The park from above.
	var benches: Array = get_tree().get_first_node_in_group("villa_neighbourhood").get("park_benches")
	if not benches.is_empty():
		var centre: Vector3 = Vector3.ZERO
		for bench: Dictionary in benches:
			centre += bench["position"]
		centre /= float(benches.size())
		player.global_position = centre + Vector3(0.0, 0.3, 30.0)
		await _frames(30)
		camera.look_at_from_position(centre + Vector3(-14.0, 14.0, 22.0), centre, Vector3.UP)
		await _shot("park")
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var path: String = _out.path_join(shot_name + ".jpg")
	get_viewport().get_texture().get_image().save_jpg(path, 0.9)
	print("SHOT ", path)
