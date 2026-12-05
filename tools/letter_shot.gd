extends Node
## Hangs two test letters (taped on a wall, pinned on a corkboard) in a
## throwaway home and saves close-up PNGs. Never touches the real homes.
## Run windowed: godot --path . --scene res://tools/letter_shot.tscn -- <output folder>

const TEST_HOME_ID: String = "0e7700aa-1e77-4e77-8e77-1e771e771e78"


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else OS.get_user_data_dir()
	SaveManager.set_active_home(TEST_HOME_ID)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	get_window().size = Vector2i(1280, 720)
	for i: int in 10:
		await get_tree().process_frame
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	var category_id: String = str(SaveManager.get_letter_categories()[0]["id"])
	var wall_letter: LetterRecord = SaveManager.create_letter("For a grey Monday", "Hello.", category_id, "", "", "", "", "Open when you miss me")["record"]
	var board_letter: LetterRecord = SaveManager.create_letter("Our first trip", "Hello.", category_id)["record"]
	var shots: Array = []
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		var surface: PhotoPlacementSurface = node as PhotoPlacementSurface
		var boards: Array[Dictionary] = surface._boards_on_face()
		var target: LetterRecord = board_letter if not boards.is_empty() else wall_letter
		if not SaveManager.get_letter(target.id).placement.is_empty():
			continue
		var local: Vector3 = Vector3(0.0, 0.2, 0.0)
		if not boards.is_empty():
			var center: Vector3 = boards[0]["center"]
			local = Vector3(center.x - 0.2, center.y + 0.15, 0.0)
		var world: Vector3 = surface.to_global(local)
		if surface.update_preview_error(world, target.id) != "":
			continue
		player.photo_carry_controller.start_letter_carry(target.id, 0.05)
		surface.interact_at(player.get_node("Camera3D/InteractionController"), world)
		if not SaveManager.get_letter(target.id).placement.is_empty():
			var normal: Vector3 = surface.global_transform.basis.z.normalized()
			shots.append([target.title.to_snake_case(), world + normal * 0.9, world])
		if not SaveManager.get_letter(wall_letter.id).placement.is_empty() and not SaveManager.get_letter(board_letter.id).placement.is_empty():
			break
	player.process_mode = Node.PROCESS_MODE_DISABLED
	var camera: Camera3D = Camera3D.new()
	camera.fov = 60.0
	game.add_child(camera)
	for shot: Array in shots:
		camera.global_position = shot[1]
		camera.look_at(shot[2], Vector3.UP)
		camera.make_current()
		for i: int in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("letter_%s.png" % shot[0]))
		print("saved ", shot[0], " at ", shot[2])
	# The viewer with the new buttons.
	UIManager.open_letter_viewer(board_letter.id)
	var letter_ui: LetterUI = game.get_node("LetterUI")
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join("letter_sealed.png"))
	letter_ui._ask_to_open()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join("letter_sealed_confirm.png"))
	letter_ui._break_seal()
	await get_tree().create_timer(2.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join("letter_viewer.png"))
	print("saved viewer")
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(TEST_HOME_ID))
	for sub: String in ["media", ""]:
		var path: String = folder.path_join(sub) if sub != "" else folder
		for file_name: String in DirAccess.get_files_at(path):
			DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(folder.path_join("media"))
	DirAccess.remove_absolute(folder)
	get_tree().quit()
