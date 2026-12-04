extends SubViewportContainer
class_name MenuBackdrop

## Live view of the house behind the main menu: the villa in its own 3D world,
## seen from a camera that slowly circles the garden at golden hour.

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")
const ENVIRONMENT: Environment = preload("res://scenes/main/world_environment.tres")
const ORBIT_CENTER: Vector3 = Vector3(8.75, 2.2, 6.25)
const ORBIT_RADIUS: float = 25.0
const ORBIT_HEIGHT: float = 7.5
const ORBIT_SPEED: float = 0.035

var _camera: Camera3D
var _angle: float = -2.2


func _ready() -> void:
	name = "MenuBackdrop"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viewport: SubViewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.handle_input_locally = false
	viewport.gui_disable_input = true
	add_child(viewport)
	var environment: WorldEnvironment = WorldEnvironment.new()
	environment.environment = ENVIRONMENT
	viewport.add_child(environment)
	viewport.add_child(HOUSE_SCENE.instantiate())
	_camera = Camera3D.new()
	_camera.fov = 55.0
	_camera.current = true
	viewport.add_child(_camera)
	_place_camera()
	# Soft dark wash so the menu text stays readable.
	var wash: ColorRect = ColorRect.new()
	wash.name = "Wash"
	wash.color = Color(0.05, 0.07, 0.06, 0.35)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_sibling.call_deferred(wash)


func _process(delta: float) -> void:
	_angle += delta * ORBIT_SPEED
	_place_camera()


func _place_camera() -> void:
	if _camera == null or not _camera.is_inside_tree():
		return
	var position: Vector3 = ORBIT_CENTER + Vector3(cos(_angle) * ORBIT_RADIUS, ORBIT_HEIGHT, sin(_angle) * ORBIT_RADIUS)
	# Aim a little to the left of the house so it sits on the right of the
	# screen, beside the menu panel instead of behind it.
	var right: Vector3 = (ORBIT_CENTER - position).cross(Vector3.UP).normalized()
	_camera.look_at_from_position(position, ORBIT_CENTER - right * 7.0, Vector3.UP)
