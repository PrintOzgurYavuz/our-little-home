"""Backlog batches 15 and 18: special props (record players, photo frames,
dog houses, pet beds) and seasonal pieces (Christmas trees, gifts, candles).
Models only: the interactive record player and photo frames keep their own
scenes and logic."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import leg_set, pot, leaf_crown


# --- Record players (0.45 x 0.35 x 0.15) ---------------------------------------------


def _platter(a, x, y, z, r=0.15):
    a.add(cylinder(r, 0.015, (x, y, z + 0.0075), segments=36, bevel=0.003), "metal")
    a.add(cylinder(r - 0.004, 0.004, (x, y, z + 0.017), segments=36), "charcoal")
    a.add(cylinder(0.045, 0.002, (x, y, z + 0.0195), segments=24), "terracotta")
    a.add(cylinder(0.004, 0.012, (x, y, z + 0.024), segments=8), "chrome")


def _tonearm(a, x, y, z):
    a.add(cylinder(0.022, 0.025, (x, y, z + 0.0125), segments=14), "chrome")
    a.add(tube([(x, y, z + 0.03), (x - 0.02, y - 0.08, z + 0.032), (x - 0.06, y - 0.17, z + 0.03)], 0.004, 6), "chrome")
    a.box("charcoal", (0.018, 0.026, 0.01), (x - 0.065, y - 0.18, z + 0.025), rot=(0, 0, 0.4))
    a.add(cylinder(0.012, 0.025, (x + 0.004, y + 0.03, z + 0.03), segments=10, axis="Y"), "charcoal")


def record_player_01(a):
    # Walnut plinth turntable with a smoked dust lid tilted open.
    w, d = 0.45, 0.35
    a.box("wood_walnut", (w, d, 0.08), (0, 0, 0.04 + 0.012), bevel=0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.018, 0.012, (sx * (w / 2 - 0.04), sy * (d / 2 - 0.04), 0.006), segments=12), "rubber")
    a.box("metal_black", (w - 0.01, d - 0.01, 0.002), (0, 0, 0.093))
    _platter(a, -0.05, 0.0, 0.093)
    _tonearm(a, 0.16, 0.08, 0.093)
    for x in (0.12, 0.17):
        a.add(cylinder(0.012, 0.012, (x, -0.14, 0.1), segments=12), "chrome")
    a.box("lens_glass", (w, 0.006, d * 0.55), (0, d / 2 + 0.035, 0.092 + d * 0.55 / 2 * 0.95), rot=(-0.3, 0, 0))


def record_player_02(a):
    # Suitcase record player: rose case, cream lid open behind, brass latches.
    w, d = 0.42, 0.32
    a.box("rose", (w, d, 0.1), (0, 0, 0.05), bevel=0.02)
    a.box("cream", (w - 0.03, d - 0.03, 0.004), (0, 0, 0.1))
    _platter(a, -0.04, 0.0, 0.1, r=0.13)
    _tonearm(a, 0.14, 0.07, 0.1)
    a.box("rose", (w, 0.04, 0.24), (0, d / 2 + 0.01, 0.2), rot=(-0.12, 0, 0), bevel=0.02)
    a.box("cream", (w - 0.04, 0.004, 0.2), (0, d / 2 - 0.012, 0.2), rot=(-0.12, 0, 0))
    a.add(cylinder(0.06, 0.004, (0, d / 2 - 0.016, 0.2), segments=20, axis="Y", rot=(-0.12, 0, 0)), "linen_shadow")
    for x in (-0.13, 0.13):
        a.box("brass", (0.03, 0.008, 0.02), (x, -d / 2 - 0.003, 0.08), bevel=0.003)
    a.add(tube([(-0.05, -d / 2 - 0.0, 0.06), (-0.05, -d / 2 - 0.025, 0.065), (0.05, -d / 2 - 0.025, 0.065), (0.05, -d / 2 - 0.0, 0.06)], 0.008, 6), "leather_tan")
    for x in (0.13, 0.17):
        a.add(cylinder(0.01, 0.01, (x, -0.12, 0.105), segments=10), "brass")


def record_player_03(a):
    # Gramophone: wooden box, crank, brass horn.
    a.box("wood_mid", (0.32, 0.32, 0.14), (0, 0, 0.07), bevel=0.01)
    a.box("wood_dark", (0.34, 0.34, 0.02), (0, 0, 0.15), bevel=0.006)
    a.box("wood_dark", (0.34, 0.34, 0.02), (0, 0, 0.01), bevel=0.006)
    _platter(a, 0.0, 0.0, 0.16, r=0.13)
    a.add(tube([(0.17, 0.0, 0.08), (0.22, 0.0, 0.08), (0.22, 0.0, 0.03)], 0.006, 6), "brass")
    a.add(cylinder(0.012, 0.04, (0.22, 0.0, 0.015), segments=8, axis="X"), "wood_dark")
    a.add(cylinder(0.02, 0.08, (0.12, 0.12, 0.2), segments=12), "brass")
    neck = [(0.12, 0.12, 0.24), (0.1, 0.1, 0.3), (0.02, 0.03, 0.34), (-0.06, -0.04, 0.38)]
    a.add(tube(neck, 0.018, 10), "brass")
    horn = lathe([(0.02, 0.0), (0.04, 0.12), (0.09, 0.22), (0.17, 0.28), (0.2, 0.3)], segments=24, cap_bottom=False, cap_top=False)
    from mathutils import Matrix
    bmesh.ops.rotate(horn, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(-60), 3, "X") @ Matrix.Rotation(math.radians(20), 3, "Z"), verts=horn.verts)
    bmesh.ops.translate(horn, vec=Vector((-0.06, -0.04, 0.38)), verts=horn.verts)
    a.add(horn, "brass")


# --- Photo frames (0.20 x 0.10 x 0.25) ------------------------------------------------


def _picture(a, w, h, y, zc, palette=("sage", "pink_light", "ochre")):
    """A little painted landscape so a frame never looks empty."""
    a.box(palette[1], (w, 0.003, h), (0, y, zc))
    a.box(palette[0], (w, 0.004, h * 0.35), (0, y - 0.001, zc - h * 0.325))
    a.add(cylinder(h * 0.1, 0.004, (w * 0.22, y - 0.002, zc + h * 0.22), segments=16, axis="Y"), palette[2])


def photo_frame_01(a):
    # Oak frame with an easel stand at the back.
    w, h = 0.18, 0.23
    a.box("oak", (w, 0.022, h), (0, 0, h / 2 + 0.01), rot=(-0.12, 0, 0), bevel=0.004)
    a.box("cream", (w - 0.04, 0.004, h - 0.04), (0, -0.012, h / 2 + 0.012), rot=(-0.12, 0, 0))
    _picture(a, w - 0.07, h - 0.08, -0.016, h / 2 + 0.012)
    a.box("oak", (0.03, 0.01, h * 0.8), (0, 0.06, h * 0.4), rot=(0.3, 0, 0))


def photo_frame_02(a):
    # Ornate brass oval frame on a little foot.
    w, h = 0.17, 0.22
    ring = torus(0.5, 0.06, segments=36, minor_segments=6, rot=(math.pi / 2, 0, 0))
    bmesh.ops.scale(ring, vec=Vector((w, 1.0, h)), verts=ring.verts)
    bmesh.ops.translate(ring, vec=Vector((0, 0, h / 2 + 0.03)), verts=ring.verts)
    a.add(ring, "brass")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        a.add(sphere(0.006, (math.cos(ang) * w * 0.56, -0.003, h / 2 + 0.03 + math.sin(ang) * h * 0.56), segments=6, rings=4), "brass")
    disc = cylinder(0.5, 0.004, segments=36, axis="Y")
    bmesh.ops.scale(disc, vec=Vector((w * 0.94, 1.0, h * 0.94)), verts=disc.verts)
    bmesh.ops.translate(disc, vec=Vector((0, 0.002, h / 2 + 0.03)), verts=disc.verts)
    a.add(disc, "pink_light")
    a.add(sphere(0.03, (0, -0.002, h / 2 + 0.045), scale=(0.8, 0.2, 1), segments=10, rings=6), "rose")
    a.add(sphere(0.04, (0, -0.002, h / 2 - 0.02), scale=(1.2, 0.2, 0.8), segments=10, rings=6), "sage")
    a.add(lathe([(0.05, 0.0), (0.05, 0.008), (0.02, 0.015), (0.015, 0.03)], segments=16), "brass")
    a.box("brass", (0.01, 0.04, 0.1), (0, 0.03, 0.05), rot=(0.4, 0, 0))


def photo_frame_03(a):
    # Double hinged frame in white, slightly folded like a book.
    w, h = 0.13, 0.18
    for side in (-1, 1):
        ang = side * 0.35
        cx = side * (w / 2) * math.cos(0.35)
        cy = (w / 2) * math.sin(0.35)
        a.box("white_paint", (w, 0.016, h), (cx, cy, h / 2), rot=(0, 0, -ang), bevel=0.003)
        a.box("pink_light" if side < 0 else "sage", (w - 0.03, 0.004, h - 0.03), (cx - math.sin(ang) * 0.009, cy - math.cos(ang) * 0.009, h / 2), rot=(0, 0, -ang))
    a.add(cylinder(0.006, h, (0, 0.0, h / 2), segments=8), "brass")


def photo_frame_04(a):
    # Instant-photo clip stand: wooden block, wire stem and a white-bordered print.
    a.box("wood_light", (0.1, 0.06, 0.04), (0, 0, 0.02), bevel=0.008)
    a.add(tube([(0, 0, 0.04), (0, 0, 0.12), (0.01, -0.004, 0.13)], 0.003, 6), "brass")
    a.box("brass", (0.02, 0.008, 0.015), (0.01, -0.006, 0.135))
    a.box("white_paint", (0.09, 0.003, 0.108), (0.01, -0.01, 0.17), rot=(0, 0.06, 0))
    a.box("denim", (0.078, 0.004, 0.078), (0.01, -0.012, 0.18), rot=(0, 0.06, 0))
    a.add(sphere(0.012, (0.0, -0.015, 0.192), scale=(1, 0.2, 1), segments=8, rings=4), "flower_yellow")
    a.box("sage", (0.078, 0.005, 0.025), (0.01, -0.013, 0.153), rot=(0, 0.06, 0))


# --- Dog houses (1.00 x 1.20 x 1.00) ----------------------------------------------------


def dog_house_01(a):
    # Painted wooden dog house with a pitched roof, arched door and a name plate.
    w, l, wall_h = 0.9, 1.1, 0.6
    a.box("sage", (w, l, wall_h), (0, 0, wall_h / 2 + 0.05), bevel=0.01)
    a.box("wood_dark", (w + 0.04, l + 0.04, 0.05), (0, 0, 0.025), bevel=0.006)
    for k in range(7):
        z = 0.1 + k * 0.08
        a.box("wood_dark", (w + 0.01, l + 0.01, 0.006), (0, 0, z))
    gable = [(-w / 2, 0.0), (w / 2, 0.0), (0.0, 0.35)]
    for sy in (-1, 1):
        a.add(prism(gable, 0.02, at=(0, sy * (l / 2 - 0.01), wall_h + 0.05), axis="Y"), "sage")
    roof_ang = math.atan2(0.35, w / 2)
    ln = math.hypot(w / 2, 0.35) + 0.1
    for sx in (-1, 1):
        a.box("terracotta", (ln, l + 0.16, 0.04), (sx * (w / 4 + 0.02), 0, wall_h + 0.05 + 0.175 + 0.03), rot=(0, sx * roof_ang, 0), bevel=0.008)
    a.box("terracotta", (0.06, l + 0.18, 0.05), (0, 0, wall_h + 0.05 + 0.37), bevel=0.01)
    door = rounded_rect(0.36, 0.48, 0.17, 6)
    a.add(prism(door, 0.01, at=(0, -l / 2 - 0.004, 0.05 + 0.24 + 0.0), axis="Y"), "charcoal")
    a.box("cream", (0.3, 0.012, 0.07), (0, -l / 2 - 0.01, wall_h + 0.13), bevel=0.004)


def dog_house_02(a):
    # Modern dog house: oak slats, flat overhanging roof, raised on short legs.
    w, l = 0.95, 1.1
    leg_set(a, "metal_black", w - 0.04, l - 0.04, 0.1, style="metal", inset=0.04)
    a.box("white_paint", (w, l, 0.04), (0, 0, 0.12), bevel=0.006)
    for sx in (-1, 1):
        for k in range(8):
            z = 0.14 + k * 0.08
            a.box("oak", (0.025, l, 0.07), (sx * (w / 2 - 0.0125), 0, z + 0.035), bevel=0.004)
    for k in range(8):
        z = 0.14 + k * 0.08
        a.box("oak", (w, 0.025, 0.07), (0, l / 2 - 0.0125, z + 0.035), bevel=0.004)
        for sx in (-1, 1):
            a.box("oak", ((w - 0.4) / 2, 0.025, 0.07), (sx * (w / 4 + 0.1), -l / 2 + 0.0125, z + 0.035), bevel=0.004)
    a.box("oak", (0.4, 0.025, 0.2), (0, -l / 2 + 0.0125, 0.68), bevel=0.004)
    a.box("charcoal", (w + 0.2, l + 0.2, 0.05), (0, 0.0, 0.8), bevel=0.01)
    a.add(cushion((0.7, 0.8, 0.08), at=(0, 0.05, 0.18), round_=0.035, crown=0.2), "ochre")


# --- Pet beds (0.80 x 0.70 x 0.25) ------------------------------------------------------


def pet_bed_01(a):
    # Round plush donut bed with a raised rim and a toy bone.
    ring = torus(0.3, 0.1, segments=32, minor_segments=10)
    bmesh.ops.scale(ring, vec=Vector((1.0, 0.88, 1.0)), verts=ring.verts)
    bmesh.ops.translate(ring, vec=Vector((0, 0, 0.1)), verts=ring.verts)
    a.add(ring, "pink_light")
    base = cylinder(0.33, 0.04, segments=32, bevel=0.01)
    bmesh.ops.scale(base, vec=Vector((1.0, 0.88, 1.0)), verts=base.verts)
    bmesh.ops.translate(base, vec=Vector((0, 0, 0.02)), verts=base.verts)
    a.add(base, "pink_light")
    centre = sphere(0.25, segments=20, rings=10, scale=(1.0, 0.88, 0.28))
    bmesh.ops.translate(centre, vec=Vector((0, 0, 0.06)), verts=centre.verts)
    a.add(centre, "cream")
    bx, by, bz, ang = 0.04, -0.04, 0.14, 0.5
    a.add(cylinder(0.012, 0.1, (bx, by, bz), segments=8, axis="X", rot=(0, 0, ang)), "white_paint")
    for dx in (-0.05, 0.05):
        for dy in (-0.012, 0.012):
            a.add(sphere(0.016, (bx + dx * math.cos(ang) - dy * math.sin(ang), by + dx * math.sin(ang) + dy * math.cos(ang), bz), segments=8, rings=5), "white_paint")


def pet_bed_02(a):
    # Wooden-frame pet bed on legs with a navy cushion and a headboard cut-out.
    w, d = 0.8, 0.6
    leg_set(a, "oak", w, d, 0.08, style="tapered", inset=0.04, thick=0.04)
    a.box("oak", (w, d, 0.03), (0, 0, 0.095), bevel=0.006)
    a.box("oak", (w, 0.025, 0.2), (0, d / 2 - 0.0125, 0.21), bevel=0.006)
    for sx in (-1, 1):
        a.box("oak", (0.025, d, 0.13), (sx * (w / 2 - 0.0125), 0, 0.175), bevel=0.006)
    a.box("oak", (w, 0.025, 0.07), (0, -d / 2 + 0.0125, 0.145), bevel=0.006)
    a.add(prism(rounded_rect(0.2, 0.08, 0.04, 4), 0.03, at=(0, d / 2 - 0.0125, 0.24), axis="Y"), "wood_dark")
    a.add(cushion((w - 0.07, d - 0.07, 0.09), at=(0, 0, 0.15), round_=0.04, crown=0.25), "navy")
    a.add(cushion((0.28, 0.18, 0.06), at=(-0.2, 0.12, 0.21), round_=0.03, crown=0.3, rot=(0.1, 0, 0.3)), "ochre")


FAMILIES = [
    {"family": "record_player", "group": "props", "category": "decor", "room": "record corner, living",
     "replaces": "record player corner (model only)", "priority": 2,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "box",
     "notes": "Model only: the interactive record player keeps its own scene and logic.",
     "variants": [
         {"id": "record_player_01", "name": "Walnut turntable", "build": record_player_01,
          "desc": "Walnut plinth turntable with a platter, chrome tonearm, two knobs and a smoked lid tilted open."},
         {"id": "record_player_02", "name": "Suitcase record player", "build": record_player_02,
          "desc": "Rose suitcase player with its cream-lined lid open, brass latches and a leather handle."},
         {"id": "record_player_03", "name": "Brass horn gramophone", "build": record_player_03,
          "desc": "Wooden gramophone box with a crank and a big brass horn."},
     ]},
    {"family": "photo_frame", "group": "props", "category": "decor", "room": "shelves, nightstands, desks",
     "replaces": "(table photo frames, model only)", "priority": 2,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 1500, "collision": "box",
     "notes": "The picture is a painted placeholder; the real photo would be a separate textured quad.",
     "variants": [
         {"id": "photo_frame_01", "name": "Oak easel frame", "build": photo_frame_01,
          "desc": "Oak frame with a cream mat and an easel stand at the back."},
         {"id": "photo_frame_02", "name": "Ornate brass oval", "build": photo_frame_02,
          "desc": "Beaded brass oval frame on a little round foot."},
         {"id": "photo_frame_03", "name": "Hinged double frame", "build": photo_frame_03,
          "desc": "Two white frames joined by a brass hinge, folded like an open book."},
         {"id": "photo_frame_04", "name": "Instant photo clip", "build": photo_frame_04,
          "desc": "Wooden block with a brass wire clip holding a white-bordered instant photo."},
     ]},
    {"family": "dog_house", "group": "props", "category": "outdoor", "room": "garden",
     "replaces": "dog house in villa_garden_extras.gd (model only)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 5000, "collision": "box",
     "variants": [
         {"id": "dog_house_01", "name": "Sage pitched-roof kennel", "build": dog_house_01,
          "desc": "Sage painted clapboard kennel with a terracotta roof, arched door, and a name plate."},
         {"id": "dog_house_02", "name": "Modern slatted kennel", "build": dog_house_02,
          "desc": "Oak slat walls on a white base with black legs, flat charcoal roof and an ochre cushion inside."},
     ]},
    {"family": "pet_bed", "group": "props", "category": "decor", "room": "living, bedrooms",
     "replaces": "(new)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 3000, "collision": "none",
     "variants": [
         {"id": "pet_bed_01", "name": "Plush donut bed", "build": pet_bed_01,
          "desc": "Round pink plush bed with a raised rim, cream centre and a toy bone."},
         {"id": "pet_bed_02", "name": "Oak frame pet bed", "build": pet_bed_02,
          "desc": "Little oak bed on legs with a navy cushion, an ochre pillow and a cut-out handle."},
     ]},
]
