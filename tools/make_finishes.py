"""Writes content/finishes.json: the wall and floor finish catalogue."""
import json, sys

def hx(s):
    s = s.lstrip("#")
    return [round(int(s[i:i+2], 16) / 255, 3) for i in (0, 2, 4)]

walls, floors = [], []

def paint(id_, name, color, styles, rough=0.85):
    walls.append({"id": "wall_paint_" + id_, "name": name, "group": "paint", "kind": "paint",
                  "color": hx(color), "roughness": rough, "styles": styles})

def wpat(id_, name, group, pattern, a, b, c, scale, styles, rough=0.8, detail="", detail_mix=0.0, jitter=0.08):
    walls.append({"id": "wall_" + id_, "name": name, "group": group, "kind": "pattern", "pattern": pattern,
                  "colors": [hx(a), hx(b), hx(c)], "scale": scale, "roughness": rough, "jitter": jitter,
                  "detail": detail, "detail_mix": detail_mix, "styles": styles})

def wtex(id_, name, group, texture, tile, tint, styles, rough=0.85, normal=0.5):
    walls.append({"id": "wall_" + id_, "name": name, "group": group, "kind": "texture", "texture": texture,
                  "tile": tile, "color": hx(tint), "roughness": rough, "normal": normal, "styles": styles})

def fpat(id_, name, group, pattern, a, b, c, scale, styles, rough=0.6, detail="", detail_mix=0.0, jitter=0.08):
    floors.append({"id": "floor_" + id_, "name": name, "group": group, "kind": "pattern", "pattern": pattern,
                   "colors": [hx(a), hx(b), hx(c)], "scale": scale, "roughness": rough, "jitter": jitter,
                   "detail": detail, "detail_mix": detail_mix, "styles": styles})

def ftex(id_, name, group, texture, tile, tint, styles, rough=0.7, normal=0.6):
    floors.append({"id": "floor_" + id_, "name": name, "group": group, "kind": "texture", "texture": texture,
                   "tile": tile, "color": hx(tint), "roughness": rough, "normal": normal, "styles": styles})

# --- Wall paints (24) ---
paint("chalk_white", "Chalk white", "#EFEBE2", ["minimalist", "scandinavian", "rustic"])
paint("warm_white", "Warm white", "#F2E8D8", ["classic", "vintage"])
paint("greige", "Warm greige", "#CFC4B4", ["minimalist", "modern_luxury"])
paint("mushroom", "Mushroom", "#B3A595", ["minimalist", "industrial"])
paint("sage", "Sage green", "#8FA888", ["scandinavian", "rustic"])
paint("olive", "Olive", "#868B5C", ["mid_century", "bohemian"])
paint("dusty_blue", "Dusty blue", "#86A0BA", ["scandinavian", "vintage"])
paint("powder_blue", "Powder blue", "#A9C6DE", ["retro", "vintage"])
paint("navy", "Navy", "#2D3A52", ["modern_luxury", "classic"])
paint("forest_green", "Forest green", "#3B5444", ["classic", "modern_luxury"])
paint("teal", "Deep teal", "#2F6266", ["mid_century", "bohemian"])
paint("mint", "Mint", "#9FD6BE", ["retro"])
paint("terracotta", "Terracotta", "#B8694C", ["bohemian", "rustic"])
paint("burnt_orange", "Burnt orange", "#C46A33", ["retro", "mid_century"])
paint("mustard", "Mustard", "#D1A13C", ["mid_century", "retro"])
paint("butter", "Butter yellow", "#F0DC9C", ["vintage", "retro"])
paint("blush", "Blush pink", "#E8C3BC", ["modern_luxury", "vintage"])
paint("dusty_rose", "Dusty rose", "#C99A97", ["vintage", "bohemian"])
paint("peach", "Peach", "#F1C6A4", ["retro", "bohemian"])
paint("lavender", "Lavender", "#AE9FCB", ["vintage"])
paint("plum", "Plum", "#5E3B4F", ["bohemian", "modern_luxury"])
paint("burgundy", "Burgundy", "#6E2A33", ["classic"])
paint("slate", "Slate grey", "#646D75", ["industrial", "minimalist"])
paint("charcoal", "Charcoal", "#353537", ["industrial", "modern_luxury"])

# --- Wallpapers (14), drawn by the pattern shader ---
wpat("stripe_sage", "Wide stripe, sage", "wallpaper", "stripes", "#EDE6D6", "#9DB08F", "#000000", 0.16, ["scandinavian", "classic"])
wpat("stripe_blush", "Wide stripe, blush", "wallpaper", "stripes", "#F3E7DF", "#E4C2BA", "#000000", 0.14, ["vintage"])
wpat("pinstripe_navy", "Pinstripe, navy", "wallpaper", "pinstripe", "#2E3A55", "#C9B48A", "#000000", 0.12, ["classic", "modern_luxury"])
wpat("floral_pink", "Small floral, pink", "wallpaper", "floral", "#F3EADB", "#E2A4A6", "#C77B4A", 0.14, ["vintage", "rustic"])
wpat("floral_blue", "Small floral, blue", "wallpaper", "floral", "#EEF0EC", "#8EA8C3", "#D9B44A", 0.14, ["vintage", "scandinavian"])
wpat("botanical", "Botanical leaves", "wallpaper", "botanical", "#EEE7D7", "#6E9467", "#3F5F40", 0.22, ["bohemian", "scandinavian"])
wpat("botanical_dark", "Botanical, dark green", "wallpaper", "botanical", "#2F4436", "#7DA06E", "#C3D3A0", 0.24, ["bohemian", "modern_luxury"])
wpat("geometric", "Geometric triangles", "wallpaper", "geometric", "#EDE4D2", "#D3A03F", "#3E6E6D", 0.3, ["mid_century", "retro"])
wpat("damask", "Damask", "wallpaper", "damask", "#5A2430", "#B8935A", "#000000", 0.32, ["classic"])
wpat("damask_cream", "Damask, cream", "wallpaper", "damask", "#EFE6D2", "#D7C49B", "#000000", 0.32, ["classic", "vintage"])
wpat("gingham", "Gingham, blue", "wallpaper", "gingham", "#F4F2EC", "#9DB6D0", "#6F8FB5", 0.08, ["rustic", "vintage"])
wpat("deco_fans", "Art deco fans", "wallpaper", "deco_fans", "#22303F", "#C8A660", "#E0C987", 0.28, ["vintage", "modern_luxury"])
wpat("circles_70s", "70s circles", "wallpaper", "circles_70s", "#E9DCC0", "#C56A2D", "#7A4B2A", 0.3, ["retro", "mid_century"])
wpat("memphis", "Memphis", "wallpaper", "memphis", "#F4F2EC", "#E97FA3", "#41B8B1", 0.28, ["retro"])

# --- Panelling and tile (12) ---
wpat("panel_oak", "Oak panelling", "panelling", "wood_panel", "#C89B6E", "#B78A5E", "#6E4F36", 0.16, ["rustic", "scandinavian"], detail="Wood098", detail_mix=0.6)
wpat("panel_walnut", "Walnut panelling", "panelling", "wood_panel", "#6B4A35", "#5C3F2D", "#2E2019", 0.2, ["mid_century", "classic"], detail="Wood098", detail_mix=0.6)
wpat("wainscot_sage", "Wainscoting, white and sage", "panelling", "wainscot", "#8FA888", "#F1EDE4", "#E5DFD2", 0.6, ["classic", "scandinavian"])
wpat("wainscot_navy", "Wainscoting, navy and cream", "panelling", "wainscot", "#EFE7D6", "#33415C", "#2A3549", 0.6, ["classic", "modern_luxury"])
wpat("wainscot_blush", "Wainscoting, blush", "panelling", "wainscot", "#F3E8E0", "#D9AFA8", "#C99A93", 0.55, ["vintage"])
wpat("beadboard_white", "Beadboard, white", "panelling", "beadboard", "#F0ECE3", "#000000", "#000000", 0.09, ["rustic", "scandinavian"])
wpat("beadboard_sage", "Beadboard, sage", "panelling", "beadboard", "#8FA888", "#000000", "#000000", 0.09, ["rustic"])
wpat("subway_white", "Subway tile, white", "tile", "subway", "#F2F1EC", "#B9B4AA", "#000000", 0.5, ["minimalist", "industrial"], rough=0.25, jitter=0.03)
wpat("subway_green", "Subway tile, green", "tile", "subway", "#6F8F78", "#E8E3D8", "#000000", 0.5, ["vintage", "retro"], rough=0.25, jitter=0.05)
wpat("zellige_green", "Zellige tile, green", "tile", "zellige", "#3F7A62", "#5C9A7E", "#D9D4C7", 0.1, ["bohemian", "modern_luxury"])
wpat("zellige_blue", "Zellige tile, blue", "tile", "zellige", "#3E6C8E", "#5C8BAE", "#D9D4C7", 0.1, ["bohemian"])
wtex("bath_tile", "Bathroom tile", "tile", "Tiles141", 0.7, "#EDEDEA", ["minimalist"], rough=0.3, normal=0.35)

# --- Brick, stone and plaster (10) ---
wpat("brick_red", "Exposed brick", "stone", "brick", "#9A5440", "#B0A596", "#6E3A2C", 0.5, ["industrial", "rustic"], rough=0.95, jitter=0.1)
wpat("brick_white", "Whitewashed brick", "stone", "brick", "#E9E4DA", "#B9AF9F", "#D3CABB", 0.5, ["scandinavian", "rustic"], rough=0.95)
wpat("concrete", "Concrete", "stone", "concrete", "#A2A7AA", "#8A9094", "#000000", 1.2, ["industrial", "minimalist"], rough=0.9)
wpat("limewash_sand", "Limewash, sand", "stone", "limewash", "#DCCDB3", "#B9A27E", "#000000", 1.6, ["minimalist", "bohemian"], rough=0.95)
wpat("limewash_terracotta", "Limewash, terracotta", "stone", "limewash", "#C98A6C", "#A0603F", "#000000", 1.6, ["bohemian", "rustic"], rough=0.95)
wpat("limewash_grey", "Limewash, grey", "stone", "limewash", "#BDBDB8", "#959790", "#000000", 1.6, ["minimalist", "industrial"], rough=0.95)
wpat("marble_white", "Marble slab, white", "stone", "marble", "#EEECE8", "#9C9A98", "#000000", 1.2, ["modern_luxury", "classic"], rough=0.2)
wpat("marble_green", "Marble slab, green", "stone", "marble", "#2F5145", "#D7E0D6", "#000000", 1.0, ["modern_luxury"], rough=0.2)
wpat("cork", "Cork", "stone", "cork", "#B88B5E", "#8F6640", "#000000", 1.0, ["mid_century", "retro"], rough=1.0)
wtex("plaster", "Natural plaster", "stone", "Plaster001", 2.5, "#FFFFFF", ["rustic", "minimalist"], rough=0.9, normal=0.6)

# --- Floors: wood (14) ---
ftex("oak_light", "Light oak", "wood", "WoodFloor051", 2.0, "#F4E2CC", ["scandinavian", "minimalist"])
ftex("oak", "Oak", "wood", "WoodFloor051", 2.0, "#D9BC9E", ["rustic", "classic"])
ftex("honey", "Honey pine", "wood", "WoodFloor051", 2.0, "#E8B77E", ["rustic", "retro"])
ftex("walnut", "Walnut", "wood", "WoodFloor051", 2.0, "#8C6A54", ["mid_century", "classic"])
fpat("ash_grey", "Grey-washed ash", "wood", "boards", "#B9B8B2", "#A9A8A2", "#77766F", 0.18, ["minimalist", "industrial"], detail="Wood098", detail_mix=0.55, jitter=0.05)
ftex("ebony", "Ebony stain", "wood", "WoodFloor051", 2.0, "#5A4A42", ["modern_luxury", "industrial"])
fpat("boards_white", "Painted boards, white", "wood", "boards", "#EAE5DB", "#DED7CA", "#B9B0A2", 0.2, ["scandinavian", "rustic"], detail="Wood098", detail_mix=0.25, jitter=0.03)
fpat("boards_grey", "Painted boards, grey", "wood", "boards", "#9C9A94", "#8E8C86", "#6C6A65", 0.2, ["rustic", "vintage"], detail="Wood098", detail_mix=0.25, jitter=0.03)
fpat("wide_oak", "Wide oak planks", "wood", "boards", "#C29470", "#B08363", "#5E4330", 0.24, ["rustic", "scandinavian"], detail="Wood098", detail_mix=0.7)
fpat("reclaimed", "Reclaimed planks", "wood", "boards", "#8A6448", "#6B4C37", "#33261D", 0.18, ["industrial", "rustic"], detail="Wood098", detail_mix=0.8, jitter=0.18)
fpat("herringbone_oak", "Herringbone, oak", "wood", "herringbone", "#C99C72", "#B88B63", "#6A4D36", 0.09, ["classic", "scandinavian"], detail="Wood098", detail_mix=0.6)
fpat("herringbone_walnut", "Herringbone, walnut", "wood", "herringbone", "#7A5541", "#6A4836", "#2E2019", 0.09, ["classic", "modern_luxury"], detail="Wood098", detail_mix=0.6)
fpat("chevron_oak", "Chevron, oak", "wood", "chevron", "#C9A07A", "#B58C66", "#6A4D36", 0.45, ["modern_luxury", "classic"], detail="Wood098", detail_mix=0.6)
fpat("parquet", "Parquet squares", "wood", "parquet", "#B98A60", "#A57650", "#5A3E2A", 0.5, ["vintage", "mid_century"], detail="Wood098", detail_mix=0.6)

# --- Floors: stone and tile (16) ---
fpat("marble_white", "White marble", "stone", "marble", "#EFEDE9", "#9D9B99", "#000000", 1.4, ["modern_luxury", "classic"], rough=0.15)
fpat("marble_green", "Green marble", "stone", "marble", "#2E5044", "#D3DED3", "#000000", 1.2, ["modern_luxury"], rough=0.15)
fpat("marble_black", "Black marble", "stone", "marble", "#232325", "#B9B4AC", "#000000", 1.2, ["modern_luxury", "industrial"], rough=0.15)
fpat("terrazzo", "Terrazzo", "stone", "terrazzo", "#E8E3DA", "#B4AFA6", "#C98F6E", 0.5, ["mid_century", "retro"], rough=0.3)
fpat("terrazzo_pink", "Terrazzo, pink", "stone", "terrazzo", "#EBCFC6", "#FFFFFF", "#8E9E8F", 0.5, ["retro", "modern_luxury"], rough=0.3)
fpat("concrete", "Polished concrete", "stone", "concrete", "#9A9D9E", "#84878A", "#000000", 1.5, ["industrial", "minimalist"], rough=0.35)
fpat("checker_bw", "Checkerboard, black and white", "stone", "checker", "#EEEBE5", "#2A2A2C", "#9E9A93", 0.35, ["vintage", "retro", "classic"], rough=0.3)
fpat("checker_green", "Checkerboard, green and cream", "stone", "checker", "#EDE5D2", "#4F6E58", "#9E9A93", 0.35, ["vintage", "bohemian"], rough=0.3)
fpat("hex_white", "Hexagon tile, white", "stone", "hexagon", "#F1F0EC", "#9F9C95", "#000000", 0.25, ["vintage", "minimalist"], rough=0.3, jitter=0.03)
fpat("hex_terracotta", "Hexagon tile, terracotta", "stone", "hexagon", "#B8694C", "#D9CFC0", "#000000", 0.3, ["bohemian", "rustic"], rough=0.6, jitter=0.1)
fpat("encaustic_blue", "Encaustic tile, blue", "stone", "encaustic", "#EFE8DA", "#3E6C8E", "#24364B", 0.2, ["bohemian", "vintage"], rough=0.4)
fpat("encaustic_terracotta", "Encaustic tile, terracotta", "stone", "encaustic", "#EFE3CE", "#B8694C", "#4A5A48", 0.2, ["bohemian", "rustic"], rough=0.4)
fpat("terracotta", "Terracotta tile", "stone", "tiles", "#B66A4A", "#CFC2B0", "#8E4A30", 0.3, ["rustic", "bohemian"], rough=0.75, jitter=0.12)
fpat("slate", "Slate tile", "stone", "tiles", "#4C5053", "#3A3C3E", "#2E3236", 0.45, ["industrial", "rustic"], rough=0.6, jitter=0.1)
fpat("porcelain", "Large porcelain tile", "stone", "tiles", "#E2DED6", "#C9C4BA", "#D8D2C6", 0.6, ["minimalist", "modern_luxury"], rough=0.25, jitter=0.02)
fpat("limestone", "Limestone flags", "stone", "tiles", "#D9CFBD", "#B7AC98", "#C8BBA4", 0.6, ["rustic", "classic"], rough=0.8, jitter=0.07)
ftex("bath_tile", "Bathroom tile", "stone", "Tiles141", 0.9, "#E4E2DD", ["minimalist"], rough=0.35, normal=0.5)

# --- Floors: soft (8) ---
for cid, name, col, styles in (("cream", "Carpet, cream", "#E8DFCF", ["classic", "minimalist"]),
                               ("grey", "Carpet, grey", "#9C9FA2", ["minimalist", "scandinavian"]),
                               ("navy", "Carpet, navy", "#3A4560", ["classic", "modern_luxury"]),
                               ("sage", "Carpet, sage", "#86A07C", ["scandinavian", "vintage"]),
                               ("blush", "Carpet, blush", "#D9B3AC", ["vintage", "modern_luxury"]),
                               ("rust", "Carpet, 70s rust", "#A2542C", ["retro", "mid_century"])):
    ftex("carpet_" + cid, name, "soft", "Carpet016", 0.6, col, styles, rough=1.0, normal=0.9)
    floors[-1]["albedo_texture"] = False
fpat("cork", "Cork", "soft", "cork", "#B88B5E", "#936A43", "#000000", 1.0, ["mid_century", "retro"], rough=0.9)
fpat("sisal", "Sisal", "soft", "sisal", "#CDB58D", "#A88E66", "#000000", 1.0, ["bohemian", "scandinavian"], rough=1.0)

doc = {"schema_version": 1,
       "notes": "Wall and floor finishes the player can pick per room. kind: paint (flat colour on plaster relief), texture (CC0 photo texture from assets/textures, tinted), pattern (drawn by shaders/finish_pattern.gdshader). Colours are sRGB 0-1. styles links each finish to the style libraries.",
       "groups": {"walls": {"paint": "Paint", "wallpaper": "Wallpaper", "panelling": "Panelling", "tile": "Tile", "stone": "Brick, stone and plaster"},
                  "floors": {"wood": "Wood", "stone": "Stone and tile", "soft": "Soft"}},
       "walls": walls, "floors": floors}
ids = [f["id"] for f in walls + floors]
assert len(ids) == len(set(ids)), "duplicate ids"
with open(sys.argv[1], "w", encoding="utf-8", newline="\n") as fh:
    json.dump(doc, fh, indent=1)
    fh.write("\n")
print(len(walls), "walls", len(floors), "floors")
