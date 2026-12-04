extends Interactable
class_name RecordPlayer

## A turntable by the pool. Click it to drop the needle: the record spins and
## the house music plays from it (the background music pauses meanwhile).

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const RPM: float = 33.3

var is_playing: bool = false
var _platter: Node3D
var _tonearm: Node3D
var _speaker: AudioStreamPlayer3D


func build() -> void:
	display_name = "Record player"
	collision_layer = 3
	collision_mask = 0
	add_to_group("record_players")
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.46, 0.14, 0.36)
	shape.shape = box
	shape.position.y = 0.07
	add_child(shape)
	_box(self, "Plinth", Vector3(0.0, 0.04, 0.0), Vector3(0.46, 0.08, 0.36), "wood_plank_dark")
	_box(self, "Top", Vector3(0.0, 0.083, 0.0), Vector3(0.45, 0.006, 0.35), "metal_dark")
	_platter = Node3D.new()
	_platter.name = "Platter"
	_platter.position = Vector3(-0.05, 0.09, 0.0)
	add_child(_platter)
	_disc(_platter, "PlatterRim", Vector3.ZERO, 0.155, 0.014, "stainless")
	_disc(_platter, "Record", Vector3(0.0, 0.009, 0.0), 0.15, 0.004, "vinyl")
	_disc(_platter, "Label", Vector3(0.0, 0.0115, 0.0), 0.05, 0.002, "ochre")
	_box(_platter, "LabelMark", Vector3(0.03, 0.013, 0.0), Vector3(0.02, 0.002, 0.008), "book_rust")
	_disc(self, "Spindle", Vector3(-0.05, 0.11, 0.0), 0.004, 0.02, "metal")
	# Tonearm pivots at the back right.
	_tonearm = Node3D.new()
	_tonearm.name = "Tonearm"
	_tonearm.position = Vector3(0.17, 0.11, -0.12)
	add_child(_tonearm)
	_disc(self, "ArmBase", Vector3(0.17, 0.095, -0.12), 0.025, 0.02, "metal")
	_box(_tonearm, "Arm", Vector3(-0.11, 0.0, 0.0), Vector3(0.22, 0.008, 0.008), "stainless")
	_box(_tonearm, "Headshell", Vector3(-0.22, -0.004, 0.0), Vector3(0.03, 0.008, 0.02), "charcoal")
	_box(_tonearm, "Counterweight", Vector3(0.03, 0.0, 0.0), Vector3(0.03, 0.025, 0.025), "metal")
	_box(self, "Knob", Vector3(0.18, 0.09, 0.13), Vector3(0.03, 0.012, 0.03), "gold")
	_speaker = AudioStreamPlayer3D.new()
	_speaker.name = "Speaker"
	_speaker.bus = AudioManager.MUSIC_BUS
	_speaker.unit_size = 5.0
	_speaker.max_distance = 30.0
	add_child(_speaker)
	_set_arm(false)
	_update_prompt()


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	set_playing(not is_playing)


func set_playing(playing: bool) -> void:
	is_playing = playing
	_update_prompt()
	_set_arm(playing)
	if DisplayServer.get_name() == "headless":
		return
	if playing:
		AudioManager.stop_music(1.0)
		_speaker.stream = ProceduralAudio.music()
		_speaker.pitch_scale = 0.97
		_speaker.play()
	else:
		_speaker.stop()
		AudioManager.start_background_music()


func _process(delta: float) -> void:
	if is_playing and _platter != null:
		_platter.rotation.y -= TAU * RPM / 60.0 * delta


func _set_arm(on_record: bool) -> void:
	if _tonearm != null:
		_tonearm.rotation.y = -0.45 if on_record else 0.15


func _update_prompt() -> void:
	interaction_prompt = "Lift the needle" if is_playing else "Play a record"


func _box(parent: Node3D, part_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	parent.add_child(mesh_node)


func _disc(parent: Node3D, part_name: String, center: Vector3, radius: float, height: float, material_name: String) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = part_name
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 32
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	parent.add_child(mesh_node)
