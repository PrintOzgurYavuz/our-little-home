extends Node
## Sitting and lying: pieces people use get a Seat from their kind rule (not
## from where they stand), the player sits at the right height facing away
## from the back, lies on beds head to the bed head, stands up again in a
## free spot, and a seat follows its piece when the piece is swapped for a
## library model or moved. Park benches have seats too.
## Nothing is saved: furniture changes are previews only.

const NEIGHBOURHOOD = preload("res://scripts/house/villa_neighbourhood.gd")

var _failures: int = 0


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)


func _seat_of(places: FurniturePlaces, place_id: String) -> Seat:
	var node: Node3D = places.place_node(place_id)
	return node.get_node_or_null(Seat.NODE_NAME) as Seat if node != null else null


func _run() -> void:
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(game)
	for i: int in 6:
		await get_tree().physics_frame
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	var player: PlayerController = get_tree().get_first_node_in_group("player") as PlayerController
	_check(places != null and player != null, "The game needs its furniture places and the player.")
	if places == null or player == null:
		_finish()
		return
	# Seats come from the kind rules: every sofa, chair, bed and lounger has one.
	var with_seat: int = 0
	for place_id: String in places.place_ids():
		var spec: Variant = FurniturePlaces.kind_rule(places.place_kind(place_id)).get("seat")
		var seat: Seat = _seat_of(places, place_id)
		_check((spec != null) == (seat != null), "Place %s (%s) should have a seat only if its kind has one." % [place_id, places.place_kind(place_id)])
		if seat != null:
			with_seat += 1
			_check(seat.collision_layer == Seat.LAYER and seat.collision_mask == 0, "A seat is only for the interaction ray.")
			_check(not seat.slots().is_empty(), "%s should have a spot to sit." % place_id)
	_check(with_seat >= 15, "Most seating should have seats (have %d)." % with_seat)
	_check((player.collision_mask & Seat.LAYER) == 0, "The player must not bump into seat boxes.")
	_check((InteractionController.INTERACTION_COLLISION_MASK & Seat.LAYER) != 0, "The interaction ray must see seats.")

	await _check_sit(player, places, "sofa")
	await _check_sit(player, places, "armchair_w")
	for place_id: String in places.place_ids():
		if places.place_kind(place_id) == "dining_chair":
			await _check_sit(player, places, place_id)
			break
	await _check_lie(player, places, "bed_master")
	for place_id: String in places.place_ids():
		if places.place_kind(place_id) == "garden_lounger":
			await _check_lie(player, places, place_id)
			break

	# The ray from in front of the sofa finds its seat, not the sofa's block.
	var sofa: Seat = _seat_of(places, "sofa")
	if sofa != null:
		var slot: Dictionary = sofa.nearest_slot(sofa.piece().global_position)
		var target: Vector3 = (slot["feet"] as Vector3) + Vector3.UP * 0.4
		var eye: Vector3 = target + (slot["forward"] as Vector3) * 1.6 + Vector3.UP * 1.1
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(eye, target + (target - eye) * 0.2, InteractionController.INTERACTION_COLLISION_MASK, [player.get_rid()])
		var hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(query)
		_check(not hit.is_empty() and hit["collider"] is Seat, "Looking at the sofa should offer to sit (hit %s)." % (str(hit.get("collider")) if not hit.is_empty() else "nothing"))
		_check(sofa.get_prompt_text() == "Sit down", "The sofa says Sit down.")
		var bed: Seat = _seat_of(places, "bed_master")
		_check(bed != null and bed.get_prompt_text() == "Lie down", "A bed says Lie down.")

	# The seat belongs to the piece: a library sofa keeps it, at its own height.
	if sofa != null:
		var before: float = (sofa.nearest_slot(sofa.piece().global_position)["feet"] as Vector3).y
		var choice: String = places.candidates("sofa")[0]
		places.preview("sofa", choice)
		await get_tree().process_frame
		var seat_after: Seat = _seat_of(places, "sofa")
		_check(seat_after == sofa, "Swapping the sofa keeps its seat.")
		var after: float = (sofa.nearest_slot(sofa.piece().global_position)["feet"] as Vector3).y
		print("Sofa feet before %.3f, with %s %.3f" % [before, choice, after])
		await _check_sit(player, places, "sofa")
		places.discard_preview()
		await get_tree().process_frame
		# Moving the piece moves its seat.
		var node: Node3D = places.place_node("sofa")
		var home: Vector3 = node.global_position
		var old_spot: Vector3 = sofa.nearest_slot(home)["feet"]
		node.global_position = home + Vector3(0.5, 0.0, 0.0)
		var new_spot: Vector3 = sofa.nearest_slot(home + Vector3(0.5, 0.0, 0.0))["feet"]
		_check(absf((new_spot - old_spot).x - 0.5) < 0.05, "A moved sofa takes its seat along.")
		node.global_position = home

	# Park benches.
	var benches: int = 0
	for seat_node: Node in get_tree().get_nodes_in_group(Seat.GROUP):
		if String(seat_node.get_parent().name).begins_with("ParkBench"):
			benches += 1
			var spot: Dictionary = (seat_node as Seat).slots()[0]
			_check(absf((spot["feet"] as Vector3).y - (float(NEIGHBOURHOOD.PARK_BENCH_SEAT) - Seat.SIT_DROP)) < 0.01, "A park bench sitter sits on the seat.")
	_check(benches == 4, "The four park benches have seats (%d)." % benches)
	_finish()


## Sits down on a place and checks the body: thighs on the seat, facing away
## from the back, and standing up again in a free spot.
func _check_sit(player: PlayerController, places: FurniturePlaces, place_id: String) -> void:
	var seat: Seat = _seat_of(places, place_id)
	_check(seat != null, "%s should have a seat." % place_id)
	if seat == null:
		return
	var start: Vector3 = (seat.slots()[0]["feet"] as Vector3) + (seat.slots()[0]["forward"] as Vector3) * 1.2
	start.y = places.place_node(place_id).global_position.y + 0.05
	player.global_position = start
	await get_tree().physics_frame
	_check(player.sit_on(seat), "Sitting on %s should work." % place_id)
	for i: int in 50:
		await get_tree().process_frame
	_check(player.is_seated() and player.avatar.action == "Sit", "%s: the character sits." % place_id)
	var slot: Dictionary = seat.nearest_slot(player.global_position)
	var thigh: Vector3 = player.avatar.bone_position("UpperLeg.L")
	var knee: Vector3 = player.avatar.bone_position("LowerLeg.L")
	var seat_top: float = (slot["feet"] as Vector3).y + Seat.SIT_DROP
	print("%s: seat top %.3f, hip joint %.3f, knee %.3f" % [place_id, seat_top, thigh.y, knee.y])
	_check(thigh.y - seat_top > 0.02 and thigh.y - seat_top < 0.12, "%s: the thighs rest on the seat (hip %.2f, seat %.2f)." % [place_id, thigh.y, seat_top])
	var forward: Vector3 = slot["forward"]
	_check((knee - thigh).normalized().dot(forward) > 0.8, "%s: the knees point away from the back." % place_id)
	var back: Vector3 = places.place_node(place_id).global_basis * (places.place_node(place_id).get_meta("back_direction", Vector3.BACK) as Vector3)
	_check(forward.dot(back) < -0.9, "%s: the sitter faces away from the back." % place_id)
	player.stand_up()
	await get_tree().physics_frame
	_check(not player.is_seated() and player.avatar.action == "", "%s: standing up ends sitting." % place_id)
	_check(player.global_position.distance_to(slot["feet"]) > 0.3, "%s: the player steps off the seat." % place_id)


func _check_lie(player: PlayerController, places: FurniturePlaces, place_id: String) -> void:
	var seat: Seat = _seat_of(places, place_id)
	_check(seat != null and (seat.pose == "Lie" or seat.pose == "Recline"), "%s should be for lying." % place_id)
	if seat == null:
		return
	var node: Node3D = places.place_node(place_id)
	var start: Vector3 = node.global_position + (node.global_basis * Vector3.RIGHT) * 1.6
	start.y = node.global_position.y + 0.05
	player.global_position = start
	await get_tree().physics_frame
	_check(player.sit_on(seat), "Lying on %s should work." % place_id)
	for i: int in 50:
		await get_tree().process_frame
	_check(player.avatar.action == seat.pose, "%s: the character lies down." % place_id)
	var hips: Vector3 = player.avatar.bone_position("Hips")
	var head: Vector3 = player.avatar.bone_position("Head")
	var foot: Vector3 = player.avatar.bone_position("Foot.L")
	var slot: Dictionary = seat.nearest_slot(player.global_position)
	var top: float = (slot["feet"] as Vector3).y + Seat.LIE_DROP
	var back: Vector3 = node.global_basis * (node.get_meta("back_direction", Vector3.BACK) as Vector3)
	var footprint: Vector3 = node.get_meta("footprint", Vector3.ONE)
	var local_head: Vector3 = node.global_transform.affine_inverse() * head
	var local_foot: Vector3 = node.global_transform.affine_inverse() * foot
	print("%s: top %.3f, hips %.3f, head %s, foot %s, footprint %s" % [place_id, top, hips.y, local_head, local_foot, footprint])
	_check(hips.y - top > 0.04 and hips.y - top < 0.16, "%s: the body lies on the top (hips %.2f, top %.2f)." % [place_id, hips.y, top])
	var flat_head: Vector3 = (head - hips) * Vector3(1.0, 0.0, 1.0)
	_check(flat_head.normalized().dot(back) > 0.8, "%s: the head points to the bed head." % place_id)
	if seat.pose == "Recline":
		# The back rests on the raised backrest: the head well above the hips.
		_check(head.y - hips.y > 0.3, "%s: reclining raises the head (%.2f)." % [place_id, head.y - hips.y])
	else:
		_check(absf(head.y - hips.y) < 0.12, "%s: lying keeps the head level (%.2f)." % [place_id, head.y - hips.y])
	for point: Vector3 in [local_head, local_foot]:
		_check(absf(point.x) <= footprint.x / 2.0 + 0.05 and absf(point.z) <= footprint.z / 2.0 + 0.05, "%s: the whole body is on the piece (%s)." % [place_id, point])
	player.stand_up()
	await get_tree().physics_frame
	_check(not player.is_seated(), "%s: getting up works." % place_id)


func _finish() -> void:
	if _failures == 0:
		print("Seat tests passed.")
		get_tree().quit(0)
	else:
		print("Seat tests failed: %d" % _failures)
		get_tree().quit(1)
