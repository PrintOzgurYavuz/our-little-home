extends Node3D
class_name NeighbourDog
## A neighbour's dog out for a walk: no lead, it potters around its owner
## like a real dog does. It trots a little ahead, stops to sniff something,
## runs to catch up, wanders off to one side and comes back, and sits when
## the owner stops for long. Same models and animations as the family dog
## (FamilyDog.scene_path). Far from the player it is hidden and still.

## The dog stays within this of its owner; farther, it runs back.
const LEASH: float = 4.5
const SHOW_DISTANCE: float = 80.0
const TURN_SPEED: float = 7.0
## Animation speed 1 covers this many metres a second (times the stride).
const WALK_SPEED_AT_SCALE_1: float = 0.8
const RUN_SPEED_AT_SCALE_1: float = 3.8
const RUN_FROM_SPEED: float = 2.0
const BLEND_TIME: float = 0.25

## Our own garden (the plot, X/Z): neighbours' dogs never wander into it.
static var keep_out: Rect2 = Rect2()

var breed: String = "beagle"
var owner_person: Node3D
var speed: float = 0.0
var current_animation: String = ""

var _model: Node3D
var _animation_player: AnimationPlayer
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _yaw: float = 0.0
## Where the dog is going, as an offset from the owner (in the owner's
## direction of travel: x to the side, z ahead).
var _goal_offset: Vector3 = Vector3(0.8, 0.0, 0.6)
var _sniff_left: float = 0.0
var _next_idea: float = 2.0
var _owner_still: float = 0.0
var _last_owner_position: Vector3 = Vector3.INF
var _owner_heading: Vector3 = Vector3.FORWARD
var _shown: bool = true
var _player: Node3D


func setup(dog_breed: String, person: Node3D, seed_value: int) -> void:
	breed = dog_breed if SaveManager.DOG_BREEDS.has(dog_breed) else "beagle"
	owner_person = person
	_rng.seed = seed_value


func _ready() -> void:
	add_to_group("neighbour_dogs")
	var scene: PackedScene = load(FamilyDog.scene_path(breed)) as PackedScene
	if scene == null:
		push_error("Dog model for '%s' is missing." % breed)
		return
	_model = scene.instantiate() as Node3D
	_model.name = "Model"
	add_child(_model)
	var players: Array[Node] = _model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		_animation_player = players.front() as AnimationPlayer
		for animation_name: StringName in _animation_player.get_animation_list():
			_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	if owner_person != null:
		global_position = owner_person.global_position + Vector3(0.8, 0.0, 0.6)
	_play("Walk")


func _process(delta: float) -> void:
	if AppManager.is_paused or not is_instance_valid(owner_person):
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var player_distance: float = INF if _player == null else _flat(_player.global_position - global_position)
	_set_shown(player_distance < SHOW_DISTANCE)

	var owner_at: Vector3 = owner_person.global_position
	if _last_owner_position == Vector3.INF:
		_last_owner_position = owner_at
	var owner_moved: Vector3 = owner_at - _last_owner_position
	owner_moved.y = 0.0
	_last_owner_position = owner_at
	var owner_speed: float = owner_moved.length() / maxf(delta, 0.0001)
	if owner_moved.length() > 0.0005:
		_owner_heading = _owner_heading.lerp(owner_moved.normalized(), clampf(delta * 3.0, 0.0, 1.0)).normalized()
		_owner_still = 0.0
	else:
		_owner_still += delta

	if not _shown:
		# Out of sight: just keep up with the owner.
		global_position = owner_at + _world_offset(_goal_offset)
		_stay_out_of_garden()
		return

	_next_idea -= delta
	if _next_idea <= 0.0:
		_new_idea()
	var to_owner: float = _flat(owner_at - global_position)
	if to_owner > LEASH:
		# Too far: run back to the owner's side at once.
		_sniff_left = 0.0
		_goal_offset = Vector3(_rng.randf_range(-0.9, 0.9), 0.0, _rng.randf_range(0.0, 1.0))
	var target: Vector3 = owner_at + _world_offset(_goal_offset)
	var to_target: Vector3 = target - global_position
	to_target.y = 0.0
	var distance: float = to_target.length()
	var wanted: float = 0.0
	if _sniff_left > 0.0:
		_sniff_left -= delta
	elif distance > 0.25:
		# Faster the farther it is; a dog that is far behind runs.
		wanted = clampf(owner_speed + distance * 1.3, 0.7, 5.5)
	speed = move_toward(speed, wanted, 7.0 * delta)
	if speed > 0.05 and distance > 0.01:
		var step: float = minf(speed * delta, distance)
		global_position += to_target / distance * step
		_turn_towards(to_target, delta)
	elif _owner_still < 1.0:
		_turn_towards(_owner_heading, delta)
	global_position.y = owner_at.y
	_stay_out_of_garden()
	_animate()


## Steps back out over the nearest edge if the dog got into our garden.
func _stay_out_of_garden() -> void:
	if keep_out.size == Vector2.ZERO:
		return
	var zone: Rect2 = keep_out.grow(0.6)
	var at: Vector2 = Vector2(global_position.x, global_position.z)
	if not zone.has_point(at):
		return
	var gaps: Array[float] = [at.x - zone.position.x, zone.end.x - at.x, at.y - zone.position.y, zone.end.y - at.y]
	var nearest: int = gaps.find(gaps.min())
	match nearest:
		0:
			global_position.x = zone.position.x
		1:
			global_position.x = zone.end.x
		2:
			global_position.z = zone.position.y
		3:
			global_position.z = zone.end.y
	# And go somewhere else next.
	_goal_offset = Vector3(-_goal_offset.x, 0.0, _goal_offset.z)


## Picks what to do next: wander to a new spot near the owner, or stop and
## sniff for a moment.
func _new_idea() -> void:
	_next_idea = _rng.randf_range(2.0, 5.5)
	var roll: float = _rng.randf()
	if roll < 0.3:
		_sniff_left = _rng.randf_range(1.2, 3.0)
	elif roll < 0.5:
		# Off to the side, something smells good there.
		_goal_offset = Vector3(_rng.randf_range(1.6, 3.2) * (1.0 if _rng.randf() < 0.5 else -1.0), 0.0, _rng.randf_range(-1.0, 1.5))
	else:
		_goal_offset = Vector3(_rng.randf_range(-1.1, 1.1), 0.0, _rng.randf_range(-0.4, 2.2))


## The offset in the world, turned with the owner's way of walking.
func _world_offset(offset: Vector3) -> Vector3:
	var ahead: Vector3 = _owner_heading
	var side: Vector3 = ahead.cross(Vector3.UP)
	return side * offset.x + ahead * offset.z


func _animate() -> void:
	var stride: float = float(FamilyDog.STRIDE.get(breed, 1.0))
	if speed > 0.15:
		if speed < RUN_FROM_SPEED:
			_play("Walk")
			_scale(clampf(speed / (WALK_SPEED_AT_SCALE_1 * stride), 0.6, 3.6))
		else:
			_play("Run")
			_scale(clampf(speed / (RUN_SPEED_AT_SCALE_1 * stride), 0.6, 3.0))
	elif _owner_still > 6.0:
		_play("Sit")
		_scale(1.0)
	elif _sniff_left > 0.0:
		# Stopped at something interesting.
		_play("Idle")
		_scale(1.0)
	else:
		_play("Wag")
		_scale(1.0)


func _play(animation: String) -> void:
	if _animation_player == null or animation == current_animation or not _animation_player.has_animation(animation):
		return
	_animation_player.play(animation, BLEND_TIME)
	current_animation = animation


func _scale(value: float) -> void:
	if _animation_player != null:
		_animation_player.speed_scale = value


func _turn_towards(direction: Vector3, delta: float) -> void:
	if Vector2(direction.x, direction.z).length_squared() < 0.0001:
		return
	_yaw = lerp_angle(_yaw, atan2(direction.x, direction.z), clampf(delta * TURN_SPEED, 0.0, 1.0))
	if _model != null:
		_model.rotation.y = _yaw


func _set_shown(value: bool) -> void:
	if value == _shown:
		return
	_shown = value
	if _model != null:
		_model.visible = value
	if _animation_player != null:
		_animation_player.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED


static func _flat(vector: Vector3) -> float:
	return Vector2(vector.x, vector.z).length()
