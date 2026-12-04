extends RefCounted
class_name LetterRecord

var id: String
var title: String
var body: String
var created_at: String
var updated_at: String
var category_id: String
var sender_label: String
var recipient_label: String
var opening_condition: Dictionary
var opened: bool
var opened_at: String
var author_id: String
var owner_id: String
## Where the letter is pinned in the house ("" = kept in the desk drawer).
var pin_spot: String
## Slot index on that pin board, or -1 when not pinned.
var pin_slot: int
## Free sentence from the writer, e.g. "Open when you feel sad". Not a lock.
var open_when_text: String
## Free place on a wall or corkboard, like a photo's placement
## ({surface_id, position, rotation, scale}); empty when not hung up freely.
var placement: Dictionary


func _init(data: Dictionary = {}) -> void:
	id = str(data.get("id", ""))
	title = str(data.get("title", ""))
	body = str(data.get("body", ""))
	created_at = str(data.get("created_at", ""))
	updated_at = str(data.get("updated_at", ""))
	category_id = str(data.get("category_id", ""))
	sender_label = str(data.get("sender_label", ""))
	recipient_label = str(data.get("recipient_label", ""))
	var condition: Variant = data.get("opening_condition", {})
	opening_condition = (condition as Dictionary).duplicate(true) if condition is Dictionary else {}
	opened = data.get("opened", false) is bool and data.get("opened", false)
	opened_at = str(data.get("opened_at", ""))
	author_id = str(data.get("author_id", ""))
	owner_id = str(data.get("owner_id", ""))
	pin_spot = str(data.get("pin_spot", ""))
	open_when_text = str(data.get("open_when_text", ""))
	var placement_value: Variant = data.get("placement", {})
	placement = (placement_value as Dictionary).duplicate(true) if placement_value is Dictionary else {}
	var slot_value: Variant = data.get("pin_slot", -1)
	pin_slot = int(slot_value) if (slot_value is int or slot_value is float) else -1


func to_dictionary() -> Dictionary:
	return {
		"id": id,
		"title": title,
		"body": body,
		"created_at": created_at,
		"updated_at": updated_at,
		"category_id": category_id,
		"sender_label": sender_label,
		"recipient_label": recipient_label,
		"opening_condition": opening_condition.duplicate(true),
		"opened": opened,
		"opened_at": opened_at,
		"author_id": author_id,
		"owner_id": owner_id,
		"pin_spot": pin_spot,
		"pin_slot": pin_slot,
		"open_when_text": open_when_text,
		"placement": placement.duplicate(true),
	}
