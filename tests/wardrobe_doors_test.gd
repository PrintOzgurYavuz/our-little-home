extends Node
## Wardrobe models keep their door leaves apart: opening the wardrobe swings
## the leaves of the model shown (the model itself hides meanwhile) and
## closing puts everything back. The parents' room has a wide wardrobe.

const TEST_DIR: String = "user://cache/wardrobe_doors_test"

var _failures: int = 0
var _saved_files: Array[String] = []


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)


func _run() -> void:
	# The house as built: the player's saved choices stay out of it.
	_saved_files = [SaveManager._furniture_file, SaveManager._object_materials_file, SaveManager._decor_file]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR.path_join(file_name)))
	SaveManager._furniture_file = TEST_DIR.path_join("furniture_choices.json")
	SaveManager._object_materials_file = TEST_DIR.path_join("object_materials.json")
	SaveManager._decor_file = TEST_DIR.path_join("decor.json")
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	SaveManager._load_room_finishes()
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(game)
	for i: int in 3:
		await get_tree().physics_frame
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	var master: String = places.shown_choice("wardrobe_master")
	_check(master.begins_with("wardrobe_wide_"), "The parents' room should show a wide wardrobe (got %s)." % master)
	for place_id: String in ["wardrobe_master", "wardrobe_girl"]:
		await _check_doors(places, place_id)
	game.queue_free()
	await get_tree().process_frame
	SaveManager._furniture_file = _saved_files[0]
	SaveManager._object_materials_file = _saved_files[1]
	SaveManager._decor_file = _saved_files[2]
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	SaveManager._load_room_finishes()
	if _failures == 0:
		print("Wardrobe door tests passed.")
	else:
		print("Wardrobe door tests failed with %d problem(s)." % _failures)
	get_tree().quit(1 if _failures > 0 else 0)


func _check_doors(places: FurniturePlaces, place_id: String) -> void:
	var node: Node3D = places.place_node(place_id)
	var frame: Node3D = node.find_child("WardrobeFrame", true, false) as Node3D
	_check(frame != null, "%s (%s) should have its door leaves." % [place_id, places.shown_choice(place_id)])
	if frame == null:
		return
	var hinges: Array[Node3D] = []
	for child: Node in frame.get_children():
		if child.has_meta("model_door"):
			hinges.append(child as Node3D)
	_check(hinges.size() >= 2, "%s should have at least two leaves (%d)." % [place_id, hinges.size()])
	var carcass: Node3D = frame.get_meta("carcass") as Node3D
	_check(carcass.visible and not hinges[0].visible, "Closed, %s shows the model and not the leaves." % place_id)
	var wardrobe: WardrobeScreen = UIManager.open_wardrobe(node)
	await wardrobe.opened
	var angles: Array[float] = wardrobe.door_angles()
	var open: int = 0
	for angle: float in angles:
		if absf(angle) > 1.0:
			open += 1
	_check(angles.size() == hinges.size() and open == hinges.size(), "%s: every leaf should swing open (%s)." % [place_id, str(angles)])
	_check(not carcass.visible and hinges[0].visible, "Open, %s shows its leaves and the inside." % place_id)
	# Leaves swing out to the front (+Z of the wardrobe), not into the wall.
	for hinge: Node3D in hinges:
		var leaf: MeshInstance3D = hinge.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var middle: Vector3 = frame.to_local(leaf.global_transform * leaf.get_aabb().get_center())
		_check(middle.z > hinge.position.z + 0.15, "%s: %s should open towards the room." % [place_id, hinge.name])
	wardrobe.close()
	await wardrobe.closed
	await get_tree().process_frame
	_check(carcass.visible and not hinges[0].visible, "Closed again, %s shows the model." % place_id)
