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


def _fir(a, seed, base_z, height, radius, tiers, mats=("leaf_dark", "leaf")):
    """Layered fir: stacked drooping cones of needles, a trunk inside."""
    r = rng(seed)
    for t in range(tiers):
        f = t / tiers
        z0 = base_z + height * f * 0.92
        rad = radius * (1 - f) * 0.95 + 0.05
        h = height / tiers * 1.6
        cone = lathe([(rad, 0.0), (rad * 0.82, h * 0.18), (rad * 0.35, h * 0.7), (0.0, h)], segments=14, cap_bottom=True, cap_top=False)
        for v in cone.verts:
            ang = math.atan2(v.co.y, v.co.x)
            if v.co.z < 0.01:
                v.co.z -= 0.05 * (1 + math.sin(ang * 7 + t)) * rad
        bmesh.ops.translate(cone, vec=Vector((0, 0, z0)), verts=cone.verts)
        a.add(cone, mats[t % 2])
    return r


def christmas_tree_01(a):
    # Fir tree with warm lights, baubles and a star, in a woven basket.
    a.add(lathe([(0.2, 0.0), (0.24, 0.28), (0.25, 0.3)], segments=20, cap_top=False), "wicker")
    for z in (0.08, 0.17, 0.25):
        a.add(torus(0.215 + z * 0.12, 0.007, at=(0, 0, z), segments=20, minor_segments=4), "rattan")
    a.add(cylinder(0.23, 0.01, (0, 0, 0.27), segments=20), "soil")
    a.add(cylinder(0.045, 0.3, (0, 0, 0.35), segments=10), "wood_dark")
    r = _fir(a, 3, 0.4, 1.5, 0.6, 6)
    for k in range(34):
        f = r.uniform(0.05, 0.9)
        z = 0.42 + 1.4 * f
        rad = (0.6 * (1 - f) + 0.05) * 0.86
        ang = r.uniform(0, 2 * math.pi)
        mat = ("lamp_glow", "terracotta", "brass", "lamp_glow", "pink_fabric", "lamp_glow")[k % 6]
        size = 0.018 if mat == "lamp_glow" else 0.035
        a.add(sphere(size, (math.cos(ang) * rad, math.sin(ang) * rad, z), segments=8, rings=5), mat)
    star = []
    for k in range(10):
        ang = math.pi / 2 + math.pi * k / 5
        rr = 0.09 if k % 2 == 0 else 0.04
        star.append((math.cos(ang) * rr, math.sin(ang) * rr))
    a.add(prism(star, 0.025, at=(0, 0, 2.03), axis="Y"), "brass")


def christmas_tree_02(a):
    # Small tabletop tree in a terracotta pot with a red ribbon and white dots of snow.
    a.add(lathe([(0.07, 0.0), (0.1, 0.12), (0.11, 0.13)], segments=18, cap_top=False), "terracotta")
    a.add(torus(0.1, 0.012, at=(0, 0, 0.07), segments=18, minor_segments=4), "rust")
    a.add(cylinder(0.1, 0.008, (0, 0, 0.12), segments=18), "soil")
    a.add(cylinder(0.015, 0.08, (0, 0, 0.14), segments=8), "wood_dark")
    r = _fir(a, 5, 0.16, 0.42, 0.2, 4)
    for k in range(16):
        f = r.uniform(0.05, 0.85)
        rad = (0.2 * (1 - f) + 0.05) * 0.85
        ang = r.uniform(0, 2 * math.pi)
        a.add(sphere(0.012, (math.cos(ang) * rad, math.sin(ang) * rad, 0.18 + 0.4 * f), segments=6, rings=4),
              ("white_paint", "rust")[k % 2])
    a.add(sphere(0.022, (0, 0, 0.62), segments=10, rings=6), "brass")


def _gift(a, w, d, h, at, paper, ribbon, rot=0.0, bow=True):
    x, y, z = at
    a.box(paper, (w, d, h), (x, y, z + h / 2), rot=(0, 0, rot), bevel=0.006)
    c, s = math.cos(rot), math.sin(rot)
    a.box(ribbon, (w + 0.004, 0.025, h + 0.004), (x, y, z + h / 2), rot=(0, 0, rot))
    a.box(ribbon, (0.025, d + 0.004, h + 0.004), (x, y, z + h / 2), rot=(0, 0, rot))
    if bow:
        for sx in (-1, 1):
            a.add(sphere(0.035, (x + c * sx * 0.03, y + s * sx * 0.03, z + h + 0.015), scale=(1.2, 0.6, 0.6), segments=10, rings=6, rot=(0, 0, rot)), ribbon)
        a.add(sphere(0.015, (x, y, z + h + 0.012), segments=8, rings=5), ribbon)


def gift_box_01(a):
    # Stack of three wrapped gifts with ribbons and bows.
    _gift(a, 0.4, 0.3, 0.18, (0, 0, 0), "sage", "cream")
    _gift(a, 0.28, 0.22, 0.13, (0.02, 0.01, 0.18), "pink_fabric", "brass", rot=0.25)
    _gift(a, 0.16, 0.14, 0.1, (-0.01, 0.0, 0.31), "cream", "rust", rot=-0.2)
    _gift(a, 0.18, 0.18, 0.12, (0.3, -0.06, 0), "navy", "brass", rot=0.5)


def gift_box_02(a):
    # One big round hat-box gift with a wide ribbon and a large bow, a tag on a string.
    a.add(cylinder(0.24, 0.3, (0, 0, 0.15), segments=32, bevel=0.01), "pink_light")
    a.add(cylinder(0.25, 0.06, (0, 0, 0.3), segments=32, bevel=0.012), "pink_fabric")
    for ang in (0.0, math.pi / 2):
        a.box("cream", (0.52, 0.05, 0.005), (0, 0, 0.333), rot=(0, 0, ang))
        for sx in (-1, 1):
            a.box("cream", (0.005, 0.05, 0.33), (math.cos(ang) * sx * 0.25, math.sin(ang) * sx * 0.25, 0.165), rot=(0, 0, ang))
    for k in range(4):
        ang = math.pi / 4 + math.pi / 2 * k
        a.add(sphere(0.06, (math.cos(ang) * 0.06, math.sin(ang) * 0.06, 0.36), scale=(1.4, 0.6, 0.7), segments=12, rings=6, rot=(0, -0.4, ang)), "cream")
    a.add(sphere(0.03, (0, 0, 0.37), segments=10, rings=6), "cream")
    a.add(tube([(0.17, -0.17, 0.33), (0.2, -0.22, 0.25), (0.21, -0.23, 0.2)], 0.002, 4), "charcoal")
    a.box("ochre", (0.06, 0.004, 0.04), (0.21, -0.235, 0.18), rot=(0, 0, 0.6))


def candles_01(a):
    # Candle cluster on a round oak tray with pebbles.
    a.add(cylinder(0.16, 0.02, (0, 0, 0.01), segments=28, bevel=0.005), "oak")
    for x, y, h, r in ((-0.06, 0.03, 0.2, 0.035), (0.04, 0.05, 0.14, 0.03), (0.06, -0.05, 0.09, 0.035), (-0.03, -0.07, 0.11, 0.025)):
        a.add(cylinder(r, h, (x, y, 0.02 + h / 2), segments=14, bevel=0.004), "cream")
        a.add(cylinder(0.002, 0.012, (x, y, 0.02 + h + 0.006), segments=4), "charcoal")
        a.add(lathe([(0.0, 0.0), (0.008, 0.008), (0.0, 0.035)], at=(x, y, 0.02 + h + 0.008), segments=8), "fire_glow")
    for k, (x, y) in enumerate(((0.11, 0.05), (0.1, -0.1), (-0.11, -0.04))):
        a.add(sphere(0.018, (x, y, 0.028), scale=(1.3, 1, 0.6), segments=8, rings=5), ("stone", "concrete", "cream")[k])
    a.add(leaf(0.08, 0.025, at=(-0.12, 0.08, 0.025), yaw=2.5, pitch=0.1, bend=0.1), "leaf_dark")


def candles_02(a):
    # Pair of turned brass candlesticks with tall tapers, one a little shorter.
    for x, scale, mat in ((-0.07, 1.0, "cream"), (0.07, 0.8, "pink_light")):
        prof = [(0.06, 0.0), (0.06, 0.012), (0.025, 0.03), (0.016, 0.06), (0.028, 0.08), (0.014, 0.1), (0.013, 0.2), (0.03, 0.21), (0.026, 0.23), (0.016, 0.23)]
        prof = [(rr * (0.9 + 0.1 * scale), z * scale) for rr, z in prof]
        a.add(lathe(prof, at=(x, 0, 0), segments=16), "brass")
        top = 0.23 * scale
        a.add(cylinder(0.011, 0.2, (x, 0, top + 0.1), segments=10), mat)
        a.add(cylinder(0.0015, 0.01, (x, 0, top + 0.205), segments=4), "charcoal")
        a.add(lathe([(0.0, 0.0), (0.007, 0.008), (0.0, 0.03)], at=(x, 0, top + 0.208), segments=8), "fire_glow")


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
    {"family": "christmas_tree", "group": "seasonal", "category": "plants", "room": "living, hall",
     "replaces": "(new seasonal)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 7000, "collision": "cylinder",
     "variants": [
         {"id": "christmas_tree_01", "name": "Fir tree in a basket", "build": christmas_tree_01,
          "desc": "Two-metre layered fir with warm lights, terracotta, brass and pink baubles and a brass star, in a woven basket."},
         {"id": "christmas_tree_02", "name": "Tabletop fir", "build": christmas_tree_02,
          "desc": "Small fir in a terracotta pot with a rust ribbon, white and red dots and a brass topper."},
     ]},
    {"family": "gift_box", "group": "seasonal", "category": "decor", "room": "living, by the tree",
     "replaces": "(new seasonal)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "gift_box_01", "name": "Stack of gifts", "build": gift_box_01,
          "desc": "Three stacked gifts in sage, pink and cream with ribbons and bows, and a navy box beside them."},
         {"id": "gift_box_02", "name": "Round hat-box gift", "build": gift_box_02,
          "desc": "Blush round box with a cream ribbon, a big bow and a little ochre tag."},
     ]},
    {"family": "candles", "group": "seasonal", "category": "decor", "room": "tables, shelves",
     "replaces": "(new decor)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 2500, "collision": "none",
     "variants": [
         {"id": "candles_01", "name": "Candle tray", "build": candles_01,
          "desc": "Four lit pillar candles of different heights on an oak tray with pebbles and a leaf."},
         {"id": "candles_02", "name": "Brass candlesticks", "build": candles_02,
          "desc": "A pair of turned brass candlesticks with cream and blush tapers, both lit."},
     ]},
]
