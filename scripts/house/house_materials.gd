extends RefCounted

static var _materials: Dictionary = {}

## Free CC0 textures (assets/CREDITS.md) applied on top of the palette colours.
## [texture folder, tile size in metres, albedo tint, normal strength].
## World-space triplanar mapping keeps the scale equal on every generated box.
const TEXTURED: Dictionary = {
	"wood_floor": ["WoodFloor051", 2.0, Color(0.92, 0.80, 0.70), 0.6],
	"wood_plank_light": ["Wood098", 1.0, Color(0.95, 0.82, 0.70), 0.4],
	"wood_plank_dark": ["Wood098", 1.0, Color(0.72, 0.58, 0.48), 0.4],
	"wood_trim": ["Wood098", 1.0, Color(0.58, 0.44, 0.35), 0.4],
	"stair_oak": ["WoodFloor051", 1.2, Color(0.80, 0.62, 0.46), 0.6],
	"stair_runner": ["Carpet016", 0.4, Color(0.42, 0.47, 0.55), 0.7],
	"wall_living": ["Plaster001", 2.5, null, 0.35],
	"wall_bedroom": ["Plaster001", 2.5, null, 0.35],
	"wall_library": ["Plaster001", 2.5, null, 0.35],
	"wall_balcony": ["Plaster001", 2.5, null, 0.35],
	"ceiling": ["Plaster001", 3.0, null, 0.2],
	"paint_facade": ["Plaster001", 2.0, null, 0.45],
	"facade_stone": ["Plaster001", 1.2, null, 0.9],
	"gallery_wall": ["Plaster001", 2.5, null, 0.25],
	"paint_girl": ["Plaster001", 2.5, null, 0.3],
	"paint_living": ["Plaster001", 2.5, null, 0.3],
	"paint_kitchen": ["Plaster001", 2.5, null, 0.3],
	"paint_study": ["Plaster001", 2.5, null, 0.3],
	"paint_hall": ["Plaster001", 2.5, null, 0.3],
	"paint_master": ["Plaster001", 2.5, null, 0.3],
	"paint_boy": ["Plaster001", 2.5, null, 0.3],
	"n_wall_0": ["Plaster001", 3.0, null, 0.3],
	"n_wall_1": ["Plaster001", 3.0, null, 0.3],
	"n_wall_2": ["Plaster001", 3.0, null, 0.3],
	"n_wall_3": ["Plaster001", 3.0, null, 0.3],
	"n_wall_4": ["Plaster001", 3.0, null, 0.3],
	"meadow": ["Grass004", 5.0, Color(0.88, 0.95, 0.84), 0.3],
	"bath_floor": ["Tiles141", 0.9, null, 0.5],
	"bath_wall": ["Tiles141", 0.7, null, 0.35],
	"sofa": ["Carpet016", 0.5, null, 0.5],
	"sofa_shadow": ["Carpet016", 0.5, null, 0.5],
	"linen": ["Carpet016", 0.5, null, 0.4],
	"linen_shadow": ["Carpet016", 0.5, null, 0.4],
	"fabric": ["Carpet016", 0.5, null, 0.5],
	"ochre": ["Carpet016", 0.5, null, 0.5],
	"sage": ["Carpet016", 0.5, null, 0.5],
	"rug": ["Carpet016", 0.8, null, 0.7],
	"rug_accent": ["Carpet016", 0.8, null, 0.7],
	"tile": ["Tiles141", 1.2, null, 0.5],
	"pool_tile": ["Tiles141", 1.0, null, 0.5],
	"grass": ["Grass004", 3.0, Color(0.95, 1.0, 0.92), 0.6],
	"paving": ["PavingStones138", 2.0, Color(1.0, 0.97, 0.92), 0.7],
	"letter_paper": ["Paper001", 0.4, null, 0.3],
	"letter_paper_fold": ["Paper001", 0.4, null, 0.3],
}


static func get_material(material_name: String) -> StandardMaterial3D:
	if _materials.has(material_name):
		return _materials[material_name] as StandardMaterial3D

	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.roughness = 0.82

	match material_name:
		"wall_living":
			material.albedo_color = Color(0.79, 0.73, 0.64)
		"wall_bedroom":
			material.albedo_color = Color(0.76, 0.68, 0.59)
		"wall_library":
			material.albedo_color = Color(0.73, 0.70, 0.61)
		"wall_balcony":
			material.albedo_color = Color(0.72, 0.72, 0.65)
		"wood_floor":
			material.albedo_color = Color(0.37, 0.25, 0.16)
		"wood_plank_light":
			material.albedo_color = Color(0.49, 0.35, 0.23)
		"wood_plank_dark":
			material.albedo_color = Color(0.43, 0.29, 0.19)
		"wood_trim":
			material.albedo_color = Color(0.34, 0.22, 0.14)
		"ceiling":
			# Crisp white ceiling paint, cooler than the warm walls.
			material.albedo_color = Color(0.96, 0.96, 0.95)
		"paint_facade":
			material.albedo_color = Color(0.95, 0.92, 0.86)
		"facade_stone":
			material.albedo_color = Color(0.55, 0.53, 0.50)
			material.roughness = 0.9
		"lamp":
			material.albedo_color = Color(0.95, 0.79, 0.52)
			material.emission_enabled = true
			material.emission = Color(1.0, 0.67, 0.34)
			material.emission_energy_multiplier = 0.45
		"sofa":
			material.albedo_color = Color(0.39, 0.48, 0.43)
		"sofa_shadow":
			material.albedo_color = Color(0.30, 0.38, 0.34)
		"linen":
			material.albedo_color = Color(0.79, 0.73, 0.64)
		"linen_shadow":
			material.albedo_color = Color(0.66, 0.59, 0.49)
		"ochre":
			material.albedo_color = Color(0.70, 0.49, 0.28)
		"sage":
			material.albedo_color = Color(0.45, 0.55, 0.44)
		"rug":
			material.albedo_color = Color(0.39, 0.36, 0.30)
		"rug_accent":
			material.albedo_color = Color(0.65, 0.48, 0.32)
		"ceramic":
			material.albedo_color = Color(0.69, 0.47, 0.34)
		"leaf":
			material.albedo_color = Color(0.31, 0.46, 0.34)
		"leaf_light":
			material.albedo_color = Color(0.48, 0.58, 0.38)
		"book_rust":
			material.albedo_color = Color(0.52, 0.31, 0.25)
		"book_sage":
			material.albedo_color = Color(0.39, 0.48, 0.39)
		"book_blue":
			material.albedo_color = Color(0.37, 0.46, 0.51)
		"book_cream":
			material.albedo_color = Color(0.74, 0.65, 0.49)
		"metal":
			material.albedo_color = Color(0.25, 0.29, 0.27)
			material.metallic = 0.25
			material.roughness = 0.58
		"screen":
			material.albedo_color = Color(0.08, 0.12, 0.13)
			material.metallic = 0.12
			material.roughness = 0.36
		"frame":
			material.albedo_color = Color(0.76, 0.64, 0.47)
		"terracotta":
			material.albedo_color = Color(0.57, 0.32, 0.24)
		"glass":
			material.albedo_color = Color(0.62, 0.78, 0.80, 0.22)
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.roughness = 0.2
			material.metallic = 0.08
			material.cull_mode = BaseMaterial3D.CULL_DISABLED
		"stair_oak":
			material.albedo_color = Color(0.80, 0.62, 0.46)
		"stair_runner":
			material.albedo_color = Color(0.42, 0.47, 0.55)
			material.roughness = 1.0
		"brass":
			material.albedo_color = Color(0.78, 0.62, 0.32)
			material.metallic = 0.8
			material.roughness = 0.35
		"door_paint":
			material.albedo_color = Color(0.95, 0.94, 0.91)
			material.roughness = 0.5
		"front_door":
			material.albedo_color = Color(0.20, 0.30, 0.33)
			material.roughness = 0.45
		"curtain":
			material.albedo_color = Color(0.86, 0.80, 0.70)
			material.roughness = 1.0
		"globe":
			material.albedo_color = Color(0.36, 0.56, 0.62)
			material.roughness = 0.5
		"fence_wood":
			material.albedo_color = Color(0.62, 0.45, 0.32)
		"kennel_wood":
			material.albedo_color = Color(0.72, 0.52, 0.36)
		"garage_render":
			material.albedo_color = Color(0.88, 0.85, 0.79)
		"cardboard":
			material.albedo_color = Color(0.70, 0.55, 0.38)
			material.roughness = 1.0
		"kibble":
			material.albedo_color = Color(0.45, 0.28, 0.16)
		"vinyl":
			material.albedo_color = Color(0.04, 0.04, 0.05)
			material.roughness = 0.25
		"fire_glow":
			material.albedo_color = Color(1.0, 0.5, 0.15)
			material.emission_enabled = true
			material.emission = Color(1.0, 0.45, 0.12)
			material.emission_energy_multiplier = 3.0
		"car_paint":
			material.albedo_color = Color(0.13, 0.22, 0.36)
			material.metallic = 0.55
			material.roughness = 0.25
		"car_glass":
			material.albedo_color = Color(0.12, 0.16, 0.18, 0.35)
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.roughness = 0.05
			material.metallic = 0.3
		"tyre":
			material.albedo_color = Color(0.07, 0.07, 0.07)
			material.roughness = 0.9
		"chrome":
			material.albedo_color = Color(0.82, 0.83, 0.85)
			material.metallic = 0.9
			material.roughness = 0.15
		"seat_leather":
			material.albedo_color = Color(0.55, 0.40, 0.30)
			material.roughness = 0.6
		"headlight":
			material.albedo_color = Color(0.95, 0.95, 0.9)
			material.emission_enabled = true
			material.emission = Color(0.9, 0.9, 0.85)
			material.emission_energy_multiplier = 0.4
		"tail_light":
			material.albedo_color = Color(0.7, 0.05, 0.05)
			material.emission_enabled = true
			material.emission = Color(0.6, 0.02, 0.02)
			material.emission_energy_multiplier = 0.5
		"stainless":
			material.albedo_color = Color(0.74, 0.75, 0.76)
			material.metallic = 0.65
			material.roughness = 0.32
		"appliance":
			material.albedo_color = Color(0.90, 0.88, 0.83)
			material.roughness = 0.42
		"fabric":
			material.albedo_color = Color(0.73, 0.56, 0.55)
		"water":
			material.albedo_color = Color(0.45, 0.66, 0.70, 0.72)
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.roughness = 0.18
		"tile":
			material.albedo_color = Color(0.82, 0.78, 0.71)
			material.roughness = 0.55
		"grass":
			material.albedo_color = Color(0.47, 0.55, 0.36)
			material.roughness = 0.95
		"stone":
			material.albedo_color = Color(0.62, 0.57, 0.50)
			material.roughness = 0.9
		"paving":
			material.albedo_color = Color(0.58, 0.55, 0.50)
			material.roughness = 0.92
		"pool_tile":
			material.albedo_color = Color(0.52, 0.72, 0.74)
			material.roughness = 0.4
		"pool_water":
			material.albedo_color = Color(0.36, 0.62, 0.70, 0.62)
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.roughness = 0.08
			material.metallic = 0.15
		"roof":
			material.albedo_color = Color(0.58, 0.34, 0.26)
			material.roughness = 0.88
		"paint_living":
			material.albedo_color = Color(0.94, 0.90, 0.83)
		"paint_kitchen":
			material.albedo_color = Color(0.80, 0.85, 0.75)
		"paint_study":
			material.albedo_color = Color(0.50, 0.60, 0.58)
		"paint_hall":
			material.albedo_color = Color(0.87, 0.82, 0.74)
		"paint_master":
			material.albedo_color = Color(0.89, 0.77, 0.71)
		"paint_girl":
			material.albedo_color = Color(0.96, 0.80, 0.82)
		"paint_boy":
			material.albedo_color = Color(0.66, 0.71, 0.76)
		"pink_fabric":
			material.albedo_color = Color(0.93, 0.66, 0.72)
			material.roughness = 0.95
		"pink_light":
			material.albedo_color = Color(0.98, 0.87, 0.89)
			material.roughness = 0.95
		"white_paint":
			material.albedo_color = Color(0.95, 0.93, 0.90)
			material.roughness = 0.6
		"navy_fabric":
			material.albedo_color = Color(0.17, 0.22, 0.33)
			material.roughness = 0.95
		"charcoal":
			material.albedo_color = Color(0.16, 0.16, 0.17)
			material.roughness = 0.7
		"epoxy_floor":
			material.albedo_color = Color(0.40, 0.41, 0.43)
			material.roughness = 0.28
			material.metallic_specular = 0.6
		"cabinet_anthracite":
			material.albedo_color = Color(0.21, 0.22, 0.23)
			material.roughness = 0.55
		"led_cool":
			material.albedo_color = Color(0.95, 0.97, 1.0)
			material.emission_enabled = true
			material.emission = Color(0.92, 0.95, 1.0)
			material.emission_energy_multiplier = 2.2
		"bike_frame":
			material.albedo_color = Color(0.13, 0.32, 0.36)
			material.roughness = 0.3
			material.metallic = 0.5
		"mirror":
			material.albedo_color = Color(0.80, 0.86, 0.90)
			material.metallic = 0.9
			material.roughness = 0.08
		"plush":
			material.albedo_color = Color(0.72, 0.52, 0.38)
			material.roughness = 1.0
		"parasol":
			material.albedo_color = Color(0.93, 0.89, 0.80)
			material.roughness = 0.9
			material.cull_mode = BaseMaterial3D.CULL_DISABLED
		"hedge":
			material.albedo_color = Color(0.33, 0.44, 0.30)
			material.roughness = 0.95
		"bark":
			material.albedo_color = Color(0.36, 0.25, 0.18)
		"foliage":
			material.albedo_color = Color(0.40, 0.52, 0.34)
			material.roughness = 0.95
		"foliage_light":
			material.albedo_color = Color(0.52, 0.60, 0.38)
			material.roughness = 0.95
		"gallery_wall":
			material.albedo_color = Color(0.90, 0.86, 0.78)
			material.roughness = 0.9
		"paper_lantern":
			material.albedo_color = Color(1.0, 0.93, 0.80)
			material.emission_enabled = true
			material.emission = Color(1.0, 0.78, 0.50)
			material.emission_energy_multiplier = 1.3
		"cork":
			material.albedo_color = Color(0.68, 0.49, 0.31)
			material.roughness = 1.0
		"letter_paper":
			material.albedo_color = Color(0.97, 0.93, 0.84)
			material.roughness = 0.95
		"letter_paper_fold":
			material.albedo_color = Color(0.90, 0.85, 0.75)
			material.roughness = 0.95
		"pin_red":
			material.albedo_color = Color(0.72, 0.18, 0.16)
			material.roughness = 0.4
		"magnet":
			material.albedo_color = Color(0.36, 0.55, 0.52)
			material.roughness = 0.5
		"wax_seal":
			material.albedo_color = Color(0.58, 0.12, 0.14)
			material.roughness = 0.45
		"twine":
			material.albedo_color = Color(0.50, 0.38, 0.25)
			material.roughness = 1.0
		"clothespin":
			material.albedo_color = Color(0.80, 0.66, 0.46)
			material.roughness = 0.9
		"cable":
			material.albedo_color = Color(0.12, 0.10, 0.09)
		"lamp_glow":
			material.albedo_color = Color(1.0, 0.86, 0.66)
			material.emission_enabled = true
			material.emission = Color(1.0, 0.66, 0.34)
			material.emission_energy_multiplier = 1.6
		"porcelain":
			material.albedo_color = Color(0.95, 0.95, 0.93)
			material.roughness = 0.18
		"marble":
			material.albedo_color = Color(0.90, 0.88, 0.85)
			material.roughness = 0.25
		"laptop_silver":
			material.albedo_color = Color(0.72, 0.73, 0.75)
			material.metallic = 0.6
			material.roughness = 0.35
		"screen_on":
			material.albedo_color = Color(0.25, 0.45, 0.65)
			material.emission_enabled = true
			material.emission = Color(0.35, 0.6, 0.9)
			material.emission_energy_multiplier = 0.8
		"tv_screen":
			material.albedo_color = Color(0.03, 0.03, 0.04)
			material.roughness = 0.08
			material.metallic = 0.4
		"rug_dark_pattern":
			material.albedo_color = Color(0.42, 0.42, 0.44)
			material.roughness = 1.0
		"bath_mat":
			material.albedo_color = Color(0.93, 0.93, 0.90)
			material.roughness = 1.0
		"bath_mat_stripe":
			material.albedo_color = Color(0.60, 0.72, 0.76)
			material.roughness = 1.0
		"ceramic_white":
			material.albedo_color = Color(0.92, 0.90, 0.86)
			material.roughness = 0.3
		"flower_pink":
			material.albedo_color = Color(0.92, 0.55, 0.62)
		"wicker":
			material.albedo_color = Color(0.70, 0.56, 0.36)
			material.roughness = 1.0
		"velvet":
			material.albedo_color = Color(0.55, 0.62, 0.55)
			material.roughness = 0.9
		"gold":
			material.albedo_color = Color(0.83, 0.66, 0.32)
			material.metallic = 0.85
			material.roughness = 0.3
		"frame_black":
			material.albedo_color = Color(0.08, 0.08, 0.08)
			material.roughness = 0.5
		"bath_floor":
			material.albedo_color = Color(0.86, 0.85, 0.82)
			material.roughness = 0.35
		"bath_wall":
			material.albedo_color = Color(0.93, 0.93, 0.91)
			material.roughness = 0.3
		"meadow":
			material.albedo_color = Color(0.47, 0.55, 0.36)
			material.roughness = 0.97
		"asphalt":
			material.albedo_color = Color(0.20, 0.20, 0.21)
			material.roughness = 0.95
		"road_line":
			material.albedo_color = Color(0.92, 0.90, 0.82)
		"concrete":
			material.albedo_color = Color(0.70, 0.68, 0.64)
			material.roughness = 0.92
		"metal_dark":
			material.albedo_color = Color(0.16, 0.17, 0.18)
			material.metallic = 0.4
			material.roughness = 0.5
		"n_wall_0":
			material.albedo_color = Color(0.93, 0.91, 0.87)
		"n_wall_1":
			material.albedo_color = Color(0.89, 0.80, 0.66)
		"n_wall_2":
			material.albedo_color = Color(0.84, 0.72, 0.62)
		"n_wall_3":
			material.albedo_color = Color(0.80, 0.82, 0.74)
		"n_wall_4":
			material.albedo_color = Color(0.90, 0.84, 0.78)
		"n_roof_1":
			material.albedo_color = Color(0.32, 0.30, 0.30)
			material.roughness = 0.85
		"n_roof_2":
			material.albedo_color = Color(0.66, 0.40, 0.28)
			material.roughness = 0.85
		"brick":
			material.albedo_color = Color(0.55, 0.32, 0.25)
		"window_dark":
			material.albedo_color = Color(0.20, 0.25, 0.30)
			material.roughness = 0.15
			material.metallic = 0.3
		"window_lit":
			material.albedo_color = Color(0.62, 0.48, 0.32)
			material.roughness = 0.2
			material.emission_enabled = true
			material.emission = Color(1.0, 0.70, 0.40)
			material.emission_energy_multiplier = 0.35
		"garage_door":
			material.albedo_color = Color(0.82, 0.80, 0.76)
			material.roughness = 0.6
		"pond":
			material.albedo_color = Color(0.30, 0.46, 0.50)
			material.roughness = 0.08
			material.metallic = 0.25
		"pine":
			material.albedo_color = Color(0.22, 0.36, 0.24)
			material.roughness = 0.95
		"car_red":
			material.albedo_color = Color(0.62, 0.14, 0.12)
			material.metallic = 0.4
			material.roughness = 0.35
		"car_blue":
			material.albedo_color = Color(0.18, 0.30, 0.52)
			material.metallic = 0.4
			material.roughness = 0.35
		"car_white":
			material.albedo_color = Color(0.90, 0.90, 0.88)
			material.metallic = 0.3
			material.roughness = 0.35
		"car_green":
			material.albedo_color = Color(0.30, 0.42, 0.34)
			material.metallic = 0.4
			material.roughness = 0.35
		"tower_0":
			material.albedo_color = Color(0.78, 0.74, 0.70)
		"tower_1":
			material.albedo_color = Color(0.66, 0.68, 0.70)
		"tower_2":
			material.albedo_color = Color(0.84, 0.76, 0.66)
		"hill":
			material.albedo_color = Color(0.40, 0.47, 0.32)
			material.roughness = 1.0
		"hill_far":
			material.albedo_color = Color(0.52, 0.56, 0.52)
			material.roughness = 1.0
		_:
			push_error("Unknown house material palette key: '%s'." % material_name)
			return material

	if TEXTURED.has(material_name):
		_apply_texture(material, TEXTURED[material_name], material_name.begins_with("paint_") or material_name in ["ceiling", "facade_stone"])
	material.resource_name = material_name
	_materials[material_name] = material
	return material


## paint_only: keep the true paint colour and borrow only the plaster's
## relief (normal map), since the plaster photo itself is warm beige.
static func _apply_texture(material: StandardMaterial3D, entry: Array, paint_only: bool = false) -> void:
	var folder: String = "res://assets/textures/%s/" % entry[0]
	var color_texture: Texture2D = load(folder + "color.jpg") as Texture2D
	if color_texture == null:
		# Missing texture files must never break the house; keep the flat colour.
		push_warning("Texture '%s' is missing; using the flat colour." % entry[0])
		return
	if not paint_only:
		material.albedo_texture = color_texture
	if entry[2] is Color:
		material.albedo_color = entry[2]
	var normal_texture: Texture2D = load(folder + "normal.jpg") as Texture2D
	if normal_texture != null:
		material.normal_enabled = true
		material.normal_texture = normal_texture
		material.normal_scale = float(entry[3])
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	var tile: float = float(entry[1])
	material.uv1_scale = Vector3.ONE / tile
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
