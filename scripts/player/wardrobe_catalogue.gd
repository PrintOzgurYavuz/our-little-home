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
## neck (choker, chain, bandana), shoes, eyes, hands, and set: a whole style
## (lumberjack, suit, gothic...) that wears several items at once. Items of
## one slot replace each other. Across slots: a dress takes off the top style
## and the bottom; nothing goes round the neck over a turtleneck; a scarf and
## a necklace or bandana take the same place; a tie or bow tie would vanish
## under a closed jacket, the overall bib or a chain.

const CATEGORIES: PackedStringArray = ["styles", "tops", "bottoms", "dresses", "outerwear", "hats", "scarves", "shoes", "extras"]
const CATEGORY_LABELS: Dictionary = {
	"styles": "Complete styles", "tops": "Tops", "bottoms": "Bottoms", "dresses": "Dresses", "outerwear": "Outerwear",
	"hats": "Headwear", "scarves": "Neckwear", "shoes": "Shoes", "extras": "Accessories", "hair": "Hair",
}
## What the wardrobe screen lists, in order ("hair" is the wearer's own
## hair and beard, not a garment).
const SHOP_CATEGORIES: PackedStringArray = ["styles", "tops", "bottoms", "dresses", "outerwear", "shoes", "hats", "scarves", "extras", "hair"]

## Garments: one entry per design, whatever its colour. Each has the slot it
## fills, its variants (pattern or finish: the look value each one sets, and
## who it is for when that differs), the colour keys it takes (the first is
## its main colour, a second its trim, stripes or tie), a subcategory, a
## short description, and who wears it: "woman", "man" or "both" (the
## wardrobe shows a feminine character only "woman" and "both" garments,
## a masculine one only "man" and "both"). The colourways in items() are its
## ready-made colours; any catalogue colour can be chosen.
const GARMENTS: Array = [
	{"id": "knit_jumper", "category": "tops", "sub": "Knitwear", "slot": "top", "name": "Knit jumper", "about": "A soft crew-neck jumper.", "for": "both", "keys": ["top", "accent"],
		"variants": [["jumper", "Plain"], ["stripes", "Breton stripes"], ["festive", "Christmas band"]]},
	{"id": "turtleneck", "category": "tops", "sub": "Knitwear", "slot": "top", "name": "Turtleneck", "about": "A fine knit with a rolled neck.", "for": "both", "keys": ["top"], "variants": [["turtleneck", "Plain"]]},
	{"id": "sweatshirt", "category": "tops", "sub": "Sweats", "slot": "top", "name": "Sweatshirt", "about": "Loopback cotton with ribbed cuffs.", "for": "both", "keys": ["top"], "variants": [["sweatshirt", "Plain"]]},
	{"id": "hoodie", "category": "tops", "sub": "Sweats", "slot": "top", "name": "Hoodie", "about": "A pullover hoodie with a deep hood.", "for": "both", "keys": ["top"], "variants": [["hoodie", "Plain"]]},
	{"id": "track_top", "category": "tops", "sub": "Sweats", "slot": "top", "name": "Track top", "about": "A zip-up with stripes down the sleeves.", "for": "both", "keys": ["top", "accent"], "variants": [["track", "Striped"]]},
	{"id": "shirt", "category": "tops", "sub": "Shirts", "slot": "top", "name": "Button-up shirt", "about": "A crisp collared shirt; open, with a tie or a bow tie.", "for": "both", "keys": ["top", "accent"],
		"variants": [["shirt", "Open collar"], ["shirt_tie", "With a tie", "man"], ["shirt_bow", "With a bow tie", "man"]]},
	{"id": "flannel", "category": "tops", "sub": "Shirts", "slot": "top", "name": "Flannel shirt", "about": "A brushed check shirt.", "for": "both", "keys": ["top", "accent"], "variants": [["flannel", "Check"]]},
	{"id": "corset_top", "category": "tops", "sub": "Fitted", "slot": "top", "name": "Corset top", "about": "A blouse under a laced corset.", "for": "woman", "keys": ["top", "accent"], "variants": [["corset", "Laced"]]},
	{"id": "trousers", "category": "bottoms", "sub": "Trousers", "slot": "bottom", "name": "Straight trousers", "about": "Straight-leg trousers; denim, chino or wool by colour.", "for": "both", "keys": ["bottom"], "variants": [["trousers", "Straight"]]},
	{"id": "joggers", "category": "bottoms", "sub": "Trousers", "slot": "bottom", "name": "Joggers", "about": "Cuffed joggers with a side stripe.", "for": "both", "keys": ["bottom"], "variants": [["joggers", "Striped"]]},
	{"id": "overalls", "category": "bottoms", "sub": "Trousers", "slot": "bottom", "name": "Overalls", "about": "Bib overalls with brass buckles.", "for": "both", "keys": ["bottom"], "variants": [["overalls", "Bib"]]},
	{"id": "shorts", "category": "bottoms", "sub": "Shorts", "slot": "bottom", "name": "Shorts", "about": "Knee-length shorts.", "for": "both", "keys": ["bottom"], "variants": [["shorts", "Plain"]]},
	{"id": "skirt", "category": "bottoms", "sub": "Skirts", "slot": "bottom", "name": "A-line skirt", "about": "A short A-line skirt.", "for": "woman", "keys": ["bottom"], "variants": [["skirt", "A-line"]]},
	{"id": "pleated_skirt", "category": "bottoms", "sub": "Skirts", "slot": "bottom", "name": "Pleated skirt", "about": "Knife pleats all round.", "for": "woman", "keys": ["bottom"], "variants": [["pleated", "Pleated"]]},
	{"id": "long_skirt", "category": "bottoms", "sub": "Skirts", "slot": "bottom", "name": "Long skirt", "about": "A flowing ankle-length skirt.", "for": "woman", "keys": ["bottom"], "variants": [["long_skirt", "Long"]]},
	{"id": "dress", "category": "dresses", "sub": "Day", "slot": "dress", "name": "Day dress", "about": "A knee-length dress.", "for": "woman", "keys": ["top"], "variants": [["dress", "Knee length"]]},
	{"id": "long_dress", "category": "dresses", "sub": "Evening", "slot": "dress", "name": "Long dress", "about": "A long dress to the ankles.", "for": "woman", "keys": ["top"], "variants": [["long_dress", "Full length"]]},
	{"id": "field_jacket", "category": "outerwear", "sub": "Jackets", "slot": "outer", "name": "Field jacket", "about": "A cotton jacket, zipped up.", "for": "both", "keys": ["jacket"], "variants": [["jacket", "Zipped"]]},
	{"id": "biker", "category": "outerwear", "sub": "Jackets", "slot": "outer", "name": "Biker jacket", "about": "Leather with an asymmetric zip.", "for": "both", "keys": ["jacket"], "variants": [["biker", "Leather"]]},
	{"id": "denim_jacket", "category": "outerwear", "sub": "Jackets", "slot": "outer", "name": "Denim jacket", "about": "A classic trucker jacket.", "for": "both", "keys": ["jacket"], "variants": [["denim", "Denim"]]},
	{"id": "puffer", "category": "outerwear", "sub": "Jackets", "slot": "outer", "name": "Puffer", "about": "A quilted down jacket.", "for": "both", "keys": ["jacket"], "variants": [["puffer", "Quilted"]]},
	{"id": "coat", "category": "outerwear", "sub": "Coats", "slot": "outer", "name": "Wool coat", "about": "A long wool overcoat.", "for": "both", "keys": ["jacket"], "variants": [["coat", "Wool"]]},
	{"id": "blazer", "category": "outerwear", "sub": "Tailored", "slot": "outer", "name": "Blazer", "about": "A single-breasted blazer.", "for": "both", "keys": ["jacket"], "variants": [["blazer", "Tailored"]]},
	{"id": "vest", "category": "outerwear", "sub": "Tailored", "slot": "outer", "name": "Vest", "about": "An open quilted vest.", "for": "both", "keys": ["jacket"], "variants": [["vest", "Quilted"]]},
	{"id": "cardigan", "category": "outerwear", "sub": "Knit", "slot": "outer", "name": "Cardigan", "about": "A buttoned knit cardigan.", "for": "both", "keys": ["jacket"], "variants": [["cardigan", "Knit"]]},
	{"id": "shoes", "category": "shoes", "sub": "Shoes", "slot": "shoes", "name": "Leather shoes", "about": "Polished lace-ups.", "for": "both", "keys": ["shoes"], "variants": [["shoes", "Lace-up"]]},
	{"id": "sneakers", "category": "shoes", "sub": "Sneakers", "slot": "shoes", "name": "Sneakers", "about": "Canvas sneakers on white soles.", "for": "both", "keys": ["shoes"], "variants": [["sneakers", "Low"]]},
	{"id": "boots", "category": "shoes", "sub": "Boots", "slot": "shoes", "name": "Ankle boots", "about": "Leather boots to the ankle.", "for": "both", "keys": ["shoes"], "variants": [["boots", "Leather"]]},
	{"id": "platforms", "category": "shoes", "sub": "Boots", "slot": "shoes", "name": "Platform boots", "about": "Boots on chunky platform soles.", "for": "woman", "keys": ["shoes"], "variants": [["platforms", "Platform"]]},
	{"id": "beanie", "category": "hats", "sub": "Warm", "slot": "hat", "name": "Beanie", "about": "A rib knit with a pompom.", "for": "both", "keys": ["hat"], "variants": [["beanie", "Pompom"]]},
	{"id": "earmuffs", "category": "hats", "sub": "Warm", "slot": "hat", "name": "Earmuffs", "about": "Fluffy muffs on a band.", "for": "woman", "keys": ["hat"], "variants": [["earmuffs", "Fluffy"]]},
	{"id": "cap", "category": "hats", "sub": "Casual", "slot": "hat", "name": "Baseball cap", "about": "A six-panel cap.", "for": "both", "keys": ["hat"], "variants": [["cap", "Curved peak"]]},
	{"id": "bucket", "category": "hats", "sub": "Casual", "slot": "hat", "name": "Bucket hat", "about": "A soft cotton bucket hat.", "for": "both", "keys": ["hat"], "variants": [["bucket", "Cotton"]]},
	{"id": "headband", "category": "hats", "sub": "Casual", "slot": "hat", "name": "Headband", "about": "A sporty towelling band.", "for": "both", "keys": ["hat"], "variants": [["headband", "Towelling"]]},
	{"id": "sunhat", "category": "hats", "sub": "Casual", "slot": "hat", "name": "Sun hat", "about": "A wide brim for summer.", "for": "woman", "keys": ["hat"], "variants": [["sunhat", "Wide brim"]]},
	{"id": "fedora", "category": "hats", "sub": "Smart", "slot": "hat", "name": "Fedora", "about": "A felt fedora with a band.", "for": "both", "keys": ["hat"], "variants": [["fedora", "Felt"]]},
	{"id": "beret", "category": "hats", "sub": "Smart", "slot": "hat", "name": "Beret", "about": "A wool beret, worn to one side.", "for": "woman", "keys": ["hat"], "variants": [["beret", "Wool"]]},
	{"id": "flatcap", "category": "hats", "sub": "Smart", "slot": "hat", "name": "Flat cap", "about": "A tweed flat cap.", "for": "man", "keys": ["hat"], "variants": [["flatcap", "Tweed"]]},
	{"id": "cowboy", "category": "hats", "sub": "Smart", "slot": "hat", "name": "Cowboy hat", "about": "A western hat with a pinched crown.", "for": "both", "keys": ["hat"], "variants": [["cowboy", "Western"]]},
	{"id": "santa", "category": "hats", "sub": "Festive", "slot": "hat", "name": "Santa hat", "about": "For Christmas.", "for": "both", "keys": [], "variants": [["santa", "Classic"]], "fixed": {"hat": "red"}},
	{"id": "scarf", "category": "scarves", "sub": "Scarves", "slot": "scarf", "name": "Knit scarf", "about": "A long knit scarf, plain or striped.", "for": "both", "keys": ["scarf"], "variants": [["plain", "Plain"], ["striped", "Striped"]]},
	{"id": "choker", "category": "scarves", "sub": "Necklaces", "slot": "neck", "name": "Choker", "about": "A velvet choker.", "for": "woman", "keys": ["scarf"], "variants": [["choker", "Velvet"]]},
	{"id": "chain", "category": "scarves", "sub": "Necklaces", "slot": "neck", "name": "Gold chain", "about": "A heavy curb chain.", "for": "man", "keys": [], "variants": [["chain", "Gold"]]},
	{"id": "bandana", "category": "scarves", "sub": "Necklaces", "slot": "neck", "name": "Bandana", "about": "A cotton bandana tied at the neck.", "for": "both", "keys": ["scarf"], "variants": [["bandana", "Paisley"]]},
	{"id": "glasses", "category": "extras", "sub": "Glasses", "slot": "eyes", "name": "Glasses", "about": "Round frames, clear or dark.", "for": "both", "keys": [], "variants": [["clear", "Clear lenses"], ["sun", "Sunglasses"]]},
	{"id": "mittens", "category": "extras", "sub": "Gloves", "slot": "hands", "name": "Mittens", "about": "Warm knitted mittens.", "for": "both", "keys": ["gloves"], "variants": [["mittens", "Knit"]]},
]
## Slots that can be left empty, and what wears "nothing" there.
const EMPTY_VALUE: Dictionary = {"outer": "none", "hat": "none", "scarf": "none", "neck": "none", "eyes": "none", "hands": "none"}
## Hair styles by who wears them (the wardrobe's Hair section).
const HAIR_FOR: Dictionary = {
	"long": "woman", "wavy": "both", "bob": "woman", "braid": "woman", "afro": "both",
	"coily": "both", "quiff": "man", "side": "man", "short": "man", "none": "both",
	"long_layers": "woman", "lob": "woman", "pixie": "woman", "curly_long": "woman", "ponytail": "woman", "bun": "woman",
	"buzz": "man", "crew": "man", "undercut": "man", "slick_back": "man", "man_bun": "man", "curly_top": "man",
}

## Named colours of the catalogue.
const COLOURS: Dictionary = {
	"cream": "#f2efe8", "white": "#f7f5f0", "sand": "#eddec2", "camel": "#c9a878", "straw": "#e3c98f",
	"brown": "#8c664c", "chocolate": "#4c3629", "black": "#1f1f24", "charcoal": "#2b2b30", "grey": "#6d6d73",
	"navy": "#2f3f5c", "denim": "#3f5f86", "blue": "#4c73b2", "sky": "#9eb8db", "teal": "#338f8f",
	"sage": "#8ca58f", "olive": "#61664c", "forest": "#2f6b45", "mustard": "#edb240", "rust": "#c76b4c",
	"red": "#b23a3a", "burgundy": "#7a2633", "rose": "#cc8085", "pink": "#e8a0b0", "plum": "#6e3f7e",
	"lavender": "#a99bd1", "khaki": "#a89b6c", "silver": "#b8bcc4",
}
const COLOUR_NAMES: Dictionary = {
	"cream": "Cream", "white": "White", "sand": "Sand", "camel": "Camel", "straw": "Straw",
	"brown": "Brown", "chocolate": "Chocolate", "black": "Black", "charcoal": "Charcoal", "grey": "Grey",
	"navy": "Navy", "denim": "Denim", "blue": "Blue", "sky": "Sky blue", "teal": "Teal",
	"sage": "Sage", "olive": "Olive", "forest": "Forest green", "mustard": "Mustard", "rust": "Rust",
	"red": "Red", "burgundy": "Burgundy", "rose": "Rose", "pink": "Pink", "plum": "Plum",
	"lavender": "Lavender", "khaki": "Khaki", "silver": "Silver",
}

## Notes shown on items that do not go with something, whatever is worn.
const NOTES: Dictionary = {
	"turtleneck": "Not with a scarf or necklace",
	"shirt_tie": "Not under a closed jacket",
	"shirt_bow": "Not under a closed jacket",
	"dress": "Instead of a top and bottom",
	"scarf": "Not with a turtleneck",
	"neck": "Not with a scarf or turtleneck",
	"set": "Several pieces at once",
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
		"set":
			# A style starts from its own pieces: what it does not name comes
			# off (glasses stay, they are the wearer's own).
			next["outer"] = "none"
			next["hat"] = "none"
			next["scarf"] = false
			next["neckwear"] = "none"
			next["mittens"] = false
			next["sunglasses"] = false
			for id: Variant in (item.get("items", []) as Array):
				var part: Dictionary = find(str(id))
				if not part.is_empty():
					next = wear(next, part)
			return next
		"top":
			if CharacterLook.DRESSES.has(str(next["outfit"])):
				next["outfit"] = "skirt" if str(next["frame"]) == "woman" else "trousers"
			next["top"] = value
			if value == "turtleneck":
				next["scarf"] = false
				next["neckwear"] = "none"
			if CharacterLook.TIED_TOPS.has(value):
				if _closed_outer(str(next["outer"])):
					next["outer"] = "none"
				if str(next["outfit"]) == "overalls":
					next["outfit"] = "trousers"
				if str(next["neckwear"]) == "chain":
					next["neckwear"] = "none"
		"bottom":
			next["outfit"] = value
			if value == "overalls" and CharacterLook.TIED_TOPS.has(str(next["top"])):
				next["top"] = "shirt"
		"dress":
			next["outfit"] = value
			next["top"] = "jumper"
		"outer":
			next["outer"] = value
			if _closed_outer(value) and CharacterLook.TIED_TOPS.has(str(next["top"])):
				next["top"] = "shirt"
		"hat":
			next["hat"] = value
		"scarf":
			next["scarf"] = value != "none"
			next["scarf_stripes"] = value == "striped"
			if value != "none":
				next["neckwear"] = "none"
				if str(next["top"]) == "turtleneck":
					next["top"] = "jumper"
		"neck":
			next["neckwear"] = value
			if value != "none":
				next["scarf"] = false
				if str(next["top"]) == "turtleneck":
					next["top"] = "jumper"
				if value == "chain" and CharacterLook.TIED_TOPS.has(str(next["top"])):
					next["top"] = "shirt"
		"shoes":
			next["boots"] = value == "boots" or value == "platforms"
			next["soles"] = "sneaker" if value == "sneakers" else ("platform" if value == "platforms" else "none")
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
			if value == "turtleneck" and str(look["neckwear"]) != "none":
				result.append(str(CharacterLook.NECKWEAR_LABELS[look["neckwear"]]))
			if CharacterLook.TIED_TOPS.has(value):
				if _closed_outer(str(look["outer"])):
					result.append(str(CharacterLook.OUTER_LABELS[look["outer"]]))
				if outfit == "overalls":
					result.append("Overalls")
				if str(look["neckwear"]) == "chain":
					result.append("Chain")
		"bottom":
			if CharacterLook.DRESSES.has(outfit):
				result.append(str(CharacterLook.OUTFIT_LABELS[outfit]))
			if value == "overalls" and CharacterLook.TIED_TOPS.has(top):
				result.append(str(CharacterLook.TIED_TOPS[top]))
		"dress":
			if top != "jumper":
				result.append(str(CharacterLook.TOP_LABELS[top]))
			if not CharacterLook.DRESSES.has(outfit):
				result.append(str(CharacterLook.OUTFIT_LABELS[outfit]))
		"outer":
			if _closed_outer(value) and CharacterLook.TIED_TOPS.has(top):
				result.append(str(CharacterLook.TIED_TOPS[top]))
		"scarf":
			if value != "none" and top == "turtleneck":
				result.append("Turtleneck")
			if value != "none" and str(look["neckwear"]) != "none":
				result.append(str(CharacterLook.NECKWEAR_LABELS[look["neckwear"]]))
		"neck":
			if value != "none":
				if look["scarf"]:
					result.append("Scarf")
				if top == "turtleneck":
					result.append("Turtleneck")
				if value == "chain" and CharacterLook.TIED_TOPS.has(top):
					result.append(str(CharacterLook.TIED_TOPS[top]))
	return result


static func is_worn(look: Dictionary, item: Dictionary) -> bool:
	if str(item["slot"]) == "set":
		for id: Variant in (item.get("items", []) as Array):
			var part: Dictionary = find(str(id))
			if part.is_empty() or not is_worn(look, part):
				return false
		return true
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
		"neck":
			return str(look["neckwear"]) == value
		"shoes":
			return bool(look["boots"]) == (value == "boots" or value == "platforms") and str(look["soles"]) == (
				"sneaker" if value == "sneakers" else ("platform" if value == "platforms" else "none")
			)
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
		"set":
			for id: Variant in (item.get("items", []) as Array):
				var part_item: Dictionary = find(str(id))
				if part_item.is_empty():
					continue
				var part: Dictionary = parts(part_item)
				for mesh_name: String in part["meshes"]:
					if not meshes.has(mesh_name):
						meshes.append(mesh_name)
				for surface: String in part["surfaces"]:
					if not surfaces.has(surface):
						surfaces.append(surface)
		"top":
			surfaces.assign(["top", "top_dark"])
			meshes.assign(CharacterLook.TOP_MESHES.get(value, []))
		"bottom":
			if value == "trousers" or value == "joggers":
				surfaces.assign(["legs", "shins", "bottom"])
				meshes.append("TrousersHem")
				if value == "joggers":
					meshes.append("LegStripes")
			elif value == "overalls":
				surfaces.assign(["legs", "shins", "bottom"])
				meshes.append("Overalls")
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
		"neck":
			if value != "none":
				meshes.append(str(CharacterLook.NECK_MESHES[value]))
		"shoes":
			surfaces.append("shoes")
			if value == "boots" or value == "platforms":
				meshes.append("Boots")
			if value == "sneakers":
				meshes.append("Soles_sneaker")
			if value == "platforms":
				meshes.append("Soles_platform")
		"eyes":
			if value != "none":
				meshes.append("Glasses")
		"hands":
			if value != "none":
				meshes.append("Mittens")
	return {"meshes": meshes, "surfaces": surfaces}


static func _closed_outer(outer: String) -> bool:
	return CharacterLook.CLOSED_OUTERS.has(outer)


# --- Garments -------------------------------------------------------------------------

static var _garments_by_id: Dictionary = {}
## "slot/value" -> garment id.
static var _garment_of_value: Dictionary = {}


static func garments() -> Array:
	_index_garments()
	return GARMENTS


static func garment(id: String) -> Dictionary:
	_index_garments()
	return _garments_by_id.get(id, {})


## The garment that sets `value` in `slot` ({} for none).
static func garment_for(slot: String, value: String) -> Dictionary:
	_index_garments()
	return garment(str(_garment_of_value.get(slot + "/" + value, "")))


## The garments of a category a frame can wear, in catalogue order.
static func garments_in(category: String, frame: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Dictionary in garments():
		if str(entry["category"]) == category and (frame == "" or fits(str(entry["for"]), frame)):
			result.append(entry)
	return result


## The subcategories of a category, in order.
static func subcategories(category: String, frame: String = "") -> PackedStringArray:
	var result: PackedStringArray = []
	for entry: Dictionary in garments_in(category, frame):
		if not result.has(str(entry["sub"])):
			result.append(str(entry["sub"]))
	return result


## The variants of a garment a frame can wear: [[value, label], ...].
static func variants(entry: Dictionary, frame: String = "") -> Array:
	var result: Array = []
	for variant: Array in (entry.get("variants", []) as Array):
		var who: String = str(variant[2]) if variant.size() > 2 else "both"
		if frame == "" or fits(who, frame):
			result.append(variant)
	return result


static func fits(who: String, frame: String) -> bool:
	return who == "both" or who == frame


## True when a frame may wear an item (a garment colourway or a style).
static func item_fits(item: Dictionary, frame: String) -> bool:
	if item.is_empty():
		return false
	if str(item["slot"]) == "set":
		for id: Variant in (item.get("items", []) as Array):
			var part: Dictionary = find(str(id))
			if part.is_empty() or not item_fits(part, frame):
				return false
		return true
	if str(item.get("value", "")) == "none":
		return true
	var entry: Dictionary = garment_for(str(item["slot"]), str(item["value"]))
	if entry.is_empty():
		return true
	if not fits(str(entry["for"]), frame):
		return false
	for variant: Array in (entry["variants"] as Array):
		if str(variant[0]) == str(item["value"]) and variant.size() > 2:
			return fits(str(variant[2]), frame)
	return true


## The items of a category a frame can wear (styles included).
static func items_for(category: String, frame: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item: Dictionary in items_in(category):
		if item_fits(item, frame):
			result.append(item)
	return result


## An item to wear: a garment's variant in chosen colours (key -> hex; keys
## not given keep the look's colours).
static func garment_item(entry: Dictionary, value: String, colours: Dictionary = {}) -> Dictionary:
	var hexes: Dictionary = {}
	for key: String in (entry.get("fixed", {}) as Dictionary):
		hexes[key] = str(COLOURS[entry["fixed"][key]])
	for key: String in colours:
		if (entry["keys"] as Array).has(key):
			hexes[key] = str(colours[key])
	var id: String = "%s_%s" % [entry["id"], value]
	var keys: Array = hexes.keys()
	keys.sort()
	for key: Variant in keys:
		id += "_" + str(hexes[key]).trim_prefix("#").to_lower()
	return {"id": id, "garment": entry["id"], "category": entry["category"], "slot": entry["slot"], "value": value, "name": entry["name"], "colours": hexes}


## The garment's first ready-made colourway (its picture's colours).
static func default_colours(entry: Dictionary) -> Dictionary:
	for item: Dictionary in items():
		if str(item.get("garment", "")) == str(entry["id"]):
			return (item["colours"] as Dictionary).duplicate()
	return {}


## The variant of a garment worn in a look ("" when it is not worn).
static func worn_variant(look: Dictionary, entry: Dictionary) -> String:
	for variant: Array in (entry["variants"] as Array):
		var probe: Dictionary = garment_item(entry, str(variant[0]))
		probe["colours"] = {}
		if is_worn(look, probe):
			return str(variant[0])
	return ""


## Nothing in a slot (takes the garment off), or {} where a slot cannot be empty.
static func empty_item(slot: String) -> Dictionary:
	if not EMPTY_VALUE.has(slot):
		return {}
	return {"id": "%s_none" % slot, "category": "", "slot": slot, "value": str(EMPTY_VALUE[slot]), "name": "Nothing", "colours": {}}


## The look with whatever a frame does not wear swapped for its nearest
## counterpart (a skirt for trousers, a beret off, platforms for boots...),
## so changing the body frame never leaves the other frame's clothes on.
static func suit_frame(look: Dictionary) -> Dictionary:
	var next: Dictionary = CharacterLook.clean(look)
	var frame: String = str(next["frame"])
	if not _value_fits("top", str(next["top"]), frame):
		next["top"] = "shirt" if str(next["top"]).begins_with("shirt") else "jumper"
	if not _value_fits("bottom", str(next["outfit"]), frame) or not _value_fits("dress", str(next["outfit"]), frame):
		next["outfit"] = "trousers"
		next["top"] = str(next["top"]) if _value_fits("top", str(next["top"]), frame) else "jumper"
	if not _value_fits("hat", str(next["hat"]), frame):
		next["hat"] = "none"
	if not _value_fits("neck", str(next["neckwear"]), frame):
		next["neckwear"] = "none"
	if str(next["soles"]) == "platform" and frame == "man":
		next["soles"] = "none"
	if not fits(str(HAIR_FOR.get(str(next["hair"]), "both")), frame):
		next["hair"] = "short" if frame == "man" else "long"
	if frame == "woman":
		next["beard"] = "none"
	return CharacterLook.clean(next)


static func _value_fits(slot: String, value: String, frame: String) -> bool:
	var entry: Dictionary = garment_for(slot, value)
	if entry.is_empty():
		return true
	return item_fits(garment_item(entry, value), frame)


static func _index_garments() -> void:
	if not _garments_by_id.is_empty():
		return
	for entry: Dictionary in GARMENTS:
		_garments_by_id[str(entry["id"])] = entry
		for variant: Array in (entry["variants"] as Array):
			_garment_of_value[str(entry["slot"]) + "/" + str(variant[0])] = str(entry["id"])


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
	for pair: Array in [["white", "black"], ["white", "burgundy"], ["sky", "navy"]]:
		_add("tops", "top", "shirt_bow", "%s shirt, %s bow tie" % [_name(pair[0]), _name(pair[1]).to_lower()], {"top": pair[0], "accent": pair[1]})
	for pair: Array in [["red", "black"], ["forest", "black"], ["blue", "navy"], ["mustard", "brown"], ["grey", "red"]]:
		_add("tops", "top", "flannel", "%s and %s flannel" % [_name(pair[0]), _name(pair[1]).to_lower()], {"top": pair[0], "accent": pair[1]})
	for colour: String in ["grey", "black", "burgundy", "sage", "pink", "navy"]:
		_add("tops", "top", "hoodie", "%s hoodie" % _name(colour), {"top": colour})
	for pair: Array in [["burgundy", "black"], ["white", "black"], ["plum", "black"], ["cream", "rose"]]:
		_add("tops", "top", "corset", "%s top, %s corset" % [_name(pair[0]), _name(pair[1]).to_lower()], {"top": pair[0], "accent": pair[1]})
	for pair: Array in [["navy", "white"], ["black", "red"], ["red", "white"], ["forest", "cream"]]:
		_add("tops", "top", "track", "%s track top" % _name(pair[0]), {"top": pair[0], "accent": pair[1]})
	# Bottoms.
	for colour: String in ["denim", "black", "charcoal", "camel", "navy", "grey", "olive", "brown"]:
		_add("bottoms", "bottom", "trousers", "%s trousers" % _name(colour), {"bottom": colour})
	for colour: String in ["black", "grey", "navy", "red"]:
		_add("bottoms", "bottom", "joggers", "%s joggers" % _name(colour), {"bottom": colour})
	for colour: String in ["denim", "olive", "khaki", "pink"]:
		_add("bottoms", "bottom", "overalls", "%s overalls" % _name(colour), {"bottom": colour})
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
	for colour: String in ["charcoal", "navy", "black", "camel", "burgundy", "grey"]:
		_add("outerwear", "outer", "blazer", "%s blazer" % _name(colour), {"jacket": colour})
	for colour: String in ["black", "brown", "burgundy"]:
		_add("outerwear", "outer", "biker", "%s biker jacket" % _name(colour), {"jacket": colour})
	for colour: String in ["red", "black", "mustard", "sky", "forest", "silver"]:
		_add("outerwear", "outer", "puffer", "%s puffer" % _name(colour), {"jacket": colour})
	for colour: String in ["navy", "cream", "mustard", "sage", "burgundy"]:
		_add("outerwear", "outer", "cardigan", "%s cardigan" % _name(colour), {"jacket": colour})
	for colour: String in ["denim", "black", "sky"]:
		_add("outerwear", "outer", "denim", "%s denim jacket" % _name(colour), {"jacket": colour})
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
	for colour: String in ["charcoal", "black", "camel", "brown"]:
		_add("hats", "hat", "fedora", "%s fedora" % _name(colour), {"hat": colour})
	for colour: String in ["brown", "camel", "black", "cream"]:
		_add("hats", "hat", "cowboy", "%s cowboy hat" % _name(colour), {"hat": colour})
	for colour: String in ["sand", "black", "olive", "rose"]:
		_add("hats", "hat", "bucket", "%s bucket hat" % _name(colour), {"hat": colour})
	for colour: String in ["grey", "brown", "navy"]:
		_add("hats", "hat", "flatcap", "%s flat cap" % _name(colour), {"hat": colour})
	for colour: String in ["white", "red", "black", "sky"]:
		_add("hats", "hat", "headband", "%s headband" % _name(colour), {"hat": colour})
	# Scarves.
	_add("scarves", "scarf", "none", "No scarf", {})
	for colour: String in ["red", "navy", "forest"]:
		_add("scarves", "scarf", "striped", "%s striped scarf" % _name(colour), {"scarf": colour})
	for colour: String in ["mustard", "grey", "burgundy", "cream"]:
		_add("scarves", "scarf", "plain", "%s scarf" % _name(colour), {"scarf": colour})
	_add("scarves", "neck", "none", "No necklace", {})
	for colour: String in ["black", "burgundy"]:
		_add("scarves", "neck", "choker", "%s choker" % _name(colour), {"scarf": colour})
	_add("scarves", "neck", "chain", "Gold chain", {})
	for colour: String in ["red", "navy", "black"]:
		_add("scarves", "neck", "bandana", "%s bandana" % _name(colour), {"scarf": colour})
	# Shoes and boots.
	for colour: String in ["brown", "black", "white", "red", "navy"]:
		_add("shoes", "shoes", "shoes", "%s shoes" % _name(colour), {"shoes": colour})
	for colour: String in ["white", "black", "red", "navy", "sky"]:
		_add("shoes", "shoes", "sneakers", "%s sneakers" % _name(colour), {"shoes": colour})
	for colour: String in ["brown", "black", "camel", "burgundy"]:
		_add("shoes", "shoes", "boots", "%s boots" % _name(colour), {"shoes": colour})
	for colour: String in ["black", "burgundy"]:
		_add("shoes", "shoes", "platforms", "%s platform boots" % _name(colour), {"shoes": colour})
	# Glasses and mittens.
	_add("extras", "eyes", "none", "No glasses", {})
	_add("extras", "eyes", "clear", "Round glasses", {})
	_add("extras", "eyes", "sun", "Sunglasses", {})
	_add("extras", "hands", "none", "No mittens", {})
	for colour: String in ["red", "cream", "forest", "navy"]:
		_add("extras", "hands", "mittens", "%s mittens" % _name(colour), {"gloves": colour})
	# Whole styles: each wears several of the items above at once.
	for style: Array in STYLES:
		_add_set(str(style[0]), str(style[1]), style[2])


## Styles: [id, name, item ids], worn in this order.
const STYLES: Array = [
	["lumberjack", "Lumberjack", ["outer_none", "top_flannel_red_black", "bottom_trousers_denim", "shoes_boots_brown", "hat_beanie_mustard"]],
	["suit", "Business suit", ["top_shirt_tie_white_navy", "bottom_trousers_charcoal", "outer_blazer_charcoal", "shoes_shoes_black", "hat_none"]],
	["tuxedo", "Black tie", ["top_shirt_bow_white_black", "bottom_trousers_black", "outer_blazer_black", "shoes_shoes_black", "hat_none"]],
	["gothic", "Gothic", ["outer_none", "hat_none", "top_corset_burgundy_black", "bottom_long_skirt_charcoal", "neck_choker_black", "shoes_platforms_black"]],
	["goth_coat", "Gothic coat", ["top_turtleneck_black", "bottom_trousers_black", "outer_coat_charcoal", "shoes_boots_black", "hat_fedora_black"]],
	["sporty", "Sporty", ["outer_none", "top_track_navy_white", "bottom_joggers_navy", "shoes_sneakers_white", "hat_headband_white"]],
	["street", "Streetwear", ["outer_none", "top_hoodie_grey", "bottom_joggers_black", "shoes_sneakers_black", "neck_chain", "hat_cap_black"]],
	["rocker", "Rocker", ["hat_none", "top_jumper_grey", "bottom_trousers_black", "outer_biker_black", "shoes_boots_black", "eyes_sun"]],
	["cowboy", "Cowboy", ["top_flannel_blue_navy", "bottom_trousers_denim", "outer_denim_denim", "neck_bandana_red", "shoes_boots_brown", "hat_cowboy_brown"]],
	["gardener", "Gardener", ["outer_none", "top_flannel_grey_red", "bottom_overalls_denim", "shoes_boots_brown", "hat_bucket_sand"]],
	["ski", "Ski trip", ["top_turtleneck_cream", "bottom_trousers_navy", "outer_puffer_red", "hat_beanie_red", "hands_mittens_red", "shoes_boots_black"]],
	["preppy", "Preppy", ["hat_none", "top_shirt_white", "bottom_pleated_navy", "outer_cardigan_navy", "shoes_shoes_brown"]],
	["bookworm", "Bookworm", ["top_turtleneck_camel", "bottom_trousers_brown", "outer_blazer_camel", "eyes_clear", "shoes_shoes_brown", "hat_flatcap_brown"]],
	["detective", "Detective", ["top_shirt_white", "bottom_trousers_grey", "outer_coat_camel", "hat_fedora_camel", "shoes_shoes_brown"]],
	["parisian", "Parisian", ["outer_none", "top_stripes_navy_cream", "bottom_skirt_black", "hat_beret_red", "shoes_shoes_black"]],
	["summer", "Summer day", ["outer_none", "top_shirt_sky", "bottom_shorts_sand", "hat_sunhat_straw", "shoes_sneakers_white", "eyes_sun"]],
	["christmas", "Christmas", ["outer_none", "top_festive_red_forest", "bottom_trousers_navy", "hat_santa_red", "scarf_striped_red", "shoes_boots_brown"]],
	["cosy", "Cosy day in", ["hat_none", "top_hoodie_pink", "bottom_joggers_grey", "shoes_sneakers_white", "outer_cardigan_cream"]],
	# Counterparts for a masculine character where the style above has a
	# skirt, a beret or a sun hat.
	["preppy_m", "Preppy", ["hat_none", "top_shirt_white", "bottom_trousers_camel", "outer_cardigan_navy", "shoes_shoes_brown"]],
	["parisian_m", "Parisian", ["outer_none", "top_stripes_navy_cream", "bottom_trousers_black", "hat_flatcap_navy", "shoes_shoes_black"]],
	["summer_m", "Summer day", ["outer_none", "top_shirt_sky", "bottom_shorts_sand", "hat_bucket_sand", "shoes_sneakers_white", "eyes_sun"]],
	["gothic_m", "Gothic", ["hat_none", "top_hoodie_black", "bottom_trousers_black", "outer_biker_black", "neck_bandana_black", "shoes_boots_black"]],
	["evening", "Evening", ["hat_none", "outer_none", "dress_long_dress_burgundy", "shoes_shoes_black", "neck_choker_black"]],
	["picnic", "Picnic", ["outer_none", "top_stripes_white_blue", "bottom_skirt_denim", "hat_sunhat_straw", "shoes_sneakers_white"]],
]


static func _add(category: String, slot: String, value: String, title: String, colours: Dictionary) -> void:
	var hexes: Dictionary = {}
	for key: String in colours:
		hexes[key] = str(COLOURS[colours[key]])
	var id: String = "%s_%s" % [slot, value]
	for key: String in colours:
		id += "_" + str(colours[key])
	var item: Dictionary = {"id": id, "category": category, "slot": slot, "value": value, "name": title, "colours": hexes}
	var entry: Dictionary = garment_for(slot, value)
	if not entry.is_empty():
		item["garment"] = entry["id"]
	var note_key: String = "dress" if slot == "dress" else ("scarf" if slot == "scarf" and value != "none" else value)
	if slot == "neck" and value != "none":
		note_key = "neck"
	if NOTES.has(note_key):
		item["note"] = NOTES[note_key]
	_items.append(item)
	_by_id[id] = item


static func _add_set(key: String, title: String, ids: Array) -> void:
	var item: Dictionary = {
		"id": "set_" + key, "category": "styles", "slot": "set", "value": key, "name": title,
		"colours": {}, "items": ids, "note": NOTES["set"],
	}
	_items.append(item)
	_by_id[item["id"]] = item


static func _name(colour: String) -> String:
	return str(COLOUR_NAMES.get(colour, colour.capitalize()))
