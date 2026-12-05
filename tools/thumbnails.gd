extends Node3D
## Thumbnails: renders a small picture of every library model that Furnish can
## offer, into res://assets/thumbnails/models/<asset id>.png (transparent
## background, front three-quarter view, soft studio light). Run windowed,
## the renderer is needed:
##   godot --path . --scene res://tools/thumbnails.tscn -- [all|missing] [id prefix]
## "missing" (default) only renders models without a picture. Never saves game data.

const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const OUT_DIR: String = "res://assets/thumbnails/models/"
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
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_build_studio()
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


func _render(asset_id: String, path: String) -> bool:
	var scene_path: String = ASSET_CATALOG.scene_path(asset_id)
	if scene_path == "" or not ResourceLoader.exists(scene_path):
		return false
	var scene: PackedScene = load(scene_path) as PackedScene
	if scene == null:
		return false
	var model: Node3D = scene.instantiate() as Node3D
	_stage.add_child(model)
	var bounds: AABB = _bounds(model, Transform3D(), true)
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
