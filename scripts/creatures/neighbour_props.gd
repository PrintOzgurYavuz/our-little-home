extends Node3D
class_name NeighbourProps
## The things a neighbour holds while doing a chore: a lawn mower, a
## watering can, a broom, a book or a phone. Built from simple shapes and
## placed every frame from the character's hands (Avatar.bone_position), so
## they move with the animation. Lives as a top-level child of the
## neighbour, in world space.

const KINDS: PackedStringArray = ["mower", "can", "broom", "book", "phone"]

var kind: String = ""
var avatar: Avatar

var _main: Node3D
var _handle: MeshInstance3D
var _grip: MeshInstance3D
var _stream: MeshInstance3D
var _spout: Node3D
var _stick: MeshInstance3D
var _head: Node3D

static var _materials: Dictionary = {}


func setup(prop_kind: String, person_avatar: Avatar) -> void:
	kind = prop_kind if KINDS.has(prop_kind) else "book"
	avatar = person_avatar


func _ready() -> void:
	top_level = true
	name = "Prop_" + kind
	_main = Node3D.new()
	_main.name = "Main"
	add_child(_main)
	match kind:
		"mower":
			_build_mower()
		"can":
			_build_can()
		"broom":
			_build_broom()
		"book":
			_build_book()
		"phone":
			_build_phone()


## Called by the neighbour every frame. active: the chore is going on now
## (water comes out of the can only then).
func update_pose(active: bool) -> void:
	if not is_instance_valid(avatar) or avatar.get_body() == null:
		return
	var left: Vector3 = _palm("L")
	var right: Vector3 = _palm("R")
	if left == Vector3.INF or right == Vector3.INF:
		return
	var body: Basis = avatar.get_body().global_transform.basis.orthonormalized()
	var forward: Vector3 = -body.z
	forward.y = 0.0
	forward = forward.normalized() if forward.length() > 0.01 else Vector3.FORWARD
	var side: Vector3 = forward.cross(Vector3.UP)
	var ground: float = avatar.global_position.y
	match kind:
		"mower":
			var hands: Vector3 = (left + right) * 0.5
			var flat_reach: float = Vector2(hands.x - avatar.global_position.x, hands.z - avatar.global_position.z).length()
			var deck: Vector3 = avatar.global_position + forward * (flat_reach + 0.48)
			deck.y = ground
			_main.global_transform = Transform3D(Basis.looking_at(forward, Vector3.UP), deck)
			var rear: Vector3 = deck - forward * 0.3 + Vector3.UP * 0.2
			_stretch(_handle, rear, hands + forward * 0.02)
			var grip_at: Vector3 = hands + forward * 0.02
			_stretch(_grip, grip_at - side * 0.23, grip_at + side * 0.23)
		"can":
			var tilt: float = deg_to_rad(38.0) if active else 0.0
			var basis_now: Basis = Basis.looking_at(forward, Vector3.UP) * Basis(Vector3.RIGHT, -tilt)
			_main.global_transform = Transform3D(basis_now, right)
			_stream.visible = active
			if active:
				var tip: Vector3 = _spout.global_position
				_stretch(_stream, tip, Vector3(tip.x, ground + 0.02, tip.z) + forward * 0.06)
		"broom":
			# Along the line through both hands (the animation keeps them on
			# one line), down to the floor; upright-ish if that line is odd.
			var top: Vector3 = left if left.y > right.y else right
			var low: Vector3 = right if top == left else left
			var along: Vector3 = (low - top).normalized()
			if (low - top).length() < 0.08 or along.y > -0.5:
				var flat: Vector3 = forward * 0.6 + side * 0.4
				along = (flat.normalized() * 0.57 + Vector3.DOWN * 0.82).normalized()
			var reach: float = (low.y - ground - 0.04) / -along.y
			var foot: Vector3 = low + along * reach
			_stretch(_stick, low - along * 0.75, foot)
			var across: Vector3 = along.cross(Vector3.UP)
			if across.length() < 0.05:
				across = side
			_head.global_transform = Transform3D(Basis.looking_at(across.normalized(), Vector3.UP), Vector3(foot.x, ground + 0.05, foot.z))
		"book":
			var middle: Vector3 = (left + right) * 0.5 + Vector3.UP * 0.05 + forward * 0.04
			var face_basis: Basis = Basis.looking_at(-forward, Vector3.UP) * Basis(Vector3.RIGHT, deg_to_rad(-55.0))
			_main.global_transform = Transform3D(face_basis, middle)
		"phone":
			_main.visible = active
			var at_ear: Vector3 = right + Vector3.UP * 0.04
			_main.global_transform = Transform3D(Basis.looking_at(side, Vector3.UP), at_ear)


func _palm(foot_side: String) -> Vector3:
	var hand: Vector3 = avatar.bone_position("Hand." + foot_side)
	var arm: Vector3 = avatar.bone_position("LowerArm." + foot_side)
	if hand == Vector3.INF:
		return Vector3.INF
	if arm == Vector3.INF or hand.distance_to(arm) < 0.01:
		return hand
	return hand + (hand - arm).normalized() * 0.07


# --- Shapes --------------------------------------------------------------------------

func _build_mower() -> void:
	# Deck centred on _main; -Z of _main points ahead (away from the person).
	_box(_main, Vector3(0.0, 0.17, 0.0), Vector3(0.5, 0.12, 0.56), "mower_red")
	_box(_main, Vector3(0.0, 0.25, -0.02), Vector3(0.36, 0.05, 0.4), "mower_red")
	_cylinder(_main, Vector3(0.0, 0.33, -0.04), 0.1, 0.13, "metal_dark", Basis.IDENTITY)
	_cylinder(_main, Vector3(0.0, 0.41, -0.04), 0.04, 0.03, "black", Basis.IDENTITY)
	# The grass bag behind.
	_box(_main, Vector3(0.0, 0.24, 0.42), Vector3(0.36, 0.26, 0.32), "bag_green")
	for wheel: Vector3 in [Vector3(-0.27, 0.09, -0.2), Vector3(0.27, 0.09, -0.2), Vector3(-0.27, 0.1, 0.2), Vector3(0.27, 0.1, 0.2)]:
		_cylinder(_main, wheel, 0.09 if wheel.z < 0.0 else 0.1, 0.06, "black", Basis(Vector3.FORWARD, PI / 2.0))
	_handle = _bar(self, 0.016, "metal_dark")
	# A cross bar where the hands hold it (its length along the person's side).
	_grip = _bar(self, 0.018, "black")


func _build_can() -> void:
	# The handle is at the hand (origin); the can hangs below it, its
	# spout ahead (-Z).
	_cylinder(_main, Vector3(0.0, -0.17, 0.0), 0.1, 0.22, "can_green", Basis.IDENTITY)
	_box(_main, Vector3(0.0, -0.03, 0.0), Vector3(0.03, 0.03, 0.16), "can_green")
	var spout_basis: Basis = Basis(Vector3.RIGHT, deg_to_rad(-55.0))
	_cylinder(_main, Vector3(0.0, -0.17, -0.17), 0.018, 0.3, "can_green", spout_basis)
	_spout = Node3D.new()
	_spout.name = "Spout"
	_spout.position = Vector3(0.0, -0.08, -0.3)
	_main.add_child(_spout)
	_cylinder(_spout, Vector3.ZERO, 0.035, 0.03, "can_green", spout_basis)
	_stream = _bar(self, 0.012, "water")
	_stream.visible = false


func _build_broom() -> void:
	_stick = _bar(self, 0.015, "wood")
	_head = Node3D.new()
	_head.name = "BroomHead"
	add_child(_head)
	_box(_head, Vector3(0.0, 0.0, 0.0), Vector3(0.06, 0.05, 0.34), "wood")
	_box(_head, Vector3(0.0, -0.035, 0.0), Vector3(0.09, 0.05, 0.36), "bristle")


func _build_book() -> void:
	# Open, the pages facing up (+Y) towards the reader.
	for page_side: float in [-1.0, 1.0]:
		var page: MeshInstance3D = _box(_main, Vector3(page_side * 0.075, 0.006, 0.0), Vector3(0.15, 0.012, 0.21), "paper")
		page.rotation.z = -page_side * 0.12
		var cover: MeshInstance3D = _box(_main, Vector3(page_side * 0.078, -0.002, 0.0), Vector3(0.16, 0.006, 0.22), "book_cover")
		cover.rotation.z = -page_side * 0.12


func _build_phone() -> void:
	_box(_main, Vector3(0.0, 0.0, 0.0), Vector3(0.012, 0.14, 0.07), "black")


func _box(parent: Node3D, center: Vector3, size: Vector3, material_name: String) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = center
	node.material_override = _material(material_name)
	parent.add_child(node)
	return node


func _cylinder(parent: Node3D, center: Vector3, radius: float, height: float, material_name: String, turn: Basis) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 14
	mesh.rings = 1
	node.mesh = mesh
	node.transform = Transform3D(turn, center)
	node.material_override = _material(material_name)
	parent.add_child(node)
	return node


## A unit-high cylinder that _stretch() puts between two points.
func _bar(parent: Node3D, radius: float, material_name: String) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 1.0
	mesh.radial_segments = 8
	mesh.rings = 1
	node.mesh = mesh
	node.material_override = _material(material_name)
	parent.add_child(node)
	return node


## Stretches a _bar() from one point to another (world space).
func _stretch(bar: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	var along: Vector3 = to - from
	var length: float = along.length()
	if length < 0.001:
		return
	var up: Vector3 = along / length
	var helper: Vector3 = Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
	var x_axis: Vector3 = up.cross(helper).normalized()
	var z_axis: Vector3 = x_axis.cross(up).normalized()
	bar.global_transform = Transform3D(Basis(x_axis, up * length, z_axis), (from + to) * 0.5)


static func _material(material_name: String) -> StandardMaterial3D:
	if _materials.has(material_name):
		return _materials[material_name]
	var colours: Dictionary = {
		"mower_red": Color(0.72, 0.16, 0.12), "metal_dark": Color(0.22, 0.23, 0.25), "black": Color(0.07, 0.07, 0.08),
		"bag_green": Color(0.2, 0.33, 0.2), "can_green": Color(0.24, 0.55, 0.42), "water": Color(0.62, 0.8, 0.95, 0.55),
		"wood": Color(0.55, 0.38, 0.22), "bristle": Color(0.78, 0.63, 0.32), "paper": Color(0.96, 0.94, 0.88),
		"book_cover": Color(0.42, 0.18, 0.2),
	}
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = colours.get(material_name, Color(0.5, 0.5, 0.5))
	material.roughness = 0.45 if material_name in ["mower_red", "can_green", "metal_dark"] else 0.8
	if material_name == "water":
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.roughness = 0.1
	_materials[material_name] = material
	return material
