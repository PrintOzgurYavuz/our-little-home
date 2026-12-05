extends Node
class_name RenderBudget
## Keeps the number of draw calls down without changing how the house looks
## up close. Most of the cost was the sun's shadow map: every small object
## was drawn into it again. This node:
##   - stops tiny objects (cups, books, frames' trims...) casting sun shadows;
##   - hides small objects beyond 22 m and medium ones beyond 45 m, with a
##     short fade margin, so the garden and the street draw less of the house;
##   - tunes meshes added later too (Furnish models, decor, photos);
##   - turns on anisotropic filtering for textured materials, so floors,
##     decks and grass stay sharp at a low angle further away.
## Meshes that already have a visibility range, and the player's own body,
## are left alone.

const TINY_SIZE: float = 0.35
const SMALL_SIZE: float = 0.7
const MEDIUM_SIZE: float = 1.6
const SMALL_RANGE: float = 22.0
const MEDIUM_RANGE: float = 45.0
const RANGE_MARGIN: float = 2.0
const SKIP_GROUP: StringName = &"render_budget_skip"

var _pending: Array[MeshInstance3D] = []
var _root: Node


## Tunes everything under the parent node (the game scene).
func _ready() -> void:
	name = "RenderBudget"
	_root = get_parent()
	tune_tree(_root)
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is MeshInstance3D and _root != null and _root.is_ancestor_of(node):
		if _pending.is_empty():
			_tune_pending.call_deferred()
		_pending.append(node as MeshInstance3D)


func _tune_pending() -> void:
	var meshes: Array[MeshInstance3D] = _pending
	_pending = []
	for mesh: MeshInstance3D in meshes:
		if is_instance_valid(mesh) and mesh.is_inside_tree():
			tune(mesh)


static func tune_tree(root: Node) -> int:
	var count: int = 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		if tune(node as MeshInstance3D):
			count += 1
	return count


## Returns true when the mesh was changed.
static func tune(mesh: MeshInstance3D) -> bool:
	if mesh.mesh == null or _skipped(mesh):
		return false
	_sharpen_materials(mesh)
	if mesh.visibility_range_end > 0.0:
		return false
	var size: float = (mesh.global_transform * mesh.get_aabb()).size.length()
	if size <= 0.0 or size >= MEDIUM_SIZE:
		return false
	if size < TINY_SIZE and mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.visibility_range_end = SMALL_RANGE if size < SMALL_SIZE else MEDIUM_RANGE
	mesh.visibility_range_end_margin = RANGE_MARGIN
	mesh.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	return true


static var _sharpened: Dictionary = {}


static func _sharpen_materials(mesh: MeshInstance3D) -> void:
	var materials: Array[Material] = []
	if mesh.material_override != null:
		materials.append(mesh.material_override)
	for index: int in mesh.mesh.get_surface_count():
		var surface: Material = mesh.get_active_material(index)
		if surface != null:
			materials.append(surface)
	for material: Material in materials:
		if not material is BaseMaterial3D:
			continue
		var base: BaseMaterial3D = material as BaseMaterial3D
		var key: int = base.get_instance_id()
		if _sharpened.has(key):
			continue
		_sharpened[key] = true
		if base.albedo_texture == null:
			continue
		if base.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:
			base.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		elif base.texture_filter == BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS:
			base.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC


static func _skipped(node: Node) -> bool:
	var current: Node = node
	while current != null:
		if current.is_in_group(SKIP_GROUP) or current is Avatar or current.is_in_group("player"):
			return true
		current = current.get_parent()
	return false
