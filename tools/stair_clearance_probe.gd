extends Node
## Walks a player-sized capsule up the stairs (standing on the ramp) and along
## the upper hall next to the stairwell, and lists anything it would touch.
## Run: godot --headless --path . --scene res://tools/stair_clearance_probe.tscn

const RADIUS: float = 0.35
const HEIGHT: float = 1.8

func _ready() -> void:
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	add_child(game)
	for i: int in 5:
		await get_tree().physics_frame
	var stair: StaticBody3D = get_tree().get_first_node_in_group("villa_staircase") as StaticBody3D
	var player: Node = get_tree().get_first_node_in_group("player")
	var space: PhysicsDirectSpaceState3D = stair.get_world_3d().direct_space_state
	var shape: CapsuleShape3D = CapsuleShape3D.new()
	shape.radius = RADIUS
	shape.height = HEIGHT
	var hits: Dictionary = {}
	# On the stairs: x from 15.6 (foot) to 8.6 (top landing), lanes across the width.
	for lane: float in [11.40, 11.75, 12.10]:
		var x: float = 15.6
		while x >= 8.6:
			var ramp_y: float = clampf((15.5 - x) / 6.5 * 3.0, 0.0, 3.0)
			_probe(space, shape, Vector3(x, ramp_y + 0.06 + HEIGHT / 2.0, lane), [stair.get_rid()], player, hits, "stairs lane %.2f" % lane)
			x -= 0.1
	# Upper hall next to the stairwell rail (outside the stairs).
	for x2: float in [8.4, 8.8, 9.2, 10.0, 12.0, 14.0]:
		_probe(space, shape, Vector3(x2, 3.0 + 0.06 + HEIGHT / 2.0, 10.55), [], player, hits, "upper hall z 10.55")
	# Ground floor beside and under the stairs.
	for z: float in [10.55, 11.2, 11.75]:
		var free_x: Array = []
		var gx: float = 15.8
		while gx >= 8.0:
			var before: int = hits.size()
			var local: Dictionary = {}
			_probe(space, shape, Vector3(gx, 0.06 + HEIGHT / 2.0, z), [], player, local, "g")
			if local.is_empty():
				free_x.append(snappedf(gx, 0.01))
			gx -= 0.25
		print("ground z %.2f free at x: %s" % [z, free_x])
	for key: String in hits:
		print("HIT ", key, " ", hits[key])
	print("done, %d distinct hits" % hits.size())
	get_tree().quit()


func _probe(space: PhysicsDirectSpaceState3D, shape: Shape3D, at: Vector3, exclude: Array, player: Node, hits: Dictionary, label: String) -> void:
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, at)
	query.collision_mask = 1
	var rids: Array[RID] = []
	for rid: RID in exclude:
		rids.append(rid)
	if player is CollisionObject3D:
		rids.append((player as CollisionObject3D).get_rid())
	query.exclude = rids
	for hit: Dictionary in space.intersect_shape(query, 8):
		var collider: Node = hit["collider"] as Node
		var key: String = "%s | %s" % [label, collider.name]
		if not hits.has(key):
			hits[key] = "first at x=%.2f y=%.2f" % [at.x, at.y]
