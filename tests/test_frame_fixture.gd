extends RefCounted

## The villa no longer ships the three old prepared frames on the living-room
## wall. The frame mechanic still exists (and older saves may use frame IDs),
## so tests that exercise it add the same three frames back at runtime.

const PHOTO_FRAME_SCENE: PackedScene = preload("res://scenes/interaction/photo_frame.tscn")
const FRAMES: Array[Array] = [
	["living_frame_01", Vector3(-3.36, 1.65, -0.9)],
	["living_frame_02", Vector3(-3.36, 1.65, 0.3)],
	["living_frame_03", Vector3(-3.36, 1.65, 1.5)],
]


static func add_living_room_frames(game: Node) -> void:
	var living_room: Node3D = game.get_node("House/LivingRoom")
	for entry: Array in FRAMES:
		if living_room.has_node(str(entry[0])):
			continue
		var frame: PhotoFrame = PHOTO_FRAME_SCENE.instantiate() as PhotoFrame
		frame.name = str(entry[0])
		frame.frame_id = str(entry[0])
		frame.position = entry[1]
		frame.rotation = Vector3(0.0, PI / 2.0, 0.0)
		living_room.add_child(frame)
