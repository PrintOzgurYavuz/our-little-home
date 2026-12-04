extends Interactable
class_name CarDoor

## The car's driver door. Its parent is the hinge at the door's front edge;
## the door runs back (-Z) from there and swings out to the left (+X).

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const OPEN_ANGLE: float = deg_to_rad(-62.0)
const SECONDS: float = 0.55

var is_open: bool = false
var _tween: Tween


func build(length: float, sill: float, belt: float, roof: float) -> void:
	display_name = "Car door"
	collision_layer = 3
	collision_mask = 0
	add_to_group("car_doors")
	position = Vector3(0.0, 0.0, -length / 2.0)
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.06, belt - sill + 0.06, length)
	shape.shape = box
	shape.position = Vector3(0.01, (sill + belt) / 2.0, 0.0)
	add_child(shape)
	_box("DoorSkin", Vector3(0.0, (sill + belt) / 2.0, 0.0), Vector3(0.045, belt - sill + 0.06, length), "car_paint")
	_box("DoorCard", Vector3(-0.03, (sill + belt) / 2.0 + 0.04, 0.0), Vector3(0.015, belt - sill - 0.1, length - 0.1), "seat_leather")
	_box("ArmRest", Vector3(-0.06, belt - 0.2, 0.05), Vector3(0.06, 0.05, length * 0.5), "charcoal")
	_box("Handle", Vector3(0.03, belt - 0.13, -length / 2.0 + 0.2), Vector3(0.02, 0.025, 0.14), "chrome")
	_box("Window", Vector3(-0.01, (belt + roof) / 2.0, 0.05), Vector3(0.01, roof - belt - 0.06, length - 0.1), "car_glass")
	_box("WindowFrame", Vector3(-0.01, roof - 0.025, 0.0), Vector3(0.03, 0.04, length), "charcoal")
	_update_prompt()


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	set_open(not is_open)


func set_open(open: bool, animate: bool = true) -> void:
	is_open = open
	_update_prompt()
	var hinge: Node3D = get_parent() as Node3D
	if hinge == null:
		return
	var target: float = OPEN_ANGLE if open else 0.0
	if _tween != null:
		_tween.kill()
	if not animate or not is_inside_tree():
		hinge.rotation.y = target
		return
	AudioManager.play_effect(ProceduralAudio.photo_place(), AudioManager.SFX_BUS, "car_door", 0.1, 0.5, -6.0)
	_tween = create_tween()
	_tween.tween_property(hinge, "rotation:y", target, SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _update_prompt() -> void:
	interaction_prompt = "Close the car door" if is_open else "Open the car door"


func _box(part_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	add_child(mesh_node)
