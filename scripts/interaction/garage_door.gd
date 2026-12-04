extends Interactable
class_name GarageDoor

## Sectional garage door: closed it fills the opening, open it rides up and
## lies flat under the garage ceiling. Built at the opening's floor centre.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const SECONDS: float = 1.6

var is_open: bool = false
var _width: float = 4.0
var _height: float = 2.3
var _progress: float = 0.0
var _tween: Tween
var _panel: Node3D


func build(width: float, height: float) -> void:
	_width = width
	_height = height
	display_name = "Garage door"
	collision_layer = 3
	collision_mask = 0
	add_to_group("garage_doors")
	_panel = Node3D.new()
	_panel.name = "Panel"
	add_child(_panel)
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(width, height, 0.05)
	shape.shape = box
	shape.name = "PanelShape"
	add_child(shape)
	var sections: int = 4
	for section: int in range(sections):
		var y: float = -height / 2.0 + (float(section) + 0.5) * height / float(sections)
		_box(_panel, "Section", Vector3(0.0, y, 0.0), Vector3(width, height / float(sections) - 0.012, 0.045), "garage_door")
		for rib: int in range(2):
			_box(_panel, "Rib", Vector3(0.0, y - height / float(sections) * 0.2 + float(rib) * height / float(sections) * 0.4, 0.026), Vector3(width - 0.1, 0.015, 0.01), "garage_door")
	_box(_panel, "Handle", Vector3(0.0, -height / 2.0 + 0.25, 0.04), Vector3(0.3, 0.04, 0.03), "metal")
	_apply(0.0)
	_update_prompt()


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	set_open(not is_open)


func set_open(open: bool, animate: bool = true) -> void:
	is_open = open
	_update_prompt()
	if _tween != null:
		_tween.kill()
	var target: float = 1.0 if open else 0.0
	if not animate or not is_inside_tree():
		_apply(target)
		return
	AudioManager.play_effect(ProceduralAudio.photo_place(), AudioManager.SFX_BUS, "garage", 0.2, 0.45, -8.0)
	_tween = create_tween()
	_tween.tween_method(_apply, _progress, target, SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## 0 = closed (upright in the opening), 1 = open (flat under the ceiling).
func _apply(progress: float) -> void:
	_progress = progress
	var lift: float = clampf(progress * 1.6, 0.0, 1.0)
	var tilt: float = clampf(progress * 1.6 - 0.6, 0.0, 1.0)
	var closed_center: Vector3 = Vector3(0.0, _height / 2.0, 0.0)
	var open_center: Vector3 = Vector3(0.0, _height + 0.12, -_height / 2.0 - 0.1)
	var lifted: Vector3 = Vector3(0.0, _height / 2.0 + 0.5, -0.15)
	var center: Vector3 = closed_center.lerp(lifted, lift).lerp(open_center, tilt)
	var basis: Basis = Basis(Vector3.RIGHT, -PI / 2.0 * tilt)
	var pose: Transform3D = Transform3D(basis, center)
	_panel.transform = pose
	var shape: CollisionShape3D = get_node_or_null("PanelShape") as CollisionShape3D
	if shape != null:
		shape.transform = pose


func _update_prompt() -> void:
	interaction_prompt = "Close the garage door" if is_open else "Open the garage door"


func _box(parent: Node3D, part_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	parent.add_child(mesh_node)
