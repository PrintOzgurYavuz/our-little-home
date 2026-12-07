extends Node
## Screenshots of the Home Studio in the real game: the computer in the Study,
## the room cards, room views with the cutaway, hover, the object panel
## (models, materials), the wall panel and outdoor views. Only previews;
## everything is discarded, nothing is saved. Run windowed:
##   godot --path . --scene res://tools/design_studio_shot.tscn -- <output folder> [room ids...]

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
	var computer: Node3D = get_tree().get_first_node_in_group("design_computer") as Node3D
	print("computer at ", computer.global_position if computer != null else Vector3.INF)
	if computer != null:
		player.global_position = computer.global_position + Vector3(0.0, -0.75, -1.3)
		player.rotation.y = 0.0
		player.look_at(Vector3(computer.global_position.x, player.global_position.y, computer.global_position.z), Vector3.UP)
		player.camera.rotation.x = deg_to_rad(-22.0)
	await _frames(20)
	await _shot("01_computer")
	var studio: DesignStudio = UIManager.get_design_studio()
	UIManager.open_design_studio()
	await _frames(90)
	await _shot("02_room_cards")
	var room_ids: Array[String] = ["living", "master", "kitchen", "study", "garden", "balcony", "boy"]
	if args.size() > 1:
		room_ids.assign(args.slice(1))
	for room_id: String in room_ids:
		var room: Dictionary = studio._room_by_id(room_id)
		if room.is_empty():
			continue
		studio.open_room(room)
		await _frames(30)
		await _shot("03_room_%s" % room_id)
		if room_id == "living":
			var view: DesignRoomView = studio.room_view
			var point: Vector2 = view.screen_point_of({"type": "place", "id": "sofa"})
			studio.hover_at(point)
			await _frames(4)
			await _shot("04_hover_sofa")
			studio.click_at(point)
			await _frames(6)
			await _shot("05_sofa_models")
			var models: Array[String] = studio.places.candidates("sofa")
			if not models.is_empty():
				studio.choose_model("sofa", models[min(3, models.size() - 1)])
				await _frames(10)
				await _shot("06_sofa_new_model")
				studio._on_tab("materials")
				var object: CustomizableObject = studio.places.customizable_at("sofa")
				if object != null and not object.slot_ids().is_empty():
					var slot_id: String = object.slot_ids()[0]
					var materials: Array[Dictionary] = object.compatible_materials(slot_id)
					if materials.size() > 4:
						studio.choose_material("sofa", slot_id, str(materials[4]["id"]))
				await _frames(10)
				await _shot("07_sofa_materials")
			studio.camera.orbit(Vector2(-260, -60))
			studio.camera.zoom(-2)
			await _frames(30)
			await _shot("08_orbit_zoom")
			studio.click_at(view.screen_point_of({"type": "floor", "id": "living"}))
			await _frames(6)
			await _shot("09_floor_panel")
			studio._select({"type": "wall", "id": "living", "name": "Walls"})
			var walls: Array[Dictionary] = preload("res://scripts/house/finish_library.gd").walls()
			if walls.size() > 6:
				studio.choose_finish("living", "walls", str(walls[6]["id"]))
			await _frames(8)
			await _shot("09_wall_panel")
			studio.discard_changes()
			studio._select({"type": "room", "id": "living", "name": "Whole room"})
			var styles: Array[String] = studio.room_styles()
			var pick_style: String = "scandinavian" if "scandinavian" in styles else styles[0]
			studio.preview_room_style(pick_style)
			await _frames(20)
			await _shot("11_room_style")
			studio.set_comparing(true)
			await _frames(20)
			await _shot("12_compare_before")
			studio.set_comparing(false)
			await _frames(20)
			await _shot("13_compare_after")
			studio.discard_changes()
			studio._select({})
		if room_id == "garden" and studio.in_zone_overview():
			await _garden_shots(studio)
		if room_id == "living":
			var sofa_original: CustomizableObject = studio.places.materials_object("sofa")
			if sofa_original != null and not sofa_original.slot_ids().is_empty():
				var slot: String = sofa_original.slot_ids()[0]
				var options: Array[Dictionary] = sofa_original.compatible_materials(slot)
				if options.size() > 3:
					studio._select({"type": "place", "id": "sofa", "name": "Sofa"})
					studio._on_tab("materials")
					studio.choose_material("sofa", slot, str(options[3]["id"]))
					await _frames(10)
					await _shot("14_original_sofa_colour")
					studio.discard_changes()
					studio._select({})
	studio._show_rooms_screen()
	await _frames(10)
	await studio._close_now()
	await _frames(10)
	await _shot("10_back_in_study")
	get_tree().quit()


## The garden's areas: hover one, zoom in, pick a piece inside, then the
## dog house and the pergola with their new library models.
func _garden_shots(studio: DesignStudio) -> void:
	var view: DesignRoomView = studio.room_view
	var point: Vector2 = view.screen_point_of({"type": "place", "id": "pool_lounger_1"})
	studio.hover_at(point)
	await _frames(6)
	await _shot("15_garden_hover_pool")
	studio.hover_at(studio.zone_screen_point("lounge"))
	await _frames(6)
	await _shot("16_garden_hover_lounge")
	studio.click_at(point)
	await _frames(60)
	await _shot("17_garden_pool_zoomed")
	point = view.screen_point_of({"type": "place", "id": "pool_lounger_1"})
	studio.hover_at(point)
	studio.click_at(point)
	await _frames(10)
	await _shot("18_garden_pool_lounger")
	studio._select({})
	for zone_id: String in ["dog", "pergola", "lounge", "front"]:
		studio.show_whole_room()
		await _frames(30)
		studio.click_at(studio.zone_screen_point(zone_id))
		await _frames(60)
		await _shot("19_garden_%s" % zone_id)
	studio.open_zone("dog")
	await _frames(40)
	studio._select({"type": "place", "id": "dog_house", "name": "Dog house"})
	var kennels: Array[String] = studio.places.candidates("dog_house")
	if not kennels.is_empty():
		studio.choose_model("dog_house", kennels[0])
	await _frames(15)
	await _shot("20_dog_house_model")
	studio.open_zone("pergola")
	await _frames(40)
	studio._select({"type": "place", "id": "pergola_table", "name": "Pergola table"})
	studio.choose_model("pergola_table", "garden_table_01")
	await _frames(15)
	await _shot("21_pergola_table_model")
	studio.open_zone("front")
	await _frames(40)
	studio._select({"type": "place", "id": "snowman", "name": "Snowman"})
	studio.choose_model("snowman", "snowman_02")
	await _frames(15)
	await _shot("22_front_snowman")
	studio._select({"type": "place", "id": "front_wreath", "name": "Door wreath"})
	studio.choose_model("front_wreath", "christmas_wreath_02")
	await _frames(15)
	await _shot("23_front_wreath")
	studio.discard_changes()
	studio._select({})
	studio.show_whole_room()
	await _frames(20)
	await _shot("24_garden_with_front")
	# The Christmas tree in the living room and its other trees.
	studio.open_room(studio._room_by_id("living"))
	await _frames(30)
	studio._select({"type": "place", "id": "christmas_tree", "name": "Christmas tree"})
	await _frames(10)
	await _shot("25_christmas_tree_choices")
	for tree: String in ["christmas_tree_03", "christmas_tree_04", "christmas_tree_05"]:
		studio.choose_model("christmas_tree", tree)
		await _frames(15)
		await _shot("26_%s" % tree)
	studio.discard_changes()
	studio._select({})


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(_out.path_join(shot_name + ".jpg"), 0.85)
	print("saved ", shot_name)
