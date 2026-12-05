extends Node
## Checks RenderBudget: tiny things stop casting sun shadows and small and
## medium things get a draw distance; big things, meshes with their own range
## and the player's body are left alone; meshes added later are tuned too.

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting render budget tests.")
	var scene: Node3D = Node3D.new()
	add_child(scene)
	var tiny: MeshInstance3D = _box(scene, Vector3(0.1, 0.1, 0.1))
	var small: MeshInstance3D = _box(scene, Vector3(0.3, 0.3, 0.3))
	var medium: MeshInstance3D = _box(scene, Vector3(0.6, 0.6, 0.6))
	var big: MeshInstance3D = _box(scene, Vector3(2.0, 1.0, 1.0))
	var own_range: MeshInstance3D = _box(scene, Vector3(0.1, 0.1, 0.1))
	own_range.visibility_range_end = 5.0
	var avatar: Avatar = Avatar.new("female")
	scene.add_child(avatar)
	var scaled: MeshInstance3D = _box(scene, Vector3(0.1, 0.1, 0.1))
	scaled.scale = Vector3(20.0, 20.0, 20.0)
	var budget: RenderBudget = RenderBudget.new()
	scene.add_child(budget)
	await get_tree().process_frame

	_check(tiny.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "A tiny mesh should stop casting shadows.")
	_check(is_equal_approx(tiny.visibility_range_end, RenderBudget.SMALL_RANGE), "A tiny mesh should get the small draw distance.")
	_check(small.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "A small mesh should keep its shadow.")
	_check(is_equal_approx(small.visibility_range_end, RenderBudget.SMALL_RANGE), "A small mesh should get the small draw distance.")
	_check(is_equal_approx(medium.visibility_range_end, RenderBudget.MEDIUM_RANGE), "A medium mesh should get the medium draw distance.")
	_check(big.visibility_range_end == 0.0 and big.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "A big mesh should be left alone.")
	_check(is_equal_approx(own_range.visibility_range_end, 5.0) and own_range.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "A mesh with its own range should be left alone.")
	_check(scaled.visibility_range_end == 0.0, "Size should be measured with the node's scale.")
	var avatar_untouched: bool = true
	for node: Node in avatar.find_children("*", "MeshInstance3D", true, false):
		var part: MeshInstance3D = node as MeshInstance3D
		avatar_untouched = avatar_untouched and part.visibility_range_end == 0.0 and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_check(avatar_untouched, "The character's body should be left alone.")

	var later: MeshInstance3D = _box(scene, Vector3(0.1, 0.1, 0.1))
	await get_tree().process_frame
	_check(is_equal_approx(later.visibility_range_end, RenderBudget.SMALL_RANGE), "A mesh added later should be tuned too.")
	var outside: MeshInstance3D = _box(self, Vector3(0.1, 0.1, 0.1))
	await get_tree().process_frame
	_check(outside.visibility_range_end == 0.0, "Meshes outside the game scene should be left alone.")

	if _failures.is_empty():
		print("Render budget tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Render budget tests failed: %d" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _box(parent: Node, size: Vector3) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	parent.add_child(instance)
	return instance


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
