extends Camera3D
class_name DesignCamera
## The Home Studio's orbit camera: it circles a point in the room at a
## three-quarter angle. Right drag orbits, the wheel zooms, middle drag pans.
## Limits keep it above the floor, out of the room's middle, and its target
## inside the room, so the view never gets lost or upside down.

const MIN_PITCH: float = deg_to_rad(18.0)
const MAX_PITCH: float = deg_to_rad(82.0)
const ORBIT_SPEED: float = 0.006
const ZOOM_STEP: float = 1.12
const SMOOTHING: float = 12.0

var yaw: float = deg_to_rad(35.0)
var pitch: float = deg_to_rad(48.0)
var distance: float = 10.0
var target: Vector3 = Vector3.ZERO
var min_distance: float = 2.5
var max_distance: float = 20.0
## The target stays inside this box (world X/Z rectangle and Y range).
var bounds: Rect2 = Rect2(-100.0, -100.0, 200.0, 200.0)
var target_low: float = 0.0
var target_high: float = 3.0

var _shown_yaw: float = 0.0
var _shown_pitch: float = 0.0
var _shown_distance: float = 10.0
var _shown_target: Vector3 = Vector3.ZERO


func _init() -> void:
	name = "DesignCamera"
	fov = 50.0
	near = 0.05
	far = 300.0


## Frames a room: the whole room in view from a three-quarter angle. With
## glide the camera flies there (a garden area zooming in) instead of jumping.
func frame_room(rect: Rect2, floor_y: float, height: float, outdoor: bool, view_yaw: float = deg_to_rad(35.0), glide: bool = false) -> void:
	bounds = rect.grow(1.0)
	target_low = floor_y
	target_high = floor_y + height
	var size: float = maxf(rect.size.x, rect.size.y)
	min_distance = 2.0
	max_distance = maxf(size * 2.4, 8.0)
	target = Vector3(rect.get_center().x, floor_y + (0.4 if outdoor else 0.6), rect.get_center().y)
	yaw = view_yaw
	pitch = deg_to_rad(40.0 if outdoor else 52.0)
	# Far enough that the room's diagonal fits the view.
	var diagonal: float = rect.size.length()
	distance = clampf(diagonal * 0.5 / tan(deg_to_rad(fov) * 0.5) * 1.05, min_distance, max_distance)
	if not glide:
		snap()


func snap() -> void:
	_shown_yaw = yaw
	_shown_pitch = pitch
	_shown_distance = distance
	_shown_target = target
	_apply()


func orbit(relative: Vector2) -> void:
	yaw -= relative.x * ORBIT_SPEED
	pitch = clampf(pitch + relative.y * ORBIT_SPEED, MIN_PITCH, MAX_PITCH)


func zoom(steps: float) -> void:
	distance = clampf(distance * pow(ZOOM_STEP, steps), min_distance, max_distance)


## Moves the target along the floor, in screen directions.
func pan(relative: Vector2) -> void:
	var scale_now: float = distance * 0.0016
	var right: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw))
	var forward: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
	target += (-right * relative.x + forward * relative.y) * scale_now
	_clamp_target()


func _clamp_target() -> void:
	target.x = clampf(target.x, bounds.position.x, bounds.end.x)
	target.z = clampf(target.z, bounds.position.y, bounds.end.y)
	target.y = clampf(target.y, target_low, target_high)


func _process(delta: float) -> void:
	var weight: float = clampf(delta * SMOOTHING, 0.0, 1.0)
	_shown_yaw = lerp_angle(_shown_yaw, yaw, weight)
	_shown_pitch = lerpf(_shown_pitch, pitch, weight)
	_shown_distance = lerpf(_shown_distance, distance, weight)
	_shown_target = _shown_target.lerp(target, weight)
	_apply()


func _apply() -> void:
	var offset: Vector3 = Vector3(
		sin(_shown_yaw) * cos(_shown_pitch),
		sin(_shown_pitch),
		cos(_shown_yaw) * cos(_shown_pitch)
	) * _shown_distance
	global_position = _shown_target + offset
	look_at(_shown_target, Vector3.UP)
