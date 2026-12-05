"""Style library 1: minimalist. Few lines, flat handleless fronts, nothing on show.
Palette: matte white, pale ash, warm grey, black steel, linen (docs/STYLE_LIBRARIES_PLAN.md)."""

import math

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, rng
from parts import leaf_crown, pot, shade, upholstered_seat

STYLE = "minimalist"


def _slab_legs(a, mat, w, d, h, t=0.03, inset=0.0):
    """Two solid slab ends (sled look) under a top at height h."""
    for sx in (-1, 1):
        a.box(mat, (t, d, h), (sx * (w / 2 - inset - t / 2), 0, h / 2))


def _frame_legs(a, w, d, h, t=0.018, mat="metal_black"):
    """Thin square-tube rectangle frames at each end."""
    for sx in (-1, 1):
        x = sx * (w / 2 - t / 2)
        for sy in (-1, 1):
            a.box(mat, (t, t, h), (x, sy * (d / 2 - t / 2), h / 2))
        a.box(mat, (t, d, t), (x, 0, t / 2))


def _flat_fronts(a, w, d, z0, z1, n, mat, y=None, gap=0.004):
    """Handleless fronts with shadow gaps and finger grooves along the top edge."""
    y = -d / 2 if y is None else y
    fw = w / n
    for k in range(n):
        x = -w / 2 + fw * (k + 0.5)
        a.box(mat, (fw - gap, 0.018, z1 - z0 - gap), (x, y - 0.009, (z0 + z1) / 2))
        a.box("warm_grey", (fw - gap - 0.02, 0.004, 0.012), (x, y - 0.019, z1 - 0.02))


def sofa_minimal_01(a):
    # Low, deep three-seater on a recessed plinth: one long seat cushion, square arms.
    w, d = 2.2, 0.95
    a.box("metal_black", (w - 0.2, d - 0.2, 0.06), (0, 0, 0.03))
    a.box("warm_grey", (w, d, 0.24), (0, 0, 0.18), bevel=0.02)
    for sx in (-1, 1):
        a.add(cushion((0.14, d, 0.32), (sx * (w / 2 - 0.07), 0, 0.46), round_=0.03, crown=0.02), "warm_grey")
    a.add(cushion((w - 0.28, 0.2, 0.42), (0, d / 2 - 0.1, 0.51), round_=0.04, crown=0.04), "warm_grey")
    a.add(cushion((w - 0.3, d - 0.22, 0.14), (0, -0.1, 0.37), round_=0.04, crown=0.08), "warm_grey")
    for k, x in enumerate((-0.55, 0.55)):
        a.add(cushion((0.5, 0.16, 0.4), (x, d / 2 - 0.27, 0.6), round_=0.05, crown=0.25, rot=(-0.2, 0, 0)), ("linen", "matte_white")[k])


def armchair_minimal_01(a):
    # Cube armchair: square arms and back, one seat cushion, on a black recess.
    w, d = 0.82, 0.85
    a.box("metal_black", (w - 0.14, d - 0.14, 0.05), (0, 0, 0.025))
    a.box("warm_grey", (w, d, 0.24), (0, 0, 0.17), bevel=0.02)
    for sx in (-1, 1):
        a.add(cushion((0.13, d, 0.3), (sx * (w / 2 - 0.065), 0, 0.44), round_=0.03, crown=0.02), "warm_grey")
    a.add(cushion((w - 0.26, 0.18, 0.4), (0, d / 2 - 0.09, 0.49), round_=0.04, crown=0.04), "warm_grey")
    a.add(cushion((w - 0.27, d - 0.2, 0.13), (0, -0.09, 0.355), round_=0.04, crown=0.08), "warm_grey")


def coffee_table_minimal_01(a):
    # Low white slab table with a recessed black base; a single book and a bowl.
    a.box("metal_black", (0.9, 0.42, 0.24), (0, 0, 0.12))
    a.box("matte_white", (1.2, 0.6, 0.12), (0, 0, 0.3), bevel=0.004)
    a.box("warm_grey", (0.22, 0.16, 0.025), (-0.3, 0.05, 0.3725), rot=(0, 0, 0.1), bevel=0.003)
    a.add(lathe([(0.03, 0.0), (0.09, 0.045), (0.095, 0.05), (0.085, 0.05), (0.025, 0.006), (0.0, 0.006)], at=(0.32, -0.05, 0.36), segments=20), "ceramic_white")


def side_table_minimal_01(a):
    # Round ash top on a single black steel tube and a thin base disc.
    a.add(cylinder(0.2, 0.008, (0, 0, 0.004), segments=28), "metal_black")
    a.add(cylinder(0.018, 0.5, (0, 0, 0.26), segments=12), "metal_black")
    a.add(cylinder(0.22, 0.025, (0, 0, 0.5225), segments=32, bevel=0.004), "ash")


def tv_unit_minimal_01(a):
    # Long floating-look low board: two handleless drawers each side, open centre.
    w, d, h = 1.8, 0.4, 0.42
    a.box("metal_black", (w - 0.3, d - 0.1, 0.08), (0, 0, 0.04))
    a.box("matte_white", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.003)
    for sx in (-1, 1):
        _flat_fronts(a, 0.6, d, 0.1, h - 0.02, 1, "matte_white", y=-d / 2)
        a.box("matte_white", (0.6, 0.018, h - 0.12), (sx * 0.6, -d / 2 - 0.009, 0.08 + (h - 0.08) / 2))
        a.box("warm_grey", (0.58, 0.004, 0.012), (sx * 0.6, -d / 2 - 0.019, h - 0.03))
    a.box("warm_grey", (0.56, d - 0.04, h - 0.14), (0, -0.01, 0.08 + (h - 0.08) / 2))
    a.box("ash", (0.18, 0.1, 0.06), (0.1, -0.05, 0.18), bevel=0.01)


def bookshelf_minimal_01(a):
    # Thin black steel frame with ash shelves; a few book piles and a vase, lots of air.
    w, d, h = 0.9, 0.35, 1.9
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.018, 0.018, h), (sx * (w / 2 - 0.009), sy * (d / 2 - 0.009), h / 2))
    zs = (0.05, 0.5, 0.95, 1.4, 1.87)
    for z in zs:
        a.box("ash", (w, d, 0.025), (0, 0, z))
    for k, z in enumerate(zs[:-1]):
        n = 4 + (k % 2) * 2
        for b in range(n):
            a.box(("matte_white", "warm_grey", "linen", "ash")[b % 4], (0.025, 0.22, 0.24 - 0.01 * (b % 3)),
                  ((-0.35 if k % 2 else 0.12) + b * 0.03, 0.02, z + 0.0125 + 0.12 - 0.005 * (b % 3)))
    a.add(lathe([(0.04, 0.0), (0.06, 0.08), (0.03, 0.18), (0.035, 0.2)], at=(-0.25, 0.0, 0.9625), segments=16), "ceramic_white")


def floor_lamp_minimal_01(a):
    # Black tube floor lamp, slim arc over to a small white dome.
    a.add(cylinder(0.15, 0.02, (0, 0, 0.01), segments=24), "metal_black")
    a.add(tube([(0, 0, 0.02), (0, 0, 1.3), (0.06, 0, 1.6), (0.3, 0, 1.75), (0.42, 0, 1.68)], 0.012, 8), "metal_black")
    shade(a, "matte_white", 0.13, 0.04, 0.12, 1.53, style="dome")
    for v in a.parts[-2:]:
        pass


def table_lamp_minimal_01(a):
    # White glass globe on a short black cylinder.
    a.add(cylinder(0.06, 0.12, (0, 0, 0.06), segments=20), "metal_black")
    a.add(sphere(0.12, (0, 0, 0.23), segments=20, rings=14), "lamp_glow")


def rug_minimal_01(a):
    # Plain warm-grey wool rug with a thin bound edge.
    a.add(prism(rounded_rect(2.4, 1.7, 0.03, 3), 0.012, at=(0, 0, 0.006), axis="Z"), "felt_grey")
    a.add(prism(rounded_rect(2.3, 1.6, 0.03, 3), 0.002, at=(0, 0, 0.0125), axis="Z"), "warm_grey")


def wall_art_minimal_01(a):
    # Large thin black frame with a white mount and one ink arc.
    a.box("metal_black", (0.8, 0.025, 1.0), (0, 0, 0.5))
    a.box("matte_white", (0.74, 0.004, 0.94), (0, -0.0135, 0.5))
    pts = [(math.cos(t) * 0.18, -0.017, 0.5 + math.sin(t) * 0.18) for t in [math.pi * k / 12 for k in range(13)]]
    a.add(tube(pts, 0.006, 6), "charcoal")


def plant_minimal_01(a):
    # Tall snake plant in a white cylinder pot.
    pot(a, "matte_white", 0.16, 0.36, shape="cylinder", rim=False)
    rr = rng(41)
    for k in range(11):
        ang = 2 * math.pi * k / 11 + rr.uniform(-0.2, 0.2)
        r = rr.uniform(0.0, 0.09)
        x, y = math.cos(ang) * r, math.sin(ang) * r
        hgt = rr.uniform(0.45, 0.8)
        blade = prism([(-0.03, 0.0), (0.03, 0.0), (0.025, hgt * 0.8), (0.0, hgt)], 0.008, at=(x, y, 0.34), axis="Y", rot=(rr.uniform(-0.15, 0.15), rr.uniform(-0.15, 0.15), ang))
        a.add(blade, ("leaf_dark", "leaf")[k % 2])


def dining_table_minimal_01(a):
    # Ash slab table on two thin black rectangle frames.
    _frame_legs(a, 1.7, 0.85, 0.725)
    a.box("ash", (1.8, 0.9, 0.025), (0, 0, 0.7375), bevel=0.003)


def dining_chair_minimal_01(a):
    # Black steel frame chair with an ash seat and a plain ash back panel.
    for sx in (-1, 1):
        for sy in (-1, 1):
            hgt = 0.82 if sy > 0 else 0.45
            a.box("metal_black", (0.016, 0.016, hgt), (sx * 0.2, sy * 0.2, hgt / 2))
        a.box("metal_black", (0.016, 0.4, 0.016), (sx * 0.2, 0, 0.12))
    a.box("ash", (0.44, 0.44, 0.022), (0, 0, 0.461), bevel=0.004)
    a.box("ash", (0.42, 0.02, 0.2), (0, 0.2, 0.7), bevel=0.004)


def sideboard_minimal_01(a):
    # White sideboard, four handleless doors, black plinth set back.
    w, d, h = 1.8, 0.45, 0.78
    a.box("metal_black", (w - 0.1, d - 0.1, 0.08), (0, 0, 0.04))
    a.box("matte_white", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.003)
    _flat_fronts(a, w - 0.01, d, 0.085, h - 0.005, 4, "matte_white")
    a.add(lathe([(0.04, 0.0), (0.07, 0.1), (0.05, 0.25), (0.02, 0.3), (0.025, 0.32)], at=(0.55, 0.0, h), segments=18), "warm_grey")
    a.box("ash", (0.3, 0.2, 0.02), (-0.4, 0.0, h + 0.01), bevel=0.003)


def pendant_lamp_minimal_01(a):
    # Ceiling pendant: thin cord to a matte white cone shade. Origin at the ceiling (top).
    a.add(cylinder(0.05, 0.02, (0, 0, 0.99), segments=16), "matte_white")
    a.add(cylinder(0.003, 0.6, (0, 0, 0.68), segments=6), "charcoal")
    a.add(lathe([(0.025, 0.0), (0.2, -0.24), (0.198, -0.245), (0.02, -0.01)], at=(0, 0, 0.38), segments=28), "matte_white")
    a.add(cylinder(0.19, 0.004, (0, 0, 0.14), segments=24), "lamp_glow")


def bed_double_minimal_01(a):
    # Low platform bed: wide ash base, padded grey headboard panel, crisp white linen.
    w, l = 1.8, 2.1
    a.box("metal_black", (w - 0.3, l - 0.3, 0.06), (0, 0, 0.03))
    a.box("ash", (w + 0.1, l + 0.05, 0.16), (0, 0, 0.14), bevel=0.006)
    a.add(cushion((w - 0.04, l - 0.1, 0.22), (0, -0.04, 0.33), round_=0.05, crown=0.05), "matte_white")
    a.add(cushion((w + 0.02, 1.25, 0.06), (0, -0.4, 0.46), round_=0.04, crown=0.3), "linen")
    a.box("linen", (w + 0.04, 1.2, 0.18), (0, -0.4, 0.37), bevel=0.04)
    for sx in (-1, 1):
        a.add(cushion((0.7, 0.36, 0.13), (sx * 0.4, l / 2 - 0.3, 0.51), round_=0.06, crown=0.4, rot=(0.25, 0, 0)), "matte_white")
    a.box("warm_grey", (w + 0.1, 0.08, 0.75), (0, l / 2 + 0.04, 0.6), bevel=0.02)


def nightstand_minimal_01(a):
    # Floating-look white box with one handleless drawer, on a black recess.
    a.box("metal_black", (0.36, 0.28, 0.12), (0, 0, 0.06))
    a.box("matte_white", (0.45, 0.38, 0.32), (0, 0, 0.28), bevel=0.003)
    _flat_fronts(a, 0.44, 0.38, 0.125, 0.435, 1, "matte_white")
    a.add(sphere(0.06, (0.1, 0.0, 0.5), segments=14, rings=10), "lamp_glow")
    a.add(cylinder(0.035, 0.06, (0.1, 0.0, 0.47), segments=14), "metal_black")


def wardrobe_minimal_01(a):
    # Tall white handleless wardrobe, three doors with top finger grooves, plinth set back.
    w, d, h = 1.5, 0.6, 2.2
    a.box("metal_black", (w - 0.06, d - 0.06, 0.06), (0, 0, 0.03))
    a.box("matte_white", (w, d, h - 0.06), (0, 0, 0.06 + (h - 0.06) / 2), bevel=0.003)
    fw = w / 3
    for k in range(3):
        x = -w / 2 + fw * (k + 0.5)
        a.box("matte_white", (fw - 0.004, 0.018, h - 0.07), (x, -d / 2 - 0.009, 0.06 + (h - 0.06) / 2))
        a.box("warm_grey", (0.004, 0.006, 0.5), (x + (fw / 2 - 0.03) * (1 if k != 1 else -1), -d / 2 - 0.02, 1.1))


def dresser_minimal_01(a):
    # Ash dresser: six flush drawers in two columns with cut finger pulls, on thin black legs.
    w, d, h = 1.2, 0.45, 0.8
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.018, 0.018, 0.16), (sx * (w / 2 - 0.03), sy * (d / 2 - 0.03), 0.08))
    a.box("ash", (w, d, h - 0.16), (0, 0, 0.16 + (h - 0.16) / 2), bevel=0.003)
    for col in (-1, 1):
        for row in range(3):
            z0 = 0.165 + row * (h - 0.17) / 3
            z1 = z0 + (h - 0.17) / 3 - 0.004
            x = col * w / 4
            a.box("ash", (w / 2 - 0.006, 0.018, z1 - z0), (x, -d / 2 - 0.009, (z0 + z1) / 2))
            a.box("wood_dark", (0.12, 0.006, 0.018), (x, -d / 2 - 0.019, z1 - 0.022))


def desk_minimal_01(a):
    # White desk top on black sled frames, one slim drawer, laptop closed on top.
    _frame_legs(a, 1.3, 0.62, 0.735)
    a.box("matte_white", (1.4, 0.65, 0.025), (0, 0, 0.7475), bevel=0.003)
    a.box("matte_white", (0.5, 0.5, 0.06), (0.3, 0.0, 0.705))
    a.box("warm_grey", (0.34, 0.24, 0.016), (-0.1, -0.05, 0.768), bevel=0.004)


def desk_chair_minimal_01(a):
    # Grey felt shell on a black four-star base with glides.
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        a.add(tube([(0, 0, 0.1), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.03)], 0.014, 6), "metal_black")
        a.add(cylinder(0.02, 0.015, (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.0075), segments=8), "rubber")
    a.add(cylinder(0.025, 0.34, (0, 0, 0.27), segments=10), "metal_black")
    a.add(cushion((0.48, 0.46, 0.06), (0, 0, 0.46), round_=0.03, crown=0.15), "felt_grey")
    prof = [(0.24 * math.cos(t), 0.2 * math.sin(t)) for t in [math.pi * k / 16 for k in range(17)]]
    a.add(prism([(u, v + 0.52) for u, v in prof] + [(-0.24, 0.52)], 0.04, at=(0, 0.21, 0.0), axis="Y", rot=(0.12, 0, 0)), "felt_grey")
    a.box("felt_grey", (0.46, 0.04, 0.12), (0, 0.21, 0.55), rot=(0.12, 0, 0), bevel=0.015)


def _fam(type_, group, category, room, target, budget, build, name, desc, collision="box", tol=0.15, notes=""):
    return {"family": "%s_minimal" % type_, "type": type_, "style": STYLE, "group": group, "category": category, "room": room,
            "replaces": "(style library)", "priority": 3, "target": target, "tolerance": tol, "tri_budget": budget,
            "collision": collision, "notes": notes,
            "variants": [{"id": "%s_minimal_01" % type_, "name": name, "build": build, "desc": desc}]}


FAMILIES = [
    _fam("sofa", "living", "furniture", "living", (2.2, 0.95, None), 4000, sofa_minimal_01, "Minimal low sofa", "Low deep grey three-seater on a recessed black plinth, two plain cushions."),
    _fam("armchair", "living", "furniture", "living", (0.82, 0.85, None), 3000, armchair_minimal_01, "Minimal cube armchair", "Square grey cube armchair on a black recess."),
    _fam("coffee_table", "living", "furniture", "living", (1.2, 0.6, None), 2000, coffee_table_minimal_01, "Minimal slab coffee table", "Low white slab table on a recessed black base, one book and a bowl."),
    _fam("side_table", "living", "furniture", "living", (0.44, 0.44, 0.535), 1000, side_table_minimal_01, "Minimal pedestal side table", "Round ash top on a single black steel stem."),
    _fam("tv_unit", "living", "furniture", "living", (1.8, 0.4, 0.42), 2000, tv_unit_minimal_01, "Minimal low TV board", "Long white low board with handleless drawers and an open grey centre."),
    _fam("bookshelf", "living", "furniture", "living, study", (0.9, 0.35, 1.9), 4000, bookshelf_minimal_01, "Minimal steel bookshelf", "Thin black frame with ash shelves, a few books and a vase."),
    _fam("floor_lamp", "lighting", "decor", "living", (None, None, 1.8), 1500, floor_lamp_minimal_01, "Minimal arc floor lamp", "Black tube lamp arcing to a small white dome.", collision="cylinder"),
    _fam("table_lamp", "lighting", "decor", "bedroom, living", (None, None, None), 1000, table_lamp_minimal_01, "Minimal globe lamp", "White glass globe on a short black base.", collision="cylinder"),
    _fam("rug", "living", "decor", "living, bedroom", (2.4, 1.7, None), 400, rug_minimal_01, "Minimal grey rug", "Plain warm-grey wool rug with a bound edge.", collision="none"),
    _fam("wall_art", "decor", "decor", "any wall", (0.8, None, 1.0), 400, wall_art_minimal_01, "Minimal ink arc print", "Large thin black frame with one ink arc on white. Hangs on a wall; origin at the bottom.", collision="none"),
    _fam("plant", "plants", "plants", "living, bedroom", (None, None, None), 2000, plant_minimal_01, "Snake plant", "Tall snake plant in a white cylinder pot.", collision="cylinder"),
    _fam("dining_table", "dining", "furniture", "dining", (1.8, 0.9, 0.75), 1000, dining_table_minimal_01, "Minimal dining table", "Ash slab top on two thin black rectangle frames."),
    _fam("dining_chair", "dining", "furniture", "dining", (0.44, 0.44, 0.82), 1000, dining_chair_minimal_01, "Minimal dining chair", "Black steel frame chair with an ash seat and back panel."),
    _fam("sideboard", "dining", "furniture", "dining, living", (1.8, 0.45, None), 1500, sideboard_minimal_01, "Minimal sideboard", "White handleless four-door sideboard with a vase and a tray."),
    _fam("pendant_lamp", "lighting", "decor", "ceiling", (None, None, 1.0), 1000, pendant_lamp_minimal_01, "Minimal cone pendant", "Matte white cone pendant on a thin cord. Ceiling lamp: the top of the model touches the ceiling.", collision="none"),
    _fam("bed_double", "bedroom", "furniture", "bedroom", (None, None, None), 3000, bed_double_minimal_01, "Minimal platform bed", "Low ash platform bed with a grey padded headboard and white linen."),
    _fam("nightstand", "bedroom", "furniture", "bedroom", (0.45, 0.38, None), 800, nightstand_minimal_01, "Minimal nightstand", "White handleless box with one drawer and a globe light."),
    _fam("wardrobe", "bedroom", "furniture", "bedroom", (1.5, 0.6, 2.2), 600, wardrobe_minimal_01, "Minimal wardrobe", "Tall white three-door handleless wardrobe."),
    _fam("dresser", "bedroom", "furniture", "bedroom", (1.2, 0.45, 0.8), 1000, dresser_minimal_01, "Minimal ash dresser", "Six flush ash drawers with cut pulls on thin black legs."),
    _fam("desk", "study", "furniture", "study", (1.4, 0.65, 0.76), 600, desk_minimal_01, "Minimal desk", "White desk on black sled frames with a slim drawer and a closed laptop."),
    _fam("desk_chair", "study", "furniture", "study", (None, None, None), 1500, desk_chair_minimal_01, "Minimal felt task chair", "Grey felt shell on a black four-star base."),
]

from families.style_common import attach  # noqa: E402
from families.style_minimalist_more import MORE  # noqa: E402

attach(FAMILIES, "minimal", MORE)
