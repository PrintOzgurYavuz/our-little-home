extends Node

## Finds visible box/cylinder faces that lie in the same plane and overlap
## (they flicker and stripe on screen: "z-fighting"). Loads the game in a
## throwaway home folder, walks every MeshInstance3D and prints each pair.
## Run: godot --headless --path . --scene res://tools/zfight_probe.tscn

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")
const TEST_HOME_ID: String = "0e7700aa-2f2f-4f2f-8f2f-2f2f2f2f2f2f"
## Faces closer than this along their normal count as the same plane.
const PLANE_EPSILON: float = 0.0006
const MIN_OVERLAP_AREA: float = 0.0004

var _faces: Array = []
var _current_id: int = 0
var _current_material: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	SaveManager.set_active_home(TEST_HOME_ID)
	SaveManager.current_user_id = ""
	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	for i: int in 4:
		await get_tree().physics_frame
	for node: Node in game.find_children("*", "MeshInstance3D", true, false):
		_collect(node as MeshInstance3D)
	var pairs: Array = _find_pairs()
	var seen: Dictionary = {}
	var where: Dictionary = {}
	for pair: Array in pairs:
		var key: String = "%s <> %s" % [pair[0], pair[1]]
		if not seen.has(key):
			where[key] = pair[2]
		if seen.has(key):
			seen[key] += 1
			continue
		seen[key] = 1
	var keys: Array = seen.keys()
	keys.sort()
	for key: String in keys:
		print("ZFIGHT %s  (x%d) %s" % [key, seen[key], where[key]])
	print("ZFIGHT_TOTAL %d pairs, %d kinds, %d faces checked" % [pairs.size(), keys.size(), _faces.size()])
	game.queue_free()
	await get_tree().process_frame
	SaveManager.set_active_home("")
	_remove_test_home()
	get_tree().quit(0)


func _collect(mesh_node: MeshInstance3D) -> void:
	if not mesh_node.is_visible_in_tree() or mesh_node.mesh == null:
		return
	var xform: Transform3D = mesh_node.global_transform
	var label: String = _label(mesh_node)
	_current_id = mesh_node.get_instance_id()
	_current_material = _material_key(mesh_node)
	if mesh_node.mesh is BoxMesh:
		var size: Vector3 = (mesh_node.mesh as BoxMesh).size
		for axis: int in 3:
			for sign_value: float in [-1.0, 1.0]:
				var local_normal: Vector3 = Vector3.ZERO
				local_normal[axis] = sign_value
				var u_axis: int = (axis + 1) % 3
				var v_axis: int = (axis + 2) % 3
				var center: Vector3 = local_normal * size[axis] / 2.0
				var u: Vector3 = Vector3.ZERO
				u[u_axis] = size[u_axis] / 2.0
				var v: Vector3 = Vector3.ZERO
				v[v_axis] = size[v_axis] / 2.0
				_add_face(label, xform, center, local_normal, [center + u + v, center + u - v, center - u + v, center - u - v])
	elif mesh_node.mesh is CylinderMesh:
		var cylinder: CylinderMesh = mesh_node.mesh as CylinderMesh
		for sign_value: float in [-1.0, 1.0]:
			var radius: float = (cylinder.top_radius if sign_value > 0.0 else cylinder.bottom_radius) * 0.7
			if radius <= 0.0:
				continue
			var center: Vector3 = Vector3(0.0, sign_value * cylinder.height / 2.0, 0.0)
			_add_face(label, xform, center, Vector3(0.0, sign_value, 0.0), [
				center + Vector3(radius, 0, radius), center + Vector3(radius, 0, -radius),
				center + Vector3(-radius, 0, radius), center + Vector3(-radius, 0, -radius)])


func _add_face(label: String, xform: Transform3D, center: Vector3, local_normal: Vector3, corners: Array) -> void:
	var normal: Vector3 = (xform.basis * local_normal).normalized()
	var axis: int = -1
	for i: int in 3:
		if absf(normal[i]) > 0.9995:
			axis = i
	if axis == -1:
		return
	var world_corners: Array = []
	for corner: Vector3 in corners:
		world_corners.append(xform * corner)
	var u_axis: int = (axis + 1) % 3
	var v_axis: int = (axis + 2) % 3
	var min_u: float = INF
	var max_u: float = -INF
	var min_v: float = INF
	var max_v: float = -INF
	for corner: Vector3 in world_corners:
		min_u = minf(min_u, corner[u_axis])
		max_u = maxf(max_u, corner[u_axis])
		min_v = minf(min_v, corner[v_axis])
		max_v = maxf(max_v, corner[v_axis])
	_faces.append({
		"label": label, "id": _current_id, "material": _current_material, "axis": axis, "sign": signf(normal[axis]),
		"plane": (xform * center)[axis], "u0": min_u, "u1": max_u, "v0": min_v, "v1": max_v,
	})


func _find_pairs() -> Array:
	# Bucket by axis and rounded plane so the search stays fast.
	var buckets: Dictionary = {}
	for index: int in _faces.size():
		var face: Dictionary = _faces[index]
		var key: String = "%d|%d" % [face["axis"], roundi(float(face["plane"]) / 0.002)]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(index)
	var pairs: Array = []
	var done: Dictionary = {}
	for key: String in buckets.keys():
		var parts: PackedStringArray = key.split("|")
		var candidates: Array = []
		for offset: int in [-1, 0, 1]:
			candidates.append_array(buckets.get("%s|%d" % [parts[0], int(parts[1]) + offset], []))
		var own: Array = buckets[key]
		for a: int in own:
			for b: int in candidates:
				if b <= a or done.has(Vector2i(a, b)):
					continue
				done[Vector2i(a, b)] = true
				var fa: Dictionary = _faces[a]
				var fb: Dictionary = _faces[b]
				if fa["id"] == fb["id"] or fa["material"] == fb["material"]:
					continue
				if absf(float(fa["plane"]) - float(fb["plane"])) > PLANE_EPSILON:
					continue
				# Opposite-facing faces touching back to back are fine.
				if fa["sign"] != fb["sign"]:
					continue
				var du: float = minf(fa["u1"], fb["u1"]) - maxf(fa["u0"], fb["u0"])
				var dv: float = minf(fa["v1"], fb["v1"]) - maxf(fa["v0"], fb["v0"])
				if du <= 0.002 or dv <= 0.002 or du * dv < MIN_OVERLAP_AREA:
					continue
				var names: Array = ["%s[%s]" % [fa["label"], fa["material"]], "%s[%s]" % [fb["label"], fb["material"]]]
				names.sort()
				names.append("%s%s@%.3f" % ["+" if float(fa["sign"]) > 0 else "-", "xyz"[int(fa["axis"])], float(fa["plane"])])
				pairs.append(names)
	return pairs


func _material_key(mesh_node: MeshInstance3D) -> String:
	var material: Material = mesh_node.material_override
	if material == null and mesh_node.mesh != null and mesh_node.mesh.get_surface_count() > 0:
		material = mesh_node.mesh.surface_get_material(0)
	if material == null:
		return "none"
	if material.resource_name != "":
		return material.resource_name
	if material is StandardMaterial3D:
		var standard: StandardMaterial3D = material as StandardMaterial3D
		return "%s/%s" % [standard.albedo_color.to_html(false), standard.albedo_texture.resource_path.get_base_dir().get_file() if standard.albedo_texture != null else "-"]
	return str(material.get_instance_id())


func _label(node: Node) -> String:
	# Strip auto-generated numbers so repeated pieces group together.
	var parent_name: String = String(node.get_parent().name) if node.get_parent() != null else ""
	var text: String = "%s/%s" % [parent_name, node.name]
	var regex: RegEx = RegEx.create_from_string("@?[0-9]+$|@[A-Za-z0-9@]+")
	return regex.sub(text, "", true)


func _remove_test_home() -> void:
	var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(TEST_HOME_ID))
	if not DirAccess.dir_exists_absolute(folder):
		return
	for sub: String in ["media", ""]:
		var path: String = folder.path_join(sub) if sub != "" else folder
		for file_name: String in DirAccess.get_files_at(path):
			DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(folder.path_join("media"))
	DirAccess.remove_absolute(folder)
