extends Node
## Quick check of photo surfaces: left-handed (mirroring) walls and the
## corkboard rule. Run: godot --headless --path . --scene res://tools/board_rule_probe.tscn

func _ready() -> void:
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 5:
		await get_tree().physics_frame
	var left_handed: int = 0
	var total: int = 0
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		total += 1
		if (node as Node3D).global_transform.basis.determinant() < 0.0:
			left_handed += 1
	print("surfaces=%d left_handed=%d" % [total, left_handed])
	var boards: Array = get_tree().get_nodes_in_group("photo_pin_boards")
	print("boards=%d" % boards.size())
	for board_node: Node in boards:
		var board: LetterBoard = board_node as LetterBoard
		var host: PhotoPlacementSurface = null
		for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
			var s: PhotoPlacementSurface = node as PhotoPlacementSurface
			if not s._boards_on_face().filter(func(e: Dictionary) -> bool: return e["board"] == board).is_empty():
				host = s
				break
		if host == null:
			print("%s: no photo surface behind it" % board.spot_id)
			continue
		var c: Vector3 = host.to_local(board.global_position)
		var outer: Vector2 = board.get_outer_size() / 2.0
		var side: float = -1.0 if c.x > 0.0 else 1.0
		print("%s host=%s usable=%s board_local=%s" % [board.spot_id, host.name, host.usable_size, c])
		var cases: Dictionary = {
			"centre_on_cork": Vector3(c.x, c.y + 0.1, 0.0),
			"over_frame_edge": Vector3(c.x + side * outer.x, c.y, 0.0),
			"fully_beside": Vector3(c.x + side * (outer.x + 0.25), c.y, 0.0),
		}
		for label: String in cases:
			var world: Vector3 = host.to_global(cases[label])
			var placement: Dictionary = host.placement_from_world_position(world, 0.0, "probe")
			print("%s %s: z=%.3f error='%s'" % [board.spot_id, label, float(placement["position"][2]), host.get_preview_error()])
	get_tree().quit()
