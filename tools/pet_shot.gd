extends Node
## Screenshots of petting the dog in the real garden: from the side, from
## behind (third person) and first person, plus the kennel's name plate.
## Only shows; saves nothing. Run windowed:
##   godot --path . --scene res://tools/pet_shot.tscn -- <output folder> [breed]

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
	var dog: FamilyDog = get_tree().get_first_node_in_group("family_dog") as FamilyDog
	if args.size() > 1:
		dog.set_breed(args[1])
	player.global_position = dog.home_position + Vector3(2.2, 0.05, 0.0)
	player.rotation.y = PI / 2.0
	player.set_third_person(true)
	await _frames(90)
	dog._pet_body.interact(player)
	await _frames(70)
	await _shot("pet_behind")
	var side: Camera3D = Camera3D.new()
	add_child(side)
	var middle: Vector3 = (player.global_position + dog.global_position) * 0.5
	side.look_at_from_position(middle + Vector3(0.0, 0.9, 2.6), middle + Vector3(0.0, 0.45, 0.0), Vector3.UP)
	side.make_current()
	await _shot("pet_side")
	player.camera.make_current()
	player.set_third_person(false)
	player.camera.rotation.x = deg_to_rad(-30.0)
	await _frames(5)
	await _shot("pet_first_person")
	var kennel: Node3D = get_tree().root.find_child("KennelSign", true, false) as Node3D
	if kennel != null:
		side.look_at_from_position(kennel.global_position + Vector3(1.4, 1.0, 0.3), kennel.global_position + Vector3(0.5, 0.8, 0.0), Vector3.UP)
		side.make_current()
		await _shot("kennel_plate")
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
