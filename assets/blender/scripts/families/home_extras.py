"""Backlog batches 7-8: indoor pieces that had no model of their own yet
(sideboard, side table, bed bench, shoe bench, wall shelf, wall clock)."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import cabinet, leg_set, table_top, turned_leg, pot, leaf_crown

# --- Sideboards (1.60 x 0.45 x 0.75) ------------------------------------------------


def sideboard_01(a):
    # Oak sideboard: four slatted doors on tapered legs, brass pulls.
    cabinet(a, 1.6, 0.45, 0.75, body="oak", front="oak", columns=(("slats",), ("slats",), ("slats",), ("slats",)),
            leg_h=0.16, legs="tapered", leg_mat="oak", handle="none")
    for x in (-0.6, -0.2, 0.2, 0.6):
        a.add(cylinder(0.007, 0.09, (x + (0.16 if x < 0 else -0.16), -0.245, 0.47), segments=8), "brass")


def sideboard_02(a):
    # Walnut credenza: door, three drawers, door; low and long on hairpins.
    cabinet(a, 1.6, 0.45, 0.72, body="wood_walnut", front="wood_walnut", columns=(("door",), ("drawer", "drawer", "drawer"), ("door",)),
            leg_h=0.2, legs="hairpin", leg_mat="metal_black", handle="cutout")


def sideboard_03(a):
    # Cream painted buffet: glass doors over drawers, turned feet, oak top.
    cabinet(a, 1.6, 0.45, 0.78, body="white_paint", front="appliance_cream", top="oak",
            columns=(("glass", "drawer"), ("glass", "drawer")), leg_h=0.12, legs="turned", leg_mat="white_paint",
            handle="knob", handle_mat="brass")
    # Plates seen behind the glass.
    for x in (-0.55, -0.4, 0.4, 0.55):
        a.add(cylinder(0.08, 0.012, (x, 0.08, 0.52), segments=16, axis="Y", rot=(0.15, 0, 0)), "ceramic_white")


# --- Side tables (0.45 x 0.45 x 0.50) ------------------------------------------------


def side_table_01(a):
    # Round oak top, three splayed legs, a lower shelf.
    a.add(cylinder(0.225, 0.03, (0, 0, 0.485), segments=32, bevel=0.008), "oak")
    a.add(cylinder(0.17, 0.02, (0, 0, 0.18), segments=28, bevel=0.005), "oak")
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.2, s * 0.2, 0.0), (c * 0.15, s * 0.15, 0.47)], 0.016, 10), "oak")


def side_table_02(a):
    # Rattan drum with a wooden lid.
    prof = [(0.19, 0.0), (0.21, 0.08), (0.215, 0.25), (0.21, 0.42), (0.2, 0.47)]
    a.add(lathe(prof, segments=28), "rattan")
    for z, r in ((0.08, 0.21), (0.25, 0.215), (0.42, 0.21)):
        a.add(torus(r, 0.005, at=(0, 0, z), segments=28, minor_segments=4), "wicker")
    a.add(cylinder(0.225, 0.035, (0, 0, 0.4825), segments=32, bevel=0.01), "wood_mid")


def side_table_03(a):
    # C-shaped black metal frame, walnut top that slides over a sofa arm.
    a.add(prism(rounded_rect(0.36, 0.34, 0.06, 4), 0.012, at=(0, 0.04, 0.006), axis="Z"), "metal_black")
    a.box("metal_black", (0.03, 0.03, 0.48), (0, 0.17, 0.24))
    a.box("metal_black", (0.03, 0.2, 0.02), (0, 0.08, 0.47))
    a.add(prism(rounded_rect(0.45, 0.42, 0.06, 4), 0.025, at=(0, 0.0, 0.4875), axis="Z"), "wood_walnut")


# --- Bed benches (1.60 x 0.45 x 0.45) -----------------------------------------------


def bed_bench_01(a):
    # Upholstered linen bench with button tufting on wooden legs.
    leg_set(a, "wood_mid", 1.6, 0.45, 0.2, style="tapered", inset=0.06, thick=0.045)
    a.box("linen", (1.6, 0.45, 0.1), (0, 0, 0.25), bevel=0.02)
    a.add(cushion((1.58, 0.43, 0.12), at=(0, 0, 0.385), round_=0.05, crown=0.18), "linen")
    for x in (-0.6, -0.2, 0.2, 0.6):
        for y in (-0.1, 0.1):
            a.add(sphere(0.012, (x + (0.2 if y > 0 else 0.0) - 0.1, y, 0.444), scale=(1, 1, 0.5), segments=8, rings=4), "linen_shadow")


def bed_bench_02(a):
    # Oak slat bench with a rolled bolster cushion.
    leg_set(a, "oak", 1.6, 0.42, 0.37, style="square", inset=0.04, thick=0.05)
    for y in (-0.17, 0.17):
        a.box("oak", (1.5, 0.03, 0.06), (0, y, 0.34), bevel=0.004)
    for k in range(7):
        y = -0.18 + k * 0.06
        a.box("oak", (1.6, 0.045, 0.025), (0, y, 0.3825), bevel=0.005)
    a.box("oak", (1.5, 0.3, 0.02), (0, 0, 0.1), bevel=0.003)
    a.add(cylinder(0.045, 1.1, (0, 0.06, 0.44), segments=20, bevel=0.025, axis="X"), "sage")
    for x in (-0.55, 0.55):
        a.add(torus(0.044, 0.006, at=(x, 0.06, 0.44), segments=20, minor_segments=4, rot=(0, math.pi / 2, 0)), "cream")


def bed_bench_03(a):
    # Storage ottoman: velvet padded lid on a velvet box, slim plinth.
    a.box("wood_dark", (1.52, 0.4, 0.04), (0, 0, 0.02), bevel=0.005)
    a.box("velvet", (1.6, 0.45, 0.28), (0, 0, 0.18), bevel=0.03)
    a.add(cushion((1.6, 0.45, 0.13), at=(0, 0, 0.385), round_=0.05, crown=0.1), "velvet")
    for k in range(1, 8):
        x = -0.8 + k * 0.2
        a.box("sofa", (0.008, 0.452, 0.27), (x, 0, 0.18))
    a.box("brass", (0.12, 0.012, 0.02), (0, -0.23, 0.31), bevel=0.004)


# --- Shoe benches (1.00 x 0.40 x 0.45) ------------------------------------------------


def _shoe(a, x, y, z, mat):
    """Low shoe, toe toward -Y: sole, toe box, heel collar."""
    a.box("cream" if mat != "white_paint" else "linen_shadow", (0.085, 0.25, 0.018), (x, y, z + 0.009), bevel=0.008)
    a.add(cushion((0.08, 0.15, 0.05), at=(x, y - 0.045, z + 0.04), round_=0.025, crown=0.4), mat)
    a.add(cushion((0.08, 0.1, 0.075), at=(x, y + 0.07, z + 0.052), round_=0.03, crown=0.2), mat)
    a.box("charcoal", (0.05, 0.07, 0.004), (x, y + 0.06, z + 0.09), bevel=0.0015)


def shoe_bench_01(a):
    # Oak frame, cushion top, two open shoe shelves with a few pairs of shoes.
    w, d = 1.0, 0.38
    for x in (-w / 2 + 0.02, w / 2 - 0.02):
        a.box("oak", (0.04, d, 0.38), (x, 0, 0.19), bevel=0.006)
    for z in (0.03, 0.2, 0.37):
        a.box("oak", (w - 0.06, d, 0.022), (0, 0, z), bevel=0.004)
    a.add(cushion((w, d + 0.02, 0.07), at=(0, 0, 0.415), round_=0.03, crown=0.15), "ochre")
    shoes = [(-0.33, 0.05, "leather_tan"), (-0.1, 0.05, "white_paint"), (0.2, 0.05, "navy"), (-0.25, 0.22, "rose")]
    for x, z, mat in shoes:
        for dx in (-0.048, 0.048):
            _shoe(a, x + dx, -0.03, z + 0.011, mat)


def shoe_bench_02(a):
    # Oak bench with three woven baskets under the seat.
    w, d = 1.0, 0.4
    leg_set(a, "oak", w, d, 0.42, style="square", inset=0.025, thick=0.045)
    a.box("oak", (w, d, 0.035), (0, 0, 0.4325), bevel=0.008)
    a.box("oak", (w - 0.05, d - 0.05, 0.02), (0, 0, 0.06), bevel=0.003)
    for x in (-0.31, 0.0, 0.31):
        a.box("wicker", (0.28, 0.32, 0.26), (x, 0, 0.2), bevel=0.025)
        a.box("rattan", (0.29, 0.33, 0.025), (x, 0, 0.32), bevel=0.01)
        a.add(tube([(x - 0.05, -0.165, 0.29), (x - 0.03, -0.18, 0.3), (x + 0.03, -0.18, 0.3), (x + 0.05, -0.165, 0.29)], 0.006, 6), "leather_tan")


# --- Wall shelves (1.00 x 0.25 x 0.30), back against the wall at +Y ---------------------


def wall_shelf_01(a):
    # Floating oak shelf with books, a small plant and a frame.
    a.box("oak", (1.0, 0.24, 0.04), (0, 0, 0.02), bevel=0.006)
    books = [("book_rust", 0.2), ("book_sage", 0.22), ("book_cream", 0.18), ("book_blue", 0.21), ("charcoal", 0.19)]
    x = -0.44
    for mat, h in books:
        a.box(mat, (0.03, 0.17, h), (x, 0.01, 0.04 + h / 2), bevel=0.003)
        x += 0.034
    a.box("book_sage", (0.03, 0.17, 0.19), (x + 0.03, 0.01, 0.04 + 0.09), rot=(0, 0.28, 0), bevel=0.003)
    a.add(cylinder(0.055, 0.09, (0.3, 0.0, 0.085), r2=0.045, segments=16), "ceramic_white")
    leaf_crown(a, 7, (0.3, 0.0, 0.12), 9, 0.12, 0.04, pitch=(0.4, 1.0))
    a.box("wood_dark", (0.14, 0.02, 0.18), (0.05, 0.06, 0.13), rot=(-0.12, 0, 0), bevel=0.003)
    a.box("cream", (0.1, 0.004, 0.14), (0.05, 0.048, 0.132), rot=(-0.12, 0, 0))


def wall_shelf_02(a):
    # Two-tier white shelf with brackets, a rail and hooks with mugs.
    for x in (-0.42, 0.42):
        a.box("white_paint", (0.025, 0.2, 0.3), (x, 0.02, 0.15), bevel=0.004)
    a.box("white_paint", (1.0, 0.22, 0.022), (0, 0.01, 0.289), bevel=0.004)
    a.box("white_paint", (1.0, 0.22, 0.022), (0, 0.01, 0.12), bevel=0.004)
    a.box("white_paint", (0.86, 0.02, 0.06), (0, 0.11, 0.06), bevel=0.003)
    a.add(tube([(-0.42, -0.06, 0.04), (0.42, -0.06, 0.04)], 0.008, 8), "brass")
    for x, mat in ((-0.25, "ceramic_glaze"), (0.0, "ceramic_white"), (0.25, "terracotta")):
        a.add(tube([(x, -0.06, 0.04), (x, -0.07, 0.025), (x, -0.07, 0.012)], 0.003, 6), "brass")
        a.add(lathe([(0.032, 0.0), (0.036, 0.075)], at=(x, -0.07, -0.085), segments=14, cap_top=False), mat)
        a.add(torus(0.022, 0.006, at=(x + 0.038, -0.07, -0.045), segments=10, minor_segments=4, rot=(math.pi / 2, 0, 0)), mat)
    for x, mat in ((-0.3, "ceramic_blue"), (-0.15, "ceramic_white"), (0.22, "ceramic_glaze")):
        a.add(lathe([(0.04, 0.0), (0.05, 0.08), (0.06, 0.15)], at=(x, 0.0, 0.3), segments=14, cap_top=False), mat)
    for x in (0.05, 0.1):
        a.add(cylinder(0.04, 0.1, (x, 0.02, 0.181), segments=14), "glass")


def wall_shelf_03(a):
    # Cloud shelf for a child's room: soft wave outline, a little ledge.
    pts = []
    bumps = [(-0.32, 0.17, 0.14), (-0.08, 0.2, 0.2), (0.2, 0.18, 0.16), (0.38, 0.12, 0.12)]
    poly = []
    for k in range(13):
        t = math.pi * k / 12
        poly.append((0.45 * math.cos(t + math.pi), 0.12 - 0.12 * math.sin(t + math.pi) * 0.0))
    # Build the cloud as overlapping discs plus a base slab.
    a.box("white_paint", (0.9, 0.03, 0.12), (0, 0.1, 0.06), bevel=0.01)
    for x, z, r in bumps:
        a.add(cylinder(r, 0.03, (x, 0.1, z), segments=24, axis="Y", bevel=0.008), "white_paint")
    a.box("pink_light", (0.92, 0.18, 0.025), (0, 0.0, 0.0125), bevel=0.008)
    for x, mat in ((-0.3, "flower_yellow"), (0.1, "flower_lilac"), (0.32, "flower_pink")):
        a.add(sphere(0.035, (x, -0.02, 0.06), scale=(1, 1, 1), segments=12, rings=8), mat)


# --- Wall clocks (0.40 x 0.05 x 0.40), back against the wall at +Y ----------------------


def _hands(a, cy, r, mat, z0):
    a.box(mat, (0.012, 0.004, r * 0.55), (0.0, cy, z0 + r * 0.25), rot=(0, 0.6, 0))
    a.box(mat, (0.008, 0.004, r * 0.8), (0.0, cy - 0.004, z0 + r * 0.38), rot=(0, -0.9, 0))
    a.add(cylinder(0.012, 0.01, (0, cy - 0.004, z0), segments=12, axis="Y"), mat)


def wall_clock_01(a):
    r = 0.2
    a.add(cylinder(r, 0.04, (0, 0.0, r), segments=40, axis="Y", bevel=0.012), "oak")
    a.add(cylinder(r - 0.025, 0.004, (0, -0.02, r), segments=40, axis="Y"), "cream")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        ln = 0.03 if k % 3 == 0 else 0.015
        a.box("charcoal", (0.008, 0.003, ln), (math.sin(ang) * (r - 0.05), -0.023, r + math.cos(ang) * (r - 0.05)), rot=(0, ang, 0))
    _hands(a, -0.026, r, "brass", r)


def wall_clock_02(a):
    # Sunburst: brass rays around a small face.
    r = 0.2
    for k in range(24):
        ang = 2 * math.pi * k / 24
        ln = 0.11 if k % 2 == 0 else 0.08
        mid = 0.09 + ln / 2
        a.box("brass", (0.012, 0.012, ln), (math.sin(ang) * mid, 0.0, r + math.cos(ang) * mid), rot=(0, ang, 0))
        a.add(sphere(0.012, (math.sin(ang) * (0.09 + ln), 0.0, r + math.cos(ang) * (0.09 + ln)), segments=8, rings=5), "brass")
    a.add(cylinder(0.09, 0.03, (0, 0.0, r), segments=32, axis="Y", bevel=0.008), "brass")
    a.add(cylinder(0.075, 0.004, (0, -0.016, r), segments=32, axis="Y"), "white_paint")
    _hands(a, -0.02, 0.1, "charcoal", r)


def wall_clock_03(a):
    # Minimal black station clock with bold bars.
    r = 0.19
    a.add(cylinder(r, 0.05, (0, 0.0, r), segments=40, axis="Y", bevel=0.01), "metal_black")
    a.add(cylinder(r - 0.018, 0.004, (0, -0.025, r), segments=40, axis="Y"), "white_paint")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        a.box("charcoal", (0.014, 0.003, 0.035), (math.sin(ang) * (r - 0.05), -0.028, r + math.cos(ang) * (r - 0.05)), rot=(0, ang, 0))
    _hands(a, -0.031, r, "charcoal", r)
    a.box("terracotta", (0.004, 0.003, r * 0.85), (0, -0.036, r + r * 0.3), rot=(0, 2.2, 0))


FAMILIES = [
    {"family": "sideboard", "group": "home_extras", "category": "furniture", "room": "living",
     "replaces": "sideboard", "priority": 1,
     "target": (1.6, 0.45, 0.75), "tolerance": 0.12, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "sideboard_01", "name": "Oak slatted sideboard", "build": sideboard_01,
          "desc": "Four fluted slat doors on tapered oak legs with slim brass pulls."},
         {"id": "sideboard_02", "name": "Walnut credenza", "build": sideboard_02,
          "desc": "Two doors either side of three drawers with cut-out pulls, on black hairpin legs."},
         {"id": "sideboard_03", "name": "Cream glass buffet", "build": sideboard_03,
          "desc": "Painted cream buffet with glass doors over drawers, oak top, turned feet and plates inside."},
     ]},
    {"family": "side_table", "group": "home_extras", "category": "furniture", "room": "study, upper hall, living",
     "replaces": "side_table_study, side_table_uphall", "priority": 2,
     "target": (0.45, 0.45, 0.5), "tolerance": 0.12, "tri_budget": 3000, "collision": "cylinder",
     "variants": [
         {"id": "side_table_01", "name": "Oak tripod side table", "build": side_table_01,
          "desc": "Round oak top on three splayed legs with a lower shelf."},
         {"id": "side_table_02", "name": "Rattan drum table", "build": side_table_02,
          "desc": "Woven rattan barrel with banding and a wooden lid."},
         {"id": "side_table_03", "name": "C-frame side table", "build": side_table_03,
          "desc": "Black metal C frame with a rounded walnut top that can slide over an arm."},
     ]},
    {"family": "bed_bench", "group": "home_extras", "category": "furniture", "room": "master",
     "replaces": "bench_master", "priority": 2,
     "target": (1.6, 0.45, 0.45), "tolerance": 0.12, "tri_budget": 5000, "collision": "box",
     "anchors": {"seat_height": 0.44},
     "variants": [
         {"id": "bed_bench_01", "name": "Tufted linen bench", "build": bed_bench_01,
          "desc": "Padded linen top with button tufting on tapered wooden legs."},
         {"id": "bed_bench_02", "name": "Oak slat bench", "build": bed_bench_02,
          "desc": "Slatted oak bench with a lower shelf and a sage bolster cushion."},
         {"id": "bed_bench_03", "name": "Velvet storage ottoman", "build": bed_bench_03,
          "desc": "Channelled velvet storage box with a padded lid on a slim dark plinth."},
     ]},
    {"family": "shoe_bench", "group": "home_extras", "category": "furniture", "room": "hall",
     "replaces": "shoe_bench", "priority": 2,
     "target": (1.0, 0.4, 0.45), "tolerance": 0.12, "tri_budget": 6000, "collision": "box",
     "anchors": {"seat_height": 0.45},
     "variants": [
         {"id": "shoe_bench_01", "name": "Cushioned shoe bench", "build": shoe_bench_01,
          "desc": "Oak frame with two open shelves of shoes and an ochre seat cushion."},
         {"id": "shoe_bench_02", "name": "Basket hall bench", "build": shoe_bench_02,
          "desc": "Oak bench with three lidded wicker baskets and leather pulls."},
     ]},
    {"family": "wall_shelf", "group": "home_extras", "category": "decor", "room": "girl, boy, study, kitchen",
     "replaces": "shelf_girl, wall shelves", "priority": 3,
     "target": (1.0, 0.24, None), "tolerance": 0.2, "tri_budget": 4000, "collision": "none",
     "notes": "Wall mounted: the back (+Z in Godot is the front) goes against the wall.",
     "variants": [
         {"id": "wall_shelf_01", "name": "Floating oak shelf", "build": wall_shelf_01,
          "desc": "Floating oak board with a row of books, a potted plant and a small photo frame."},
         {"id": "wall_shelf_02", "name": "Two-tier kitchen shelf", "build": wall_shelf_02,
          "desc": "White two-tier shelf with a brass rail and hooks, cups and jars."},
         {"id": "wall_shelf_03", "name": "Cloud shelf", "build": wall_shelf_03,
          "desc": "White cloud-shaped back with a pink ledge and three soft balls: for the children's rooms."},
     ]},
    {"family": "wall_clock", "group": "home_extras", "category": "decor", "room": "kitchen, living, study",
     "replaces": "(new wall decor)", "priority": 3,
     "target": (0.4, None, 0.4), "tolerance": 0.15, "tri_budget": 3000, "collision": "none",
     "notes": "Wall mounted, face toward the room.",
     "variants": [
         {"id": "wall_clock_01", "name": "Oak wall clock", "build": wall_clock_01,
          "desc": "Round oak rim, cream face with tick marks and brass hands."},
         {"id": "wall_clock_02", "name": "Sunburst clock", "build": wall_clock_02,
          "desc": "Brass sunburst rays tipped with beads around a small white face."},
         {"id": "wall_clock_03", "name": "Station clock", "build": wall_clock_03,
          "desc": "Black rim, white face with bold bars and a terracotta second hand."},
     ]},
]
