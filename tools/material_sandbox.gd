extends Node
## Material sandbox: opens the real game and sets a few library models on the
## terrace as customisable objects, so the material system can be tried by hand.
## Choices are saved to a sandbox file, never to the real object_materials.json.
##
## Play it (windowed):
##   godot --path . --scene res://tools/material_sandbox.tscn
## Walk up to a piece, aim at it and press E. Esc or Close leaves the panel.
##
## Screenshot mode (for checking without a person):
##   godot --path . --scene res://tools/material_sandbox.tscn -- <output folder>

const SANDBOX_FILE: String = "user://cache/material_sandbox/object_materials.json"
## object_id, asset id, position (x, z on the terrace), turn in degrees.
const PIECES: Array = [
	["sandbox:sofa_a", "sofa_01", Vector2(3.0, -1.6), 180.0],
	["sandbox:sofa_b", "sofa_01", Vector2(6.0, -1.6), 180.0],
	["sandbox:armchair", "armchair_industrial_01", Vector2(8.6, -1.6), 180.0],
	["sandbox:coffee_table", "coffee_table_02", Vector2(4.5, -3.0), 0.0],
	["sandbox:sofa_luxury", "sofa_luxury_01", Vector2(11.2, -1.6), 180.0],
	["sandbox:table_lamp", "table_lamp_01", Vector2(13.2, -1.6), 0.0],
	["sandbox:sideboard", "sideboard_01", Vector2(15.2, -1.6), 180.0],
]
## On the lawn north of the terrace, facing the house and the pieces.
const PLAYER_START: Vector3 = Vector3(8.0, 0.9, -4.6)

var _original_file: String = ""
var _game: Node


func _ready() -> void:
	_original_file = SaveManager._object_materials_file
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SANDBOX_FILE.get_base_dir()))
	SaveManager._object_materials_file = SANDBOX_FILE
	SaveManager._load_object_materials()
	_game = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(_game)
	for i: int in 6:
		await get_tree().process_frame
	for piece: Array in PIECES:
		var object: CustomizableObject = CustomizableObject.from_asset(piece[0], piece[1])
		if object == null:
			continue
		_game.add_child(object)
		object.global_position = Vector3(piece[2].x, 0.0, piece[2].y)
		object.rotation_degrees.y = float(piece[3])
	var player: Node = get_tree().get_first_node_in_group("player")
	if player is Node3D:
		(player as Node3D).global_position = PLAYER_START
		(player as Node3D).rotation.y = PI
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.is_empty():
		await _take_shots(args[0], player)
		get_tree().quit()


func _exit_tree() -> void:
	# Put the real save file back for anything that runs after the sandbox.
	if _original_file != "":
		SaveManager._object_materials_file = _original_file
		SaveManager._load_object_materials()


func _take_shots(out_dir: String, player: Node) -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	if player != null:
		player.process_mode = Node.PROCESS_MODE_DISABLED
	var camera: Camera3D = Camera3D.new()
	camera.fov = 60.0
	_game.add_child(camera)
	camera.global_position = Vector3(8.5, 2.4, -7.2)
	camera.look_at(Vector3(8.5, 0.4, -1.2), Vector3.UP)
	camera.make_current()
	await _save(out_dir, "01_original")
	# Sofa B in navy velvet with walnut legs; sofa A must stay as it was.
	var sofa_b: CustomizableObject = _find("sandbox:sofa_b")
	var luxury: CustomizableObject = _find("sandbox:sofa_luxury")
	if sofa_b != null:
		for slot_id: String in sofa_b.slot_ids():
			match sofa_b.slot_category(slot_id):
				"fabric":
					sofa_b.preview_material(slot_id, "fabric_velvet_navy")
				"wood":
					sofa_b.preview_material(slot_id, "wood_walnut")
		print("sofa_b slots: ", sofa_b.slot_ids())
	if luxury != null:
		for slot_id: String in luxury.slot_ids():
			if luxury.slot_category(slot_id) == "fabric":
				luxury.preview_material(slot_id, "leather_cognac")
	await _save(out_dir, "02_preview")
	# The panel itself on the armchair.
	var armchair: CustomizableObject = _find("sandbox:armchair")
	if armchair != null:
		UIManager.open_material_panel(armchair)
		var panel: MaterialPanel = UIManager._material_panel
		for slot_id: String in armchair.slot_ids():
			if armchair.slot_category(slot_id) == "leather":
				panel.set_slot(slot_id)
				panel.preview_material("leather_oxblood")
		await _save(out_dir, "03_panel")
		panel.close_panel()
	if sofa_b != null:
		sofa_b.discard_preview()
	if luxury != null:
		luxury.discard_preview()
	print("saved sandbox shots")
	await _check_aim(player, sofa_b)


## Stands the player in front of a piece and reports what the interaction ray
## hits, then presses interact the way the game does.
func _check_aim(player: Node, object: CustomizableObject) -> void:
	if not player is Node3D or object == null:
		return
	player.process_mode = Node.PROCESS_MODE_INHERIT
	var body: Node3D = player as Node3D
	body.global_position = object.global_position + Vector3(0.0, 0.9, -1.6)
	body.rotation.y = PI
	var controllers: Array[Node] = player.find_children("*", "InteractionController", true, false)
	if controllers.is_empty():
		print("aim check: no interaction controller")
		return
	var controller: InteractionController = controllers[0] as InteractionController
	var camera: Node3D = controller.get_parent() as Node3D
	for i: int in 10:
		# Look down at the seat, as the mouse would.
		player.set("_look_pitch", deg_to_rad(-50.0))
		if camera != null:
			camera.rotation.x = deg_to_rad(-50.0)
		await get_tree().physics_frame
	await get_tree().process_frame
	var ray: RayCast3D = controller.get_node("RayCast3D") as RayCast3D
	ray.force_raycast_update()
	print("aim check: ray from %s to %s hits %s; paused=%s; player at %s" % [ray.global_position, ray.to_global(ray.target_position), ray.get_collider(), AppManager.is_paused, body.global_position])
	var hit: Node = controller.current_target
	print("aim check: target = %s, prompt = %s" % [hit.get_class() + ":" + str(hit.name) if hit != null else "none", hit.get_prompt_text() if hit is Interactable else ""])
	if hit is CustomizeTarget:
		var event: InputEventAction = InputEventAction.new()
		event.action = "interact"
		event.pressed = true
		Input.parse_input_event(event)
		for i: int in 4:
			await get_tree().process_frame
		print("aim check: panel open after interact = %s" % UIManager.is_material_panel_open())
		UIManager.close_material_panel()


func _find(object_id: String) -> CustomizableObject:
	for node: Node in get_tree().get_nodes_in_group(CustomizableObject.GROUP):
		if node is CustomizableObject and (node as CustomizableObject).object_id == object_id:
			return node
	return null


func _save(out_dir: String, shot_name: String) -> void:
	for i: int in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out_dir.path_join(shot_name + ".jpg"), 0.85)
	print("saved ", shot_name)
