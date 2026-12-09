extends SkeletonModifier3D
class_name HeadTurn
## Turns the head towards a point after the animation has posed the body,
## within what a neck can do: the head turns about its own neck axis (so it
## works sitting up or lying down) and nods a little, never further than
## MAX_YAW / MAX_PITCH. With no target it eases back to the animation.

const BONE: String = "Head"
const MAX_YAW: float = deg_to_rad(65.0)
const MAX_PITCH: float = deg_to_rad(28.0)
const EASE: float = 6.0

## The point to look at (world), or Vector3.INF for none.
var target: Vector3 = Vector3.INF
## The way the face looks, in the head bone's own space (set by Avatar from
## the rest pose and the body's forward).
var face_axis: Vector3 = Vector3(0.0, 0.0, 1.0)
## Limits for this pose (lying down turns less).
var yaw_limit: float = MAX_YAW
var pitch_limit: float = MAX_PITCH

var _yaw: float = 0.0
var _pitch: float = 0.0


func _process_modification_with_delta(delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null:
		return
	var bone: int = skeleton.find_bone(BONE)
	if bone < 0:
		return
	var pose: Transform3D = skeleton.get_bone_global_pose(bone)
	var axis: Vector3 = pose.basis.y.normalized()
	var face: Vector3 = (pose.basis * face_axis)
	face = (face - axis * face.dot(axis)).normalized()
	var want_yaw: float = 0.0
	var want_pitch: float = 0.0
	if target.is_finite() and face.length_squared() > 0.5:
		var local_target: Vector3 = skeleton.global_transform.affine_inverse() * target
		var to_target: Vector3 = (local_target - pose.origin).normalized()
		var flat: Vector3 = to_target - axis * to_target.dot(axis)
		if flat.length_squared() > 0.0001:
			flat = flat.normalized()
			want_yaw = clampf(face.signed_angle_to(flat, axis), -yaw_limit, yaw_limit)
			# Looking behind: rather than snapping across, keep to the limit.
			want_pitch = clampf(asin(clampf(to_target.dot(axis), -1.0, 1.0)), -pitch_limit, pitch_limit)
	var step: float = clampf(delta * EASE, 0.0, 1.0)
	_yaw = lerpf(_yaw, want_yaw, step)
	_pitch = lerpf(_pitch, want_pitch, step)
	if absf(_yaw) < 0.0005 and absf(_pitch) < 0.0005:
		return
	var turned: Basis = Basis(axis, _yaw) * pose.basis
	var side: Vector3 = axis.cross(Basis(axis, _yaw) * face).normalized()
	if side.length_squared() > 0.5:
		turned = Basis(side, -_pitch) * turned
	skeleton.set_bone_global_pose(bone, Transform3D(turned.orthonormalized(), pose.origin))
