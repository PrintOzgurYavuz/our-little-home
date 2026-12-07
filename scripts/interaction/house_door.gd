extends Interactable
class_name HouseDoor

## A hinged door leaf. Interacting swings it open or shut with an eased
## animation. The node itself is the leaf; its parent is the hinge pivot,
## whose local +X runs along the closed leaf from the hinge.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const OPEN_ANGLE: float = deg_to_rad(92.0)
const SWING_SECONDS: float = 0.7
const LEAF_THICKNESS: float = 0.045

var door_id: String = ""
var is_open: bool = false
## +1 or -1: which way the leaf turns to open (into the chosen room).
var swing_sign: float = 1.0
var _tween: Tween


func setup(id: String, width: float, height: float, open_sign: float, start_open: bool, material_name: String) -> void:
	door_id = id
	swing_sign = open_sign
	display_name = "Door"
	collision_layer = 3
	collision_mask = 0
	add_to_group("house_doors")
	position = Vector3(width / 2.0, height / 2.0, 0.0)
	_build(width, height, material_name)
	is_open = start_open
	_apply_angle(OPEN_ANGLE * swing_sign if start_open else 0.0)
	_update_prompt()


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	set_open(not is_open)


func set_open(open: bool, animate: bool = true) -> void:
	is_open = open
	_update_prompt()
	var target: float = OPEN_ANGLE * swing_sign if open else 0.0
	if _tween != null:
		_tween.kill()
	var hinge: Node3D = get_parent() as Node3D
	if hinge == null:
		return
	if not animate or not is_inside_tree():
		_apply_angle(target)
		return
	AudioManager.play_effect(SoundLibrary.door(open), AudioManager.SFX_BUS, "door", 0.05, randf_range(0.95, 1.05), -8.0)
	_tween = create_tween()
	_tween.tween_method(_apply_angle, _current_angle(), target, SWING_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _current_angle() -> float:
	var hinge: Node3D = get_parent() as Node3D
	return float(hinge.get_meta("swing", 0.0)) if hinge != null else 0.0


func _apply_angle(angle: float) -> void:
	var hinge: Node3D = get_parent() as Node3D
	if hinge == null:
		set_meta("pending_angle", angle)
		return
	var base_yaw: float = float(hinge.get_meta("base_yaw", hinge.rotation.y))
	hinge.set_meta("base_yaw", base_yaw)
	hinge.set_meta("swing", angle)
	hinge.rotation.y = base_yaw + angle


func _update_prompt() -> void:
	interaction_prompt = "Close the door" if is_open else "Open the door"


func _build(width: float, height: float, material_name: String) -> void:
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(width, height, LEAF_THICKNESS)
	shape.shape = box
	add_child(shape)
	_box("Leaf", Vector3.ZERO, Vector3(width, height, LEAF_THICKNESS), material_name)
	# Two raised panels on each face, like a classic painted interior door.
	for face: float in [-1.0, 1.0]:
		var z: float = face * (LEAF_THICKNESS / 2.0 + 0.004)
		var panel_width: float = width - 0.22
		_box("PanelHigh", Vector3(0.0, height * 0.2, z), Vector3(panel_width, height * 0.44, 0.008), material_name)
		_box("PanelLow", Vector3(0.0, -height * 0.28, z), Vector3(panel_width, height * 0.3, 0.008), material_name)
		# Lever handle and round rose near the free edge.
		var handle_x: float = width / 2.0 - 0.09
		var rose: MeshInstance3D = MeshInstance3D.new()
		rose.name = "HandleRose"
		var rose_mesh: CylinderMesh = CylinderMesh.new()
		rose_mesh.top_radius = 0.028
		rose_mesh.bottom_radius = 0.028
		rose_mesh.height = 0.012
		rose.mesh = rose_mesh
		rose.material_override = HOUSE_MATERIALS.get_material("brass")
		rose.rotation.x = PI / 2.0
		rose.position = Vector3(handle_x, -0.08, face * (LEAF_THICKNESS / 2.0 + 0.006))
		add_child(rose)
		_box("Handle", Vector3(handle_x - 0.05, -0.08, face * (LEAF_THICKNESS / 2.0 + 0.04)), Vector3(0.12, 0.02, 0.02), "brass")
		_box("HandleNeck", Vector3(handle_x, -0.08, face * (LEAF_THICKNESS / 2.0 + 0.022)), Vector3(0.02, 0.02, 0.036), "brass")
	# Hinges on the hinge edge.
	for y: float in [height * 0.38, -height * 0.38]:
		_box("Hinge", Vector3(-width / 2.0 + 0.005, y, 0.0), Vector3(0.012, 0.09, LEAF_THICKNESS + 0.006), "brass")


func _box(part_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	add_child(mesh_node)
