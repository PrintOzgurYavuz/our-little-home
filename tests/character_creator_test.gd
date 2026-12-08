extends Node
## Checks the character creator: looks are cleaned (unknown or broken values
## never get through), presets and random looks are valid, both base models
## load with every part, apply() shows the right meshes, colours and shape
## keys, the "custom" avatar follows the saved look, a partner's look stays
## their own, the creator screen saves and cancels, and the chooser offers
## "Yours". The settings file is restored afterwards.

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting character creator tests.")
	var settings_before: Dictionary = _snapshot_file(SaveManager.SETTINGS_FILE)
	var settings_backup_before: Dictionary = _snapshot_file(SaveManager.SETTINGS_FILE + ".bak")

	# Cleaning.
	var broken: Dictionary = CharacterLook.clean({
		"frame": "dragon", "hair": 5, "beard": "huge", "outfit": "cape", "glasses": "yes",
		"colours": {"skin": "red", "hair": "#12345", "eyes": "#ABCDEF", "top": "#zzzzzz"},
		"shapes": {"jaw": 7.0, "smile": NAN, "nose_size": -3, "unknown": 1.0},
		"height": INF, "extra": "dropped",
	})
	_check(broken["frame"] == "woman" and broken["hair"] == "long" and broken["beard"] == "none" and broken["outfit"] == "skirt", "Unknown choices should fall back to the defaults.")
	_check(broken["glasses"] == false and not broken.has("extra"), "Broken glasses and unknown keys should be dropped.")
	_check((broken["colours"] as Dictionary)["eyes"] == "#abcdef", "A valid colour should be kept (lower case).")
	_check((broken["colours"] as Dictionary)["skin"] == CharacterLook.PRESETS["female"]["colours"]["skin"], "A broken colour should fall back.")
	var shapes: Dictionary = broken["shapes"]
	_check(shapes["jaw"] == 1.0 and shapes["smile"] == 0.0 and shapes["nose_size"] == -1.0 and not shapes.has("unknown"), "Sliders should be clamped and non-numbers dropped.")
	_check(broken["height"] == 0.0, "An infinite height should be refused.")
	_check(CharacterLook.clean("text")["frame"] == "woman", "A non-dictionary should give the default look.")
	for id: String in CharacterLook.PRESETS:
		var preset: Dictionary = CharacterLook.preset(id)
		_check(preset == CharacterLook.clean(preset), "Preset %s should already be clean." % id)
		_check(Avatar.LABELS.has(id), "Preset %s should be one of the ready-made characters." % id)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var frames_seen: Dictionary = {}
	for i: int in 40:
		var random: Dictionary = CharacterLook.random_look(rng)
		_check(random == CharacterLook.clean(random), "A random look should be clean.")
		frames_seen[random["frame"]] = true
	_check(frames_seen.size() == 2, "Random looks should use both frames.")

	# Both base models with every part.
	for frame: String in CharacterLook.FRAMES:
		var scene: PackedScene = load(CharacterLook.scene_path(frame)) as PackedScene
		_check(scene != null, "creator_%s.glb should load." % frame)
		if scene == null:
			continue
		var model: Node3D = scene.instantiate() as Node3D
		var names: Array[String] = []
		for node: Node in model.find_children("*", "MeshInstance3D", true, false):
			names.append(String(node.name))
		for style: String in CharacterLook.HAIR_STYLES:
			_check(style == "none" or names.has("Hair_" + style), "%s should have hair %s." % [frame, style])
		for needed: String in ["Body", "Skirt", "TrousersHem", "Beard_short", "Beard_full", "Glasses", "Jacket", "Hat_beanie", "Hat_cap", "Scarf"]:
			_check(names.has(needed), "%s should have %s." % [frame, needed])
		var body: MeshInstance3D = model.find_child("Body", true, false) as MeshInstance3D
		for key: String in CharacterLook.SLIDERS:
			_check(body.find_blend_shape_by_name(key + "_up") >= 0 and body.find_blend_shape_by_name(key + "_down") >= 0, "%s body should have the %s shape keys." % [frame, key])
		_check(model.find_children("*", "AnimationPlayer", true, false).is_empty(), "creator_%s.glb should carry no animations of its own." % frame)
		var player: AnimationPlayer = HumanAnimations.attach(model, frame)
		for animation: String in ["Idle", "Walk", "Run", "Jump", "HoldIdle", "Sit", "SitGround", "Lie", "Pet"]:
			_check(player.has_animation(animation), "%s should have the %s animation." % [frame, animation])
		var look: Dictionary = CharacterLook.clean({
			"frame": frame, "hair": "none", "beard": "full", "outfit": "trousers", "glasses": true,
			"colours": {"skin": "#6b4530", "bottom": "#4c73b2", "top": "#cc8085"},
			"shapes": {"jaw": 0.6, "smile": -0.4}, "height": 1.0,
		})
		CharacterLook.apply(model, look)
		var shown: Array[String] = []
		for node: Node in model.find_children("*", "MeshInstance3D", true, false):
			if (node as MeshInstance3D).visible:
				shown.append(String(node.name))
		shown.sort()
		_check(shown == ["Beard_full", "Body", "Glasses", "TrousersHem"], "%s should show only the chosen parts (%s)." % [frame, shown])
		_check(is_equal_approx(model.scale.y, 1.0 + CharacterLook.HEIGHT_RANGE), "The height slider should scale the model.")
		_check(is_equal_approx(body.get_blend_shape_value(body.find_blend_shape_by_name("jaw_up")), 0.6) and is_equal_approx(body.get_blend_shape_value(body.find_blend_shape_by_name("smile_down")), 0.4), "Sliders should drive the up and down shape keys.")
		_check(is_equal_approx(body.get_blend_shape_value(body.find_blend_shape_by_name("jaw_down")), 0.0), "The other side of a slider should stay at zero.")
		var colours: Dictionary = {}
		for surface: int in body.mesh.get_surface_count():
			var material: BaseMaterial3D = body.get_surface_override_material(surface) as BaseMaterial3D
			if material != null:
				colours[body.mesh.surface_get_material(surface).resource_name] = material.albedo_color
		_check(colours.get("skin", Color.BLACK).is_equal_approx(Color.html("#6b4530")), "%s skin should be recoloured." % frame)
		_check(colours.get("legs", Color.BLACK).is_equal_approx(Color.html("#4c73b2")), "With trousers the legs should take the trousers colour.")
		_check(body.mesh.surface_get_material(0).resource_name == "top" and colours.get("top", Color.BLACK).is_equal_approx(Color.html("#cc8085")), "The top should be recoloured.")
		look["outfit"] = "skirt"
		CharacterLook.apply(model, look)
		_check((model.find_child("Skirt", true, false) as MeshInstance3D).visible and not (model.find_child("TrousersHem", true, false) as MeshInstance3D).visible, "A skirt should swap the trousers hem for the skirt.")
		for surface: int in body.mesh.get_surface_count():
			if body.mesh.surface_get_material(surface).resource_name == "legs":
				_check((body.get_surface_override_material(surface) as BaseMaterial3D).albedo_color.is_equal_approx(Color.html("#6b4530")), "With a skirt the legs should be skin.")
		# The wardrobe's clothes.
		look = CharacterLook.clean({"frame": frame, "outfit": "dress", "jacket": true, "hat": "beanie", "scarf": true,
			"colours": {"top": "#338f8f", "bottom": "#2b2b30", "skin": "#f5c7a8", "jacket": "#405473", "hat": "#c76b4c", "scarf": "#edb240"}})
		CharacterLook.apply(model, look)
		for part: String in ["Skirt", "Jacket", "Hat_beanie", "Scarf"]:
			_check((model.find_child(part, true, false) as MeshInstance3D).visible, "%s should show %s." % [frame, part])
		_check(not (model.find_child("Hat_cap", true, false) as MeshInstance3D).visible and not (model.find_child("TrousersHem", true, false) as MeshInstance3D).visible, "Only the chosen hat and outfit should show.")
		var skirt: MeshInstance3D = model.find_child("Skirt", true, false) as MeshInstance3D
		_check(_surface_colour(skirt, "bottom").is_equal_approx(Color.html("#338f8f")), "A dress should be the top's colour.")
		_check(_surface_colour(model.find_child("Jacket", true, false) as MeshInstance3D, "jacket").is_equal_approx(Color.html("#405473")), "The jacket should take its colour.")
		_check(_surface_colour(model.find_child("Hat_beanie", true, false) as MeshInstance3D, "hat").is_equal_approx(Color.html("#c76b4c")), "The hat should take its colour.")
		_check(_surface_colour(model.find_child("Scarf", true, false) as MeshInstance3D, "scarf").is_equal_approx(Color.html("#edb240")), "The scarf should take its colour.")
		look["outfit"] = "shorts"
		CharacterLook.apply(model, look)
		_check(_surface_colour(body, "legs").is_equal_approx(Color.html("#2b2b30")) and _surface_colour(body, "shins").is_equal_approx(Color.html("#f5c7a8")), "Shorts should cover the thighs and leave the shins bare.")
		_check((model.find_child("TrousersHem", true, false) as MeshInstance3D).visible, "Shorts should show the belt.")
		model.free()
	var old_look: Dictionary = CharacterLook.clean({"frame": "man", "outfit": "trousers", "colours": {"top": "#ffffff"}})
	_check(old_look["jacket"] == false and old_look["hat"] == "none" and old_look["scarf"] == false and (old_look["colours"] as Dictionary)["jacket"] == CharacterLook.EXTRA_COLOURS["jacket"], "A look saved before the wardrobe should get no extra clothes and default colours.")
	_check(CharacterLook.clean({"hat": "crown", "jacket": "yes"})["hat"] == "none" and CharacterLook.clean({"jacket": "yes"})["jacket"] == false, "Unknown hats and broken toggles should be refused.")

	# The saved look and the custom avatar.
	_check(SaveManager.set_custom_look(CharacterLook.preset("omar")) == "", "Saving a look should work.")
	_check(SaveManager.get_avatar_kind() == Avatar.CUSTOM_KIND and SaveManager.has_custom_look(), "Saving a look should play as it.")
	_check(SaveManager.get_custom_look() == CharacterLook.preset("omar"), "The saved look should read back the same.")
	_check(SaveManager.save_user_settings({"custom_look": "oops"}).has("error"), "A broken look should be refused.")
	SaveManager._load_user_settings()
	_check(SaveManager.get_custom_look()["beard"] == "full", "The look should survive a reload.")
	var own: Avatar = Avatar.new(Avatar.CUSTOM_KIND)
	add_child(own)
	await get_tree().process_frame
	_check(own.look["beard"] == "full" and _visible(own, "Beard_full") and not _visible(own, "Hair_long"), "The player's custom avatar should use the saved look.")
	var next_look: Dictionary = CharacterLook.preset("freya")
	SaveManager.set_custom_look(next_look)
	own.set_kind(Avatar.CUSTOM_KIND)
	await get_tree().process_frame
	_check(own.look["frame"] == "woman" and _visible(own, "Hair_long") and _visible(own, "Skirt"), "Saving a new look should rebuild the player's custom avatar.")
	var partner: Avatar = Avatar.new(Avatar.CUSTOM_KIND, CharacterLook.preset("kwame"))
	add_child(partner)
	await get_tree().process_frame
	_check(not partner.use_saved_look and _visible(partner, "Hair_coily") and _visible(partner, "Beard_short"), "A partner's avatar should use the look they sent.")
	partner.set_kind(Avatar.CUSTOM_KIND)
	_check(partner.look["hair"] == "coily", "A partner's avatar should never take the local saved look.")
	var tinted: Dictionary = partner.look.duplicate(true)
	tinted["glasses"] = true
	var model_before: Node = partner.find_child("Model", true, false)
	partner.set_look(tinted)
	_check(partner.find_child("Model", true, false) == model_before and _visible(partner, "Glasses"), "A look change on the same frame should apply without rebuilding.")
	partner.set_look(CharacterLook.preset("mei"))
	await get_tree().process_frame
	_check(_visible(partner, "Hair_bob"), "A new frame should rebuild the partner's avatar.")
	var state: Dictionary = partner.get_network_state()
	_check(state["kind"] == Avatar.CUSTOM_KIND, "The network state should say custom.")
	own.queue_free()
	partner.queue_free()

	# The creator screen.
	var creator: CharacterCreator = CharacterCreator.new()
	add_child(creator)
	await get_tree().process_frame
	creator.open_creator(CharacterLook.preset("lukas"))
	await get_tree().process_frame
	_check(creator.visible and creator.preview.look["hair"] == "side", "Opening should show the given look.")
	(creator.find_child("Choice_hair_afro", true, false) as Button).pressed.emit()
	_check(creator.look["hair"] == "afro" and creator.preview.look["hair"] == "afro", "A hair button should change the look and the preview.")
	_check((creator.find_child("Choice_hair_afro", true, false) as Button).button_pressed and not (creator.find_child("Choice_hair_side", true, false) as Button).button_pressed, "Only the chosen hair button should be pressed.")
	creator.set_value("shapes/jaw", 0.5)
	_check(is_equal_approx((creator.find_child("Slider_Jaw", true, false) as HSlider).value, 0.5), "The jaw slider should follow the look.")
	(creator.find_child("Preset_amara", true, false) as Button).pressed.emit()
	_check(creator.look == CharacterLook.preset("amara"), "A preset button should load that character.")
	(creator.find_child("Choice_frame_man", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	_check(creator.preview.look["frame"] == "man", "The frame button should switch the body.")
	creator.reset_look()
	_check(creator.look == CharacterLook.preset("lukas"), "Undo should go back to the look it opened with.")
	creator.randomize_look()
	var random_look: Dictionary = creator.look.duplicate(true)
	var saved_signal: Array = []
	creator.closed.connect(func(saved: bool) -> void: saved_signal.append(saved))
	_check(creator.save() == "" and not creator.visible, "Saving should close the creator.")
	_check(saved_signal == [true] and SaveManager.get_custom_look() == random_look and SaveManager.get_avatar_kind() == Avatar.CUSTOM_KIND, "Saving should store the look and play as it.")
	creator.open_creator()
	_check(creator.look == random_look, "Opening without a look should start from the saved one.")
	creator.set_value("hair", "none")
	creator.close_creator(false)
	_check(saved_signal == [true, false] and SaveManager.get_custom_look() == random_look, "Cancel should not save.")
	creator.queue_free()

	# The wardrobe: clothes only, starting from the character played now.
	SaveManager.set_avatar_kind("mei")
	var wardrobe: CharacterCreator = UIManager.open_wardrobe()
	await get_tree().process_frame
	_check(wardrobe.is_open and wardrobe.wardrobe_mode and wardrobe.look == CharacterLook.preset("mei"), "The wardrobe should start from the character played now.")
	var wardrobe_tabs: TabContainer = wardrobe.find_child("Tabs", true, false) as TabContainer
	_check(wardrobe_tabs.get_tab_title(wardrobe_tabs.current_tab) == "Clothes" and wardrobe_tabs.is_tab_hidden(0) and wardrobe_tabs.is_tab_hidden(1) and wardrobe_tabs.is_tab_hidden(2), "The wardrobe should show only the clothes.")
	_check(UIManager.blocks_player_movement(), "The player should stand still in the wardrobe.")
	(wardrobe.find_child("Toggle_jacket", true, false) as CheckButton).button_pressed = true
	(wardrobe.find_child("Choice_hat_cap", true, false) as Button).pressed.emit()
	_check(wardrobe.look["jacket"] and wardrobe.look["hat"] == "cap" and wardrobe.preview.look["hat"] == "cap", "Wardrobe choices should change the look and the preview.")
	_check(wardrobe.save() == "" and not UIManager.is_wardrobe_open(), "Wearing should close the wardrobe.")
	var worn: Dictionary = SaveManager.get_custom_look()
	_check(SaveManager.get_avatar_kind() == Avatar.CUSTOM_KIND and worn["jacket"] and worn["hat"] == "cap" and worn["hair"] == "bob", "The new clothes should be worn, keeping Mei's hair.")
	UIManager.open_wardrobe()
	_check(UIManager.open_wardrobe().look["hat"] == "cap", "The wardrobe should then start from the worn clothes.")
	wardrobe.close_creator(false)
	var full: CharacterCreator = CharacterCreator.new()
	add_child(full)
	await get_tree().process_frame
	full.open_creator()
	var full_tabs: TabContainer = full.find_child("Tabs", true, false) as TabContainer
	_check(not full.wardrobe_mode and not full_tabs.is_tab_hidden(0) and full_tabs.current_tab == 0, "The full creator should show every tab.")
	full.close_creator(false)
	full.queue_free()

	# The chooser.
	var chooser: AvatarChooser = AvatarChooser.new(Avatar.CUSTOM_KIND)
	add_child(chooser)
	await get_tree().process_frame
	_check(chooser.find_child("Choose_custom", true, false) != null and (chooser.find_child("CreateButton", true, false) as Button).text == "Edit", "The chooser should offer your own character with an Edit button.")
	var asked: Array = []
	chooser.create_requested.connect(func() -> void: asked.append(true))
	(chooser.find_child("CreateButton", true, false) as Button).pressed.emit()
	_check(asked.size() == 1, "Edit should ask for the creator.")
	chooser.queue_free()
	var screen: CharacterScreen = CharacterScreen.new()
	add_child(screen)
	await get_tree().process_frame
	screen.open_screen()
	(screen.chooser.find_child("CreateButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	_check(screen.creator != null and screen.creator.is_open, "The character screen should open the creator.")
	screen.creator.close_creator(false)
	screen.queue_free()
	await get_tree().process_frame

	# The partner gets the look in the presence data, cleaned on arrival.
	var meta: Dictionary = LiveHome._meta()
	_check(meta["kind"] == Avatar.CUSTOM_KIND and meta.get("look") == SaveManager.get_custom_look(), "The presence data should carry the saved look.")
	SaveManager.set_avatar_kind("mei")
	_check(not LiveHome._meta().has("look"), "A ready-made character should send no look.")

	_restore_file(SaveManager.SETTINGS_FILE, settings_before)
	_restore_file(SaveManager.SETTINGS_FILE + ".bak", settings_backup_before)
	SaveManager._load_user_settings()

	if _failures.is_empty():
		print("Character creator tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Character creator tests failed: %d" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _surface_colour(mesh_instance: MeshInstance3D, material_name: String) -> Color:
	for surface: int in mesh_instance.mesh.get_surface_count():
		if mesh_instance.mesh.surface_get_material(surface).resource_name == material_name:
			var material: BaseMaterial3D = mesh_instance.get_surface_override_material(surface) as BaseMaterial3D
			return material.albedo_color if material != null else Color.BLACK
	return Color.BLACK


func _visible(avatar: Avatar, mesh_name: String) -> bool:
	var node: Node = avatar.find_child(mesh_name, true, false)
	return node is MeshInstance3D and (node as MeshInstance3D).visible


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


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
