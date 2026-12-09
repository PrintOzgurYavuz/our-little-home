extends Node3D
class_name DesignRoomView
## Shows one real room of the house to the Home Studio camera and finds what
## the mouse points at. Nothing is copied: the studio camera looks at the
## actual house, so every preview is the real house changing.
##
## Cutaway: meshes outside the room, the ceiling and everything above it, and
## the walls on the camera's side are moved to a render layer the studio
## camera does not draw (HIDDEN_LAYER). Their own layers come back on leave().
## Visibility itself is not touched, so Furnish (which hides original pieces)
## and the cutaway never fight. Hidden meshes still cast their shadows, so the
## room keeps its real light.
##
## Picking: invisible trimesh colliders on PICK_LAYER, made from the meshes of
## each furniture place, the room's wall paint and its floor, built when the
## room is entered and rebuilt when a place changes. A physics ray from the
## camera finds the nearest one; colliders of cut-away walls are switched off.
## Fixed things inside the room get colliders too ("blockers"), which catch the
## ray and give no target, so nothing is picked through them.
##
## Long walls: a wall (or floor) that runs on past the room would show its far
## end beside the room. Such a mesh is drawn by a copy clipped to the room's
## edges (ROOM_MARGIN outside its walls) while the original moves to the hidden
## layer; the copy follows the original's materials (finish previews) and is
## freed on leave().

signal hover_changed(target: Dictionary)

const HIDDEN_LAYER: int = 1 << 19
const PICK_LAYER: int = 1 << 19
const PICK_LENGTH: float = 200.0
## A mesh whose centre is this close to a wall line on the camera's side
## (or beyond it) is cut away: the wall itself, its paint and what hangs on it.
const WALL_CUT: float = 0.14
const ROOM_MARGIN: float = 0.3
## Outdoors, anything that starts this high above the ground is cut away.
const OUTDOOR_CUT_HEIGHT: float = 2.6
## In a garden area, trees this close around it are cut away (their crowns
## would fill the close view); trees inside the area stay.
const ZONE_TREE_CUT: float = 7.0
## A mesh reaching this far past the room's margin is drawn clipped.
const CLIP_OVERHANG: float = 0.05
## Meshes with more triangles than this are left whole (clipping is done on the CPU).
const CLIP_MAX_TRIANGLES: int = 20000
## Fixed meshes smaller than this (longest side, metres) do not block picks.
const MIN_BLOCKER_SIZE: float = 0.4
const HIGHLIGHT_SHADER: Shader = preload("res://shaders/design_highlight.gdshader")

var room: Dictionary = {}
var places: FurniturePlaces
## The node whose meshes may be cut away (the game scene).
var scene_root: Node
## Meshes of the player's own body are never cut or picked.
var skip_root: Node

var _camera: Camera3D
## [GeometryInstance3D, AABB, original layers]
var _meshes: Array = []
var _hidden: Dictionary = {}
var _cut_mask: int = -1
## target key -> {"target": Dictionary, "bodies": Array[StaticBody3D], "meshes": Array}
var _pickables: Dictionary = {}
var _body_keys: Dictionary = {}
## Colliders of fixed things in the room (kitchen run, shower, built-ins) that
## cannot be changed but must not be clicked through.
var _blockers: Array[StaticBody3D] = []
## original MeshInstance3D -> its clipped copy (null when it needed none).
var _clipped: Dictionary = {}
## original -> its own layers, to give back on leave().
var _clip_layers: Dictionary = {}
var _hovered: String = ""
var _selected: String = ""
## Keys lit together (every piece of a garden area under the mouse).
var _group_hovered: Array[String] = []
var _hover_material: ShaderMaterial
var _select_material: ShaderMaterial


func _init() -> void:
	name = "DesignRoomView"
	_hover_material = ShaderMaterial.new()
	_hover_material.shader = HIGHLIGHT_SHADER
	_hover_material.set_shader_parameter("tint", Color(0.55, 0.8, 1.0, 1.0))
	_hover_material.set_shader_parameter("strength", 1.0)
	_select_material = ShaderMaterial.new()
	_select_material.shader = HIGHLIGHT_SHADER
	_select_material.set_shader_parameter("tint", Color(0.45, 1.0, 0.7, 1.0))
	_select_material.set_shader_parameter("strength", 1.0)


func is_active() -> bool:
	return not room.is_empty()


func enter(next_room: Dictionary, camera: Camera3D) -> void:
	leave()
	room = next_room
	_camera = camera
	_camera.cull_mask = 0xFFFFF & ~HIDDEN_LAYER
	_collect_meshes()
	_cut_mask = -1
	update_cutaway(true)
	_build_pickables()
	if places != null and not places.place_changed.is_connected(_on_place_changed):
		places.place_changed.connect(_on_place_changed)


func leave() -> void:
	set_hovered_group([])
	set_hovered("")
	set_selected("")
	for node: Variant in _clip_layers.keys():
		if is_instance_valid(node):
			(node as GeometryInstance3D).layers = int(_clip_layers[node])
	_clip_layers = {}
	for copy: Variant in _clipped.values():
		if is_instance_valid(copy):
			(copy as Node).queue_free()
	_clipped = {}
	for node: Variant in _hidden.keys():
		if is_instance_valid(node):
			(node as GeometryInstance3D).layers = int(_hidden[node])
	_hidden = {}
	_meshes = []
	for key: String in _pickables.keys():
		_free_pickable(key)
	_pickables = {}
	_body_keys = {}
	for body_variant: Variant in _blockers:
		if is_instance_valid(body_variant):
			var body: StaticBody3D = body_variant
			body.queue_free()
	_blockers = []
	if places != null and places.place_changed.is_connected(_on_place_changed):
		places.place_changed.disconnect(_on_place_changed)
	room = {}


func _exit_tree() -> void:
	leave()


# --- Cutaway ------------------------------------------------------------------

func _collect_meshes() -> void:
	_meshes = []
	if scene_root == null:
		return
	for node: Node in scene_root.find_children("*", "GeometryInstance3D", true, false):
		var geometry: GeometryInstance3D = node as GeometryInstance3D
		if skip_root != null and (geometry == skip_root or skip_root.is_ancestor_of(geometry)):
			continue
		if is_ancestor_of(geometry):
			continue
		if _in_group_above(geometry, "live_partner"):
			# The partner's character walks around: never cut, picked or a blocker.
			continue
		var box: AABB = geometry.global_transform * geometry.get_aabb()
		_meshes.append([geometry, box, geometry.layers])


## Which sides of the room the camera is beyond: bit 0 west (-X), 1 east (+X),
## 2 north (-Z), 3 south (+Z).
func _camera_sides() -> int:
	if _camera == null or bool(room.get("outdoor", false)):
		return 0 if _camera == null else 16
	var rect: Rect2 = room["rect"]
	var eye: Vector3 = _camera.global_position
	# A side is cut when the camera is beyond it, or above the room on its
	# third (looking down from above the ceiling line, near walls block too).
	var mask: int = 0
	if eye.x < rect.position.x + rect.size.x * 0.3:
		mask |= 1
	if eye.x > rect.end.x - rect.size.x * 0.3:
		mask |= 2
	if eye.z < rect.position.y + rect.size.y * 0.3:
		mask |= 4
	if eye.z > rect.end.y - rect.size.y * 0.3:
		mask |= 8
	return mask


func update_cutaway(force: bool = false) -> void:
	if room.is_empty():
		return
	var sides: int = _camera_sides()
	if sides == _cut_mask and not force:
		return
	_cut_mask = sides
	var outdoor: bool = bool(room.get("outdoor", false))
	var rect: Rect2 = room["rect"]
	var low: float = float(room["floor_y"])
	var high: float = low + float(room["height"])
	var area: Rect2 = rect.grow(ROOM_MARGIN)
	# A mesh can be freed under us (a shared-home change rebuilds a model),
	# so check it before giving it a type; typed assignment of a freed
	# instance is a script error.
	var any_freed: bool = false
	for entry: Array in _meshes:
		var geometry_variant: Variant = entry[0]
		if not is_instance_valid(geometry_variant):
			any_freed = true
			continue
		var geometry: GeometryInstance3D = geometry_variant
		var box: AABB = entry[1]
		var hide: bool = false
		if outdoor and str(room.get("id", "")) != "balcony" and box.position.y > low + OUTDOOR_CUT_HEIGHT:
			# Roofs, the upper floor and the balcony would hide the garden.
			hide = true
		elif outdoor and room.has("zone") and _in_group_above(geometry, "villa_trees"):
			var tree_flat: Rect2 = Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
			hide = tree_flat.intersects(rect.grow(ZONE_TREE_CUT)) and not rect.grow(0.3).has_point(tree_flat.get_center())
		elif not outdoor:
			var centre: Vector3 = box.get_center()
			var flat: Rect2 = Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
			if box.position.y >= high - 0.15 or geometry.is_in_group("villa_ceilings"):
				hide = true
			elif box.end.y <= low - 0.35:
				hide = true
			elif low > 0.5 and box.position.y < low - 0.35:
				# Upstairs, the floor below (its walls, curtains, lamps and
				# the stairs) would hang under the room.
				hide = true
			elif not flat.intersects(area, true):
				hide = true
			elif (sides & 1) != 0 and centre.x < rect.position.x + WALL_CUT:
				hide = true
			elif (sides & 2) != 0 and centre.x > rect.end.x - WALL_CUT:
				hide = true
			elif (sides & 4) != 0 and centre.z < rect.position.y + WALL_CUT:
				hide = true
			elif (sides & 8) != 0 and centre.z > rect.end.y - WALL_CUT:
				hide = true
		_set_hidden(geometry, hide, int(entry[2]))
		if not outdoor:
			_update_clip(geometry, box, hide, int(entry[2]), area)
	if any_freed:
		_forget_freed()
	_refresh_pick_layers()


## Shows a long mesh through a copy clipped to the room area (made once per room).
func _update_clip(geometry: GeometryInstance3D, box: AABB, hide: bool, original_layers: int, area: Rect2) -> void:
	if not geometry is MeshInstance3D:
		return
	var copy: MeshInstance3D = null
	if _clipped.has(geometry):
		var known: Variant = _clipped[geometry]
		copy = known if known != null and is_instance_valid(known) else null
	elif not hide:
		var overhang: bool = box.position.x < area.position.x - CLIP_OVERHANG or box.end.x > area.end.x + CLIP_OVERHANG \
			or box.position.z < area.position.y - CLIP_OVERHANG or box.end.z > area.end.y + CLIP_OVERHANG
		if overhang and not _in_place(geometry) and (geometry as MeshInstance3D).skin == null:
			copy = clipped_copy(geometry as MeshInstance3D, area)
			if copy != null:
				copy.layers = original_layers
				add_child(copy)
				copy.top_level = true
				copy.global_transform = Transform3D.IDENTITY
		_clipped[geometry] = copy
	if copy == null:
		return
	copy.visible = not hide
	if not hide:
		if not _clip_layers.has(geometry):
			_clip_layers[geometry] = original_layers
		geometry.layers = HIDDEN_LAYER


## A copy of a mesh in world space with everything outside area (x, z) cut off,
## or null when nothing is left or the mesh is too big to clip.
static func clipped_copy(source: MeshInstance3D, area: Rect2) -> MeshInstance3D:
	var mesh: Mesh = source.mesh
	if mesh == null:
		return null
	var to_world: Transform3D = source.global_transform
	var normal_basis: Basis = to_world.basis.inverse().transposed()
	var result: ArrayMesh = ArrayMesh.new()
	var materials: Array[Material] = []
	var surface_map: Array[int] = []
	var triangles: int = 0
	for surface: int in mesh.get_surface_count():
		if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
			return null
		var arrays: Array = mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var count: int = indices.size() if not indices.is_empty() else vertices.size()
		triangles += count / 3
		if triangles > CLIP_MAX_TRIANGLES:
			return null
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var tool: SurfaceTool = SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var added: int = 0
		for corner: int in range(0, count - 2, 3):
			var polygon: Array = []
			for k: int in 3:
				var index: int = indices[corner + k] if not indices.is_empty() else corner + k
				polygon.append({
					"p": to_world * vertices[index],
					"n": (normal_basis * normals[index]).normalized() if not normals.is_empty() else Vector3.UP,
					"uv": uvs[index] if not uvs.is_empty() else Vector2.ZERO,
					"c": colors[index] if not colors.is_empty() else Color.WHITE,
				})
			polygon = _clip_polygon(polygon, 0, area.position.x, 1.0)
			polygon = _clip_polygon(polygon, 0, area.end.x, -1.0)
			polygon = _clip_polygon(polygon, 2, area.position.y, 1.0)
			polygon = _clip_polygon(polygon, 2, area.end.y, -1.0)
			for fan: int in range(1, polygon.size() - 1):
				for vertex: Dictionary in [polygon[0], polygon[fan], polygon[fan + 1]]:
					tool.set_normal(vertex["n"])
					tool.set_uv(vertex["uv"])
					if not colors.is_empty():
						tool.set_color(vertex["c"])
					tool.add_vertex(vertex["p"])
				added += 1
		if added == 0:
			continue
		if not uvs.is_empty():
			tool.generate_tangents()
		tool.commit(result)
		materials.append(source.get_active_material(surface))
		surface_map.append(surface)
	if result.get_surface_count() == 0:
		return null
	var copy: MeshInstance3D = MeshInstance3D.new()
	copy.name = "Clipped_%s" % source.name
	copy.mesh = result
	for surface: int in materials.size():
		copy.set_surface_override_material(surface, materials[surface])
	copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	copy.set_meta("clip_source", source)
	copy.set_meta("surface_map", surface_map)
	return copy


## Keeps the part of a convex polygon on one side of the plane axis = value
## (side 1: values above it stay; -1: values below it stay).
static func _clip_polygon(polygon: Array, axis: int, value: float, side: float) -> Array:
	if polygon.is_empty():
		return polygon
	var result: Array = []
	for index: int in polygon.size():
		var current: Dictionary = polygon[index]
		var following: Dictionary = polygon[(index + 1) % polygon.size()]
		var current_in: float = ((current["p"] as Vector3)[axis] - value) * side
		var following_in: float = ((following["p"] as Vector3)[axis] - value) * side
		if current_in >= 0.0:
			result.append(current)
		if (current_in >= 0.0) != (following_in >= 0.0):
			var t: float = current_in / (current_in - following_in)
			result.append({
				"p": (current["p"] as Vector3).lerp(following["p"], t),
				"n": (current["n"] as Vector3).lerp(following["n"], t).normalized(),
				"uv": (current["uv"] as Vector2).lerp(following["uv"], t),
				"c": (current["c"] as Color).lerp(following["c"], t),
			})
	return result


## Drops meshes that were freed (and their clipped copies) from the lists.
func _forget_freed() -> void:
	var kept: Array = []
	for entry: Array in _meshes:
		if is_instance_valid(entry[0]):
			kept.append(entry)
	_meshes = kept
	for source: Variant in _clipped.keys():
		if not is_instance_valid(source):
			var copy: Variant = _clipped[source]
			if copy != null and is_instance_valid(copy):
				(copy as Node).queue_free()
			_clipped.erase(source)
	for table: Dictionary in [_hidden, _clip_layers]:
		for node: Variant in table.keys():
			if not is_instance_valid(node):
				table.erase(node)


func _set_hidden(geometry: GeometryInstance3D, hide: bool, original: int) -> void:
	if hide:
		if not _hidden.has(geometry):
			_hidden[geometry] = original
		geometry.layers = HIDDEN_LAYER
	elif _hidden.has(geometry):
		geometry.layers = int(_hidden[geometry])
		_hidden.erase(geometry)


func is_cut(geometry: GeometryInstance3D) -> bool:
	return _hidden.has(geometry)


func _process(_delta: float) -> void:
	if not room.is_empty():
		update_cutaway()
		_sync_clipped()


## Copies follow their originals' look (a wall finish being previewed, a highlight).
func _sync_clipped() -> void:
	for source: Variant in _clipped:
		var copy_variant: Variant = _clipped[source]
		if copy_variant == null or not is_instance_valid(copy_variant) or not is_instance_valid(source):
			continue
		var copy: MeshInstance3D = copy_variant
		var original: MeshInstance3D = source
		copy.material_overlay = original.material_overlay
		var surface_map: Array = copy.get_meta("surface_map", [])
		for surface: int in surface_map.size():
			var material: Material = original.get_active_material(int(surface_map[surface]))
			if copy.get_surface_override_material(surface) != material:
				copy.set_surface_override_material(surface, material)


func clipped_count() -> int:
	var count: int = 0
	for copy: Variant in _clipped.values():
		if copy != null and is_instance_valid(copy) and (copy as Node3D).visible:
			count += 1
	return count


func clipped_copy_of(source: MeshInstance3D) -> MeshInstance3D:
	var copy: Variant = _clipped.get(source)
	return copy as MeshInstance3D if copy != null and is_instance_valid(copy) else null


# --- Picking ------------------------------------------------------------------

## A target: {"type": "place"|"wall"|"floor", "id": place or room id, "name": text}.
static func key_of(target: Dictionary) -> String:
	return "" if target.is_empty() else "%s:%s" % [target.get("type", ""), target.get("id", "")]


func _build_pickables() -> void:
	if places != null:
		for place_id: String in room.get("places", []):
			_build_place(place_id)
	if bool(room.get("finishes", false)) and scene_root != null:
		var room_id: String = str(room["id"])
		var walls: Array = []
		for node: Node in scene_root.get_tree().get_nodes_in_group("villa_room_paint"):
			if str(node.get_meta("room_id", "")) == room_id and node is MeshInstance3D:
				walls.append(node)
		_add_pickable({"type": "wall", "id": room_id, "name": "Walls"}, walls)
		var floors: Array = []
		for node: Node in scene_root.get_tree().get_nodes_in_group("villa_floors"):
			if str(node.get_meta("room_id", "")) != room_id:
				continue
			if node is MeshInstance3D:
				floors.append(node)
			for child: Node in node.find_children("*", "MeshInstance3D", true, false):
				floors.append(child)
		_add_pickable({"type": "floor", "id": room_id, "name": "Floor"}, floors)
	_build_blockers()
	_refresh_pick_layers()


## Fixed meshes standing inside an indoor room, away from its walls and above
## its floor, that belong to no furniture place and no pickable.
func _build_blockers() -> void:
	if bool(room.get("outdoor", false)):
		return
	var picked: Dictionary = {}
	for key: String in _pickables:
		for mesh_variant: Variant in _pickables[key]["meshes"]:
			picked[mesh_variant] = true
	var inner: Rect2 = (room["rect"] as Rect2).grow(-WALL_CUT)
	var low: float = float(room["floor_y"])
	var high: float = low + float(room["height"])
	for entry: Array in _meshes:
		var geometry_variant: Variant = entry[0]
		if not is_instance_valid(geometry_variant) or not geometry_variant is MeshInstance3D or picked.has(geometry_variant):
			continue
		var mesh_instance: MeshInstance3D = geometry_variant
		if mesh_instance.mesh == null or not mesh_instance.is_visible_in_tree():
			continue
		var box: AABB = entry[1]
		if box.position.y < low + 0.03 or box.end.y > high - 0.1:
			continue
		# Small things (a photo camera on a table) let the click reach the
		# furniture they stand on.
		if box.get_longest_axis_size() < MIN_BLOCKER_SIZE:
			continue
		if not inner.encloses(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)):
			continue
		if _in_place(mesh_instance):
			continue
		var shape: Shape3D = mesh_instance.mesh.create_trimesh_shape()
		if shape == null:
			continue
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "Blocker"
		body.collision_layer = PICK_LAYER
		body.collision_mask = 0
		body.set_meta("design_mesh", mesh_instance)
		var collider: CollisionShape3D = CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
		body.global_transform = mesh_instance.global_transform
		_blockers.append(body)


func _in_group_above(node: Node, group: String) -> bool:
	var current: Node = node
	while current != null and current != scene_root:
		if current.is_in_group(group):
			return true
		current = current.get_parent()
	return false


func _in_place(node: Node) -> bool:
	var parent: Node = node.get_parent()
	while parent != null and parent != scene_root:
		if parent.is_in_group(FurniturePlaces.PLACE_GROUP):
			return true
		parent = parent.get_parent()
	return false


func blocker_count() -> int:
	return _blockers.size()


func _build_place(place_id: String) -> void:
	var node: Node3D = places.place_node(place_id)
	if node == null:
		return
	var meshes: Array = []
	for child: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = child as MeshInstance3D
		if mesh_instance.is_visible_in_tree() and mesh_instance.mesh != null:
			meshes.append(mesh_instance)
	_add_pickable({"type": "place", "id": place_id, "name": places.place_name(place_id)}, meshes)


func _add_pickable(target: Dictionary, meshes: Array) -> void:
	var key: String = key_of(target)
	_free_pickable(key)
	var bodies: Array[StaticBody3D] = []
	for mesh_variant: Variant in meshes:
		var mesh_instance: MeshInstance3D = mesh_variant
		if mesh_instance.mesh == null:
			continue
		var shape: Shape3D = mesh_instance.mesh.create_trimesh_shape()
		if shape == null:
			continue
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "Pick"
		body.collision_layer = PICK_LAYER
		body.collision_mask = 0
		body.set_meta("design_mesh", mesh_instance)
		var collider: CollisionShape3D = CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
		body.global_transform = mesh_instance.global_transform
		bodies.append(body)
		_body_keys[body.get_instance_id()] = key
	_pickables[key] = {"target": target, "bodies": bodies, "meshes": meshes}


func _free_pickable(key: String) -> void:
	if not _pickables.has(key):
		return
	for body: StaticBody3D in _pickables[key]["bodies"]:
		if is_instance_valid(body):
			_body_keys.erase(body.get_instance_id())
			body.queue_free()
	_clear_overlay(key)
	_pickables.erase(key)


## Cut-away walls must not be picked through.
func _refresh_pick_layers() -> void:
	for key: String in _pickables:
		for body_variant: Variant in _pickables[key]["bodies"]:
			if not is_instance_valid(body_variant):
				continue
			var body: StaticBody3D = body_variant
			var mesh_instance: Variant = body.get_meta("design_mesh", null)
			var cut: bool = is_instance_valid(mesh_instance) and _hidden.has(mesh_instance)
			body.collision_layer = 0 if cut else PICK_LAYER
	for body_variant: Variant in _blockers:
		if is_instance_valid(body_variant):
			var body: StaticBody3D = body_variant
			var blocker_mesh: Variant = body.get_meta("design_mesh", null)
			var hidden: bool = not is_instance_valid(blocker_mesh) or _hidden.has(blocker_mesh) or not (blocker_mesh as Node3D).is_visible_in_tree()
			body.collision_layer = 0 if hidden else PICK_LAYER


func _on_place_changed(place_id: String) -> void:
	if place_id in room.get("places", []):
		var key: String = key_of({"type": "place", "id": place_id})
		var was_hovered: bool = _hovered == key
		var was_selected: bool = _selected == key
		_clear_overlay(key)
		# New meshes appear a frame later (the old model is freed then).
		await get_tree().process_frame
		if room.is_empty():
			return
		_build_place(place_id)
		_refresh_pick_layers()
		if was_hovered and not was_selected:
			_apply_overlay(key, _hover_material)


## What is under a screen point, or {}.
func pick(screen_point: Vector2) -> Dictionary:
	if _camera == null or room.is_empty() or not is_inside_tree():
		return {}
	var from: Vector3 = _camera.project_ray_origin(screen_point)
	var to: Vector3 = from + _camera.project_ray_normal(screen_point) * PICK_LENGTH
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, PICK_LAYER)
	query.collide_with_areas = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or not hit.get("collider") is Object:
		return {}
	var key: String = str(_body_keys.get((hit["collider"] as Object).get_instance_id(), ""))
	return (_pickables[key]["target"] as Dictionary).duplicate() if _pickables.has(key) else {}


func pickable_targets() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for key: String in _pickables:
		result.append((_pickables[key]["target"] as Dictionary).duplicate())
	return result


## The middle of a target on screen (for tests and tools).
func screen_point_of(target: Dictionary) -> Vector2:
	var key: String = key_of(target)
	if not _pickables.has(key) or _camera == null:
		return Vector2(-1.0, -1.0)
	var box: AABB = AABB()
	var first: bool = true
	for mesh_variant: Variant in _pickables[key]["meshes"]:
		if not is_instance_valid(mesh_variant):
			continue
		var mesh_instance: MeshInstance3D = mesh_variant
		if _hidden.has(mesh_instance):
			continue
		var mesh_box: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		box = mesh_box if first else box.merge(mesh_box)
		first = false
	if first:
		return Vector2(-1.0, -1.0)
	var point: Vector3 = box.get_center()
	if not key.begins_with("place:"):
		return _camera.unproject_position(point)
	# A point on the piece itself: a lounger's middle is air above its seat.
	var first_try: Vector2 = Vector2(-1.0, -1.0)
	for height: float in [0.7, 0.5, 0.3, 0.85, 0.15]:
		point.y = box.position.y + box.size.y * height
		var screen: Vector2 = _camera.unproject_position(point)
		if first_try.x < 0.0:
			first_try = screen
		if key_of(pick(screen)) == key:
			return screen
	return first_try


# --- Highlight ------------------------------------------------------------------

func set_hovered(key: String) -> void:
	if key == _hovered:
		return
	if _hovered != "" and _hovered != _selected:
		_clear_overlay(_hovered)
	_hovered = key
	if _hovered != "" and _hovered != _selected:
		_apply_overlay(_hovered, _hover_material)
	hover_changed.emit((_pickables[key]["target"] as Dictionary).duplicate() if _pickables.has(key) else {})


func set_selected(key: String) -> void:
	if key == _selected:
		return
	if _selected != "":
		_clear_overlay(_selected)
		if _selected == _hovered:
			_apply_overlay(_selected, _hover_material)
	_selected = key
	# The chosen piece shows its real colours while it is edited; only the
	# pieces under the mouse glow.
	if _selected != "":
		_clear_overlay(_selected)


## Lights several targets at once (an area's pieces); [] clears them.
func set_hovered_group(keys: Array[String]) -> void:
	if keys == _group_hovered:
		return
	for key: String in _group_hovered:
		if key != _selected and key != _hovered:
			_clear_overlay(key)
	_group_hovered = keys.duplicate()
	for key: String in _group_hovered:
		if key != _selected:
			_apply_overlay(key, _hover_material)


func get_hovered_group() -> Array[String]:
	return _group_hovered.duplicate()


func get_hovered() -> String:
	return _hovered


func get_selected() -> String:
	return _selected


func _apply_overlay(key: String, material: Material) -> void:
	if not _pickables.has(key):
		return
	for mesh_variant: Variant in _pickables[key]["meshes"]:
		if is_instance_valid(mesh_variant):
			(mesh_variant as GeometryInstance3D).material_overlay = material


func _clear_overlay(key: String) -> void:
	if not _pickables.has(key):
		return
	for mesh_variant: Variant in _pickables[key]["meshes"]:
		if is_instance_valid(mesh_variant):
			var geometry: GeometryInstance3D = mesh_variant
			if geometry.material_overlay == _hover_material or geometry.material_overlay == _select_material:
				geometry.material_overlay = null


func has_overlay(key: String) -> bool:
	if not _pickables.has(key):
		return false
	for mesh_variant: Variant in _pickables[key]["meshes"]:
		if is_instance_valid(mesh_variant) and (mesh_variant as GeometryInstance3D).material_overlay != null:
			return true
	return false
