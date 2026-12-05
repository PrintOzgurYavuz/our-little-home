extends Node3D
class_name VillaLighting

## Warm interior lamps: one ceiling lamp (visible shade + OmniLight3D) per
## lived-in room from villa_layout.json. Shadows stay off to keep the light
## count cheap on the Compatibility renderer.
##
## Each lamp's cord and shade are a furniture place ("ceiling_lamp_<room>",
## kind ceiling_lamp), so the Home Studio can hang another lamp there; the
## light itself stays.

const LAYOUT_PATH: String = "res://content/architecture/villa_layout.json"
const HOUSE_MATERIALS = preload("res://scripts/house/house_materials.gd")
const SKIPPED_ROOMS: Array[String] = ["stair", "void", "balcony"]
const LAMP_DROP: float = 0.45
const WARM_LIGHT: Color = Color(1.0, 0.72, 0.46)


func _ready() -> void:
	var file: FileAccess = FileAccess.open(LAYOUT_PATH, FileAccess.READ)
	if file == null:
		push_error("Villa lighting could not read %s." % LAYOUT_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Villa lighting found an invalid layout file.")
		return
	var layout: Dictionary = parsed
	var floor_height: float = float(layout.get("floor_height", 3.0))
	var wall_height: float = float(layout.get("wall_height", 2.7))
	var rooms: Dictionary = layout.get("rooms", {})
	for floor_key: String in rooms.keys():
		for room_variant: Variant in rooms[floor_key]:
			var room: Dictionary = room_variant
			var room_id: String = str(room.get("id", ""))
			if room_id in SKIPPED_ROOMS:
				continue
			var start: Vector2 = Vector2(float(room["x0"]), float(room["y0"]))
			var end: Vector2 = Vector2(float(room["x1"]), float(room["y1"]))
			var area: float = absf((end - start).x * (end - start).y)
			var ceiling_y: float = float(floor_key) * floor_height + wall_height
			_add_lamp(room_id, floor_key, (start + end) / 2.0, ceiling_y, area)
	# The places are made after the furniture places were collected.
	get_tree().call_group.call_deferred(FurniturePlaces.GROUP, "collect_places")


func _add_lamp(room_id: String, floor_key: String, center: Vector2, ceiling_y: float, area: float) -> void:
	var lamp_y: float = ceiling_y - LAMP_DROP
	var first_part: int = get_child_count()
	var cord: MeshInstance3D = MeshInstance3D.new()
	cord.name = "LampCord_%s" % room_id
	var cord_mesh: CylinderMesh = CylinderMesh.new()
	cord_mesh.top_radius = 0.008
	cord_mesh.bottom_radius = 0.008
	cord_mesh.height = LAMP_DROP
	cord.mesh = cord_mesh
	cord.material_override = HOUSE_MATERIALS.get_material("metal")
	cord.position = Vector3(center.x, ceiling_y - LAMP_DROP / 2.0, center.y)
	add_child(cord)
	var shade: MeshInstance3D = MeshInstance3D.new()
	shade.name = "LampShade_%s" % room_id
	shade.add_to_group("villa_lamps")
	var shade_mesh: CylinderMesh = CylinderMesh.new()
	shade_mesh.top_radius = 0.1
	shade_mesh.bottom_radius = 0.24
	shade_mesh.height = 0.22
	shade_mesh.radial_segments = 12
	shade.mesh = shade_mesh
	shade.material_override = HOUSE_MATERIALS.get_material("lamp_glow")
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.position = Vector3(center.x, lamp_y, center.y)
	add_child(shade)
	# The place's origin is the ceiling point; a new lamp hangs from it.
	FurniturePlaces.wrap_place(self, first_part, "ceiling_lamp_%s" % room_id, "ceiling_lamp", "Ceiling lamp", room_id,
		Vector3(center.x, ceiling_y, center.y), Vector3(0.9, LAMP_DROP + 0.4, 0.9), Vector3(0.0, 0.0, -1.0))
	var light: OmniLight3D = OmniLight3D.new()
	light.name = "RoomLight_%s_%s" % [floor_key, room_id]
	light.add_to_group("villa_room_lights")
	light.light_color = WARM_LIGHT
	# Larger rooms get a slightly stronger, wider lamp.
	light.omni_range = clampf(sqrt(area) * 1.15, 3.0, 7.5)
	light.light_energy = clampf(0.55 + area / 60.0, 0.6, 1.3)
	light.shadow_enabled = false
	light.position = Vector3(center.x, lamp_y - 0.2, center.y)
	add_child(light)
