extends Node
## Screenshots of the wardrobe screen in the real house: the doors swinging
## open, the catalogue in every category, a few outfits tried on and the
## character turned around, and a second bedroom's wardrobe. Never saves a
## look (closes with "cancel"). Run windowed:
##   godot --path . --scene res://tools/wardrobe_shot.tscn -- <output folder>

const OUTFITS: Array = [
	["lumberjack", ["set_lumberjack"]],
	["suit", ["set_suit"]],
	["street", ["set_street"]],
	["cowboy", ["set_cowboy"]],
	["gardener", ["set_gardener"]],
	["ski", ["set_ski"]],
	["rocker", ["set_rocker"]],
	["bookworm", ["set_bookworm"]],
]
## Tried on a feminine character at the second wardrobe.
const SECOND: Array = [
	["gothic", ["set_gothic"]],
	["sporty", ["set_sporty"]],
	["preppy", ["set_preppy"]],
	["tuxedo", ["set_tuxedo"]],
	["cosy", ["set_cosy"]],
]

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
	player.set_physics_process(false)
	var wardrobes: Array[Node] = get_tree().get_nodes_in_group("wardrobes")
	print("WARDROBES ", wardrobes.size())
	for index: int in mini(wardrobes.size(), 2):
		var body: Interactable = wardrobes[index] as Interactable
		player.global_position = body.global_position + Vector3(0.0, 0.05, 0.0)
		await _frames(20)
		body.interact(player)
		await _frames(1)
		var screen: WardrobeScreen = UIManager._wardrobe
		# Halfway through the doors swinging.
		var waited: int = 0
		while screen.is_busy() and (screen.door_angles().is_empty() or absf(screen.door_angles()[0]) < 0.7) and waited < 240:
			await _frames(1)
			waited += 1
		await _shot("w%d_doors_swinging" % index)
		if screen.is_busy():
			await screen.opened
		await _frames(90)
		await _shot("w%d_open_first" % index)
		if index == 1:
			# Never saved: the look only lives on the screen until Cancel.
			screen.look = CharacterLook.preset("sofie")
			screen.preview.set_look(screen.look)
			screen._show_category("styles")
			await _frames(120)
			await _shot("w1_styles_woman")
			for outfit: Array in SECOND:
				for id: String in outfit[1]:
					screen.wear(WardrobeCatalogue.find(id))
				await _frames(20)
				await _shot("w1_outfit_%s_front" % outfit[0])
				screen.turn(PI)
				await _frames(5)
				await _shot("w1_outfit_%s_back" % outfit[0])
				screen.turn(PI)
		if index == 0:
			for key: String in WardrobeCatalogue.CATEGORIES:
				screen._show_category(key)
				await _frames(90)
				await _shot("w0_cat_%s" % key)
			for outfit: Array in OUTFITS:
				screen.undo()
				for id: String in outfit[1]:
					var item: Dictionary = WardrobeCatalogue.find(id)
					if item.is_empty():
						print("MISSING ITEM ", id)
						continue
					screen.wear(item)
				await _frames(20)
				await _shot("w0_outfit_%s_front" % outfit[0])
				screen.turn(PI * 0.5)
				await _frames(5)
				await _shot("w0_outfit_%s_side" % outfit[0])
				screen.turn(PI * 0.5)
				await _frames(5)
				await _shot("w0_outfit_%s_back" % outfit[0])
				screen.turn(PI)
			# A clash: a top over the long dress says what it takes off.
			screen.undo()
			screen.wear(WardrobeCatalogue.find("dress_long_dress_forest"))
			screen._show_category("tops")
			await _frames(60)
			await _shot("w0_clash_labels")
		screen.close(false)
		await screen.closed
		await _frames(10)
		await _shot("w%d_closed" % index)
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
