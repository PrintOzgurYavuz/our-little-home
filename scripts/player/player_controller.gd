extends CharacterBody3D
class_name PlayerController

@export var move_speed: float = 4.5
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var camera: Camera3D = $Camera3D
@onready var photo_carry_controller: PhotoCarryController = $Camera3D/PhotoCarryController

var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _look_pitch: float = 0.0


func _ready() -> void:
	add_to_group("player")
	mouse_sensitivity = SaveManager.get_setting_float("mouse_sensitivity", mouse_sensitivity)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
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
		return

	var input_blocked: bool = UIManager.blocks_player_movement()
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump") and not input_blocked:
		velocity.y = jump_velocity

	var input_direction: Vector2 = Vector2.ZERO
	if not input_blocked:
		input_direction = Input.get_vector(
			"move_left",
			"move_right",
			"move_forward",
			"move_backward"
		)
	var movement_direction: Vector3 = (transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)).normalized()
	if movement_direction != Vector3.ZERO:
		velocity.x = movement_direction.x * move_speed
		velocity.z = movement_direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()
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
