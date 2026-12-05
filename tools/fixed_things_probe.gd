extends Node
## Lists, per Home Studio room, the things that cannot be changed yet: meshes
## inside the room (not walls, floor or ceiling) that belong to no furniture
## place. Grouped by the nearest named node under the house. Saves nothing.
##   godot --headless --path . --scene res://tools/fixed_things_probe.tscn

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")


func _ready() -> void:
	var house: Node3D = HOUSE_SCENE.instantiate() as Node3D
	add_child(house)
	for i: int in 3:
		await get_tree().process_frame
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	if places == null:
		for node: Node in house.find_children("*", "", true, false):
			if node is FurniturePlaces:
				places = node
				break
	var rooms: Array[Dictionary] = DesignRooms.collect(places)
	var meshes: Array[Node] = house.find_children("*", "MeshInstance3D", true, false)
	for room: Dictionary in rooms:
		var rect: Rect2 = (room["rect"] as Rect2).grow(-0.05)
		var low: float = float(room["floor_y"])
		var high: float = low + float(room["height"])
		var groups: Dictionary = {}
		for node: Node in meshes:
			var mesh: MeshInstance3D = node as MeshInstance3D
			if not mesh.is_visible_in_tree() or mesh.mesh == null:
				continue
			var box: AABB = mesh.global_transform * mesh.get_aabb()
			if box.position.y < low - 0.02 or box.end.y > high - 0.05:
				continue
			if box.size.y < 0.005 and box.size.x * box.size.z > 4.0:
				continue
			var centre: Vector3 = box.get_center()
			if not rect.has_point(Vector2(centre.x, centre.z)):
				continue
			if _in_place(mesh, house):
				continue
			var key: String = _owner_name(mesh, house)
			groups[key] = int(groups.get(key, 0)) + 1
		var keys: Array = groups.keys()
		keys.sort()
		var parts: Array[String] = []
		for key: String in keys:
			parts.append("%s(%d)" % [key, groups[key]])
		print("ROOM %s: %s" % [room["id"], ", ".join(parts)])
	get_tree().quit()


func _in_place(node: Node, root: Node) -> bool:
	var parent: Node = node.get_parent()
	while parent != null and parent != root:
		if parent.is_in_group(FurniturePlaces.PLACE_GROUP):
			return true
		parent = parent.get_parent()
	return false


func _owner_name(node: Node, root: Node) -> String:
	var current: Node = node
	var path: Array[String] = []
	while current != null and current != root:
		if current.has_meta("furniture_id"):
			return "F:" + str(current.get_meta("furniture_id"))
		if not str(current.name).begins_with("@"):
			path.push_front(str(current.name))
		current = current.get_parent()
	return "/".join(path.slice(0, mini(path.size(), 3)))
