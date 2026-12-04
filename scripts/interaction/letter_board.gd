extends Node3D
class_name LetterBoard

## A place in the house where letters can be pinned (corkboard, fridge door).
## Local +Z points away from the surface towards the viewer; letters are laid
## out on a grid in the local XY plane and rebuilt whenever letters change.

const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const PINNED_LETTER_SCRIPT = preload("res://scripts/interaction/pinned_letter.gd")

@export var spot_id: String = "corkboard"
@export var display_label: String = "Corkboard"
@export var columns: int = 2
@export var rows: int = 3
@export var note_size: Vector2 = Vector2(0.26, 0.19)
@export var board_size: Vector2 = Vector2(0.8, 1.05)
@export var draw_corkboard: bool = true
@export var fastener: String = "pin"

var _letters_root: Node3D


func _ready() -> void:
	add_to_group("letter_boards")
	if draw_corkboard:
		add_to_group("photo_pin_boards")
		_build_corkboard()
	_letters_root = Node3D.new()
	_letters_root.name = "Letters"
	_letters_root.position.z = 0.03 if draw_corkboard else 0.002
	add_child(_letters_root)
	_rebuild_letters()
	SaveManager.letters_changed.connect(_rebuild_letters)


func _exit_tree() -> void:
	if SaveManager.letters_changed.is_connected(_rebuild_letters):
		SaveManager.letters_changed.disconnect(_rebuild_letters)


const FRAME_WIDTH: float = 0.04
## Front of the cork, in this node's local Z.
const CORK_FRONT_Z: float = 0.024


## Outer size including the wooden frame.
func get_outer_size() -> Vector2:
	return board_size + Vector2.ONE * FRAME_WIDTH * 2.0


func get_slot_count() -> int:
	return columns * rows


func get_pinned_letter_nodes() -> Array[PinnedLetter]:
	var result: Array[PinnedLetter] = []
	if _letters_root == null:
		return result
	for child: Node in _letters_root.get_children():
		if child is PinnedLetter and not child.is_queued_for_deletion():
			result.append(child as PinnedLetter)
	return result


func _rebuild_letters() -> void:
	if _letters_root == null:
		return
	for child: Node in _letters_root.get_children():
		_letters_root.remove_child(child)
		child.queue_free()
	var taken: Dictionary = {}
	var overflow: Array[LetterRecord] = []
	var placed: Array = []
	for letter: LetterRecord in SaveManager.get_letters_pinned_at(spot_id):
		if letter.pin_slot >= 0 and letter.pin_slot < get_slot_count() and not taken.has(letter.pin_slot):
			taken[letter.pin_slot] = true
			placed.append([letter, letter.pin_slot])
		else:
			overflow.append(letter)
	# Damaged or duplicate slot data still shows the letter in the next free slot.
	for letter: LetterRecord in overflow:
		for slot: int in range(get_slot_count()):
			if not taken.has(slot):
				taken[slot] = true
				placed.append([letter, slot])
				break
	for entry: Array in placed:
		var letter: LetterRecord = entry[0]
		var slot: int = entry[1]
		var note: StaticBody3D = PINNED_LETTER_SCRIPT.new()
		note.name = "PinnedLetter_%d" % slot
		note.position = _slot_position(slot)
		# A tiny tilt per slot so the notes look hand-pinned rather than printed.
		note.rotation.z = deg_to_rad([-3.0, 2.0, -1.5, 3.5, -2.5, 1.0][slot % 6])
		_letters_root.add_child(note)
		(note as PinnedLetter).setup(letter, letter.open_when_text.strip_edges() if letter.open_when_text.strip_edges() != "" else _category_label(letter.category_id), note_size, fastener)


func _slot_position(slot: int) -> Vector3:
	var column: int = slot % columns
	var row: int = slot / columns
	var cell := Vector2(board_size.x / float(columns), board_size.y / float(rows))
	var x: float = -board_size.x * 0.5 + cell.x * (float(column) + 0.5)
	var y: float = board_size.y * 0.5 - cell.y * (float(row) + 0.5)
	return Vector3(x, y, 0.0)


func _category_label(category_id: String) -> String:
	for category: Dictionary in SaveManager.get_letter_categories():
		if str(category.get("id", "")) == category_id:
			var label: String = str(category.get("label", ""))
			return "" if category_id == "regular" else label
	return ""


func _build_corkboard() -> void:
	var frame_width: float = FRAME_WIDTH
	_add_box("Cork", Vector3(0.0, 0.0, 0.012), Vector3(board_size.x, board_size.y, 0.024), "cork")
	var outer := board_size + Vector2(frame_width * 2.0, frame_width * 2.0)
	_add_box("FrameTop", Vector3(0.0, outer.y * 0.5 - frame_width * 0.5, 0.016), Vector3(outer.x, frame_width, 0.032), "wood_trim")
	_add_box("FrameBottom", Vector3(0.0, -outer.y * 0.5 + frame_width * 0.5, 0.016), Vector3(outer.x, frame_width, 0.032), "wood_trim")
	_add_box("FrameLeft", Vector3(-outer.x * 0.5 + frame_width * 0.5, 0.0, 0.016), Vector3(frame_width, board_size.y, 0.032), "wood_trim")
	_add_box("FrameRight", Vector3(outer.x * 0.5 - frame_width * 0.5, 0.0, 0.016), Vector3(frame_width, board_size.y, 0.032), "wood_trim")
	var label := Label3D.new()
	label.name = "BoardLabel"
	label.text = display_label
	label.font_size = 36
	label.pixel_size = 0.0012
	label.modulate = Color(0.95, 0.90, 0.80)
	label.outline_size = 0
	label.double_sided = false
	label.shaded = false
	label.position = Vector3(0.0, outer.y * 0.5 - frame_width * 0.5, 0.034)
	add_child(label)


func _add_box(node_name: String, center: Vector3, size: Vector3, material_name: String) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.material_override = HOUSE_MATERIALS.get_material(material_name)
	mesh_node.position = center
	add_child(mesh_node)
