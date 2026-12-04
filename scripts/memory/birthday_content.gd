extends RefCounted
class_name BirthdayContent

const DEFAULT_PATH: String = "res://content/birthday/experience.json"
const FALLBACK_TITLE: String = "A Birthday Just for You"
const FALLBACK_MESSAGE: String = "You are loved, today and every day."

var title: String = FALLBACK_TITLE
var main_message: String = FALLBACK_MESSAGE
var subtitle: String = ""
var image_path: String = ""
var memory_id: String = ""
var dedication: String = ""


static func load_from_file(path: String = DEFAULT_PATH) -> BirthdayContent:
	var content: BirthdayContent = BirthdayContent.new()
	if not FileAccess.file_exists(path):
		push_warning("Birthday content file is missing; using the gentle default message.")
		return content
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("Could not open birthday content (error %d); using defaults." % FileAccess.get_open_error())
		return content
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		push_warning("Birthday content is not a JSON object; using defaults.")
		return content
	return from_dictionary(parsed as Dictionary)


static func from_dictionary(data: Dictionary) -> BirthdayContent:
	var content: BirthdayContent = BirthdayContent.new()
	content.title = _read_text(data, "title", FALLBACK_TITLE, true)
	content.main_message = _read_text(data, "main_message", FALLBACK_MESSAGE, true)
	content.subtitle = _read_text(data, "subtitle", "", false)
	content.image_path = _read_text(data, "image_path", "", false)
	content.memory_id = _read_text(data, "memory_id", "", false)
	content.dedication = _read_text(data, "dedication", "", false)
	return content


static func _read_text(data: Dictionary, key: String, fallback: String, required: bool) -> String:
	var value: Variant = data.get(key, fallback)
	if not value is String:
		return fallback
	var text: String = (value as String).strip_edges()
	if required and text == "":
		return fallback
	return text
