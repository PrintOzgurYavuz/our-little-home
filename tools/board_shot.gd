extends Node
## Hangs test letters on a fridge door and over a corkboard edge in a
## throwaway home, then renders both to PNG. Never touches the real homes.
## Run windowed: godot --path . --scene res://tools/board_shot.tscn -- <output folder>

const TEST_HOME_ID: String = "0e7700aa-5c5c-4c5c-8c5c-5c5c5c5c5c5c"


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	SaveManager.set_active_home(TEST_HOME_ID)
	SaveManager.current_user_id = ""
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	get_window().size = Vector2i(1280, 720)
	for i: int in 10:
		await get_tree().process_frame
	var player: PlayerController = game.get_node("Player")
	var interactor: InteractionController = player.get_node("Camera3D/InteractionController")
	var carry: PhotoCarryController = player.photo_carry_controller
	var category_id: String = str(SaveManager.get_letter_categories()[0]["id"])
	var shots: Array = []
	for surface_node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		var surface: PhotoPlacementSurface = surface_node as PhotoPlacementSurface
		if surface.surface_id == "villa.fridge.door.right":
			var letter: LetterRecord = SaveManager.create_letter("Fridge", "On the fridge.", category_id, "", "", "", "", "Open when hungry")["record"]
			carry.start_letter_carry(letter.id)
			surface.interact_at(interactor, surface.to_global(Vector3(0.0, 0.15, 0.0)))
			carry.clear_carry()
			shots.append(["fridge_door", surface.to_global(Vector3(0.0, 0.0, 1.3)), surface.to_global(Vector3(0.0, 0.0, 0.0))])
		var boards: Array[Dictionary] = surface._boards_on_face()
		if boards.is_empty() or shots.size() > 2:
			continue
		var entry: Dictionary = boards[0]
		var center: Vector3 = entry["center"]
		var inner: Vector2 = entry["inner"]
		var edge_letter: LetterRecord = SaveManager.create_letter("Edge", "Over the edge.", category_id, "", "", "", "", "Over the frame")["record"]
		carry.start_letter_carry(edge_letter.id)
		var spot: Vector3 = surface.to_global(Vector3(center.x + inner.x - 0.03, center.y - 0.1, 0.0))
		print("board ", surface.surface_id, " error='", surface.update_preview_error(spot, edge_letter.id), "'")
		surface.interact_at(interactor, spot)
		carry.clear_carry()
		shots.append(["board_overhang", surface.to_global(Vector3(center.x + 0.2, center.y, 1.1)), surface.to_global(Vector3(center.x + inner.x, center.y - 0.1, 0.0))])
	player.process_mode = Node.PROCESS_MODE_DISABLED
	var camera: Camera3D = Camera3D.new()
	camera.fov = 60.0
	game.add_child(camera)
	for i: int in 4:
		await get_tree().process_frame
	for shot: Array in shots:
		camera.global_position = shot[1]
		camera.look_at(shot[2], Vector3.UP)
		camera.make_current()
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("%s.png" % shot[0]))
		print("saved ", shot[0])
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(TEST_HOME_ID))
	for sub: String in ["media", ""]:
		var path: String = folder.path_join(sub) if sub != "" else folder
		if DirAccess.dir_exists_absolute(path):
			for file_name: String in DirAccess.get_files_at(path):
				DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(folder.path_join("media"))
	DirAccess.remove_absolute(folder)
	get_tree().quit()
