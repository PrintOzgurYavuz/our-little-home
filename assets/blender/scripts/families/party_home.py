"""Backlog batches 19-24: the birthday, living-room and bedroom extras,
children's rooms, kitchen counter and garden extras."""

import math

import bmesh
from mathutils import Matrix, Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import cabinet, flower, leaf_crown, leg_set, pot, shade, stem, table_top, turned_leg, upholstered_seat


def _flame(a, x, y, z, h=0.03):
    a.add(cylinder(0.0015, 0.01, (x, y, z + 0.005), segments=4), "charcoal")
    a.add(lathe([(0.0, 0.0), (0.007, 0.008), (0.0, h)], at=(x, y, z + 0.008), segments=8), "fire_glow")


# --- Birthday cakes (0.35 x 0.35 x 0.35) ---------------------------------------------


def birthday_cake_01(a):
    # Two-tier cream cake with pink drips, berries and lit candles on a glass-and-brass stand.
    a.add(lathe([(0.08, 0.0), (0.08, 0.01), (0.02, 0.03), (0.015, 0.08), (0.17, 0.09), (0.17, 0.1), (0.0, 0.1)], segments=32), "brass")
    a.add(cylinder(0.14, 0.1, (0, 0, 0.15), segments=32, bevel=0.01), "cream")
    a.add(cylinder(0.095, 0.08, (0, 0, 0.24), segments=28, bevel=0.01), "cream")
    for r_, z_top, n in ((0.14, 0.2, 18), (0.095, 0.28, 13)):
        a.add(torus(r_ - 0.003, 0.012, at=(0, 0, z_top - 0.002), segments=28, minor_segments=5), "pink_light")
        rr = rng(int(r_ * 1000))
        for k in range(n):
            ang = 2 * math.pi * k / n
            ln = rr.uniform(0.02, 0.05)
            a.add(sphere(0.012, (math.cos(ang) * (r_ + 0.002), math.sin(ang) * (r_ + 0.002), z_top - ln / 2), scale=(1, 1, ln / 0.024), segments=6, rings=4), "pink_light")
    for k in range(9):
        ang = 2 * math.pi * k / 9
        mat = ("rust", "navy", "rose")[k % 3]
        a.add(sphere(0.012, (math.cos(ang) * 0.065, math.sin(ang) * 0.065, 0.29), segments=8, rings=5), mat)
    for k in range(5):
        ang = 2 * math.pi * k / 5 + 0.3
        x, y = math.cos(ang) * 0.035, math.sin(ang) * 0.035
        a.add(cylinder(0.005, 0.06, (x, y, 0.31), segments=6), ("pink_fabric", "sage", "flower_yellow", "denim", "white_paint")[k])
        _flame(a, x, y, 0.34)


def birthday_cake_02(a):
    # Round chocolate cake on a plate: sprinkles, cream swirls and a heart topper.
    a.add(cylinder(0.17, 0.012, (0, 0, 0.006), segments=32, bevel=0.004), "ceramic_white")
    a.add(cylinder(0.13, 0.12, (0, 0, 0.072), segments=32, bevel=0.012), "wood_dark")
    a.add(cylinder(0.131, 0.012, (0, 0, 0.07), segments=32), "cream")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        a.add(lathe([(0.016, 0.0), (0.012, 0.012), (0.0, 0.028)], at=(math.cos(ang) * 0.105, math.sin(ang) * 0.105, 0.132), segments=8), "cream")
    rr = rng(19)
    for k in range(40):
        ang, rad = rr.uniform(0, 2 * math.pi), rr.uniform(0.0, 0.085)
        a.box(("pink_fabric", "flower_yellow", "sage", "white_paint")[k % 4], (0.012, 0.004, 0.004),
              (math.cos(ang) * rad, math.sin(ang) * rad, 0.134), rot=(0, 0, rr.uniform(0, 3.1)))
    heart = []
    for k in range(24):
        t = 2 * math.pi * k / 24
        heart.append((0.004 * 16 * math.sin(t) ** 3, 0.004 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))))
    a.add(prism(heart, 0.008, at=(0, 0, 0.23), axis="Y"), "rose")
    for sx in (-1, 1):
        a.add(cylinder(0.002, 0.08, (sx * 0.02, 0, 0.17), segments=4), "brass")
    for k in range(3):
        x = -0.06 + k * 0.06
        a.add(cylinder(0.005, 0.05, (x, 0.05, 0.157), segments=6), "pink_light")
        _flame(a, x, 0.05, 0.182)


# --- Balloons (0.60 x 0.60 x 1.80) --------------------------------------------------------


def _balloon(a, x, y, z, r, mat, heart=False):
    if heart:
        # Puffy foil heart: stacked heart prisms, thickest in the middle, facing front (-Y).
        def _heart(k):
            pts = []
            for i in range(28):
                t = 2 * math.pi * i / 28
                pts.append((x + k * r * 0.07 * 16 * math.sin(t) ** 3,
                            z + k * r * 0.07 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))))
            return pts
        for k, th in ((1.0, 0.06), (0.86, 0.11), (0.66, 0.15)):
            a.add(prism(_heart(k), th, at=(0, y, 0), axis="Y"), mat)
        return z - r * 0.07 * 17
    a.add(sphere(r, (x, y, z), scale=(1, 1, 1.15), segments=16, rings=12), mat)
    a.add(lathe([(0.0, 0.0), (0.012, 0.012), (0.006, 0.02)], at=(x, y, z - r * 1.15 - 0.018), segments=8), mat)
    return z - r * 1.15 - 0.018


def balloons_01(a):
    # Five round balloons on strings tied to a little weight.
    a.add(cylinder(0.05, 0.06, (0, 0, 0.03), segments=14, bevel=0.01), "brass")
    spots = [(0.0, 0.0, 1.62, "pink_fabric"), (0.2, 0.06, 1.5, "flower_yellow"), (-0.19, 0.05, 1.48, "sage"), (0.1, -0.16, 1.38, "denim"), (-0.08, 0.18, 1.33, "cream")]
    for x, y, z, mat in spots:
        bottom = _balloon(a, x, y, z, 0.15, mat)
        a.add(tube([(x, y, bottom), (x * 0.5, y * 0.5, bottom * 0.6), (0.0, 0.0, 0.06)], 0.002, 4), "linen_shadow")


def balloons_02(a):
    # Rose heart balloons and gold round ones on ribbons, tied to a gift-box weight.
    a.box("pink_light", (0.1, 0.1, 0.08), (0, 0, 0.04), bevel=0.006)
    a.box("brass", (0.104, 0.02, 0.084), (0, 0, 0.04))
    spots = [(0.0, 0.0, 1.62, "rose", True), (0.22, 0.05, 1.48, "brass", False), (-0.2, 0.04, 1.46, "rose", True), (0.06, -0.18, 1.35, "brass", False), (-0.06, 0.2, 1.32, "pink_light", True)]
    for x, y, z, mat, heart in spots:
        bottom = _balloon(a, x, y, z, 0.15, mat, heart=heart)
        a.add(tube([(x, y, bottom), (x * 0.4, y * 0.4, bottom * 0.55), (0.0, 0.0, 0.08)], 0.002, 4), "cream")


# --- Party decor ------------------------------------------------------------------------


def party_decor_01(a):
    # Bunting garland strung between two little posts.
    for sx in (-1, 1):
        a.add(cylinder(0.08, 0.03, (sx * 0.9, 0, 0.015), segments=12, bevel=0.006), "stone")
        a.add(cylinder(0.012, 1.4, (sx * 0.9, 0, 0.73), segments=8), "white_paint")
        a.add(sphere(0.022, (sx * 0.9, 0, 1.44), segments=8, rings=6), "brass")
    pts = [(-0.9 + 1.8 * k / 20, 0, 1.38 - 0.18 * math.sin(math.pi * k / 20)) for k in range(21)]
    a.add(tube(pts, 0.003, 4), "linen_shadow")
    cols = ("pink_fabric", "sage", "flower_yellow", "cream", "denim", "terracotta")
    for k in range(1, 20, 2):
        x, _, z = pts[k]
        a.add(prism([(-0.05, 0.0), (0.05, 0.0), (0.0, -0.11)], 0.004, at=(x, 0, z - 0.003), axis="Y"), cols[(k // 2) % 6])


def party_decor_02(a):
    # Brass champagne bucket with ice, a bottle and two coupe glasses on a small tray.
    a.add(cylinder(0.2, 0.012, (0, 0, 0.006), segments=28, bevel=0.004), "brass")
    a.add(lathe([(0.08, 0.012), (0.1, 0.05), (0.11, 0.2), (0.115, 0.22)], at=(-0.05, 0, 0), segments=24, cap_top=False), "brass")
    for sx in (-1, 1):
        a.add(torus(0.025, 0.005, at=(-0.05 + sx * 0.115, 0, 0.17), segments=10, minor_segments=4, rot=(math.pi / 2, 0, 0)), "brass")
    for k in range(7):
        ang = 2 * math.pi * k / 7
        a.box("glass", (0.04, 0.04, 0.035), (-0.05 + math.cos(ang) * 0.07, math.sin(ang) * 0.07, 0.2), rot=(0.3 * k, 0.2, 0.5 * k), bevel=0.008)
    bottle = lathe([(0.04, 0.0), (0.04, 0.2), (0.015, 0.26), (0.013, 0.31), (0.016, 0.32)], segments=16)
    bmesh.ops.rotate(bottle, cent=(0, 0, 0), matrix=Matrix.Rotation(0.25, 3, "Y"), verts=bottle.verts)
    bmesh.ops.translate(bottle, vec=Vector((-0.05, 0, 0.06)), verts=bottle.verts)
    a.add(bottle, "leaf_dark")
    a.add(cylinder(0.018, 0.05, (-0.05 + 0.3 * math.sin(0.25), 0, 0.06 + 0.3 * math.cos(0.25)), segments=10, rot=(0, 0.25, 0)), "brass")
    a.box("cream", (0.06, 0.004, 0.06), (-0.05 + 0.15 * math.sin(0.25), -0.04, 0.06 + 0.15 * math.cos(0.25)), rot=(0, 0.25, 0))
    for x in (0.1, 0.16):
        a.add(lathe([(0.03, 0.0), (0.03, 0.004), (0.004, 0.01), (0.004, 0.1), (0.045, 0.12), (0.05, 0.14)], at=(x, 0.06 if x < 0.15 else -0.05, 0.012), segments=16, cap_top=False), "glass")
        a.add(cylinder(0.04, 0.004, (x, 0.06 if x < 0.15 else -0.05, 0.142), segments=14), "flower_yellow")


FAMILIES = [
    {"family": "birthday_cake", "group": "party", "category": "decor", "room": "kitchen, dining table",
     "replaces": "(new: the birthday)", "priority": 2,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "cylinder",
     "variants": [
         {"id": "birthday_cake_01", "name": "Two-tier drip cake", "build": birthday_cake_01,
          "desc": "Cream two-tier cake with pink drips, berries and five lit candles on a brass stand."},
         {"id": "birthday_cake_02", "name": "Chocolate heart cake", "build": birthday_cake_02,
          "desc": "Chocolate cake with cream swirls, sprinkles, a rose heart topper and three lit candles."},
     ]},
    {"family": "balloons", "group": "party", "category": "decor", "room": "living, garden",
     "replaces": "(new: the birthday)", "priority": 2,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 5000, "collision": "none",
     "variants": [
         {"id": "balloons_01", "name": "Pastel balloon bundle", "build": balloons_01,
          "desc": "Five pastel balloons on strings tied to a brass weight."},
         {"id": "balloons_02", "name": "Heart and gold balloons", "build": balloons_02,
          "desc": "Rose heart balloons and gold round ones tied to a little gift box."},
     ]},
    {"family": "party_decor", "group": "party", "category": "decor", "room": "garden, living",
     "replaces": "(new: the birthday)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "none",
     "variants": [
         {"id": "party_decor_01", "name": "Bunting garland", "build": party_decor_01,
          "desc": "Colourful pennant garland strung between two white posts on stone feet."},
         {"id": "party_decor_02", "name": "Champagne bucket", "build": party_decor_02,
          "desc": "Brass ice bucket with a bottle on a tray beside two filled coupe glasses."},
     ]},
]
