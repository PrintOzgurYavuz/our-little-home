extends Node3D
class_name CustomizableObject
## A placed model whose surfaces can take materials from the material library.
##
## Slots come from the model's own imported materials: every surface that uses
## the Blender material "linen" belongs to the slot "linen", whatever mesh it is
## on. A slot's category ("fabric") decides which library materials fit it.
##
## Changes are made with per-instance surface overrides
## (MeshInstance3D.set_surface_override_material), so the imported scene, its
## meshes and its materials are never edited, and two copies of the same model
## can wear different materials. "Original" removes the override again.
##
## Choices are saved per object_id through SaveManager (object_materials.json).
## The object shows a preview until keep_changes() or discard_preview().

signal appearance_changed(customizable: CustomizableObject)

const MATERIAL_LIBRARY = preload("res://scripts/customization/material_library.gd")
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const GROUP: String = "customizable_objects"
const ORIGINAL: String = ""

## Stable id used in the save file, for example "villa:sofa" or "sandbox:sofa_a".
@export var object_id: String = ""
## Asset id from assets/models/asset_library.json, when the model comes from it.
@export var asset_id: String = ""
@export var display_name: String = ""
## Adds a box the player can aim at; interacting opens the material panel.
@export var add_interaction: bool = true

## slot_id -> {"label", "category", "source", "targets": [[MeshInstance3D, surface, original_override]]}
var _slots: Dictionary = {}
var _slot_order: Array[String] = []
## slot_id -> material id ("" = original) for choices not saved yet.
var _preview: Dictionary = {}
var _scanned: bool = false
var _target: Node
## When set, the surfaces of these nodes are scanned instead of this node's
## own children: used for the house's original pieces, which are built in code
## and stay where they are (see for_original()).
var scan_roots: Array[Node] = []
## The kind of piece ("sofa"), to tell upholstery from paint; else the asset's.
var kind_hint: String = ""


## Builds a customisable object from a library asset. Returns null when the
## asset or its scene is missing.
static func from_asset(new_object_id: String, new_asset_id: String) -> CustomizableObject:
	var path: String = ASSET_CATALOG.scene_path(new_asset_id)
	if path == "" or not ResourceLoader.exists(path):
		push_warning("Customisable object %s: asset %s has no scene." % [new_object_id, new_asset_id])
		return null
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		return null
	var object: CustomizableObject = CustomizableObject.new()
	object.object_id = new_object_id
	object.asset_id = new_asset_id
	object.name = new_object_id.validate_node_name().replace(":", "_")
	object.add_child(scene.instantiate())
	return object


## Materials for an original piece of the house: its parts keep their meshes;
## a part's material_override (a named house material such as "linen") is a
## slot. Saved under object_id like any other object.
static func for_original(new_object_id: String, new_display_name: String, kind: String, parts: Array[Node]) -> CustomizableObject:
	var object: CustomizableObject = CustomizableObject.new()
	object.object_id = new_object_id
	object.display_name = new_display_name
	object.kind_hint = kind
	object.add_interaction = false
	object.scan_roots = parts
	object.name = "OriginalMaterials"
	return object


func _ready() -> void:
	add_to_group(GROUP)
	if display_name == "":
		display_name = ASSET_CATALOG.display_name(asset_id) if asset_id != "" else name.capitalize()
	scan_slots()
	if add_interaction:
		_add_interaction_box()
	if not SaveManager.object_materials_changed.is_connected(_on_saved_choices_changed):
		SaveManager.object_materials_changed.connect(_on_saved_choices_changed)
	apply_saved()


func _exit_tree() -> void:
	if SaveManager.object_materials_changed.is_connected(_on_saved_choices_changed):
		SaveManager.object_materials_changed.disconnect(_on_saved_choices_changed)


## Finds the customisable surfaces. Safe to call again after the model changes.
func scan_slots() -> void:
	_slots = {}
	_slot_order = []
	var hint: String = kind_hint if kind_hint != "" else (ASSET_CATALOG.kind_hint(asset_id) if asset_id != "" else name)
	var meshes: Array[MeshInstance3D] = []
	if scan_roots.is_empty():
		meshes = _mesh_instances(self)
	else:
		for root: Node in scan_roots:
			if is_instance_valid(root):
				meshes.append_array(_mesh_instances(root))
	for mesh_instance: MeshInstance3D in meshes:
		if mesh_instance.mesh == null:
			continue
		if mesh_instance.material_override != null:
			# A whole-mesh material (the house's own pieces): surface -1.
			_add_target(mesh_instance, -1, mesh_instance.material_override, mesh_instance.material_override, hint)
			continue
		for surface: int in mesh_instance.mesh.get_surface_count():
			var source: Material = mesh_instance.mesh.surface_get_material(surface)
			if source == null:
				continue
			var slot_id: String = slot_id_for(source.resource_name)
			if slot_id == "":
				continue
			var category: String = MATERIAL_LIBRARY.slot_category_for(slot_id, hint, source)
			if category == "":
				continue
			if not _slots.has(slot_id):
				_slots[slot_id] = {
					"label": _slot_label(slot_id, category),
					"category": category,
					"source": source.resource_name,
					"targets": [],
				}
				_slot_order.append(slot_id)
			(_slots[slot_id]["targets"] as Array).append([
				mesh_instance, surface, mesh_instance.get_surface_override_material(surface)
			])
	_scanned = true


func _add_target(mesh_instance: MeshInstance3D, surface: int, source: Material, original: Material, hint: String) -> void:
	var slot_id: String = slot_id_for(source.resource_name)
	if slot_id == "":
		return
	var category: String = MATERIAL_LIBRARY.slot_category_for(slot_id, hint, source)
	if category == "":
		return
	if not _slots.has(slot_id):
		_slots[slot_id] = {
			"label": _slot_label(slot_id, category),
			"category": category,
			"source": source.resource_name,
			"targets": [],
		}
		_slot_order.append(slot_id)
	(_slots[slot_id]["targets"] as Array).append([mesh_instance, surface, original])


## Imported names can carry Blender's ".001" suffixes; slots use the clean name.
static func slot_id_for(source_name: String) -> String:
	var clean: String = source_name.to_lower().strip_edges()
	var dot: int = clean.find(".")
	if dot > 0:
		clean = clean.substr(0, dot)
	var pattern: RegEx = RegEx.new()
	pattern.compile("^[a-z0-9_]{1,48}$")
	return clean if pattern.search(clean) != null else ""


func slot_ids() -> Array[String]:
	return _slot_order.duplicate()


func has_slot(slot_id: String) -> bool:
	return _slots.has(slot_id)


func slot_label(slot_id: String) -> String:
	return str(_slots.get(slot_id, {}).get("label", slot_id))


func slot_category(slot_id: String) -> String:
	return str(_slots.get(slot_id, {}).get("category", ""))


func surface_count(slot_id: String) -> int:
	return (_slots.get(slot_id, {}).get("targets", []) as Array).size()


## Library materials this slot accepts, its own category first.
func compatible_materials(slot_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for category: String in MATERIAL_LIBRARY.compatible_categories(slot_category(slot_id)):
		result.append_array(MATERIAL_LIBRARY.materials_in(category))
	return result


func can_use(slot_id: String, material_id: String) -> bool:
	if not has_slot(slot_id):
		return false
	return material_id == ORIGINAL or MATERIAL_LIBRARY.is_compatible(slot_category(slot_id), material_id)


## Saved choices for this object: slot_id -> material id.
func saved_choices() -> Dictionary:
	return SaveManager.get_object_materials(object_id)


## What the slot shows now, previewed or saved ("" = original).
func current_choice(slot_id: String) -> String:
	if _preview.has(slot_id):
		return str(_preview[slot_id])
	return str(saved_choices().get(slot_id, ORIGINAL))


## Shows a material on one slot without saving. Returns "" or an error.
func preview_material(slot_id: String, material_id: String) -> String:
	if not has_slot(slot_id):
		return "This object has no '%s' surface." % slot_id
	if not can_use(slot_id, material_id):
		return "%s does not suit the %s." % [MATERIAL_LIBRARY.get_entry(material_id).get("name", material_id), slot_label(slot_id).to_lower()]
	_preview[slot_id] = material_id
	_show(slot_id, material_id)
	appearance_changed.emit(self)
	return ""


## The previewed slots, slot id -> material id (a copy).
func preview_choices() -> Dictionary:
	return _preview.duplicate()


func has_unsaved_changes() -> bool:
	var saved: Dictionary = saved_choices()
	for slot_id: String in _preview:
		if str(_preview[slot_id]) != str(saved.get(slot_id, ORIGINAL)):
			return true
	return false


## Saves the previewed slots. Returns "" or the save error (then the preview stays).
func keep_changes() -> String:
	if _preview.is_empty():
		return ""
	var next: Dictionary = saved_choices()
	for slot_id: String in _preview:
		if str(_preview[slot_id]) == ORIGINAL:
			next.erase(slot_id)
		else:
			next[slot_id] = str(_preview[slot_id])
	var error: String = SaveManager.set_object_materials(object_id, asset_id, next)
	if error != "":
		return error
	_preview = {}
	apply_saved()
	return ""


## Drops the preview and shows the saved look again.
func discard_preview() -> void:
	_preview = {}
	apply_saved()


## Previews "original" on every slot (still needs keep_changes()).
func preview_all_original() -> void:
	for slot_id: String in _slot_order:
		_preview[slot_id] = ORIGINAL
		_show(slot_id, ORIGINAL)
	appearance_changed.emit(self)


## Shows the saved look. Saved slots this model does not have, and materials
## that no longer exist or no longer fit, are left out (and kept in the file).
func apply_saved() -> void:
	if not _scanned:
		return
	var saved: Dictionary = saved_choices()
	for slot_id: String in _slot_order:
		var choice: String = str(_preview.get(slot_id, saved.get(slot_id, ORIGINAL)))
		if not can_use(slot_id, choice):
			choice = ORIGINAL
		_show(slot_id, choice)
	appearance_changed.emit(self)


## The material a surface shows now (for tests and tools).
## The material the slot had before any choice (for showing "Original").
func original_material(slot_id: String) -> Material:
	var targets: Array = _slots.get(slot_id, {}).get("targets", [])
	if targets.is_empty():
		return null
	var target: Array = targets[0]
	if target[2] != null:
		return target[2]
	var mesh_instance: MeshInstance3D = target[0]
	if not is_instance_valid(mesh_instance) or int(target[1]) < 0 or mesh_instance.mesh == null:
		return null
	return mesh_instance.mesh.surface_get_material(int(target[1]))


func shown_material(slot_id: String, index: int = 0) -> Material:
	var targets: Array = _slots.get(slot_id, {}).get("targets", [])
	if index >= targets.size():
		return null
	var target: Array = targets[index]
	var mesh_instance: MeshInstance3D = target[0]
	if int(target[1]) < 0:
		return mesh_instance.material_override
	return mesh_instance.get_active_material(int(target[1]))


func _show(slot_id: String, material_id: String) -> void:
	var glowing: bool = MATERIAL_LIBRARY.is_glowing_slot(slot_category(slot_id))
	var material: Material = null if material_id == ORIGINAL else MATERIAL_LIBRARY.get_material(material_id)
	for target: Array in _slots[slot_id]["targets"]:
		var mesh_instance: MeshInstance3D = target[0]
		if not is_instance_valid(mesh_instance):
			continue
		if int(target[1]) < 0:
			var whole: Material = target[2]
			if material_id != ORIGINAL:
				whole = material
				if glowing:
					var lit: BaseMaterial3D = target[2] as BaseMaterial3D
					whole = MATERIAL_LIBRARY.get_glow_material(material_id, lit.emission_energy_multiplier if lit != null and lit.emission_enabled else 0.4)
			mesh_instance.material_override = whole
			continue
		if glowing and material_id != ORIGINAL:
			# Lamp shades keep glowing as brightly as the imported shade did.
			var source: BaseMaterial3D = mesh_instance.mesh.surface_get_material(int(target[1])) as BaseMaterial3D
			var energy: float = source.emission_energy_multiplier if source != null and source.emission_enabled else 0.4
			mesh_instance.set_surface_override_material(int(target[1]), MATERIAL_LIBRARY.get_glow_material(material_id, energy))
			continue
		# "Original" puts back whatever override the scene itself had (usually none).
		mesh_instance.set_surface_override_material(int(target[1]), material if material != null else target[2])


func _on_saved_choices_changed(changed_id: String) -> void:
	if changed_id == "" or changed_id == object_id:
		if changed_id == "":
			_preview = {}
		apply_saved()


func _slot_label(slot_id: String, category: String) -> String:
	return "%s (%s)" % [MATERIAL_LIBRARY.category_name(category), slot_id.replace("_", " ")]


func _mesh_instances(root: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		result.append(root as MeshInstance3D)
	for child: Node in root.get_children():
		if child == _target:
			continue
		result.append_array(_mesh_instances(child))
	return result


## A box around the model, on the interaction layer, that opens the panel.
func _add_interaction_box() -> void:
	var bounds: AABB = _local_bounds(self, Transform3D())
	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0 or bounds.size.z <= 0.0:
		return
	var body: CustomizeTarget = CustomizeTarget.new()
	body.name = "CustomizeTarget"
	body.customizable = self
	body.display_name = display_name
	body.interaction_prompt = "Change the %s" % display_name.to_lower()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = bounds.size
	shape.shape = box
	shape.position = bounds.get_center()
	body.add_child(shape)
	_target = body
	add_child(body)


func _local_bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var transform: Transform3D = parent_transform
	if node != self and node is Node3D:
		transform = parent_transform * (node as Node3D).transform
	var result: AABB = AABB()
	var has_result: bool = false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		result = transform * (node as MeshInstance3D).get_aabb()
		has_result = true
	for child: Node in node.get_children():
		var child_bounds: AABB = _local_bounds(child, transform)
		if child_bounds.size == Vector3.ZERO:
			continue
		result = child_bounds if not has_result else result.merge(child_bounds)
		has_result = true
	return result
