extends Node
## Recorded sounds: every bundled file loads, doors and buttons use them,
## the pool has its water sound and birds fade indoors.

var _failures: int = 0


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)


func _run() -> void:
	for path: String in SoundLibrary.DOOR_OPEN + SoundLibrary.DOOR_CLOSE + SoundLibrary.UI_CLICKS + [SoundLibrary.CAR_OPEN, SoundLibrary.CAR_CLOSE, SoundLibrary.UI_SELECT, SoundLibrary.BIRDS, SoundLibrary.POOL_WATER]:
		var stream: AudioStream = load(path) as AudioStream
		_check(stream != null and stream.get_length() > 0.0, "Sound %s should load." % path)
	_check(SoundLibrary.door(true) != null and SoundLibrary.door(false) != null, "Doors need open and close sounds.")
	var birds: AudioStream = SoundLibrary.loop(SoundLibrary.BIRDS)
	_check(birds is AudioStreamOggVorbis and (birds as AudioStreamOggVorbis).loop, "Birdsong should loop.")
	var game: Node = (load("res://scenes/main/game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(game)
	for i: int in 3:
		await get_tree().physics_frame
	# Footsteps: recorded files, played when the walk animation's feet land.
	for surface: String in SoundLibrary.FOOTSTEPS:
		for foot: String in ["L", "R"]:
			_check(SoundLibrary.footstep(surface, foot) is AudioStreamOggVorbis, "A %s step (%s) should load." % [surface, foot])
	var walker: Avatar = Avatar.new("male")
	game.add_child(walker)
	await get_tree().process_frame
	var steps: Array[String] = []
	walker.footstep.connect(func(foot: String) -> void: steps.append(foot))
	var walked: float = 0.0
	while walked < 2.0:
		walker.set_motion(1.4, true, Vector3.FORWARD)
		await get_tree().process_frame
		walked += get_process_delta_time()
	# The walk cycle is 1 s at 1.4 m/s: two steps a second, L and R in turn.
	_check(steps.size() >= 3 and steps.size() <= 5, "Walking two seconds should make about four steps, got %d." % steps.size())
	var alternating: bool = true
	for index: int in range(1, steps.size()):
		alternating = alternating and steps[index] != steps[index - 1]
	_check(alternating, "Steps should go left, right, left: %s." % str(steps))
	steps.clear()
	walker.set_motion(0.0, true)
	for i: int in 30:
		await get_tree().process_frame
	steps.clear()
	for i: int in 30:
		await get_tree().process_frame
	_check(steps.is_empty(), "Standing still makes no steps.")
	walker.queue_free()
	var water: AudioStreamPlayer3D = game.find_child("PoolWaterSound", true, false) as AudioStreamPlayer3D
	_check(water != null and water.stream != null and water.autoplay, "The pool should have its water sound.")
	var ambience: AmbienceDirector = game.get_node_or_null("AmbienceDirector") as AmbienceDirector
	_check(ambience != null, "The game should run the ambience director.")
	var player: Node3D = game.get_node("Player") as Node3D
	if ambience != null:
		player.global_position = Vector3(3.9, 0.1, 3.75)
		ambience._check_timer = 0.0
		await get_tree().process_frame
		await get_tree().process_frame
		_check(not ambience.is_outdoors, "The living room is indoors.")
		player.global_position = Vector3(23.6, 0.1, -11.8)
		ambience._check_timer = 0.0
		await get_tree().process_frame
		await get_tree().process_frame
		_check(ambience.is_outdoors, "The pergola is outdoors.")
	var button: Button = Button.new()
	game.add_child(button)
	_check(button.pressed.is_connected(AudioManager._play_button_click), "Buttons should click when pressed.")
	game.queue_free()
	await get_tree().process_frame
	if _failures == 0:
		print("Sound tests passed.")
	else:
		print("Sound tests failed with %d error(s)." % _failures)
	get_tree().quit(1 if _failures > 0 else 0)
