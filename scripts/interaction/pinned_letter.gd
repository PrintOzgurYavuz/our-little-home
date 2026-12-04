extends Interactable
class_name PinnedLetter

## A folded letter pinned to a LetterBoard. Its front shows the "open when"
## label and title; interacting opens the unfolding letter viewer.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const PAPER_THICKNESS: float = 0.004
const INK_COLOR: Color = Color(0.24, 0.18, 0.13)
const HANDWRITING_FONT = preload("res://assets/fonts/Caveat.ttf")

var letter_id: String = ""
var note_size: Vector2 = Vector2(0.22, 0.16)
var fastener: String = "pin"


func setup(letter: LetterRecord, category_label: String, size: Vector2, fastener_kind: String) -> void:
	letter_id = letter.id
	note_size = size
	fastener = fastener_kind
	display_name = letter.title
	interaction_prompt = "Open letter: %s" % letter.title
	collision_layer = 3
	collision_mask = 0
	add_to_group("pinned_letters")
	_build(letter, category_label)


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	super.interact(interactor)
	if SaveManager.get_letter(letter_id) == null:
		return
	UIManager.open_letter_viewer(letter_id)


func _build(letter: LetterRecord, category_label: String) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(note_size.x, note_size.y, 0.02)
	shape.shape = box
	shape.position.z = 0.01
	add_child(shape)

	# Back half of the folded sheet, flat against the board.
	_add_box("PaperBack", Vector3(0.0, 0.0, PAPER_THICKNESS * 0.5), Vector3(note_size.x, note_size.y, PAPER_THICKNESS), "letter_paper_fold")
	# Front flap, hinged at the bottom crease and tilted slightly away from the board.
	var flap := Node3D.new()
	flap.name = "FrontFlap"
	flap.position = Vector3(0.0, -note_size.y * 0.5, PAPER_THICKNESS * 1.5)
	# Tape holds the flap flat; a pin lets it lean out a little.
	flap.rotation.x = 0.0 if fastener == "tape" else 0.05
	add_child(flap)
	_add_box_to(flap, "Paper", Vector3(0.0, note_size.y * 0.5, 0.0), Vector3(note_size.x, note_size.y, PAPER_THICKNESS), "letter_paper")

	var category := _make_label("Category", category_label, 44, Color(INK_COLOR, 0.65))
	category.position = Vector3(0.0, note_size.y * 0.74, PAPER_THICKNESS * 0.5 + 0.002)
	category.visible = category_label != ""
	flap.add_child(category)
	var title := _make_label("Title", letter.title, 96, INK_COLOR)
	title.font = HANDWRITING_FONT
	title.position = Vector3(0.0, note_size.y * (0.46 if category_label != "" else 0.55), PAPER_THICKNESS * 0.5 + 0.002)
	flap.add_child(title)

	if not letter.opened:
		var seal := MeshInstance3D.new()
		seal.name = "WaxSeal"
		var seal_mesh := CylinderMesh.new()
		seal_mesh.top_radius = note_size.x * 0.07
		seal_mesh.bottom_radius = note_size.x * 0.07
		seal_mesh.height = 0.004
		seal.mesh = seal_mesh
		seal.material_override = HOUSE_MATERIALS.get_material("wax_seal")
		seal.rotation.x = PI / 2.0
		seal.position = Vector3(0.0, note_size.y * 0.16, PAPER_THICKNESS * 0.5 + 0.002)
		flap.add_child(seal)

	if fastener == "tape":
		_add_tape()
		return
	var holder := MeshInstance3D.new()
	holder.name = "Pin" if fastener == "pin" else "Magnet"
	if fastener == "pin":
		var sphere := SphereMesh.new()
		sphere.radius = 0.011
		sphere.height = 0.022
		holder.mesh = sphere
		holder.material_override = HOUSE_MATERIALS.get_material("pin_red")
	else:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.018
		disc.bottom_radius = 0.018
		disc.height = 0.012
		holder.mesh = disc
		holder.rotation.x = PI / 2.0
		holder.material_override = HOUSE_MATERIALS.get_material("magnet")
	holder.position = Vector3(0.0, note_size.y * 0.42, PAPER_THICKNESS * 2.0 + 0.008)
	add_child(holder)


## Two strips of paper tape over the top corners, for a letter on a bare wall.
func _add_tape() -> void:
	var tape_material := StandardMaterial3D.new()
	tape_material.albedo_color = Color(0.93, 0.88, 0.74, 0.78)
	tape_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tape_material.roughness = 0.9
	for side: float in [-1.0, 1.0]:
		var strip := MeshInstance3D.new()
		strip.name = "Tape"
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.075, 0.024, 0.0015)
		strip.mesh = mesh
		strip.material_override = tape_material
		strip.position = Vector3(side * (note_size.x * 0.5 - 0.012), note_size.y * 0.5 - 0.006, PAPER_THICKNESS * 2.0 + 0.002)
		strip.rotation.z = -side * deg_to_rad(38.0)
		add_child(strip)


func _make_label(node_name: String, text: String, font_size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.name = node_name
	label.text = text
	label.font_size = font_size
	# 1000 px across the note; text wraps inside 86% of that.
	label.pixel_size = note_size.x / 1000.0
	label.width = 860.0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.modulate = color
	label.outline_size = 0
	label.double_sided = false
	label.shaded = false
	return label


func _add_box(node_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	_add_box_to(self, node_name, center, size, material_name)


func _add_box_to(parent: Node3D, node_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	parent.add_child(mesh_node)
