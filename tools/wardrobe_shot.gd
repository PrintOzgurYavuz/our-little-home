extends Node
## Screenshots of the wardrobe in the real house and of a character in the
## new clothes, from behind and from the front. Never saves a look. Run windowed:
##   godot --path . --scene res://tools/wardrobe_shot.tscn -- <output folder>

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
	var wardrobe: CharacterCreator = UIManager.open_wardrobe()
	await _frames(30)
	await _shot("wardrobe_open")
	wardrobe.set_value("jacket", true)
	wardrobe.set_value("hat", "beanie")
	wardrobe.set_value("scarf", true)
	wardrobe.set_value("colours/scarf", "#c95b8a")
	await _frames(30)
	await _shot("wardrobe_winter")
	var tabs: TabContainer = wardrobe.find_child("Tabs", true, false) as TabContainer
	(tabs.get_child(3) as ScrollContainer).scroll_vertical = 400
	await _shot("wardrobe_scrolled")
	var winter: Dictionary = wardrobe.look.duplicate(true)
	wardrobe.close_creator(false)
	var dress: Dictionary = CharacterLook.preset("freya")
	dress["outfit"] = "dress"
	dress["hat"] = "cap"
	dress["colours"]["top"] = "#8a5a9e"
	for item: Array in [["winter", winter], ["dress", dress]]:
		player.avatar.set_look(item[1])
		player.avatar.set_kind(Avatar.CUSTOM_KIND)
		player.global_position = Vector3(8.0, 0.05, 20.0)
		player.rotation.y = deg_to_rad(180.0)
		player.set_third_person(true)
		await _frames(30)
		await _shot("worn_%s_behind" % item[0])
		var front: Camera3D = Camera3D.new()
		add_child(front)
		var at: Vector3 = player.global_position
		front.look_at_from_position(at + player.global_transform.basis.z * -2.6 + Vector3(0.0, 1.2, 0.0), at + Vector3(0.0, 0.95, 0.0), Vector3.UP)
		front.make_current()
		await _shot("worn_%s_front" % item[0])
		front.queue_free()
		player.camera.make_current()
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
