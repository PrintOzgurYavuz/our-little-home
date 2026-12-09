extends Node
## Neighbours and the family dog: neighbours stand on sidewalks or at their
## doors within two blocks, walk their loops, stop and greet the player; the
## dog waits by its kennel, follows the player along their footsteps, sits,
## wags when petted, barks at a neighbour passing by and catches up when
## the player is far away. Crickets live in the garden shrubs.

const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")

var _failures: int = 0


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)


func _run() -> void:
	for breed: String in SaveManager.DOG_BREEDS:
		var dog_scene: PackedScene = load(FamilyDog.scene_path(breed)) as PackedScene
		_check(dog_scene != null, "The %s model should load." % breed)
		_check(FamilyDog.STRIDE.has(breed) and FamilyDog.BREED_LABELS.has(breed), "The %s needs a stride and a label." % breed)
		if dog_scene != null:
			var model: Node = dog_scene.instantiate()
			var players: Array[Node] = model.find_children("*", "AnimationPlayer", true, false)
			_check(not players.is_empty(), "The %s should have animations." % breed)
			if not players.is_empty():
				for animation_name: String in ["Idle", "Wag", "Walk", "Run", "Bark", "Sit", "Lie", "Petted"]:
					_check((players.front() as AnimationPlayer).has_animation(animation_name), "The %s needs a %s animation." % [breed, animation_name])
			model.free()
	for path: String in SoundLibrary.DOG_BARKS + [SoundLibrary.CRICKETS]:
		var stream: AudioStream = load(path) as AudioStream
		_check(stream != null and stream.get_length() > 0.0, "Sound %s should load." % path)
	var crickets_loop: AudioStream = SoundLibrary.loop(SoundLibrary.CRICKETS)
	_check(crickets_loop is AudioStreamMP3 and (crickets_loop as AudioStreamMP3).loop, "Crickets should loop.")

	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(game)
	for i: int in 3:
		await get_tree().physics_frame
	var player: CharacterBody3D = game.get_node("Player") as CharacterBody3D

	# --- Neighbours ---------------------------------------------------------
	var people: Array[Node] = get_tree().get_nodes_in_group("neighbours")
	_check(people.size() >= 8, "There should be at least eight neighbours, got %d." % people.size())
	var exterior: Node = get_tree().get_first_node_in_group("villa_neighbourhood")
	var area: Rect2 = exterior.get("plot_area") if exterior != null else Rect2()
	var limits: Rect2 = NEIGHBOURHOOD.walk_limits(area)
	var walkers: Array[Neighbour] = []
	var standing: Array[Neighbour] = []
	for node: Node in people:
		var person: Neighbour = node as Neighbour
		_check(limits.has_point(Vector2(person.global_position.x, person.global_position.z)), "%s should be within two blocks." % person.name)
		_check(person.avatar != null and person.avatar.get_animation_name() != "", "%s should have an animated body." % person.name)
		if person.is_walker():
			walkers.append(person)
			for point: Vector3 in person.route:
				_check(limits.has_point(Vector2(point.x, point.z)), "%s's walk should stay within two blocks." % person.name)
				_check(not area.has_point(Vector2(point.x, point.z)), "%s should not walk through the garden." % person.name)
		else:
			standing.append(person)
	_check(walkers.size() >= 5 and standing.size() >= 3, "Neighbours should walk and stand at home (%d, %d)." % [walkers.size(), standing.size()])
	# Chores at home and in the park, dogs on walks, nobody in our garden.
	var chores: Dictionary = {}
	var props: int = 0
	for node: Node in people:
		var person: Neighbour = node as Neighbour
		if person.chore != "":
			chores[person.chore] = true
		if person.prop != null:
			props += 1
	for chore: String in Neighbour.CHORES:
		_check(chores.has(chore), "Some neighbour should be doing '%s'." % chore)
	_check(props >= 5, "Chores come with something in the hands (%d)." % props)
	var park_loop: Rect2 = exterior.get("park_loop") if exterior != null else Rect2()
	var park_walkers: int = 0
	for walker_person: Neighbour in walkers:
		if park_loop.grow(2.0).has_point(Vector2(walker_person.route[0].x, walker_person.route[0].z)):
			park_walkers += 1
	_check(park_walkers >= 3, "People should walk round the park's pond (%d)." % park_walkers)
	await get_tree().process_frame
	var dogs: Array[Node] = get_tree().get_nodes_in_group("neighbour_dogs")
	_check(dogs.size() >= 4, "Some neighbours should walk a dog (%d)." % dogs.size())
	await get_tree().create_timer(3.0).timeout
	for node: Node in people + dogs:
		var thing: Node3D = node as Node3D
		_check(not area.has_point(Vector2(thing.global_position.x, thing.global_position.z)), "%s should stay out of our garden." % thing.name)
	var mower: Neighbour = null
	for node: Node in people:
		if (node as Neighbour).chore == "mow":
			mower = node as Neighbour
	if mower != null:
		var mow_from: Vector3 = mower.global_position
		await get_tree().create_timer(1.0).timeout
		_check(mower.global_position.distance_to(mow_from) > 0.3 and mower.avatar.get_animation_name() == "Push", "The mower should push it across the lawn (%s)." % mower.avatar.get_animation_name())

	# A walker moves along its route when nobody is near.
	player.global_position = Vector3(3.9, 0.1, 3.75)
	var walker: Neighbour = walkers[0]
	var before: Vector3 = walker.global_position
	await get_tree().create_timer(0.6).timeout
	_check(walker.global_position.distance_to(before) > 0.3, "A walker should walk.")
	_check(walker.avatar.get_animation_name() == "Walk", "A walker should play the walk animation, got %s." % walker.avatar.get_animation_name())
	# Standing in its way stops it; greeting it makes it talk.
	var ahead: Vector3 = walker.global_position + (walker.route[walker._target_index] - walker.global_position).normalized() * 1.5
	player.global_position = ahead + Vector3(0.0, 0.05, 0.0)
	await get_tree().physics_frame
	await get_tree().process_frame
	var stopped_at: Vector3 = walker.global_position
	await get_tree().create_timer(0.4).timeout
	_check(walker.is_stopped and walker.global_position.distance_to(stopped_at) < 0.05, "A walker should stop beside the player.")
	walker.body.interact(player)
	_check(walker.is_talking and walker.speech.visible and walker.speech.text != "", "Greeting a neighbour should make them say something.")
	_check(walker.body.collision_layer & 1 != 0, "Neighbours should be solid and seen by the interaction ray.")

	# --- The dog -------------------------------------------------------------
	var dog: FamilyDog = get_tree().get_first_node_in_group("family_dog") as FamilyDog
	_check(dog != null, "The garden should have the family dog.")
	if dog != null:
		_check(not dog.is_following(), "The dog never follows the player.")
		# (Other checks took time: the dog may be out already; back to its kennel.)
		dog.global_position = dog.home_position
		dog.state = FamilyDog.State.WAITING
		dog._state_left = 30.0
		dog.speed = 0.0
		await get_tree().process_frame
		await get_tree().process_frame
		_check(Vector2(dog.global_position.x - dog.home_position.x, dog.global_position.z - dog.home_position.z).length() < 0.01 and absf(dog.global_position.y - dog.home_position.y) < 0.05, "The dog starts by the kennel (standing on the ground there).")
		_check(dog.current_animation == "Sit", "The resting dog sits, got %s." % dog.current_animation)
		var controller: Node = game.find_child("InteractionController", true, false)
		_check(int(controller.get("INTERACTION_COLLISION_MASK")) & FamilyDog.PET_LAYER != 0, "The interaction ray should see the dog.")
		_check(int(player.collision_mask) & FamilyDog.PET_LAYER == 0, "The player should walk through the dog.")
		# It roams by itself: after its rest it goes somewhere of its own.
		var home: Vector3 = dog.home_position
		player.global_position = home + Vector3(40.0, 0.05, 0.0)
		dog._state_left = 0.0
		var moved: bool = false
		var paces: Array[float] = []
		for tick: int in 40:
			await get_tree().create_timer(0.1).timeout
			if dog.is_roaming():
				paces.append(dog.speed)
			if Vector2(dog.global_position.x - home.x, dog.global_position.z - home.z).length() > 1.0:
				moved = true
			if dog.state == FamilyDog.State.RESTING and moved:
				break
			if dog.state == FamilyDog.State.RESTING and not moved:
				dog._state_left = 0.0
		_check(moved, "The dog should wander off by itself.")
		_check(Vector2(dog.global_position.x - home.x, dog.global_position.z - home.z).length() <= FamilyDog.ROAM_RADIUS + 0.5, "The dog stays around its home.")
		# Paces match the legs: a dash is faster than the player's walk.
		dog.speed = FamilyDog.RUN_PACE
		dog.state = FamilyDog.State.DASHING
		dog._animate(0.0)
		_check(dog.current_animation == "Run" and FamilyDog.RUN_PACE > 4.5, "A dash runs faster than the player walks.")
		dog.speed = FamilyDog.WALK_PACE
		dog._animate(0.0)
		_check(dog.current_animation == "Walk", "A trot plays the walk, got %s." % dog.current_animation)
		dog.speed = 0.0
		dog._rest(30.0)
		player.global_position = dog.global_position + Vector3(1.5, 0.05, 0.0)
		await get_tree().create_timer(0.6).timeout
		dog.pet()
		await get_tree().process_frame
		await get_tree().process_frame
		_check(dog.current_animation == "Wag" or dog.current_animation == "Bark", "Petting makes the dog wag (or bark), got %s." % dog.current_animation)
		# The player pets it (E): the character crouches and strokes, the
		# view goes down, the dog comes to the hand and leans into it.
		_check(not dog._pet_body.interaction_prompt.contains("N "), "The dog's prompt should only offer petting, got %s." % dog._pet_body.interaction_prompt)
		var pc: PlayerController = player as PlayerController
		var eye_before: float = pc.camera.position.y
		dog._pet_body.interact(player)
		await get_tree().process_frame
		_check(pc.is_petting() and pc.avatar.action == "Pet", "Petting should crouch the player's character.")
		await get_tree().create_timer(1.4).timeout
		_check(pc.avatar.get_animation_name() == "Pet", "The character should play Pet, got %s." % pc.avatar.get_animation_name())
		_check(pc.camera.position.y < eye_before - 0.4, "The view should go down while petting (%.2f -> %.2f)." % [eye_before, pc.camera.position.y])
		var pet_gap: float = Vector2(dog.global_position.x - player.global_position.x, dog.global_position.z - player.global_position.z).length()
		_check(dog.current_animation == "Petted" and pet_gap < FamilyDog.PET_DISTANCE + 0.15, "The dog should come to the hand and play Petted (%s, %.2f)." % [dog.current_animation, pet_gap])
		_check(pc.avatar.get_network_state()["action"] == "Pet", "The partner should see the petting too.")
		# In first person the player sees their own hand on the dog's head.
		var hand: FirstPersonHand = pc._hand
		_check(not pc.third_person and hand != null and hand.visible, "First person should show the petting hand.")
		if hand != null:
			var palm: Node3D = hand.find_child("Palm", true, false) as Node3D
			_check(palm != null and palm.global_position.distance_to(dog.head_position()) < 0.15, "The hand should rest on the dog's head.")
		await get_tree().create_timer(FamilyDog.PET_SECONDS).timeout
		_check(not pc.is_petting() and pc.avatar.action == "" and dog.current_animation != "Petted", "Petting should end by itself.")
		_check(pc._hand == null, "The hand goes away when petting ends.")
		await get_tree().create_timer(0.6).timeout
		_check(absf(pc.camera.position.y - eye_before) < 0.02, "The view should come back up.")
		# Walking away ends it at once.
		dog._pet_body.interact(player)
		await get_tree().process_frame
		Input.action_press("move_forward")
		await get_tree().physics_frame
		await get_tree().physics_frame
		Input.action_release("move_forward")
		await get_tree().process_frame
		_check(pc.avatar.action == "" and not pc.is_petting(), "Moving should stop the petting.")
		await get_tree().process_frame
		_check(dog.current_animation != "Petted", "The dog should stop leaning when the player walks off, got %s." % dog.current_animation)
		# A neighbour walking past makes it bark (once per pass).
		dog._bark_cooldown = 0.0
		dog._barked_at.clear()
		var passer: Neighbour = walkers[1]
		var passer_route: PackedVector3Array = passer.route
		passer.route = PackedVector3Array([dog.global_position + Vector3(3.0, 0.0, 0.0), dog.global_position + Vector3(3.0, 0.0, 0.5)])
		passer.position = passer.route[0]
		await get_tree().process_frame
		await get_tree().process_frame
		_check(dog._bark_cooldown > 0.0, "The dog should bark at a neighbour walking past.")
		await get_tree().process_frame
		await get_tree().process_frame
		_check(dog.current_animation == "Bark" or dog.speed > 0.15, "Barking plays the bark animation, got %s." % dog.current_animation)
		passer.route = passer_route
		passer.position = passer_route[0]
		# The player far away: the dog stays home.
		var before_far: Vector3 = dog.global_position
		player.global_position = Vector3(23.6, 0.1, -11.8)
		await get_tree().create_timer(0.3).timeout
		_check(dog.global_position.distance_to(before_far) < 2.0, "The dog should not jump after a player far away.")

	# --- The dog's name -------------------------------------------------------
	if dog != null:
		var had_file: bool = FileAccess.file_exists(SaveManager._pets_file)
		# The stored name ("" before naming; get_dog_name then says "Doggy").
		var old_name: String = str(SaveManager._pets.get("dog_name", ""))
		_check(SaveManager.clean_pet_name("  Biscuit  ") == "Biscuit", "Names are trimmed.")
		_check(SaveManager.clean_pet_name("A".repeat(40)).length() == SaveManager.MAX_PET_NAME_LENGTH, "Names are kept short.")
		var kennel: Interactable = get_tree().root.find_child("KennelSign", true, false) as Interactable
		_check(kennel != null and kennel.interaction_prompt == "Name and breed", "The kennel should offer the name and breed.")
		if kennel != null:
			# Standing in front of the kennel and looking at it finds the sign.
			var ray: RayCast3D = game.find_child("RayCast3D", true, false) as RayCast3D
			var dog_was: Vector3 = dog.global_position
			dog.global_position += Vector3(0.0, -20.0, 0.0)
			player.global_position = kennel.global_position + Vector3(2.0, 0.05, -1.2)
			var look_from: Vector3 = player.global_position + Vector3(0.0, PlayerController.EYE_HEIGHT, 0.0)
			player.rotation.y = atan2(-(kennel.global_position.x - look_from.x), -(kennel.global_position.z - look_from.z))
			(player as PlayerController).camera.rotation.x = -atan2(look_from.y - (kennel.global_position.y + 0.8), Vector2(kennel.global_position.x - look_from.x, kennel.global_position.z - look_from.z).length())
			await get_tree().physics_frame
			await get_tree().physics_frame
			ray.force_raycast_update()
			_check(ray.get_collider() == kennel, "Looking at the kennel should find its sign, got %s." % ray.get_collider())
			(player as PlayerController).camera.rotation.x = 0.0
			dog.global_position = dog_was
			kennel.interact(player)
		await get_tree().process_frame
		var dialog: DogNameDialog = get_tree().root.get_node_or_null("DogNameDialog") as DogNameDialog
		_check(dialog != null and dialog.name_field.has_focus(), "The kennel opens the name box with the text field focused.")
		_check(UIManager.blocks_player_movement(), "The player stands still while typing the name.")
		if dialog != null:
			dialog.name_field.text = "Biscuit"
			dialog.save()
		await get_tree().process_frame
		_check(SaveManager.get_dog_name() == "Biscuit", "The name should be saved.")
		var plate: Label3D = kennel.get_node_or_null("NamePlateText") as Label3D if kennel != null else null
		_check(plate != null and plate.text == "Biscuit" and kennel.display_name == "Biscuit's house", "The kennel's name plate should show the name.")
		var old_breed: String = SaveManager.get_dog_breed()
		var dialog2: DogNameDialog = dog.open_name_dialog()
		await get_tree().process_frame
		if dialog2 != null:
			_check(dialog2.breed_buttons.size() == SaveManager.DOG_BREEDS.size(), "The dog box offers every breed.")
			dialog2.choose_breed("corgi")
			dialog2.close(false)
		await get_tree().process_frame
		_check(dog.breed == "corgi" and dog._animation_player != null, "Choosing a breed swaps the dog's model.")
		SaveManager.set_dog_breed(old_breed)
		_check(dog._pet_body.interaction_prompt.begins_with("Pet Biscuit"), "The prompt uses the name, got %s." % dog._pet_body.interaction_prompt)
		# Before anyone names it the dog is "Doggy", on the plate too.
		SaveManager.set_dog_name("")
		_check(SaveManager.get_dog_name() == SaveManager.DEFAULT_DOG_NAME and SaveManager.DEFAULT_DOG_NAME == "Doggy", "An unnamed dog is Doggy.")
		_check(plate != null and plate.text == "Doggy", "The plate shows Doggy before naming.")
		_check(dog._pet_body.interaction_prompt == "Pet Doggy", "The prompt says Pet Doggy, got %s." % dog._pet_body.interaction_prompt)
		SaveManager.set_dog_name(old_name)
		if not had_file:
			for path: String in [SaveManager._pets_file, SaveManager._pets_file + ".bak"]:
				if FileAccess.file_exists(path):
					DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	# --- Wardrobes ------------------------------------------------------------
	var wardrobes: Array[Node] = get_tree().get_nodes_in_group("wardrobes")
	_check(wardrobes.size() >= 2, "The bedrooms' wardrobes should open the clothes, got %d." % wardrobes.size())
	if not wardrobes.is_empty():
		var wardrobe_body: Interactable = wardrobes[0] as Interactable
		_check(wardrobe_body.interaction_prompt == "Change clothes" and wardrobe_body.collision_layer & 1 != 0, "A wardrobe should offer to change clothes.")
		wardrobe_body.interact(player)
		await get_tree().process_frame
		var screen: WardrobeScreen = UIManager._wardrobe
		if screen != null and screen.is_busy():
			await screen.opened
		_check(UIManager.is_wardrobe_open() and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE, "E on a wardrobe should open it with the mouse free.")
		var ev: InputEventAction = InputEventAction.new()
		ev.action = "ui_cancel"
		ev.pressed = true
		Input.parse_input_event(ev)
		await get_tree().process_frame
		if screen != null and screen.is_busy():
			await screen.closed
		_check(not UIManager.is_wardrobe_open(), "Esc should close the wardrobe without saving.")

	# --- Crickets ------------------------------------------------------------
	var crickets: Array[Node] = get_tree().get_nodes_in_group("villa_crickets")
	_check(crickets.size() >= 8, "Garden shrubs should have crickets, got %d." % crickets.size())
	for node: Node in crickets:
		var sound: AudioStreamPlayer3D = node as AudioStreamPlayer3D
		_check(sound.playing and sound.max_distance <= 8.0, "Crickets should play and only be heard near the shrub.")
		break

	game.queue_free()
	await get_tree().process_frame
	if _failures == 0:
		print("Creature tests passed.")
	else:
		print("Creature tests failed with %d error(s)." % _failures)
	get_tree().quit(1 if _failures > 0 else 0)
