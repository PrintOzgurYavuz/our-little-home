extends Node
## Screenshots of the pieces that used to be fixed, each previewed with one of
## its new models in the Home Studio (kitchen, island, fridge, lamp, shower,
## basin, runner, pictures, trees, record cabinet). Only previews: everything
## is discarded, nothing is saved. Run windowed:
##   godot --path . --scene res://tools/fixed_pieces_shot.tscn -- <output folder>

const PREVIEWS: Dictionary = {
	"kitchen": {"counter_east": "kitchen_run_01", "island": "kitchen_island_03", "fridge": "refrigerator_02", "ceiling_lamp_kitchen": "ceiling_lamp_03"},
	"living": {"A03_living_hills": "framed_art_02", "A02_living_arches": "framed_art_05", "ceiling_lamp_living": "ceiling_lamp_04"},
	"ensuite": {"shower_base": "shower_02", "rug_bath": "bath_mat_02", "ceiling_lamp_ensuite": "ceiling_lamp_02"},
	"wc": {"sink_wc": "wc_basin_02"},
	"hall": {"rug_hall_entry": "runner_02", "rug_hall_e": "runner_02", "A08_hall_city": "framed_art_06"},
	"boy": {"shelf_boy": "low_shelf_03", "ball_boy": "toy_ball_02", "A17_boy_space": "framed_art_07"},
	"girl": {"shelf_girl": "wall_shelf_03", "A13_girl_vibes": "framed_art_08"},
	"garden": {"garden_tree_1": "garden_tree_04", "garden_tree_2": "garden_tree_03", "pool_parasol": "parasol_02", "record_cabinet": "record_cabinet_01", "garden_speaker": "speaker_02", "lounge_rug": "outdoor_rug_02"},
}

var _out: String


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_out = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(1280, 720)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	await _frames(12)
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	player.set_physics_process(false)
	var studio: DesignStudio = UIManager.get_design_studio()
	UIManager.open_design_studio()
	await _frames(90)
	for room_id: String in PREVIEWS:
		var room: Dictionary = studio._room_by_id(room_id)
		if room.is_empty():
			print("no room ", room_id)
			continue
		studio.open_room(room)
		await _frames(20)
		await _shot("before_%s" % room_id)
		var choices: Dictionary = PREVIEWS[room_id]
		for place_id: String in choices:
			var error: String = studio.places.preview(place_id, str(choices[place_id]))
			if error != "":
				print("preview %s: %s" % [place_id, error])
		await _frames(30)
		await _shot("after_%s" % room_id)
		for place_id: String in choices:
			await _close_up(studio, place_id)
		studio.places.discard_preview()
		await _frames(5)
	get_tree().quit()


## The camera close to one piece, in front of it.
func _close_up(studio: DesignStudio, place_id: String) -> void:
	var node: Node3D = studio.places.place_node(place_id)
	if node == null:
		return
	var back: Vector3 = node.global_transform.basis * (node.get_meta("back_direction", Vector3(0, 0, -1)) as Vector3)
	var front: Vector3 = -back.normalized()
	var camera: DesignCamera = studio.camera as DesignCamera
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var centre: Vector3 = node.global_position
	if str(node.get_meta("place_kind", "")) == "ceiling_lamp":
		centre.y -= 0.5
	elif str(node.get_meta("place_kind", "")) not in ["wall_art", "tv_screen"]:
		centre.y += minf(footprint.y, 2.0) * 0.5
	camera.min_distance = 0.5
	camera.target_low = centre.y - 3.0
	camera.target_high = centre.y + 3.0
	camera.bounds = Rect2(centre.x - 50.0, centre.z - 50.0, 100.0, 100.0)
	camera.target = centre
	camera.yaw = atan2(front.x, front.z) + 0.35
	camera.pitch = deg_to_rad(25.0)
	camera.distance = clampf(maxf(footprint.x, maxf(footprint.z, footprint.y)) * 1.6 + 0.8, 1.6, 9.0)
	camera.snap()
	await _frames(8)
	await _shot("close_%s" % place_id)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(_out.path_join(shot_name + ".jpg"), 0.85)
	print("saved ", shot_name)
