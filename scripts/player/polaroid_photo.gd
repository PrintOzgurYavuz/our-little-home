extends Node3D
class_name PolaroidPhoto

const CARD_THICKNESS: float = 0.01
const MAX_IMAGE_SIZE: Vector2 = Vector2(0.24, 0.23)
const SIDE_MARGIN: float = 0.02
const TOP_MARGIN: float = 0.02
const BOTTOM_MARGIN: float = 0.045
const MIN_CARD_SIZE: Vector2 = Vector2(0.14, 0.17)
const PLACEHOLDER_COLOR: Color = Color(0.78, 0.75, 0.66, 1.0)

@onready var photograph: MeshInstance3D = $Photograph
@onready var card_back: MeshInstance3D = $CardBack

var _image_material: StandardMaterial3D
var _card_material: StandardMaterial3D
var _preview_image_material: StandardMaterial3D
var _preview_card_material: StandardMaterial3D
var _preview_mode: bool = false
var _card_size: Vector2 = Vector2(0.34, 0.34)


func _ready() -> void:
	card_back.mesh = (card_back.mesh as BoxMesh).duplicate()
	photograph.mesh = (photograph.mesh as QuadMesh).duplicate()
	_image_material = StandardMaterial3D.new()
	_image_material.albedo_color = PLACEHOLDER_COLOR
	_image_material.roughness = 0.9
	photograph.material_override = _image_material
	_card_material = card_back.get_active_material(0) as StandardMaterial3D


func show_memory(_caption: String, texture: Texture2D) -> void:
	if not is_node_ready():
		return
	var image_size: Vector2 = Vector2(0.26, 0.22)
	_image_material.albedo_texture = null
	_image_material.albedo_color = PLACEHOLDER_COLOR
	if texture != null and texture.get_width() > 0 and texture.get_height() > 0:
		image_size = calculate_image_size(Vector2i(texture.get_width(), texture.get_height()))
		_image_material.albedo_texture = texture
		_image_material.albedo_color = Color.WHITE
	var photo_quad: QuadMesh = photograph.mesh as QuadMesh
	photo_quad.size = image_size
	_card_size = calculate_card_size_from_image_size(image_size)
	var card_mesh: BoxMesh = card_back.mesh as BoxMesh
	card_mesh.size = Vector3(_card_size.x, _card_size.y, CARD_THICKNESS)
	photograph.position = Vector3(
		0.0,
		(BOTTOM_MARGIN - TOP_MARGIN) / 2.0,
		CARD_THICKNESS / 2.0 + 0.006
	)
	show()


static func calculate_image_size(source_size: Vector2i) -> Vector2:
	if source_size.x <= 0 or source_size.y <= 0:
		return Vector2(0.26, 0.22)
	var aspect_ratio: float = float(source_size.x) / float(source_size.y)
	if aspect_ratio >= 1.0:
		return Vector2(MAX_IMAGE_SIZE.x, MAX_IMAGE_SIZE.x / aspect_ratio)
	return Vector2(MAX_IMAGE_SIZE.y * aspect_ratio, MAX_IMAGE_SIZE.y)


static func calculate_card_size(source_size: Vector2i) -> Vector2:
	return calculate_card_size_from_image_size(calculate_image_size(source_size))


static func calculate_card_size_from_image_size(image_size: Vector2) -> Vector2:
	return Vector2(
		maxf(MIN_CARD_SIZE.x, image_size.x + SIDE_MARGIN * 2.0),
		maxf(MIN_CARD_SIZE.y, image_size.y + TOP_MARGIN + BOTTOM_MARGIN)
	)


func get_card_size() -> Vector2:
	return _card_size


func clear_memory() -> void:
	if not is_node_ready():
		return
	_image_material.albedo_texture = null
	_image_material.albedo_color = PLACEHOLDER_COLOR
	hide()


func has_loaded_texture() -> bool:
	return is_node_ready() and _image_material.albedo_texture != null


func is_placeholder_visible() -> bool:
	return visible and not has_loaded_texture()


func set_preview_mode(enabled: bool, is_valid: bool) -> void:
	if not is_node_ready():
		return
	if not enabled:
		photograph.material_override = _image_material
		card_back.material_override = _card_material
		_preview_mode = false
		return
	if not _preview_mode:
		_preview_image_material = _image_material.duplicate() as StandardMaterial3D
		_preview_image_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_preview_image_material.albedo_color = Color(1.0, 1.0, 1.0, 0.62)
		_preview_card_material = _card_material.duplicate() as StandardMaterial3D
		_preview_card_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		photograph.material_override = _preview_image_material
		card_back.material_override = _preview_card_material
		_preview_mode = true
	_preview_card_material.albedo_color = (
		Color(0.55, 0.9, 0.63, 0.58)
		if is_valid
		else Color(1.0, 0.42, 0.32, 0.58)
	)
