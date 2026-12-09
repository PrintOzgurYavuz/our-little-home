extends Node

## The Blender asset library (assets/models/asset_library.json): every listed
## GLB imports in Godot, has one mesh with materials on every surface, stands
## on y = 0 with a centred footprint, and matches the size the Blender build
## recorded (Blender X/Y/Z = Godot X/Z/Y). Ids are unique. Nothing in the
## villa loads these yet, so this only reads files.

const MANIFEST_PATH: String = "res://assets/models/asset_library.json"
const CATEGORIES: Array[String] = ["furniture", "appliances", "plants", "decor", "outdoor", "special", "town"]

var _failures: Array[String] = []


func _ready() -> void:
	# This test only reads files: skip restoring the saved sign-in, whose
	# background unlock thread would still be running when the test quits.
	SessionManager.session_restore_enabled = false
	call_deferred("_run")


func _run() -> void:
	var text: String = FileAccess.get_file_as_string(MANIFEST_PATH)
	var data: Variant = JSON.parse_string(text)
	_check(data is Dictionary, "The asset manifest should parse.")
	if not data is Dictionary:
		_finish(0)
		return
	var assets: Array = (data as Dictionary).get("assets", [])
	_check(assets.size() >= 90, "The library should hold the planned families (found %d assets)." % assets.size())
	var seen: Dictionary = {}
	var families: Dictionary = {}
	for entry_variant: Variant in assets:
		var entry: Dictionary = entry_variant
		var asset_id: String = str(entry.get("id", ""))
		_check(not seen.has(asset_id), "Asset id '%s' is used twice." % asset_id)
		seen[asset_id] = true
		families[str(entry.get("family", ""))] = true
		_check(CATEGORIES.has(str(entry.get("category", ""))), "%s has an unknown category." % asset_id)
		var res_path: String = str(entry.get("res_path", ""))
		_check(res_path == "res://assets/models/%s/%s.glb" % [entry.get("category"), asset_id], "%s has an unexpected path %s." % [asset_id, res_path])
		_check(str((entry.get("validation", {}) as Dictionary).get("blender_reimport", "")) == "ok", "%s did not pass the Blender re-import check." % asset_id)
		_check((entry.get("issues", []) as Array).is_empty(), "%s has build issues: %s" % [asset_id, entry.get("issues")])
		_check_model(asset_id, res_path, entry.get("size_m", []))
	_check(families.has("camera"), "The camera collection should be in the library.")
	_finish(assets.size())


func _check_model(asset_id: String, res_path: String, size_variant: Variant) -> void:
	if not ResourceLoader.exists(res_path):
		_failures.append("%s: %s was not imported." % [asset_id, res_path])
		return
	var scene: PackedScene = load(res_path) as PackedScene
	if scene == null:
		_failures.append("%s: %s did not load as a scene." % [asset_id, res_path])
		return
	var root: Node3D = scene.instantiate() as Node3D
	if root == null:
		_failures.append("%s: the scene root is not 3D." % asset_id)
		return
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(root, meshes)
	_check(meshes.size() == 1, "%s should have one mesh, found %d." % [asset_id, meshes.size()])
	var bounds: AABB = AABB()
	var first: bool = true
	for mesh_instance: MeshInstance3D in meshes:
		var mesh: Mesh = mesh_instance.mesh
		if mesh == null:
			_failures.append("%s: a mesh instance has no mesh." % asset_id)
			continue
		for surface: int in range(mesh.get_surface_count()):
			var material: Material = mesh_instance.get_active_material(surface)
			_check(material != null, "%s surface %d has no material." % [asset_id, surface])
		var box: AABB = _relative_transform(mesh_instance, root) * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	var size: Array = size_variant if size_variant is Array else []
	if size.size() == 3 and not first:
		var expected: Vector3 = Vector3(float(size[0]), float(size[2]), float(size[1]))
		var difference: Vector3 = (bounds.size - expected).abs()
		_check(difference.x < 0.005 and difference.y < 0.005 and difference.z < 0.005,
			"%s size %s should match the build %s." % [asset_id, bounds.size, expected])
		_check(absf(bounds.position.y) < 0.003, "%s should stand on y = 0 (bottom %.4f)." % [asset_id, bounds.position.y])
		var centre: Vector3 = bounds.get_center()
		_check(absf(centre.x) < 0.012 and absf(centre.z) < 0.012, "%s footprint should be centred (%s)." % [asset_id, centre])
	root.free()


func _relative_transform(node: Node3D, root: Node3D) -> Transform3D:
	var transform: Transform3D = Transform3D()
	var current: Node = node
	while current != null and current != root:
		if current is Node3D:
			transform = (current as Node3D).transform * transform
		current = current.get_parent()
	return transform


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node as MeshInstance3D)
	for child: Node in node.get_children():
		_collect_meshes(child, out)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish(count: int) -> void:
	if _failures.is_empty():
		print("Asset library tests passed (%d assets)." % count)
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Asset library tests failed with %d error(s)." % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)
