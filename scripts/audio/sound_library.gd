extends RefCounted
class_name SoundLibrary
## Recorded sound effects bundled in assets/audio (all CC0, see
## assets/CREDITS.md). The procedural sounds in ProceduralAudio stay for
## footsteps, paper, chimes and the music box.

const DOOR_OPEN: Array[String] = [
	"res://assets/audio/doors/doorOpen_1.ogg",
	"res://assets/audio/doors/doorOpen_2.ogg",
]
const DOOR_CLOSE: Array[String] = [
	"res://assets/audio/doors/doorClose_1.ogg",
	"res://assets/audio/doors/doorClose_2.ogg",
	"res://assets/audio/doors/doorClose_3.ogg",
	"res://assets/audio/doors/doorClose_4.ogg",
]
const CAR_OPEN: String = "res://assets/audio/doors/car_open.ogg"
const CAR_CLOSE: String = "res://assets/audio/doors/car_close.ogg"
const UI_CLICKS: Array[String] = [
	"res://assets/audio/ui/click_002.ogg",
	"res://assets/audio/ui/click_003.ogg",
]
const UI_SELECT: String = "res://assets/audio/ui/select_002.ogg"
const BIRDS: String = "res://assets/audio/ambience/birds.ogg"
const POOL_WATER: String = "res://assets/audio/ambience/pool_water.ogg"
const CRICKETS: String = "res://assets/audio/ambience/crickets.mp3"
const DOG_BARKS: Array[String] = [
	"res://assets/audio/animals/barking_01.ogg",
	"res://assets/audio/animals/barking_02.ogg",
]


static func door(opening: bool) -> AudioStream:
	return _pick(DOOR_OPEN if opening else DOOR_CLOSE)


static func car_door(opening: bool) -> AudioStream:
	return _load(CAR_OPEN if opening else CAR_CLOSE)


static func dog_bark() -> AudioStream:
	return _pick(DOG_BARKS)


static func ui_click() -> AudioStream:
	return _pick(UI_CLICKS)


static func ui_select() -> AudioStream:
	return _load(UI_SELECT)


## A looping copy of an ambience recording.
static func loop(path: String) -> AudioStream:
	var stream: AudioStream = _load(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	return stream


static func _pick(paths: Array[String]) -> AudioStream:
	if paths.is_empty():
		return null
	return _load(paths[randi() % paths.size()])


static func _load(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		push_warning("Sound is missing: %s" % path)
		return null
	return load(path) as AudioStream
