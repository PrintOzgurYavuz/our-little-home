extends CharacterBody3D
class_name PlayerController

@export var move_speed: float = 4.5
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var camera: Camera3D = $Camera3D
@onready var photo_carry_controller: PhotoCarryController = $Camera3D/PhotoCarryController

## Eye height of the first-person camera.
const EYE_HEIGHT: float = 1.6
## Third-person view: distance behind the eyes, and the shoulder offset.
const THIRD_PERSON_DISTANCE: float = 2.9
const THIRD_PERSON_SHOULDER: Vector3 = Vector3(0.45, 0.32, 0.0)
const CAMERA_WALL_MARGIN: float = 0.22
## Height on the body from which the camera looks for a ceiling (always
## inside the room the player stands in).
const CAMERA_BODY_ANCHOR: float = 0.9
const INTERACTION_DISTANCE: float = 3.0
## How far the eyes come down while crouching to pet the dog.
const PET_CROUCH: float = 0.62

var avatar: Avatar
var third_person: bool = false
## The first-person arm and hand while petting (null otherwise).
var _hand: FirstPersonHand

var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _look_pitch: float = 0.0
var _interaction_ray: RayCast3D
## Crouching to pet the dog: seconds left and how far down the eyes are now.
var _pet_left: float = 0.0
var _crouch: float = 0.0


func _ready() -> void:
	add_to_group("player")
	# The partner's character in a shared home is solid (LiveHome).
	collision_mask |= LiveHome.PARTNER_LAYER
	mouse_sensitivity = SaveManager.get_setting_float("mouse_sensitivity", mouse_sensitivity)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	avatar = Avatar.new(SaveManager.get_avatar_kind())
	avatar.name = "Avatar"
	add_child(avatar)
	avatar.set_shadow_only(true)
	SaveManager.avatar_changed.connect(_on_avatar_changed)
	_interaction_ray = get_node_or_null("Camera3D/InteractionController/RayCast3D") as RayCast3D
	if _interaction_ray != null:
		_interaction_ray.add_exception(self)


func _on_avatar_changed(kind: String) -> void:
	if is_instance_valid(avatar):
		avatar.set_kind(kind)


## Switches between the first-person view and a view from behind the
## shoulder that shows the player's own character.
func set_third_person(enabled: bool) -> void:
	third_person = enabled
	if is_instance_valid(avatar):
		avatar.set_shadow_only(not enabled)
	if not enabled:
		camera.position = Vector3(0.0, EYE_HEIGHT, 0.0)
	_update_camera()


## The dog asked to be petted (FamilyDog.petted_by): the character crouches
## (Avatar action "Pet") and the view goes down with it, until the time is
## up or the player moves.
func start_petting(dog: Node3D, seconds: float) -> void:
	_pet_left = seconds
	if is_instance_valid(avatar):
		avatar.set_action("Pet")
	# In first person the player sees their own hand stroking the dog.
	_remove_hand()
	_hand = FirstPersonHand.new(
		avatar.surface_colour("skin", Color(0.93, 0.74, 0.62)) if is_instance_valid(avatar) else Color(0.93, 0.74, 0.62),
		avatar.surface_colour("top", Color(0.35, 0.45, 0.62)) if is_instance_valid(avatar) else Color(0.35, 0.45, 0.62))
	_hand.camera = camera
	_hand.dog = dog
	_hand.visible = false
	add_child(_hand)


func stop_petting() -> void:
	_pet_left = 0.0
	_remove_hand()
	if is_instance_valid(avatar) and avatar.action == "Pet":
		avatar.set_action("")


func _remove_hand() -> void:
	if is_instance_valid(_hand):
		_hand.queue_free()
	_hand = null


func is_petting() -> bool:
	return _pet_left > 0.0


func _process(delta: float) -> void:
	var carrying: bool = is_instance_valid(photo_carry_controller) and photo_carry_controller.is_carrying()
	if is_instance_valid(avatar) and avatar.holding != carrying:
		avatar.set_holding(carrying)
	if _pet_left > 0.0:
		_pet_left = maxf(0.0, _pet_left - delta)
		if not is_instance_valid(avatar) or avatar.action != "Pet":
			stop_petting()
		elif _pet_left == 0.0:
			stop_petting()
	_crouch = move_toward(_crouch, PET_CROUCH if _pet_left > 0.0 else 0.0, delta * 1.6)
	if is_instance_valid(_hand):
		# Only in first person, and once the crouch is most of the way down.
		_hand.visible = not third_person and _crouch > PET_CROUCH * 0.6
	_update_camera()


func _update_camera() -> void:
	# Crouching lowers the eyes; the view from behind stays up so the body
	# does not hide the dog.
	var eye: Vector3 = Vector3(0.0, EYE_HEIGHT - (0.0 if third_person else _crouch), 0.0)
	if not third_person:
		camera.position = eye
		if _interaction_ray != null:
			_interaction_ray.target_position = Vector3(0.0, 0.0, -INTERACTION_DISTANCE)
		return
	# Behind and a little over the right shoulder, pulled in before walls.
	# The arm turns around a pivot over the head; while jumping that pivot
	# can rise into the slab above, and a ray starting inside the ceiling
	# misses it, so the camera ended up on the upper floor. The pivot is
	# first kept under whatever is above the body.
	var back: Vector3 = Basis(Vector3.RIGHT, _look_pitch) * Vector3(0.0, 0.0, THIRD_PERSON_DISTANCE)
	var pivot: Vector3 = eye + Vector3(0.0, THIRD_PERSON_SHOULDER.y, 0.0)
	var arm: Vector3 = THIRD_PERSON_SHOULDER * Vector3(1.0, 0.0, 1.0) + back
	var distance: float = THIRD_PERSON_DISTANCE
	if is_inside_tree():
		var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var body_point: Vector3 = to_global(Vector3(0.0, CAMERA_BODY_ANCHOR, 0.0))
		var pivot_world: Vector3 = to_global(pivot)
		var up_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(body_point, pivot_world + Vector3.UP * CAMERA_WALL_MARGIN, 1, [get_rid()])
		var up_hit: Dictionary = space.intersect_ray(up_query)
		if not up_hit.is_empty():
			var room_above: float = (up_hit["position"] as Vector3).y - CAMERA_WALL_MARGIN - global_position.y
			pivot.y = clampf(room_above, CAMERA_BODY_ANCHOR, pivot.y)
			pivot_world = to_global(pivot)
		var to_world: Vector3 = to_global(pivot + arm)
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(pivot_world, to_world, 1, [get_rid()])
		var hit: Dictionary = space.intersect_ray(query)
		if not hit.is_empty():
			var free_length: float = pivot_world.distance_to(hit["position"]) - CAMERA_WALL_MARGIN
			distance = clampf(free_length / pivot_world.distance_to(to_world), 0.0, 1.0) * THIRD_PERSON_DISTANCE
	var fraction: float = distance / THIRD_PERSON_DISTANCE
	camera.position = pivot + arm * fraction
	if _interaction_ray != null:
		# Reach is still measured from the eyes.
		_interaction_ray.target_position = Vector3(0.0, 0.0, -(INTERACTION_DISTANCE + distance))


func _unhandled_input(event: InputEvent) -> void:
	if (
		event.is_action_pressed("toggle_view")
		and not AppManager.is_paused
		and not UIManager.blocks_player_movement()
	):
		set_third_person(not third_person)
		get_viewport().set_input_as_handled()
		return
	if (
		event is InputEventMouseMotion
		and not AppManager.is_paused
		and not UIManager.is_camera_import_open()
		and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	):
		_rotate_view(event as InputEventMouseMotion)


func _physics_process(delta: float) -> void:
	if AppManager.is_paused or UIManager.is_camera_import_open():
		velocity = Vector3.ZERO
		if is_instance_valid(avatar):
			avatar.set_motion(0.0, true)
		return

	var input_blocked: bool = UIManager.blocks_player_movement()
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump") and not input_blocked:
		velocity.y = jump_velocity
		if is_instance_valid(avatar):
			avatar.jumped()

	var input_direction: Vector2 = Vector2.ZERO
	if not input_blocked:
		input_direction = Input.get_vector(
			"move_left",
			"move_right",
			"move_forward",
			"move_backward"
		)
	var movement_direction: Vector3 = (transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)).normalized()
	if _pet_left > 0.0 and (movement_direction != Vector3.ZERO or not is_on_floor()):
		stop_petting()
	if movement_direction != Vector3.ZERO:
		velocity.x = movement_direction.x * move_speed
		velocity.z = movement_direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()
	if is_instance_valid(avatar):
		# The body turns towards where it walks, in the player's own space.
		var local_direction: Vector3 = Vector3(input_direction.x, 0.0, input_direction.y)
		avatar.set_motion(Vector2(velocity.x, velocity.z).length(), is_on_floor(), local_direction)
	_update_footsteps()


const FOOTSTEP_DISTANCE: float = 0.62
var _step_distance: float = 0.0
var _last_step_position: Vector3 = Vector3.INF


func _update_footsteps() -> void:
	if _last_step_position == Vector3.INF:
		_last_step_position = global_position
	var moved: Vector3 = global_position - _last_step_position
	_last_step_position = global_position
	if not is_on_floor():
		return
	_step_distance += Vector2(moved.x, moved.z).length()
	if _step_distance >= FOOTSTEP_DISTANCE:
		_step_distance = 0.0
		var surface: String = _floor_surface()
		AudioManager.play_effect(ProceduralAudio.footstep(-1, surface), AudioManager.SFX_BUS, "footstep", 0.2, randf_range(0.94, 1.06), -15.0 if surface == "floor" else -17.0)


## "grass" on the lawn and the land around the house, "floor" elsewhere.
func _floor_surface() -> String:
	for index: int in get_slide_collision_count():
		var collision: KinematicCollision3D = get_slide_collision(index)
		if collision.get_normal().y < 0.7:
			continue
		var collider: Object = collision.get_collider()
		if collider is Node:
			var node: Node = collider as Node
			var body_name: String = String(node.name)
			if node.is_in_group("villa_surrounding_land") or body_name.begins_with("Ground_") or body_name.begins_with("ParkGround"):
				return "grass"
			if body_name == "ParkPool" and global_position.y > -0.1:
				return "grass"
	return "floor"


func _rotate_view(event: InputEventMouseMotion) -> void:
	rotate_y(-event.relative.x * mouse_sensitivity)
	_look_pitch = clampf(
		_look_pitch - event.relative.y * mouse_sensitivity,
		deg_to_rad(-85.0),
		deg_to_rad(85.0)
	)
	camera.rotation.x = _look_pitch
