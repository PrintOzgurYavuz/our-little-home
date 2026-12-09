extends Node3D
## Body redesign check: the created characters' bodies on both frames and
## in three builds, seen from the front, the side, three-quarters and the
## back standing, then walking, sitting and crouching; and a second sheet
## with the fitting test clothes (fitted top, loose top, trousers, skirt) on
## a slim and a heavy build.
##   godot --path . --scene res://tools/body_prototype_shot.tscn -- <folder> [prefix]
## Writes <prefix>_bodies.png and <prefix>_fit.png.

const W: int = 300
const H: int = 450

## Neutral clothing to read the anatomy: a fitted vest top and shorts.
const NEUTRAL: Dictionary = {"outfit": "shorts", "top": "jumper", "hair": "bob", "colours": {"top": "#e9e4da", "bottom": "#55606e", "shoes": "#3a2f29"}}
const BUILDS: Array = [
	{"build": -0.8, "shoulders": -0.4, "hips": -0.2, "waist": -0.4, "arms": -0.5, "legs": -0.5},
	{},
	{"build": 0.8, "shoulders": 0.4, "chest": 0.5, "waist": 0.7, "hips": 0.6, "arms": 0.6, "legs": 0.6},
]
const VIEWS: Array = [
	["front", Vector3(0.0, 1.0, -4.6)],
	["side", Vector3(4.6, 1.0, 0.0)],
	["three_quarter", Vector3(3.2, 1.0, -3.2)],
	["back", Vector3(0.0, 1.0, 4.6)],
]
const FITS: Array = [
	{"top": "jumper", "outfit": "trousers", "colours": {"top": "#9eb8db", "bottom": "#404554"}},
	{"top": "hoodie", "outfit": "joggers", "colours": {"top": "#6b8773", "bottom": "#4c4c52"}},
	{"top": "shirt", "outfit": "skirt", "colours": {"top": "#f2efe8", "bottom": "#a3384a"}},
	{"top": "jumper", "outer": "coat", "outfit": "trousers", "colours": {"top": "#2b2b30", "bottom": "#4c4c52", "jacket": "#8c664c"}},
]

var _out: String
var _prefix: String = "body"
var _camera: Camera3D
var _view: SubViewport


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir()
	if args.size() > 1:
		_prefix = args[1]
	_view = SubViewport.new()
	_view.size = Vector2i(W * 2, H * 2)
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_stage()
	_run.call_deferred()


func _stage() -> void:
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.86, 0.83, 0.78)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.95, 0.92, 0.88)
	environment.ambient_light_energy = 0.45
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-40.0, 210.0, 0.0)
	key.light_energy = 0.75
	key.shadow_enabled = true
	add_child(key)
	var rim: DirectionalLight3D = DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-25.0, 20.0, 0.0)
	rim.light_energy = 0.35
	add_child(rim)
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(10.0, 10.0)
	floor_mesh.mesh = plane
	var floor_material: StandardMaterial3D = StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.6, 0.57, 0.53)
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)
	_camera = Camera3D.new()
	_camera.fov = 30.0
	_view.add_child(_camera)
	_camera.current = true


func _look(frame: String, extra: Dictionary, shapes: Dictionary) -> Dictionary:
	var look: Dictionary = CharacterLook.preset("female" if frame == "woman" else "male")
	for key: String in NEUTRAL:
		look[key] = NEUTRAL[key] if not NEUTRAL[key] is Dictionary else (NEUTRAL[key] as Dictionary).duplicate()
	for key: String in extra:
		if extra[key] is Dictionary:
			(look["colours"] as Dictionary).merge(extra[key], true)
		else:
			look[key] = extra[key]
	look["frame"] = frame
	look["hair"] = "bob" if frame == "woman" else "short"
	look["shapes"] = shapes.duplicate()
	return CharacterLook.clean(look)


func _run() -> void:
	var images: Array[Image] = []
	for frame: String in ["woman", "man"]:
		for shapes: Dictionary in BUILDS:
			var avatar: Avatar = Avatar.new(Avatar.CUSTOM_KIND, _look(frame, {}, shapes))
			add_child(avatar)
			await _frames(20)
			for view: Array in VIEWS:
				_camera.look_at_from_position(view[1], Vector3(0.0, 0.88, 0.0), Vector3.UP)
				images.append(await _grab())
			_camera.look_at_from_position(Vector3(3.2, 1.0, -3.2), Vector3(0.0, 0.8, 0.0), Vector3.UP)
			avatar.set_motion(1.4, true)
			await _frames(17)
			images.append(await _grab())
			avatar.set_motion(0.0, true)
			for action: String in ["Sit", "Pet"]:
				avatar.set_action(action)
				await _frames(45)
				images.append(await _grab())
			avatar.set_action("")
			avatar.queue_free()
			await _frames(2)
	_save_sheet(images, 7, "bodies")
	images.clear()
	for frame: String in ["woman", "man"]:
		for shapes: Dictionary in [BUILDS[0], BUILDS[2]]:
			for fit: Dictionary in FITS:
				var avatar: Avatar = Avatar.new(Avatar.CUSTOM_KIND, _look(frame, fit, shapes))
				add_child(avatar)
				await _frames(20)
				_camera.look_at_from_position(Vector3(3.0, 1.0, -3.4), Vector3(0.0, 0.88, 0.0), Vector3.UP)
				images.append(await _grab())
				avatar.queue_free()
				await _frames(2)
	_save_sheet(images, 8, "fit")
	get_tree().quit()


func _grab() -> Image:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var image: Image = _view.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.resize(W, H, Image.INTERPOLATE_LANCZOS)
	return image


func _save_sheet(images: Array[Image], columns: int, sheet_name: String) -> void:
	if images.is_empty():
		return
	var rows: int = ceili(float(images.size()) / float(columns))
	var sheet: Image = Image.create(W * columns, H * rows, false, Image.FORMAT_RGB8)
	for index: int in images.size():
		sheet.blit_rect(images[index], Rect2i(0, 0, W, H), Vector2i((index % columns) * W, (index / columns) * H))
	var path: String = _out.path_join("%s_%s.png" % [_prefix, sheet_name])
	sheet.save_png(path)
	print("SHEET ", path)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
