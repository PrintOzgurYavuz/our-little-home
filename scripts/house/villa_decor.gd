extends RefCounted
## Paints the villa's rooms with the wall and floor finishes chosen in Decorate.
## Works on the built villa in place: wall paint layers (group villa_room_paint)
## and floor slabs (group villa_floors) carry a room_id, and only their
## material_override changes. Nothing is rebuilt; photos and collisions stay.

const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")

## Rooms the player can decorate, in menu order: [room_id, name, floor index].
const ROOMS: Array = [
	["living", "Living room", 0],
	["kitchen", "Kitchen", 0],
	["study", "Study", 0],
	["hall", "Entrance hall", 0],
	["wc", "Guest WC", 0],
	["master", "Main bedroom", 1],
	["girl", "Girl's room", 1],
	["boy", "Boy's room", 1],
	["ensuite", "En-suite", 1],
	["uphall", "Landing", 1],
]
## Parts of the plan painted together with another room: the staircase is
## part of the entrance hall in the Home Studio (one card, one finish).
const MERGED_INTO: Dictionary = {"stair": "hall"}
## The look every room had before Decorate existed.
const ORIGINAL_WALL: Dictionary = {
	"living": "paint_living", "kitchen": "paint_kitchen", "study": "paint_study",
	"hall": "paint_hall", "stair": "paint_hall", "master": "paint_master",
	"uphall": "paint_hall", "void": "paint_hall", "girl": "paint_girl", "boy": "paint_boy",
	"ensuite": "bath_wall", "wc": "bath_wall",
}


static func room_ids() -> Array[String]:
	var ids: Array[String] = []
	for room: Array in ROOMS:
		ids.append(str(room[0]))
	return ids


static func room_name(room_id: String) -> String:
	for room: Array in ROOMS:
		if room[0] == room_id:
			return str(room[1])
	return room_id.capitalize()


static func original_floor_material_name(room_id: String) -> String:
	return "bath_floor" if room_id in ["ensuite", "wc"] else "wood_floor"


static func wall_material(room_id: String, finish_id: String) -> Material:
	var material: Material = FINISH_LIBRARY.get_material(finish_id) if finish_id != "" else null
	if material == null and ORIGINAL_WALL.has(room_id):
		material = HOUSE_MATERIALS.get_material(str(ORIGINAL_WALL[room_id]))
	return material


static func floor_material(room_id: String, finish_id: String) -> Material:
	var material: Material = FINISH_LIBRARY.get_material(finish_id) if finish_id != "" else null
	if material == null:
		material = HOUSE_MATERIALS.get_material(original_floor_material_name(room_id))
	return material


## Applies one room's look. Returns how many surfaces changed (for tests).
static func apply_room(tree: SceneTree, room_id: String, wall_id: String, floor_id: String) -> int:
	var changed: int = 0
	var wall_mat: Material = wall_material(room_id, wall_id)
	if wall_mat != null:
		for node: Node in tree.get_nodes_in_group("villa_room_paint"):
			if node is MeshInstance3D and _paints_as(str(node.get_meta("room_id", ""))) == room_id:
				(node as MeshInstance3D).material_override = wall_mat
				changed += 1
	var floor_mat: Material = floor_material(room_id, floor_id)
	for node: Node in tree.get_nodes_in_group("villa_floors"):
		if _paints_as(str(node.get_meta("room_id", ""))) != room_id:
			continue
		var mesh: MeshInstance3D = node.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if mesh != null:
			mesh.material_override = floor_mat
			changed += 1
	return changed


static func _paints_as(node_room: String) -> String:
	return str(MERGED_INTO.get(node_room, node_room))


## Paints every room the way SaveManager remembers it (or the original look).
static func apply_saved(tree: SceneTree) -> void:
	for room_id: String in room_ids():
		var choice: Dictionary = SaveManager.get_room_finish(room_id)
		apply_room(tree, room_id, str(choice["wall"]), str(choice["floor"]))


## The decoratable room that contains a world position, or "".
static func room_at(layout_data: Dictionary, position: Vector3) -> String:
	if not layout_data.get("rooms") is Dictionary:
		return ""
	var floor_height: float = float(layout_data.get("floor_height", 3.0))
	var floor_index: int = 1 if position.y >= floor_height - 0.3 else 0
	var rooms: Variant = layout_data["rooms"].get(str(floor_index), [])
	if not rooms is Array:
		return ""
	var best: String = ""
	var best_area: float = INF
	for room_variant: Variant in rooms:
		if not room_variant is Dictionary:
			continue
		var room: Dictionary = room_variant
		var id: String = str(room.get("id", ""))
		if not id in room_ids():
			continue
		if (
			position.x < float(room["x0"]) or position.x > float(room["x1"])
			or position.z < float(room["y0"]) or position.z > float(room["y1"])
		):
			continue
		var area: float = (float(room["x1"]) - float(room["x0"])) * (float(room["y1"]) - float(room["y0"]))
		if area < best_area:
			best_area = area
			best = id
	return best
