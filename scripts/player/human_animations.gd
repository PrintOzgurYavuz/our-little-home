extends RefCounted
class_name HumanAnimations
## The people's animations, made once per body frame in Blender
## (build_characters.py -> assets/characters/animations/human_<frame>.glb)
## and shared by every character on that frame: the twelve ready-made ones,
## the creator's own characters and the neighbours. The character models
## themselves carry only the body and the skeleton.
##
## attach() gives a character model an AnimationPlayer with the shared
## library. The skeleton paths match because every model on a frame has the
## same rig (WomanRig / ManRig).

const FRAMES: PackedStringArray = ["woman", "man"]
## Animations played once (the rest loop).
const ONE_SHOT: PackedStringArray = ["Jump", "HoldJump"]

static var _libraries: Dictionary = {}


static func path(frame: String) -> String:
	return "res://assets/characters/animations/human_%s.glb" % (frame if FRAMES.has(frame) else FRAMES[0])


## The shared library for a frame (loaded on first use, then cached).
static func library(frame: String) -> AnimationLibrary:
	if not FRAMES.has(frame):
		frame = FRAMES[0]
	if _libraries.has(frame):
		return _libraries[frame]
	var scene: PackedScene = load(path(frame)) as PackedScene
	if scene == null:
		push_error("Animation set '%s' is missing." % path(frame))
		return null
	var instance: Node = scene.instantiate()
	var players: Array[Node] = instance.find_children("*", "AnimationPlayer", true, false)
	var result: AnimationLibrary = null
	if not players.is_empty():
		result = (players.front() as AnimationPlayer).get_animation_library("")
		for animation_name: StringName in result.get_animation_list():
			result.get_animation(animation_name).loop_mode = (
				Animation.LOOP_NONE if ONE_SHOT.has(String(animation_name)) else Animation.LOOP_LINEAR
			)
	instance.free()
	_libraries[frame] = result
	return result


## Gives a character model (an instance of a character glb) the frame's
## animations. Returns its AnimationPlayer, or null when the set is missing.
static func attach(model: Node, frame: String) -> AnimationPlayer:
	var shared: AnimationLibrary = library(frame)
	if shared == null:
		return null
	var players: Array[Node] = model.find_children("*", "AnimationPlayer", true, false)
	var player: AnimationPlayer
	if players.is_empty():
		player = AnimationPlayer.new()
		player.name = "AnimationPlayer"
		model.add_child(player)
	else:
		player = players.front() as AnimationPlayer
	if player.has_animation_library(""):
		player.remove_animation_library("")
	player.add_animation_library("", shared)
	return player
