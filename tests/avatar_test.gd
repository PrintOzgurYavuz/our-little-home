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

	# The animations live once per body frame and are shared.
	for kind: String in Avatar.KINDS:
		if kind == Avatar.CUSTOM_KIND:
			continue
		var raw: Node = (load(Avatar.SCENES[kind]) as PackedScene).instantiate()
		_check(raw.find_children("*", "AnimationPlayer", true, false).is_empty(), "%s.glb should carry no animations of its own." % kind)
		raw.free()
	var first: Avatar = Avatar.new("female")
	var second: Avatar = Avatar.new("mei")
	add_child(first)
	add_child(second)
	await get_tree().process_frame
	var library_a: AnimationLibrary = (first.find_children("*", "AnimationPlayer", true, false).front() as AnimationPlayer).get_animation_library("")
	var library_b: AnimationLibrary = (second.find_children("*", "AnimationPlayer", true, false).front() as AnimationPlayer).get_animation_library("")
	_check(library_a == library_b and library_a == HumanAnimations.library("woman"), "Characters on the same frame should share one animation library.")
	_check(HumanAnimations.library("woman") != HumanAnimations.library("man"), "Each frame should have its own set.")
	# Seated, only the head turns to where the player looks, within limits.
	first.set_action("Sit")
	first.face_now(Vector3(0.0, 0.0, -1.0))
	for frame: int in 20:
		await get_tree().process_frame
	# (A modifier's pose is applied for drawing and then undone, so the
	# turn is read from the modifier itself.)
	var head_turn: HeadTurn = first.find_child("HeadTurn", true, false) as HeadTurn
	_check(head_turn != null, "The character should have a head turn.")
	var body_ahead: float = first._model.rotation.y
	first.look_at_point(first.global_position + Vector3(-5.0, 1.6, -0.5))
	for frame: int in 60:
		await get_tree().process_frame
	var turned: float = rad_to_deg(absf(head_turn._yaw)) if head_turn != null else 0.0
	_check(turned > 45.0 and turned <= rad_to_deg(HeadTurn.MAX_YAW) + 0.5, "The head should turn towards the side, within the neck's limit (%.1f deg)." % turned)
	_check(absf(first._model.rotation.y - body_ahead) < 0.001, "The seated body should not turn.")
	first.look_at_point(first.global_position + Vector3(0.3, 1.6, 6.0))
	for frame: int in 60:
		await get_tree().process_frame
	var behind: float = rad_to_deg(absf(head_turn._yaw)) if head_turn != null else 999.0
	_check(behind <= rad_to_deg(HeadTurn.MAX_YAW) + 0.5, "Looking behind turns no further than the limit (%.1f deg)." % behind)
	first.look_at_point(Vector3.INF)
	first.set_action("Pet")
	await get_tree().process_frame
	_check(first.get_animation_name() == "Pet", "An action should play while standing, got %s." % first.get_animation_name())
	first.set_action("Dance")
	_check(first.action == "", "Unknown actions should be ignored.")
	first.queue_free()
	second.queue_free()

	# Both kinds load the Blender model with a skeleton and six animations.
	for kind: String in Avatar.KINDS:
		var avatar: Avatar = Avatar.new(kind)
		add_child(avatar)
		await get_tree().process_frame
		_check(avatar.find_children("*", "Skeleton3D", true, false).size() == 1, "%s avatar should have one skeleton." % kind)
		var players: Array[Node] = avatar.find_children("*", "AnimationPlayer", true, false)
		_check(players.size() == 1, "%s avatar should have an AnimationPlayer." % kind)
		if players.size() == 1:
			for animation_name: String in ["Idle", "Walk", "Run", "HoldIdle", "HoldWalk", "HoldRun", "Jump", "HoldJump"]:
				_check((players[0] as AnimationPlayer).has_animation(animation_name), "%s avatar should have the %s animation." % [kind, animation_name])
			if (players[0] as AnimationPlayer).has_animation("Jump"):
				var jump: Animation = (players[0] as AnimationPlayer).get_animation("Jump")
				_check(jump.loop_mode == Animation.LOOP_NONE, "%s's jump should play once." % kind)
				_check(jump.length > 0.8 and jump.length < 1.0, "%s's jump should last about one jump (%.2f s)." % [kind, jump.length])
		var top: float = _top_of(avatar)
		# Big hair (Amara's afro) may add up to about 20 cm on top.
		_check(top > 1.6 and top < 1.95, "%s avatar should be about 1.7 m tall, hair included (got %.2f)." % [kind, top])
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
	# Jumping: at once when the owner says so, after a short delay for a fall,
	# and not at all for a step down a stair.
	walker.set_motion(1.4, true, Vector3(0.0, 0.0, -1.0))
	await get_tree().process_frame
	walker.set_motion(1.4, false, Vector3(0.0, 0.0, -1.0))
	await get_tree().process_frame
	_check(walker.get_animation_name() == "Walk", "A moment off the floor (a stair) should keep walking (got %s)." % walker.get_animation_name())
	walker.set_motion(1.4, true, Vector3(0.0, 0.0, -1.0))
	await get_tree().process_frame
	walker.jumped()
	walker.set_motion(1.4, false, Vector3(0.0, 0.0, -1.0))
	await get_tree().process_frame
	_check(walker.get_animation_name() == "Jump", "Jumping should play Jump at once (got %s)." % walker.get_animation_name())
	var bent: float = _knee_bend(walker)
	await get_tree().create_timer(0.4).timeout
	_check(_knee_bend(walker) > bent + 0.3, "The knees should tuck up during the jump (%.2f -> %.2f rad)." % [bent, _knee_bend(walker)])
	walker.set_motion(0.0, true)
	for i: int in 2:
		await get_tree().process_frame
	_check(walker.get_animation_name() == "Idle", "Landing should go back to Idle (got %s)." % walker.get_animation_name())
	walker.set_holding(true)
	walker.set_motion(0.0, false)
	await get_tree().create_timer(0.25).timeout
	_check(walker.get_animation_name() == "HoldJump", "Falling with a photo should play HoldJump (got %s)." % walker.get_animation_name())
	walker.set_holding(false)
	walker.set_motion(4.5, false, Vector3(1.0, 0.0, 0.0))
	for i: int in 2:
		await get_tree().process_frame
	_check(walker.get_animation_name() == "Jump", "In the air the run should give way to the jump (got %s)." % walker.get_animation_name())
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
		await _check_jump_ceiling(player)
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
	var female_button: Button = chooser.find_child("Choose_female", true, false)
	var male_button: Button = chooser.find_child("Choose_male", true, false)
	_check(male_button.button_pressed and not female_button.button_pressed, "The chooser should show the current character.")
	female_button.pressed.emit()
	_check(chooser.selected_kind == "female" and picked == ["female"], "Clicking a card should choose it.")
	_check(female_button.button_pressed and not male_button.button_pressed, "Only the chosen card should look pressed.")
	var cards: Array[Node] = chooser.find_children("Choose_*", "Button", true, false)
	_check(cards.size() == Avatar.KINDS.size(), "The chooser should show every character once (%d)." % cards.size())
	var women: Node = chooser.get_node("WomenSide")
	var men: Node = chooser.get_node("MenSide")
	_check(women.get_index() < men.get_index(), "Women should be on the left, men on the right.")
	for kind: String in ["female", "amara", "mei", "priya", "freya", "sofie"]:
		_check(women.find_child("Choose_" + kind, true, false) != null, "%s should be on the Women side." % kind)
	for kind: String in ["male", "kwame", "kenji", "omar", "mateo", "lukas"]:
		_check(men.find_child("Choose_" + kind, true, false) != null, "%s should be on the Men side." % kind)
	var name_labels: int = 0
	for card: Node in cards:
		name_labels += card.find_children("*", "Label", true, false).size()
	_check(name_labels == 0, "The cards should show no names (%d labels)." % name_labels)
	for kind: String in Avatar.KINDS:
		_check(Avatar.LABELS.has(kind) and SaveManager.AVATAR_KINDS.has(kind), "%s should have a name and be allowed in the settings." % kind)
	chooser.queue_free()
	# The new characters can be chosen and saved like the first two.
	_check(SaveManager.set_avatar_kind("amara") == "" and SaveManager.get_avatar_kind() == "amara", "A new character should be saved.")
	# The main screen's "Choose Character" opens the chooser and saves at once.
	var main_screen: Control = (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	add_child(main_screen)
	await get_tree().process_frame
	var character_button: Button = main_screen.find_child("CharacterButton", true, false) as Button
	_check(character_button != null and character_button.text == "Choose Character", "The main screen should have Choose Character.")
	if character_button != null:
		character_button.pressed.emit()
		var screen: CharacterScreen = main_screen.call("get_character_screen")
		_check(screen.visible and screen.chooser.selected_kind == "amara", "The character screen should open on the saved character.")
		(screen.chooser.find_child("Choose_kenji", true, false) as Button).pressed.emit()
		_check(SaveManager.get_avatar_kind() == "kenji", "Choosing on the main screen should save at once.")
		(screen.find_child("BackButton", true, false) as Button).pressed.emit()
		_check(not screen.visible, "Done should go back to the menu.")
	main_screen.queue_free()
	await get_tree().process_frame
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
	# The character is chosen on the main menu (and in Settings), not again
	# for every new home (owner's wish, 7 Dec 2026).
	_check(homes.find_child("AvatarChooser", true, false) == null, "Creating a home should not ask for the character again.")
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


## Seen live: in the view from behind, a jump under a ceiling put the camera
## into the upper floor. At the top of a jump (about 1 m up) the camera must
## stay under the ceiling whichever way the player looks.
func _check_jump_ceiling(player: PlayerController) -> void:
	var living: StaticBody3D = null
	for node: Node in get_tree().root.find_children("*", "StaticBody3D", true, false):
		if int(node.get_meta("floor_index", -1)) == 0 and str(node.get_meta("room_id", "")) == "living":
			living = node as StaticBody3D
			break
	_check(living != null, "The living room's floor should be found for the jump check.")
	if living == null:
		return
	var piece: Rect2 = living.get_meta("floor_bounds")
	var centre: Vector2 = piece.get_center()
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var up: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(centre.x, 1.0, centre.y), Vector3(centre.x, 8.0, centre.y), 1, [player.get_rid()]))
	_check(not up.is_empty(), "The living room should have a ceiling over its centre.")
	if up.is_empty():
		return
	var ceiling_y: float = (up["position"] as Vector3).y
	var start: Transform3D = player.global_transform
	var worst: float = -INF
	for lift: float in [0.0, 0.6, 1.05]:
		for pitch: float in [-1.2, -0.6, 0.0, 0.5]:
			player.global_position = Vector3(centre.x, lift + 0.02, centre.y)
			player._look_pitch = pitch
			player.camera.rotation.x = pitch
			player._update_camera()
			worst = maxf(worst, player.camera.global_position.y)
	player.global_transform = start
	player._look_pitch = 0.0
	player.camera.rotation.x = 0.0
	player._update_camera()
	_check(worst < ceiling_y - 0.1, "Jumping in the view from behind should keep the camera under the ceiling (camera %.2f, ceiling %.2f)." % [worst, ceiling_y])
	await get_tree().physics_frame


## Angle between the left thigh and shin, from the posed skeleton.
func _knee_bend(avatar: Avatar) -> float:
	var skeleton: Skeleton3D = avatar.find_children("*", "Skeleton3D", true, false).front() as Skeleton3D
	var upper: int = skeleton.find_bone("UpperLeg.L")
	var lower: int = skeleton.find_bone("LowerLeg.L")
	var foot: int = skeleton.find_bone("Foot.L")
	var hip: Vector3 = skeleton.get_bone_global_pose(upper).origin
	var knee: Vector3 = skeleton.get_bone_global_pose(lower).origin
	var ankle: Vector3 = skeleton.get_bone_global_pose(foot).origin
	return (knee - hip).angle_to(ankle - knee)


func _top_of(avatar: Avatar) -> float:
	var top: float = 0.0
	for node: Node in avatar.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		if not mesh_instance.is_visible_in_tree():
			continue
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
