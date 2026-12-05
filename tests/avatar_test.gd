extends Node
## Checks the player's character: both Blender models load with their
## animations, the animation follows speed and the body turns to the movement,
## the holding pose and photo in hands work,
## the network state round-trips, the setting is validated and saved, the
## player carries the avatar (shadow only in first person, seen from behind
## with V) and both choosers offer the two characters. The settings file is
## restored afterwards.

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting avatar tests.")
	var settings_before: Dictionary = _snapshot_file(SaveManager.SETTINGS_FILE)
	var settings_backup_before: Dictionary = _snapshot_file(SaveManager.SETTINGS_FILE + ".bak")
	var kind_before: String = SaveManager.get_avatar_kind()

	# Both kinds load the Blender model with a skeleton and six animations.
	for kind: String in Avatar.KINDS:
		var avatar: Avatar = Avatar.new(kind)
		add_child(avatar)
		await get_tree().process_frame
		_check(avatar.find_children("*", "Skeleton3D", true, false).size() == 1, "%s avatar should have one skeleton." % kind)
		var players: Array[Node] = avatar.find_children("*", "AnimationPlayer", true, false)
		_check(players.size() == 1, "%s avatar should have an AnimationPlayer." % kind)
		if players.size() == 1:
			for animation_name: String in ["Idle", "Walk", "Run", "HoldIdle", "HoldWalk", "HoldRun"]:
				_check((players[0] as AnimationPlayer).has_animation(animation_name), "%s avatar should have the %s animation." % [kind, animation_name])
		var top: float = _top_of(avatar)
		_check(top > 1.6 and top < 1.9, "%s avatar should be about 1.7 m tall (got %.2f)." % [kind, top])
		_check(avatar.get_animation_name() == "Idle", "A standing avatar should play Idle.")
		avatar.queue_free()
	_check(Avatar.clean_kind("robot") == Avatar.DEFAULT_KIND, "Unknown kinds should fall back to the default.")

	# Animation follows speed; the body turns towards the movement.
	var walker: Avatar = Avatar.new("male")
	add_child(walker)
	await get_tree().process_frame
	walker.set_motion(1.4, true, Vector3(0.0, 0.0, -1.0))
	await get_tree().process_frame
	_check(walker.get_animation_name() == "Walk", "Slow movement should play Walk (got %s)." % walker.get_animation_name())
	_check(absf(walker.get_animation_speed() - 1.0) < 0.05, "Walk at 1.4 m/s should play at normal speed.")
	walker.set_motion(0.7, true, Vector3(0.0, 0.0, -1.0))
	await get_tree().process_frame
	_check(walker.get_animation_speed() < 0.6, "Slower walking should slow the animation.")
	walker.set_motion(4.5, true, Vector3(1.0, 0.0, 0.0))
	for i: int in 60:
		await get_tree().process_frame
	_check(walker.get_animation_name() == "Run", "Fast movement should play Run.")
	var run_rate: float = walker.get_animation_speed() * Avatar.RUN_STRIDE / Avatar.RUN_CYCLE
	_check(absf(run_rate - 4.5) < 0.3, "Run should cover the ground it moves over (%.2f m/s)." % run_rate)
	_check(absf(angle_difference(walker.get_facing(), -PI / 2.0)) < 0.1, "Moving right should turn the body right (facing %.2f)." % walker.get_facing())
	walker.set_motion(4.5, false, Vector3(1.0, 0.0, 0.0))
	await get_tree().process_frame
	_check(walker.get_animation_name() == "Idle", "In the air the run should stop.")
	walker.set_holding(true)
	walker.set_motion(1.4, true, Vector3(1.0, 0.0, 0.0))
	for i: int in 60:
		await get_tree().process_frame
	_check(walker.get_animation_name() == "HoldWalk", "Holding something should use the hold animations.")
	_check(absf(walker.get_facing()) < 0.1, "Holding something should face forward.")
	var hold: Transform3D = walker.get_hold_transform()
	var hold_local: Vector3 = walker.to_local(hold.origin)
	_check(hold_local.y > 0.8 and hold_local.y < 1.5 and hold_local.z < -0.1, "The held photo should be in front of the chest (got %s)." % hold_local)
	walker.set_holding(false)
	walker.set_motion(0.0, true)
	walker.set_kind("female")
	await get_tree().process_frame
	_check(walker.kind == "female" and walker.find_children("*", "Skeleton3D", true, false).size() == 1, "set_kind should load the other model.")

	# Network state round trip (for the partner's avatar later).
	walker.global_position = Vector3(1.0, 0.0, 2.0)
	walker.set_motion(3.0, true)
	var state: Dictionary = walker.get_network_state()
	_check(state["kind"] == "female" and (state["position"] as Array).size() == 3, "The network state should carry kind and position.")
	var remote: Avatar = Avatar.new("male")
	add_child(remote)
	remote.apply_network_state(state)
	_check(remote.kind == "female", "A remote avatar should take the kind from the state.")
	_check(remote.global_position.distance_to(Vector3(1.0, 0.0, 2.0)) < 0.01, "The first remote state should place the avatar at once.")
	state["position"] = [3.0, 0.0, 2.0]
	remote.apply_network_state(state)
	for i: int in 60:
		await get_tree().process_frame
	_check(remote.global_position.distance_to(Vector3(3.0, 0.0, 2.0)) < 0.1, "Later states should move the remote avatar smoothly to the new place.")
	remote.apply_network_state({"position": ["x", null, 1], "yaw": INF})
	_check(remote.global_position.is_finite(), "A broken state should not move the avatar.")
	walker.queue_free()
	remote.queue_free()

	# The setting.
	_check(SaveManager.set_avatar_kind("male") == "", "Saving the male character should work.")
	_check(SaveManager.get_avatar_kind() == "male", "The saved character should be read back.")
	SaveManager._load_user_settings()
	_check(SaveManager.get_avatar_kind() == "male", "The character should survive a reload.")
	_check(SaveManager.set_avatar_kind("dragon") != "", "Unknown characters should be refused.")
	_check(SaveManager.save_user_settings({"avatar": 3}).has("error"), "A non-text character should be refused.")
	var other: Dictionary = SaveManager.get_user_settings()
	other.erase("avatar")
	other["music_volume"] = 0.33
	_check(not SaveManager.save_user_settings(other).has("error"), "Saving other settings should work.")
	_check(SaveManager.get_avatar_kind() == "male", "Saving other settings should keep the character.")

	# The player in the game.
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 6:
		await get_tree().process_frame
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	_check(player != null and player.avatar != null, "The player should carry an avatar.")
	if player != null and player.avatar != null:
		_check(player.avatar.kind == "male", "The player's avatar should follow the setting.")
		var face: MeshInstance3D = player.avatar.find_children("*", "MeshInstance3D", true, false).front() as MeshInstance3D
		_check(face != null and face.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "In first person the body should only cast its shadow.")
		SaveManager.set_avatar_kind("female")
		await get_tree().process_frame
		_check(player.avatar.kind == "female", "Changing the setting should change the player's avatar at once.")
		player.set_third_person(true)
		await get_tree().process_frame
		face = player.avatar.find_children("*", "MeshInstance3D", true, false).front() as MeshInstance3D
		_check(face != null and face.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "In third person the body should be seen.")
		var carry: PhotoCarryController = player.photo_carry_controller
		var memories: Array[MemoryRecord] = SaveManager.get_all_memories()
		if not memories.is_empty() and not carry.start_carry(memories[0].id).has("error"):
			for i: int in 3:
				await get_tree().process_frame
			_check(player.third_person, "Taking a photo should keep the view from behind.")
			_check(player.avatar.holding, "Carrying a photo should show the holding pose.")
			var polaroid: Node3D = carry.get_child(0) as Node3D
			_check(polaroid.top_level and polaroid.global_position.distance_to(player.avatar.get_hold_transform().origin) < 0.05, "In the view from behind the photo should be in the hands.")
			player.set_third_person(false)
			for i: int in 2:
				await get_tree().process_frame
			_check(not polaroid.top_level and polaroid.position.is_equal_approx(PhotoCarryController.POLAROID_EYE_POSITION), "In first person the photo should go back before the eyes.")
			carry.clear_carry()
			await get_tree().process_frame
			_check(not player.avatar.holding, "Putting the photo away should end the holding pose.")
			player.set_third_person(true)
			await get_tree().process_frame
		else:
			print("No memory to carry in this save; the photo-in-hands check was skipped.")
		_check(player.camera.position.z > 0.3, "In third person the camera should sit behind the player.")
		var ray: RayCast3D = player.get_node("Camera3D/InteractionController/RayCast3D")
		_check(ray.target_position.length() > PlayerController.INTERACTION_DISTANCE, "The reach should grow by the camera distance in third person.")
		player.set_third_person(false)
		await get_tree().process_frame
		_check(player.camera.position.is_equal_approx(Vector3(0.0, PlayerController.EYE_HEIGHT, 0.0)), "First person should put the camera back at the eyes.")
		_check(is_equal_approx(ray.target_position.length(), PlayerController.INTERACTION_DISTANCE), "First person should restore the reach.")
	game.queue_free()
	await get_tree().process_frame

	# The choosers.
	var chooser: AvatarChooser = AvatarChooser.new("male")
	add_child(chooser)
	await get_tree().process_frame
	var picked: Array[String] = []
	chooser.kind_selected.connect(func(kind: String) -> void: picked.append(kind))
	var female_button: Button = chooser.get_node("Choose_female")
	var male_button: Button = chooser.get_node("Choose_male")
	_check(male_button.button_pressed and not female_button.button_pressed, "The chooser should show the current character.")
	female_button.pressed.emit()
	_check(chooser.selected_kind == "female" and picked == ["female"], "Clicking a card should choose it.")
	_check(female_button.button_pressed and not male_button.button_pressed, "Only the chosen card should look pressed.")
	chooser.queue_free()
	var settings_panel: SettingsPanel = (load("res://scenes/ui/settings_panel.tscn") as PackedScene).instantiate()
	add_child(settings_panel)
	await get_tree().process_frame
	_check(settings_panel.find_child("AvatarChooser", true, false) != null, "Settings should offer the character choice.")
	settings_panel.queue_free()
	var menu: Node = (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await get_tree().process_frame
	var homes: HomesPanel = menu.get_homes_panel()
	homes.open_panel()
	homes.show_view("add_offline")
	await get_tree().process_frame
	_check(homes.find_child("AvatarChooser", true, false) != null, "Creating a home should offer the character choice.")
	menu.queue_free()
	await get_tree().process_frame

	# Put the settings back.
	_restore_file(SaveManager.SETTINGS_FILE, settings_before)
	_restore_file(SaveManager.SETTINGS_FILE + ".bak", settings_backup_before)
	SaveManager._load_user_settings()
	_check(SaveManager.get_avatar_kind() == kind_before or not bool(settings_before["exists"]), "The original settings should be restored.")

	if _failures.is_empty():
		print("Avatar tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Avatar tests failed: %d" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _top_of(avatar: Avatar) -> float:
	var top: float = 0.0
	for node: Node in avatar.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		var box: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		top = maxf(top, box.end.y - avatar.global_position.y)
	return top


func _snapshot_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "text": ""}
	return {"exists": true, "text": FileAccess.get_file_as_string(path)}


func _restore_file(path: String, snapshot: Dictionary) -> void:
	if not bool(snapshot.get("exists", false)):
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_check(false, "Could not restore the settings file.")
		return
	file.store_string(str(snapshot["text"]))
	file.close()


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
