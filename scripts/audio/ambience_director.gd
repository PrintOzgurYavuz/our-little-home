extends Node
class_name AmbienceDirector
## Birdsong in the garden: loud outside, faint indoors (through the windows).
## Fades smoothly as the player walks in or out.

const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
const OUTDOOR_DB: float = -12.0
const INDOOR_DB: float = -34.0
const FADE_DB_PER_SECOND: float = 18.0
const CHECK_SECONDS: float = 0.4

var birds: AudioStreamPlayer
var is_outdoors: bool = true
var _layout: Dictionary = {}
var _player: Node3D
var _check_timer: float = 0.0


func _ready() -> void:
	birds = AudioStreamPlayer.new()
	birds.name = "Birds"
	birds.stream = SoundLibrary.loop(SoundLibrary.BIRDS)
	birds.bus = AudioManager.AMBIENCE_BUS
	birds.volume_db = INDOOR_DB
	add_child(birds)
	birds.play()


func _process(delta: float) -> void:
	_check_timer -= delta
	if _check_timer <= 0.0:
		_check_timer = CHECK_SECONDS
		is_outdoors = _player_outdoors()
	var target: float = OUTDOOR_DB if is_outdoors else INDOOR_DB
	birds.volume_db = move_toward(birds.volume_db, target, FADE_DB_PER_SECOND * delta)


func _player_outdoors() -> bool:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _layout.is_empty():
		var villa: Node = get_tree().get_first_node_in_group("villa_ground_floor")
		if villa != null and villa.get("layout_data") is Dictionary:
			_layout = villa.get("layout_data")
	if _player == null or _layout.is_empty():
		return true
	return VILLA_DECOR.room_at(_layout, _player.global_position) == ""
