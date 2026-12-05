extends Node
## Renders villa rooms with whole-room Furnish styles, to judge the library
## pieces in the real house light. Everything is only previewed, never saved.
## Run windowed:
##   godot --path . --scene res://tools/furnish_shot.tscn -- <output folder> [room,style]...
## style "original" keeps the original pieces.

## room_id -> [camera position, look-at point]; "pool" and "lounge" are garden views
## measured from a place.
const VIEWS: Dictionary = {
	"living": [Vector3(7.6, 1.6, 6.6), Vector3(1.0, 0.9, 1.0)],
	"kitchen": [Vector3(9.6, 1.6, 6.6), Vector3(16.5, 0.9, 1.0)],
	"study": [Vector3(4.4, 1.6, 12.0), Vector3(0.5, 0.9, 8.0)],
	"hall": [Vector3(16.8, 1.6, 10.6), Vector3(6.5, 0.9, 9.0)],
	"master": [Vector3(7.6, 4.6, 6.6), Vector3(1.0, 3.9, 1.0)],
	"girl": [Vector3(12.6, 4.6, 6.8), Vector3(9.2, 3.9, 0.6)],
	"boy": [Vector3(13.6, 4.6, 6.8), Vector3(17.0, 3.9, 0.6)],
	"ensuite": [Vector3(4.4, 4.6, 12.0), Vector3(0.5, 3.9, 8.0)],
	"uphall": [Vector3(16.8, 4.6, 10.6), Vector3(6.5, 3.9, 9.0)],
}
const GARDEN_VIEWS: Dictionary = {
	"lounge": ["lounge_fire_table", Vector3(4.2, 2.4, 3.6)],
	"pool": ["pool_lounger_1", Vector3(4.0, 2.2, 3.2)],
}
const DEFAULT_SETS: Array = [
	["living", "original"], ["living", "scandinavian"], ["living", "mid_century"], ["living", "bohemian"],
	["living", "modern_luxury"], ["kitchen", "industrial"], ["study", "classic"], ["hall", "rustic"],
	["master", "original"], ["master", "minimalist"], ["master", "vintage"], ["girl", "core"], ["boy", "retro"],
	["ensuite", "core"], ["uphall", "scandinavian"], ["lounge", "original"], ["lounge", "core"], ["pool", "core"],
]

var _places: FurniturePlaces
var _panel: FurnishPanel


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	var sets: Array = []
	for arg: String in args.slice(1):
		var parts: PackedStringArray = arg.split(",")
		if parts.size() == 2:
			sets.append([parts[0], parts[1]])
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
	_places = get_tree().get_first_node_in_group(FurniturePlaces.GROUP)
	_places.collect_places()
	var camera: Camera3D = Camera3D.new()
	camera.fov = 70.0
	game.add_child(camera)
	var index: int = 0
	for entry: Array in sets:
		var view: String = entry[0]
		var style: String = entry[1]
		var room: String = "garden" if GARDEN_VIEWS.has(view) else view
		_places.discard_preview()
		for place_id: String in _places.places_in_room(room):
			if style == "original":
				continue
			for asset_id: String in _places.candidates(place_id):
				if FurniturePlaces.style_of(asset_id) == style:
					_places.preview(place_id, asset_id)
					break
		if GARDEN_VIEWS.has(view):
			var target: Node3D = _places.place_node(str(GARDEN_VIEWS[view][0]))
			camera.global_position = target.global_position + (GARDEN_VIEWS[view][1] as Vector3)
			camera.look_at(target.global_position + Vector3(0.0, 0.4, 0.0), Vector3.UP)
		elif VIEWS.has(view):
			camera.global_position = VIEWS[view][0]
			camera.look_at(VIEWS[view][1], Vector3.UP)
		else:
			continue
		camera.make_current()
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var name: String = "%02d_%s_%s" % [index, view, style]
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join(name + ".jpg"), 0.85)
		print("saved ", name)
		index += 1
	_places.discard_preview()
	# The panel itself, open on the living-room sofa with a preview.
	camera.global_position = VIEWS["living"][0]
	camera.look_at(VIEWS["living"][1], Vector3.UP)
	AppManager.set_paused(true)
	_panel = game.get_node_or_null("FurnishPanel")
	if _panel != null:
		_panel.open_panel("living", "sofa")
		var candidates: Array[String] = _places.candidates("sofa")
		_panel.preview_model(candidates[min(7, candidates.size() - 1)])
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("panel_sofa.jpg"), 0.85)
		_panel.close_panel()
	# Pause menu with the new button.
	for i: int in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out_dir.path_join("pause_menu.jpg"), 0.85)
	_places.discard_preview()
	print("furnish shots done")
	get_tree().quit()
