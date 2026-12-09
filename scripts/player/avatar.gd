extends Node3D
class_name Avatar
## The player's character, made in Blender (assets/blender/scripts/build_characters.py)
## with a skeleton and eight animations: Idle, Walk, Run, HoldIdle, HoldWalk,
## HoldRun, and Jump / HoldJump (played once while in the air). Twelve kinds (KINDS): "female" (assets/characters/woman.glb),
## "male" (man.glb) and seven more with different skin tones, hair and
## faces (amara.glb, kwame.glb ...). The same node is meant for the partner seen in a shared home
## later: the owner calls set_motion() every frame (or apply_network_state()
## for a remote one).
##
## The node faces -Z with its feet at y = 0. The body inside turns towards
## the direction of movement (set_motion's direction), and the animation
## plays at a speed that matches how fast it moves, so feet do not slide.

## "custom" is the player's own character from the character creator
## (CharacterLook): one of two base models with the saved look applied.
## A foot touched the ground in a walk or run cycle ("L" or "R"); the
## owner plays the footstep sound on it, so sound and step match.
signal footstep(foot: String)

const KINDS: PackedStringArray = ["female", "male", "amara", "kwame", "mei", "kenji", "priya", "omar", "mateo", "freya", "sofie", "lukas", "custom"]
const CUSTOM_KIND: String = "custom"
const DEFAULT_KIND: String = "female"
const SCENES: Dictionary = {
	"female": "res://assets/characters/woman.glb",
	"male": "res://assets/characters/man.glb",
	"amara": "res://assets/characters/amara.glb",
	"kwame": "res://assets/characters/kwame.glb",
	"mei": "res://assets/characters/mei.glb",
	"kenji": "res://assets/characters/kenji.glb",
	"priya": "res://assets/characters/priya.glb",
	"omar": "res://assets/characters/omar.glb",
	"mateo": "res://assets/characters/mateo.glb",
	"freya": "res://assets/characters/freya.glb",
	"sofie": "res://assets/characters/sofie.glb",
	"lukas": "res://assets/characters/lukas.glb",
	"custom": "res://assets/characters/creator/creator_woman.glb",
}
## The body frame of each ready-made character: the animations come from
## the frame's shared set (HumanAnimations). "custom" uses its look's frame.
const FRAMES: Dictionary = {
	"female": "woman", "male": "man", "amara": "woman", "kwame": "man", "mei": "woman",
	"kenji": "man", "priya": "woman", "omar": "man", "mateo": "man", "freya": "woman",
	"sofie": "woman", "lukas": "man", "custom": "woman",
}
## Actions that play while standing still (set_action): Pet crouches and
## strokes the dog in front; Sit, SitGround and Lie are in the set as well.
## The neighbours' chores loop the same way: Water, Sweep, Talk, Wave,
## Phone and SitRead (see build_characters.py, chore_pose).
const ACTIONS: PackedStringArray = ["Pet", "Sit", "SitGround", "Lie", "Recline", "Water", "Sweep", "Talk", "Wave", "Phone", "SitRead"]
## Ways of walking other than the plain walk (set walk_style): Push walks
## behind a lawn mower, with the same stride as Walk.
const WALK_STYLES: PackedStringArray = ["Push"]
## What the chooser shows under each character.
const LABELS: Dictionary = {
	"female": "Woman", "male": "Man", "amara": "Amara", "kwame": "Kwame", "mei": "Mei",
	"kenji": "Kenji", "priya": "Priya", "omar": "Omar", "mateo": "Mateo",
	"freya": "Freya", "sofie": "Sofie", "lukas": "Lukas", "custom": "Your own",
}
## Metres covered by one cycle of each animation at speed_scale 1
## (see build_characters.py).
const WALK_STRIDE: float = 1.4
const WALK_CYCLE: float = 1.0
const RUN_STRIDE: float = 3.6
const RUN_CYCLE: float = 19.0 / 24.0
## Below this speed the character walks, above it runs.
const RUN_FROM_SPEED: float = 2.6
const BLEND_TIME: float = 0.22
## Animations played once (the rest loop).
const ONE_SHOT: PackedStringArray = ["Jump", "HoldJump"]
## Off the floor this long counts as a jump or a fall (shorter gaps, such
## as a step down a stair, keep walking).
const AIR_DELAY: float = 0.12
const JUMP_BLEND_TIME: float = 0.08
const LAND_BLEND_TIME: float = 0.14
const TURN_SPEED: float = 10.0
## Animations whose cycle has a left footfall at its start and a right one
## halfway (build_characters.py: the left leg is fully forward at t = 0).
const STEP_ANIMATIONS: PackedStringArray = ["Walk", "Run", "HoldWalk", "HoldRun", "Push"]
## The heel lands a moment after the leg is fully forward.
const STEP_PHASE_OFFSET: float = 0.03

var kind: String = DEFAULT_KIND
## When true the meshes only cast shadows: the first-person body is not seen
## from inside but still throws its shadow on the floor.
var shadow_only: bool = false
var holding: bool = false
## The look used when kind is "custom". While use_saved_look is true (the
## player's own character) it is read from SaveManager on every build; a
## partner's avatar gets its look from set_look().
var look: Dictionary = {}
var use_saved_look: bool = true
## The action playing while standing still ("" for none). Walking ends it.
var action: String = ""
## "" for the plain walk, or one of WALK_STYLES while walking slowly.
var walk_style: String = ""

var _model: Node3D
var _player: AnimationPlayer
var _skeleton: Skeleton3D
var _meshes: Array[MeshInstance3D] = []
var _speed: float = 0.0
var _on_floor: bool = true
var _facing: float = 0.0
var _target_facing: float = 0.0
var _current_animation: String = ""
var _air_time: float = 0.0
var _jumping: bool = false
var _last_step_phase: float = -1.0
## Turns the head towards a point after the animation (HeadTurn).
var _head_turn: HeadTurn
var _look_target: Vector3 = Vector3.INF

# Remote smoothing (partner avatar).
var _remote_target_position: Vector3 = Vector3.INF
var _remote_target_yaw: float = 0.0


func _init(start_kind: String = DEFAULT_KIND, start_look: Dictionary = {}) -> void:
	kind = start_kind if KINDS.has(start_kind) else DEFAULT_KIND
	if not start_look.is_empty():
		use_saved_look = false
		look = CharacterLook.clean(start_look)


func _ready() -> void:
	if _model == null:
		build()


static func clean_kind(value: Variant) -> String:
	var text: String = str(value)
	return text if KINDS.has(text) else DEFAULT_KIND


func set_kind(next_kind: String) -> void:
	next_kind = clean_kind(next_kind)
	# The player's own character is rebuilt even when the kind stays "custom":
	# the saved look may have changed.
	if next_kind == kind and _model != null and not (kind == CUSTOM_KIND and use_saved_look):
		return
	kind = next_kind
	build()


## Sets the look of a "custom" character (a partner's, or the creator's
## preview) and stops reading the saved one. A new body frame rebuilds the
## model; anything else is applied in place.
func set_look(next_look: Dictionary) -> void:
	var cleaned: Dictionary = CharacterLook.clean(next_look)
	var frame_changed: bool = str(cleaned["frame"]) != str(look.get("frame", ""))
	use_saved_look = false
	look = cleaned
	if kind != CUSTOM_KIND:
		return
	if _model == null or frame_changed:
		build()
	else:
		var instance: Node3D = _model.get_node_or_null("Model") as Node3D
		if instance != null:
			CharacterLook.apply(instance, look)


func set_shadow_only(value: bool) -> void:
	shadow_only = value
	for mesh: MeshInstance3D in _meshes:
		mesh.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadow_only
			else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		)


## The colour of the body's material `material_name` ("skin", "top"), as
## recoloured for a created character; `fallback` when it has none.
func surface_colour(material_name: String, fallback: Color) -> Color:
	for mesh_instance: MeshInstance3D in _meshes:
		if mesh_instance.mesh == null:
			continue
		for surface: int in mesh_instance.mesh.get_surface_count():
			var base: Material = mesh_instance.mesh.surface_get_material(surface)
			if base == null or CharacterLook.colour_key(base) != material_name:
				continue
			var material: BaseMaterial3D = mesh_instance.get_surface_override_material(surface) as BaseMaterial3D
			if material == null:
				material = base as BaseMaterial3D
			if material != null:
				return material.albedo_color
	return fallback


## Called by the owner every frame. horizontal_speed in m/s; direction is the
## way the body should face, in this node's own space (Vector3.ZERO keeps
## the last facing). When holding something the body faces forward.
func set_motion(horizontal_speed: float, on_floor: bool, direction: Vector3 = Vector3.ZERO) -> void:
	_speed = maxf(horizontal_speed, 0.0)
	_on_floor = on_floor
	if holding:
		_target_facing = 0.0
	elif direction.length_squared() > 0.0001 and _speed > 0.1:
		_target_facing = atan2(-direction.x, -direction.z)


## Turns the body towards a direction (this node's own space) while standing.
func face(direction: Vector3) -> void:
	if direction.length_squared() > 0.0001 and not holding:
		_target_facing = atan2(-direction.x, -direction.z)


## Turns the body at once (sitting down on a seat).
func face_now(direction: Vector3) -> void:
	if direction.length_squared() > 0.0001:
		_target_facing = atan2(-direction.x, -direction.z)
		_facing = _target_facing
		if _model != null:
			_model.rotation.y = _facing


## Turns the head (only the head, within what a neck allows) towards a
## point in the world; Vector3.INF looks ahead again.
func look_at_point(point: Vector3) -> void:
	_look_target = point
	if _head_turn != null:
		_head_turn.target = point
		var lying: bool = action == "Lie" or action == "Recline"
		_head_turn.yaw_limit = deg_to_rad(40.0) if lying else HeadTurn.MAX_YAW
		_head_turn.pitch_limit = deg_to_rad(15.0) if lying else HeadTurn.MAX_PITCH


func _add_head_turn() -> void:
	_head_turn = null
	if _skeleton == null or _skeleton.find_bone(HeadTurn.BONE) < 0:
		return
	_head_turn = HeadTurn.new()
	_head_turn.name = "HeadTurn"
	_skeleton.add_child(_head_turn)
	# The face looks where the body faces in the rest pose: the model's
	# forward (-Z of _model) seen from the head bone.
	var bone: int = _skeleton.find_bone(HeadTurn.BONE)
	var skeleton_basis: Basis = Basis.IDENTITY
	var node: Node = _skeleton
	while node != null and node != _model:
		if node is Node3D:
			skeleton_basis = (node as Node3D).transform.basis * skeleton_basis
		node = node.get_parent()
	var forward_skeleton: Vector3 = skeleton_basis.inverse() * Vector3(0.0, 0.0, -1.0)
	var rest: Transform3D = _skeleton.get_bone_global_rest(bone)
	_head_turn.face_axis = (rest.basis.inverse() * forward_skeleton).normalized()
	_head_turn.target = _look_target


## Starts or stops an action (one of ACTIONS, or "" to stop). Moving or
## jumping stops it too.
func set_action(next_action: String) -> void:
	action = next_action if ACTIONS.has(next_action) else ""
	_update_animation(false)


## The owner took off: the jump animation starts at once instead of after
## AIR_DELAY.
func jumped() -> void:
	_on_floor = false
	_jumping = true
	_air_time = AIR_DELAY


## Shows the "holding a photo" arms.
func set_holding(value: bool) -> void:
	holding = value
	if holding:
		_target_facing = 0.0


## Where a bone of the skeleton is now, in world space (Vector3.INF when
## the model has no such bone). Used to put things in the hands.
func bone_position(bone_name: String) -> Vector3:
	if _skeleton == null:
		return Vector3.INF
	var bone: int = _skeleton.find_bone(bone_name)
	if bone < 0:
		return Vector3.INF
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(bone).origin


## The turning body (faces -Z): things carried in front go under it.
func get_body() -> Node3D:
	return _model


func get_facing() -> float:
	return _facing


## Where a held photo goes: between the hands, in world space. The photo's
## front (+Z) faces the character, as if looking at it.
func get_hold_transform() -> Transform3D:
	var basis_now: Basis = _model.global_transform.basis.orthonormalized() if _model != null else global_transform.basis
	var point: Vector3 = global_position + basis_now * Vector3(0.0, 1.2, -0.3)
	if _skeleton != null:
		var left: int = _skeleton.find_bone("Hand.L")
		var right: int = _skeleton.find_bone("Hand.R")
		if left >= 0 and right >= 0:
			var a: Vector3 = _skeleton.global_transform * _skeleton.get_bone_global_pose(left).origin
			var b: Vector3 = _skeleton.global_transform * _skeleton.get_bone_global_pose(right).origin
			point = (a + b) * 0.5 + basis_now * Vector3(0.0, 0.06, -0.05)
	var photo_basis: Basis = basis_now * Basis(Vector3.RIGHT, deg_to_rad(-20.0))
	return Transform3D(photo_basis, point)


## A small, plain state for sending over the network later.
func get_network_state() -> Dictionary:
	var position_now: Vector3 = global_position
	return {
		"kind": kind,
		"position": [snappedf(position_now.x, 0.01), snappedf(position_now.y, 0.01), snappedf(position_now.z, 0.01)],
		"yaw": snappedf(global_rotation.y, 0.001),
		"facing": snappedf(_target_facing, 0.01),
		"speed": snappedf(_speed, 0.01),
		"on_floor": _on_floor,
		"holding": holding,
		"action": action,
	}


## Applies a state from get_network_state(); position and turn are smoothed
## in _process, so a few states a second are enough. Broken values are ignored.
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
	var facing: Variant = state.get("facing")
	if (facing is float or facing is int) and is_finite(float(facing)):
		_target_facing = float(facing)
	if state.get("holding") is bool:
		set_holding(bool(state["holding"]))
	if state.has("action"):
		action = str(state["action"]) if ACTIONS.has(str(state["action"])) else ""
	var speed: Variant = state.get("speed", 0.0)
	_speed = maxf(float(speed), 0.0) if (speed is float or speed is int) and is_finite(float(speed)) else 0.0
	_on_floor = bool(state["on_floor"]) if state.get("on_floor") is bool else true


func build() -> void:
	if _model != null:
		remove_child(_model)
		_model.queue_free()
	_meshes.clear()
	_current_animation = ""
	_skeleton = null
	_player = null
	_model = Node3D.new()
	_model.name = "Body"
	add_child(_model)
	_model.rotation.y = _facing
	var path: String = SCENES[kind]
	var frame: String = str(FRAMES.get(kind, "woman"))
	if kind == CUSTOM_KIND:
		if use_saved_look:
			look = SaveManager.get_custom_look()
		look = CharacterLook.clean(look)
		frame = str(look["frame"])
		path = CharacterLook.scene_path(frame)
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		push_error("Character model '%s' is missing." % path)
		return
	var instance: Node3D = scene.instantiate() as Node3D
	instance.name = "Model"
	# The Blender model faces +Z in Godot; turn it to face -Z like the player.
	instance.rotation.y = PI
	_model.add_child(instance)
	if kind == CUSTOM_KIND:
		CharacterLook.apply(instance, look)
	for node: Node in instance.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(node as MeshInstance3D)
	var skeletons: Array[Node] = instance.find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		_skeleton = skeletons.front() as Skeleton3D
	_add_head_turn()
	_player = HumanAnimations.attach(instance, frame)
	if _player != null:
		_update_animation(true)
	set_shadow_only(shadow_only)


func get_animation_name() -> String:
	return _current_animation


func get_animation_speed() -> float:
	return _player.speed_scale if _player != null else 0.0


func _process(delta: float) -> void:
	if _model == null:
		return
	if _remote_target_position != Vector3.INF:
		global_position = global_position.lerp(_remote_target_position, clampf(delta * 10.0, 0.0, 1.0))
		global_rotation.y = lerp_angle(global_rotation.y, _remote_target_yaw, clampf(delta * 10.0, 0.0, 1.0))
	_facing = lerp_angle(_facing, _target_facing, clampf(delta * TURN_SPEED, 0.0, 1.0))
	_model.rotation.y = _facing
	if _on_floor:
		_air_time = 0.0
		_jumping = false
	else:
		_air_time += delta
	_update_animation(false)
	_emit_footsteps()


func _emit_footsteps() -> void:
	if _player == null or not _on_floor or not STEP_ANIMATIONS.has(_current_animation):
		_last_step_phase = -1.0
		return
	var length: float = _player.current_animation_length
	if length <= 0.0:
		return
	var phase: float = fposmod(_player.current_animation_position / length - STEP_PHASE_OFFSET, 1.0)
	if _last_step_phase >= 0.0:
		if phase < _last_step_phase:
			footstep.emit("L")
		elif _last_step_phase < 0.5 and phase >= 0.5:
			footstep.emit("R")
	_last_step_phase = phase


func _update_animation(immediate: bool) -> void:
	if _player == null:
		return
	var prefix: String = "Hold" if holding else ""
	var wanted: String = prefix + "Idle"
	var speed_scale: float = 1.0
	var airborne: bool = not _on_floor and (_jumping or _air_time >= AIR_DELAY)
	if airborne:
		action = ""
		wanted = prefix + "Jump"
	elif not _on_floor and _current_animation != "" and not ONE_SHOT.has(_current_animation) and _current_animation.begins_with("Hold") == holding:
		# A moment off the floor (a stair, a kerb): keep what was playing.
		wanted = _current_animation
		speed_scale = _player.speed_scale
	elif _on_floor and _speed > 0.15:
		action = ""
		if _speed < RUN_FROM_SPEED and walk_style != "" and not holding:
			wanted = walk_style
			speed_scale = clampf(_speed / (WALK_STRIDE / WALK_CYCLE), 0.35, 1.6)
		elif _speed < RUN_FROM_SPEED:
			wanted = prefix + "Walk"
			speed_scale = clampf(_speed / (WALK_STRIDE / WALK_CYCLE), 0.35, 1.6)
		else:
			wanted = prefix + "Run"
			speed_scale = clampf(_speed / (RUN_STRIDE / RUN_CYCLE), 0.6, 1.5)
	if wanted == prefix + "Idle" and action != "" and not holding:
		wanted = action
	if not _player.has_animation(wanted):
		return
	if wanted != _current_animation:
		var blend: float = BLEND_TIME
		if airborne:
			blend = JUMP_BLEND_TIME
		elif ONE_SHOT.has(_current_animation):
			blend = LAND_BLEND_TIME
		_player.play(wanted, 0.0 if immediate else blend)
		_current_animation = wanted
	_player.speed_scale = speed_scale
