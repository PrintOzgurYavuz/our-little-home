extends RefCounted
class_name WardrobeCatalogue
## The clothes in the wardrobe: every garment the creator models have
## (CharacterLook) in many colourways, sorted into categories. Each item says
## which slot it fills and what it sets on a look; wear() puts it on and takes
## off whatever cannot be worn with it, takes_off() names those things first
## so the wardrobe can show them, and parts() says which meshes and body
## surfaces show the garment on its own (the catalogue's pictures).
##
## Slots: top, bottom, dress (top and bottom together), outer, hat, scarf,
## shoes, eyes, hands. Items of one slot replace each other. Across slots:
## a dress takes off the top style and the bottom; a scarf and a turtleneck
## do not go together; a tie would vanish under a closed jacket or coat.

const CATEGORIES: PackedStringArray = ["tops", "bottoms", "dresses", "outerwear", "hats", "scarves", "shoes", "extras"]
const CATEGORY_LABELS: Dictionary = {
	"tops": "Tops", "bottoms": "Bottoms", "dresses": "Dresses", "outerwear": "Coats",
	"hats": "Hats", "scarves": "Scarves", "shoes": "Shoes", "extras": "Extras",
}

## Named colours of the catalogue.
const COLOURS: Dictionary = {
	"cream": "#f2efe8", "white": "#f7f5f0", "sand": "#eddec2", "camel": "#c9a878", "straw": "#e3c98f",
	"brown": "#8c664c", "chocolate": "#4c3629", "black": "#1f1f24", "charcoal": "#2b2b30", "grey": "#6d6d73",
	"navy": "#2f3f5c", "denim": "#3f5f86", "blue": "#4c73b2", "sky": "#9eb8db", "teal": "#338f8f",
	"sage": "#8ca58f", "olive": "#61664c", "forest": "#2f6b45", "mustard": "#edb240", "rust": "#c76b4c",
	"red": "#b23a3a", "burgundy": "#7a2633", "rose": "#cc8085", "pink": "#e8a0b0", "plum": "#6e3f7e",
	"lavender": "#a99bd1",
}
const COLOUR_NAMES: Dictionary = {
	"cream": "Cream", "white": "White", "sand": "Sand", "camel": "Camel", "straw": "Straw",
	"brown": "Brown", "chocolate": "Chocolate", "black": "Black", "charcoal": "Charcoal", "grey": "Grey",
	"navy": "Navy", "denim": "Denim", "blue": "Blue", "sky": "Sky blue", "teal": "Teal",
	"sage": "Sage", "olive": "Olive", "forest": "Forest green", "mustard": "Mustard", "rust": "Rust",
	"red": "Red", "burgundy": "Burgundy", "rose": "Rose", "pink": "Pink", "plum": "Plum",
	"lavender": "Lavender",
}

## Notes shown on items that do not go with something, whatever is worn.
const NOTES: Dictionary = {
	"turtleneck": "Not with a scarf",
	"shirt_tie": "Not under a jacket or coat",
	"dress": "Instead of a top and bottom",
	"scarf": "Not with a turtleneck",
}

static var _items: Array[Dictionary] = []
static var _by_id: Dictionary = {}


static func items() -> Array[Dictionary]:
	if _items.is_empty():
		_build()
	return _items


static func items_in(category: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item: Dictionary in items():
		if str(item["category"]) == category:
			result.append(item)
	return result


static func find(id: String) -> Dictionary:
	items()
	return _by_id.get(id, {})


# --- Wearing -------------------------------------------------------------------------

## The look with `item` worn, and anything that cannot go with it taken off.
static func wear(look: Dictionary, item: Dictionary) -> Dictionary:
	var next: Dictionary = CharacterLook.clean(look)
	var colours: Dictionary = next["colours"]
	for key: String in (item.get("colours", {}) as Dictionary):
		colours[key] = str(item["colours"][key])
	var value: String = str(item.get("value", ""))
	match str(item["slot"]):
		"top":
			if CharacterLook.DRESSES.has(str(next["outfit"])):
				next["outfit"] = "skirt" if str(next["frame"]) == "woman" else "trousers"
			next["top"] = value
			if value == "turtleneck":
				next["scarf"] = false
			if value == "shirt_tie" and _closed_outer(str(next["outer"])):
				next["outer"] = "none"
		"bottom":
			next["outfit"] = value
		"dress":
			next["outfit"] = value
			next["top"] = "jumper"
		"outer":
			next["outer"] = value
			if _closed_outer(value) and str(next["top"]) == "shirt_tie":
				next["top"] = "shirt"
		"hat":
			next["hat"] = value
		"scarf":
			next["scarf"] = value != "none"
			next["scarf_stripes"] = value == "striped"
			if value != "none" and str(next["top"]) == "turtleneck":
				next["top"] = "jumper"
		"shoes":
			next["boots"] = value == "boots"
		"eyes":
			next["glasses"] = value != "none"
			next["sunglasses"] = value == "sun"
		"hands":
			next["mittens"] = value != "none"
	return CharacterLook.clean(next)


## What wearing `item` would take off from other slots (names to show), or
## nothing when it goes with everything worn now.
static func takes_off(look: Dictionary, item: Dictionary) -> PackedStringArray:
	var result: PackedStringArray = []
	if is_worn(look, item):
		return result
	var value: String = str(item.get("value", ""))
	var outfit: String = str(look["outfit"])
	var top: String = str(look["top"])
	match str(item["slot"]):
		"top":
			if CharacterLook.DRESSES.has(outfit):
				result.append(str(CharacterLook.OUTFIT_LABELS[outfit]))
			if value == "turtleneck" and look["scarf"]:
				result.append("Scarf")
			if value == "shirt_tie" and _closed_outer(str(look["outer"])):
				result.append(str(CharacterLook.OUTER_LABELS[look["outer"]]))
		"bottom":
			if CharacterLook.DRESSES.has(outfit):
				result.append(str(CharacterLook.OUTFIT_LABELS[outfit]))
		"dress":
			if top != "jumper":
				result.append(str(CharacterLook.TOP_LABELS[top]))
			if not CharacterLook.DRESSES.has(outfit):
				result.append(str(CharacterLook.OUTFIT_LABELS[outfit]))
		"outer":
			if _closed_outer(value) and top == "shirt_tie":
				result.append("Tie")
		"scarf":
			if value != "none" and top == "turtleneck":
				result.append("Turtleneck")
	return result


static func is_worn(look: Dictionary, item: Dictionary) -> bool:
	var colours: Dictionary = look["colours"]
	for key: String in (item.get("colours", {}) as Dictionary):
		if str(colours.get(key, "")).to_lower() != str(item["colours"][key]).to_lower():
			return false
	var value: String = str(item.get("value", ""))
	match str(item["slot"]):
		"top":
			return str(look["top"]) == value and not CharacterLook.DRESSES.has(str(look["outfit"]))
		"bottom", "dress":
			return str(look["outfit"]) == value
		"outer":
			return str(look["outer"]) == value
		"hat":
			return str(look["hat"]) == value
		"scarf":
			if value == "none":
				return not look["scarf"]
			return look["scarf"] and bool(look["scarf_stripes"]) == (value == "striped")
		"shoes":
			return bool(look["boots"]) == (value == "boots")
		"eyes":
			if value == "none":
				return not look["glasses"]
			return look["glasses"] and bool(look["sunglasses"]) == (value == "sun")
		"hands":
			return bool(look["mittens"]) == (value != "none")
	return false


## The meshes and body surfaces that show `item` on its own.
static func parts(item: Dictionary) -> Dictionary:
	var meshes: Array[String] = []
	var surfaces: Array[String] = []
	var value: String = str(item.get("value", ""))
	match str(item["slot"]):
		"top":
			surfaces.assign(["top", "top_dark"])
			meshes.assign(CharacterLook.TOP_MESHES.get(value, []))
		"bottom":
			if value == "trousers":
				surfaces.assign(["legs", "shins", "bottom"])
				meshes.append("TrousersHem")
			elif value == "shorts":
				surfaces.assign(["legs", "bottom"])
				meshes.append("TrousersHem")
			else:
				meshes.append(str(CharacterLook.SKIRT_MESHES[value]))
		"dress":
			surfaces.assign(["top", "top_dark"])
			meshes.append(str(CharacterLook.SKIRT_MESHES[value]))
		"outer":
			if value != "none":
				meshes.append(value.capitalize())
		"hat":
			if value != "none":
				meshes.append("Hat_" + value)
		"scarf":
			if value != "none":
				meshes.append("Scarf")
		"shoes":
			surfaces.append("shoes")
			if value == "boots":
				meshes.append("Boots")
		"eyes":
			if value != "none":
				meshes.append("Glasses")
		"hands":
			if value != "none":
				meshes.append("Mittens")
	return {"meshes": meshes, "surfaces": surfaces}


static func _closed_outer(outer: String) -> bool:
	return outer == "jacket" or outer == "coat"


# --- The list ------------------------------------------------------------------------

static func _build() -> void:
	_items.clear()
	_by_id.clear()
	# Tops.
	for colour: String in ["cream", "red", "forest", "navy", "mustard", "rose", "grey", "teal", "plum"]:
		_add("tops", "top", "jumper", "%s jumper" % _name(colour), {"top": colour})
	for pair: Array in [["navy", "cream"], ["cream", "red"], ["teal", "mustard"], ["white", "blue"], ["black", "white"]]:
		_add("tops", "top", "stripes", "%s and %s stripes" % [_name(pair[0]), _name(pair[1]).to_lower()], {"top": pair[0], "accent": pair[1]})
	for pair: Array in [["red", "forest"], ["forest", "red"], ["navy", "red"], ["cream", "burgundy"]]:
		_add("tops", "top", "festive", "%s Christmas jumper" % _name(pair[0]), {"top": pair[0], "accent": pair[1]})
	for colour: String in ["black", "cream", "burgundy", "camel"]:
		_add("tops", "top", "turtleneck", "%s turtleneck" % _name(colour), {"top": colour})
	for colour: String in ["grey", "sky", "lavender", "sage", "mustard"]:
		_add("tops", "top", "sweatshirt", "%s sweatshirt" % _name(colour), {"top": colour})
	for colour: String in ["white", "sky", "pink"]:
		_add("tops", "top", "shirt", "%s shirt" % _name(colour), {"top": colour})
	for pair: Array in [["white", "navy"], ["sky", "burgundy"], ["white", "red"]]:
		_add("tops", "top", "shirt_tie", "%s shirt, %s tie" % [_name(pair[0]), _name(pair[1]).to_lower()], {"top": pair[0], "accent": pair[1]})
	# Bottoms.
	for colour: String in ["denim", "black", "camel", "navy", "grey", "olive", "brown"]:
		_add("bottoms", "bottom", "trousers", "%s trousers" % _name(colour), {"bottom": colour})
	for colour: String in ["denim", "sand", "navy", "olive"]:
		_add("bottoms", "bottom", "shorts", "%s shorts" % _name(colour), {"bottom": colour})
	for colour: String in ["navy", "black", "rose", "denim", "camel"]:
		_add("bottoms", "bottom", "skirt", "%s skirt" % _name(colour), {"bottom": colour})
	for colour: String in ["burgundy", "grey", "navy", "forest"]:
		_add("bottoms", "bottom", "pleated", "%s pleated skirt" % _name(colour), {"bottom": colour})
	for colour: String in ["sage", "plum", "rust", "charcoal"]:
		_add("bottoms", "bottom", "long_skirt", "%s long skirt" % _name(colour), {"bottom": colour})
	# Dresses (the top's colour).
	for colour: String in ["red", "navy", "rose", "teal", "mustard", "black"]:
		_add("dresses", "dress", "dress", "%s dress" % _name(colour), {"top": colour})
	for colour: String in ["burgundy", "forest", "sky", "plum", "cream"]:
		_add("dresses", "dress", "long_dress", "%s long dress" % _name(colour), {"top": colour})
	# Coats, jackets and vests.
	_add("outerwear", "outer", "none", "Nothing over", {})
	for colour: String in ["olive", "black", "denim", "camel", "red"]:
		_add("outerwear", "outer", "jacket", "%s jacket" % _name(colour), {"jacket": colour})
	for colour: String in ["camel", "charcoal", "navy", "red", "burgundy", "cream"]:
		_add("outerwear", "outer", "coat", "%s coat" % _name(colour), {"jacket": colour})
	for colour: String in ["red", "navy", "black", "mustard", "forest"]:
		_add("outerwear", "outer", "vest", "%s vest" % _name(colour), {"jacket": colour})
	# Hats.
	_add("hats", "hat", "none", "No hat", {})
	for colour: String in ["red", "mustard", "navy", "pink", "grey"]:
		_add("hats", "hat", "beanie", "%s beanie" % _name(colour), {"hat": colour})
	for colour: String in ["navy", "red", "black", "sky"]:
		_add("hats", "hat", "cap", "%s cap" % _name(colour), {"hat": colour})
	_add("hats", "hat", "santa", "Santa hat", {"hat": "red"})
	for colour: String in ["red", "black", "navy", "camel"]:
		_add("hats", "hat", "beret", "%s beret" % _name(colour), {"hat": colour})
	for colour: String in ["straw", "cream", "rose"]:
		_add("hats", "hat", "sunhat", "%s sun hat" % _name(colour), {"hat": colour})
	for colour: String in ["pink", "white", "red"]:
		_add("hats", "hat", "earmuffs", "%s earmuffs" % _name(colour), {"hat": colour})
	# Scarves.
	_add("scarves", "scarf", "none", "No scarf", {})
	for colour: String in ["red", "navy", "forest"]:
		_add("scarves", "scarf", "striped", "%s striped scarf" % _name(colour), {"scarf": colour})
	for colour: String in ["mustard", "grey", "burgundy", "cream"]:
		_add("scarves", "scarf", "plain", "%s scarf" % _name(colour), {"scarf": colour})
	# Shoes and boots.
	for colour: String in ["brown", "black", "white", "red", "navy"]:
		_add("shoes", "shoes", "shoes", "%s shoes" % _name(colour), {"shoes": colour})
	for colour: String in ["brown", "black", "camel", "burgundy"]:
		_add("shoes", "shoes", "boots", "%s boots" % _name(colour), {"shoes": colour})
	# Glasses and mittens.
	_add("extras", "eyes", "none", "No glasses", {})
	_add("extras", "eyes", "clear", "Round glasses", {})
	_add("extras", "eyes", "sun", "Sunglasses", {})
	_add("extras", "hands", "none", "No mittens", {})
	for colour: String in ["red", "cream", "forest", "navy"]:
		_add("extras", "hands", "mittens", "%s mittens" % _name(colour), {"gloves": colour})


static func _add(category: String, slot: String, value: String, title: String, colours: Dictionary) -> void:
	var hexes: Dictionary = {}
	for key: String in colours:
		hexes[key] = str(COLOURS[colours[key]])
	var id: String = "%s_%s" % [slot, value]
	for key: String in colours:
		id += "_" + str(colours[key])
	var item: Dictionary = {"id": id, "category": category, "slot": slot, "value": value, "name": title, "colours": hexes}
	var note_key: String = "dress" if slot == "dress" else ("scarf" if slot == "scarf" and value != "none" else value)
	if NOTES.has(note_key):
		item["note"] = NOTES[note_key]
	_items.append(item)
	_by_id[id] = item


static func _name(colour: String) -> String:
	return str(COLOUR_NAMES.get(colour, colour.capitalize()))
