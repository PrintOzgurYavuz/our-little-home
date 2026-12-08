extends Node
class_name WardrobeThumbnails
## Pictures of single garments for the wardrobe catalogue, like shop photos:
## the creator model in its rest pose, dressed in the item, with everything
## else (skin, hair, the other clothes) left out, seen from the front and a
## little to the side. Drawn one per frame in a small SubViewport of its own
## world and kept for the rest of the game (the same item looks the same).
## Nothing is drawn without a real renderer (headless runs).

const SIZE: int = 144
## Seen from the front, a little to the right and above.
const VIEW: Vector3 = Vector3(0.42, 0.22, 1.0)

static var _cache: Dictionary = {}

var _viewport: SubViewport
var _camera: Camera3D
var _models: Dictionary = {}
var _queue: Array = []
var _busy: bool = false
var _invisible: ShaderMaterial
## frame|surface name -> AABB of that body surface (rest pose).
var _surface_bounds: Dictionary = {}


static func can_draw() -> bool:
	return DisplayServer.get_name() != "headless"


static func cached(frame: String, item_id: String) -> Texture2D:
	return _cache.get(frame + "|" + item_id) as Texture2D


func _ready() -> void:
	_viewport = SubViewport.new()
	_viewport.name = "ThumbnailViewport"
	_viewport.size = Vector2i(SIZE, SIZE)
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	var environment: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.85, 0.88)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	_viewport.add_child(environment)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation = Vector3(deg_to_rad(-40.0), deg_to_rad(25.0), 0.0)
	light.light_energy = 1.1
	_viewport.add_child(light)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_viewport.add_child(_camera)
	_invisible = ShaderMaterial.new()
	var shader: Shader = Shader.new()
	shader.code = "shader_type spatial;\nrender_mode unshaded;\nvoid fragment() { discard; }\n"
	_invisible.shader = shader


## Asks for the picture of `item` on a `look`'s body; `done` gets the
## texture (at once when it is already drawn).
func request(item: Dictionary, look: Dictionary, done: Callable) -> void:
	var key: String = str(look["frame"]) + "|" + str(item["id"])
	if _cache.has(key):
		done.call(_cache[key])
		return
	if not can_draw():
		return
	_queue.append([item, look, done, key])


## Drops the requests not drawn yet (another category was opened).
func clear_queue() -> void:
	_queue.clear()


func _process(_delta: float) -> void:
	if _busy or _queue.is_empty():
		return
	_draw_next()


func _draw_next() -> void:
	_busy = true
	var job: Array = _queue.pop_front()
	var key: String = job[3]
	if _cache.has(key):
		(job[2] as Callable).call(_cache[key])
		_busy = false
		return
	var item: Dictionary = job[0]
	var look: Dictionary = WardrobeCatalogue.wear(job[1], item)
	var parts: Dictionary = WardrobeCatalogue.parts(item)
	var model: Node3D = _model(str(look["frame"]))
	CharacterLook.apply(model, look)
	model.scale = Vector3.ONE
	var bounds: AABB = AABB()
	var any: bool = false
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = node
		var mesh_name: String = String(mesh_instance.name)
		var surfaces: Array = parts["surfaces"]
		if mesh_name == "Body" and not surfaces.is_empty():
			mesh_instance.visible = true
			for surface: int in mesh_instance.mesh.get_surface_count():
				var source: Material = mesh_instance.mesh.surface_get_material(surface)
				var material_name: String = source.resource_name if source != null else ""
				if not surfaces.has(material_name):
					mesh_instance.set_surface_override_material(surface, _invisible)
				else:
					var box: AABB = _surface_box(str(look["frame"]), mesh_instance, surface, material_name)
					bounds = box if not any else bounds.merge(box)
					any = true
		elif (parts["meshes"] as Array).has(mesh_name):
			mesh_instance.visible = true
			var box: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
			bounds = box if not any else bounds.merge(box)
			any = true
		else:
			mesh_instance.visible = false
	if not any:
		_busy = false
		return
	if str(item.get("value", "")) == "mittens":
		# The hands hang far apart: picture just one mitten.
		var width: float = maxf(bounds.size.y, bounds.size.z) * 1.4
		bounds = AABB(Vector3(bounds.end.x - width, bounds.position.y, bounds.position.z), Vector3(width, bounds.size.y, bounds.size.z))
	var centre: Vector3 = bounds.get_center()
	_camera.size = maxf(bounds.size.y, maxf(bounds.size.x, bounds.size.z)) * 1.18 + 0.04
	_camera.look_at_from_position(centre + VIEW.normalized() * 4.0, centre, Vector3.UP)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image: Image = _viewport.get_texture().get_image()
	_busy = false
	if image == null or image.is_empty():
		return
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_cache[key] = texture
	(job[2] as Callable).call(texture)


func _model(frame: String) -> Node3D:
	for other: String in _models:
		(_models[other] as Node3D).visible = other == frame
	if _models.has(frame):
		return _models[frame]
	var model: Node3D = (load(CharacterLook.scene_path(frame)) as PackedScene).instantiate() as Node3D
	model.name = "Model_" + frame
	_viewport.add_child(model)
	_models[frame] = model
	return model


func _surface_box(frame: String, mesh_instance: MeshInstance3D, surface: int, material_name: String) -> AABB:
	var key: String = frame + "|" + material_name
	if not _surface_bounds.has(key):
		var vertices: PackedVector3Array = mesh_instance.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
		var box: AABB = AABB(vertices[0], Vector3.ZERO) if not vertices.is_empty() else AABB()
		for vertex: Vector3 in vertices:
			box = box.expand(vertex)
		_surface_bounds[key] = box
	return mesh_instance.global_transform * (_surface_bounds[key] as AABB)
