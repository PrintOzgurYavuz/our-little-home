extends RefCounted
class_name SoundLibrary
## Recorded sound effects bundled in assets/audio (all CC0, see
## assets/CREDITS.md). The procedural sounds in ProceduralAudio stay for
## paper, chimes and the music box (footsteps are recorded now too).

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
## Recorded steps (Fantozzi, CC0), left and right foot: soft soles on sand
## and grass outdoors, on stone indoors (tiles, wood, paving).
const FOOTSTEPS: Dictionary = {
	"grass": {"L": ["res://assets/audio/footsteps/sandl1.ogg", "res://assets/audio/footsteps/sandl2.ogg", "res://assets/audio/footsteps/sandl3.ogg"],
		"R": ["res://assets/audio/footsteps/sandr1.ogg", "res://assets/audio/footsteps/sandr2.ogg", "res://assets/audio/footsteps/sandr3.ogg"]},
	"floor": {"L": ["res://assets/audio/footsteps/stonel1.ogg", "res://assets/audio/footsteps/stonel2.ogg", "res://assets/audio/footsteps/stonel3.ogg"],
		"R": ["res://assets/audio/footsteps/stoner1.ogg", "res://assets/audio/footsteps/stoner2.ogg", "res://assets/audio/footsteps/stoner3.ogg"]},
}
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


## One recorded step for a surface ("grass" or "floor") and foot ("L"/"R").
static func footstep(surface: String, foot: String = "L") -> AudioStream:
	var sets: Dictionary = FOOTSTEPS.get(surface, FOOTSTEPS["floor"])
	var files: Array = sets.get(foot, sets["L"])
	var paths: Array[String] = []
	for path: Variant in files:
		paths.append(str(path))
	return _pick(paths)


static func footstep_volume(surface: String) -> float:
	# The files peak at full scale; a step should sit well under the music.
	return -15.0 if surface == "grass" else -17.0
