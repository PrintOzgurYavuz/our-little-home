extends Node
## Renders villa rooms with different wall and floor finishes, to judge them in
## the real house light. Finishes are only previewed, never saved.
## Run windowed:
##   godot --path . --scene res://tools/decor_shot.tscn -- <output folder> [room wall floor]...
## Each extra argument triple is "room_id,wall_id,floor_id" ("" keeps the original).

const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
## room_id -> [camera position, look-at point]
const VIEWS: Dictionary = {
	"living": [Vector3(7.6, 1.6, 6.6), Vector3(1.0, 0.9, 1.0)],
	"kitchen": [Vector3(9.6, 1.6, 6.6), Vector3(16.5, 0.9, 1.0)],
	"study": [Vector3(4.4, 1.6, 12.0), Vector3(0.5, 0.9, 8.0)],
	"hall": [Vector3(16.8, 1.6, 10.6), Vector3(6.5, 0.9, 9.0)],
	"master": [Vector3(7.6, 4.6, 6.6), Vector3(1.0, 3.9, 1.0)],
	"girl": [Vector3(12.6, 4.6, 6.8), Vector3(9.2, 3.9, 0.6)],
	"boy": [Vector3(13.6, 4.6, 6.8), Vector3(17.0, 3.9, 0.6)],
	"ensuite": [Vector3(4.4, 4.6, 12.0), Vector3(0.5, 3.9, 8.0)],
}
const DEFAULT_SETS: Array = [
	["living", "", ""],
	["living", "wall_paint_sage", "floor_herringbone_oak"],
	["living", "wall_wainscot_navy", "floor_marble_white"],
	["living", "wall_botanical", "floor_wide_oak"],
	["kitchen", "wall_subway_green", "floor_checker_bw"],
	["kitchen", "wall_zellige_green", "floor_terrazzo"],
	["study", "wall_panel_walnut", "floor_parquet"],
	["hall", "wall_damask_cream", "floor_encaustic_blue"],
	["master", "wall_paint_dusty_blue", "floor_carpet_grey"],
	["master", "wall_pinstripe_navy", "floor_herringbone_walnut"],
	["girl", "wall_floral_pink", "floor_carpet_blush"],
	["boy", "wall_paint_powder_blue", "floor_boards_white"],
	["ensuite", "wall_marble_white", "floor_hex_white"],
]


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	var sets: Array = []
	for arg: String in args.slice(1):
		var parts: PackedStringArray = arg.split(",")
		if parts.size() == 3:
			sets.append([parts[0], parts[1], parts[2]])
	if sets.is_empty():
		sets = DEFAULT_SETS
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	get_window().size = Vector2i(1280, 720)
	for i: int in 10:
		await get_tree().process_frame
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null:
		player.process_mode = Node.PROCESS_MODE_DISABLED
	var camera: Camera3D = Camera3D.new()
	camera.fov = 70.0
	game.add_child(camera)
	var index: int = 0
	for entry: Array in sets:
		var room_id: String = entry[0]
		if not VIEWS.has(room_id):
			continue
		VILLA_DECOR.apply_saved(get_tree())
		VILLA_DECOR.apply_room(get_tree(), room_id, entry[1], entry[2])
		camera.global_position = VIEWS[room_id][0]
		camera.look_at(VIEWS[room_id][1], Vector3.UP)
		camera.make_current()
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		var name: String = "%02d_%s_%s_%s" % [index, room_id, entry[1] if entry[1] != "" else "original", entry[2] if entry[2] != "" else "original"]
		image.save_jpg(out_dir.path_join(name + ".jpg"), 0.85)
		print("saved ", name)
		index += 1
	VILLA_DECOR.apply_saved(get_tree())
	# The Decorate panel itself, opened where the player stands, with a preview.
	if player is Node3D:
		(player as Node3D).global_position = Vector3(6.0, 0.9, 4.0)
	camera.global_position = VIEWS["living"][0]
	camera.look_at(VIEWS["living"][1], Vector3.UP)
	UIManager.open_decorate()
	var panel: Node = game.get_node_or_null("DecoratePanel")
	if panel != null:
		panel.call("preview_finish", "wall_botanical")
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("panel_walls.jpg"), 0.85)
		panel.call("set_surface", "floors")
		panel.call("preview_finish", "floor_herringbone_oak")
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("panel_floors.jpg"), 0.85)
		print("saved panel shots")
		panel.call("close_panel")
	get_tree().quit()
