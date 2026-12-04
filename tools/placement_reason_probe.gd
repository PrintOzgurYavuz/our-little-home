extends Node
## Copies a memories.json (path after --) into a throwaway home and loads the
## game, so load-time placement checks print their reasons. Removes the
## throwaway home afterwards; the real homes are never opened.

const TEST_HOME_ID: String = "0e7700aa-1e77-4e77-8e77-1e771e771e79"


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var folder: String = SaveManager.get_home_directory(TEST_HOME_ID)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder.path_join("media")))
	var source: String = FileAccess.get_file_as_string(args[0])
	var file: FileAccess = FileAccess.open(folder.path_join("memories.json"), FileAccess.WRITE)
	file.store_string(source)
	file.close()
	# Photos too (sizes matter for the checks): copy from the media folder next to it.
	var media_source: String = args[0].get_base_dir().path_join("media")
	for name: String in DirAccess.get_files_at(media_source):
		DirAccess.copy_absolute(media_source.path_join(name), ProjectSettings.globalize_path(folder.path_join("media").path_join(name)))
	SaveManager.set_active_home(TEST_HOME_ID)
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 5:
		await get_tree().physics_frame
	var placed: int = 0
	for memory: MemoryRecord in SaveManager.get_all_memories():
		if not memory.placement.is_empty():
			placed += 1
	print("PROBE placed after load: ", placed)
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	var absolute: String = ProjectSettings.globalize_path(folder)
	for sub: String in ["media", ""]:
		var path: String = absolute.path_join(sub) if sub != "" else absolute
		for file_name: String in DirAccess.get_files_at(path):
			DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(absolute.path_join("media"))
	DirAccess.remove_absolute(absolute)
	get_tree().quit()
