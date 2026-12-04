extends RefCounted
class_name MemoryRecord

var id: String
var title: String
var description: String
var image_ref: String
var created_at: String
var updated_at: String
var category: String
var display_order: int
var frame_id: String
var placement: Dictionary


func _init(data: Dictionary = {}) -> void:
	id = str(data.get("id", ""))
	title = str(data.get("title", ""))
	description = str(data.get("description", ""))
	image_ref = str(data.get("image_ref", ""))
	created_at = str(data.get("created_at", ""))
	updated_at = str(data.get("updated_at", ""))
	category = str(data.get("category", ""))
	display_order = int(data.get("display_order", 0))
	frame_id = str(data.get("frame_id", ""))
	var placement_data: Variant = data.get("placement", {})
	placement = (
		placement_data.duplicate(true)
		if placement_data is Dictionary
		else {"_invalid_placement_data": true}
	)


func to_dictionary() -> Dictionary:
	return {
		"id": id,
		"title": title,
		"description": description,
		"image_ref": image_ref,
		"created_at": created_at,
		"updated_at": updated_at,
		"category": category,
		"display_order": display_order,
		"frame_id": frame_id,
		"placement": placement.duplicate(true),
	}
