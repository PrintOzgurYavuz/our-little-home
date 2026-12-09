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
		for needed: String in ["Body", "Skirt", "SkirtPleated", "SkirtLong", "TrousersHem", "Beard_short", "Beard_full", "Glasses",
				"Jacket", "Coat", "Vest", "Scarf", "Stripes", "Festive", "Turtleneck", "Sweatshirt", "Collar", "Tie", "Boots", "Mittens"]:
			_check(names.has(needed), "%s should have %s." % [frame, needed])
		for hat: String in CharacterLook.HATS:
			_check(hat == "none" or names.has("Hat_" + hat), "%s should have the %s hat." % [frame, hat])
		# Every catalogue item's parts are on the model.
		for item: Dictionary in WardrobeCatalogue.items():
			for part: String in (WardrobeCatalogue.parts(item)["meshes"] as Array):
				_check(names.has(part), "%s needs %s for %s." % [frame, part, item["id"]])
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
				colours[CharacterLook.colour_key(body.mesh.surface_get_material(surface))] = material.albedo_color
		_check(colours.get("skin", Color.BLACK).is_equal_approx(Color.html("#6b4530")), "%s skin should be recoloured." % frame)
		_check(colours.get("legs", Color.BLACK).is_equal_approx(Color.html("#4c73b2")), "With trousers the legs should take the trousers colour.")
		_check(colours.get("top", Color.BLACK).is_equal_approx(Color.html("#cc8085")), "The top should be recoloured.")
		look["outfit"] = "skirt"
		CharacterLook.apply(model, look)
		_check((model.find_child("Skirt", true, false) as MeshInstance3D).visible and not (model.find_child("TrousersHem", true, false) as MeshInstance3D).visible, "A skirt should swap the trousers hem for the skirt.")
		for surface: int in body.mesh.get_surface_count():
			if CharacterLook.colour_key(body.mesh.surface_get_material(surface)) == "legs":
				_check((body.get_surface_override_material(surface) as BaseMaterial3D).albedo_color.is_equal_approx(Color.html("#6b4530")), "With a skirt the legs should be skin.")
		# The wardrobe's clothes.
		look = CharacterLook.clean({"frame": frame, "outfit": "dress", "outer": "jacket", "hat": "beanie", "scarf": true,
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
		# The newer garments.
		look = CharacterLook.clean({"frame": frame, "top": "festive", "outfit": "long_skirt", "outer": "coat", "hat": "santa",
			"boots": true, "mittens": true, "glasses": true, "sunglasses": true,
			"colours": {"top": "#b23a3a", "accent": "#2f6b45", "jacket": "#c9a878", "gloves": "#f2efe8", "bottom": "#6e3f7e"}})
		CharacterLook.apply(model, look)
		for part: String in ["Festive", "SkirtLong", "Coat", "Hat_santa", "Boots", "Mittens", "Glasses"]:
			_check((model.find_child(part, true, false) as MeshInstance3D).visible, "%s should show %s." % [frame, part])
		for part: String in ["Skirt", "Jacket", "Vest", "Stripes", "Tie", "Hat_beanie", "TrousersHem"]:
			_check(not (model.find_child(part, true, false) as MeshInstance3D).visible, "%s should hide %s." % [frame, part])
		_check(_surface_colour(model.find_child("Festive", true, false) as MeshInstance3D, "accent").is_equal_approx(Color.html("#2f6b45")), "The Christmas band should take the accent colour.")
		_check(_surface_colour(model.find_child("Coat", true, false) as MeshInstance3D, "jacket").is_equal_approx(Color.html("#c9a878")), "The coat should take the coat colour.")
		_check(_surface_colour(model.find_child("Mittens", true, false) as MeshInstance3D, "gloves").is_equal_approx(Color.html("#f2efe8")), "Mittens should take their colour.")
		_check(_surface_colour(model.find_child("Glasses", true, false) as MeshInstance3D, "lens").is_equal_approx(CharacterLook.SUNGLASS_LENS), "Sunglasses should have dark lenses.")
		model.free()
	var old_look: Dictionary = CharacterLook.clean({"frame": "man", "outfit": "trousers", "colours": {"top": "#ffffff"}})
	_check(old_look["outer"] == "none" and old_look["top"] == "jumper" and old_look["hat"] == "none" and old_look["scarf"] == false and not old_look["boots"] and (old_look["colours"] as Dictionary)["jacket"] == CharacterLook.EXTRA_COLOURS["jacket"], "A look saved before the wardrobe should get no extra clothes and default colours.")
	_check(CharacterLook.clean({"hat": "crown", "jacket": "yes"})["hat"] == "none" and CharacterLook.clean({"jacket": "yes"})["outer"] == "none", "Unknown hats and broken toggles should be refused.")
	_check(CharacterLook.clean({"jacket": true})["outer"] == "jacket" and not CharacterLook.clean({"outer": "jacket"}).has("jacket"), "An older look's jacket should become the jacket over the top.")
	# What cannot be worn together is taken off.
	_check(CharacterLook.clean({"top": "turtleneck", "scarf": true})["scarf"] == false, "No scarf over a turtleneck.")
	_check(CharacterLook.clean({"top": "stripes", "outfit": "dress"})["top"] == "jumper", "A dress has a plain top.")
	_check(CharacterLook.clean({"top": "shirt_tie", "outer": "coat"})["top"] == "shirt", "A tie does not go under a closed coat.")
	_check(CharacterLook.clean({"sunglasses": true})["sunglasses"] == false, "Sunglasses need glasses.")
	_check(CharacterLook.clean({"top": "turtleneck", "neckwear": "choker"})["neckwear"] == "none", "No necklace over a turtleneck.")
	_check(CharacterLook.clean({"scarf": true, "neckwear": "bandana"})["neckwear"] == "none", "A scarf and a bandana take the same place.")
	_check(CharacterLook.clean({"top": "shirt_bow", "outer": "puffer"})["top"] == "shirt", "A bow tie does not go under a puffer.")
	_check(CharacterLook.clean({"top": "shirt_tie", "outfit": "overalls"})["top"] == "shirt", "A tie does not go under the overall bib.")
	_check(CharacterLook.clean({"top": "shirt_tie", "neckwear": "chain"})["top"] == "shirt", "A tie does not go with a chain.")
	_check(CharacterLook.clean({"top": "shirt_tie", "outer": "blazer"})["top"] == "shirt_tie", "A tie goes under an open blazer.")
	_check(CharacterLook.clean({"soles": "rocket", "neckwear": "crown"})["soles"] == "none", "Unknown soles and neckwear are dropped.")

	# The catalogue.
	var catalogue: Array[Dictionary] = WardrobeCatalogue.items()
	_check(catalogue.size() >= 120, "The wardrobe should hold plenty of clothes (%d)." % catalogue.size())
	var ids: Dictionary = {}
	for item: Dictionary in catalogue:
		_check(not ids.has(item["id"]), "Catalogue ids should be unique (%s)." % item["id"])
		ids[item["id"]] = true
		for frame: String in CharacterLook.FRAMES:
			var dressed: Dictionary = WardrobeCatalogue.wear(CharacterLook.preset("female" if frame == "woman" else "male"), item)
			_check(dressed == CharacterLook.clean(dressed) and WardrobeCatalogue.is_worn(dressed, item), "Wearing %s should give a clean look that wears it." % item["id"])
	for category: String in WardrobeCatalogue.CATEGORIES:
		_check(not WardrobeCatalogue.items_in(category).is_empty(), "Category %s should not be empty." % category)
	var dress_look: Dictionary = WardrobeCatalogue.wear(CharacterLook.preset("female"), WardrobeCatalogue.find("dress_dress_red"))
	_check(dress_look["outfit"] == "dress" and (dress_look["colours"] as Dictionary)["top"] == WardrobeCatalogue.COLOURS["red"], "A dress should be worn in its colour.")
	_check(WardrobeCatalogue.takes_off(dress_look, WardrobeCatalogue.find("top_stripes_navy_cream")) == PackedStringArray(["Dress"]), "A top should say it takes the dress off.")
	var striped: Dictionary = WardrobeCatalogue.wear(dress_look, WardrobeCatalogue.find("top_stripes_navy_cream"))
	_check(striped["top"] == "stripes" and striped["outfit"] == "skirt", "Wearing a top over a dress should change the dress for a skirt.")
	var scarfed: Dictionary = WardrobeCatalogue.wear(striped, WardrobeCatalogue.find("scarf_striped_red"))
	_check(WardrobeCatalogue.takes_off(scarfed, WardrobeCatalogue.find("top_turtleneck_black")) == PackedStringArray(["Scarf"]), "A turtleneck should say it takes the scarf off.")
	_check(not WardrobeCatalogue.wear(scarfed, WardrobeCatalogue.find("top_turtleneck_black"))["scarf"], "Wearing a turtleneck should take the scarf off.")
	var tied: Dictionary = WardrobeCatalogue.wear(scarfed, WardrobeCatalogue.find("top_shirt_tie_white_navy"))
	_check(WardrobeCatalogue.takes_off(tied, WardrobeCatalogue.find("outer_coat_camel")) == PackedStringArray(["Tie"]), "A coat should say it hides the tie.")
	_check(WardrobeCatalogue.takes_off(tied, WardrobeCatalogue.find("outer_vest_red")).is_empty(), "An open vest goes with a tie.")
	_check(WardrobeCatalogue.takes_off(tied, WardrobeCatalogue.find("hat_beret_red")).is_empty(), "A hat goes with everything.")
	_check(WardrobeCatalogue.takes_off(tied, WardrobeCatalogue.find("outer_blazer_navy")).is_empty(), "A blazer goes over a tie.")
	_check(WardrobeCatalogue.takes_off(tied, WardrobeCatalogue.find("neck_chain")) == PackedStringArray(["Scarf", "Tie"]), "A chain should say it takes the scarf and the tie off.")
	_check(WardrobeCatalogue.takes_off(tied, WardrobeCatalogue.find("bottom_overalls_denim")) == PackedStringArray(["Tie"]), "Overalls should say they take the tie off.")
	var chained: Dictionary = WardrobeCatalogue.wear(scarfed, WardrobeCatalogue.find("neck_chain"))
	_check(chained["neckwear"] == "chain" and not chained["scarf"], "A necklace takes the scarf's place.")
	_check(WardrobeCatalogue.takes_off(chained, WardrobeCatalogue.find("scarf_plain_grey")) == PackedStringArray(["Chain"]), "A scarf should say it takes the chain off.")
	var platformed: Dictionary = WardrobeCatalogue.wear(chained, WardrobeCatalogue.find("shoes_platforms_black"))
	_check(platformed["boots"] and platformed["soles"] == "platform", "Platform boots are boots on platform soles.")
	var sneakered: Dictionary = WardrobeCatalogue.wear(platformed, WardrobeCatalogue.find("shoes_sneakers_white"))
	_check(not sneakered["boots"] and sneakered["soles"] == "sneaker", "Sneakers take the boots off.")
	# Women's and men's clothes: each frame sees its own and the shared ones.
	_check(WardrobeCatalogue.garments_in("dresses", "man").is_empty(), "A masculine character should see no dresses.")
	_check(not WardrobeCatalogue.garments_in("dresses", "woman").is_empty(), "A feminine character should see the dresses.")
	for entry: Dictionary in WardrobeCatalogue.garments_in("bottoms", "man"):
		_check(str(entry["for"]) != "woman", "No skirt for a masculine character (%s)." % entry["id"])
	_check(WardrobeCatalogue.variants(WardrobeCatalogue.garment("shirt"), "woman").size() == 1, "A feminine character's shirt has no tie variants.")
	for style: Dictionary in WardrobeCatalogue.items_for("styles", "man"):
		_check(WardrobeCatalogue.item_fits(style, "man"), "Styles shown to a man fit a man (%s)." % style["id"])
	_check(WardrobeCatalogue.items_for("styles", "man").size() >= 12 and WardrobeCatalogue.items_for("styles", "woman").size() >= 12, "Both frames should have many styles.")
	var swapped: Dictionary = WardrobeCatalogue.suit_frame(CharacterLook.clean(CharacterLook.preset("female").merged({"frame": "man", "hat": "beret", "neckwear": "choker", "soles": "platform", "boots": true}, true)))
	_check(swapped["outfit"] == "trousers" and swapped["hat"] == "none" and swapped["neckwear"] == "none" and swapped["soles"] == "none" and swapped["hair"] != "long", "Changing to a masculine frame should swap the feminine clothes and hair.")
	for entry: Dictionary in WardrobeCatalogue.garments():
		var first_variant: String = str((entry["variants"] as Array)[0][0])
		var piece: Dictionary = WardrobeCatalogue.garment_item(entry, first_variant, WardrobeCatalogue.default_colours(entry))
		var on: Dictionary = WardrobeCatalogue.wear(CharacterLook.preset("female" if str(entry["for"]) != "man" else "male"), piece)
		_check(WardrobeCatalogue.worn_variant(on, entry) == first_variant, "Garment %s should be worn after wearing it." % entry["id"])
	# Styles: every piece exists and wearing one wears all its pieces.
	var styles: Array[Dictionary] = WardrobeCatalogue.items_in("styles")
	_check(styles.size() >= 15, "There should be many styles (%d)." % styles.size())
	for style: Dictionary in styles:
		for id: Variant in (style["items"] as Array):
			_check(not WardrobeCatalogue.find(str(id)).is_empty(), "Style %s uses a missing item %s." % [style["id"], id])
		var styled: Dictionary = WardrobeCatalogue.wear(CharacterLook.preset("kwame"), style)
		_check(WardrobeCatalogue.is_worn(styled, style), "Wearing the %s style should wear all of it." % style["id"])
		_check(not (WardrobeCatalogue.parts(style)["meshes"] as Array).is_empty() or style["id"] == "set_none", "Style %s should have a picture." % style["id"])
	var after_goth: Dictionary = WardrobeCatalogue.wear(WardrobeCatalogue.wear(CharacterLook.preset("mei"), WardrobeCatalogue.find("set_gothic")), WardrobeCatalogue.find("set_sporty"))
	_check(after_goth["neckwear"] == "none" and after_goth["top"] == "track", "A style takes off the last style's extras.")
	var suit: Dictionary = WardrobeCatalogue.wear(CharacterLook.preset("mei"), WardrobeCatalogue.find("set_suit"))
	_check(suit["outer"] == "blazer" and suit["top"] == "shirt_tie" and suit["outfit"] == "trousers", "The suit is a blazer, a shirt and tie and trousers.")
	var goth: Dictionary = WardrobeCatalogue.wear(CharacterLook.preset("kwame"), WardrobeCatalogue.find("set_gothic"))
	_check(goth["top"] == "corset" and goth["neckwear"] == "choker" and goth["soles"] == "platform" and goth["outfit"] == "long_skirt", "The gothic style is a corset, choker, long skirt and platforms.")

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

	# The wardrobe screen: the catalogue, trying on, conflicts, turning, saving.
	SaveManager.set_avatar_kind("mei")
	var wardrobe: WardrobeScreen = UIManager.open_wardrobe()
	await wardrobe.opened
	_check(wardrobe.is_open and wardrobe.look == CharacterLook.preset("mei"), "The wardrobe should start from the character played now.")
	_check(UIManager.blocks_player_movement() and UIManager.is_wardrobe_open(), "The player should stand still in the wardrobe.")
	_check(is_instance_valid(wardrobe.preview) and wardrobe.camera() != null and wardrobe.camera().current, "The wardrobe should show the character through its own camera.")
	_check(wardrobe.category == "tops" and wardrobe.find_child("Garment_knit_jumper", true, false) != null, "The wardrobe should open on the tops.")
	_check(wardrobe.find_child("Garment_corset_top", true, false) != null, "A feminine character sees the corset top.")
	# One card per design: no card per colour.
	var top_cards: int = 0
	for node: Node in wardrobe.find_child("Grid", true, false).get_children():
		top_cards += 1
	_check(top_cards == WardrobeCatalogue.garments_in("tops", "woman").size(), "The tops should show one card per design (%d)." % top_cards)
	(wardrobe.find_child("Category_hats", true, false) as Button).pressed.emit()
	var santa: Button = wardrobe.find_child("Garment_santa", true, false) as Button
	_check(santa != null and wardrobe.find_child("Garment_knit_jumper", true, false) == null, "A category should list only its items.")
	_check(wardrobe.find_child("Garment_flatcap", true, false) == null, "A feminine character should not see the flat cap.")
	if santa != null:
		santa.pressed.emit()
	_check(wardrobe.look["hat"] == "santa" and wardrobe.preview.look["hat"] == "santa" and santa != null and santa.button_pressed, "Clicking an item should wear it on the character.")
	_check((santa.find_child("State", true, false) as Label).text == "Wearing", "The worn item should say so.")
	# The beanie: colour chosen in the detail panel, shown at once.
	(wardrobe.find_child("Garment_beanie", true, false) as Button).pressed.emit()
	_check(wardrobe.look["hat"] == "beanie", "Clicking the beanie should wear it.")
	var teal: Button = wardrobe.find_child("Details", true, false).find_child("Swatch_teal", true, false) as Button
	_check(teal != null, "The detail panel should offer the colours.")
	if teal != null:
		teal.pressed.emit()
	_check(str((wardrobe.look["colours"] as Dictionary)["hat"]).to_lower() == str(WardrobeCatalogue.COLOURS["teal"]).to_lower() and str((wardrobe.preview.look["colours"] as Dictionary)["hat"]).to_lower() == str(WardrobeCatalogue.COLOURS["teal"]).to_lower(), "A colour swatch should recolour the worn garment at once.")
	var take_off: Button = wardrobe.find_child("TakeOff", true, false) as Button
	_check(take_off != null, "A worn hat can be taken off.")
	if take_off != null:
		take_off.pressed.emit()
	_check(wardrobe.look["hat"] == "none", "Take off should take the hat off.")
	santa = wardrobe.find_child("Garment_santa", true, false) as Button
	santa.pressed.emit()
	# Variants: the knit jumper plain, striped or with a Christmas band.
	(wardrobe.find_child("Category_tops", true, false) as Button).pressed.emit()
	(wardrobe.find_child("Garment_knit_jumper", true, false) as Button).pressed.emit()
	var striped_button: Button = wardrobe.find_child("Variant_stripes", true, false) as Button
	_check(striped_button != null, "The jumper should offer stripes.")
	if striped_button != null:
		striped_button.pressed.emit()
	_check(wardrobe.look["top"] == "stripes", "Choosing stripes should wear the striped jumper.")
	_check(wardrobe.find_child("Colours_accent", true, false) != null, "Stripes have their own colour.")
	(wardrobe.find_child("Category_dresses", true, false) as Button).pressed.emit()
	(wardrobe.find_child("Garment_long_dress", true, false) as Button).pressed.emit()
	(wardrobe.find_child("Category_tops", true, false) as Button).pressed.emit()
	var top_state: Label = wardrobe.find_child("Garment_turtleneck", true, false).find_child("State", true, false) as Label
	_check(top_state.text == "Takes off: Long dress", "A top should warn that it takes the dress off (%s)." % top_state.text)
	# Subcategories narrow the list.
	var shirts_chip: Button = wardrobe.find_child("Sub_Shirts", true, false) as Button
	_check(shirts_chip != null, "Tops should have subcategories.")
	if shirts_chip != null:
		shirts_chip.pressed.emit()
		_check(wardrobe.find_child("Garment_shirt", true, false) != null and wardrobe.find_child("Garment_hoodie", true, false) == null, "A subcategory should show only its garments.")
	# Saved outfits: save, rename, duplicate, wear, remove.
	var outfits_before: Array[Dictionary] = SaveManager.get_outfits()
	_check(wardrobe.save_outfit("Date night") == "", "Saving an outfit should work.")
	var saved_outfits: Array[Dictionary] = SaveManager.get_outfits()
	_check(saved_outfits.size() == outfits_before.size() + 1 and str(saved_outfits[-1]["name"]) == "Date night", "The outfit should be stored.")
	var last: int = saved_outfits.size() - 1
	_check(wardrobe.rename_outfit(last, "Dinner") == "" and str(SaveManager.get_outfits()[last]["name"]) == "Dinner", "Renaming should work.")
	_check(wardrobe.duplicate_outfit(last) == "" and SaveManager.get_outfits().size() == saved_outfits.size() + 1, "Duplicating should add a copy.")
	var hat_before: String = str(wardrobe.look["hat"])
	wardrobe.look["hat"] = "none"
	wardrobe.apply_outfit(last)
	_check(str(wardrobe.look["hat"]) == hat_before and str(wardrobe.look["hair"]) == "bob", "Wearing a saved outfit brings its clothes back, keeping the hair.")
	_check(wardrobe.remove_outfit(last + 1) == "" and wardrobe.remove_outfit(last) == "" and SaveManager.get_outfits().size() == outfits_before.size(), "Removing should delete the outfits again.")
	# The view: front, back, zoom.
	wardrobe.zoom_by(-0.5)
	_check(wardrobe._zoom < 1.0, "Zooming in should come closer.")
	wardrobe.reset_view()
	_check(is_equal_approx(wardrobe._zoom, 1.0), "Reset should bring the view back.")
	await get_tree().create_timer(0.4).timeout
	var turned_from: float = wardrobe.preview.rotation.y
	wardrobe.turn(0.6)
	_check(is_equal_approx(wardrobe.preview.rotation.y, turned_from + 0.6), "The character should turn on the spot.")
	var closed_with: Array = []
	wardrobe.closed.connect(func(saved: bool) -> void: closed_with.append(saved), CONNECT_ONE_SHOT)
	_check(wardrobe.save() == "", "Wearing should save.")
	await wardrobe.closed
	_check(closed_with == [true] and not UIManager.is_wardrobe_open() and not is_instance_valid(wardrobe.preview), "Wearing should close the wardrobe and clear the stage.")
	var worn: Dictionary = SaveManager.get_custom_look()
	_check(SaveManager.get_avatar_kind() == Avatar.CUSTOM_KIND and worn["hat"] == "santa" and worn["outfit"] == "long_dress" and worn["hair"] == "bob", "The new clothes should be worn, keeping Mei's hair.")
	UIManager.open_wardrobe()
	await wardrobe.opened
	_check(wardrobe.look["hat"] == "santa", "The wardrobe should then start from the worn clothes.")
	wardrobe.undo()
	wardrobe.close(false)
	await wardrobe.closed
	_check(SaveManager.get_custom_look() == worn, "Closing without wearing should not save.")
	var full: CharacterCreator = CharacterCreator.new()
	add_child(full)
	await get_tree().process_frame
	full.open_creator()
	var full_tabs: TabContainer = full.find_child("Tabs", true, false) as TabContainer
	_check(not full_tabs.is_tab_hidden(0) and full_tabs.current_tab == 0, "The full creator should show every tab.")
	_check(full_tabs.get_tab_count() == 4 and full.find_child("Choice_outer_coat", true, false) == null and full.find_child("Choice_top_jumper", true, false) == null, "The creator should leave clothes to the wardrobes.")
	_check(full.find_child("Choice_hair_afro", true, false) != null and full.find_child("Choice_frame_man", true, false) != null, "The creator should keep body, face and hair.")
	var dressed: Dictionary = {}
	for attempt: int in range(12):
		(full.find_child("RandomButton", true, false) as Button).pressed.emit()
		dressed[str(full.look["top"]) + "/" + str(full.look["outfit"]) + "/" + str(full.look["outer"]) + "/" + str((full.look["colours"] as Dictionary)["top"])] = true
	_check(dressed.size() > 3 and full.preview.look == full.look, "Surprise me should still pick the clothes at random.")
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
		if CharacterLook.colour_key(mesh_instance.mesh.surface_get_material(surface)) == material_name:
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
