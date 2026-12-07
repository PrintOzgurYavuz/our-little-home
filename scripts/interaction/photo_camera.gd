extends Interactable
class_name PhotoCamera


## Size the camera models are fitted into (the old placeholder's box).
const FOOTPRINT: Vector3 = Vector3(0.36, 0.28, 0.26)
## The model's bottom, under the body's centre.
const BOTTOM: Vector3 = Vector3(0.0, -0.09, 0.0)
const MODEL_DIR: String = "res://assets/models/special/%s.glb"
const SCENE_MODEL: String = "camera_retro_01"

## The camera model this one shows (each room has its own, see house.tscn).
@export var model_id: String = SCENE_MODEL


func _ready() -> void:
	display_name = "Camera"
	interaction_prompt = "Choose a photo"
	_use_model()
	_become_furniture_place()
	FurniturePlaces.add_rider(self, BOTTOM.y)


## Swaps the scene's retro camera for this camera's own model, keeping its
## transform (every camera model shares the lens -Z, centred-body convention).
func _use_model() -> void:
	if model_id == SCENE_MODEL or model_id == "":
		return
	var old: Node3D = get_node_or_null("CameraModel") as Node3D
	var scene: PackedScene = load(MODEL_DIR % model_id) as PackedScene
	if old == null or scene == null:
		push_error("Photo camera model %s could not be loaded." % model_id)
		return
	var model: Node3D = scene.instantiate() as Node3D
	model.transform = old.transform
	var index: int = old.get_index()
	remove_child(old)
	old.free()
	model.name = "CameraModel"
	add_child(model)
	move_child(model, index)


## In the house, the camera's look is a furniture place ("photo_camera_<room>")
## so the Home Studio can swap it for another camera model; the body and its
## collision (what is clicked to choose a photo) stay.
func _become_furniture_place() -> void:
	var model: Node = get_node_or_null("CameraModel")
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces if is_inside_tree() else null
	if model == null or places == null or places.layout_data.is_empty():
		return
	var room: String = places.room_for(global_position)
	if room == "":
		return
	var place_id: String = "photo_camera_%s" % room
	if places.has_place(place_id):
		return
	# The lens points -Z, so the back is +Z.
	var place: Node3D = FurniturePlaces.wrap_place(self, model.get_index(), place_id, "photo_camera", "Photo camera", room, BOTTOM, FOOTPRINT, Vector3(0.0, 0.0, 1.0))
	# The original is itself a library model, so it is not offered twice.
	place.set_meta("original_asset", model_id)
	places.collect_places.call_deferred()


func interact(interactor: Node) -> void:
	if not can_interact:
		return
	var player: PlayerController = _find_player(interactor)
	if player == null:
		push_error("The photo camera could not find its player controller.")
		return
	if player.photo_carry_controller.is_carrying():
		_show_message(interactor, "Hands full", "Place or put away the photo you are carrying first.")
		return
	var result: Dictionary = UIManager.open_camera_import(
		player.photo_carry_controller,
		interactor as InteractionController
	)
	if not bool(result.get("ok", false)):
		_show_message(interactor, "Photo camera", str(result.get("error", "Could not open the photo picker.")))


func _find_player(interactor: Node) -> PlayerController:
	var player: Node = interactor.get_parent().get_parent() if interactor.get_parent() != null else null
	return player as PlayerController if player is PlayerController else null


func _show_message(interactor: Node, title: String, message: String) -> void:
	if interactor is InteractionController:
		(interactor as InteractionController).show_info_panel(title, message)
