extends Node3D
class_name Avatar
## A small, cosy character built from simple rounded shapes, with joints at
## the shoulders, hips and neck so it can be animated in code (no skeleton).
## Two kinds: "female" and "male". The same node is meant for the player's
## own body and, later, for the partner seen in a shared home: the owner only
## calls set_motion() every frame (or apply_network_state() for a remote one).
## The character faces -Z and stands with its feet at y = 0, about 1.72 m tall.

const KINDS: PackedStringArray = ["female", "male"]
const DEFAULT_KIND: String = "female"
## Metres per full walk cycle (two steps).
const STRIDE: float = 1.25
## Walking speed that gives the full swing.
const FULL_SWING_SPEED: float = 4.5

const COLORS: Dictionary = {
	"female": {
		"skin": Color(0.93, 0.76, 0.64),
		"hair": Color(0.23, 0.14, 0.09),
		"top": Color(0.78, 0.52, 0.53),
		"bottom": Color(0.90, 0.84, 0.72),
		"legs": Color(0.93, 0.76, 0.64),
		"shoes": Color(0.36, 0.24, 0.18),
		"cheek": Color(0.95, 0.58, 0.56),
	},
	"male": {
		"skin": Color(0.90, 0.72, 0.58),
		"hair": Color(0.17, 0.12, 0.09),
		"top": Color(0.33, 0.43, 0.37),
		"bottom": Color(0.79, 0.71, 0.56),
		"legs": Color(0.79, 0.71, 0.56),
		"shoes": Color(0.30, 0.21, 0.16),
		"cheek": Color(0.92, 0.60, 0.55),
	},
}

static var _material_cache: Dictionary = {}

var kind: String = DEFAULT_KIND
## When true the meshes only cast shadows: the first-person body is not seen
## from inside but still throws its shadow on the floor.
var shadow_only: bool = false

var _root: Node3D
var _spine: Node3D
var _head: Node3D
var _arm_left: Node3D
var _arm_right: Node3D
var _leg_left: Node3D
var _leg_right: Node3D
var _eyes: Array[Node3D] = []
var _meshes: Array[MeshInstance3D] = []

var _walk_amount: float = 0.0
var _phase: float = 0.0
var _time: float = 0.0
var _airborne: float = 0.0
var _blink_timer: float = 3.0
var _blink_left: float = 0.0
var _speed: float = 0.0
var _on_floor: bool = true

# Remote smoothing (partner avatar).
var _remote_target_position: Vector3 = Vector3.INF
var _remote_target_yaw: float = 0.0


func _init(start_kind: String = DEFAULT_KIND) -> void:
	kind = start_kind if KINDS.has(start_kind) else DEFAULT_KIND


func _ready() -> void:
	if _root == null:
		build()


static func clean_kind(value: Variant) -> String:
	var text: String = str(value)
	return text if KINDS.has(text) else DEFAULT_KIND


## Rebuilds the body for a kind ("female" or "male").
func set_kind(next_kind: String) -> void:
	next_kind = clean_kind(next_kind)
	if next_kind == kind and _root != null:
		return
	kind = next_kind
	build()


func set_shadow_only(value: bool) -> void:
	shadow_only = value
	for mesh: MeshInstance3D in _meshes:
		mesh.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadow_only
			else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		)


## Called by the owner every frame with the horizontal speed in m/s.
func set_motion(horizontal_speed: float, on_floor: bool) -> void:
	_speed = maxf(horizontal_speed, 0.0)
	_on_floor = on_floor


## A small, plain state for sending over the network later:
## {kind, position [x, y, z], yaw, speed, on_floor}.
func get_network_state() -> Dictionary:
	var position_now: Vector3 = global_position
	return {
		"kind": kind,
		"position": [snappedf(position_now.x, 0.01), snappedf(position_now.y, 0.01), snappedf(position_now.z, 0.01)],
		"yaw": snappedf(global_rotation.y, 0.001),
		"speed": snappedf(_speed, 0.01),
		"on_floor": _on_floor,
	}


## Applies a state from get_network_state(); position and turn are smoothed
## in _process, so states may arrive a few times a second.
func apply_network_state(state: Dictionary) -> void:
	if state.has("kind"):
		set_kind(str(state["kind"]))
	var raw_position: Variant = state.get("position")
	if raw_position is Array and (raw_position as Array).size() == 3:
		var values: Array = raw_position
		var numbers: bool = true
		for value: Variant in values:
			numbers = numbers and (value is float or value is int)
		var next_position: Vector3 = Vector3(float(values[0]), float(values[1]), float(values[2])) if numbers else Vector3.INF
		if numbers and next_position.is_finite():
			if _remote_target_position == Vector3.INF:
				global_position = next_position
			_remote_target_position = next_position
	var yaw: Variant = state.get("yaw")
	if (yaw is float or yaw is int) and is_finite(float(yaw)):
		_remote_target_yaw = float(yaw)
	set_motion(float(state.get("speed", 0.0)) if (state.get("speed") is float or state.get("speed") is int) else 0.0, bool(state.get("on_floor", true)))


func build() -> void:
	if _root != null:
		_root.queue_free()
		remove_child(_root)
	_meshes.clear()
	_eyes.clear()
	var colors: Dictionary = COLORS[kind]
	var female: bool = kind == "female"
	_root = Node3D.new()
	_root.name = "Body"
	add_child(_root)

	# Legs hang from the hips.
	_leg_left = _joint(_root, "LegLeft", Vector3(-0.095, 0.88, 0.0))
	_leg_right = _joint(_root, "LegRight", Vector3(0.095, 0.88, 0.0))
	for leg: Node3D in [_leg_left, _leg_right]:
		var thigh_radius: float = 0.066 if female else 0.08
		_capsule(leg, "Leg", thigh_radius, 0.84, Vector3(0.0, -0.40, 0.0), colors["legs"])
		_box(leg, "Shoe", Vector3(0.11, 0.075, 0.23), Vector3(0.0, -0.83, -0.035), colors["shoes"])

	# Spine: hips to neck. Everything above the legs bobs with it.
	_spine = _joint(_root, "Spine", Vector3(0.0, 0.88, 0.0))
	if female:
		var skirt: MeshInstance3D = _cylinder(_spine, "Skirt", 0.165, 0.27, 0.40, Vector3(0.0, -0.13, 0.0), colors["bottom"])
		skirt.scale = Vector3(1.0, 1.0, 0.82)
		var torso: MeshInstance3D = _capsule(_spine, "Torso", 0.148, 0.60, Vector3(0.0, 0.30, 0.0), colors["top"])
		torso.scale = Vector3(1.0, 1.0, 0.78)
	else:
		var hips: MeshInstance3D = _cylinder(_spine, "Hips", 0.165, 0.175, 0.2, Vector3(0.0, -0.02, 0.0), colors["bottom"])
		hips.scale = Vector3(1.0, 1.0, 0.72)
		var torso_male: MeshInstance3D = _capsule(_spine, "Torso", 0.172, 0.6, Vector3(0.0, 0.31, 0.0), colors["top"])
		torso_male.scale = Vector3(1.0, 1.0, 0.72)
	_cylinder(_spine, "Neck", 0.05, 0.05, 0.12, Vector3(0.0, 0.60, 0.0), colors["skin"])

	# Arms hang from the shoulders.
	var shoulder_x: float = 0.19 if female else 0.218
	_arm_left = _joint(_spine, "ArmLeft", Vector3(-shoulder_x, 0.52, 0.0))
	_arm_right = _joint(_spine, "ArmRight", Vector3(shoulder_x, 0.52, 0.0))
	for arm: Node3D in [_arm_left, _arm_right]:
		_capsule(arm, "Sleeve", 0.046 if female else 0.054, 0.58, Vector3(0.0, -0.26, 0.0), colors["top"])
		_sphere(arm, "Hand", 0.045, Vector3(0.0, -0.565, 0.0), colors["skin"])

	# Head: a slightly large, round head keeps the look soft and friendly.
	_head = _joint(_spine, "Head", Vector3(0.0, 0.64, 0.0))
	_sphere(_head, "Face", 0.135, Vector3(0.0, 0.115, 0.0), colors["skin"])
	_box(_head, "Mouth", Vector3(0.032, 0.007, 0.01), Vector3(0.0, 0.06, -0.128), Color(0.62, 0.32, 0.32))
	for side: float in [-1.0, 1.0]:
		var eye: MeshInstance3D = _sphere(_head, "Eye", 0.017, Vector3(0.047 * side, 0.125, -0.121), Color(0.12, 0.09, 0.08))
		_eyes.append(eye)
		var cheek: MeshInstance3D = _sphere(_head, "Cheek", 0.024, Vector3(0.076 * side, 0.085, -0.108), colors["cheek"])
		cheek.scale = Vector3(1.0, 0.6, 0.45)
		_sphere(_head, "Ear", 0.026, Vector3(0.133 * side, 0.105, 0.0), colors["skin"]).scale = Vector3(0.5, 1.0, 0.8)
	_build_hair(colors["hair"], female)
	set_shadow_only(shadow_only)


func _build_hair(color: Color, female: bool) -> void:
	var cap: MeshInstance3D = _sphere(_head, "HairCap", 0.145, Vector3(0.0, 0.13, 0.014), color, true)
	cap.rotation.x = deg_to_rad(-7.0)
	var back: MeshInstance3D = _sphere(_head, "HairBack", 0.139, Vector3(0.0, 0.105, 0.03), color)
	back.scale = Vector3(1.0, 1.0, 0.95)
	if female:
		# Long hair down the back and two locks framing the face.
		var long_hair: MeshInstance3D = _capsule(_head, "HairLong", 0.125, 0.46, Vector3(0.0, -0.04, 0.07), color)
		long_hair.scale = Vector3(1.08, 1.0, 0.55)
		for side: float in [-1.0, 1.0]:
			var lock: MeshInstance3D = _capsule(_head, "HairLock", 0.04, 0.3, Vector3(0.124 * side, 0.03, -0.03), color)
			lock.rotation.z = deg_to_rad(-6.0 * side)
		var fringe: MeshInstance3D = _sphere(_head, "Fringe", 0.07, Vector3(0.05, 0.195, -0.1), color)
		fringe.scale = Vector3(1.4, 0.55, 0.6)
		fringe.rotation.z = deg_to_rad(18.0)
	else:
		# Short hair with a soft quiff.
		var quiff: MeshInstance3D = _sphere(_head, "Quiff", 0.06, Vector3(-0.025, 0.2, -0.1), color)
		quiff.scale = Vector3(1.6, 0.5, 0.7)
		quiff.rotation.z = deg_to_rad(10.0)
		for side: float in [-1.0, 1.0]:
			var side_hair: MeshInstance3D = _sphere(_head, "HairSide", 0.05, Vector3(0.118 * side, 0.15, 0.01), color)
			side_hair.scale = Vector3(0.5, 1.0, 1.4)


func _process(delta: float) -> void:
	if _root == null:
		return
	if _remote_target_position != Vector3.INF:
		global_position = global_position.lerp(_remote_target_position, clampf(delta * 10.0, 0.0, 1.0))
		global_rotation.y = lerp_angle(global_rotation.y, _remote_target_yaw, clampf(delta * 10.0, 0.0, 1.0))
	_time += delta
	var target_walk: float = clampf(_speed / FULL_SWING_SPEED, 0.0, 1.0) if _on_floor else 0.0
	_walk_amount = move_toward(_walk_amount, target_walk, delta * 5.0)
	_airborne = move_toward(_airborne, 0.0 if _on_floor else 1.0, delta * 6.0)
	if _speed > 0.05 and _on_floor:
		_phase = fmod(_phase + delta * _speed / STRIDE * TAU, TAU)
	elif _walk_amount < 0.02:
		_phase = move_toward(_phase, 0.0 if _phase < PI else TAU, delta * 4.0)

	var swing: float = sin(_phase)
	var leg_angle: float = swing * 0.55 * _walk_amount
	_leg_left.rotation.x = leg_angle + _airborne * 0.35
	_leg_right.rotation.x = -leg_angle - _airborne * 0.15
	var breathing: float = sin(_time * 1.7)
	var arm_angle: float = swing * 0.45 * _walk_amount
	var idle_sway: float = breathing * 0.025 * (1.0 - _walk_amount)
	_arm_left.rotation = Vector3(-arm_angle + idle_sway - _airborne * 0.5, 0.0, -0.035 - _airborne * 0.5)
	_arm_right.rotation = Vector3(arm_angle + idle_sway - _airborne * 0.5, 0.0, 0.035 + _airborne * 0.5)
	var bob: float = absf(cos(_phase)) * 0.035 * _walk_amount
	_spine.position.y = 0.88 + bob - 0.015 * _walk_amount
	_spine.scale = Vector3(1.0, 1.0 + breathing * 0.008, 1.0)
	_spine.rotation = Vector3(-0.05 * _walk_amount, swing * 0.06 * _walk_amount, 0.0)
	_head.rotation = Vector3(0.0, sin(_time * 0.37) * 0.12 * (1.0 - _walk_amount), sin(_time * 0.53) * 0.03)

	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(2.5, 5.5)
		_blink_left = 0.12
	_blink_left = maxf(_blink_left - delta, 0.0)
	var eye_height: float = 0.15 if _blink_left > 0.0 else 1.0
	for eye: Node3D in _eyes:
		eye.scale = Vector3(1.0, eye_height, 0.6)


# --- Building helpers ---------------------------------------------------------

func _joint(parent: Node3D, joint_name: String, at: Vector3) -> Node3D:
	var joint: Node3D = Node3D.new()
	joint.name = joint_name
	joint.position = at
	parent.add_child(joint)
	return joint


func _capsule(parent: Node3D, part_name: String, radius: float, height: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh: CapsuleMesh = CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	mesh.radial_segments = 16
	mesh.rings = 6
	return _part(parent, part_name, mesh, at, color)


func _sphere(parent: Node3D, part_name: String, radius: float, at: Vector3, color: Color, hemisphere: bool = false) -> MeshInstance3D:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius if hemisphere else radius * 2.0
	mesh.is_hemisphere = hemisphere
	mesh.radial_segments = 16
	mesh.rings = 8
	return _part(parent, part_name, mesh, at, color)


func _cylinder(parent: Node3D, part_name: String, top: float, bottom: float, height: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 1
	return _part(parent, part_name, mesh, at, color)


func _box(parent: Node3D, part_name: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return _part(parent, part_name, mesh, at, color)


func _part(parent: Node3D, part_name: String, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)
	_meshes.append(instance)
	return instance


static func _material(color: Color) -> StandardMaterial3D:
	var key: String = color.to_html(false)
	if _material_cache.has(key):
		return _material_cache[key]
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	material.metallic_specular = 0.25
	_material_cache[key] = material
	return material
