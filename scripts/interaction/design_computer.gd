extends Interactable
class_name DesignComputer
## The desktop computer on the Study desk. Using it (E) opens the Home Studio,
## where the rooms of the house are shown and changed. The player stays where
## they are, in front of the desk.
##
## Built in code: a slim monitor with a lit screen, a keyboard, a mouse and a
## small tower under the desk. Faces -Z (towards the desk chair).

const SCREEN_COLOR: Color = Color(0.55, 0.72, 0.78)


func _init() -> void:
	name = "DesignComputer"
	display_name = "Home Studio computer"
	interaction_prompt = "Use the computer to change the home"
	add_to_group("design_computer")
	collision_layer = 3
	collision_mask = 0


func _ready() -> void:
	_build()


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	interacted.emit(self, interactor)
	UIManager.open_design_studio()


func _build() -> void:
	var dark: StandardMaterial3D = _material(Color(0.13, 0.13, 0.14), 0.45)
	var silver: StandardMaterial3D = _material(Color(0.72, 0.72, 0.74), 0.35, 0.6)
	var screen: StandardMaterial3D = _material(SCREEN_COLOR, 0.2)
	screen.emission_enabled = true
	screen.emission = SCREEN_COLOR
	screen.emission_energy_multiplier = 0.9
	# Monitor: foot, neck, frame and screen (screen on the -Z side).
	_box("MonitorFoot", Vector3(0.0, 0.006, 0.05), Vector3(0.22, 0.012, 0.16), silver)
	_box("MonitorNeck", Vector3(0.0, 0.13, 0.08), Vector3(0.05, 0.24, 0.025), silver)
	_box("MonitorFrame", Vector3(0.0, 0.33, 0.06), Vector3(0.62, 0.38, 0.025), dark)
	_box("MonitorScreen", Vector3(0.0, 0.335, 0.046), Vector3(0.58, 0.34, 0.004), screen)
	var label: Label3D = Label3D.new()
	label.name = "ScreenTitle"
	label.text = "Our Little Home\nHome Studio"
	label.font_size = 40
	label.pixel_size = 0.0012
	label.modulate = Color(0.12, 0.2, 0.22)
	label.outline_size = 0
	label.position = Vector3(0.0, 0.34, 0.043)
	label.rotation.y = PI
	add_child(label)
	# Keyboard and mouse in front of it.
	_box("Keyboard", Vector3(0.0, 0.01, -0.2), Vector3(0.42, 0.018, 0.14), silver)
	_box("Keys", Vector3(0.0, 0.021, -0.2), Vector3(0.39, 0.004, 0.11), dark)
	_box("Mouse", Vector3(0.3, 0.013, -0.2), Vector3(0.06, 0.024, 0.1), silver)
	# The tower stands on the floor beside the desk leg.
	_box("Tower", Vector3(0.62, -0.53, 0.08), Vector3(0.19, 0.42, 0.42), dark)
	# Something to aim at: the monitor and keyboard.
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.66, 0.56, 0.42)
	shape.shape = box
	shape.position = Vector3(0.0, 0.27, -0.08)
	add_child(shape)


func _box(part_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = at
	add_child(mesh_instance)


static func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material
