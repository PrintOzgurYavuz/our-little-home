"""Writes content/materials.json: the object material library and slot rules.

Run from the project root:  python tools/make_materials.py content/materials.json

The file has three parts:
- categories: the material families the player browses (wood, fabric, ...).
- materials: every material a customisable surface can take.
- source_materials: how each Blender palette material (assets/blender/scripts/
  olh_kit.py PALETTE) behaves as a slot: its category, or "auto" (fabric on
  soft furniture, painted elsewhere), or locked (lights, plants, books...).
- slot_compatibility: which library categories a slot of each category accepts.
"""
import json, sys

def hx(s):
    s = s.lstrip("#")
    return [round(int(s[i:i+2], 16) / 255, 3) for i in (0, 2, 4)]

CATEGORIES = {
    "wood": "Wood",
    "painted": "Painted and lacquer",
    "fabric": "Fabric",
    "leather": "Leather",
    "metal": "Metal",
    "stone": "Stone",
    "ceramic": "Ceramic",
    "glass": "Glass",
    "plastic": "Plastic and laminate",
    "concrete": "Concrete",
    "natural": "Rattan and fibre",
    "decorative": "Decorative",
}

# A slot of category K accepts materials from these library categories.
COMPATIBILITY = {
    "wood": ["wood", "painted"],
    "painted": ["painted", "wood", "plastic"],
    "fabric": ["fabric", "leather"],
    "leather": ["leather", "fabric"],
    "metal": ["metal", "painted"],
    "stone": ["stone", "concrete", "ceramic"],
    "ceramic": ["ceramic", "stone", "painted"],
    "glass": ["glass"],
    "plastic": ["plastic", "painted"],
    "concrete": ["concrete", "stone"],
    "natural": ["natural", "wood"],
    "decorative": ["decorative", "painted", "metal"],
    # Slot-only category: glowing lamp shades take fabric, paint or fibre and
    # keep glowing (the game builds a glowing copy of the chosen material).
    "shade": ["fabric", "painted", "natural"],
}
SLOT_ONLY = {"shade": "Lamp shade"}

# Relief borrowed from the CC0 textures already in assets/textures.
RELIEF = {
    "wood": ("Wood098", 0.45, 0.25),
    "fabric": ("Carpet016", 0.18, 0.35),
    "natural": ("Carpet016", 0.12, 0.6),
    "stone": ("Plaster001", 0.6, 0.2),
    "concrete": ("Plaster001", 0.5, 0.35),
    "leather": ("Paper001", 0.3, 0.2),
}

materials = []

def mat(category, id_, name, color, rough, metal=0.0, alpha=1.0, relief=True, styles=()):
    entry = {"id": f"{category}_{id_}", "name": name, "category": category,
             "color": hx(color), "roughness": rough, "metallic": metal}
    if alpha < 1.0:
        entry["alpha"] = alpha
    if relief and category in RELIEF:
        tex, tile, strength = RELIEF[category]
        entry["relief"] = {"texture": tex, "tile": tile, "strength": strength}
    if styles:
        entry["styles"] = list(styles)
    materials.append(entry)

# --- Wood (14) ---
mat("wood", "oak_light", "Light oak", "#D2B48C", 0.6, styles=["scandinavian", "minimalist"])
mat("wood", "oak", "Natural oak", "#C29A6B", 0.6, styles=["scandinavian", "rustic"])
mat("wood", "birch", "Birch", "#E3D1AE", 0.65, styles=["scandinavian"])
mat("wood", "ash", "Pale ash", "#DCC7A5", 0.65, styles=["minimalist"])
mat("wood", "pine", "Honey pine", "#C8935A", 0.7, styles=["rustic"])
mat("wood", "teak", "Teak", "#94663F", 0.65, styles=["mid_century"])
mat("wood", "cherry", "Cherry", "#8E4E33", 0.55, styles=["classic"])
mat("wood", "walnut", "Walnut", "#6B4A33", 0.55, styles=["mid_century", "modern_luxury"])
mat("wood", "dark_walnut", "Dark walnut", "#4A3224", 0.55, styles=["classic", "vintage"])
mat("wood", "mahogany", "Mahogany", "#5A2416", 0.45, styles=["classic"])
mat("wood", "ebony", "Ebony stain", "#2B211C", 0.5, styles=["modern_luxury", "industrial"])
mat("wood", "whitewashed", "Whitewashed oak", "#E6DCCB", 0.7, styles=["rustic", "scandinavian"])
mat("wood", "greywashed", "Grey-washed oak", "#A8A196", 0.7, styles=["minimalist", "industrial"])
mat("wood", "reclaimed", "Reclaimed timber", "#6E5440", 0.85, styles=["industrial", "rustic"])

# --- Painted and lacquer (16) ---
mat("painted", "chalk_white", "Chalk white", "#EFEBE2", 0.7)
mat("painted", "warm_white", "Warm white", "#F2E8D8", 0.6)
mat("painted", "cream", "Cream", "#EDE3CC", 0.6)
mat("painted", "greige", "Greige", "#CFC4B4", 0.65)
mat("painted", "warm_grey", "Warm grey", "#9A948C", 0.65)
mat("painted", "charcoal", "Charcoal", "#2E2E30", 0.6)
mat("painted", "black", "Satin black", "#18181A", 0.45)
mat("painted", "sage", "Sage", "#8FA888", 0.65)
mat("painted", "olive", "Olive", "#77804F", 0.65)
mat("painted", "dusty_blue", "Dusty blue", "#86A0BA", 0.65)
mat("painted", "navy", "Navy", "#26324F", 0.6)
mat("painted", "forest", "Forest green", "#2F4A3A", 0.6)
mat("painted", "terracotta", "Terracotta", "#B5654A", 0.7)
mat("painted", "blush", "Blush", "#E2B5AE", 0.65)
mat("painted", "mustard", "Mustard", "#D29F35", 0.6)
mat("painted", "red_lacquer", "Red lacquer", "#A3242A", 0.25)

# --- Fabric (18) ---
mat("fabric", "linen", "Natural linen", "#CABBA3", 0.9)
mat("fabric", "oatmeal", "Oatmeal weave", "#D8CBB4", 0.95)
mat("fabric", "cotton_white", "White cotton", "#F1EEE7", 0.9)
mat("fabric", "boucle", "Cream bouclé", "#F0E6DC", 1.0)
mat("fabric", "grey_wool", "Grey wool", "#8F8E8A", 0.95)
mat("fabric", "charcoal_felt", "Charcoal felt", "#3C3C3E", 1.0)
mat("fabric", "sage_linen", "Sage linen", "#8E9D82", 0.9)
mat("fabric", "denim", "Denim", "#5B7590", 0.9)
mat("fabric", "terracotta", "Terracotta weave", "#B06446", 0.9)
mat("fabric", "mustard", "Mustard weave", "#D19B2E", 0.9)
mat("fabric", "velvet_emerald", "Emerald velvet", "#11523E", 0.95)
mat("fabric", "velvet_navy", "Navy velvet", "#1B2547", 0.95)
mat("fabric", "velvet_blush", "Blush velvet", "#E1A9A3", 0.95)
mat("fabric", "velvet_rust", "Rust velvet", "#8E3E22", 0.95)
mat("fabric", "velvet_plum", "Plum velvet", "#5E2648", 0.95)
mat("fabric", "velvet_teal", "Teal velvet", "#1F6669", 0.95)
mat("fabric", "pink", "Rose cotton", "#D99DA0", 0.9)
mat("fabric", "stripe_blue", "Ticking blue", "#9DB2C4", 0.9)

# --- Leather (7) ---
mat("leather", "tan", "Tan leather", "#9C6841", 0.55)
mat("leather", "cognac", "Cognac leather", "#7A3A1A", 0.5)
mat("leather", "chocolate", "Chocolate leather", "#4A3022", 0.5)
mat("leather", "black", "Black leather", "#1E1C1C", 0.45)
mat("leather", "oxblood", "Oxblood leather", "#5A1C1E", 0.45)
mat("leather", "olive", "Olive leather", "#5E5F38", 0.55)
mat("leather", "cream", "Cream leather", "#E6DAC4", 0.55)

# --- Metal (10) ---
mat("metal", "brass", "Polished brass", "#CCA357", 0.3, 0.6)
mat("metal", "brushed_brass", "Brushed brass", "#B8955A", 0.5, 0.5)
mat("metal", "gold", "Gold", "#D9AD52", 0.3, 0.8)
mat("metal", "copper", "Copper", "#B8734A", 0.35, 0.65)
mat("metal", "bronze", "Antique bronze", "#6E5236", 0.45, 0.55)
mat("metal", "chrome", "Chrome", "#CDCED3", 0.2, 0.7)
mat("metal", "stainless", "Brushed steel", "#B4B6B8", 0.4, 0.5)
mat("metal", "black_steel", "Black steel", "#1F1F21", 0.45, 0.35)
mat("metal", "raw_steel", "Raw steel", "#606060", 0.45, 0.7)
mat("metal", "white_powder", "White powder coat", "#ECEBE7", 0.55, 0.1)

# --- Stone (8) ---
mat("stone", "marble_white", "White marble", "#F0EEEA", 0.2)
mat("stone", "marble_green", "Green marble", "#2F5A49", 0.2)
mat("stone", "marble_black", "Black marble", "#232325", 0.2)
mat("stone", "travertine", "Travertine", "#DBC9AB", 0.75)
mat("stone", "sandstone", "Sandstone", "#C7AE88", 0.85)
mat("stone", "granite", "Grey granite", "#7C7B79", 0.5)
mat("stone", "slate", "Slate", "#46494D", 0.7)
mat("stone", "terrazzo", "Terrazzo", "#E6DED2", 0.45)

# --- Ceramic (7) ---
mat("ceramic", "white", "White glaze", "#EBE7DF", 0.3)
mat("ceramic", "celadon", "Celadon glaze", "#8FB3A6", 0.3)
mat("ceramic", "cobalt", "Cobalt glaze", "#33568C", 0.3)
mat("ceramic", "terracotta", "Raw terracotta", "#A85D3F", 0.85)
mat("ceramic", "speckled", "Speckled stoneware", "#D6CCBC", 0.6)
mat("ceramic", "black_matte", "Matte black clay", "#2A2828", 0.8)
mat("ceramic", "blush", "Blush glaze", "#E3B4AA", 0.3)

# --- Glass (5) ---
mat("glass", "clear", "Clear glass", "#C9DFE2", 0.05, alpha=0.35)
mat("glass", "frosted", "Frosted glass", "#E4ECEC", 0.45, alpha=0.6)
mat("glass", "smoked", "Smoked glass", "#3A3634", 0.08, alpha=0.55)
mat("glass", "amber", "Amber glass", "#C27A2A", 0.08, alpha=0.5)
mat("glass", "green", "Green glass", "#5E8C6A", 0.08, alpha=0.5)

# --- Plastic and laminate (7) ---
mat("plastic", "white_laminate", "White laminate", "#F2F2EF", 0.4)
mat("plastic", "black", "Black plastic", "#1A1A1A", 0.5)
mat("plastic", "red_vinyl", "Red vinyl", "#BF1A1F", 0.35)
mat("plastic", "retro_yellow", "Retro yellow", "#F5CC33", 0.5)
mat("plastic", "memphis_pink", "Memphis pink", "#F285A8", 0.5)
mat("plastic", "memphis_teal", "Memphis teal", "#33B3AD", 0.5)
mat("plastic", "mint", "Mint enamel", "#A8CCBA", 0.4)

# --- Concrete (4) ---
mat("concrete", "light", "Light concrete", "#B8B5AF", 0.9)
mat("concrete", "dark", "Dark concrete", "#6E6C69", 0.9)
mat("concrete", "microcement", "Warm microcement", "#C9BBA8", 0.75)
mat("concrete", "polished", "Polished concrete", "#9C9994", 0.45)

# --- Rattan and fibre (6) ---
mat("natural", "rattan", "Natural rattan", "#C7A270", 0.9)
mat("natural", "wicker_dark", "Dark wicker", "#7A5A38", 0.9)
mat("natural", "cane", "Pale cane", "#DCC197", 0.85)
mat("natural", "jute", "Jute", "#B89A6A", 1.0)
mat("natural", "seagrass", "Seagrass", "#9E9A6A", 0.95)
mat("natural", "macrame", "Cotton rope", "#EEE6D6", 1.0)

# --- Decorative (5) ---
mat("decorative", "gold_leaf", "Gold leaf", "#D4AF5A", 0.35, 0.75)
mat("decorative", "pearl", "Mother of pearl", "#EEE8E4", 0.25, 0.2)
mat("decorative", "cork", "Cork", "#B98B5C", 0.95)
mat("decorative", "sheepskin", "Sheepskin", "#F4F0E6", 1.0)
mat("decorative", "lacquer_black", "Black lacquer", "#101012", 0.15)

# --- Blender palette material -> slot rule ---
# "auto": fabric on soft furniture (sofa, armchair, bed, rug, chairs...), painted elsewhere.
LOCKED = None
SOURCE = {
    "wood_light": "wood", "wood_mid": "wood", "wood_dark": "wood", "wood_walnut": "wood",
    "oak": "wood", "teak": "wood", "ash": "wood", "birch": "wood", "knotty_pine": "wood",
    "reclaimed": "wood", "mahogany": "wood",
    "linen": "fabric", "linen_shadow": "fabric", "sofa": "fabric", "velvet": "fabric",
    "pink_fabric": "fabric", "plush": "fabric", "denim": "fabric", "boucle": "fabric",
    "felt_grey": "fabric", "velvet_emerald": "fabric", "velvet_blush": "fabric",
    "velvet_navy": "fabric", "outdoor_fabric": "fabric", "outdoor_stripe": "fabric",
    "rug_wool": "fabric", "damask": "fabric",
    "leather_tan": "leather", "leather_dark": "leather", "leatherette": "leather", "cognac": "leather",
    "metal": "metal", "metal_black": "metal", "chrome": "metal", "stainless": "metal",
    "brass": "metal", "gold": "metal", "steel_raw": "metal",
    "stone": "stone", "marble": "stone", "marble_vein": "stone", "travertine": "stone",
    "concrete": "concrete",
    "ceramic_white": "ceramic", "ceramic_glaze": "ceramic", "ceramic_blue": "ceramic",
    "glass": "glass", "smoked_glass": "glass", "clear_glass": "glass",
    "laminate_white": "plastic", "red_vinyl": "plastic", "retro_yellow": "plastic",
    "memphis_pink": "plastic", "memphis_teal": "plastic", "rubber": "plastic",
    "appliance": "painted", "appliance_mint": "painted", "appliance_cream": "painted",
    "white_paint": "painted", "deco_green": "painted",
    "wicker": "natural", "rattan": "natural", "macrame": "natural",
    "sheepskin": "decorative",
    # Colour names used both as upholstery and as paint.
    "cream": "auto", "sage": "auto", "rose": "auto", "pink_light": "auto", "ochre": "auto",
    "terracotta": "auto", "rust": "auto", "navy": "auto", "charcoal": "auto",
    "matte_white": "auto", "warm_grey": "auto", "dusty_blue": "auto", "mustard": "auto",
    "teal": "auto", "burnt_orange": "auto", "chalk_white": "auto", "emerald": "auto",
    "plum": "auto", "burgundy": "auto", "faded_rose": "auto", "avocado": "auto",
    # Locked: lights and screens (emission), plants, books, mirrors, camera parts.
    "lamp_glow": LOCKED, "lampshade": "shade", "fire_glow": LOCKED, "screen": LOCKED,
    "screen_on": LOCKED, "flash_white": LOCKED, "lens_glass": LOCKED, "mirror": LOCKED,
    "leaf": LOCKED, "leaf_light": LOCKED, "leaf_dark": LOCKED, "stem": LOCKED, "soil": LOCKED,
    "flower_pink": LOCKED, "flower_cream": LOCKED, "flower_orange": LOCKED,
    "flower_yellow": LOCKED, "flower_lilac": LOCKED,
    "book_rust": LOCKED, "book_sage": LOCKED, "book_blue": LOCKED, "book_cream": LOCKED,
}

# Asset types and family words that count as soft furniture for "auto" slots.
SOFT_WORDS = ["sofa", "armchair", "bed", "rug", "chair", "cushion", "pouf", "ottoman",
              "bench", "beanbag", "bean_bag", "blanket", "curtain", "pillow", "lounger",
              "daybed", "headboard", "stool", "throw", "towel", "hammock"]

def main(out):
    ids = [m["id"] for m in materials]
    assert len(ids) == len(set(ids)), "duplicate material id"
    for m in materials:
        assert m["category"] in CATEGORIES
    for k, v in SOURCE.items():
        assert v in (None, "auto") or v in CATEGORIES or v in SLOT_ONLY, k
    data = {
        "schema_version": 1,
        "categories": CATEGORIES,
        "slot_compatibility": COMPATIBILITY,
        "slot_only_categories": SLOT_ONLY,
        "soft_words": SOFT_WORDS,
        "source_materials": SOURCE,
        "materials": materials,
    }
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, indent=1, ensure_ascii=False)
        f.write("\n")
    print(f"{len(materials)} materials, {len(SOURCE)} source rules -> {out}")

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "content/materials.json")
