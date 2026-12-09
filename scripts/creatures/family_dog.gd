extends Node3D
class_name FamilyDog
## The family dog (assets/characters/dog.glb, built by
## assets/blender/scripts/build_dog.py). Lives its own life around its
## kennel: rests (sits, lies down), trots or dashes to spots it picks (only
## where the way is clear), now and then comes over to say hello to the
## player, barks at neighbours walking past outside. E pets it: the player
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
## Paces: a trot (Walk) and a dash (Run), in metres per second.
const WALK_PACE: float = 1.25
const RUN_PACE: float = 5.2
## How far from its home spot (the kennel) the dog roams.
const ROAM_RADIUS: float = 16.0
const REST_MIN: float = 4.0
const REST_MAX: float = 14.0
## Some outings are a dash instead of a trot.
const DASH_CHANCE: float = 0.25
## The player within this distance may get a hello (one outing in three).
const GREET_FROM: float = 10.0
const GREET_CHANCE: float = 0.35
const GREET_STOP: float = 1.3
const SIT_AFTER: float = 2.5
## Standing still this long, the dog lies down.
const LIE_AFTER: float = 9.0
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

enum State { WAITING, RESTING, TROTTING, DASHING, GREETING }

var state: State = State.WAITING
var home_position: Vector3 = Vector3.ZERO
var home_facing: Vector3 = Vector3(1.0, 0.0, 0.0)
var speed: float = 0.0
## Where the dog is going now (Vector3.INF for nowhere).
var _goal: Vector3 = Vector3.INF
var _state_left: float = 4.0
var _greeted: bool = false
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
var _yaw: float = 0.0
var breed: String = SaveManager.DEFAULT_DOG_BREED
var _bark_left: float = 0.0
var _petted_left: float = 0.0
var _petter: Node3D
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


## The dog no longer follows anyone; kept for old callers.
func is_following() -> bool:
	return false


## True while it trots or dashes somewhere.
func is_roaming() -> bool:
	return state == State.TROTTING or state == State.DASHING or state == State.GREETING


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
					speed = WALK_PACE
					global_position += flat_dir * minf(speed * delta, gap)
				else:
					speed = 0.0
				_turn_towards(to_petter, delta)
				_animate(delta)
				return
		_rest(_rng.randf_range(2.0, 5.0))
	_roam(delta)
	_bark_at_neighbours()
	_animate(delta)


# --- Roaming --------------------------------------------------------------------
## The dog lives its own life: it rests (sits, lies down), then trots or
## dashes to a spot of its choosing around its home, now and then comes over
## to say hello to the player, and goes off again. Every run is checked
## first: the way must be clear and the ground at the end on the same level.

## Rests (sits, then lies down) for a while.
func _rest(seconds: float) -> void:
	state = State.RESTING
	_state_left = seconds
	_still_time = 0.0
	_goal = Vector3.INF


func _roam(delta: float) -> void:
	_state_left -= delta
	match state:
		State.RESTING, State.WAITING:
			speed = move_toward(speed, 0.0, 8.0 * delta)
			_still_time += delta
			if _state_left <= 0.0:
				_choose_next()
		State.GREETING:
			if _player == null or _flat(_player.global_position - global_position) > GREET_FROM * 1.6:
				_rest(_rng.randf_range(2.0, 6.0))
				return
			var to_player: Vector3 = _player.global_position - global_position
			if _flat(to_player) > GREET_STOP:
				_goal = _player.global_position - Vector3(to_player.x, 0.0, to_player.z).normalized() * GREET_STOP
				_move_to_goal(delta, RUN_PACE if _flat(to_player) > 6.0 else WALK_PACE)
				_still_time = 0.0
			else:
				speed = move_toward(speed, 0.0, 8.0 * delta)
				_still_time += delta
				_turn_towards(to_player, delta)
				if _still_time > 0.2 and _happy_left <= 0.0 and _greeted == false:
					_greeted = true
					_happy_left = HAPPY_SECONDS
			if _state_left <= 0.0:
				_rest(_rng.randf_range(3.0, 8.0))
		State.TROTTING, State.DASHING:
			var arrived: bool = _move_to_goal(delta, RUN_PACE if state == State.DASHING else WALK_PACE)
			if arrived or _state_left <= 0.0:
				_rest(_rng.randf_range(REST_MIN, REST_MAX))


## Picks what to do next: say hello to the player who is around (now and
## then), else trot or dash somewhere.
func _choose_next() -> void:
	if _player != null and _flat(_player.global_position - global_position) < GREET_FROM and absf(_player.global_position.y - global_position.y) < 1.0 and _rng.randf() < GREET_CHANCE and _clear_way(global_position, _player.global_position):
		state = State.GREETING
		_state_left = _rng.randf_range(6.0, 10.0)
		_greeted = false
		return
	var dash: bool = _rng.randf() < DASH_CHANCE
	for attempt: int in 10:
		var angle: float = _rng.randf_range(0.0, TAU)
		var reach: float = _rng.randf_range(6.0, 14.0) if dash else _rng.randf_range(2.5, 8.0)
		var candidate: Vector3 = global_position + Vector3(cos(angle), 0.0, sin(angle)) * reach
		# Stays around home: a spot far out is pulled back towards it.
		var from_home: Vector3 = candidate - home_position
		from_home.y = 0.0
		if from_home.length() > ROAM_RADIUS:
			candidate = home_position + from_home.normalized() * ROAM_RADIUS * _rng.randf_range(0.4, 0.9)
			candidate.y = global_position.y
		var ground: float = _ground_height(candidate)
		if is_nan(ground) or absf(ground - global_position.y) > 0.3:
			continue
		candidate.y = ground
		if not _clear_way(global_position, candidate):
			continue
		_goal = candidate
		state = State.DASHING if dash else State.TROTTING
		_state_left = 12.0
		return
	_rest(_rng.randf_range(2.0, 4.0))


## Moves towards _goal at a pace; true when there.
func _move_to_goal(delta: float, pace: float) -> bool:
	if not _goal.is_finite():
		return true
	var offset: Vector3 = _goal - global_position
	offset.y = 0.0
	var distance: float = offset.length()
	if distance < 0.15:
		speed = 0.0
		return true
	# Slows down for the last metre rather than stopping dead.
	var wanted: float = minf(pace, maxf(WALK_PACE * 0.6, distance * 2.5))
	speed = move_toward(speed, wanted, 6.0 * delta)
	var direction: Vector3 = offset / distance
	# Something in the way after all (a door shut, a neighbour): stop.
	if not _clear_way(global_position, global_position + direction * 0.6):
		speed = 0.0
		return true
	global_position += direction * minf(speed * delta, distance)
	_turn_towards(direction, delta)
	return false


## The floor's height under a point, or NAN when there is none near.
func _ground_height(point: Vector3) -> float:
	if not is_inside_tree() or get_world_3d() == null:
		return point.y
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(point + Vector3.UP * 0.6, point + Vector3.DOWN * 1.5, 1)
	if _player is CollisionObject3D:
		query.exclude = [(_player as CollisionObject3D).get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or (hit["normal"] as Vector3).y < 0.8:
		return NAN
	var collider: Node = hit["collider"] as Node
	if collider != null and String(collider.name) == "ParkPool":
		return NAN
	return (hit["position"] as Vector3).y


## True when nothing solid stands between two points at the dog's height
## (and a little to either side, for its body).
func _clear_way(from: Vector3, to: Vector3) -> bool:
	if not is_inside_tree() or get_world_3d() == null:
		return true
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var along: Vector3 = to - from
	along.y = 0.0
	if along.length_squared() < 0.0001:
		return true
	var side: Vector3 = Vector3(-along.z, 0.0, along.x).normalized() * 0.2
	var exclude: Array[RID] = []
	if _player is CollisionObject3D:
		exclude.append((_player as CollisionObject3D).get_rid())
	for offset: Vector3 in [Vector3.ZERO, side, -side]:
		for height: float in [0.3, 0.6]:
			var a: Vector3 = from + offset + Vector3.UP * height
			var b: Vector3 = Vector3(to.x, from.y, to.z) + offset + Vector3.UP * height
			var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(a, b, 1, exclude)
			if not space.intersect_ray(query).is_empty():
				return false
	return true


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
			scale = clampf(speed / (RUN_SPEED_AT_SCALE_1 * stride), 0.7, 3.2)
	elif _petted_left > 0.0:
		wanted = "Petted"
	elif _bark_left > 0.0:
		wanted = "Bark"
	elif _happy_left > 0.0:
		wanted = "Wag"
	elif _still_time > LIE_AFTER:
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
