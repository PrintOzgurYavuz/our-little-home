extends Node3D
class_name FirstPersonHand

## The player's own arm and hand seen in first person while petting the dog
## (the body is only a shadow there, and the camera sits inside its head).
## A sleeve from below the right of the eyes to a hand that rests on the
## dog's head and strokes it back and forth. Coloured like the character's
## skin and top. Lives in world space (top_level) and follows the camera.

## Where the shoulder is, in the camera's space.
const SHOULDER: Vector3 = Vector3(0.3, -0.38, 0.08)
const REACH: float = 0.85
const SLEEVE_RADIUS: float = 0.036
const STROKE_LENGTH: float = 0.07
const STROKES_PER_SECOND: float = 1.1

var camera: Camera3D
var dog: Node3D
var _time: float = 0.0
var _sleeve: MeshInstance3D
var _cuff: MeshInstance3D
var _hand: Node3D


func _init(skin: Color = Color(0.93, 0.74, 0.62), sleeve: Color = Color(0.35, 0.45, 0.62)) -> void:
	name = "FirstPersonHand"
	top_level = true
	var skin_material: StandardMaterial3D = _material(skin)
	var sleeve_material: StandardMaterial3D = _material(sleeve)
	_sleeve = _part(CylinderMesh.new(), sleeve_material, self)
	(_sleeve.mesh as CylinderMesh).top_radius = SLEEVE_RADIUS
	(_sleeve.mesh as CylinderMesh).bottom_radius = SLEEVE_RADIUS * 1.35
	(_sleeve.mesh as CylinderMesh).height = 1.0
	_sleeve.name = "Sleeve"
	_cuff = _part(SphereMesh.new(), skin_material, self)
	(_cuff.mesh as SphereMesh).radius = SLEEVE_RADIUS * 0.9
	(_cuff.mesh as SphereMesh).height = SLEEVE_RADIUS * 1.8
	_cuff.name = "Wrist"
	# The hand: palm down, fingers forward (-Z), thumb to the left.
	_hand = Node3D.new()
	_hand.name = "Hand"
	add_child(_hand)
	var palm: MeshInstance3D = _part(SphereMesh.new(), skin_material, _hand)
	palm.name = "Palm"
	(palm.mesh as SphereMesh).radius = 0.05
	(palm.mesh as SphereMesh).height = 0.1
	palm.scale = Vector3(0.95, 0.4, 1.05)
	for k: int in 4:
		var finger: MeshInstance3D = _part(CapsuleMesh.new(), skin_material, _hand)
		finger.name = "Finger%d" % k
		(finger.mesh as CapsuleMesh).radius = 0.012
		(finger.mesh as CapsuleMesh).height = 0.075 - absf(k - 1.5) * 0.008
		finger.rotation = Vector3(PI / 2.0 + 0.25, 0.0, 0.0)
		finger.position = Vector3(-0.03 + k * 0.02, -0.008, -0.075)
	var thumb: MeshInstance3D = _part(CapsuleMesh.new(), skin_material, _hand)
	thumb.name = "Thumb"
	(thumb.mesh as CapsuleMesh).radius = 0.013
	(thumb.mesh as CapsuleMesh).height = 0.06
	thumb.rotation = Vector3(PI / 2.0, 0.9, 0.0)
	thumb.position = Vector3(-0.05, -0.008, -0.02)


func _process(delta: float) -> void:
	if not is_instance_valid(camera) or not is_instance_valid(dog):
		visible = false
		return
	_time += delta
	var shoulder: Vector3 = camera.global_transform * SHOULDER
	var target: Vector3 = _dog_head()
	var forward: Vector3 = target - shoulder
	forward.y = 0.0
	forward = forward.normalized() if forward.length() > 0.01 else -camera.global_basis.z
	# Stroke back and forth along the dog's head and neck, lifting a little.
	var phase: float = sin(_time * TAU * STROKES_PER_SECOND)
	# A little on the near side of the head top, so the hand is seen on it.
	target -= forward * 0.03
	var hand_at: Vector3 = target + forward * phase * STROKE_LENGTH + Vector3.UP * (0.015 + 0.015 * absf(phase))
	if shoulder.distance_to(hand_at) > REACH:
		hand_at = shoulder + (hand_at - shoulder).normalized() * REACH
	var wrist: Vector3 = hand_at - forward * 0.05 + Vector3.UP * 0.01
	_hand.global_transform = Transform3D(Basis.looking_at(forward, Vector3.UP), hand_at)
	_cuff.global_position = wrist
	var arm: Vector3 = wrist - shoulder
	var length: float = arm.length()
	if length < 0.01:
		return
	var up: Vector3 = arm / length
	var side: Vector3 = up.cross(Vector3.UP if absf(up.y) < 0.95 else Vector3.FORWARD).normalized()
	var basis: Basis = Basis(side, up, side.cross(up)).orthonormalized()
	_sleeve.global_transform = Transform3D(basis.scaled_local(Vector3(1.0, length, 1.0)), shoulder + arm / 2.0)


## Top of the dog's head: its Head bone, a little up.
func _dog_head() -> Vector3:
	if dog.has_method("head_position"):
		return dog.call("head_position")
	return dog.global_position + Vector3.UP * 0.5


static func _material(colour: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.8
	return material


static func _part(mesh: Mesh, material: Material, parent: Node3D) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part
