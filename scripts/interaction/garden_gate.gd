extends HouseDoor
class_name GardenGate

## A slatted timber garden gate. Same hinge and swing as a house door, only
## the leaf looks different.


func setup(id: String, width: float, height: float, open_sign: float, start_open: bool, material_name: String) -> void:
	super.setup(id, width, height, open_sign, start_open, material_name)
	display_name = "Garden gate"


func _update_prompt() -> void:
	interaction_prompt = "Close the gate" if is_open else "Open the gate to the park"


func _build(width: float, height: float, material_name: String) -> void:
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(width, height, 0.05)
	shape.shape = box
	add_child(shape)
	# Vertical boards with small gaps, two rails and a diagonal brace.
	var boards: int = int(width / 0.1)
	for index: int in range(boards):
		var x: float = -width / 2.0 + (float(index) + 0.5) * width / float(boards)
		_box("GateBoard", Vector3(x, 0.0, 0.0), Vector3(width / float(boards) - 0.015, height, 0.025), material_name)
	for y: float in [-height * 0.32, height * 0.32]:
		_box("GateRail", Vector3(0.0, y, -0.025), Vector3(width, 0.08, 0.025), "wood_trim")
	var brace: MeshInstance3D = MeshInstance3D.new()
	brace.name = "GateBrace"
	var brace_mesh: BoxMesh = BoxMesh.new()
	brace_mesh.size = Vector3(Vector2(width, height * 0.64).length(), 0.07, 0.025)
	brace.mesh = brace_mesh
	brace.material_override = HOUSE_MATERIALS.get_material("wood_trim")
	brace.position = Vector3(0.0, 0.0, -0.025)
	brace.rotation.z = atan2(height * 0.64, width)
	add_child(brace)
	_box("GateLatch", Vector3(width / 2.0 - 0.06, 0.1, 0.03), Vector3(0.12, 0.03, 0.02), "metal_dark")
