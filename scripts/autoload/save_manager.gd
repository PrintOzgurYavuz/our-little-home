extends Node

signal memories_changed
signal letters_changed
signal room_finishes_changed
## A placed object's saved materials changed; "" means all objects (home switch).
signal object_materials_changed(object_id: String)
## A furniture place's chosen model changed; "" means all places (home switch).
signal avatar_changed(kind: String)
signal furniture_choices_changed(place_id: String)

const DATA_DIRECTORY: String = "user://memories"
const MEDIA_DIRECTORY: String = "user://memories/media"
const DATA_FILE: String = "user://memories/memories.json"
const LETTER_DIRECTORY: String = "user://letters"
const LETTER_DATA_FILE: String = "user://letters/letters.json"
const LETTER_CATEGORIES_FILE: String = "res://content/letters/categories.json"
## Places in the house where letters can be pinned, with how many letters fit.
const LETTER_PIN_SPOTS: Dictionary = {"": 0, "fridge": 6, "corkboard": 6, "hallway": 6, "bedroom": 6}
const SETTINGS_FILE: String = "user://settings.json"
## Wall and floor finishes chosen per room (Decorate). Shared homes keep their
## own copy in their home folder. A missing file means every room keeps its
## original look.
const DECOR_FILE: String = "user://decor.json"
const FINISH_LIBRARY = preload("res://scripts/house/finish_library.gd")
## Materials chosen per placed object (CustomizableObject), stored apart from
## memories and letters. Shared homes keep their own copy in their home folder.
const OBJECT_MATERIALS_FILE: String = "user://object_materials.json"
const MATERIAL_LIBRARY = preload("res://scripts/customization/material_library.gd")
const MAX_OBJECT_MATERIAL_SLOTS: int = 32
## Library model chosen per furniture place (Furnish). A missing file means
## every place keeps its original piece. Shared homes keep their own copy.
const FURNITURE_CHOICES_FILE: String = "user://furniture_choices.json"
const ASSET_CATALOG = preload("res://scripts/customization/asset_catalog.gd")
const MAX_FURNITURE_PLACES: int = 256
## Shared homes keep their own memories, media and letters here, one folder
## per home id. The device home keeps using the folders above.
const HOMES_DIRECTORY: String = "user://homes"
## The dog's name per home. Kept on this computer only for now (the shared
## home sync has no store for it yet).
const PETS_FILE: String = "user://pets.json"
const MAX_PET_NAME_LENGTH: int = 24
const SUPPORTED_IMAGE_EXTENSIONS: PackedStringArray = ["png", "jpg", "jpeg", "webp", "bmp"]
const MAX_CACHED_MEMORY_IMAGES: int = 8
const MAX_OPEN_WHEN_LENGTH: int = 120
const DEFAULT_SETTINGS: Dictionary = {
	"mouse_sensitivity": 0.002,
	"master_volume": 1.0,
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"audio_muted": false,
	## The player's character: one of Avatar.KINDS.
	"avatar": "female",
	## The player's own character from the character creator (CharacterLook);
	## empty until one is made. Used when "avatar" is "custom".
	"custom_look": {},
	## Outfits saved in the wardrobe: [{"name": String, "frame": String,
	## "clothes": Dictionary (CharacterLook clothing keys)}].
	"outfits": [],
}
const MAX_OUTFITS: int = 24
const MAX_OUTFIT_NAME_LENGTH: int = 32
const AVATAR_KINDS: PackedStringArray = Avatar.KINDS

var _memories: Dictionary = {}
var _letters: Dictionary = {}
var _letter_categories: Array[Dictionary] = []
var _image_texture_cache: Dictionary = {}
var _image_cache_order: Array[String] = []
var _settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)
var _memory_store_writable: bool = true
var _letter_store_writable: bool = true
var _settings_store_writable: bool = true
var _conflicted_frame_ids: Dictionary = {}
## "" = the home saved on this computer; otherwise a shared home's id.
var active_home_id: String = ""
## Signed-in account id while a shared home is open; new letters get it as author.
var current_user_id: String = ""
## Set by the game to DesignLock.write_guard: returns "" when a furniture,
## finish or material choice may be written now, else why not. Changes that
## come from the partner through sync (apply_remote_choices) do not ask.
var design_write_guard: Callable
var _memory_file: String = DATA_FILE
var _media_directory: String = MEDIA_DIRECTORY
var _letter_file: String = LETTER_DATA_FILE
var _decor_file: String = DECOR_FILE
var _room_finishes: Dictionary = {}
var _decor_store_writable: bool = true
var _object_materials_file: String = OBJECT_MATERIALS_FILE
## object_id -> {"asset_id": String, "slots": {slot_id: material_id}, "updated_at": String}
var _object_materials: Dictionary = {}
var _object_materials_writable: bool = true
var _furniture_file: String = FURNITURE_CHOICES_FILE
## place_id -> {"asset_id": String, "updated_at": String}
var _furniture_choices: Dictionary = {}
var _furniture_writable: bool = true
## The home's pets (for now the dog's name), one small file per home.
var _pets_file: String = PETS_FILE
var _pets: Dictionary = {}


func _ready() -> void:
	_load_user_settings()
	_load_letter_categories()
	_open_home_stores()


# --- Homes ------------------------------------------------------------------

## Switches every memory/letter API to another home's files and reloads them.
## home_id "" is the device home. Nothing is copied or deleted.
func set_active_home(home_id: String) -> String:
	if home_id != "" and not is_valid_home_id(home_id):
		return "That home id is not valid."
	if home_id == active_home_id:
		return ""
	active_home_id = home_id
	_image_texture_cache.clear()
	_image_cache_order.clear()
	_open_home_stores()
	memories_changed.emit()
	letters_changed.emit()
	room_finishes_changed.emit()
	object_materials_changed.emit("")
	furniture_choices_changed.emit("")
	return ""


static func is_valid_home_id(home_id: String) -> bool:
	var pattern: RegEx = RegEx.new()
	pattern.compile("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$")
	return pattern.search(home_id) != null


func get_home_directory(home_id: String) -> String:
	return HOMES_DIRECTORY.path_join(home_id) if home_id != "" else ""


func get_media_directory() -> String:
	return _media_directory


func _open_home_stores() -> void:
	if active_home_id == "":
		_memory_file = DATA_FILE
		_media_directory = MEDIA_DIRECTORY
		_letter_file = LETTER_DATA_FILE
		_decor_file = DECOR_FILE
		_object_materials_file = OBJECT_MATERIALS_FILE
		_furniture_file = FURNITURE_CHOICES_FILE
		_pets_file = PETS_FILE
	else:
		var home_directory: String = get_home_directory(active_home_id)
		_memory_file = home_directory.path_join("memories.json")
		_media_directory = home_directory.path_join("media")
		_letter_file = home_directory.path_join("letters.json")
		_decor_file = home_directory.path_join("decor.json")
		_object_materials_file = home_directory.path_join("object_materials.json")
		_furniture_file = home_directory.path_join("furniture_choices.json")
		_pets_file = home_directory.path_join("pets.json")
	for directory: String in [_media_directory, _letter_file.get_base_dir()]:
		var directory_error: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
		if directory_error != OK:
			push_error("Could not create data directory %s (error %d)." % [directory, directory_error])
	_load_memories()
	_load_letters()
	_load_room_finishes()
	_load_object_materials()
	_load_furniture_choices()
	_load_pets()


# --- Pets -----------------------------------------------------------------------

signal dog_name_changed(dog_name: String)
## The dog's name before anyone names it (the kennel plate shows it too).
const DEFAULT_DOG_NAME: String = "Doggy"
signal dog_breed_changed(breed: String)

const DOG_BREEDS: PackedStringArray = ["golden", "husky", "dachshund", "dalmatian", "corgi", "beagle"]
const DEFAULT_DOG_BREED: String = "golden"


## The dog's breed in this home, one of DOG_BREEDS.
func get_dog_breed() -> String:
	var breed: String = str(_pets.get("dog_breed", DEFAULT_DOG_BREED))
	return breed if DOG_BREEDS.has(breed) else DEFAULT_DOG_BREED


func set_dog_breed(breed: String) -> String:
	if not DOG_BREEDS.has(breed):
		return "Unknown breed."
	var next: Dictionary = _pets.duplicate()
	next["dog_breed"] = breed
	var error: String = _write_document_store(_pets_file, {"schema_version": 1, "pets": next}, "pet")
	if error != "":
		return error
	_pets = next
	dog_breed_changed.emit(breed)
	return ""


## The dog's name in this home; DEFAULT_DOG_NAME until it is given one.
func get_dog_name() -> String:
	var dog_name: String = str(_pets.get("dog_name", ""))
	return dog_name if dog_name != "" else DEFAULT_DOG_NAME


## Saves the dog's name (trimmed, at most MAX_PET_NAME_LENGTH letters; ""
## forgets it). Returns "" or an error.
func set_dog_name(dog_name: String) -> String:
	var clean: String = clean_pet_name(dog_name)
	if dog_name.strip_edges() != "" and clean == "":
		return "That name cannot be used."
	var next: Dictionary = _pets.duplicate()
	next["dog_name"] = clean
	var error: String = _write_document_store(_pets_file, {"schema_version": 1, "pets": next}, "pet")
	if error != "":
		return error
	_pets = next
	dog_name_changed.emit(clean)
	return ""


static func clean_pet_name(value: String) -> String:
	var text: String = ""
	for character: String in value.strip_edges():
		# Letters, digits, spaces and a few marks; no control characters.
		if character.unicode_at(0) >= 32 and character != "":
			text += character
	text = text.strip_edges()
	return text.substr(0, MAX_PET_NAME_LENGTH).strip_edges()


func _load_pets() -> void:
	_pets = {}
	for path: String in [_pets_file, _pets_file + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var document: Dictionary = _read_json_document(path, "pet")
		if bool(document.get("ok", false)) and (document["data"] as Dictionary).get("pets") is Dictionary:
			var pets: Dictionary = document["data"]["pets"]
			_pets = {"dog_name": clean_pet_name(str(pets.get("dog_name", "")))}
			if DOG_BREEDS.has(str(pets.get("dog_breed", ""))):
				_pets["dog_breed"] = str(pets["dog_breed"])
			return


# --- Homes kept only on this computer ----------------------------------------

const OFFLINE_HOMES_FILE: String = "user://homes/offline_homes.json"
const DEVICE_HOME_NAME: String = "Our Little Home"
const REMOVED_HOMES_DIRECTORY: String = "user://homes_removed"


## Homes that live only on this computer: [{id, name}]. id "" is the original
## device home (user://memories), listed only when it holds photos or letters,
## so a fresh install starts with no home until the player adds one.
func get_offline_homes() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if device_home_has_content():
		result.append({"id": "", "name": _device_home_name()})
	for entry: Dictionary in _read_offline_home_registry():
		if is_valid_home_id(str(entry.get("id", ""))):
			result.append({"id": str(entry["id"]), "name": str(entry.get("name", "My home"))})
	return result


func is_offline_home(home_id: String) -> bool:
	if home_id == "":
		return true
	for entry: Dictionary in _read_offline_home_registry():
		if str(entry.get("id", "")) == home_id:
			return true
	return false


## Adds a new empty home that stays on this computer. Returns {id} or {error}.
func create_offline_home(home_name: String) -> Dictionary:
	var clean_name: String = home_name.strip_edges()
	if clean_name == "":
		return {"error": "Not created: give the home a name."}
	if clean_name.length() > 80:
		return {"error": "Not created: the name must be 80 characters or fewer."}
	var home_id: String = _new_uuid()
	var folder_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(get_home_directory(home_id).path_join("media"))
	)
	if folder_error != OK:
		return {"error": "Not created: the home folder could not be made (error %d)." % folder_error}
	var registry: Array[Dictionary] = _read_offline_home_registry()
	registry.append({"id": home_id, "name": clean_name, "created_at": Time.get_datetime_string_from_system(true)})
	var write_error: String = _write_offline_home_registry(registry)
	if write_error != "":
		return {"error": write_error}
	return {"id": home_id, "name": clean_name}


## Renames a home kept on this computer ("" is the device home). Returns ""
## or an error.
func rename_offline_home(home_id: String, home_name: String) -> String:
	var clean_name: String = home_name.strip_edges()
	if clean_name == "":
		return "Not renamed: give the home a name."
	if clean_name.length() > 80:
		return "Not renamed: the name must be 80 characters or fewer."
	var document: Dictionary = _read_offline_home_document()
	if home_id == "":
		document["device_home_name"] = clean_name
	else:
		var found: bool = false
		for entry: Dictionary in document["homes"]:
			if str(entry.get("id", "")) == home_id:
				entry["name"] = clean_name
				found = true
		if not found:
			return "Not renamed: this home is not on this computer."
	return _write_offline_home_document(document).replace("Not created", "Not renamed")


## Takes a home off this computer's list. Nothing is deleted: its folder is
## moved to user://homes_removed/<id>-<time> so the photos and letters can
## still be recovered by hand. The original device home ("") holds the photos
## made before homes existed and is never removed. Returns "" or an error.
func remove_offline_home(home_id: String) -> String:
	if home_id == "":
		return "This home holds your first photos and letters, so it stays. You can rename it."
	if not is_valid_home_id(home_id):
		return "Not removed: unknown home."
	if home_id == active_home_id:
		# Only reachable from the main menu, so no scene is using the files.
		set_active_home("")
	var document: Dictionary = _read_offline_home_document()
	var kept: Array = []
	var found: bool = false
	for entry: Dictionary in document["homes"]:
		if str(entry.get("id", "")) == home_id:
			found = true
		else:
			kept.append(entry)
	if not found:
		return "Not removed: this home is not on this computer."
	var move_error: String = archive_home_folder(home_id)
	if move_error != "":
		return move_error
	document["homes"] = kept
	return _write_offline_home_document(document).replace("Not created", "Not removed")


## Moves a home's local folder aside (never deletes). Used when an offline
## home is removed or a shared home is left. Returns "" or an error.
func archive_home_folder(home_id: String) -> String:
	if not is_valid_home_id(home_id):
		return "Not removed: unknown home."
	var folder: String = ProjectSettings.globalize_path(get_home_directory(home_id))
	if not DirAccess.dir_exists_absolute(folder):
		return ""
	var removed_root: String = ProjectSettings.globalize_path(REMOVED_HOMES_DIRECTORY)
	DirAccess.make_dir_recursive_absolute(removed_root)
	var stamp: String = Time.get_datetime_string_from_system(true).replace(":", "-")
	var target: String = removed_root.path_join("%s-%s" % [home_id, stamp])
	var error: Error = DirAccess.rename_absolute(folder, target)
	if error != OK:
		return "Not removed: the home folder could not be moved aside (error %d)." % error
	return ""


func _device_home_name() -> String:
	var custom: String = str(_read_offline_home_document().get("device_home_name", "")).strip_edges()
	return custom if custom != "" else DEVICE_HOME_NAME


## True when the original device home has any photo or letter on disk.
func device_home_has_content() -> bool:
	for path: String in [DATA_FILE, LETTER_DATA_FILE]:
		if not FileAccess.file_exists(path):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			for value: Variant in (parsed as Dictionary).values():
				if (value is Array and not (value as Array).is_empty()) or (value is Dictionary and not (value as Dictionary).is_empty()):
					return true
		elif parsed is Array and not (parsed as Array).is_empty():
			return true
	return false


func _read_offline_home_registry() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Variant in _read_offline_home_document()["homes"]:
		if entry is Dictionary:
			result.append(entry)
	return result


## The whole registry file: {"version", "homes": [...], "device_home_name"?}.
func _read_offline_home_document() -> Dictionary:
	var document: Dictionary = {"version": 1, "homes": []}
	if not FileAccess.file_exists(OFFLINE_HOMES_FILE):
		return document
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(OFFLINE_HOMES_FILE))
	if parsed is Dictionary:
		for key: Variant in (parsed as Dictionary).keys():
			document[key] = parsed[key]
		var homes: Array = []
		if (parsed as Dictionary).get("homes") is Array:
			for entry: Variant in parsed["homes"]:
				if entry is Dictionary:
					homes.append(entry)
		document["homes"] = homes
	return document


func _write_offline_home_registry(registry: Array[Dictionary]) -> String:
	var document: Dictionary = _read_offline_home_document()
	document["homes"] = registry
	return _write_offline_home_document(document)


func _write_offline_home_document(document: Dictionary) -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(HOMES_DIRECTORY))
	document["version"] = 1
	var temporary_path: String = OFFLINE_HOMES_FILE + ".tmp"
	var file: FileAccess = FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return "Not created: the list of homes could not be saved (error %d)." % FileAccess.get_open_error()
	file.store_string(JSON.stringify(document, "\t"))
	file.close()
	var rename_error: Error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary_path), ProjectSettings.globalize_path(OFFLINE_HOMES_FILE)
	)
	if rename_error != OK:
		return "Not created: the list of homes could not be saved (error %d)." % rename_error
	return ""


static func _new_uuid() -> String:
	var bytes: PackedByteArray = Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 0x0f) | 0x40
	bytes[8] = (bytes[8] & 0x3f) | 0x80
	var hex: String = bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4), hex.substr(16, 4), hex.substr(20, 12)]


## Copies the device home's photos and letters into a shared home's folder
## (same ids, photo files copied). Records that already exist there are kept.
## The device home is not changed. Returns {"memories": n, "letters": n}.
func copy_device_home_into(home_id: String) -> Dictionary:
	if not is_valid_home_id(home_id):
		return {"error": "That home id is not valid."}
	var target: String = get_home_directory(home_id)
	var target_media: String = target.path_join("media")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(target_media))
	var source_memories: Dictionary = _read_store_with_backup(DATA_FILE, "memories", "memory")
	var source_letters: Dictionary = _read_store_with_backup(LETTER_DATA_FILE, "letters", "letter")
	var target_memories: Dictionary = _read_store_with_backup(target.path_join("memories.json"), "memories", "memory")
	var target_letters: Dictionary = _read_store_with_backup(target.path_join("letters.json"), "letters", "letter")
	if not bool(source_memories.get("ok", false)) or not bool(source_letters.get("ok", false)):
		return {"error": "The photos or letters on this computer could not be read safely."}
	var memory_entries: Array = (target_memories.get("records", []) as Array).duplicate(true)
	var letter_entries: Array = (target_letters.get("records", []) as Array).duplicate(true)
	var existing: Dictionary = {}
	for entry: Variant in memory_entries + letter_entries:
		if entry is Dictionary:
			existing[str(entry.get("id", ""))] = true
	var copied_memories: int = 0
	for entry: Variant in source_memories.get("records", []):
		if not entry is Dictionary or existing.has(str(entry.get("id", ""))):
			continue
		var image_ref: String = str(entry.get("image_ref", ""))
		if image_ref != "" and _is_safe_image_ref(image_ref):
			var from_path: String = MEDIA_DIRECTORY.path_join(image_ref.trim_prefix("local://"))
			var to_path: String = target_media.path_join(image_ref.trim_prefix("local://"))
			if FileAccess.file_exists(from_path) and not FileAccess.file_exists(to_path):
				var copy_error: Error = DirAccess.copy_absolute(
					ProjectSettings.globalize_path(from_path), ProjectSettings.globalize_path(to_path)
				)
				if copy_error != OK:
					return {"error": "Could not copy a photo (error %d)." % copy_error}
		memory_entries.append((entry as Dictionary).duplicate(true))
		copied_memories += 1
	var copied_letters: int = 0
	for entry: Variant in source_letters.get("records", []):
		if not entry is Dictionary or existing.has(str(entry.get("id", ""))):
			continue
		var letter_data: Dictionary = (entry as Dictionary).duplicate(true)
		letter_data["author_id"] = current_user_id
		letter_entries.append(letter_data)
		copied_letters += 1
	var memory_error: String = _write_json_store(target.path_join("memories.json"), "memories", _typed(memory_entries), "memory")
	if memory_error != "":
		return {"error": memory_error}
	var letter_error: String = _write_json_store(target.path_join("letters.json"), "letters", _typed(letter_entries), "letter")
	if letter_error != "":
		return {"error": letter_error}
	if active_home_id == home_id:
		_open_home_stores()
		memories_changed.emit()
		letters_changed.emit()
	return {"memories": copied_memories, "letters": copied_letters}


func _typed(entries: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Variant in entries:
		if entry is Dictionary:
			result.append(entry)
	return result


# --- Sync helpers (used by SyncManager; they never start network work) ------

## Writes many server changes at once. memories/letters are full record
## dictionaries; *_removed are ids. Emits the change signals once.
func apply_remote_changes(
	memories: Array,
	removed_memory_ids: Array,
	letters: Array,
	removed_letter_ids: Array
) -> String:
	if not _memory_store_writable or not _letter_store_writable:
		return "Local data is read-only; remote changes were not applied."
	var memory_backup: Dictionary = _memories.duplicate()
	var letter_backup: Dictionary = _letters.duplicate()
	var removed_media: Array[String] = []
	for data: Variant in memories:
		if data is Dictionary:
			var previous: MemoryRecord = get_memory(str(data["id"]))
			var record: MemoryRecord = MemoryRecord.new(data)
			if previous != null and previous.image_ref != record.image_ref:
				removed_media.append(previous.image_ref)
			_memories[record.id] = record
	for memory_id: Variant in removed_memory_ids:
		var gone: MemoryRecord = get_memory(str(memory_id))
		if gone != null:
			removed_media.append(gone.image_ref)
			_memories.erase(str(memory_id))
	for data: Variant in letters:
		if data is Dictionary:
			var letter: LetterRecord = _parse_letter_record(data)
			if letter != null:
				_letters[letter.id] = letter
	for letter_id: Variant in removed_letter_ids:
		_letters.erase(str(letter_id))
	var memory_error: String = _write_memories()
	var letter_error: String = "" if memory_error != "" else _write_letters()
	if memory_error != "" or letter_error != "":
		_memories = memory_backup
		_letters = letter_backup
		_write_memories()
		return memory_error if memory_error != "" else letter_error
	for image_ref: String in removed_media:
		_forget_cached_image(image_ref)
		_remove_media(image_ref)
	_refresh_conflicted_frame_ids()
	memories_changed.emit()
	letters_changed.emit()
	return ""


## Absolute-free path of a memory's photo file in the active home, or "".
func get_memory_image_path(memory: MemoryRecord) -> String:
	if memory == null or memory.image_ref == "":
		return ""
	return _resolve_local_image_path(memory.image_ref)


func is_letter_editable_by_me(letter: LetterRecord) -> bool:
	if letter == null or active_home_id == "":
		return true
	return letter.author_id == "" or letter.author_id == current_user_id


## The sentence on the envelope: the writer's own words, else the category.
func get_letter_open_when(letter: LetterRecord) -> String:
	if letter == null:
		return ""
	if letter.open_when_text.strip_edges() != "":
		return letter.open_when_text.strip_edges()
	var index: int = _category_index(letter.category_id)
	return str(_letter_categories[index]["label"]) if index >= 0 else ""


func get_user_settings() -> Dictionary:
	return _settings.duplicate(true)


func save_user_settings(settings: Dictionary) -> Dictionary:
	if not _settings_store_writable:
		return {"error": "Settings are read-only because the saved settings file could not be safely recovered."}
	var next_settings: Dictionary = _settings.duplicate(true)
	for key: String in ["mouse_sensitivity", "master_volume", "music_volume", "sfx_volume"]:
		var value: Variant = settings.get(key, next_settings[key])
		if not (value is int or value is float) or not is_finite(float(value)):
			return {"error": "The '%s' setting must be a finite number." % key}
		var number: float = float(value)
		var minimum: float = 0.001 if key == "mouse_sensitivity" else 0.0
		var maximum: float = 0.006 if key == "mouse_sensitivity" else 1.0
		if number < minimum or number > maximum:
			return {"error": "The '%s' setting is outside its supported range." % key}
		next_settings[key] = number
	var muted: Variant = settings.get("audio_muted", next_settings["audio_muted"])
	if not muted is bool:
		return {"error": "The audio mute setting must be on or off."}
	next_settings["audio_muted"] = muted
	var avatar: Variant = settings.get("avatar", next_settings.get("avatar", DEFAULT_SETTINGS["avatar"]))
	if not AVATAR_KINDS.has(str(avatar)) or not avatar is String:
		return {"error": "The character must be \"female\" or \"male\"."}
	next_settings["avatar"] = avatar
	var custom_look: Variant = settings.get("custom_look", next_settings.get("custom_look", {}))
	if not custom_look is Dictionary:
		return {"error": "The character look must be a set of choices."}
	next_settings["custom_look"] = CharacterLook.clean(custom_look) if not (custom_look as Dictionary).is_empty() else {}
	var outfits: Variant = settings.get("outfits", next_settings.get("outfits", []))
	if not outfits is Array:
		return {"error": "Saved outfits must be a list."}
	next_settings["outfits"] = clean_outfits(outfits)
	var save_error: String = _write_settings(next_settings)
	if save_error != "":
		return {"error": save_error}
	_settings = next_settings
	return {"ok": true, "settings": get_user_settings()}


## The player's character kind, one of Avatar.KINDS.
func get_avatar_kind() -> String:
	var value: Variant = _settings.get("avatar", DEFAULT_SETTINGS["avatar"])
	return str(value) if AVATAR_KINDS.has(str(value)) else str(DEFAULT_SETTINGS["avatar"])


## Saves the character kind and tells the players in the scene. Returns "" or an error.
func set_avatar_kind(kind: String) -> String:
	var result: Dictionary = save_user_settings({"avatar": kind})
	if result.has("error"):
		return str(result["error"])
	avatar_changed.emit(kind)
	return ""


## The player's own character from the creator, cleaned; a default one
## when none was made yet.
func get_custom_look() -> Dictionary:
	var saved: Variant = _settings.get("custom_look", {})
	if saved is Dictionary and not (saved as Dictionary).is_empty():
		return CharacterLook.clean(saved)
	return CharacterLook.default_look("woman")


func has_custom_look() -> bool:
	var saved: Variant = _settings.get("custom_look", {})
	return saved is Dictionary and not (saved as Dictionary).is_empty()


## Saves the creator's look and plays as it. Returns "" or an error.
func set_custom_look(look: Dictionary) -> String:
	var result: Dictionary = save_user_settings({"custom_look": CharacterLook.clean(look), "avatar": Avatar.CUSTOM_KIND})
	if result.has("error"):
		return str(result["error"])
	avatar_changed.emit(Avatar.CUSTOM_KIND)
	return ""


## The outfits saved in the wardrobe (cleaned copies).
func get_outfits() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Variant in clean_outfits(_settings.get("outfits", [])):
		result.append(entry as Dictionary)
	return result


## Saves the wardrobe's outfits. Returns "" or an error.
func set_outfits(outfits: Array) -> String:
	if outfits.size() > MAX_OUTFITS:
		return "There is room for %d outfits." % MAX_OUTFITS
	var result: Dictionary = save_user_settings({"outfits": outfits})
	return str(result["error"]) if result.has("error") else ""


## Keeps the well-formed outfits: a name, a body frame and the clothes of a
## look (CharacterLook.clothes_of).
static func clean_outfits(raw: Variant) -> Array:
	var result: Array = []
	if not raw is Array:
		return result
	for entry: Variant in (raw as Array):
		if result.size() >= MAX_OUTFITS:
			break
		if not entry is Dictionary:
			continue
		var outfit: Dictionary = entry
		var outfit_name: String = str(outfit.get("name", "")).strip_edges().left(MAX_OUTFIT_NAME_LENGTH)
		var frame: String = str(outfit.get("frame", ""))
		if outfit_name == "" or not CharacterLook.FRAMES.has(frame) or not outfit.get("clothes") is Dictionary:
			continue
		var look: Dictionary = CharacterLook.clean((outfit["clothes"] as Dictionary).merged({"frame": frame}, true))
		result.append({"name": outfit_name, "frame": frame, "clothes": CharacterLook.clothes_of(look)})
	return result


func get_setting_float(setting_name: String, fallback: float) -> float:
	var value: Variant = _settings.get(setting_name, fallback)
	return float(value) if value is int or value is float else fallback


func get_local_cache_directory() -> String:
	return "user://cache"


func get_letter_categories() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for category: Dictionary in _letter_categories:
		result.append(category.duplicate(true))
	return result


func get_all_letters() -> Array[LetterRecord]:
	var result: Array[LetterRecord] = []
	for value: Variant in _letters.values():
		if value is LetterRecord:
			result.append(value as LetterRecord)
	result.sort_custom(func(a: LetterRecord, b: LetterRecord) -> bool:
		var category_order_a: int = _category_order(a.category_id)
		var category_order_b: int = _category_order(b.category_id)
		if category_order_a == category_order_b:
			return a.created_at < b.created_at
		return category_order_a < category_order_b
	)
	return result


func get_letter(letter_id: String) -> LetterRecord:
	var value: Variant = _letters.get(letter_id)
	if value is LetterRecord:
		return value as LetterRecord
	return null


func get_letters_for_category(category_id: String) -> Array[LetterRecord]:
	var result: Array[LetterRecord] = []
	for letter: LetterRecord in get_all_letters():
		if letter.category_id == category_id:
			result.append(letter)
	return result


func create_letter(
	title: String,
	body: String,
	category_id: String,
	sender_label: String = "",
	recipient_label: String = "",
	author_id: String = "",
	owner_id: String = "",
	open_when_text: String = ""
) -> Dictionary:
	if not _letter_store_writable:
		return {"error": "Letters are read-only because the saved letter file could not be safely recovered."}
	var validation: String = _validate_letter_fields(title, body, category_id)
	if validation != "":
		return {"error": validation}
	var now: String = _utc_timestamp()
	var letter: LetterRecord = LetterRecord.new({
		"id": _create_letter_id(),
		"title": title.strip_edges(),
		"body": body.strip_edges(),
		"created_at": now,
		"updated_at": now,
		"category_id": category_id,
		"sender_label": sender_label.strip_edges(),
		"recipient_label": recipient_label.strip_edges(),
		"opening_condition": _category_condition(category_id),
		"opened": false,
		"opened_at": "",
		"author_id": author_id.strip_edges() if author_id.strip_edges() != "" else current_user_id,
		"owner_id": owner_id.strip_edges(),
		"open_when_text": open_when_text.strip_edges().left(MAX_OPEN_WHEN_LENGTH),
	})
	_letters[letter.id] = letter
	var save_error: String = _write_letters()
	if save_error != "":
		_letters.erase(letter.id)
		return {"error": save_error}
	letters_changed.emit()
	return {"record": letter}


func update_letter(
	letter_id: String,
	title: String,
	body: String,
	category_id: String,
	sender_label: String,
	recipient_label: String,
	open_when_text: String = ""
) -> Dictionary:
	if not _letter_store_writable:
		return {"error": "Letters are read-only because the saved letter file could not be safely recovered."}
	var letter: LetterRecord = get_letter(letter_id)
	if letter == null:
		return {"error": "That letter no longer exists."}
	if not is_letter_editable_by_me(letter):
		return {"error": "Only the person who wrote this letter can change its words."}
	var validation: String = _validate_letter_fields(title, body, category_id)
	if validation != "":
		return {"error": validation}
	var previous: Dictionary = letter.to_dictionary()
	letter.title = title.strip_edges()
	letter.body = body.strip_edges()
	letter.category_id = category_id
	letter.sender_label = sender_label.strip_edges()
	letter.recipient_label = recipient_label.strip_edges()
	letter.open_when_text = open_when_text.strip_edges().left(MAX_OPEN_WHEN_LENGTH)
	letter.opening_condition = _category_condition(category_id)
	letter.updated_at = _utc_timestamp()
	var save_error: String = _write_letters()
	if save_error != "":
		_letters[letter_id] = LetterRecord.new(previous)
		return {"error": save_error}
	letters_changed.emit()
	return {"record": letter}


func delete_letter(letter_id: String) -> Dictionary:
	if not _letter_store_writable:
		return {"error": "Letters are read-only because the saved letter file could not be safely recovered."}
	var letter: LetterRecord = get_letter(letter_id)
	if letter == null:
		return {"error": "That letter no longer exists."}
	_letters.erase(letter_id)
	var save_error: String = _write_letters()
	if save_error != "":
		_letters[letter_id] = letter
		return {"error": save_error}
	letters_changed.emit()
	return {"ok": true}


func mark_letter_opened(letter_id: String) -> Dictionary:
	if not _letter_store_writable:
		return {"error": "Letters are read-only because the saved letter file could not be safely recovered."}
	var letter: LetterRecord = get_letter(letter_id)
	if letter == null:
		return {"error": "That letter no longer exists."}
	if letter.opened:
		return {"record": letter}
	var previous_updated_at: String = letter.updated_at
	letter.opened = true
	letter.opened_at = _utc_timestamp()
	letter.updated_at = letter.opened_at
	var save_error: String = _write_letters()
	if save_error != "":
		letter.opened = false
		letter.opened_at = ""
		letter.updated_at = previous_updated_at
		return {"error": save_error}
	letters_changed.emit()
	return {"record": letter}


## Tests can pretend it is another day (YYYY-MM-DD). Empty = the real date.
var letter_clock_override: String = ""


## Date (YYYY-MM-DD) before which the letter stays sealed, or "" if it can be
## read any time. Taken from the category so older letters follow it too.
func get_letter_unlock_date(letter: LetterRecord) -> String:
	if letter == null:
		return ""
	var index: int = _category_index(letter.category_id)
	var condition: Dictionary = (_letter_categories[index]["opening_condition"] as Dictionary) if index >= 0 else letter.opening_condition
	return str(condition.get("unlock_date", ""))


func is_letter_locked(letter: LetterRecord) -> bool:
	var unlock_date: String = get_letter_unlock_date(letter)
	if unlock_date == "":
		return false
	var today: String = letter_clock_override if letter_clock_override != "" else Time.get_date_string_from_system()
	return today < unlock_date


func days_until_letter_unlocks(letter: LetterRecord) -> int:
	var unlock_date: String = get_letter_unlock_date(letter)
	if unlock_date == "":
		return 0
	var today: String = letter_clock_override if letter_clock_override != "" else Time.get_date_string_from_system()
	var unlock_unix: int = Time.get_unix_time_from_datetime_string(unlock_date + "T00:00:00")
	var today_unix: int = Time.get_unix_time_from_datetime_string(today + "T00:00:00")
	return maxi(0, int(ceil(float(unlock_unix - today_unix) / 86400.0)))


func get_letters_pinned_at(spot_id: String) -> Array[LetterRecord]:
	var result: Array[LetterRecord] = []
	if spot_id == "":
		return result
	for letter: LetterRecord in get_all_letters():
		if letter.pin_spot == spot_id:
			result.append(letter)
	result.sort_custom(func(a: LetterRecord, b: LetterRecord) -> bool: return a.pin_slot < b.pin_slot)
	return result


func get_letter_pin_capacity(spot_id: String) -> int:
	return int(LETTER_PIN_SPOTS.get(spot_id, 0))


## Pins a letter to a spot (fridge, corkboard) or unpins it with spot_id "".
## The letter itself is never removed when pinning fails.
func set_letter_pin(letter_id: String, spot_id: String) -> Dictionary:
	if not _letter_store_writable:
		return {"error": "Letters are read-only because the saved letter file could not be safely recovered."}
	var letter: LetterRecord = get_letter(letter_id)
	if letter == null:
		return {"error": "That letter no longer exists."}
	if not LETTER_PIN_SPOTS.has(spot_id):
		return {"error": "That is not a place where letters can be pinned."}
	if letter.pin_spot == spot_id and letter.placement.is_empty():
		return {"record": letter}
	var slot: int = -1
	if spot_id != "":
		var used: Dictionary = {}
		for other: LetterRecord in get_letters_pinned_at(spot_id):
			used[other.pin_slot] = true
		for candidate: int in range(get_letter_pin_capacity(spot_id)):
			if not used.has(candidate):
				slot = candidate
				break
		if slot < 0:
			return {"error": "There is no room left there. Unpin another letter first."}
	if letter.pin_spot == spot_id and spot_id != "":
		slot = letter.pin_slot
	var previous_spot: String = letter.pin_spot
	var previous_slot: int = letter.pin_slot
	var previous_placement: Dictionary = letter.placement
	letter.pin_spot = spot_id
	letter.pin_slot = slot
	# A letter is in one place only: a pin spot, a free spot on a wall, or the drawer.
	letter.placement = {}
	var save_error: String = _write_letters()
	if save_error != "":
		letter.pin_spot = previous_spot
		letter.pin_slot = previous_slot
		letter.placement = previous_placement
		return {"error": save_error}
	letters_changed.emit()
	return {"record": letter}


## Hangs a letter freely on a wall or corkboard, like a photo. It leaves any
## pin spot it was in.
func place_letter_on_surface(letter_id: String, placement_data: Dictionary) -> Dictionary:
	if not _letter_store_writable:
		return {"error": "Letters are read-only because the saved letter file could not be safely recovered."}
	var letter: LetterRecord = get_letter(letter_id)
	if letter == null:
		return {"error": "That letter no longer exists."}
	if placement_data.is_empty() or not is_valid_surface_placement_data(placement_data):
		return {"error": "The letter placement data is invalid."}
	var normalized: Dictionary = placement_data.duplicate(true)
	if not normalized.has("rotation"):
		normalized["rotation"] = [0.0, 0.0, 0.0]
	if not normalized.has("scale"):
		normalized["scale"] = [1.0, 1.0, 1.0]
	var surface: PhotoPlacementSurface = _get_photo_surface(str(normalized["surface_id"]))
	if surface == null:
		return {"error": "That wall surface is not available."}
	var placement_error: String = surface.validate_photo_placement(
		letter_id, normalized["position"], normalized["rotation"], normalized["scale"]
	)
	if placement_error != "":
		return {"error": placement_error}
	var previous_spot: String = letter.pin_spot
	var previous_slot: int = letter.pin_slot
	var previous_placement: Dictionary = letter.placement
	letter.pin_spot = ""
	letter.pin_slot = -1
	letter.placement = normalized
	var save_error: String = _write_letters()
	if save_error != "":
		letter.pin_spot = previous_spot
		letter.pin_slot = previous_slot
		letter.placement = previous_placement
		return {"error": save_error}
	letters_changed.emit()
	return {"record": letter}


func get_letters_on_surface(surface_id: String) -> Array[LetterRecord]:
	var result: Array[LetterRecord] = []
	for letter: LetterRecord in get_all_letters():
		if not letter.placement.is_empty() and str(letter.placement.get("surface_id", "")) == surface_id:
			result.append(letter)
	return result


func get_all_memories() -> Array[MemoryRecord]:
	var result: Array[MemoryRecord] = []
	for value: Variant in _memories.values():
		if value is MemoryRecord:
			result.append(value as MemoryRecord)
	result.sort_custom(func(a: MemoryRecord, b: MemoryRecord) -> bool:
		if a.display_order == b.display_order:
			return a.created_at < b.created_at
		return a.display_order < b.display_order
	)
	return result


func get_memory(memory_id: String) -> MemoryRecord:
	var value: Variant = _memories.get(memory_id)
	if value is MemoryRecord:
		return value as MemoryRecord
	return null


func get_memory_for_frame(frame_id: String) -> MemoryRecord:
	if frame_id.strip_edges() == "" or _conflicted_frame_ids.has(frame_id):
		return null
	for memory: MemoryRecord in get_all_memories():
		if memory.frame_id == frame_id:
			return memory
	return null


func place_memory_on_surface(memory_id: String, placement_data: Dictionary) -> Dictionary:
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	if record.frame_id != "" or not record.placement.is_empty():
		return {"error": "That memory already has a placement. Pick it up before moving it."}
	if not is_valid_surface_placement_data(placement_data):
		return {"error": "The photo placement data is invalid."}
	var normalized_placement: Dictionary = placement_data.duplicate(true)
	if not normalized_placement.has("rotation"):
		normalized_placement["rotation"] = [0.0, 0.0, 0.0]
	if not normalized_placement.has("scale"):
		normalized_placement["scale"] = [1.0, 1.0, 1.0]
	var surface: PhotoPlacementSurface = _get_photo_surface(str(normalized_placement["surface_id"]))
	if surface == null:
		return {"error": "That wall surface is not available."}
	var placement_error: String = surface.validate_photo_placement(
		memory_id,
		normalized_placement["position"],
		normalized_placement["rotation"],
		normalized_placement["scale"]
	)
	if placement_error != "":
		return {"error": placement_error}
	if not _memory_store_writable:
		return {"error": "Memories are read-only because the saved memory file could not be safely recovered."}
	var previous: Dictionary = record.placement.duplicate(true)
	var previous_updated_at: String = record.updated_at
	record.placement = normalized_placement
	record.updated_at = _utc_timestamp()
	var save_error: String = _write_memories()
	if save_error != "":
		record.placement = previous
		record.updated_at = previous_updated_at
		return {"error": save_error}
	memories_changed.emit()
	return {"record": record}


func clear_memory_surface_placement(memory_id: String) -> Dictionary:
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	if record.placement.is_empty():
		return {"error": "That memory is not placed on a wall."}
	if not _memory_store_writable:
		return {"error": "Memories are read-only because the saved memory file could not be safely recovered."}
	var previous: Dictionary = record.placement.duplicate(true)
	var previous_updated_at: String = record.updated_at
	record.placement = {}
	record.updated_at = _utc_timestamp()
	var save_error: String = _write_memories()
	if save_error != "":
		record.placement = previous
		record.updated_at = previous_updated_at
		return {"error": save_error}
	memories_changed.emit()
	return {"record": record, "placement": previous}


## Below this many wall surfaces the house did not build properly (for
## example a script failed to load); then nothing is cleared.
const MIN_HEALTHY_SURFACES: int = 40


## Clears the placement of photos whose wall no longer exists, so they show up
## again as unplaced. Only a truly missing (or duplicated) wall counts: a photo
## that now overlaps new furniture or a door keeps its place, and when the
## house looks broken nothing is touched at all.
func reconcile_missing_photo_surfaces() -> Dictionary:
	var surface_counts: Dictionary = {}
	var surface_total: int = 0
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		if node is PhotoPlacementSurface:
			var id: String = (node as PhotoPlacementSurface).surface_id
			surface_counts[id] = int(surface_counts.get(id, 0)) + 1
			surface_total += 1
	if surface_total < MIN_HEALTHY_SURFACES:
		push_warning("Only %d wall surfaces were built; photo placements are left untouched." % surface_total)
		return {"ok": true, "skipped": true}
	var missing_records: Array[MemoryRecord] = []
	var previous_placements: Dictionary = {}
	var previous_updated_at: Dictionary = {}
	for memory: MemoryRecord in get_all_memories():
		if memory.placement.is_empty():
			continue
		var surface_id: String = str(memory.placement.get("surface_id", ""))
		var recovery_reason: String = ""
		if int(surface_counts.get(surface_id, 0)) != 1:
			recovery_reason = "missing or duplicate wall surface '%s'" % surface_id
		else:
			var surface: PhotoPlacementSurface = _get_photo_surface(surface_id)
			var position_data: Array = memory.placement["position"]
			var rotation_data: Array = memory.placement.get("rotation", [0.0, 0.0, 0.0])
			var scale_data: Array = memory.placement.get("scale", [1.0, 1.0, 1.0])
			var check: String = surface.validate_photo_placement(
				memory.id, position_data, rotation_data, scale_data, false
			)
			if check != "":
				# Report only; the photo stays where it was put.
				push_warning("Memory '%s' keeps its wall place although: %s" % [memory.id, check])
		if recovery_reason == "":
			continue
		push_warning(
			"Memory '%s' has an unusable wall placement (%s); clearing only its placement so the memory remains available."
			% [memory.id, recovery_reason]
		)
		missing_records.append(memory)
		previous_placements[memory.id] = memory.placement.duplicate(true)
		previous_updated_at[memory.id] = memory.updated_at
	if missing_records.is_empty():
		return {"ok": true}
	if not _memory_store_writable:
		return {"error": "Could not recover photos from missing wall surfaces because memories are read-only."}
	for memory: MemoryRecord in missing_records:
		memory.placement = {}
		memory.updated_at = _utc_timestamp()
	var save_error: String = _write_memories()
	if save_error != "":
		for memory: MemoryRecord in missing_records:
			memory.placement = previous_placements[memory.id]
			memory.updated_at = previous_updated_at[memory.id]
		return {"error": save_error}
	memories_changed.emit()
	return {"ok": true, "recovered_count": missing_records.size()}


func assign_memory_to_frame(memory_id: String, frame_id: String) -> Dictionary:
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	if not record.placement.is_empty():
		return {"error": "Pick up the wall photo before assigning it to a frame."}
	if not _is_unique_frame_id(frame_id):
		return {"error": "The selected photo frame is unavailable."}
	if record.frame_id != "" and record.frame_id != frame_id:
		return {"error": "That memory is already assigned. Move it to change its frame."}
	if not _is_valid_frame_assignment(frame_id, memory_id):
		return {"error": "The selected photo frame is unavailable or occupied."}
	return _save_memory_frame_change(record, frame_id)


func unassign_memory_from_frame(memory_id: String) -> Dictionary:
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	if record.frame_id == "":
		return {"error": "That memory is not assigned to a photo frame."}
	return _save_memory_frame_change(record, "")


func move_memory_to_frame(memory_id: String, frame_id: String) -> Dictionary:
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	if not record.placement.is_empty():
		return {"error": "Pick up the wall photo before assigning it to a frame."}
	if not _is_unique_frame_id(frame_id):
		return {"error": "The selected photo frame is unavailable."}
	if record.frame_id == "":
		return {"error": "That memory is not assigned to a photo frame."}
	if record.frame_id == frame_id:
		if _conflicted_frame_ids.has(frame_id):
			return {"error": "The current photo frame has conflicting saved assignments."}
		return {"record": record}
	if not _is_valid_frame_assignment(frame_id, memory_id):
		return {"error": "The selected photo frame is unavailable or occupied."}
	return _save_memory_frame_change(record, frame_id)


func _save_memory_frame_change(record: MemoryRecord, frame_id: String) -> Dictionary:
	if not _memory_store_writable:
		return {"error": "Memories are read-only because the saved memory file could not be safely recovered."}
	var previous_frame_id: String = record.frame_id
	var previous_updated_at: String = record.updated_at
	record.frame_id = frame_id
	record.updated_at = _utc_timestamp()
	var save_error: String = _write_memories()
	if save_error != "":
		record.frame_id = previous_frame_id
		record.updated_at = previous_updated_at
		return {"error": save_error}
	_refresh_conflicted_frame_ids()
	memories_changed.emit()
	return {"record": record}


func create_memory(
	title: String,
	description: String,
	category: String,
	display_order: int,
	frame_id: String,
	source_image_path: String
) -> Dictionary:
	if not _memory_store_writable:
		return {"error": "Memories are read-only because the saved memory file could not be safely recovered."}
	var validation: String = _validate_title(title)
	if validation != "":
		return {"error": validation}
	if not _is_valid_frame_assignment(frame_id):
		return {"error": "The selected photo frame is unavailable."}

	var memory_id: String = _create_memory_id()
	var image_ref: String = ""
	if source_image_path != "":
		var copied_ref: Dictionary = _copy_image_to_storage(source_image_path, memory_id)
		if copied_ref.has("error"):
			return copied_ref
		image_ref = str(copied_ref["image_ref"])

	var now: String = _utc_timestamp()
	var record: MemoryRecord = MemoryRecord.new({
		"id": memory_id,
		"title": title.strip_edges(),
		"description": description.strip_edges(),
		"image_ref": image_ref,
		"created_at": now,
		"updated_at": now,
		"category": category.strip_edges(),
		"display_order": display_order,
		"frame_id": frame_id,
	})
	_memories[memory_id] = record
	var save_error: String = _write_memories()
	if save_error != "":
		_memories.erase(memory_id)
		_remove_media(image_ref)
		return {"error": save_error}
	_refresh_conflicted_frame_ids()
	memories_changed.emit()
	return {"record": record}


func update_memory(
	memory_id: String,
	title: String,
	description: String,
	category: String,
	display_order: int,
	frame_id: String,
	source_image_path: String
) -> Dictionary:
	if not _memory_store_writable:
		return {"error": "Memories are read-only because the saved memory file could not be safely recovered."}
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	var validation: String = _validate_title(title)
	if validation != "":
		return {"error": validation}
	if not _is_valid_frame_assignment(frame_id, memory_id):
		return {"error": "The selected photo frame is unavailable."}
	if not record.placement.is_empty() and frame_id != "":
		return {"error": "A memory cannot be assigned to both a frame and a wall surface."}

	var old_image_ref: String = record.image_ref
	var new_image_ref: String = old_image_ref
	if source_image_path != "":
		var copied_ref: Dictionary = _copy_image_to_storage(source_image_path, memory_id)
		if copied_ref.has("error"):
			return copied_ref
		new_image_ref = str(copied_ref["image_ref"])

	var previous: Dictionary = record.to_dictionary()
	record.title = title.strip_edges()
	record.description = description.strip_edges()
	record.category = category.strip_edges()
	record.display_order = display_order
	record.frame_id = frame_id
	record.image_ref = new_image_ref
	record.updated_at = _utc_timestamp()
	var save_error: String = _write_memories()
	if save_error != "":
		_memories[memory_id] = MemoryRecord.new(previous)
		if new_image_ref != old_image_ref:
			_remove_media(new_image_ref)
		return {"error": save_error}
	if new_image_ref != old_image_ref:
		_forget_cached_image(old_image_ref)
		_remove_media(old_image_ref)
	_refresh_conflicted_frame_ids()
	memories_changed.emit()
	return {"record": record}


func delete_memory(memory_id: String) -> Dictionary:
	if not _memory_store_writable:
		return {"error": "Memories are read-only because the saved memory file could not be safely recovered."}
	var record: MemoryRecord = get_memory(memory_id)
	if record == null:
		return {"error": "That memory no longer exists."}
	_memories.erase(memory_id)
	var save_error: String = _write_memories()
	if save_error != "":
		_memories[memory_id] = record
		return {"error": save_error}
	_forget_cached_image(record.image_ref)
	_remove_media(record.image_ref)
	_refresh_conflicted_frame_ids()
	memories_changed.emit()
	return {"ok": true}


func load_memory_image(memory: MemoryRecord) -> ImageTexture:
	if memory == null or memory.image_ref == "":
		return null
	var media_path: String = _resolve_local_image_path(memory.image_ref)
	if media_path == "":
		push_warning("Memory '%s' has an unsupported image reference." % memory.id)
		return null
	if not FileAccess.file_exists(media_path):
		push_warning("Memory image is missing for '%s'." % memory.id)
		return null
	var cached_texture: Variant = _image_texture_cache.get(memory.image_ref)
	if cached_texture is Texture2D:
		return cached_texture as ImageTexture
	var image: Image = Image.new()
	var load_error: Error = image.load(media_path)
	if load_error != OK or image.is_empty():
		push_warning("Could not load memory image for '%s' (error %d)." % [memory.id, load_error])
		return null
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_image_texture_cache[memory.image_ref] = texture
	_image_cache_order.append(memory.image_ref)
	while _image_cache_order.size() > MAX_CACHED_MEMORY_IMAGES:
		var oldest_ref: String = _image_cache_order.pop_front()
		_image_texture_cache.erase(oldest_ref)
	return texture


func validate_memory_image(source_path: String) -> String:
	if source_path.strip_edges() == "" or not FileAccess.file_exists(source_path):
		return "Choose an image file that still exists."
	var extension: String = source_path.get_extension().to_lower()
	if not SUPPORTED_IMAGE_EXTENSIONS.has(extension):
		return "Use a PNG, JPG, WEBP, or BMP image."
	var image: Image = Image.new()
	var load_error: Error = image.load(source_path)
	if load_error != OK or image.is_empty():
		return "The selected file is not a readable image."
	return ""


func _load_memories() -> void:
	_memories.clear()
	_conflicted_frame_ids.clear()
	_memory_store_writable = true
	var loaded: Dictionary = _read_store_with_backup(_memory_file, "memories", "memory")
	if not bool(loaded.get("ok", false)):
		_memory_store_writable = false
		if str(loaded.get("error", "")) != "":
			push_error(str(loaded["error"]))
		return
	_memory_store_writable = bool(loaded.get("writable", true))
	var entries: Array = loaded["records"]
	for entry: Variant in entries:
		if not entry is Dictionary:
			push_warning("Skipping invalid memory record.")
			_memory_store_writable = false
			continue
		var record: MemoryRecord = MemoryRecord.new(entry as Dictionary)
		if (
			record.id == ""
			or record.title.strip_edges() == ""
			or _memories.has(record.id)
			or not _is_safe_image_ref(record.image_ref)
			or not is_valid_surface_placement_data(record.placement)
			or (record.frame_id != "" and not record.placement.is_empty())
		):
			push_warning("Skipping invalid memory record '%s'." % record.id)
			_memory_store_writable = false
			continue
		_memories[record.id] = record
	_refresh_conflicted_frame_ids()


func _refresh_conflicted_frame_ids() -> void:
	var previous_conflicts: Dictionary = _conflicted_frame_ids.duplicate()
	_conflicted_frame_ids.clear()
	var assignment_counts: Dictionary = {}
	for memory: MemoryRecord in get_all_memories():
		if memory.frame_id == "":
			continue
		assignment_counts[memory.frame_id] = int(assignment_counts.get(memory.frame_id, 0)) + 1
	for frame_id: String in assignment_counts:
		if int(assignment_counts[frame_id]) > 1:
			_conflicted_frame_ids[frame_id] = true
			if not previous_conflicts.has(frame_id):
				push_warning(
					"Multiple saved memories use photo frame '%s'; none was discarded. Unassign or move a specific memory to resolve the conflict."
					% frame_id
				)


func _write_memories() -> String:
	if not _memory_store_writable:
		return "The memory file is read-only until its saved data can be recovered."
	var entries: Array[Dictionary] = []
	for memory: MemoryRecord in get_all_memories():
		entries.append(memory.to_dictionary())
	return _write_json_store(_memory_file, "memories", entries, "memory")


func _write_letters() -> String:
	if not _letter_store_writable:
		return "The letter file is read-only until its saved data can be recovered."
	var entries: Array[Dictionary] = []
	for letter: LetterRecord in get_all_letters():
		entries.append(letter.to_dictionary())
	return _write_json_store(_letter_file, "letters", entries, "letter")


func _write_json_store(
	target_file: String,
	records_key: String,
	entries: Array[Dictionary],
	store_name: String
) -> String:
	var data: Dictionary = {"schema_version": 1, records_key: entries}
	return _write_document_store(target_file, data, store_name)


func _write_document_store(target_file: String, data: Dictionary, store_name: String) -> String:
	var temporary_file: String = target_file + ".tmp"
	var file: FileAccess = FileAccess.open(temporary_file, FileAccess.WRITE)
	if file == null:
		return "Could not write %s data (error %d)." % [store_name, FileAccess.get_open_error()]
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var file_error: Error = file.get_error()
	file.close()
	if file_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_file))
		return "Could not finish saving %s data (error %d)." % [store_name, file_error]

	var absolute_temp: String = ProjectSettings.globalize_path(temporary_file)
	var absolute_target: String = ProjectSettings.globalize_path(target_file)
	var absolute_backup: String = ProjectSettings.globalize_path(target_file + ".bak")
	var had_previous_file: bool = FileAccess.file_exists(target_file)
	if had_previous_file:
		if FileAccess.file_exists(target_file + ".bak"):
			var backup_remove_error: Error = DirAccess.remove_absolute(absolute_backup)
			if backup_remove_error != OK:
				DirAccess.remove_absolute(absolute_temp)
				return "Could not rotate %s data backup (error %d)." % [store_name, backup_remove_error]
		var backup_error: Error = DirAccess.rename_absolute(absolute_target, absolute_backup)
		if backup_error != OK:
			DirAccess.remove_absolute(absolute_temp)
			return "Could not preserve existing %s data (error %d)." % [store_name, backup_error]
	var rename_error: Error = DirAccess.rename_absolute(absolute_temp, absolute_target)
	if rename_error != OK:
		if had_previous_file:
			var restore_error: Error = DirAccess.rename_absolute(absolute_backup, absolute_target)
			if restore_error != OK:
				push_error("Could not restore %s data backup (error %d)." % [store_name, restore_error])
		return "Could not finalize %s data (error %d)." % [store_name, rename_error]
	return ""


func _load_user_settings() -> void:
	_settings = DEFAULT_SETTINGS.duplicate(true)
	_settings_store_writable = true
	if not FileAccess.file_exists(SETTINGS_FILE) and not FileAccess.file_exists(SETTINGS_FILE + ".bak"):
		return
	var loaded: Dictionary = _read_settings_with_backup()
	if not bool(loaded.get("ok", false)):
		_settings_store_writable = false
		push_error(str(loaded.get("error", "Could not safely load settings.")))
		return
	_settings = loaded["settings"]
	_settings_store_writable = bool(loaded.get("writable", true))


func _read_settings_with_backup() -> Dictionary:
	var primary_exists: bool = FileAccess.file_exists(SETTINGS_FILE)
	var primary: Dictionary = _read_json_document(SETTINGS_FILE, "settings") if primary_exists else {}
	if primary_exists and _is_valid_settings_document(primary):
		var primary_data: Dictionary = primary.get("data", {})
		var primary_settings: Variant = primary_data.get("settings", {})
		return {"ok": true, "settings": _validated_settings(primary_settings as Dictionary), "writable": true}
	var backup_path: String = SETTINGS_FILE + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup: Dictionary = _read_json_document(backup_path, "settings backup")
		if _is_valid_settings_document(backup):
			var backup_data: Dictionary = backup.get("data", {})
			var backup_settings: Variant = backup_data.get("settings", {})
			var data_settings: Dictionary = _validated_settings(backup_settings as Dictionary)
			if primary_exists:
				push_warning("Settings file is malformed; loaded its backup read-only and preserved both files.")
				return {"ok": true, "settings": data_settings, "writable": false}
			var recovery_error: Error = DirAccess.copy_absolute(
				ProjectSettings.globalize_path(backup_path),
				ProjectSettings.globalize_path(SETTINGS_FILE)
			)
			if recovery_error != OK:
				return {"ok": true, "settings": data_settings, "writable": false, "error": "Could not restore the settings backup (error %d); settings are read-only." % recovery_error}
			push_warning("Recovered settings from the previous saved copy.")
			return {"ok": true, "settings": data_settings, "writable": true}
	if not primary_exists:
		return {"ok": true, "settings": _settings.duplicate(true), "writable": true}
	var message: String = str(primary.get("error", "The settings file has an invalid structure."))
	return {"ok": false, "error": "Could not load settings (%s); the original file was left untouched." % message}


func _is_valid_settings_document(document: Dictionary) -> bool:
	if not bool(document.get("ok", false)):
		return false
	var data: Dictionary = document["data"]
	if not (
		(data.get("schema_version", null) is int or data.get("schema_version", null) is float)
		and int(data["schema_version"]) == 1
		and data.get("settings", null) is Dictionary
	):
		return false
	var settings: Dictionary = data["settings"]
	for key: String in ["mouse_sensitivity", "master_volume", "music_volume", "sfx_volume"]:
		if not settings.has(key):
			continue
		var value: Variant = settings[key]
		if not (value is int or value is float) or not is_finite(float(value)):
			return false
		var minimum: float = 0.001 if key == "mouse_sensitivity" else 0.0
		var maximum: float = 0.006 if key == "mouse_sensitivity" else 1.0
		if float(value) < minimum or float(value) > maximum:
			return false
	if settings.has("avatar") and not (settings["avatar"] is String and AVATAR_KINDS.has(settings["avatar"])):
		return false
	if settings.has("custom_look") and not settings["custom_look"] is Dictionary:
		return false
	return not settings.has("audio_muted") or settings["audio_muted"] is bool


func _validated_settings(raw: Dictionary) -> Dictionary:
	var values: Dictionary = DEFAULT_SETTINGS.duplicate(true)
	for key: String in ["mouse_sensitivity", "master_volume", "music_volume", "sfx_volume"]:
		var value: Variant = raw.get(key, values[key])
		if value is int or value is float:
			var number: float = float(value)
			var minimum: float = 0.001 if key == "mouse_sensitivity" else 0.0
			var maximum: float = 0.006 if key == "mouse_sensitivity" else 1.0
			if is_finite(number) and number >= minimum and number <= maximum:
				values[key] = number
	var muted: Variant = raw.get("audio_muted", values["audio_muted"])
	if muted is bool:
		values["audio_muted"] = muted
	var avatar: Variant = raw.get("avatar", values["avatar"])
	if avatar is String and AVATAR_KINDS.has(avatar):
		values["avatar"] = avatar
	var custom_look: Variant = raw.get("custom_look", {})
	if custom_look is Dictionary and not (custom_look as Dictionary).is_empty():
		values["custom_look"] = CharacterLook.clean(custom_look)
	var outfits: Variant = raw.get("outfits", [])
	if outfits is Array:
		values["outfits"] = clean_outfits(outfits)
	return values


func _write_settings(settings: Dictionary) -> String:
	return _write_document_store(SETTINGS_FILE, {
		"schema_version": 1,
		"settings": settings,
	}, "settings")


func _read_store_with_backup(path: String, records_key: String, store_name: String) -> Dictionary:
	var primary_exists: bool = FileAccess.file_exists(path)
	var primary: Dictionary = _read_json_document(path, store_name) if primary_exists else {}
	if primary_exists and _is_valid_records_document(primary, records_key):
		return {"ok": true, "records": primary["data"][records_key], "writable": true}
	var backup_path: String = path + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup: Dictionary = _read_json_document(backup_path, "%s backup" % store_name)
		if _is_valid_records_document(backup, records_key):
			if primary_exists:
				push_warning("%s file is malformed; loaded its backup read-only and preserved both files." % store_name.capitalize())
				return {"ok": true, "records": backup["data"][records_key], "writable": false}
			var recovery_error: Error = DirAccess.copy_absolute(
				ProjectSettings.globalize_path(backup_path),
				ProjectSettings.globalize_path(path)
			)
			if recovery_error != OK:
				return {"ok": true, "records": backup["data"][records_key], "writable": false, "error": "Could not restore %s backup (error %d); data is read-only." % [store_name, recovery_error]}
			push_warning("Recovered %s data from its previous saved copy." % store_name)
			return {"ok": true, "records": backup["data"][records_key], "writable": true}
	if not primary_exists:
		return {"ok": true, "records": [], "writable": true}
	var message: String = str(primary.get("error", "%s data has an invalid structure." % store_name.capitalize()))
	return {
		"ok": false,
		"error": "Could not load %s data (%s); the original file was left untouched." % [store_name, message],
	}


func _is_valid_records_document(document: Dictionary, records_key: String) -> bool:
	if not bool(document.get("ok", false)):
		return false
	var data: Dictionary = document["data"]
	return (
		(data.get("schema_version", null) is int or data.get("schema_version", null) is float)
		and int(data["schema_version"]) == 1
		and data.get(records_key, null) is Array
	)


func _read_json_document(path: String, store_name: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "could not open %s (error %d)" % [store_name, FileAccess.get_open_error()]}
	var source: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	var parse_error: Error = parser.parse(source)
	if parse_error != OK:
		return {
			"ok": false,
			"error": "%s JSON parse error at line %d: %s" % [
				store_name,
				parser.get_error_line(),
				parser.get_error_message(),
			],
		}
	if not parser.data is Dictionary:
		return {"ok": false, "error": "%s must contain a JSON object" % store_name}
	return {"ok": true, "data": parser.data}


func _load_letter_categories() -> void:
	var file: FileAccess = FileAccess.open(LETTER_CATEGORIES_FILE, FileAccess.READ)
	if file == null:
		push_error("Could not open letter categories (error %d)." % FileAccess.get_open_error())
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or not (parsed as Dictionary).get("categories", []) is Array:
		push_error("Letter category data is invalid.")
		return
	for entry: Variant in (parsed as Dictionary)["categories"]:
		if not entry is Dictionary:
			push_warning("Skipping invalid letter category entry.")
			continue
		var category: Dictionary = entry as Dictionary
		var category_id: String = str(category.get("id", ""))
		var label: String = str(category.get("label", ""))
		var condition: Variant = category.get("opening_condition", {})
		if (
			category_id == ""
			or label.strip_edges() == ""
			or not condition is Dictionary
			or str((condition as Dictionary).get("type", "")) == ""
			or _category_index(category_id) >= 0
		):
			push_warning("Skipping invalid letter category '%s'." % category_id)
			continue
		_letter_categories.append(category.duplicate(true))
	if _letter_categories.is_empty():
		push_error("No valid letter categories are available.")


func _load_letters() -> void:
	_letters.clear()
	_letter_store_writable = true
	var loaded: Dictionary = _read_store_with_backup(_letter_file, "letters", "letter")
	if not bool(loaded.get("ok", false)):
		_letter_store_writable = false
		push_error(str(loaded.get("error", "Could not safely load letter data.")))
		return
	_letter_store_writable = bool(loaded.get("writable", true))
	var entries: Array = loaded["records"]
	for entry: Variant in entries:
		var letter: LetterRecord = _parse_letter_record(entry)
		if letter == null or _letters.has(letter.id):
			push_warning("Skipping invalid or duplicate letter record.")
			_letter_store_writable = false
			continue
		_letters[letter.id] = letter


func _parse_letter_record(entry: Variant) -> LetterRecord:
	if not entry is Dictionary:
		return null
	var data: Dictionary = entry as Dictionary
	for field: String in ["id", "title", "body", "created_at", "updated_at", "category_id"]:
		if not data.get(field, null) is String:
			return null
	for optional_field: String in ["sender_label", "recipient_label", "opened_at", "author_id", "owner_id", "pin_spot", "open_when_text"]:
		if data.has(optional_field) and not data[optional_field] is String:
			return null
	if data.has("opening_condition") and not data["opening_condition"] is Dictionary:
		return null
	var letter: LetterRecord = LetterRecord.new(data)
	if not LETTER_PIN_SPOTS.has(letter.pin_spot):
		# Unknown pin spots are not fatal: the letter simply returns to the drawer.
		letter.pin_spot = ""
	if letter.pin_spot == "":
		letter.pin_slot = -1
	if not letter.placement.is_empty() and (letter.pin_spot != "" or not is_valid_surface_placement_data(letter.placement)):
		# A broken or doubled place is not fatal: the letter goes back to its pin spot or the drawer.
		letter.placement = {}
	if (
		letter.id == ""
		or letter.title.strip_edges() == ""
		or letter.body.strip_edges() == ""
		or letter.created_at == ""
		or letter.updated_at == ""
		or _category_index(letter.category_id) < 0
		or (data.has("opened") and not data["opened"] is bool)
	):
		return null
	if letter.opening_condition.is_empty():
		letter.opening_condition = {"type": "manual"}
	var condition_type: String = str(letter.opening_condition.get("type", ""))
	if condition_type == "":
		return null
	return letter


func _validate_letter_fields(title: String, body: String, category_id: String) -> String:
	if title.strip_edges() == "":
		return "A letter needs a title."
	if body.strip_edges() == "":
		return "Write something in the letter before saving."
	if _category_index(category_id) < 0:
		return "Choose an available letter category."
	return ""


func _category_condition(category_id: String) -> Dictionary:
	var index: int = _category_index(category_id)
	if index < 0:
		return {}
	return (_letter_categories[index]["opening_condition"] as Dictionary).duplicate(true)


func _category_index(category_id: String) -> int:
	for index: int in range(_letter_categories.size()):
		if str(_letter_categories[index].get("id", "")) == category_id:
			return index
	return -1


func _category_order(category_id: String) -> int:
	var index: int = _category_index(category_id)
	return index if index >= 0 else _letter_categories.size()


func _create_letter_id() -> String:
	var random_bytes: PackedByteArray = Crypto.new().generate_random_bytes(16)
	return "letter_%s" % random_bytes.hex_encode()


func _copy_image_to_storage(source_path: String, _memory_id: String) -> Dictionary:
	var validation: String = validate_memory_image(source_path)
	if validation != "":
		return {"error": validation}
	var extension: String = source_path.get_extension().to_lower()
	var image_ref: String = "local://%s.%s" % [_create_memory_id(), extension]
	var destination: String = _resolve_local_image_path(image_ref)
	var copy_error: Error = DirAccess.copy_absolute(
		ProjectSettings.globalize_path(source_path),
		ProjectSettings.globalize_path(destination)
	)
	if copy_error != OK:
		return {"error": "Could not copy the selected image (error %d)." % copy_error}
	return {"image_ref": image_ref}


func _resolve_local_image_path(image_ref: String) -> String:
	if not _is_safe_image_ref(image_ref) or image_ref == "":
		return ""
	return _media_directory.path_join(image_ref.trim_prefix("local://"))


func _is_safe_image_ref(image_ref: String) -> bool:
	if image_ref == "":
		return true
	if not image_ref.begins_with("local://"):
		return false
	var filename: String = image_ref.trim_prefix("local://")
	if filename.contains("/") or filename.contains("\\") or filename.contains(".."):
		return false
	var extension: String = filename.get_extension().to_lower()
	return (
		filename.get_basename().begins_with("memory_")
		and SUPPORTED_IMAGE_EXTENSIONS.has(extension)
	)


func _remove_media(image_ref: String) -> void:
	var path: String = _resolve_local_image_path(image_ref)
	if path != "" and FileAccess.file_exists(path):
		var remove_error: Error = DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if remove_error != OK:
			push_warning("Could not remove unused memory image (error %d)." % remove_error)


func _forget_cached_image(image_ref: String) -> void:
	if image_ref == "":
		return
	_image_texture_cache.erase(image_ref)
	_image_cache_order.erase(image_ref)


func _validate_title(title: String) -> String:
	if title.strip_edges() == "":
		return "A memory needs a title."
	return ""


func _is_valid_frame_assignment(frame_id: String, current_memory_id: String = "") -> bool:
	if frame_id == "":
		return true
	if _conflicted_frame_ids.has(frame_id) or not _is_unique_frame_id(frame_id):
		return false
	var assigned_memory: MemoryRecord = get_memory_for_frame(frame_id)
	return assigned_memory == null or assigned_memory.id == current_memory_id


func _is_unique_frame_id(frame_id: String) -> bool:
	if frame_id.strip_edges() == "":
		return false
	var matching_frames: int = 0
	for node: Node in get_tree().get_nodes_in_group("photo_frames"):
		if node is PhotoFrame and (node as PhotoFrame).frame_id == frame_id:
			matching_frames += 1
	return matching_frames == 1


func _get_photo_surface(surface_id: String) -> PhotoPlacementSurface:
	var matching_surface: PhotoPlacementSurface
	for node: Node in get_tree().get_nodes_in_group("photo_placement_surfaces"):
		if node is PhotoPlacementSurface and (node as PhotoPlacementSurface).surface_id == surface_id:
			if is_instance_valid(matching_surface):
				return null
			matching_surface = node as PhotoPlacementSurface
	return matching_surface


func is_valid_surface_placement_data(placement_data: Dictionary) -> bool:
	if placement_data.is_empty():
		return true
	for key: Variant in placement_data.keys():
		if not ["surface_id", "position", "rotation", "scale"].has(str(key)):
			return false
	var surface_id: Variant = placement_data.get("surface_id", "")
	if not surface_id is String or str(surface_id).strip_edges() == "":
		return false
	var position: Variant = placement_data.get("position")
	var rotation: Variant = placement_data.get("rotation", [0.0, 0.0, 0.0])
	var scale: Variant = placement_data.get("scale", [1.0, 1.0, 1.0])
	if not _is_finite_vector_array(position) or not _is_finite_vector_array(rotation):
		return false
	if not _is_finite_vector_array(scale):
		return false
	for component: Variant in rotation:
		if absf(float(component)) > TAU:
			return false
	for component: Variant in scale:
		if float(component) < 0.1 or float(component) > 4.0:
			return false
	return true


func _is_finite_vector_array(value: Variant) -> bool:
	if not value is Array or (value as Array).size() != 3:
		return false
	for component: Variant in value:
		if not (component is int or component is float) or not is_finite(float(component)):
			return false
	return true


func _create_memory_id() -> String:
	var random_bytes: PackedByteArray = Crypto.new().generate_random_bytes(16)
	return "memory_%s" % random_bytes.hex_encode()


func _utc_timestamp() -> String:
	return Time.get_datetime_string_from_system(true, true)


# --- Room finishes (Decorate) --------------------------------------------------

## room_id -> {"wall": finish_id, "floor": finish_id}; "" keeps the original.
func get_room_finishes() -> Dictionary:
	return _room_finishes.duplicate(true)


func get_room_finish(room_id: String) -> Dictionary:
	var entry: Dictionary = _room_finishes.get(room_id, {})
	return {"wall": str(entry.get("wall", "")), "floor": str(entry.get("floor", ""))}


## Saves one room's choice. Empty ids mean "original"; both empty forgets the room.
func set_room_finish(room_id: String, wall_id: String, floor_id: String) -> String:
	if not is_valid_room_key(room_id):
		return "That room name is not valid."
	if wall_id != "" and not FINISH_LIBRARY.has_finish(wall_id, "walls"):
		return "Unknown wall finish '%s'." % wall_id
	if floor_id != "" and not FINISH_LIBRARY.has_finish(floor_id, "floors"):
		return "Unknown floor finish '%s'." % floor_id
	if not _decor_store_writable:
		return "Decoration choices are read-only because the saved file could not be read safely."
	var guard_error: String = _design_write_error()
	if guard_error != "":
		return guard_error
	var next: Dictionary = _room_finishes.duplicate(true)
	if wall_id == "" and floor_id == "":
		next.erase(room_id)
	else:
		next[room_id] = {"wall": wall_id, "floor": floor_id}
	var error: String = _write_document_store(_decor_file, {"schema_version": 1, "rooms": next}, "decoration")
	if error != "":
		return error
	_room_finishes = next
	room_finishes_changed.emit()
	return ""


static func is_valid_room_key(room_id: String) -> bool:
	var pattern: RegEx = RegEx.new()
	pattern.compile("^[a-z][a-z0-9_]{0,31}$")
	return pattern.search(room_id) != null


func _load_room_finishes() -> void:
	_room_finishes = {}
	_decor_store_writable = true
	var primary_exists: bool = FileAccess.file_exists(_decor_file)
	if primary_exists:
		var primary: Dictionary = _read_json_document(_decor_file, "decoration")
		if _is_valid_decor_document(primary):
			_room_finishes = _clean_room_finishes(primary["data"]["rooms"])
			return
	var backup_path: String = _decor_file + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup: Dictionary = _read_json_document(backup_path, "decoration backup")
		if _is_valid_decor_document(backup):
			_room_finishes = _clean_room_finishes(backup["data"]["rooms"])
			# Keep a damaged primary file untouched and do not write over it.
			_decor_store_writable = not primary_exists
			push_warning("Loaded decoration choices from their previous saved copy.")
			return
	if primary_exists:
		_decor_store_writable = false
		push_warning("The decoration file could not be read; rooms keep their original look and the file was left untouched.")


func _is_valid_decor_document(document: Dictionary) -> bool:
	if not bool(document.get("ok", false)):
		return false
	var data: Dictionary = document["data"]
	return (
		(data.get("schema_version", null) is int or data.get("schema_version", null) is float)
		and int(data["schema_version"]) == 1
		and data.get("rooms", null) is Dictionary
	)


## Keeps well-formed entries only. Unknown finish ids are kept (a newer game
## may know them) but are ignored when the villa is painted.
func _clean_room_finishes(rooms: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: Variant in rooms:
		if not key is String or not is_valid_room_key(key) or not rooms[key] is Dictionary:
			continue
		var entry: Dictionary = rooms[key]
		var wall: Variant = entry.get("wall", "")
		var floor_id: Variant = entry.get("floor", "")
		if not wall is String or not floor_id is String:
			continue
		if wall == "" and floor_id == "":
			continue
		result[key] = {"wall": wall, "floor": floor_id}
	return result


# --- Object materials (CustomizableObject) --------------------------------------

## Saved slot choices of one object: slot_id -> material id. Empty when none.
func get_object_materials(object_id: String) -> Dictionary:
	var entry: Dictionary = _object_materials.get(object_id, {})
	return (entry.get("slots", {}) as Dictionary).duplicate()


## Every saved object: object_id -> {"asset_id", "slots", "updated_at"}.
func get_all_object_materials() -> Dictionary:
	return _object_materials.duplicate(true)


## Saves one object's slot choices. An empty slots dictionary forgets the object.
## Returns "" or an error; on error nothing changes.
func set_object_materials(object_id: String, asset_id: String, slots: Dictionary) -> String:
	if not is_valid_object_key(object_id):
		return "That object id is not valid."
	var guard_error: String = _design_write_error()
	if guard_error != "":
		return guard_error
	if asset_id != "" and not is_valid_object_key(asset_id):
		return "That asset id is not valid."
	if slots.size() > MAX_OBJECT_MATERIAL_SLOTS:
		return "Too many material slots for one object."
	var clean_slots: Dictionary = {}
	for slot_id: Variant in slots:
		if not slot_id is String or not is_valid_slot_key(slot_id):
			return "Material slot '%s' is not valid." % str(slot_id)
		var material_id: Variant = slots[slot_id]
		if not material_id is String or not MATERIAL_LIBRARY.has_material(material_id):
			return "Unknown material '%s'." % str(material_id)
		clean_slots[slot_id] = material_id
	if not _object_materials_writable:
		return "Object materials are read-only because the saved file could not be read safely."
	var next: Dictionary = _object_materials.duplicate(true)
	if clean_slots.is_empty():
		next.erase(object_id)
	else:
		next[object_id] = {"asset_id": asset_id, "slots": clean_slots, "updated_at": _utc_timestamp()}
	var error: String = _write_document_store(
		_object_materials_file, {"schema_version": 1, "objects": next}, "object material"
	)
	if error != "":
		return error
	_object_materials = next
	object_materials_changed.emit(object_id)
	return ""


## Object ids look like "villa:sofa" or "sandbox:sofa_a"; asset ids like "sofa_03".
static func is_valid_object_key(key: String) -> bool:
	var pattern: RegEx = RegEx.new()
	pattern.compile("^[a-z0-9][a-z0-9_.:-]{0,63}$")
	return pattern.search(key) != null


static func is_valid_slot_key(key: String) -> bool:
	var pattern: RegEx = RegEx.new()
	pattern.compile("^[a-z0-9_]{1,48}$")
	return pattern.search(key) != null


func _load_object_materials() -> void:
	_object_materials = {}
	_object_materials_writable = true
	var primary_exists: bool = FileAccess.file_exists(_object_materials_file)
	if primary_exists:
		var primary: Dictionary = _read_json_document(_object_materials_file, "object material")
		if _is_valid_object_materials_document(primary):
			_object_materials = _clean_object_materials(primary["data"]["objects"])
			return
	var backup_path: String = _object_materials_file + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup: Dictionary = _read_json_document(backup_path, "object material backup")
		if _is_valid_object_materials_document(backup):
			_object_materials = _clean_object_materials(backup["data"]["objects"])
			# Keep a damaged primary file untouched and do not write over it.
			_object_materials_writable = not primary_exists
			push_warning("Loaded object materials from their previous saved copy.")
			return
	if primary_exists:
		_object_materials_writable = false
		push_warning("The object material file could not be read; objects keep their original look and the file was left untouched.")


func _is_valid_object_materials_document(document: Dictionary) -> bool:
	if not bool(document.get("ok", false)):
		return false
	var data: Dictionary = document["data"]
	return (
		(data.get("schema_version", null) is int or data.get("schema_version", null) is float)
		and int(data["schema_version"]) == 1
		and data.get("objects", null) is Dictionary
	)


## Keeps well-formed entries. Unknown material ids are kept (a newer game may
## know them); objects ignore them when they are shown.
func _clean_object_materials(objects: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: Variant in objects:
		if not key is String or not is_valid_object_key(key) or not objects[key] is Dictionary:
			continue
		var entry: Dictionary = objects[key]
		if not entry.get("slots") is Dictionary:
			continue
		var slots: Dictionary = {}
		for slot_id: Variant in entry["slots"]:
			var material_id: Variant = entry["slots"][slot_id]
			if slot_id is String and is_valid_slot_key(slot_id) and material_id is String and material_id != "":
				slots[slot_id] = material_id
		if slots.is_empty():
			continue
		var asset: Variant = entry.get("asset_id", "")
		var updated: Variant = entry.get("updated_at", "")
		result[key] = {
			"asset_id": asset if asset is String else "",
			"slots": slots,
			"updated_at": updated if updated is String else "",
		}
	return result


# --- Furniture choices (Furnish) ---------------------------------------------------

## The library asset chosen for a furniture place, or "" for its original piece.
func get_furniture_choice(place_id: String) -> String:
	return str((_furniture_choices.get(place_id, {}) as Dictionary).get("asset_id", ""))


## Every chosen place: place_id -> asset_id.
func get_all_furniture_choices() -> Dictionary:
	var result: Dictionary = {}
	for place_id: String in _furniture_choices:
		result[place_id] = str(_furniture_choices[place_id]["asset_id"])
	return result


## Saves several places at once: place_id -> asset_id ("" = back to the original
## piece). Whether a model suits a place is checked by the caller (FurniturePlaces);
## here ids are checked and the asset must exist. Returns "" or an error; on error
## nothing changes.
func set_furniture_choices(changes: Dictionary) -> String:
	if changes.is_empty():
		return ""
	var next: Dictionary = _furniture_choices.duplicate(true)
	var stamp: String = _utc_timestamp()
	for place_id: Variant in changes:
		if not place_id is String or not is_valid_object_key(place_id):
			return "Furniture place '%s' is not valid." % str(place_id)
		var asset_id: Variant = changes[place_id]
		if not asset_id is String:
			return "The model for '%s' is not valid." % place_id
		if asset_id == "":
			next.erase(place_id)
			continue
		if not is_valid_object_key(asset_id) or not ASSET_CATALOG.has_asset(asset_id):
			return "Unknown model '%s'." % asset_id
		next[place_id] = {"asset_id": asset_id, "updated_at": stamp}
	if next.size() > MAX_FURNITURE_PLACES:
		return "Too many furniture places."
	if not _furniture_writable:
		return "Furniture choices are read-only because the saved file could not be read safely."
	var guard_error: String = _design_write_error()
	if guard_error != "":
		return guard_error
	var error: String = _write_document_store(_furniture_file, {"schema_version": 1, "places": next}, "furniture")
	if error != "":
		return error
	_furniture_choices = next
	for place_id: String in changes:
		furniture_choices_changed.emit(place_id)
	return ""


func _design_write_error() -> String:
	return str(design_write_guard.call()) if design_write_guard.is_valid() else ""


func set_furniture_choice(place_id: String, asset_id: String) -> String:
	return set_furniture_choices({place_id: asset_id})


func _load_furniture_choices() -> void:
	_furniture_choices = {}
	_furniture_writable = true
	var primary_exists: bool = FileAccess.file_exists(_furniture_file)
	if primary_exists:
		var primary: Dictionary = _read_json_document(_furniture_file, "furniture")
		if _is_valid_furniture_document(primary):
			_furniture_choices = _clean_furniture_choices(primary["data"]["places"])
			return
	var backup_path: String = _furniture_file + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup: Dictionary = _read_json_document(backup_path, "furniture backup")
		if _is_valid_furniture_document(backup):
			_furniture_choices = _clean_furniture_choices(backup["data"]["places"])
			# Keep a damaged primary file untouched and do not write over it.
			_furniture_writable = not primary_exists
			push_warning("Loaded furniture choices from their previous saved copy.")
			return
	if primary_exists:
		_furniture_writable = false
		push_warning("The furniture file could not be read; every place keeps its original piece and the file was left untouched.")


func _is_valid_furniture_document(document: Dictionary) -> bool:
	if not bool(document.get("ok", false)):
		return false
	var data: Dictionary = document["data"]
	return (
		(data.get("schema_version", null) is int or data.get("schema_version", null) is float)
		and int(data["schema_version"]) == 1
		and data.get("places", null) is Dictionary
	)


## Keeps well-formed entries. Unknown asset ids are kept (a newer game may know
## them); places show their original piece for them.
func _clean_furniture_choices(places: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: Variant in places:
		if not key is String or not is_valid_object_key(key) or not places[key] is Dictionary:
			continue
		var entry: Dictionary = places[key]
		var asset: Variant = entry.get("asset_id", "")
		if not asset is String or not is_valid_object_key(asset):
			continue
		var updated: Variant = entry.get("updated_at", "")
		result[key] = {"asset_id": asset, "updated_at": updated if updated is String else ""}
	return result


# --- Choices sync (Furnish, Decorate, object materials) ---------------------------

const CHOICE_STORES: PackedStringArray = ["furniture", "finishes", "materials"]


## The current choices of one store as plain values for syncing:
## furniture: place_id -> asset_id; finishes: room_id -> {"wall", "floor"};
## materials: object_id -> {"asset_id", "slots"}.
func get_choice_snapshot(store: String) -> Dictionary:
	var result: Dictionary = {}
	match store:
		"furniture":
			for place_id: String in _furniture_choices:
				result[place_id] = str(_furniture_choices[place_id]["asset_id"])
		"finishes":
			for room_id: String in _room_finishes:
				var entry: Dictionary = _room_finishes[room_id]
				result[room_id] = {"wall": str(entry.get("wall", "")), "floor": str(entry.get("floor", ""))}
		"materials":
			for object_id: String in _object_materials:
				var item: Dictionary = _object_materials[object_id]
				result[object_id] = {"asset_id": str(item.get("asset_id", "")), "slots": (item["slots"] as Dictionary).duplicate()}
	return result


## Applies choices that came from the partner's computer: key -> value, where
## null means back to the original. Malformed values are skipped; unknown model
## or material ids are kept like any saved choice (a newer game may know them).
## One write per store. Returns "" or an error; on error nothing changes.
func apply_remote_choices(store: String, changes: Dictionary) -> String:
	if changes.is_empty():
		return ""
	match store:
		"furniture":
			if not _furniture_writable:
				return "Furniture choices are read-only because the saved file could not be read safely."
			var places: Dictionary = _furniture_choices.duplicate(true)
			var stamp: String = _utc_timestamp()
			var touched: Array[String] = []
			for key: Variant in changes:
				if not key is String or not is_valid_object_key(key):
					continue
				var value: Variant = changes[key]
				if value == null or (value is String and value == ""):
					places.erase(key)
				elif value is String and is_valid_object_key(value):
					places[key] = {"asset_id": value, "updated_at": stamp}
				else:
					continue
				touched.append(key)
			if places.size() > MAX_FURNITURE_PLACES:
				return "Too many furniture places."
			var error: String = _write_document_store(_furniture_file, {"schema_version": 1, "places": places}, "furniture")
			if error != "":
				return error
			_furniture_choices = places
			for key: String in touched:
				furniture_choices_changed.emit(key)
		"finishes":
			if not _decor_store_writable:
				return "Decoration choices are read-only because the saved file could not be read safely."
			var rooms: Dictionary = _room_finishes.duplicate(true)
			for key: Variant in changes:
				if not key is String or not is_valid_room_key(key):
					continue
				var value: Variant = changes[key]
				if value == null:
					rooms.erase(key)
				elif value is Dictionary:
					var cleaned: Dictionary = _clean_room_finishes({key: value})
					if cleaned.has(key):
						rooms[key] = cleaned[key]
					else:
						rooms.erase(key)
			var finish_error: String = _write_document_store(_decor_file, {"schema_version": 1, "rooms": rooms}, "decoration")
			if finish_error != "":
				return finish_error
			_room_finishes = rooms
			room_finishes_changed.emit()
		"materials":
			if not _object_materials_writable:
				return "Object materials are read-only because the saved file could not be read safely."
			var objects: Dictionary = _object_materials.duplicate(true)
			var changed_objects: Array[String] = []
			for key: Variant in changes:
				if not key is String or not is_valid_object_key(key):
					continue
				var value: Variant = changes[key]
				if value == null:
					objects.erase(key)
				elif value is Dictionary:
					var entry: Dictionary = (value as Dictionary).duplicate()
					entry["updated_at"] = _utc_timestamp()
					var cleaned_objects: Dictionary = _clean_object_materials({key: entry})
					if cleaned_objects.has(key):
						objects[key] = cleaned_objects[key]
					else:
						objects.erase(key)
				else:
					continue
				changed_objects.append(key)
			var material_error: String = _write_document_store(
				_object_materials_file, {"schema_version": 1, "objects": objects}, "object material"
			)
			if material_error != "":
				return material_error
			_object_materials = objects
			for key: String in changed_objects:
				object_materials_changed.emit(key)
		_:
			return "Unknown kind of choice '%s'." % store
	return ""
