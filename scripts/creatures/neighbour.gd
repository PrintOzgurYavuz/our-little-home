extends Node3D
class_name Neighbour
## A simple neighbour: either walks a loop of sidewalk (route) or stands in
## front of their own door (home spot). Stops and turns to the player who
## comes close, and says a short friendly line when greeted (E).
##
## Uses the same characters as the player (Avatar). Far from the player the
## body is hidden and not animated, but walkers keep moving along the route.

const TALK_SECONDS: float = 3.6
## The player this close makes a walker stop and look.
const NOTICE_DISTANCE: float = 2.4
## Farther than this the body is hidden and its animation stops.
const SHOW_DISTANCE: float = 95.0
const LINES: PackedStringArray = [
	"Ciao!",
	"Buongiorno!",
	"Lovely day for a walk.",
	"Your garden looks wonderful.",
	"Have a nice day!",
	"The park is so pretty this time of year.",
	"Say hello to your dog for me!",
	"Nice to see you again!",
	"Buona giornata!",
]
const DOG_LINES: PackedStringArray = [
	"What a sweet dog!",
	"Hello there, good dog!",
	"Your dog is adorable.",
]

var kind: String = "male"
## Closed loop of points the neighbour walks along (empty = stands at home).
var route: PackedVector3Array = PackedVector3Array()
var walk_speed: float = 1.25
var home_facing: Vector3 = Vector3(0.0, 0.0, 1.0)

var avatar: Avatar
var body: Interactable
var speech: Label3D
var is_talking: bool = false
var is_stopped: bool = false

var _target_index: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _pause_left: float = 0.0
var _next_pause: float = 0.0
var _talk_left: float = 0.0
var _line_index: int = -1
var _player: Node3D
var _shown: bool = true


func setup(person_kind: String, loop: PackedVector3Array, start_index: int, seed_value: int, facing: Vector3 = Vector3(0.0, 0.0, 1.0)) -> void:
	kind = person_kind
	route = loop
	home_facing = facing
	_rng.seed = seed_value
	walk_speed = _rng.randf_range(1.1, 1.4)
	_next_pause = _rng.randf_range(25.0, 70.0)
	if not route.is_empty():
		_target_index = (start_index + 1) % route.size()
		position = route[start_index % route.size()]


func _ready() -> void:
	add_to_group("neighbours")
	avatar = Avatar.new(kind)
	avatar.name = "Avatar"
	add_child(avatar)
	avatar.face(home_facing)
	body = Interactable.new()
	body.name = "Body"
	body.display_name = "Neighbour"
	body.interaction_prompt = "Say hello"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	body.add_child(shape)
	add_child(body)
	body.interacted.connect(_on_greeted)
	speech = Label3D.new()
	speech.name = "Speech"
	speech.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	speech.position.y = 2.05
	speech.font_size = 44
	speech.pixel_size = 0.004
	speech.outline_size = 12
	speech.modulate = Color(1.0, 0.98, 0.94)
	speech.outline_modulate = Color(0.12, 0.09, 0.08, 0.85)
	speech.no_depth_test = false
	speech.visible = false
	add_child(speech)


func is_walker() -> bool:
	return not route.is_empty()


## Says the next friendly line; called when the player greets them.
func talk(about_dog: bool = false) -> String:
	var lines: PackedStringArray = DOG_LINES if about_dog else LINES
	_line_index = (_line_index + 1 + _rng.randi_range(0, 2)) % lines.size()
	speech.text = lines[_line_index]
	speech.visible = true
	is_talking = true
	_talk_left = TALK_SECONDS
	return speech.text


func _on_greeted(_interactable: Interactable, _interactor: Node) -> void:
	var dog: Node3D = get_tree().get_first_node_in_group("family_dog") as Node3D
	var dog_near: bool = dog != null and dog.global_position.distance_to(global_position) < 4.0
	talk(dog_near and _rng.randf() < 0.6)


func _process(delta: float) -> void:
	if AppManager.is_paused:
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var to_player: Vector3 = Vector3.INF
	var player_distance: float = INF
	if _player != null:
		to_player = _player.global_position - global_position
		to_player.y = 0.0
		player_distance = to_player.length()
	_set_shown(player_distance < SHOW_DISTANCE)

	if is_talking:
		_talk_left -= delta
		if _talk_left <= 0.0:
			is_talking = false
			speech.visible = false

	var near: bool = player_distance < NOTICE_DISTANCE or (is_talking and player_distance < 6.0)
	is_stopped = near
	if near:
		avatar.set_motion(0.0, true)
		avatar.face(to_player)
		return
	if not is_walker():
		avatar.set_motion(0.0, true)
		avatar.face(home_facing)
		return
	if _pause_left > 0.0:
		_pause_left -= delta
		avatar.set_motion(0.0, true)
		return
	_next_pause -= delta
	if _next_pause <= 0.0:
		# Now and then a walker stops for a moment to look around.
		_next_pause = _rng.randf_range(30.0, 80.0)
		_pause_left = _rng.randf_range(3.0, 7.0)
		avatar.face(Vector3(_rng.randf_range(-1.0, 1.0), 0.0, _rng.randf_range(-1.0, 1.0)))
		return
	_walk(delta)


func _walk(delta: float) -> void:
	var step: float = walk_speed * delta
	var direction: Vector3 = Vector3.ZERO
	while step > 0.0:
		var target: Vector3 = route[_target_index]
		var offset: Vector3 = target - position
		var distance: float = offset.length()
		if distance <= step:
			position = target
			step -= distance
			_target_index = (_target_index + 1) % route.size()
			if distance < 0.0001 and step > 0.0 and route.size() < 2:
				break
			continue
		direction = offset / distance
		position += direction * step
		step = 0.0
	if direction == Vector3.ZERO:
		direction = (route[_target_index] - position).normalized()
	avatar.set_motion(walk_speed, true, direction)


func _set_shown(value: bool) -> void:
	if value == _shown:
		return
	_shown = value
	avatar.visible = value
	avatar.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
	speech.visible = value and is_talking
