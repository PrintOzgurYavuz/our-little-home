extends Node
## Checks the player's character: both kinds build, walking moves the limbs,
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

	# Both kinds build with their joints.
	for kind: String in Avatar.KINDS:
		var avatar: Avatar = Avatar.new(kind)
		add_child(avatar)
		await get_tree().process_frame
		for joint: String in ["Body/Spine", "Body/Spine/Head", "Body/Spine/ArmLeft", "Body/Spine/ArmRight", "Body/LegLeft", "Body/LegRight"]:
			_check(avatar.get_node_or_null(joint) != null, "%s avatar should have %s." % [kind, joint])
		var has_long_hair: bool = avatar.find_child("HairLong", true, false) != null
		_check(has_long_hair == (kind == "female"), "Only the female avatar should have long hair.")
		var has_skirt: bool = avatar.find_child("Skirt", true, false) != null
		_check(has_skirt == (kind == "female"), "Only the female avatar should wear a skirt.")
		var top: float = _top_of(avatar)
		_check(top > 1.65 and top < 1.85, "%s avatar should be about 1.7 m tall (got %.2f)." % [kind, top])
		avatar.queue_free()
	_check(Avatar.clean_kind("robot") == Avatar.DEFAULT_KIND, "Unknown kinds should fall back to the default.")

	# Walking swings the legs in opposite directions; standing brings them back.
	var walker: Avatar = Avatar.new("male")
	add_child(walker)
	walker.set_motion(4.5, true)
	for i: int in 40:
		await get_tree().process_frame
	var leg_left: Node3D = walker.get_node("Body/LegLeft")
	var leg_right: Node3D = walker.get_node("Body/LegRight")
	var swung: bool = false
	for i: int in 30:
		await get_tree().process_frame
		if absf(leg_left.rotation.x) > 0.1 and signf(leg_left.rotation.x) != signf(leg_right.rotation.x):
			swung = true
	_check(swung, "Walking should swing the legs opposite each other.")
	walker.set_motion(0.0, true)
	for i: int in 90:
		await get_tree().process_frame
	_check(absf(leg_left.rotation.x) < 0.05, "Standing still should bring the legs back together.")
	walker.set_kind("female")
	await get_tree().process_frame
	_check(walker.find_child("HairLong", true, false) != null, "set_kind should rebuild the body as the other kind.")
	_check(walker.get_node("Body").get_child_count() > 0, "The rebuilt body should have parts.")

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
		var face: MeshInstance3D = player.avatar.find_child("Face", true, false) as MeshInstance3D
		_check(face != null and face.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "In first person the body should only cast its shadow.")
		SaveManager.set_avatar_kind("female")
		await get_tree().process_frame
		_check(player.avatar.kind == "female", "Changing the setting should change the player's avatar at once.")
		player.set_third_person(true)
		await get_tree().process_frame
		face = player.avatar.find_child("Face", true, false) as MeshInstance3D
		_check(face != null and face.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "In third person the body should be seen.")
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
