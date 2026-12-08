extends Node3D
## Comparison renders of the custom characters: the same looks, camera and
## light every time, so a change to the character pipeline can be compared
## with the renders made before it.
##   godot --path . --scene res://tools/character_compare_shot.tscn -- <folder> [prefix]
## Writes <prefix>_sheet.png (every look, full body), <prefix>_faces.png
## (face close-ups) and <prefix>_hands.png.

const W: int = 480
const H: int = 720

const LOOKS: Array = [
	{"frame": "woman", "hair": "long", "outfit": "trousers", "top": "jumper", "colours": {"top": "#cc8085", "bottom": "#405473"}},
	{"frame": "woman", "hair": "bob", "outfit": "joggers", "top": "hoodie", "soles": "sneaker", "colours": {"top": "#6b8773", "bottom": "#4c4c52", "accent": "#f2efe8"}},
	{"frame": "woman", "hair": "wavy", "outfit": "pleated", "top": "shirt_tie", "outer": "blazer", "colours": {"top": "#f2efe8", "bottom": "#405473", "jacket": "#2b2b30", "accent": "#a3384a"}},
	{"frame": "woman", "hair": "braid", "outfit": "long_dress", "top": "jumper", "outer": "cardigan", "colours": {"top": "#8a5a9e", "jacket": "#eddec2"}},
	{"frame": "man", "hair": "quiff", "outfit": "trousers", "top": "jumper", "colours": {"top": "#6b8773", "bottom": "#ccb894"}},
	{"frame": "man", "hair": "short", "outfit": "trousers", "top": "shirt", "outer": "denim", "boots": true, "colours": {"top": "#f2efe8", "bottom": "#2b2b30", "jacket": "#4c73b2"}},
	{"frame": "man", "hair": "side", "outfit": "trousers", "top": "turtleneck", "outer": "coat", "colours": {"top": "#2b2b30", "bottom": "#4c4c52", "jacket": "#8c664c"}},
	{"frame": "man", "hair": "coily", "beard": "short", "outfit": "joggers", "top": "sweatshirt", "outer": "puffer", "hat": "beanie", "soles": "sneaker", "colours": {"skin": "#6b4530", "hair": "#0f0d0d", "top": "#4c4c52", "bottom": "#2b2b30", "jacket": "#edb240", "hat": "#c76b4c"}},
]

var _out: String
var _prefix: String = "shot"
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
	_setup_stage()
	_run.call_deferred()


func _setup_stage() -> void:
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.86, 0.83, 0.78)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.95, 0.92, 0.88)
	environment.ambient_light_energy = 0.4
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, 215.0, 0.0)
	key.light_energy = 0.8
	key.light_color = Color(1.0, 0.95, 0.88)
	key.shadow_enabled = true
	add_child(key)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 40.0, 0.0)
	fill.light_energy = 0.3
	fill.light_color = Color(0.85, 0.9, 1.0)
	add_child(fill)
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(8.0, 8.0)
	floor_mesh.mesh = plane
	var floor_material: StandardMaterial3D = StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.55, 0.52, 0.48)
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)
	_camera = Camera3D.new()
	_camera.fov = 30.0
	_view.add_child(_camera)
	_camera.current = true


func _avatar(look: Dictionary) -> Avatar:
	var avatar: Avatar = Avatar.new(Avatar.CUSTOM_KIND, look)
	add_child(avatar)
	return avatar


func _run() -> void:
	var bodies: Array[Image] = []
	var faces: Array[Image] = []
	var hands: Array[Image] = []
	for look: Dictionary in LOOKS:
		var avatar: Avatar = _avatar(look)
		await _frames(30)
		# Full body, three-quarters from the front.
		_camera.fov = 36.0
		_camera.look_at_from_position(Vector3(1.5, 1.25, -3.0), Vector3(0.0, 0.87, 0.0), Vector3.UP)
		bodies.append(await _grab())
		# Face.
		var head: Vector3 = avatar.bone_position("Head") + Vector3(0.0, 0.1, 0.0)
		_camera.fov = 22.0
		_camera.look_at_from_position(head + Vector3(0.22, 0.03, -0.62), head, Vector3.UP)
		faces.append(await _grab())
		if hands.size() < 2:
			var hand: Vector3 = avatar.bone_position("Hand.R")
			_camera.fov = 22.0
			_camera.look_at_from_position(hand + Vector3(0.32, 0.02, -0.4), hand + Vector3(0.0, -0.05, 0.0), Vector3.UP)
			hands.append(await _grab())
		avatar.queue_free()
		await _frames(2)
	_save_sheet(bodies, 4, "sheet")
	_save_sheet(faces, 4, "faces")
	_save_sheet(hands, 2, "hands")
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
