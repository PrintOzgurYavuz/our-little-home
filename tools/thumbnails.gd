extends Node3D
## Thumbnails: renders a small picture of every library model that Furnish can
## offer, into res://assets/thumbnails/models/<asset id>.png (transparent
## background, front three-quarter view, soft studio light). Run windowed,
## the renderer is needed:
##   godot --path . --scene res://tools/thumbnails.tscn -- [all|missing] [id prefix]
## "missing" (default) only renders models without a picture.
##   godot --path . --scene res://tools/thumbnails.tscn -- originals
## renders the house's own original pieces (built in code) into
## res://assets/thumbnails/originals/<place id>.png, with their original
## materials (the player's choices are not loaded). Never saves game data.
##   godot --path . --scene res://tools/thumbnails.tscn -- finishes
## renders a square sample of every wall and floor finish (1.4 m of it, seen
## straight on) into res://assets/thumbnails/finishes/<finish id>.png.

const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const OUT_DIR: String = "res://assets/thumbnails/models/"
const ORIGINALS_DIR: String = "res://assets/thumbnails/originals/"
const FINISHES_DIR: String = "res://assets/thumbnails/finishes/"
const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
## How much of a finish a sample shows (metres).
const FINISH_SPAN: float = 1.4
const HOUSE_SCENE: String = "res://scenes/house/house.tscn"
const EMPTY_SAVE_DIR: String = "user://cache/thumbnail_originals"
const SIZE: int = 160
const RENDER_SIZE: int = 320

var _viewport: SubViewport
var _camera: Camera3D
var _stage: Node3D


func _ready() -> void:
	SessionManager.session_restore_enabled = false
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var redo_all: bool = args.size() > 0 and args[0] == "all"
	var prefix: String = args[1] if args.size() > 1 else ""
	_build_studio()
	if args.size() > 0 and args[0] == "finishes":
		await _render_finishes()
		get_tree().quit()
		return
	if args.size() > 0 and args[0] == "originals":
		await _render_originals()
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var wanted: Array[String] = _wanted_assets(prefix)
	var done: int = 0
	for asset_id: String in wanted:
		var path: String = OUT_DIR + asset_id + ".png"
		if not redo_all and FileAccess.file_exists(path):
			continue
		if await _render(asset_id, path):
			done += 1
	print("thumbnails: %d rendered, %d wanted" % [done, wanted.size()])
	get_tree().quit()


## Every model of every Furnish kind.
func _wanted_assets(prefix: String) -> Array[String]:
	FurniturePlaces.ensure_rules_loaded()
	var seen: Dictionary = {}
	var result: Array[String] = []
	for kind: Variant in (FurniturePlaces._rules.get("kinds", {}) as Dictionary).keys():
		for asset_id: String in FurniturePlaces.models_of_kind(str(kind)):
			if not seen.has(asset_id) and asset_id.begins_with(prefix):
				seen[asset_id] = true
				result.append(asset_id)
	result.sort()
	return result


func _build_studio() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(RENDER_SIZE, RENDER_SIZE)
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.own_world_3d = true
	add_child(_viewport)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.92, 0.9, 0.86)
	environment.ambient_light_energy = 0.3
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	_viewport.add_child(world)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
	key.light_energy = 0.85
	key.light_color = Color(1.0, 0.96, 0.9)
	key.shadow_enabled = true
	_viewport.add_child(key)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, -140.0, 0.0)
	fill.light_energy = 0.25
	_viewport.add_child(fill)
	_camera = Camera3D.new()
	_camera.fov = 30.0
	_viewport.add_child(_camera)
	_camera.current = true
	_stage = Node3D.new()
	_viewport.add_child(_stage)


## Every furniture place's original piece, as the house builds it.
func _render_originals() -> void:
	# Read no choices: empty files in a cache folder, so originals keep their
	# own materials and nothing of the player's is touched.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(EMPTY_SAVE_DIR))
	SaveManager._furniture_file = EMPTY_SAVE_DIR.path_join("furniture_choices.json")
	SaveManager._object_materials_file = EMPTY_SAVE_DIR.path_join("object_materials.json")
	SaveManager._decor_file = EMPTY_SAVE_DIR.path_join("decor.json")
	SaveManager._load_furniture_choices()
	SaveManager._load_object_materials()
	SaveManager._load_room_finishes()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ORIGINALS_DIR))
	var house: Node3D = (load(HOUSE_SCENE) as PackedScene).instantiate() as Node3D
	house.visible = false
	add_child(house)
	for i: int in 4:
		await get_tree().process_frame
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	var done: int = 0
	var ids: Array[String] = places.place_ids()
	ids.sort()
	for place_id: String in ids:
		var place: Node3D = places.place_node(place_id)
		var holder: Node3D = Node3D.new()
		var parts: int = 0
		for child: Node in place.get_children():
			if str(child.get_meta("furniture_part", "")) != "base" or not child is Node3D:
				continue
			var copy: Node3D = (child as Node3D).duplicate() as Node3D
			copy.visible = true
			for light: Node in copy.find_children("*", "Light3D", true, false):
				light.queue_free()
			holder.add_child(copy)
			parts += 1
		if parts == 0:
			holder.free()
			continue
		# Turn the piece so its back is away from the camera.
		var back: Vector3 = place.get_meta("back_direction", Vector3(0.0, 0.0, -1.0))
		back.y = 0.0
		if back.length_squared() > 0.0001:
			holder.basis = Basis.looking_at(back.normalized()).inverse()
		if await _render_node(holder, ORIGINALS_DIR + place_id + ".png"):
			done += 1
	print("thumbnails: %d originals rendered of %d places" % [done, ids.size()])
	house.queue_free()


## A flat square of each finish, straight on, in soft even light.
func _render_finishes() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FINISHES_DIR))
	_viewport.transparent_bg = false
	# Even, neutral light only, so a sample shows the finish's own colours.
	for light: Node in _viewport.find_children("*", "DirectionalLight3D", false, false):
		(light as DirectionalLight3D).visible = false
	var world: WorldEnvironment = _viewport.find_children("*", "WorldEnvironment", false, false)[0] as WorldEnvironment
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 1.0
	world.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = FINISH_SPAN
	_camera.position = Vector3(0.0, 0.0, 3.0)
	_camera.rotation = Vector3.ZERO
	_camera.near = 0.1
	_camera.far = 10.0
	var done: int = 0
	var finishes: Array[Dictionary] = FINISH_LIBRARY.walls()
	finishes.append_array(FINISH_LIBRARY.floors())
	for entry: Dictionary in finishes:
		var finish_id: String = str(entry["id"])
		var plane: MeshInstance3D = MeshInstance3D.new()
		var quad: QuadMesh = QuadMesh.new()
		quad.size = Vector2(FINISH_SPAN * 1.2, FINISH_SPAN * 1.2)
		plane.mesh = quad
		plane.material_override = FINISH_LIBRARY.get_material(finish_id)
		plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Away from the world origin so world-mapped patterns are not cut at a seam.
		var holder: Node3D = Node3D.new()
		holder.position = Vector3(0.37, 1.13, 0.0)
		holder.add_child(plane)
		_stage.add_child(holder)
		_camera.position = holder.position + Vector3(0.0, 0.0, 3.0)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image: Image = _viewport.get_texture().get_image()
		image.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
		if image.save_png(ProjectSettings.globalize_path(FINISHES_DIR + finish_id + ".png")) == OK:
			done += 1
		_stage.remove_child(holder)
		holder.queue_free()
	print("thumbnails: %d finishes rendered of %d" % [done, finishes.size()])


func _render(asset_id: String, path: String) -> bool:
	var scene_path: String = ASSET_CATALOG.scene_path(asset_id)
	if scene_path == "" or not ResourceLoader.exists(scene_path):
		return false
	var scene: PackedScene = load(scene_path) as PackedScene
	if scene == null:
		return false
	return await _render_node(scene.instantiate() as Node3D, path)


func _render_node(model: Node3D, path: String) -> bool:
	_stage.add_child(model)
	var bounds: AABB = _bounds(model, Transform3D(), false)
	if bounds.size == Vector3.ZERO:
		model.queue_free()
		return false
	var center: Vector3 = bounds.get_center()
	var radius: float = bounds.size.length() * 0.5
	# Flat things (rugs) are seen from higher up.
	var flat: bool = bounds.size.y < 0.1 * maxf(bounds.size.x, bounds.size.z)
	var direction: Vector3 = Vector3(0.55, 0.95 if flat else 0.42, 1.0).normalized()
	var distance: float = radius / sin(deg_to_rad(_camera.fov * 0.5)) * 1.02
	_camera.position = center + direction * distance
	_camera.look_at(center, Vector3.UP)
	_camera.near = maxf(0.01, distance - radius * 2.0)
	_camera.far = distance + radius * 2.0
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image: Image = _viewport.get_texture().get_image()
	image.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	var error: Error = image.save_png(ProjectSettings.globalize_path(path))
	_stage.remove_child(model)
	model.queue_free()
	return error == OK


func _bounds(node: Node, parent_transform: Transform3D, is_root: bool) -> AABB:
	var transform: Transform3D = parent_transform
	if not is_root and node is Node3D:
		transform = parent_transform * (node as Node3D).transform
	var result: AABB = AABB()
	var has_result: bool = false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		result = transform * (node as MeshInstance3D).get_aabb()
		has_result = true
	for child: Node in node.get_children():
		var child_bounds: AABB = _bounds(child, transform, false)
		if child_bounds.size == Vector3.ZERO:
			continue
		result = child_bounds if not has_result else result.merge(child_bounds)
		has_result = true
	return result
