extends RefCounted
class_name CharacterLook
## A character made in the character creator: body frame, hair, beard,
## clothes (a top style, trousers, joggers, overalls, shorts, skirts or a
## dress, an outer layer, a hat, a scarf or necklace, boots, soles, mittens),
## glasses, colours and the face
## and body sliders. The wardrobe (WardrobeCatalogue) dresses it from a
## catalogue; clean() also takes off garments that cannot be worn together. Stored as a plain
## Dictionary (saved in the settings and sent to the partner), always passed
## through clean() first.
##
## The two base models come from assets/blender/scripts/build_creator.py:
## assets/characters/creator/creator_<frame>.glb. Each has every hair style,
## beard, garment and the glasses as separate meshes; apply() shows the chosen
## ones, recolours the materials by name and sets the shape keys
## (<slider>_up / <slider>_down) from the slider values (-1 .. 1).

const FRAMES: PackedStringArray = ["woman", "man"]
const FRAME_LABELS: Dictionary = {"woman": "Feminine", "man": "Masculine"}
const HAIR_STYLES: PackedStringArray = [
	"long", "long_layers", "lob", "pixie", "curly_long", "ponytail", "bun", "wavy", "bob", "braid", "afro", "coily",
	"quiff", "side", "short", "buzz", "crew", "undercut", "slick_back", "man_bun", "curly_top", "none",
]
const HAIR_LABELS: Dictionary = {
	"long": "Long", "wavy": "Wavy", "bob": "Bob", "braid": "Braid", "afro": "Afro",
	"coily": "Coily", "quiff": "Quiff", "side": "Side part", "short": "Short", "none": "None",
	"long_layers": "Long layers", "lob": "Long bob", "pixie": "Pixie", "curly_long": "Long curls",
	"ponytail": "Ponytail", "bun": "Top bun", "buzz": "Buzz cut", "crew": "Crew cut", "undercut": "Undercut",
	"slick_back": "Slicked back", "man_bun": "Man bun", "curly_top": "Curly top",
}
const BEARDS: PackedStringArray = ["none", "stubble", "short", "boxed", "full", "goatee", "moustache", "sideburns"]
const BEARD_LABELS: Dictionary = {
	"none": "None", "stubble": "Stubble", "short": "Short", "boxed": "Boxed", "full": "Full",
	"goatee": "Goatee", "moustache": "Moustache", "sideburns": "Sideburns",
}
## What is worn below: trousers and shorts colour the legs, the skirts are
## their own meshes, a dress is a skirt in the top's colour.
const OUTFITS: PackedStringArray = ["trousers", "joggers", "overalls", "shorts", "skirt", "pleated", "long_skirt", "dress", "long_dress"]
const OUTFIT_LABELS: Dictionary = {
	"trousers": "Trousers", "joggers": "Joggers", "overalls": "Overalls", "shorts": "Shorts", "skirt": "Skirt",
	"pleated": "Pleated skirt", "long_skirt": "Long skirt", "dress": "Dress", "long_dress": "Long dress",
}
## Outfits that colour the whole legs like trousers.
const LONG_LEGS: PackedStringArray = ["trousers", "joggers", "overalls"]
const DRESSES: PackedStringArray = ["dress", "long_dress"]
## The top: the jumper is the body itself; the others add a mesh over it.
const TOPS: PackedStringArray = [
	"jumper", "stripes", "festive", "turtleneck", "sweatshirt", "hoodie", "shirt", "shirt_tie", "shirt_bow",
	"flannel", "corset", "track",
]
const TOP_LABELS: Dictionary = {
	"jumper": "Jumper", "stripes": "Striped jumper", "festive": "Christmas jumper", "turtleneck": "Turtleneck",
	"sweatshirt": "Sweatshirt", "hoodie": "Hoodie", "shirt": "Shirt", "shirt_tie": "Shirt and tie",
	"shirt_bow": "Shirt and bow tie", "flannel": "Flannel shirt", "corset": "Corset", "track": "Track top",
}
## Worn over the top, one at a time.
const OUTERS: PackedStringArray = ["none", "jacket", "coat", "vest", "blazer", "biker", "puffer", "cardigan", "denim"]
const OUTER_LABELS: Dictionary = {
	"none": "None", "jacket": "Jacket", "coat": "Coat", "vest": "Vest", "blazer": "Blazer",
	"biker": "Biker jacket", "puffer": "Puffer", "cardigan": "Cardigan", "denim": "Denim jacket",
}
## Outer layers closed up to the neck: a tie or bow tie would vanish under them.
const CLOSED_OUTERS: PackedStringArray = ["jacket", "coat", "biker", "puffer"]
const HATS: PackedStringArray = [
	"none", "beanie", "cap", "santa", "beret", "sunhat", "earmuffs", "fedora", "cowboy", "bucket", "flatcap", "headband",
]
const HAT_LABELS: Dictionary = {
	"none": "None", "beanie": "Beanie", "cap": "Cap", "santa": "Santa hat", "beret": "Beret",
	"sunhat": "Sun hat", "earmuffs": "Earmuffs", "fedora": "Fedora", "cowboy": "Cowboy hat",
	"bucket": "Bucket hat", "flatcap": "Flat cap", "headband": "Headband",
}
## Round the neck, instead of a scarf: the choker and bandana take the scarf colour.
const NECKWEAR: PackedStringArray = ["none", "choker", "chain", "bandana"]
const NECKWEAR_LABELS: Dictionary = {"none": "None", "choker": "Choker", "chain": "Chain", "bandana": "Bandana"}
## Under the shoes: white sneaker soles or chunky platform soles.
const SOLES: PackedStringArray = ["none", "sneaker", "platform"]
const SOLE_LABELS: Dictionary = {"none": "None", "sneaker": "Sneaker", "platform": "Platform"}
## The meshes each top style shows (besides the body's own jumper).
const TOP_MESHES: Dictionary = {
	"stripes": ["Stripes"], "festive": ["Festive"], "turtleneck": ["Turtleneck"],
	"sweatshirt": ["Sweatshirt"], "hoodie": ["Sweatshirt", "Hood"], "shirt": ["Collar"], "shirt_tie": ["Collar", "Tie"],
	"shirt_bow": ["Collar", "Bowtie"], "flannel": ["Collar", "Plaid"], "corset": ["Corset"], "track": ["Track"],
}
## Ties that a closed outer layer, the overall bib or a chain would cover.
const TIED_TOPS: Dictionary = {"shirt_tie": "Tie", "shirt_bow": "Bow tie"}
const SOLE_MESHES: Dictionary = {"sneaker": "Soles_sneaker", "platform": "Soles_platform"}
const NECK_MESHES: Dictionary = {"choker": "Choker", "chain": "Chain", "bandana": "Bandana"}
## Fixed colours: metal (buttons, zips, chains) and the dark platform soles.
const METAL: Color = Color(0.83, 0.68, 0.36)
const SKIRT_MESHES: Dictionary = {
	"skirt": "Skirt", "dress": "Skirt", "pleated": "SkirtPleated", "long_skirt": "SkirtLong", "long_dress": "SkirtLong",
}
const SUNGLASS_LENS: Color = Color(0.13, 0.12, 0.14)
const CLEAR_LENS: Color = Color(0.80, 0.88, 0.95)
## Sliders, in the order the creator shows them. "build" is on the Body tab.
const FACE_SLIDERS: PackedStringArray = [
	"head_size", "face_width", "jaw", "eye_size", "eye_spacing", "eye_height",
	"brow_tilt", "nose_width", "nose_size", "lips", "smile", "ears",
]
const SLIDERS: PackedStringArray = [
	"head_size", "face_width", "jaw", "eye_size", "eye_spacing", "eye_height",
	"brow_tilt", "nose_width", "nose_size", "lips", "smile", "ears", "build",
	"shoulders", "chest", "waist", "hips", "arms", "legs",
]
## The body sliders shown on the creator's Body tab (after height).
const BODY_SLIDERS: PackedStringArray = ["build", "shoulders", "chest", "waist", "hips", "arms", "legs"]
const SLIDER_LABELS: Dictionary = {
	"head_size": "Head size", "face_width": "Face width", "jaw": "Jaw", "eye_size": "Eye size",
	"eye_spacing": "Eye spacing", "eye_height": "Eye height", "brow_tilt": "Brows",
	"nose_width": "Nose width", "nose_size": "Nose length", "lips": "Lips", "smile": "Smile",
	"ears": "Ears", "build": "Build", "shoulders": "Shoulders", "chest": "Chest", "waist": "Waist",
	"hips": "Hips", "arms": "Arms", "legs": "Legs",
}
const COLOUR_KEYS: PackedStringArray = ["skin", "hair", "eyes", "lips", "top", "bottom", "shoes", "jacket", "hat", "scarf", "accent", "gloves"]
## Colours of the extra clothes when a look does not say (older looks, presets).
## "jacket" colours whatever is worn over the top; "accent" the stripes, the
## Christmas band and the tie.
const EXTRA_COLOURS: Dictionary = {"jacket": "#4c5c3d", "hat": "#b23a3a", "scarf": "#c24a45", "accent": "#f2efe8", "gloves": "#b23a3a"}
## The knitted band and pompom of the beanie, the cap's button and the
## scarf's stripes.
const TRIM: Color = Color(0.93, 0.91, 0.87)
## How much taller or shorter the height slider makes the character at its ends.
const HEIGHT_RANGE: float = 0.06

const SKIN_TONES: PackedStringArray = [
	"#fce0cf", "#fadbc7", "#f5c7a8", "#f2cca8", "#ebbd99", "#cc9973",
	"#c2916e", "#b8825e", "#8d5a3b", "#6b4530", "#543626", "#3d261b",
]
const HAIR_COLOURS: PackedStringArray = [
	"#0f0d0d", "#291c14", "#3d2417", "#5a3a22", "#7a4a2a", "#9a4a24",
	"#c7a870", "#dbb266", "#edd194", "#9a948e", "#e6e2dc", "#c95b8a", "#4c6fb0",
]
const EYE_COLOURS: PackedStringArray = ["#1a120f", "#3d2417", "#5e4424", "#6b6a3a", "#3f6b4a", "#386694", "#6f8ca3", "#6b6b70"]
const LIP_COLOURS: PackedStringArray = ["#d68080", "#cc6b70", "#b86b66", "#c25560", "#99524c", "#5c2e26", "#d9928a", "#a3384a"]
const CLOTH_COLOURS: PackedStringArray = [
	"#f2efe8", "#eddec2", "#ccb894", "#8c664c", "#4c3629", "#2b2b30",
	"#4c4c52", "#405473", "#4c73b2", "#9eb8db", "#338f8f", "#6b8773",
	"#61664c", "#edb240", "#c76b4c", "#cc8085", "#e08f94", "#8a5a9e",
]

## The twelve ready-made characters as starting points.
const PRESETS: Dictionary = {
	"female": {"frame": "woman", "hair": "long", "outfit": "skirt", "beard": "none", "colours": {"skin": "#f5c7a8", "hair": "#3d2417", "eyes": "#291c17", "lips": "#cc6b70", "top": "#cc8085", "bottom": "#eddec2", "shoes": "#6b4533"}, "shapes": {}},
	"male": {"frame": "man", "hair": "quiff", "outfit": "trousers", "beard": "none", "colours": {"skin": "#ebbd99", "hair": "#291c14", "eyes": "#241a14", "lips": "#b86b66", "top": "#6b8773", "bottom": "#ccb894", "shoes": "#4c3629"}, "shapes": {}},
	"mei": {"frame": "woman", "hair": "bob", "outfit": "trousers", "beard": "none", "colours": {"skin": "#f7d6b8", "hair": "#0f0d0d", "eyes": "#1a120f", "lips": "#d1757a", "top": "#9eb8db", "bottom": "#404554", "shoes": "#edebe6"}, "shapes": {"eye_size": -0.3}},
	"amara": {"frame": "woman", "hair": "afro", "outfit": "skirt", "beard": "none", "colours": {"skin": "#6b4530", "hair": "#120d0a", "eyes": "#140d0a", "lips": "#5c2e26", "top": "#edb240", "bottom": "#336b66", "shoes": "#e0d6c7"}, "shapes": {"nose_width": 0.5, "nose_size": -0.1, "lips": 0.7}},
	"kwame": {"frame": "man", "hair": "coily", "outfit": "trousers", "beard": "short", "colours": {"skin": "#543626", "hair": "#0d0a09", "eyes": "#120d0a", "lips": "#4c2921", "top": "#4c73b2", "bottom": "#d1c2a3", "shoes": "#402b1f"}, "shapes": {"nose_width": 0.6, "nose_size": -0.1, "lips": 0.6}},
	"priya": {"frame": "woman", "hair": "braid", "outfit": "trousers", "beard": "none", "colours": {"skin": "#b8825e", "hair": "#170f0d", "eyes": "#1a120d", "lips": "#99524c", "top": "#338f8f", "bottom": "#ede0cc", "shoes": "#8c4c38"}, "shapes": {"nose_width": 0.2}},
	"mateo": {"frame": "man", "hair": "wavy", "outfit": "trousers", "beard": "none", "colours": {"skin": "#cc9973", "hair": "#1f140f", "eyes": "#1f140f", "lips": "#a35c52", "top": "#c76b4c", "bottom": "#4c5c7a", "shoes": "#523829"}, "shapes": {}},
	"omar": {"frame": "man", "hair": "short", "outfit": "trousers", "beard": "full", "colours": {"skin": "#c2916e", "hair": "#140f0d", "eyes": "#1a120d", "lips": "#99574c", "top": "#dbd4bd", "bottom": "#61664c", "shoes": "#5c402e"}, "shapes": {"nose_width": 0.2, "nose_size": 0.2}},
	"kenji": {"frame": "man", "hair": "side", "outfit": "trousers", "beard": "none", "colours": {"skin": "#f2cca8", "hair": "#0d0b0b", "eyes": "#140f0d", "lips": "#bd706b", "top": "#4c4c52", "bottom": "#c2b294", "shoes": "#e6e0d6"}, "shapes": {"eye_size": -0.3}},
	"freya": {"frame": "woman", "hair": "long", "outfit": "skirt", "beard": "none", "colours": {"skin": "#fadbc7", "hair": "#dbb266", "eyes": "#386694", "lips": "#d68080", "top": "#8cb29e", "bottom": "#4c5473", "shoes": "#664733"}, "shapes": {}},
	"sofie": {"frame": "woman", "hair": "braid", "outfit": "trousers", "beard": "none", "colours": {"skin": "#fce0cf", "hair": "#edd194", "eyes": "#4c7a9e", "lips": "#db8585", "top": "#e08f94", "bottom": "#e0d9c7", "shoes": "#8c664c"}, "shapes": {}},
	"lukas": {"frame": "man", "hair": "side", "outfit": "trousers", "beard": "short", "colours": {"skin": "#f5d4ba", "hair": "#c7a870", "eyes": "#3d6b8f", "lips": "#c77a75", "top": "#405473", "bottom": "#b2a385", "shoes": "#4c3829"}, "shapes": {}},
}

const EYE_WHITE: Color = Color(0.98, 0.97, 0.95)
const CHEEK_TINT: Color = Color(0.91, 0.44, 0.42)


static func scene_path(frame: String) -> String:
	return "res://assets/characters/creator/creator_%s.glb" % (frame if FRAMES.has(frame) else FRAMES[0])


static func default_look(frame: String = "woman") -> Dictionary:
	return clean(PRESETS["male"] if frame == "man" else PRESETS["female"])


static func preset(id: String) -> Dictionary:
	return clean(PRESETS.get(id, PRESETS["female"]))


## A tidy copy of any value: unknown keys dropped, every field present and
## inside its range. Safe for looks read from disk or sent by the partner.
static func clean(raw: Variant) -> Dictionary:
	var source: Dictionary = raw if raw is Dictionary else {}
	var frame: String = str(source.get("frame", "woman"))
	if not FRAMES.has(frame):
		frame = "woman"
	var base: Dictionary = PRESETS["male"] if frame == "man" else PRESETS["female"]
	var look: Dictionary = {"frame": frame}
	look["hair"] = _pick(source.get("hair"), HAIR_STYLES, str(base["hair"]))
	look["beard"] = _pick(source.get("beard"), BEARDS, "none")
	look["outfit"] = _pick(source.get("outfit"), OUTFITS, str(base["outfit"]))
	look["glasses"] = _flag(source, "glasses")
	look["sunglasses"] = look["glasses"] and _flag(source, "sunglasses")
	look["top"] = _pick(source.get("top"), TOPS, "jumper")
	# Older looks had "jacket": true before there were coats and vests.
	look["outer"] = _pick(source.get("outer"), OUTERS, "jacket" if _flag(source, "jacket") else "none")
	look["hat"] = _pick(source.get("hat"), HATS, "none")
	look["scarf"] = _flag(source, "scarf")
	look["scarf_stripes"] = not (source.get("scarf_stripes") is bool) or bool(source["scarf_stripes"])
	look["boots"] = _flag(source, "boots")
	look["soles"] = _pick(source.get("soles"), SOLES, "none")
	look["neckwear"] = _pick(source.get("neckwear"), NECKWEAR, "none")
	look["mittens"] = _flag(source, "mittens")
	_resolve(look)
	var colours: Dictionary = {}
	var raw_colours: Dictionary = source.get("colours") if source.get("colours") is Dictionary else {}
	var base_colours: Dictionary = base["colours"]
	for key: String in COLOUR_KEYS:
		var value: Variant = raw_colours.get(key)
		colours[key] = _hex(value) if value is String and _is_hex(value) else str(base_colours.get(key, EXTRA_COLOURS.get(key, "#808080")))
	look["colours"] = colours
	var shapes: Dictionary = {}
	var raw_shapes: Dictionary = source.get("shapes") if source.get("shapes") is Dictionary else {}
	for key: String in SLIDERS:
		shapes[key] = _slider(raw_shapes.get(key))
	look["shapes"] = shapes
	look["height"] = _slider(source.get("height"))
	return look


## Look keys that are clothes (an outfit), and the colour keys of clothes.
const CLOTHING_KEYS: PackedStringArray = ["outfit", "top", "outer", "hat", "scarf", "scarf_stripes", "boots", "soles", "neckwear", "mittens", "glasses", "sunglasses"]
const CLOTHING_COLOURS: PackedStringArray = ["top", "bottom", "shoes", "jacket", "hat", "scarf", "accent", "gloves"]


## The clothes of a look (its outfit), without body, face or hair.
static func clothes_of(look: Dictionary) -> Dictionary:
	var clean_look: Dictionary = clean(look)
	var clothes: Dictionary = {}
	for key: String in CLOTHING_KEYS:
		clothes[key] = clean_look[key]
	var colours: Dictionary = {}
	for key: String in CLOTHING_COLOURS:
		colours[key] = (clean_look["colours"] as Dictionary)[key]
	clothes["colours"] = colours
	return clothes


## A look wearing an outfit's clothes (body, face and hair stay).
static func with_clothes(look: Dictionary, clothes: Dictionary) -> Dictionary:
	var next: Dictionary = clean(look)
	for key: String in CLOTHING_KEYS:
		if clothes.has(key):
			next[key] = clothes[key]
	var colours: Dictionary = next["colours"]
	var worn: Dictionary = clothes.get("colours", {}) if clothes.get("colours") is Dictionary else {}
	for key: String in CLOTHING_COLOURS:
		if worn.has(key):
			colours[key] = worn[key]
	return clean(next)


## Takes off what cannot be worn with the rest (see WardrobeCatalogue):
## a dress has a plain top; nothing goes round the neck over a turtleneck;
## a scarf and a necklace or bandana take the same place; a tie or bow tie
## would vanish under a closed jacket, the overall bib or a chain.
static func _resolve(look: Dictionary) -> void:
	if DRESSES.has(str(look["outfit"])):
		look["top"] = "jumper"
	if str(look["top"]) == "turtleneck":
		look["scarf"] = false
		look["neckwear"] = "none"
	if look["scarf"]:
		look["neckwear"] = "none"
	if TIED_TOPS.has(str(look["top"])) and (
		CLOSED_OUTERS.has(str(look["outer"])) or str(look["outfit"]) == "overalls" or str(look["neckwear"]) == "chain"
	):
		look["top"] = "shirt"


static func _flag(source: Dictionary, key: String) -> bool:
	return source.get(key) is bool and bool(source[key])


static func random_look(rng: RandomNumberGenerator = null) -> Dictionary:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var frame: String = FRAMES[rng.randi() % FRAMES.size()]
	var hair_choices: PackedStringArray = (
		["long", "long_layers", "lob", "pixie", "curly_long", "ponytail", "bun", "wavy", "bob", "braid", "afro", "coily"] if frame == "woman"
		else ["quiff", "side", "short", "buzz", "crew", "undercut", "slick_back", "man_bun", "curly_top", "coily", "wavy", "afro", "none"]
	)
	var shapes: Dictionary = {}
	for key: String in SLIDERS:
		# Mostly near the middle, sometimes stronger.
		shapes[key] = snappedf(clampf(rng.randfn(0.0, 0.35), -1.0, 1.0), 0.01)
	var skin_index: int = rng.randi() % SKIN_TONES.size()
	var hair_colour: String = HAIR_COLOURS[rng.randi() % (HAIR_COLOURS.size() - 2)]
	if skin_index >= 8:
		# Darker skin tones: mostly very dark hair.
		hair_colour = HAIR_COLOURS[rng.randi() % 3]
	return clean({
		"frame": frame,
		"hair": hair_choices[rng.randi() % hair_choices.size()],
		"beard": BEARDS[rng.randi() % BEARDS.size()] if frame == "man" and rng.randf() < 0.45 else "none",
		"outfit": (["skirt", "dress", "shorts"][rng.randi() % 3] if frame == "woman" and rng.randf() < 0.5
			else ("shorts" if rng.randf() < 0.15 else "trousers")),
		"glasses": rng.randf() < 0.2,
		"top": TOPS[rng.randi() % TOPS.size()] if rng.randf() < 0.4 else "jumper",
		"outer": OUTERS[rng.randi() % OUTERS.size()] if rng.randf() < 0.35 else "none",
		"boots": rng.randf() < 0.2,
		"soles": "sneaker" if rng.randf() < 0.2 else "none",
		"hat": HATS[rng.randi() % HATS.size()] if rng.randf() < 0.25 else "none",
		"scarf": rng.randf() < 0.2,
		"colours": {
			"skin": SKIN_TONES[skin_index],
			"hair": hair_colour,
			"eyes": EYE_COLOURS[rng.randi() % EYE_COLOURS.size()],
			"lips": LIP_COLOURS[rng.randi() % LIP_COLOURS.size()],
			"top": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
			"bottom": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
			"shoes": CLOTH_COLOURS[rng.randi() % 6 + 1],
			"jacket": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
			"hat": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
			"scarf": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
			"accent": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
			"gloves": CLOTH_COLOURS[rng.randi() % CLOTH_COLOURS.size()],
		},
		"shapes": shapes,
		"height": snappedf(clampf(rng.randfn(0.0, 0.4), -1.0, 1.0), 0.01),
	})


static func height_scale(look: Dictionary) -> float:
	return 1.0 + float(look.get("height", 0.0)) * HEIGHT_RANGE


## Every material colour the look gives, by material name.
static func material_colours(look: Dictionary) -> Dictionary:
	var colours: Dictionary = look["colours"]
	var skin: Color = Color.html(str(colours["skin"]))
	var top: Color = Color.html(str(colours["top"]))
	var outfit: String = str(look["outfit"])
	# A dress is the skirt in the top's colour.
	var bottom: Color = top if DRESSES.has(outfit) else Color.html(str(colours["bottom"]))
	var jacket: Color = Color.html(str(colours["jacket"]))
	var scarf: Color = Color.html(str(colours["scarf"]))
	return {
		"skin": skin,
		"accent": Color.html(str(colours["accent"])),
		"trim": TRIM,
		"gloves": Color.html(str(colours["gloves"])),
		"lens": SUNGLASS_LENS if look["sunglasses"] else CLEAR_LENS,
		"metal": METAL,
		"sole": Color.html(str(colours["shoes"])).darkened(0.55),
		"hat_dark": Color.html(str(colours["hat"])).darkened(0.45),
		"legs": bottom if LONG_LEGS.has(outfit) or outfit == "shorts" else skin,
		"shins": bottom if LONG_LEGS.has(outfit) else skin,
		"jacket": jacket,
		"jacket_dark": jacket.darkened(0.35),
		"hat": Color.html(str(colours["hat"])),
		"hat_band": TRIM,
		"scarf": scarf,
		"scarf_stripe": TRIM if look["scarf_stripes"] else scarf,
		"hair": Color.html(str(colours["hair"])),
		"hair_light": Color.html(str(colours["hair"])).lightened(0.16),
		"stubble": Color.html(str(colours["hair"])).lerp(skin, 0.45),
		"eyes": Color.html(str(colours["eyes"])),
		"eye_white": EYE_WHITE,
		"lips": Color.html(str(colours["lips"])),
		"cheek": skin.lerp(CHEEK_TINT, 0.3),
		"top": top,
		"top_dark": top.darkened(0.14),
		"bottom": bottom,
		"shoes": Color.html(str(colours["shoes"])),
	}


## Applies a look to an instance of creator_<frame>.glb (the frame must
## already match): which meshes show, their colours, the sliders and the height.
## The colour a material takes: its name before "__" ("top" for
## "top__knit"; garments carry their fabric after two underscores, see
## assets/blender/scripts/fabrics.py). "" for none.
static func colour_key(material: Material) -> String:
	if material == null:
		return ""
	return String(material.resource_name).get_slice("__", 0)


## Bare legs show skin, not the trousers' weave: the fabric's texture and
## normal map are dropped while the legs are skin and come back with trousers.
static func _fabric_shown(material: BaseMaterial3D, source: BaseMaterial3D, bare: bool) -> void:
	if source == null:
		return
	material.albedo_texture = null if bare else source.albedo_texture
	material.normal_enabled = false if bare else source.normal_enabled
	material.roughness = 0.75 if bare and source.albedo_texture != null else source.roughness


static func apply(model: Node3D, look: Dictionary) -> void:
	look = clean(look)
	var colours: Dictionary = material_colours(look)
	var shapes: Dictionary = look["shapes"]
	var scale_now: float = height_scale(look)
	model.scale = Vector3(scale_now, scale_now, scale_now)
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		mesh_instance.visible = _mesh_shown(String(mesh_instance.name), look)
		if not mesh_instance.visible or mesh_instance.mesh == null:
			continue
		for surface: int in mesh_instance.mesh.get_surface_count():
			var source: Material = mesh_instance.mesh.surface_get_material(surface)
			var key: String = colour_key(source)
			if not colours.has(key):
				continue
			var material: BaseMaterial3D = mesh_instance.get_surface_override_material(surface) as BaseMaterial3D
			if material == null and source is BaseMaterial3D:
				material = source.duplicate() as BaseMaterial3D
				mesh_instance.set_surface_override_material(surface, material)
			if material != null:
				material.albedo_color = colours[key]
				_fabric_shown(material, source as BaseMaterial3D, (key == "legs" or key == "shins") and colours[key] == colours["skin"])
		var under_hat: int = mesh_instance.find_blend_shape_by_name("hat_up")
		if under_hat >= 0:
			mesh_instance.set_blend_shape_value(under_hat, 0.0 if str(look["hat"]) == "none" else 1.0)
		for key: String in SLIDERS:
			var value: float = float(shapes[key])
			var up: int = mesh_instance.find_blend_shape_by_name(key + "_up")
			var down: int = mesh_instance.find_blend_shape_by_name(key + "_down")
			if up >= 0:
				mesh_instance.set_blend_shape_value(up, maxf(value, 0.0))
			if down >= 0:
				mesh_instance.set_blend_shape_value(down, maxf(-value, 0.0))


static func _mesh_shown(mesh_name: String, look: Dictionary) -> bool:
	if mesh_name.begins_with("Hair_"):
		return mesh_name == "Hair_" + str(look["hair"])
	if mesh_name.begins_with("Beard_"):
		return mesh_name == "Beard_" + str(look["beard"])
	if mesh_name.begins_with("Hat_"):
		return mesh_name == "Hat_" + str(look["hat"])
	var outfit: String = str(look["outfit"])
	match mesh_name:
		"Skirt", "SkirtPleated", "SkirtLong":
			return SKIRT_MESHES.get(outfit, "") == mesh_name
		"TrousersHem":
			return outfit == "trousers" or outfit == "joggers" or outfit == "shorts"
		"LegStripes":
			return outfit == "joggers"
		"Overalls":
			return outfit == "overalls"
		"Soles_sneaker", "Soles_platform":
			return SOLE_MESHES.get(str(look["soles"]), "") == mesh_name
		"Choker", "Chain", "Bandana":
			return NECK_MESHES.get(str(look["neckwear"]), "") == mesh_name
		"Glasses":
			return bool(look["glasses"])
		"Jacket", "Coat", "Vest", "Blazer", "Biker", "Puffer", "Cardigan", "Denim":
			return str(look["outer"]) == mesh_name.to_lower()
		"Scarf":
			return bool(look["scarf"])
		"Boots":
			return bool(look["boots"])
		"Mittens":
			return bool(look["mittens"])
		"Stripes", "Festive", "Turtleneck", "Sweatshirt", "Collar", "Tie", "Hood", "Bowtie", "Plaid", "Corset", "Track":
			return (TOP_MESHES.get(str(look["top"]), []) as Array).has(mesh_name)
	return true


static func _pick(value: Variant, allowed: PackedStringArray, fallback: String) -> String:
	return str(value) if value is String and allowed.has(str(value)) else fallback


static func _slider(value: Variant) -> float:
	if (value is float or value is int) and is_finite(float(value)):
		return snappedf(clampf(float(value), -1.0, 1.0), 0.01)
	return 0.0


static func _is_hex(text: String) -> bool:
	if not text.begins_with("#") or text.length() != 7:
		return false
	return text.substr(1).is_valid_hex_number(false)


static func _hex(text: String) -> String:
	return text.to_lower()
