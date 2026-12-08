extends Node3D
class_name FamilyDog
## The family dog (assets/characters/dog.glb, built by
## assets/blender/scripts/build_dog.py). Waits by its kennel until the player
## comes near, then follows the player everywhere along the player's own
## footsteps (so it never walks through walls), sits when the player stands
## still, barks at neighbours walking past outside. E pets it: the player
## crouches and strokes it (Avatar action "Pet") while it leans into the
## hand (Petted). Its name and breed are chosen at the kennel.

## One model per breed (SaveManager.DOG_BREEDS), all with the same
## skeleton and animations: Idle, Wag, Walk, Run, Bark, Sit, Lie, Petted.
const SCENE_FOLDER: String = "res://assets/characters/dogs"
## Leg length times size of each breed (build_dog.py): shorter legs take
## more steps for the same speed.
const STRIDE: Dictionary = {"golden": 1.0, "husky": 1.08, "dachshund": 0.42, "dalmatian": 1.12, "corgi": 0.45, "beagle": 0.7}
const BREED_LABELS: Dictionary = {
	"golden": "Golden retriever", "husky": "Husky", "dachshund": "Dachshund",
	"dalmatian": "Dalmatian", "corgi": "Corgi", "beagle": "Beagle",
}
## Physics layer of the dog's interaction body: the interaction ray sees it,
## the player walks through it (a dog at your heels never blocks a door).
const PET_LAYER: int = 1 << 6
## Metres per cycle of the Walk / Run animations at speed 1 (build_dog.py).
const WALK_SPEED_AT_SCALE_1: float = 0.8
const RUN_SPEED_AT_SCALE_1: float = 3.8
const RUN_FROM_SPEED: float = 2.0
const BLEND_TIME: float = 0.2
## The dog joins the player who comes this close.
const JOIN_DISTANCE: float = 7.0
## Keeps about this far behind the player.
const HEEL_DISTANCE: float = 1.7
const TRAIL_STEP: float = 0.5
const TRAIL_MAX: int = 160
## Farther than this (the player drove off, or was moved) the dog catches up
## by appearing a little behind the player.
const CATCH_UP_DISTANCE: float = 30.0
const SIT_AFTER: float = 2.5
## Standing still this long, the dog lies down.
const LIE_AFTER: float = 20.0
const BARK_SECONDS: float = 0.9
const HAPPY_SECONDS: float = 2.6
## How long one pet lasts (the player's crouch and the dog's Petted).
const PET_SECONDS: float = 2.8
## The player pets from up to this far; closer than PET_REACH the dog does
## not need to come over.
const PET_REACH: float = 0.75
## Where the dog stands while petted: its middle this far from the person,
## so its head is under the crouching hand.
const PET_DISTANCE: float = 0.85
const BARK_AT_NEIGHBOUR_DISTANCE: float = 9.0
const BARK_COOLDOWN: float = 18.0
const TURN_SPEED: float = 8.0
## The floor is looked for this far above and below the dog's feet (a stair
## step up, a kerb down).
const GROUND_PROBE_UP: float = 0.25
const GROUND_PROBE_DOWN: float = 1.2

enum State { WAITING, FOLLOWING }

var state: State = State.WAITING
var home_position: Vector3 = Vector3.ZERO
var home_facing: Vector3 = Vector3(1.0, 0.0, 0.0)
var speed: float = 0.0
var trail: PackedVector3Array = PackedVector3Array()
var current_animation: String = ""

var _model: Node3D
var _animation_player: AnimationPlayer
var _bark_player: AudioStreamPlayer3D
var _pet_body: Interactable
var _player: Node3D
var _still_time: float = 0.0
var _happy_left: float = 0.0
var _bark_cooldown: float = 0.0
var _barked_at: Dictionary = {}
var _away_time: float = 0.0
var _yaw: float = 0.0
var breed: String = SaveManager.DEFAULT_DOG_BREED
var _bark_left: float = 0.0
var _petted_left: float = 0.0
var _petter: Node3D
## The player jumped far at once: the dog appears behind them next frame.
var _needs_catch_up: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(at: Vector3, facing: Vector3) -> void:
	home_position = at
	home_facing = facing.normalized() if facing.length_squared() > 0.0 else Vector3(1.0, 0.0, 0.0)
	position = at
	_yaw = atan2(home_facing.x, home_facing.z)


func _ready() -> void:
	add_to_group("family_dog")
	_rng.randomize()
	breed = SaveManager.get_dog_breed()
	_build_model()
	SaveManager.dog_breed_changed.connect(set_breed)
	_pet_body = Interactable.new()
	_pet_body.name = "PetBody"
	SaveManager.dog_name_changed.connect(func(_name: String) -> void: _update_prompt())
	_pet_body.collision_layer = PET_LAYER
	_pet_body.collision_mask = 0
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.42, 0.75, 1.0)
	shape.shape = box
	shape.position = Vector3(0.0, 0.42, 0.05)
	_pet_body.add_child(shape)
	add_child(_pet_body)
	_pet_body.interacted.connect(_on_petted)
	_update_prompt()
	_bark_player = AudioStreamPlayer3D.new()
	_bark_player.name = "Bark"
	_bark_player.bus = AudioManager.SFX_BUS
	_bark_player.unit_size = 5.0
	_bark_player.max_distance = 60.0
	_bark_player.volume_db = -6.0
	_bark_player.position.y = 0.6
	add_child(_bark_player)
	_apply_yaw()
	_play("Sit", true)


static func scene_path(dog_breed: String) -> String:
	return SCENE_FOLDER.path_join("dog_%s.glb" % dog_breed)


## Swaps the model for another breed; position and state stay.
func set_breed(next_breed: String) -> void:
	if not SaveManager.DOG_BREEDS.has(next_breed) or (next_breed == breed and _model != null):
		return
	breed = next_breed
	if _model != null:
		remove_child(_model)
		_model.queue_free()
		_model = null
		_animation_player = null
	_build_model()
	_apply_yaw()
	var was: String = current_animation
	current_animation = ""
	_play(was if was != "" else "Sit", true)


func _build_model() -> void:
	var path: String = scene_path(breed)
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		push_error("Dog model '%s' is missing." % path)
		return
	_model = scene.instantiate() as Node3D
	_model.name = "Model"
	add_child(_model)
	var players: Array[Node] = _model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		_animation_player = players.front() as AnimationPlayer
		for animation_name: StringName in _animation_player.get_animation_list():
			_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR


## Where a hand rests on top of the dog's head (above its Head bone), for
## the first-person petting hand.
func head_position() -> Vector3:
	if _model != null:
		for node: Node in _model.find_children("*", "Skeleton3D", true, false):
			var skeleton: Skeleton3D = node
			var bone: int = skeleton.find_bone("Head")
			if bone >= 0:
				# The bone runs from the back of the skull to the muzzle (its +Y).
				var pose: Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose(bone)
				return pose.origin + pose.basis.y.normalized() * 0.1 + Vector3.UP * 0.1
	return global_position + Vector3.UP * 0.5


## "Pet Biscuit" (or "Pet the dog" before it has a name).
func _update_prompt() -> void:
	if _pet_body == null:
		return
	var dog_name: String = SaveManager.get_dog_name()
	_pet_body.display_name = dog_name if dog_name != "" else "Dog"
	_pet_body.interaction_prompt = ("Pet %s" % dog_name) if dog_name != "" else "Pet the dog"


## The name box; returns it (null when one is already open).
func open_name_dialog() -> DogNameDialog:
	if get_tree().root.has_node("DogNameDialog"):
		return null
	var dialog: DogNameDialog = DogNameDialog.new()
	get_tree().root.add_child(dialog)
	dialog.closed.connect(func(saved: bool) -> void:
		if saved:
			pet())
	return dialog


func is_following() -> bool:
	return state == State.FOLLOWING


## Wag and, now and then, a happy bark.
func pet() -> void:
	_happy_left = HAPPY_SECONDS
	if _rng.randf() < 0.6:
		bark()


func is_being_petted() -> bool:
	return _petted_left > 0.0


## Petted by someone (the player): the dog stops, turns to them and leans
## into the hand; their character crouches and strokes it.
func petted_by(person: Node3D) -> void:
	_petted_left = PET_SECONDS
	_petter = person
	_happy_left = maxf(_happy_left, PET_SECONDS)
	speed = 0.0
	_still_time = 0.0
	if _rng.randf() < 0.35:
		bark()
	var avatar: Avatar = _avatar_of(person)
	if avatar != null and person != null:
		avatar.face(person.global_transform.basis.inverse() * (global_position - person.global_position))
		avatar.set_action("Pet")
	if person is PlayerController:
		(person as PlayerController).start_petting(self, PET_SECONDS)


static func _avatar_of(person: Node) -> Avatar:
	if person == null:
		return null
	if person is Avatar:
		return person as Avatar
	for child: Node in person.get_children():
		if child is Avatar:
			return child as Avatar
	return null


func bark() -> bool:
	if _bark_player == null:
		return false
	var stream: AudioStream = SoundLibrary.dog_bark()
	if stream == null:
		return false
	_bark_player.stream = stream
	_bark_player.pitch_scale = _rng.randf_range(0.95, 1.08)
	_bark_player.play()
	_bark_cooldown = BARK_COOLDOWN
	_bark_left = BARK_SECONDS
	return true


func _on_petted(_interactable: Interactable, interactor: Node) -> void:
	if state == State.WAITING:
		_start_following()
	var person: Node3D = interactor as Node3D
	if person == null or not (person is PlayerController):
		person = get_tree().get_first_node_in_group("player") as Node3D
	petted_by(person)


func _process(delta: float) -> void:
	if AppManager.is_paused:
		return
	_process_dog(delta)
	_stand_on_ground()


## Keeps the paws on the floor under the dog, whatever its trail said.
func _stand_on_ground() -> void:
	if not is_inside_tree() or get_world_3d() == null:
		return
	var from: Vector3 = global_position + Vector3.UP * GROUND_PROBE_UP
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, global_position + Vector3.DOWN * GROUND_PROBE_DOWN, 1)
	query.collide_with_areas = false
	if _player is CollisionObject3D:
		query.exclude = [(_player as CollisionObject3D).get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	# Only a floor: not a neighbour, not a wall's top edge.
	if hit.is_empty() or (hit["normal"] as Vector3).y < 0.7:
		return
	var collider: Node = hit["collider"] as Node
	if collider != null and (collider.get_parent() is Neighbour or collider.is_in_group("player")):
		return
	global_position.y = (hit["position"] as Vector3).y


func _process_dog(delta: float) -> void:
	# The design studio takes its own pictures of the rooms: no dog in them.
	visible = not UIManager.is_design_studio_open()
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		_animate(0.0)
		return
	_bark_cooldown = maxf(0.0, _bark_cooldown - delta)
	_happy_left = maxf(0.0, _happy_left - delta)
	_bark_left = maxf(0.0, _bark_left - delta)
	if _petted_left > 0.0:
		_petted_left = maxf(0.0, _petted_left - delta)
		if is_instance_valid(_petter):
			var to_petter: Vector3 = _petter.global_position - global_position
			if _flat(to_petter) > 2.6 or (_petter is PlayerController and not (_petter as PlayerController).is_petting()):
				# They walked off: the petting is over.
				_petted_left = 0.0
			else:
				# Comes up to the hand, then leans into it.
				var gap: float = _flat(to_petter) - PET_DISTANCE
				var flat_dir: Vector3 = Vector3(to_petter.x, 0.0, to_petter.z).normalized()
				if gap > 0.05:
					speed = 1.4
					global_position += flat_dir * minf(speed * delta, gap)
				else:
					speed = 0.0
				_turn_towards(to_petter, delta)
				_record_trail(_player.global_position)
				_animate(delta)
				return
	var player_position: Vector3 = _player.global_position
	_record_trail(player_position)
	var to_player: Vector3 = player_position - global_position
	var flat_distance: float = Vector2(to_player.x, to_player.z).length()

	if state == State.WAITING:
		speed = 0.0
		if flat_distance < JOIN_DISTANCE and absf(to_player.y) < 1.5:
			_start_following()
		else:
			_turn_towards(home_facing, delta)
			_animate(delta)
			return

	# Coming home after a while away: a happy welcome.
	if flat_distance > 25.0:
		_away_time += delta
	elif _away_time > 20.0 and flat_distance < 8.0:
		_away_time = 0.0
		_happy_left = HAPPY_SECONDS
		if _bark_cooldown <= 0.0:
			bark()
	elif flat_distance < 8.0:
		_away_time = 0.0

	if flat_distance > CATCH_UP_DISTANCE or _needs_catch_up:
		_catch_up(player_position)
		flat_distance = HEEL_DISTANCE
	_follow(delta, player_position, flat_distance)
	_bark_at_neighbours()
	_animate(delta)


func _start_following() -> void:
	state = State.FOLLOWING
	trail.clear()
	_still_time = 0.0


## Adds the player's position to the trail every TRAIL_STEP metres.
func _record_trail(player_position: Vector3) -> void:
	# Points in the air (a jump) would lift the dog off the ground.
	if _player is CharacterBody3D and not (_player as CharacterBody3D).is_on_floor():
		return
	if trail.is_empty() or trail[trail.size() - 1].distance_to(player_position) >= TRAIL_STEP:
		if not trail.is_empty() and trail[trail.size() - 1].distance_to(player_position) > 6.0:
			# The player jumped far at once (a car, a menu): start a new trail,
			# and the dog follows by appearing behind them, not through walls.
			trail.clear()
			_needs_catch_up = state == State.FOLLOWING
		trail.append(player_position)
		if trail.size() > TRAIL_MAX:
			trail.remove_at(0)


func _follow(delta: float, player_position: Vector3, flat_distance: float) -> void:
	# Drop the points already reached, and any the dog is closer to the
	# player than (it cut a corner the player also walked).
	while trail.size() > 1 and _flat(trail[0] - global_position) < 0.35:
		trail.remove_at(0)
	if flat_distance <= HEEL_DISTANCE or trail.is_empty():
		speed = move_toward(speed, 0.0, 8.0 * delta)
		_still_time += delta
		var look: Vector3 = player_position - global_position
		if flat_distance < 3.0:
			_turn_towards(look, delta)
		return
	_still_time = 0.0
	var wanted_speed: float = clampf((flat_distance - HEEL_DISTANCE) * 1.7, 1.2, 6.2)
	speed = move_toward(speed, wanted_speed, 9.0 * delta)
	var step: float = speed * delta
	var direction: Vector3 = Vector3.ZERO
	while step > 0.0 and not trail.is_empty():
		var target: Vector3 = trail[0]
		var offset: Vector3 = target - global_position
		var distance: float = offset.length()
		if distance <= step:
			global_position = target
			step -= distance
			if trail.size() > 1:
				trail.remove_at(0)
			else:
				break
			continue
		direction = offset / distance
		global_position += direction * step
		step = 0.0
		# Stop at heel distance even in the middle of a trail segment.
		if _flat(player_position - global_position) <= HEEL_DISTANCE:
			break
	if direction != Vector3.ZERO:
		_turn_towards(direction, delta)


## Appears on the trail a little behind the player (out of view, usually).
func _catch_up(player_position: Vector3) -> void:
	var behind: Vector3 = player_position
	if _player is Node3D:
		behind = player_position + _player.global_transform.basis.z.normalized() * 2.0
	# Prefer a recent trail point about two metres back: it is walkable.
	for index: int in range(trail.size() - 1, -1, -1):
		if trail[index].distance_to(player_position) >= 2.0:
			behind = trail[index]
			break
	global_position = behind
	trail.clear()
	trail.append(player_position)
	speed = 0.0
	_needs_catch_up = false


func _bark_at_neighbours() -> void:
	if _bark_cooldown > 0.0:
		return
	for node: Node in get_tree().get_nodes_in_group("neighbours"):
		var person: Node3D = node as Node3D
		if person == null:
			continue
		var distance: float = _flat(person.global_position - global_position)
		var key: int = person.get_instance_id()
		if distance < BARK_AT_NEIGHBOUR_DISTANCE:
			# Once per pass: the neighbour has to walk away before the next bark.
			if not _barked_at.get(key, false):
				_barked_at[key] = true
				_happy_left = maxf(_happy_left, 1.0)
				bark()
				return
		elif distance > BARK_AT_NEIGHBOUR_DISTANCE * 2.0:
			_barked_at[key] = false


func _turn_towards(direction: Vector3, delta: float) -> void:
	if Vector2(direction.x, direction.z).length_squared() < 0.0001:
		return
	_yaw = lerp_angle(_yaw, atan2(direction.x, direction.z), clampf(delta * TURN_SPEED, 0.0, 1.0))
	_apply_yaw()


func _apply_yaw() -> void:
	# The model faces +Z in Godot (Blender -Y), so yaw 0 looks along +Z.
	if _model != null:
		_model.rotation.y = _yaw


func get_yaw() -> float:
	return _yaw


func _animate(_delta: float) -> void:
	var wanted: String = "Idle"
	var scale: float = 1.0
	var stride: float = float(STRIDE.get(breed, 1.0))
	if speed > 0.15:
		if speed < RUN_FROM_SPEED:
			wanted = "Walk"
			scale = clampf(speed / (WALK_SPEED_AT_SCALE_1 * stride), 0.6, 3.6)
		else:
			wanted = "Run"
			scale = clampf(speed / (RUN_SPEED_AT_SCALE_1 * stride), 0.6, 3.0)
	elif _petted_left > 0.0:
		wanted = "Petted"
	elif _bark_left > 0.0:
		wanted = "Bark"
	elif _happy_left > 0.0:
		wanted = "Wag"
	elif state == State.FOLLOWING and _still_time > LIE_AFTER:
		wanted = "Lie"
	elif state == State.WAITING or _still_time > SIT_AFTER:
		wanted = "Sit"
	_play(wanted, false)
	if _animation_player != null:
		_animation_player.speed_scale = scale


func _play(animation: String, immediate: bool) -> void:
	if _animation_player == null or animation == current_animation:
		return
	if not _animation_player.has_animation(animation):
		return
	_animation_player.play(animation, 0.0 if immediate else BLEND_TIME)
	current_animation = animation


static func _flat(vector: Vector3) -> float:
	return Vector2(vector.x, vector.z).length()
