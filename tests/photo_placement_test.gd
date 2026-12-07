extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/main/game.tscn")

var _failures: Array[String] = []
var _created_memory_ids: Array[String] = []
var _memory_file_snapshot: Dictionary
var _memory_backup_snapshot: Dictionary
var _memory_temp_snapshot: Dictionary
var _source_image_path: String = "user://cache/photo_placement_test.png"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_adaptive_polaroid_dimensions()
	_memory_file_snapshot = _snapshot_file(SaveManager.DATA_FILE)
	_memory_backup_snapshot = _snapshot_file(SaveManager.DATA_FILE + ".bak")
	_memory_temp_snapshot = _snapshot_file(SaveManager.DATA_FILE + ".tmp")
	if (
		not bool(_memory_file_snapshot["readable"])
		or not bool(_memory_backup_snapshot["readable"])
		or not bool(_memory_temp_snapshot["readable"])
		or not SaveManager._memory_store_writable
	):
		push_error("Could not safely preserve the local memory store; aborting photo placement tests.")
		get_tree().quit(1)
		return

	var game: Node = GAME_SCENE.instantiate()
	get_tree().root.add_child(game)
	preload("res://tests/test_frame_fixture.gd").add_living_room_frames(game)
	await get_tree().physics_frame
	var player: PlayerController = game.get_node("Player")
	var interactor: InteractionController = player.get_node("Camera3D/InteractionController")
	var memory_ui: MemoryUI = game.get_node("MemoryUI")
	var carry: PhotoCarryController = player.photo_carry_controller
	var interactor_hud: InteractionHUD = interactor.interaction_hud
	_check(
		interactor_hud.crosshair.visible,
		"The crosshair should be visible during normal gameplay."
	)
	interactor_hud.set_crosshair_state(true, 1)
	_check(
		interactor_hud.crosshair._indicator_color == CrosshairIndicator.VALID_COLOR,
		"The crosshair should use green feedback for a valid target."
	)
	interactor_hud.set_crosshair_state(true, -1)
	_check(
		interactor_hud.crosshair._indicator_color == CrosshairIndicator.INVALID_COLOR,
		"The crosshair should use red feedback for an invalid target."
	)
	interactor_hud.set_crosshair_state(true)
	var frames: Array[PhotoFrame] = _available_frames()
	_check(frames.size() >= 3, "At least three unique empty prepared frame slots are required.")
	if frames.size() < 3:
		await _finish(game)
		return

	var cache_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("user://cache")
	)
	_check(cache_error == OK, "Could not create the temporary photo directory.")
	if cache_error != OK:
		await _finish(game)
		return
	var source_image: Image = Image.create(32, 24, false, Image.FORMAT_RGBA8)
	source_image.fill(Color(0.82, 0.47, 0.28, 1.0))
	var source_image_error: Error = source_image.save_png(_source_image_path)
	_check(source_image_error == OK, "Could not create the photo placement test image.")
	if source_image_error != OK:
		await _finish(game)
		return

	var first_memory: MemoryRecord = _create_memory(
		"Placement first photo", "A description to preserve.", "Family", 980001, _source_image_path
	)
	var second_memory: MemoryRecord = _create_memory(
		"Placement second photo", "Another description.", "Holidays", 980002
	)
	var third_memory: MemoryRecord = _create_memory(
		"Placement third photo", "A third description.", "Home", 980003
	)
	if first_memory == null or second_memory == null or third_memory == null:
		await _finish(game)
		return
	var first_metadata: Dictionary = first_memory.to_dictionary()
	var stored_image_path: String = SaveManager.MEDIA_DIRECTORY.path_join(
		first_memory.image_ref.trim_prefix("local://")
	)
	_check(
		first_memory.image_ref.begins_with("local://") and FileAccess.file_exists(stored_image_path),
		"The test photo should be stored through SaveManager before placement."
	)

	var start_result: Dictionary = carry.start_carry(first_memory.id)
	_check(not start_result.has("error"), "The first photo should start carrying.")
	frames[0].interact(interactor)
	_check(not carry.is_carrying(), "Successful placement should clear the carry state.")
	_check(
		SaveManager.get_memory_for_frame(frames[0].frame_id) == first_memory,
		"The carried photo should be assigned to the targeted empty frame."
	)
	var mounted_material: StandardMaterial3D = frames[0].photograph.material_override as StandardMaterial3D
	_check(
		mounted_material != null
		and mounted_material.albedo_texture == SaveManager.load_memory_image(first_memory),
		"The frame should display the assigned memory's existing managed image."
	)
	_check(_metadata_matches(first_memory, first_metadata), "Placement must preserve memory identity and metadata.")
	_check(FileAccess.file_exists(stored_image_path), "Placement must not delete the original managed photo.")
	SaveManager._load_memories()
	frames[0]._refresh_photo()
	first_memory = SaveManager.get_memory(first_memory.id)
	_check(
		first_memory != null and first_memory.frame_id == frames[0].frame_id,
		"Photo placement should persist after reloading the memory store."
	)
	_check(
		_metadata_matches(first_memory, first_metadata),
		"Reloading a placed photo must preserve its original data."
	)

	_check(not carry.start_carry(second_memory.id).has("error"), "The second photo should start carrying.")
	frames[0].interact(interactor)
	_check(
		carry.carried_memory_id == second_memory.id
		and SaveManager.get_memory_for_frame(frames[0].frame_id).id == first_memory.id
		and interactor.interaction_hud.is_panel_open,
		"An occupied frame must reject another carried photo and explain why."
	)
	interactor.interaction_hud.close_panel()
	carry.clear_carry()

	frames[0].interact(interactor)
	_check(UIManager.is_photo_viewer_open(), "An occupied frame should retain its existing photo viewer behavior.")
	await get_tree().process_frame
	await get_tree().process_frame
	_check(
		not interactor_hud.crosshair.visible,
		"The crosshair should be hidden while the photo viewer is open."
	)
	_check(
		memory_ui._viewer_title.text == first_memory.title,
		"The existing viewer should display the assigned photo's title."
	)
	_check(
		memory_ui._pickup_photo_button.visible,
		"The occupied-photo viewer should offer a pickup action when the player is not carrying."
	)

	SaveManager._memory_store_writable = false
	memory_ui._pickup_photo_button.pressed.emit()
	_check(
		UIManager.is_photo_viewer_open()
		and not carry.is_carrying()
		and SaveManager.get_memory_for_frame(frames[0].frame_id).id == first_memory.id,
		"Failed unassignment must leave the photo mounted and not start carrying."
	)
	SaveManager._memory_store_writable = true

	var polaroid: PolaroidPhoto = carry.get_child(0) as PolaroidPhoto
	carry._polaroid = null
	memory_ui._pickup_photo_button.pressed.emit()
	_check(
		UIManager.is_photo_viewer_open()
		and not carry.is_carrying()
		and SaveManager.get_memory_for_frame(frames[0].frame_id).id == first_memory.id,
		"If carry startup fails after unassignment, the previous frame assignment must be restored."
	)
	carry._polaroid = polaroid

	memory_ui._pickup_photo_button.pressed.emit()
	_check(
		not UIManager.is_photo_viewer_open()
		and carry.is_carrying()
		and carry.carried_memory_id == first_memory.id,
		"Picking up a mounted photo should close the viewer and carry the same memory."
	)
	_check(
		SaveManager.get_memory(first_memory.id).frame_id == "",
		"Successful pickup should persist an empty frame assignment."
	)
	_check(
		_metadata_matches(SaveManager.get_memory(first_memory.id), first_metadata),
		"Pickup must preserve the original memory ID, image reference, title, description, and metadata."
	)
	_check(FileAccess.file_exists(stored_image_path), "Pickup must not delete the original managed photo.")
	SaveManager._load_memories()
	first_memory = SaveManager.get_memory(first_memory.id)
	_check(first_memory != null and first_memory.frame_id == "", "Photo pickup should persist after reloading the store.")

	var placement_surface: PhotoPlacementSurface = _available_surface(first_memory.id)
	_check(placement_surface != null, "A supported wall placement surface should be available.")
	if placement_surface == null:
		await _finish(game)
		return
	var has_opening_surface: bool = false
	var villa: VillaGroundFloor = game.get_node("House/VillaGroundFloor") as VillaGroundFloor
	var walls: Array = villa.layout_data["walls"]["0"]
	for surface_node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		if not surface_node is PhotoPlacementSurface:
			continue
		var surface: PhotoPlacementSurface = surface_node as PhotoPlacementSurface
		for wall_index: int in range(walls.size()):
			if not walls[wall_index]["openings"].is_empty():
				has_opening_surface = has_opening_surface or surface.surface_id.begins_with(
					"villa.floor0.wall.%02d.segment." % wall_index
				)
	_check(
		has_opening_surface,
		"Solid wall panels around windows and openings should be explicitly registered."
	)
	var free_placement: Dictionary = _find_open_surface_placement(placement_surface, first_memory.id)
	_check(not free_placement.is_empty(), "A clear location should be available on the wall.")
	if free_placement.is_empty():
		await _finish(game)
		return
	carry.update_placement_preview(
		placement_surface,
		placement_surface.to_global(Vector3(
			free_placement["position"][0],
			free_placement["position"][1],
			0.0
		))
	)
	_check(
		carry._placement_preview.visible,
		"A valid wall target should display the actual Polaroid placement preview."
	)
	var preview_card_material: StandardMaterial3D = (
		carry._placement_preview.card_back.material_override as StandardMaterial3D
	)
	_check(
		preview_card_material != null
		and preview_card_material.albedo_color == Color(0.55, 0.9, 0.63, 0.58),
		"A valid placement preview should be tinted green."
	)
	carry.update_placement_preview(
		placement_surface,
		placement_surface.to_global(Vector3(100.0, free_placement["position"][1], 0.0))
	)
	preview_card_material = carry._placement_preview.card_back.material_override as StandardMaterial3D
	_check(
		preview_card_material != null
		and preview_card_material.albedo_color == Color(1.0, 0.42, 0.32, 0.58),
		"An invalid placement preview should be tinted red."
	)
	carry.update_placement_preview(
		placement_surface,
		placement_surface.to_global(Vector3(
			free_placement["position"][0],
			free_placement["position"][1],
			0.0
		))
	)
	var unsupported_placement: Dictionary = free_placement.duplicate(true)
	unsupported_placement["position"] = [
		placement_surface.usable_size.x,
		free_placement["position"][1],
		free_placement["position"][2],
	]
	_check(
		placement_surface.validate_photo_placement(
			first_memory.id,
			unsupported_placement["position"],
			unsupported_placement["rotation"],
			unsupported_placement["scale"]
		) != "",
		"Wall placement bounds should reject unsupported positions."
	)
	var blocker: StaticBody3D = StaticBody3D.new()
	blocker.collision_layer = 1
	var blocker_shape: CollisionShape3D = CollisionShape3D.new()
	var blocker_box: BoxShape3D = BoxShape3D.new()
	blocker_box.size = Vector3(0.12, 0.12, 0.04)
	blocker_shape.shape = blocker_box
	blocker.add_child(blocker_shape)
	get_tree().root.add_child(blocker)
	blocker.global_transform = placement_surface.global_transform * Transform3D(
		Basis.IDENTITY,
		Vector3(
			free_placement["position"][0],
			free_placement["position"][1],
			free_placement["position"][2]
		)
	)
	await get_tree().physics_frame
	_check(
		placement_surface.validate_photo_placement(
			first_memory.id,
			free_placement["position"],
			free_placement["rotation"],
			free_placement["scale"]
		) != "",
		"Placement should reject furniture or other solid obstacles overlapping the photo."
	)
	blocker.queue_free()
	await get_tree().physics_frame
	var valid_rotation_before: float = carry.get_placement_rotation()
	Input.action_press("photo_rotate_clockwise")
	carry._process(0.25)
	Input.action_release("photo_rotate_clockwise")
	var clockwise_rotation: float = carry.get_placement_rotation()
	_check(
		clockwise_rotation > valid_rotation_before,
		"R should rotate the placement preview in the clockwise direction."
	)
	Input.action_press("photo_rotate_counterclockwise")
	carry._process(0.5)
	Input.action_release("photo_rotate_counterclockwise")
	var counterclockwise_rotation: float = carry.get_placement_rotation()
	_check(
		counterclockwise_rotation < clockwise_rotation,
		"Q should rotate the placement preview in the opposite direction."
	)
	carry._placement_rotation = PI / 4.0
	carry._target_placement_rotation = PI / 4.0
	var rotated_basis: Basis = placement_surface.global_basis * Basis.from_euler(
		Vector3(0.0, 0.0, carry.get_placement_rotation())
	)
	_check(
		rotated_basis.z.is_equal_approx(placement_surface.global_basis.z),
		"Placement rotation should remain around the wall's local normal."
	)
	placement_surface.interact_at(
		interactor,
		placement_surface.to_global(Vector3(
			free_placement["position"][0],
			free_placement["position"][1],
			0.0
		))
	)
	_check(not carry.is_carrying(), "Successful free placement should clear the carry state.")
	_check(
		SaveManager.get_memory(first_memory.id).placement.get("surface_id", "") == placement_surface.surface_id,
		"The free placement should persist its stable wall surface ID."
	)
	_check(
		is_equal_approx(
			float(SaveManager.get_memory(first_memory.id).placement["rotation"][2]),
			PI / 4.0
		),
		"The chosen in-plane rotation should be persisted with the placement."
	)
	free_placement["rotation"] = [0.0, 0.0, PI / 4.0]
	free_placement["position"][2] = 0.013
	_check(
		_metadata_matches(SaveManager.get_memory(first_memory.id), first_metadata),
		"Free placement must preserve the memory's identity and metadata."
	)
	_check(
		FileAccess.file_exists(stored_image_path),
		"Free placement must not duplicate or delete the original image."
	)
	_check(
		SaveManager.place_memory_on_surface(second_memory.id, free_placement).has("error"),
		"A second photo must not occupy the same wall position."
	)
	var invalid_placement: Dictionary = free_placement.duplicate(true)
	invalid_placement["position"] = [100.0, 0.0, 0.045]
	_check(
		SaveManager.place_memory_on_surface(second_memory.id, invalid_placement).has("error"),
		"Out-of-bounds wall placements must be rejected."
	)
	var invalid_surface: Dictionary = free_placement.duplicate(true)
	invalid_surface["surface_id"] = "missing.wall.surface"
	_check(
		SaveManager.place_memory_on_surface(second_memory.id, invalid_surface).has("error"),
		"Unknown wall surface IDs must be rejected."
	)
	var invalid_transform: Dictionary = free_placement.duplicate(true)
	invalid_transform["scale"] = [1.0, NAN, 1.0]
	_check(
		not SaveManager.is_valid_surface_placement_data(invalid_transform),
		"Non-finite placement transforms must be rejected."
	)
	_check(
		SaveManager.place_memory_on_surface("memory_missing_surface_test", free_placement).has("error"),
		"Unknown memory IDs must be rejected without changing any record."
	)
	_check(
		SaveManager.assign_memory_to_frame(first_memory.id, frames[1].frame_id).has("error"),
		"A wall-placed photo must not simultaneously occupy a prepared frame."
	)
	var legacy_data: Dictionary = first_metadata.duplicate(true)
	legacy_data.erase("placement")
	var legacy_record: MemoryRecord = MemoryRecord.new(legacy_data)
	_check(
		legacy_record.placement.is_empty(),
		"Legacy memory records without a placement field should remain unplaced."
	)
	var legacy_placement: Dictionary = free_placement.duplicate(true)
	legacy_placement.erase("rotation")
	_check(
		SaveManager.is_valid_surface_placement_data(legacy_placement),
		"Existing placement data without a rotation field should remain valid."
	)
	second_memory.placement = {
		"surface_id": "removed.wall.surface",
		"position": [0.0, 0.0, 0.045],
		"rotation": [0.0, 0.0, 0.0],
		"scale": [1.0, 1.0, 1.0],
	}
	_check(SaveManager._write_memories() == "", "Could not write missing-surface recovery fixture.")
	var recovery_result: Dictionary = SaveManager.reconcile_missing_photo_surfaces()
	_check(
		not recovery_result.has("error")
		and SaveManager.get_memory(second_memory.id) != null
		and SaveManager.get_memory(second_memory.id).placement.is_empty(),
		"A missing wall surface should clear only placement and preserve the memory."
	)

	SaveManager._load_memories()
	placement_surface._sync_placed_photos()
	first_memory = SaveManager.get_memory(first_memory.id)
	_check(
		first_memory.placement.get("surface_id", "") == placement_surface.surface_id,
		"Free placement should persist after reloading the memory store."
	)
	_check(
		is_equal_approx(
			float(first_memory.placement["rotation"][2]), PI / 4.0
		),
		"Reloading the memory store should preserve the placed photo rotation."
	)
	var free_photo: FreePlacedPhoto = _find_free_photo(placement_surface, first_memory.id)
	_check(free_photo != null, "A saved free placement should restore its physical Polaroid.")
	if free_photo == null:
		await _finish(game)
		return
	_check(
		free_photo.polaroid.has_loaded_texture(),
		"The physical wall Polaroid should load its image through SaveManager."
	)
	free_photo.interact(interactor)
	_check(
		UIManager.is_photo_viewer_open() and memory_ui._pickup_photo_button.visible,
		"Interacting with a mounted Polaroid should open the existing viewer and offer pickup."
	)
	# The gallery closes the viewer; open the wall photo's viewer again after it.
	_test_gallery(memory_ui)
	free_photo.interact(interactor)
	_test_viewer_edit(memory_ui, first_memory, free_placement)
	var carried_photo_visual: PolaroidPhoto = carry._polaroid
	carry._polaroid = null
	memory_ui._pickup_photo_button.pressed.emit()
	_check(
		UIManager.is_photo_viewer_open()
		and not carry.is_carrying()
		and _placement_matches(SaveManager.get_memory(first_memory.id).placement, free_placement),
		"If carry startup fails, the previous wall placement must be restored."
	)
	carry._polaroid = carried_photo_visual
	memory_ui._pickup_photo_button.pressed.emit()
	_check(
		not UIManager.is_photo_viewer_open()
		and carry.is_carrying()
		and SaveManager.get_memory(first_memory.id).placement.is_empty(),
		"Picking up a wall Polaroid should persist an empty placement and carry the same memory."
	)
	_check(
		is_equal_approx(carry.get_placement_rotation(), PI / 4.0),
		"Picking up a wall Polaroid should retain its chosen rotation for repositioning."
	)

	var moved_placement: Dictionary = _find_open_surface_placement(
		placement_surface, first_memory.id, free_placement["position"]
	)
	_check(
		not moved_placement.is_empty() and moved_placement["position"] != free_placement["position"],
		"A second clear wall position should be available for repositioning."
	)
	if not moved_placement.is_empty():
		SaveManager._memory_store_writable = false
		placement_surface.interact_at(
			interactor,
			placement_surface.to_global(Vector3(
				moved_placement["position"][0],
				moved_placement["position"][1],
				0.0
			))
		)
		_check(
			carry.is_carrying() and SaveManager.get_memory(first_memory.id).placement.is_empty(),
			"A failed wall-placement save must leave the Polaroid in the player's hand."
		)
		SaveManager._memory_store_writable = true
		placement_surface.interact_at(
			interactor,
			placement_surface.to_global(Vector3(
				moved_placement["position"][0],
				moved_placement["position"][1],
				0.0
			))
		)
		_check(not carry.is_carrying(), "A successful wall reposition should clear the carry state.")
		moved_placement["position"][2] = 0.013
		SaveManager._load_memories()
		placement_surface._sync_placed_photos()
		first_memory = SaveManager.get_memory(first_memory.id)
		_check(
			_vectors_approximately_equal(
				first_memory.placement.get("position", []), moved_placement["position"]
			),
			"A repositioned photo's local position should survive store reload."
		)
		free_photo = _find_free_photo(placement_surface, first_memory.id)
		if free_photo != null:
			free_photo.interact(interactor)
			memory_ui._pickup_photo_button.pressed.emit()
		_check(
			carry.is_carrying() and SaveManager.get_memory(first_memory.id).placement.is_empty(),
			"The repositioned Polaroid should remain pick-up-able."
		)

	frames[1].interact(interactor)
	_check(
		not carry.is_carrying()
		and SaveManager.get_memory_for_frame(frames[1].frame_id).id == first_memory.id,
		"The picked-up photo should be placeable in another prepared frame."
	)

	_check(not carry.start_carry(third_memory.id).has("error"), "The third photo should start carrying.")
	SaveManager._memory_store_writable = false
	frames[2].interact(interactor)
	_check(
		carry.is_carrying()
		and carry.carried_memory_id == third_memory.id
		and SaveManager.get_memory(third_memory.id).frame_id == ""
		and interactor.interaction_hud.is_panel_open,
		"Failed placement persistence must preserve the held photo and its unplaced record."
	)
	interactor.interaction_hud.close_panel()
	SaveManager._memory_store_writable = true
	frames[2].interact(interactor)
	_check(
		not carry.is_carrying()
		and SaveManager.get_memory_for_frame(frames[2].frame_id).id == third_memory.id,
		"Placement should succeed once the store is writable again."
	)

	SaveManager._load_memories()
	_check(
		SaveManager.get_memory(first_memory.id).frame_id == frames[1].frame_id
		and SaveManager.get_memory(third_memory.id).frame_id == frames[2].frame_id,
		"Final placement states should survive a memory-store reload."
	)
	for frame: PhotoFrame in frames:
		frame._refresh_photo()
	await _test_gallery_walls(game)
	await _test_frame_behind_wall()
	await _test_photo_strings()
	await _finish(game)


func _test_photo_strings() -> void:
	var strings: Array[Node] = get_tree().get_nodes_in_group("photo_string_surfaces")
	_check(strings.size() >= 2, "There should be photo strings in at least two places.")
	if strings.is_empty():
		return
	var surface: PhotoStringSurface = strings[0] as PhotoStringSurface
	var memory: MemoryRecord = _create_memory("String memory", "Hung with a clothespin.", "travel", 42)
	if memory == null:
		_check(false, "The photo string test needs a memory.")
		return
	# Aim a little below the lower string, off-centre and tilted too much.
	var aim_half: float = surface._photo_half_extents(memory.id, 0.0, Vector3.ONE).y
	var aim: Vector3 = surface.to_global(Vector3(0.3, surface.get_string_y(1, 0.3) - aim_half * 1.6, 0.0))
	var placement: Dictionary = surface.placement_from_world_position(aim, 0.6, memory.id)
	var local: Array = placement["position"]
	var half_height: float = surface._photo_half_extents(memory.id, 0.0, Vector3.ONE).y
	var hangs: bool = false
	for row: int in range(surface.string_rows):
		var expected: float = surface.get_string_y(row, float(local[0])) - half_height + PhotoStringSurface.PIN_OVERLAP
		hangs = hangs or absf(float(local[1]) - expected) < 0.001
	_check(hangs, "A photo on a string should snap so it hangs from a string.")
	_check(
		absf(float(placement["rotation"][2])) <= PhotoStringSurface.MAX_HANG_TILT + 0.0001,
		"Hanging photos should only tilt slightly."
	)
	_check(surface.get_preview_error() == "", "The snapped string placement should be valid: %s" % surface.get_preview_error())
	var result: Dictionary = SaveManager.place_memory_on_surface(memory.id, placement)
	_check(not result.has("error"), "Placing on a photo string should save: %s" % str(result.get("error", "")))
	await get_tree().process_frame
	var photo: FreePlacedPhoto = _find_free_photo(surface, memory.id)
	_check(photo != null and photo.has_node("Clothespin"), "A photo on a string should get a clothespin.")
	# Away from the strings the wall behaves like a normal gallery wall.
	var free_memory: MemoryRecord = _create_memory("Wall memory", "Next to the strings.", "travel", 43)
	var full_height: float = half_height * 2.0
	var free_y: float = surface.get_string_y(0, -0.6) - full_height * (PhotoStringSurface.SNAP_BELOW_PHOTOS + 0.6)
	var free_local: Vector3 = Vector3(-0.6, free_y, 0.0)
	_check(surface.snap_row_for(free_local, free_memory.id) == -1, "A photo far below a string should not snap to it.")
	var free_placement: Dictionary = surface.placement_from_world_position(surface.to_global(free_local), 0.3, free_memory.id)
	_check(
		absf(float(free_placement["position"][1]) - free_y) < 0.001 and absf(float(free_placement["rotation"][2]) - 0.3) < 0.001,
		"A free photo beside the strings should keep its position and tilt."
	)
	_check(surface.get_preview_error() == "", "A free spot on a string wall should be valid: %s" % surface.get_preview_error())
	var free_result: Dictionary = SaveManager.place_memory_on_surface(free_memory.id, free_placement)
	_check(not free_result.has("error"), "Placing freely on a string wall should save.")
	await get_tree().process_frame
	var free_photo: FreePlacedPhoto = _find_free_photo(surface, free_memory.id)
	_check(free_photo != null and not free_photo.has_node("Clothespin"), "A free photo should not get a clothespin.")
	# A hanging photo may not overlap the free one.
	var clash: Dictionary = surface.placement_from_world_position(surface.to_global(free_local + Vector3(0.05, full_height * 0.9, 0.0)), 0.0, memory.id)
	if surface.snap_row_for(free_local + Vector3(0.05, full_height * 0.9, 0.0), memory.id) == -1:
		_check(surface.get_preview_error() != "", "Two photos must never overlap on a string wall.")


func _test_gallery_walls(game: Node) -> void:
	var villa: VillaGroundFloor = game.get_node("House/VillaGroundFloor") as VillaGroundFloor
	var expected_ids: Array[String] = []
	for gallery_variant: Variant in villa.layout_data["gallery_walls"]:
		expected_ids.append(str((gallery_variant as Dictionary)["id"]))
	var galleries: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group("villa_gallery_walls"):
		var gallery: PhotoPlacementSurface = node as PhotoPlacementSurface
		_check(gallery != null, "Gallery walls must be PhotoPlacementSurface nodes.")
		if gallery == null:
			continue
		_check(not galleries.has(gallery.surface_id), "Gallery id '%s' was registered twice." % gallery.surface_id)
		galleries[gallery.surface_id] = gallery
	_check(galleries.size() == expected_ids.size(), "Every JSON gallery wall should be registered once.")
	var plan: Vector2 = Vector2.ZERO
	var villa_node: VillaGroundFloor = game.get_node("House/VillaGroundFloor") as VillaGroundFloor
	for wall: Dictionary in villa_node.layout_data["walls"]["0"]:
		for point: Array in [wall["from"], wall["to"]]:
			plan = plan.max(Vector2(float(point[0]), float(point[1])))
	for gallery_id: String in expected_ids:
		_check(galleries.has(gallery_id), "Gallery wall '%s' is missing." % gallery_id)
		if not galleries.has(gallery_id):
			continue
		var gallery: PhotoPlacementSurface = galleries[gallery_id]
		var floor_y: float = float(int(gallery.get_meta("floor_index", 0))) * 3.0
		var bottom: float = gallery.global_position.y - gallery.usable_size.y / 2.0
		_check(absf(bottom - (floor_y + 0.4)) < 0.01, "Gallery '%s' should start 0.4 m above its floor." % gallery_id)
		_check(absf(gallery.usable_size.y - 1.8) < 0.01, "Gallery '%s' should span 0.4-2.2 m." % gallery_id)
		# The surface normal must face into the building, not outside.
		var inside: Vector3 = gallery.global_position + gallery.global_transform.basis.z * 0.5
		_check(
			inside.x > 0.0 and inside.x < plan.x and inside.z > 0.0 and inside.z < plan.y,
			"Gallery '%s' should face into the villa." % gallery_id
		)

	# The interaction ray should hit the gallery, not the generic wall surface behind it.
	# Pause the controller, which otherwise resets surface layers while not carrying.
	var controller: Node = game.get_node("Player/Camera3D/InteractionController")
	controller.set_process(false)
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		(node as PhotoPlacementSurface).collision_layer = 2
	await get_tree().physics_frame
	var living_gallery: PhotoPlacementSurface = galleries.get("G01_living_west")
	if living_gallery != null:
		var normal: Vector3 = living_gallery.global_transform.basis.z
		# Aim below the three prepared living-room frames that hang on this wall.
		var target: Vector3 = living_gallery.global_position + Vector3(0.0, -0.5, 0.0)
		var query := PhysicsRayQueryParameters3D.create(target + normal * 1.0, target - normal * 0.3, 2)
		var hit: Dictionary = living_gallery.get_world_3d().direct_space_state.intersect_ray(query)
		_check(
			hit.get("collider") == living_gallery,
			"The interaction ray should hit the gallery surface first (hit: %s)." % str(hit.get("collider"))
		)
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		(node as PhotoPlacementSurface).collision_layer = 0
	controller.set_process(true)

	var gallery_memory: MemoryRecord = _create_memory("Gallery memory", "Hung on a gallery wall.", "travel", 41)
	var study_gallery: PhotoPlacementSurface = galleries.get("G07_study_west")
	if gallery_memory == null or study_gallery == null:
		_check(false, "Gallery placement test needs a memory and G07_study_west.")
		return
	var outside: Array = [study_gallery.usable_size.x / 2.0 + 0.1, 0.0, 0.045]
	_check(
		study_gallery.validate_photo_placement(gallery_memory.id, outside, [0.0, 0.0, 0.0], [1.0, 1.0, 1.0]) != "",
		"Placement outside a gallery wall span should be rejected."
	)
	var placement: Dictionary = _find_open_surface_placement(study_gallery, gallery_memory.id)
	_check(not placement.is_empty(), "G07_study_west should accept a photo.")
	if placement.is_empty():
		return
	placement["rotation"] = [0.0, 0.0, 0.2]
	var result: Dictionary = SaveManager.place_memory_on_surface(gallery_memory.id, placement)
	_check(not result.has("error"), "Placing on a gallery wall should save: %s" % str(result.get("error", "")))
	await get_tree().process_frame
	_check(_find_free_photo(study_gallery, gallery_memory.id) != null, "A gallery placement should show the photo.")
	SaveManager._load_memories()
	var reloaded: MemoryRecord = SaveManager.get_memory(gallery_memory.id)
	_check(
		reloaded != null and _placement_matches(reloaded.placement, placement),
		"Gallery id, position and rotation should survive a reload."
	)
	_check(reloaded != null and reloaded.frame_id == "", "A gallery placement must not also set a frame id.")


# Regression: a prepared frame on one face of a wall must not block the other face.
func _test_frame_behind_wall() -> void:
	var front: PhotoPlacementSurface = null
	var back: PhotoPlacementSurface = null
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		var surface: PhotoPlacementSurface = node as PhotoPlacementSurface
		if surface == null or not surface.surface_id.begins_with("villa.floor0.") or not surface.surface_id.ends_with(".side_0"):
			continue
		if surface.usable_size.x < 1.5 or surface.usable_size.y < 2.0:
			continue
		var other_id: String = surface.surface_id.trim_suffix(".side_0") + ".side_1"
		for other_node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
			if (other_node as PhotoPlacementSurface).surface_id == other_id:
				front = surface
				back = other_node as PhotoPlacementSurface
		if front != null:
			break
	_check(front != null and back != null, "An interior wall with two photo faces is needed.")
	if front == null or back == null:
		return
	var frame: PhotoFrame = (load("res://scenes/interaction/photo_frame.tscn") as PackedScene).instantiate() as PhotoFrame
	frame.frame_id = "test_frame_behind_wall"
	back.add_child(frame)
	frame.position = Vector3(0.0, 0.3, 0.03)
	await get_tree().physics_frame
	var probe: Vector3 = front.to_local(frame.global_position)
	var front_error: String = front.validate_photo_placement(
		"", [probe.x, probe.y, 0.045], [0.0, 0.0, 0.0], [1.0, 1.0, 1.0]
	)
	var back_error: String = back.validate_photo_placement(
		"", [0.0, 0.3, 0.045], [0.0, 0.0, 0.0], [1.0, 1.0, 1.0]
	)
	_check(
		not front_error.contains("prepared photo frame"),
		"A frame on the other side of a wall must not block this side (got: %s)." % front_error
	)
	_check(back_error.contains("prepared photo frame"), "A frame should still block its own wall face.")
	frame.queue_free()
	await get_tree().process_frame


## The Memory Shelf is a gallery of the photos; a click shows one large.
func _test_gallery(memory_ui: MemoryUI) -> void:
	memory_ui.open_memory_library()
	var cards: Array[Node] = memory_ui._gallery.find_children("Photo_*", "Button", false, false)
	_check(cards.size() == SaveManager.get_all_memories().size(), "The gallery should show every photo (%d of %d)." % [cards.size(), SaveManager.get_all_memories().size()])
	var pictured: int = 0
	for node: Node in cards:
		if (node as Button).icon != null:
			pictured += 1
	_check(pictured > 0, "Gallery cards should show the photos themselves.")
	if not cards.is_empty():
		(cards[0] as Button).pressed.emit()
		_check(memory_ui.is_viewer_open, "Clicking a photo should show it large.")
		_check(memory_ui._edit_photo_button.visible, "A photo opened from the gallery can be edited.")
		_check(memory_ui._return_button.visible and not memory_ui._close_button.visible, "The gallery photo offers Return to Memory Shelf.")
		memory_ui.go_back()
		_check(memory_ui.is_open and not memory_ui.is_viewer_open and memory_ui._library_panel.visible, "Esc / Return should go back to the gallery.")
		(cards[0] as Button).pressed.emit()
		memory_ui._start_viewer_edit()
		memory_ui.go_back()
		_check(memory_ui.is_viewer_open and not memory_ui.is_viewer_editing, "Esc while editing only stops editing.")
	memory_ui.close_ui()


## Editing a wall photo from its viewer changes title/description only.
func _test_viewer_edit(memory_ui: MemoryUI, memory: MemoryRecord, placement: Dictionary) -> void:
	var original_title: String = memory.title
	var original_description: String = memory.description
	_check(memory_ui._edit_photo_button.visible, "The photo viewer should offer editing a saved photo.")
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_T
	memory_ui._unhandled_key_input(key)
	_check(memory_ui.is_viewer_editing, "T in the photo viewer should start editing.")
	_check(memory_ui._viewer_title_edit.text == original_title, "The editor should start with the current title.")
	memory_ui._viewer_title_edit.text = "Renamed on the wall"
	memory_ui._viewer_description_edit.text = "A new story."
	memory_ui.get_node("Viewer").find_child("SaveEditButton", true, false).pressed.emit()
	var saved: MemoryRecord = SaveManager.get_memory(memory.id)
	_check(
		saved.title == "Renamed on the wall" and saved.description == "A new story.",
		"Saving in the viewer should update the memory title and description."
	)
	_check(_placement_matches(saved.placement, placement), "Editing text must not move the photo.")
	_check(
		not memory_ui.is_viewer_editing and memory_ui._viewer_title.text == "Renamed on the wall",
		"After saving, the viewer should show the new title."
	)
	memory_ui._start_viewer_edit()
	memory_ui._viewer_title_edit.text = "   "
	memory_ui._save_viewer_edit()
	_check(
		memory_ui.is_viewer_editing and SaveManager.get_memory(memory.id).title == "Renamed on the wall",
		"An empty title should be refused and keep the editor open."
	)
	memory_ui._viewer_title_edit.text = original_title
	memory_ui._viewer_description_edit.text = original_description
	memory_ui._save_viewer_edit()
	_check(SaveManager.get_memory(memory.id).title == original_title, "The title should be restorable.")


func _available_frames() -> Array[PhotoFrame]:
	var result: Array[PhotoFrame] = []
	var frame_ids: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group("photo_frames"):
		if not node is PhotoFrame:
			continue
		var frame: PhotoFrame = node as PhotoFrame
		if (
			frame.frame_id == ""
			or frame_ids.has(frame.frame_id)
			or SaveManager.get_memory_for_frame(frame.frame_id) != null
		):
			continue
		frame_ids[frame.frame_id] = true
		result.append(frame)
	return result


func _test_adaptive_polaroid_dimensions() -> void:
	var sample_sizes: Array[Vector2i] = [
		Vector2i(400, 200),
		Vector2i(200, 400),
		Vector2i(300, 300),
		Vector2i(4000, 100),
		Vector2i(100, 4000),
	]
	for source_size: Vector2i in sample_sizes:
		var image_size: Vector2 = PolaroidPhoto.calculate_image_size(source_size)
		var card_size: Vector2 = PolaroidPhoto.calculate_card_size(source_size)
		var expected_aspect: float = float(source_size.x) / float(source_size.y)
		_check(
			is_equal_approx(image_size.x / image_size.y, expected_aspect),
			"Adaptive Polaroid image dimensions should preserve the source aspect ratio."
		)
		_check(
			card_size.x > image_size.x
			and card_size.y > image_size.y
			and card_size.x <= PolaroidPhoto.MAX_IMAGE_SIZE.x + 0.1
			and card_size.y <= PolaroidPhoto.MAX_IMAGE_SIZE.y + 0.1
			and card_size.x >= PolaroidPhoto.MIN_CARD_SIZE.x
			and card_size.y >= PolaroidPhoto.MIN_CARD_SIZE.y,
			"Adaptive Polaroid borders should stay proportional and within compact bounds."
		)


func _available_surface(memory_id: String) -> PhotoPlacementSurface:
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		if not node is PhotoPlacementSurface:
			continue
		var surface: PhotoPlacementSurface = node as PhotoPlacementSurface
		if surface.usable_size.x >= 1.4 and not _find_open_surface_placement(surface, memory_id).is_empty():
			return surface
	return null


func _find_open_surface_placement(
	surface: PhotoPlacementSurface,
	memory_id: String,
	excluded_position: Array = []
) -> Dictionary:
	for y: float in [0.0, 0.9, -0.9, 1.5, -1.5]:
		for x: float in [0.0, 1.0, -1.0, 1.8, -1.8]:
			var placement: Dictionary = {
				"surface_id": surface.surface_id,
				"position": [x, y, 0.045],
				"rotation": [0.0, 0.0, 0.0],
				"scale": [1.0, 1.0, 1.0],
			}
			if (
				excluded_position.size() >= 2
				and is_equal_approx(float(placement["position"][0]), float(excluded_position[0]))
				and is_equal_approx(float(placement["position"][1]), float(excluded_position[1]))
			):
				continue
			if surface.validate_photo_placement(
				memory_id, placement["position"], placement["rotation"], placement["scale"]
			) == "":
				return placement
	return {}


func _find_free_photo(surface: PhotoPlacementSurface, memory_id: String) -> FreePlacedPhoto:
	for child: Node in surface.get_children():
		if child is FreePlacedPhoto and (child as FreePlacedPhoto).memory_id == memory_id:
			return child as FreePlacedPhoto
	return null


func _placement_matches(actual: Dictionary, expected: Dictionary) -> bool:
	if actual.get("surface_id", "") != expected.get("surface_id", ""):
		return false
	for key: String in ["position", "rotation", "scale"]:
		if not _vectors_approximately_equal(actual.get(key, []), expected.get(key, [])):
			return false
	return true


func _vectors_approximately_equal(actual: Array, expected: Array) -> bool:
	if actual.size() != expected.size():
		return false
	for index: int in range(actual.size()):
		if not is_equal_approx(float(actual[index]), float(expected[index])):
			return false
	return true


func _create_memory(
	title: String,
	description: String,
	category: String,
	order: int,
	image_path: String = ""
) -> MemoryRecord:
	var result: Dictionary = SaveManager.create_memory(
		title, description, category, order, "", image_path
	)
	if result.has("error"):
		_check(false, "Could not create placement test memory: %s" % str(result["error"]))
		return null
	var memory: MemoryRecord = result["record"] as MemoryRecord
	_created_memory_ids.append(memory.id)
	return memory


func _metadata_matches(memory: MemoryRecord, expected: Dictionary) -> bool:
	if memory == null:
		return false
	var actual: Dictionary = memory.to_dictionary()
	for key: String in ["id", "title", "description", "image_ref", "created_at", "category", "display_order"]:
		if actual.get(key) != expected.get(key):
			return false
	return true


func _finish(game: Node) -> void:
	if is_instance_valid(game):
		var player: PlayerController = game.get_node("Player")
		player.photo_carry_controller.clear_carry()
		game.queue_free()
		await get_tree().process_frame
	SaveManager._memory_store_writable = true
	if FileAccess.file_exists(_source_image_path):
		var source_remove_error: Error = DirAccess.remove_absolute(
			ProjectSettings.globalize_path(_source_image_path)
		)
		if source_remove_error != OK:
			_failures.append("Could not remove the temporary photo placement image.")
	for memory_id: String in _created_memory_ids:
		var memory: MemoryRecord = SaveManager.get_memory(memory_id)
		if memory == null:
			continue
		if memory.frame_id != "":
			SaveManager.unassign_memory_from_frame(memory_id)
		if not memory.placement.is_empty():
			SaveManager.clear_memory_surface_placement(memory_id)
		var delete_result: Dictionary = SaveManager.delete_memory(memory_id)
		if delete_result.has("error"):
			_failures.append("Could not remove photo placement test memory: %s" % str(delete_result["error"]))
	_restore_file(SaveManager.DATA_FILE, _memory_file_snapshot)
	_restore_file(SaveManager.DATA_FILE + ".bak", _memory_backup_snapshot)
	_restore_file(SaveManager.DATA_FILE + ".tmp", _memory_temp_snapshot)
	SaveManager._load_memories()
	if _failures.is_empty():
		print("Photo placement tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _snapshot_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "readable": true, "text": ""}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"exists": true, "readable": false, "text": ""}
	var text: String = file.get_as_text()
	file.close()
	return {"exists": true, "readable": true, "text": text}


func _restore_file(path: String, snapshot: Dictionary) -> void:
	if not bool(snapshot.get("readable", false)):
		return
	if not bool(snapshot.get("exists", false)):
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_failures.append("Could not restore a local memory file after photo placement testing.")
		return
	file.store_string(str(snapshot["text"]))
	file.flush()
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		_failures.append("Could not finish restoring a local memory file after photo placement testing.")


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
