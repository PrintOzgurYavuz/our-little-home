extends Node

const HOUSE_SCENE: PackedScene = preload("res://scenes/house/house.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting villa architecture tests.")
	var house: Node3D = HOUSE_SCENE.instantiate() as Node3D
	get_tree().root.add_child(house)
	await get_tree().physics_frame
	var villa: VillaGroundFloor = house.get_node_or_null("VillaGroundFloor") as VillaGroundFloor
	_check(villa != null, "House must contain the data-driven ground floor.")
	if villa == null:
		_finish(house)
		return
	_check(villa.layout_data.has("rooms"), "The villa layout JSON should load successfully.")
	_check(house.get_node_or_null("LivingRoom/PhotoCamera") != null, "The existing living-room camera must remain.")
	_check(house.get_node_or_null("LivingRoom/living_frame_01") == null, "The old living-room frames were removed in favour of the gallery walls.")
	for room_id: String in ["master", "girl", "boy", "ensuite", "uphall", "balcony"]:
		_check(_has_room_floor(room_id, 1), "Upper floor is missing the '%s' room." % room_id)
	_check(_approximately(float(villa.layout_data.get("floor_height", 0.0)), 3.0), "Floor height must come from the layout.")
	_check(_approximately(float(villa.layout_data.get("wall_height", 0.0)), 2.7), "Wall height must come from the layout.")

	_check_room_floor_coverage(villa)
	_check_wall_geometry(villa)
	_check_wall_openings(villa)
	_check_photo_surfaces(villa)
	_check_staircase(villa)
	_check_furniture(villa)
	_check_stairwell_void(villa)
	_check_safety_railings()
	await _check_doorways_clear(villa)
	_check_room_cameras(house, villa)
	_check_artworks(villa)
	_check_furniture_fronts(villa)
	await _check_stair_walkability(villa)
	await _check_exterior(villa)

	if _failures.is_empty():
		print("Villa architecture tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
	_finish(house)


func _check_room_floor_coverage(villa: VillaGroundFloor) -> void:
	var floor_bodies: Array[Node] = get_tree().get_nodes_in_group("villa_floors")
	_check(not floor_bodies.is_empty(), "Every room should have generated floor collision.")
	var floor_areas: Dictionary = {0: 0.0, 1: 0.0}
	var room_ids: Dictionary = {}
	for floor_node: Node in floor_bodies:
		var body: StaticBody3D = floor_node as StaticBody3D
		if body == null:
			_fail("A generated floor is not a StaticBody3D.")
			continue
		var mesh_node: MeshInstance3D = body.get_node_or_null("MeshInstance3D") as MeshInstance3D
		var collision: CollisionShape3D = body.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if mesh_node == null or collision == null or not mesh_node.mesh is BoxMesh or not collision.shape is BoxShape3D:
			_fail("%s needs matching visible and collision floor geometry." % body.name)
			continue
		var mesh_size: Vector3 = (mesh_node.mesh as BoxMesh).size
		var collision_size: Vector3 = (collision.shape as BoxShape3D).size
		if mesh_size.distance_to(collision_size) > 0.001:
			_fail("%s floor collision does not match its mesh." % body.name)
		var floor_index: int = int(body.get_meta("floor_index", -1))
		floor_areas[floor_index] = float(floor_areas.get(floor_index, 0.0)) + mesh_size.x * mesh_size.z
		room_ids["%d:%s" % [floor_index, str(body.get_meta("room_id", ""))]] = true
	var plan: Vector2 = _plan_size(villa)
	_check(_approximately(float(floor_areas[0]), plan.x * plan.y), "Ground-floor rooms should cover the whole %s m plan without overlap." % plan)
	_check(
		_approximately(float(floor_areas[1]), _expected_upper_floor_area(villa)),
		"Upper rooms and balcony should exclude the stairwell void and the stair headroom."
	)
	for room_id: String in ["living", "kitchen", "study", "hall", "wc", "stair"]:
		_check(room_ids.has("0:%s" % room_id), "Ground floor is missing the '%s' room." % room_id)
	for room_id: String in ["master", "girl", "boy", "ensuite", "uphall", "balcony"]:
		_check(room_ids.has("1:%s" % room_id), "Upper floor is missing the '%s' room." % room_id)


func _expected_upper_floor_area(villa: VillaGroundFloor) -> float:
	# Upper floor (14 m x 10 m) plus balcony, minus the JSON stairwell void.
	var void_bounds: Rect2 = _room_rect(villa, "1", "void")
	var balcony: Rect2 = _room_rect(villa, "1", "balcony")
	var plan: Vector2 = _plan_size(villa)
	var kept_area: float = plan.x * plan.y + balcony.get_area() - void_bounds.get_area()
	var headroom: Rect2 = villa._stair_headroom_block()
	var void_east: float = void_bounds.end.x
	var extra_width: float = headroom.end.x - maxf(headroom.position.x, void_east)
	if extra_width > 0.0:
		kept_area -= extra_width * headroom.size.y
	return kept_area


func _has_room_floor(room_id: String, floor_index: int) -> bool:
	for floor_node: Node in get_tree().get_nodes_in_group("villa_floors"):
		if (
			int(floor_node.get_meta("floor_index", -1)) == floor_index
			and str(floor_node.get_meta("room_id", "")) == room_id
		):
			return true
	return false


func _check_wall_geometry(villa: VillaGroundFloor) -> void:
	var panel_nodes: Array[Node] = get_tree().get_nodes_in_group("villa_architecture_panels")
	_check(not panel_nodes.is_empty(), "Ground-floor walls should be generated from JSON.")
	var wall_indices: Dictionary = {0: {}, 1: {}}
	for panel_node: Node in panel_nodes:
		var panel: StaticBody3D = panel_node as StaticBody3D
		if panel == null:
			_fail("A generated wall panel is not a StaticBody3D.")
			continue
		var mesh_node: MeshInstance3D = panel.get_node_or_null("MeshInstance3D") as MeshInstance3D
		var collision: CollisionShape3D = panel.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if mesh_node == null or collision == null or not mesh_node.mesh is BoxMesh or not collision.shape is BoxShape3D:
			_fail("%s needs matching visible wall and collision geometry." % panel.name)
			continue
		var mesh_size: Vector3 = (mesh_node.mesh as BoxMesh).size
		var collision_size: Vector3 = (collision.shape as BoxShape3D).size
		if mesh_size.distance_to(collision_size) > 0.001:
			_fail("%s wall collision does not match its mesh." % panel.name)
		if not panel.has_meta("wall_index") or not panel.has_meta("wall_thickness"):
			_fail("%s is missing source wall metadata." % panel.name)
			continue
		var wall_index: int = int(panel.get_meta("wall_index"))
		var floor_index: int = int(panel.get_meta("floor_index", -1))
		if floor_index < 0 or floor_index > 1:
			_fail("%s is missing its source floor metadata." % panel.name)
			continue
		wall_indices[floor_index][wall_index] = true
		var source_walls: Array = villa.layout_data["walls"][str(floor_index)]
		var expected_thickness: float = float(source_walls[wall_index]["thickness"])
		if not _approximately(float(panel.get_meta("wall_thickness")), expected_thickness):
			_fail("%s does not use its JSON wall thickness." % panel.name)
		if float(panel.get_meta("top")) > float(villa.layout_data["wall_height"]) + 0.001:
			_fail("%s exceeds the configured wall height." % panel.name)
	for floor_index: int in range(2):
		var source_walls: Array = villa.layout_data["walls"][str(floor_index)]
		_check(
			wall_indices[floor_index].size() == source_walls.size(),
			"Every floor-%d JSON wall definition should generate geometry." % floor_index
		)


func _check_wall_openings(villa: VillaGroundFloor) -> void:
	var panels: Array[Node] = get_tree().get_nodes_in_group("villa_architecture_panels")
	for floor_index: int in range(2):
		var source_walls: Array = villa.layout_data["walls"][str(floor_index)]
		for wall_index: int in range(source_walls.size()):
			var wall: Dictionary = source_walls[wall_index]
			for opening_variant: Variant in wall["openings"]:
				var opening: Dictionary = opening_variant
				var opening_height: Vector2 = villa._opening_heights(str(opening["kind"]))
				var along: float = (float(opening["start"]) + float(opening["end"])) / 2.0
				var vertical: float = (opening_height.x + opening_height.y) / 2.0
				var has_solid_panel: bool = false
				for panel_node: Node in panels:
					var panel: StaticBody3D = panel_node as StaticBody3D
					if (
						int(panel.get_meta("floor_index", -1)) != floor_index
						or int(panel.get_meta("wall_index", -1)) != wall_index
					):
						continue
					if (
						along > float(panel.get_meta("along_start"))
						and along < float(panel.get_meta("along_end"))
						and vertical > float(panel.get_meta("bottom"))
						and vertical < float(panel.get_meta("top"))
					):
						has_solid_panel = true
						break
				_check(
					not has_solid_panel,
					"Floor %d %s opening must be an actual gap in generated wall geometry."
					% [floor_index, str(opening["kind"])]
				)


func _check_photo_surfaces(villa: VillaGroundFloor) -> void:
	var surfaces: Array[Node] = get_tree().get_nodes_in_group("photo_placement_surfaces")
	var expected_ids: Dictionary = {}
	var has_ground_surface: bool = false
	var has_upper_surface: bool = false
	for surface_node: Node in surfaces:
		if not surface_node is PhotoPlacementSurface:
			continue
		var surface: PhotoPlacementSurface = surface_node as PhotoPlacementSurface
		# Gallery walls keep their exact JSON ids (e.g. G01_living_west).
		_check(
			surface.surface_id.begins_with("villa.floor") or surface.surface_id.begins_with("villa.fridge.door.") or surface.is_in_group("villa_gallery_walls"),
			"Wall surfaces need stable floor/wall IDs; got '%s'." % surface.surface_id
		)
		_check(not expected_ids.has(surface.surface_id), "Placement surface IDs must be unique.")
		expected_ids[surface.surface_id] = true
		if surface.surface_id.begins_with("villa.floor0."):
			has_ground_surface = true
		elif surface.surface_id.begins_with("villa.floor1."):
			has_upper_surface = true
		_check(surface.collision_layer == 0, "Wall interaction surfaces should stay inactive unless carrying a photo.")
		_check(surface.usable_size.x > 0.01 and surface.usable_size.y > 0.01, "Placement surfaces need positive bounds.")
	_check(not expected_ids.is_empty(), "Eligible wall surfaces should be registered for supported solid wall panels.")
	_check(has_ground_surface, "Ground-floor placement surface IDs must remain available.")
	_check(has_upper_surface, "Upper-floor photo placement surfaces should be registered.")
	_check(villa.get_child_count() > surfaces.size(), "Generated architecture should coexist with placement surfaces.")


func _check_staircase(villa: VillaGroundFloor) -> void:
	var staircase: StaticBody3D = villa.get_node_or_null("Place_staircase/VillaStaircase") as StaticBody3D
	_check(staircase != null, "The JSON staircase room should generate a physical staircase.")
	if staircase == null:
		return
	_check(_approximately(float(staircase.get_meta("run", 0.0)), _room_rect(villa, "0", "stair").size.x), "Stairs should span the JSON stair-room run.")
	_check(_approximately(float(staircase.get_meta("rise", 0.0)), 3.0), "Stairs should rise one full floor height.")
	var stair_rect: Rect2 = _room_rect(villa, "0", "stair")
	_check(_approximately(float(staircase.get_meta("width", 0.0)), stair_rect.size.y), "Stairs should use the JSON stair room width.")
	var steps: Array[Node] = get_tree().get_nodes_in_group("villa_stair_steps")
	_check(steps.size() == int(staircase.get_meta("step_count", 0)), "The staircase should show each individual tread.")
	var ramp: CollisionShape3D = staircase.get_node_or_null("WalkableStairRamp") as CollisionShape3D
	_check(ramp != null and ramp.shape is BoxShape3D, "The stairs need continuous walkable collision between floors.")
	_check(staircase.global_position.is_zero_approx(), "Wrapping the stairs as a studio piece must not move them.")
	_check(get_tree().get_nodes_in_group("villa_stair_soffit").size() == 1, "The open space under the stairs needs a painted underside.")
	_check(villa.get_node_or_null("UnderStairHeadroomBlock") != null, "Too-low headroom under the stairs must be blocked.")
	_check(villa.get_node_or_null("UnderStairSideWall") == null, "The wall under the stairs was removed on request.")


func _check_furniture(villa: VillaGroundFloor) -> void:
	var items: Array = villa.layout_data["furniture"]
	var placed: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group("villa_furniture"):
		var item_id: String = str(node.get_meta("furniture_id", ""))
		_check(not placed.has(item_id), "Furniture id '%s' was generated more than once." % item_id)
		placed[item_id] = node
		_check(node.get_child_count() > 0, "Furniture '%s' should have visible parts." % item_id)
	_check(placed.size() == items.size(), "Every JSON furniture entry should be generated once.")
	for item_variant: Variant in items:
		var item: Dictionary = item_variant
		var item_id: String = str(item["id"])
		_check(placed.has(item_id), "Furniture '%s' is missing." % item_id)
		if not placed.has(item_id):
			continue
		var node: Node3D = placed[item_id] as Node3D
		var expected_position := Vector3(
			(float(item["x0"]) + float(item["x1"])) * 0.5,
			int(item["floor"]) * float(villa.layout_data["floor_height"]) + float(item.get("elevation", 0.0)),
			(float(item["y0"]) + float(item["y1"])) * 0.5
		)
		_check(node.position.distance_to(expected_position) <= 0.001, "Furniture '%s' is not at its JSON position." % item_id)
		var collision: StaticBody3D = node.get_node_or_null("Collision") as StaticBody3D
		var walks_through: bool = item_id.begins_with("rug") or item_id == "shower_base" or not bool(item.get("collision", true))
		_check((collision == null) == walks_through, "Furniture '%s' collision does not match its type." % item_id)
		if VillaFurniture.model_name_for(item_id) != "":
			_check(node.get_node_or_null("Model") != null, "Furniture '%s' should use its KayKit model." % item_id)


func _room_rect(villa: VillaGroundFloor, floor_key: String, room_id: String) -> Rect2:
	for room_variant: Variant in villa.layout_data["rooms"][floor_key]:
		var room: Dictionary = room_variant
		if str(room["id"]) == room_id:
			var start := Vector2(float(room["x0"]), float(room["y0"]))
			return Rect2(start, Vector2(float(room["x1"]), float(room["y1"])) - start)
	_fail("Layout is missing room '%s' on floor %s." % [room_id, floor_key])
	return Rect2()


func _check_stairwell_void(villa: VillaGroundFloor) -> void:
	# Shrink slightly so floor pieces that only touch the void edge do not count.
	var void_bounds: Rect2 = _room_rect(villa, "1", "void").grow(-0.01)
	for floor_node: Node in get_tree().get_nodes_in_group("villa_floors"):
		if int(floor_node.get_meta("floor_index", -1)) != 1:
			continue
		var bounds: Rect2 = floor_node.get_meta("floor_bounds")
		_check(
			not bounds.intersects(void_bounds),
			"Upper floor geometry must leave the stairwell void genuinely open."
		)


func _check_safety_railings() -> void:
	_check(
		not get_tree().get_nodes_in_group("villa_safety_railings").is_empty(),
		"The balcony should have collision-backed safety railings."
	)
	_check(
		get_tree().get_nodes_in_group("villa_stair_railings").is_empty(),
		"The staircase has no hand rails any more (owner's wish); the upper guardrail stays."
	)
	var has_stairwell_rail: bool = false
	# Owner's wish: the stairwell rails stand fully on the floor, flush with
	# the edge of the opening, never hanging over the drop.
	for rail: Node in get_tree().get_nodes_in_group("villa_safety_railings"):
		var rail_name: String = str(rail.name)
		if rail_name.begins_with("StairwellNorthRail"):
			_check(absf((rail as Node3D).global_position.z + 0.04 - 11.0) < 0.002, "%s should be flush with the stairwell edge (z %.3f)." % [rail_name, (rail as Node3D).global_position.z])
		elif rail_name.begins_with("StairwellEastRail"):
			_check(absf((rail as Node3D).global_position.x - 0.04 - 14.25) < 0.002, "%s should be flush with the stairwell edge (x %.3f)." % [rail_name, (rail as Node3D).global_position.x])
	for rail: Node in get_tree().get_nodes_in_group("villa_safety_railings"):
		if str(rail.name) == "StairwellNorthRail":
			has_stairwell_rail = true
	_check(has_stairwell_rail, "The upper stairwell void should have a guardrail facing the upper hall.")


func _check_stair_walkability(villa: VillaGroundFloor) -> void:
	var stair: Rect2 = _room_rect(villa, "0", "stair")
	var lane_z: float = stair.get_center().y
	var bottom_x: float = stair.end.x
	var top_x: float = stair.position.x
	var player: CharacterBody3D = CharacterBody3D.new()
	player.name = "StairNavigationProbe"
	player.floor_snap_length = 0.2
	var capsule: CollisionShape3D = CollisionShape3D.new()
	capsule.position.y = 0.9
	var capsule_shape: CapsuleShape3D = CapsuleShape3D.new()
	capsule_shape.radius = 0.3
	capsule_shape.height = 1.8
	capsule.shape = capsule_shape
	player.add_child(capsule)
	get_tree().root.add_child(player)
	await get_tree().physics_frame
	# Start on the hall floor just east of the bottom step and walk west.
	await _walk_stairs(player, Vector3(bottom_x + 0.6, 0.05, lane_z), -2.5, 240)
	print("Stair ascent probe position: ", player.global_position, " grounded=", player.is_on_floor())
	_check(
		player.global_position.x < top_x + 0.6 and player.global_position.y > 2.7,
		"A player should be able to walk up from the ground floor onto the upper hallway."
	)
	# Start on the upper hall just west of the top step and walk east.
	await _walk_stairs(player, Vector3(top_x - 0.6, 3.02, lane_z), 2.5, 240)
	print("Stair descent probe position: ", player.global_position, " grounded=", player.is_on_floor())
	_check(
		player.global_position.x > bottom_x - 0.3 and player.global_position.y < 0.5,
		"A player should be able to walk down from the upper floor onto the ground floor."
	)
	player.queue_free()
	await get_tree().physics_frame


## The neighbourhood around the plot is visual only: batched, no collision,
## and no surrounding land plane lies over the plot (it once hid the pool).
func _check_neighbourhood(site: Dictionary) -> void:
	var neighbourhood: Node = get_tree().root.find_child("Neighbourhood", true, false)
	_check(neighbourhood != null, "The villa should have a neighbourhood around the plot.")
	if neighbourhood == null:
		return
	_check(int(neighbourhood.get("house_count")) >= 40, "The neighbourhood should have neighbour houses (got %d)." % int(neighbourhood.get("house_count")))
	_check(neighbourhood.get_child_count() <= 120, "Neighbourhood parts should stay batched (got %d nodes)." % neighbourhood.get_child_count())
	var plot_rect: Rect2 = neighbourhood.get("plot_area")
	for child: Node in neighbourhood.get_children():
		if child is NeighbourhoodPeople:
			continue  # the neighbours themselves (creatures_test)
		if child is TownTraffic:
			continue  # the cars, solid on purpose (traffic_test)
		if child.get_node_or_null(Seat.NODE_NAME) is Seat:
			continue  # a park bench's seat marker (seat_test)
		_check(child is MultiMeshInstance3D, "Neighbourhood node '%s' should be a MultiMesh batch." % child.name)
		_check(child.find_children("*", "CollisionObject3D").is_empty(), "The neighbourhood must not add collision.")
	var exterior: Node = neighbourhood.get_parent()
	for child: Node in exterior.get_children():
		if not child.name.begins_with("SurroundingLand"):
			continue
		# Solid land with collision (a box body), so there is ground everywhere.
		_check(child is StaticBody3D, "Surrounding land '%s' should be solid ground." % child.name)
		if not child is StaticBody3D:
			continue
		var land: StaticBody3D = child
		var land_mesh: MeshInstance3D = null
		for land_child: Node in land.get_children():
			if land_child is MeshInstance3D:
				land_mesh = land_child
		_check(land_mesh != null and land_mesh.mesh is BoxMesh, "Surrounding land '%s' needs a box mesh." % child.name)
		if land_mesh == null or not land_mesh.mesh is BoxMesh:
			continue
		var box_size: Vector3 = (land_mesh.mesh as BoxMesh).size
		var half: Vector2 = Vector2(box_size.x, box_size.z) / 2.0
		var land_rect: Rect2 = Rect2(Vector2(land.position.x, land.position.z) - half, half * 2.0)
		_check(not land_rect.grow(-0.05).intersects(plot_rect.grow(-0.05)), "Surrounding land '%s' must not cover the plot." % child.name)


func _check_exterior(villa: VillaGroundFloor) -> void:
	var site: Dictionary = villa.layout_data["site"]
	_check(
		get_tree().get_nodes_in_group("villa_trees").size() == (site["trees"] as Array).size(),
		"Every JSON tree should be generated once."
	)
	_check(not get_tree().get_nodes_in_group("villa_roof").is_empty(), "The villa needs a roof.")
	_check_neighbourhood(site)
	var lights: int = get_tree().get_nodes_in_group("villa_room_lights").size()
	_check(lights >= 6 and lights <= 14, "Interior lamps should stay within a small budget (got %d)." % lights)
	for light: Node in get_tree().get_nodes_in_group("villa_room_lights"):
		_check(not (light as Light3D).shadow_enabled, "Room lamps should not cast shadows.")
	var space: PhysicsDirectSpaceState3D = villa.get_world_3d().direct_space_state
	var origin: Vector2 = Vector2(float(site["house_origin_on_plot"][0]), float(site["house_origin_on_plot"][1]))
	var terrace: Array = site["terrace"]
	var terrace_point: Vector2 = Vector2(
		(float(terrace[0]) + float(terrace[2])) / 2.0, (float(terrace[1]) + float(terrace[3])) / 2.0
	) - origin
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(terrace_point.x, 2.0, terrace_point.y), Vector3(terrace_point.x, -2.0, terrace_point.y)
	))
	_check(
		not hit.is_empty() and absf((hit["position"] as Vector3).y) < 0.05,
		"The terrace should be walkable at house floor level."
	)
	# The pool can be entered; a player at the bottom must be able to walk
	# east up the steps and back onto the deck.
	var pool: Array = site["pool"]
	var pool_rect: Rect2 = Rect2(
		Vector2(float(pool[0]), float(pool[1])) - origin,
		Vector2(float(pool[2]) - float(pool[0]), float(pool[3]) - float(pool[1]))
	)
	var probe: CharacterBody3D = CharacterBody3D.new()
	var capsule: CollisionShape3D = CollisionShape3D.new()
	capsule.position.y = 0.9
	var capsule_shape: CapsuleShape3D = CapsuleShape3D.new()
	capsule_shape.radius = 0.3
	capsule_shape.height = 1.8
	capsule.shape = capsule_shape
	probe.add_child(capsule)
	probe.floor_snap_length = 0.2
	get_tree().root.add_child(probe)
	probe.global_position = Vector3(pool_rect.get_center().x, -1.25, pool_rect.get_center().y)
	await get_tree().physics_frame
	var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	for _frame: int in range(200):
		probe.velocity.y = 0.0 if probe.is_on_floor() else probe.velocity.y - gravity / 60.0
		probe.velocity.x = 2.5
		probe.velocity.z = 0.0
		probe.move_and_slide()
		await get_tree().physics_frame
	print("Pool exit probe position: ", probe.global_position)
	_check(
		probe.global_position.y > -0.1 and probe.global_position.x > pool_rect.end.x,
		"A player in the pool should be able to walk out via the steps."
	)
	probe.queue_free()
	await get_tree().physics_frame


func _walk_stairs(
	player: CharacterBody3D,
	start: Vector3,
	horizontal_speed: float,
	physics_frames: int
) -> void:
	player.global_position = start
	player.velocity = Vector3.ZERO
	await get_tree().physics_frame
	for _frame: int in range(physics_frames):
		if not player.is_on_floor():
			player.velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) / 60.0
		else:
			player.velocity.y = 0.0
		player.velocity.x = horizontal_speed
		player.velocity.z = 0.0
		player.move_and_slide()
		await get_tree().physics_frame


## Photos can be chosen in every lived-in room: each has a PhotoCamera
## standing on a piece of furniture (not floating, not inside it).
## Paintings, posters, mirror and TV: one per layout entry, image present,
## and a physics query with the photo placement mask hits them (no photo can
## be placed over a painting).
func _check_artworks(villa: VillaGroundFloor) -> void:
	var entries: Array = villa.layout_data.get("artworks", [])
	var bodies: Array[Node] = get_tree().get_nodes_in_group("villa_artworks")
	_check(entries.size() >= 15 and bodies.size() == entries.size(), "Every artwork entry should be built once (%d/%d)." % [bodies.size(), entries.size()])
	var space: PhysicsDirectSpaceState3D = villa.get_world_3d().direct_space_state
	for node: Node in bodies:
		var body: StaticBody3D = node
		var art: String = str(body.get_meta("art"))
		if art != "tv" and art != "mirror":
			_check(ResourceLoader.exists("res://assets/art/%s.png" % art), "Artwork image '%s' should exist." % art)
		var query: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
		query.position = body.global_position
		query.collision_mask = PhotoPlacementSurface.PLACEMENT_COLLISION_MASK
		var hits: Array = space.intersect_point(query, 8)
		var blocked: bool = false
		for hit: Dictionary in hits:
			if hit.get("collider") == body:
				blocked = true
		_check(blocked, "Artwork '%s' should block photo placement." % body.name)
		_check(body.collision_mask == 0 and (body.collision_layer & 1) == 0, "Artwork '%s' must not collide with the player." % body.name)
	# Two artworks on the same wall must not overlap.
	for a_index: int in range(entries.size()):
		for b_index: int in range(a_index + 1, entries.size()):
			var a: Dictionary = entries[a_index]
			var b: Dictionary = entries[b_index]
			if int(a["floor"]) != int(b["floor"]) or a["axis"] != b["axis"] or not is_equal_approx(float(a["fixed"]), float(b["fixed"])) or float(a["normal"]) != float(b["normal"]):
				continue
			var ra: Rect2 = Rect2(float(a["along"]) - float(a["w"]) / 2.0, float(a["y"]) - float(a["h"]) / 2.0, float(a["w"]), float(a["h"]))
			var rb: Rect2 = Rect2(float(b["along"]) - float(b["w"]) / 2.0, float(b["y"]) - float(b["h"]) / 2.0, float(b["w"]), float(b["h"]))
			_check(not ra.intersects(rb), "Artworks '%s' and '%s' overlap." % [a["id"], b["id"]])


## Cabinets face into the room (their back to the nearest wall), and no
## kitchen cabinet door overlaps the oven front.
func _check_furniture_fronts(villa: VillaGroundFloor) -> void:
	var expected: Dictionary = {"hall_console": Vector3(1, 0, 0), "shoe_bench": Vector3(1, 0, 0), "sideboard": Vector3(1, 0, 0), "nightstand_r": Vector3(0, 0, -1), "nightstand_boy_a": Vector3(-1, 0, 0), "tv_unit": Vector3(1, 0, 0), "toilet": Vector3(0, 0, -1), "wardrobe_master": Vector3(-1, 0, 0)}
	for node: Node in get_tree().get_nodes_in_group("villa_furniture"):
		var item_id: String = str(node.get_meta("furniture_id", ""))
		if not expected.has(item_id):
			continue
		var holder: Node3D = node.get_node_or_null("Model") if node.get_node_or_null("Model") != null else node.get_node_or_null("Body")
		_check(holder != null, "Furniture '%s' should have a turned Model/Body." % item_id)
		if holder != null:
			var front: Vector3 = holder.global_transform.basis * Vector3(0, 0, 1)
			_check(front.normalized().distance_to(expected[item_id]) < 0.05, "Furniture '%s' should face %s (faces %s)." % [item_id, expected[item_id], front])
	var counter: Node = villa.find_child("counter_east", true, false)
	_check(counter != null, "The kitchen run should exist.")
	if counter == null:
		return
	var oven: MeshInstance3D = counter.find_child("OvenBody", true, false)
	var oven_half: float = (oven.mesh as BoxMesh).size.z / 2.0
	for child: Node in counter.get_children():
		if child.name.begins_with("CabinetDoor"):
			var door: MeshInstance3D = child
			var gap: float = absf(door.position.z - oven.position.z) - (door.mesh as BoxMesh).size.z / 2.0 - oven_half
			_check(gap >= -0.001, "Kitchen door '%s' overlaps the oven." % door.name)


func _check_room_cameras(house: Node, villa: VillaGroundFloor) -> void:
	var cameras: Array[Node] = house.find_children("*", "PhotoCamera", true, false)
	var space: PhysicsDirectSpaceState3D = villa.get_world_3d().direct_space_state
	var floor_height: float = float(villa.layout_data.get("floor_height", 3.0))
	for room_id: String in ["living", "kitchen", "study", "hall", "master", "girl", "boy", "uphall", "balcony"]:
		var found: Node3D = null
		for floor_key: String in villa.layout_data["rooms"].keys():
			for room: Dictionary in villa.layout_data["rooms"][floor_key]:
				if str(room["id"]) != room_id:
					continue
				var base_y: float = float(floor_key) * floor_height
				for camera: Node in cameras:
					var p: Vector3 = (camera as Node3D).global_position
					if p.x > float(room["x0"]) and p.x < float(room["x1"]) and p.z > float(room["y0"]) and p.z < float(room["y1"]) and p.y > base_y and p.y < base_y + 2.5:
						found = camera as Node3D
		_check(found != null, "Room '%s' should have a photo camera." % room_id)
		if found == null:
			continue
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(found.global_position, found.global_position + Vector3(0.0, -0.4, 0.0))
		query.exclude = [(found as CollisionObject3D).get_rid()]
		var hit: Dictionary = space.intersect_ray(query)
		_check(
			not hit.is_empty() and found.global_position.y - 0.09 - hit.position.y < 0.03,
			"The %s camera should rest on furniture (gap %s)." % [room_id, "none" if hit.is_empty() else str(found.global_position.y - 0.09 - hit.position.y)]
		)


## Every door must be walkable (no furniture or photo surface in it) and no
## gallery or photo-string wall may run across a door opening.
func _check_doorways_clear(villa: VillaGroundFloor) -> void:
	var space: PhysicsDirectSpaceState3D = villa.get_world_3d().direct_space_state
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	var floor_height: float = float(villa.layout_data.get("floor_height", 3.0))
	var walls: Dictionary = villa.layout_data.get("walls", {})
	# Every doorway has a hinged door; it must open and close, and an open door
	# must leave the doorway clear.
	# Doors of the house itself (the garage door and garden gate are extra).
	var doors: Array[Node] = villa.get_tree().get_nodes_in_group("house_doors").filter(
		func(node: Node) -> bool: return (node as HouseDoor).door_id.contains("|")
	)
	var door_count: int = 0
	for floor_key: String in walls.keys():
		for wall: Dictionary in walls[floor_key]:
			for opening: Dictionary in wall.get("openings", []):
				if str(opening.get("kind", "")) == "door":
					door_count += 1
	_check(doors.size() == door_count, "Every doorway should have a door (%d of %d)." % [doors.size(), door_count])
	for door_node: Node in doors:
		var door: HouseDoor = door_node as HouseDoor
		var closed_basis: Basis = door.global_transform.basis
		door.set_open(not door.is_open, false)
		_check(not door.global_transform.basis.is_equal_approx(closed_basis), "Door %s should swing when used." % door.door_id)
		door.set_open(true, false)
	await villa.get_tree().physics_frame
	await villa.get_tree().physics_frame
	for floor_key: String in walls.keys():
		var base_y: float = float(floor_key) * floor_height
		for wall: Dictionary in walls[floor_key]:
			var start: Vector2 = Vector2(float(wall["from"][0]), float(wall["from"][1]))
			var end: Vector2 = Vector2(float(wall["to"][0]), float(wall["to"][1]))
			var direction: Vector2 = (end - start).normalized()
			var normal: Vector2 = Vector2(-direction.y, direction.x)
			for opening: Dictionary in wall.get("openings", []):
				if str(opening.get("kind", "")) != "door":
					continue
				var middle: Vector2 = start + direction * (float(opening["start"]) + float(opening["end"])) / 2.0
				for depth: float in [-0.7, 0.0, 0.7]:
					var point: Vector2 = middle + normal * depth
					var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
					query.shape = capsule
					query.transform = Transform3D(Basis(), Vector3(point.x, base_y + 0.95, point.y))
					var hits: Array[Dictionary] = space.intersect_shape(query, 4)
					_check(
						hits.is_empty(),
						"Door at %s (floor %s) is blocked by %s." % [middle, floor_key, "" if hits.is_empty() else str(hits[0].collider.name)]
					)
				for gallery: Dictionary in villa.layout_data.get("gallery_walls", []):
					if int(gallery.get("floor", 0)) != int(floor_key):
						continue
					var on_x_line: bool = str(gallery.get("axis", "")) == "x"
					var fixed: float = float(gallery.get("fixed", 0.0))
					var wall_is_x_line: bool = is_equal_approx(start.x, end.x)
					if on_x_line != wall_is_x_line or not is_equal_approx(fixed, start.x if on_x_line else start.y):
						continue
					var along_start: float = (start.y if on_x_line else start.x) + float(opening["start"])
					var along_end: float = (start.y if on_x_line else start.x) + float(opening["end"])
					var low: float = minf(float(gallery["from"]), float(gallery["to"]))
					var high: float = maxf(float(gallery["from"]), float(gallery["to"]))
					_check(
						high <= along_start + 0.01 or low >= along_end - 0.01,
						"Gallery wall %s runs across a door opening." % gallery.get("id", "")
					)


## Outer size of the plan from the ground-floor walls.
func _plan_size(villa: VillaGroundFloor) -> Vector2:
	var size: Vector2 = Vector2.ZERO
	for wall: Dictionary in villa.layout_data["walls"]["0"]:
		for point: Array in [wall["from"], wall["to"]]:
			size = size.max(Vector2(float(point[0]), float(point[1])))
	return size


func _approximately(first: float, second: float) -> bool:
	return absf(first - second) <= 0.001


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)


func _fail(message: String) -> void:
	_failures.append(message)


func _finish(house: Node) -> void:
	if is_instance_valid(house):
		house.queue_free()
	if _failures.is_empty():
		get_tree().quit(0)
	else:
		get_tree().quit(1)
