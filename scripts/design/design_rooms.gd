extends RefCounted
class_name DesignRooms
## The rooms the Home Studio offers, found from the house itself: the
## decoratable rooms of content/architecture/villa_layout.json (VillaDecor),
## the balcony and the garden. Each room knows its outline, which furniture
## places stand in it (FurniturePlaces) and whether its walls and floor take
## Decorate finishes. Nothing is hard-coded here except the order and the two
## outdoor areas, which come from FurniturePlaces too.

const VILLA_DECOR = preload("res://scripts/house/villa_decor.gd")
const OUTDOOR_MARGIN: float = 2.5


## [{id, name, floor, rect (Rect2 in world X/Z), floor_y, height, outdoor,
##   finishes (bool), places (Array[String]), zones (outdoor rooms with areas:
##   FurniturePlaces.zones_in_room plus view_yaw)}] in house order. Rooms with
## nothing to change are left out.
static func collect(places: FurniturePlaces) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if places == null:
		return result
	var layout: Dictionary = places.layout_data
	var floor_height: float = float(layout.get("floor_height", 3.0))
	var layout_rooms: Dictionary = {}
	var rooms_by_floor: Variant = layout.get("rooms", {})
	if rooms_by_floor is Dictionary:
		for floor_key: Variant in rooms_by_floor:
			for room_variant: Variant in rooms_by_floor[floor_key]:
				if room_variant is Dictionary:
					var room: Dictionary = room_variant
					room["floor"] = int(str(floor_key))
					layout_rooms[str(room.get("id", ""))] = room
	# The house outline, so outdoor views look from outside towards the house.
	var house: Rect2 = Rect2()
	var house_found: bool = false
	for room_id: Variant in layout_rooms:
		var room: Dictionary = layout_rooms[room_id]
		if int(room["floor"]) != 0:
			continue
		var outline: Rect2 = Rect2(float(room["x0"]), float(room["y0"]), float(room["x1"]) - float(room["x0"]), float(room["y1"]) - float(room["y0"]))
		house = outline if not house_found else house.merge(outline)
		house_found = true
	var order: Array = VILLA_DECOR.ROOMS + FurniturePlaces.EXTRA_ROOMS
	for entry: Array in order:
		var room_id: String = str(entry[0])
		var room_places: Array[String] = places.places_in_room(room_id)
		var decoratable: bool = room_id in VILLA_DECOR.room_ids()
		if room_places.is_empty() and not decoratable:
			continue
		var info: Dictionary = {
			"id": room_id,
			"name": str(entry[1]),
			"floor": 0,
			"floor_y": 0.0,
			"height": float(layout.get("wall_height", floor_height)),
			"outdoor": not decoratable,
			"finishes": decoratable,
			"places": room_places,
		}
		if layout_rooms.has(room_id):
			var room: Dictionary = layout_rooms[room_id]
			info["floor"] = int(room["floor"])
			info["rect"] = Rect2(float(room["x0"]), float(room["y0"]), float(room["x1"]) - float(room["x0"]), float(room["y1"]) - float(room["y0"]))
		else:
			info["rect"] = _places_rect(places, room_places)
			if info["rect"] == Rect2():
				continue
		if room_id == "balcony":
			info["floor"] = 1
		info["floor_y"] = float(info["floor"]) * floor_height
		if bool(info["outdoor"]) and room_id != "balcony":
			info["floor_y"] = _lowest_place(places, room_places)
		# Outdoors the camera stands on the far side from the house.
		if bool(info["outdoor"]) and house_found:
			var away: Vector2 = (info["rect"] as Rect2).get_center() - house.get_center()
			if away.length() > 0.5:
				info["view_yaw"] = atan2(away.x, away.y)
		# A big outdoor room offers its areas first (the pool, the pergola).
		var zones: Array[Dictionary] = []
		if bool(info["outdoor"]):
			zones = places.zones_in_room(room_id)
		if zones.size() >= 2:
			for zone: Dictionary in zones:
				zone["view_yaw"] = info.get("view_yaw", deg_to_rad(35.0))
				var view_from: Vector3 = zone.get("view_from", Vector3.ZERO)
				if Vector2(view_from.x, view_from.z).length() > 0.01:
					zone["view_yaw"] = atan2(view_from.x, view_from.z)
				elif house_found:
					var zone_away: Vector2 = (zone["rect"] as Rect2).get_center() - house.get_center()
					if zone_away.length() > 0.5:
						zone["view_yaw"] = atan2(zone_away.x, zone_away.y)
			info["zones"] = zones
		result.append(info)
	return result


static func _places_rect(places: FurniturePlaces, room_places: Array[String]) -> Rect2:
	var rect: Rect2 = Rect2()
	var first: bool = true
	for place_id: String in room_places:
		var node: Node3D = places.place_node(place_id)
		if node == null:
			continue
		var point: Rect2 = Rect2(node.global_position.x, node.global_position.z, 0.0, 0.0)
		rect = point if first else rect.merge(point)
		first = false
	return Rect2() if first else rect.grow(OUTDOOR_MARGIN)


static func _lowest_place(places: FurniturePlaces, room_places: Array[String]) -> float:
	var lowest: float = INF
	for place_id: String in room_places:
		var node: Node3D = places.place_node(place_id)
		if node != null:
			lowest = minf(lowest, node.global_position.y)
	return 0.0 if lowest == INF else lowest


## A short line for a room card: what can be changed there.
static func summary(room: Dictionary) -> String:
	var parts: Array[String] = []
	var count: int = (room.get("places", []) as Array).size()
	if count > 0:
		parts.append("%d piece%s" % [count, "" if count == 1 else "s"])
	if bool(room.get("finishes", false)):
		parts.append("walls and floor")
	return " · ".join(parts)
