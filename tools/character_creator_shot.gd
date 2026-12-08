extends Node
## Screenshots of the character creator (never saves a look): the Body tab
## with a ready-made start, the Face tab up close, and a row of random
## characters. Run windowed:
##   godot --path . --scene res://tools/character_creator_shot.tscn -- <output folder>


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1280, 800)
	var creator: CharacterCreator = CharacterCreator.new()
	add_child(creator)
	await get_tree().process_frame
	creator.open_creator(CharacterLook.preset("amara"))
	await _settle(40)
	await _save(out_dir.path_join("creator_body.png"))
	var tabs: TabContainer = creator.find_child("Tabs", true, false) as TabContainer
	tabs.current_tab = 1
	creator.set_value("shapes/smile", 0.8)
	creator.set_value("glasses", true)
	(creator.find_child("FaceButton", true, false) as Button).pressed.emit()
	await _settle(50)
	await _save(out_dir.path_join("creator_face.png"))
	tabs.current_tab = 2
	creator.use_preset("kwame")
	creator.set_value("frame", "woman")
	await _settle(40)
	await _save(out_dir.path_join("creator_hair.png"))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	(creator.find_child("FaceButton", true, false) as Button).pressed.emit()
	tabs.current_tab = 3
	for i: int in 4:
		creator.look = CharacterLook.random_look(rng)
		creator.set_value("height", creator.look["height"])
		await _settle(35)
		await _save(out_dir.path_join("creator_random_%d.png" % i))
	get_tree().quit()


func _settle(frames: int) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _save(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("SHOT ", path)
