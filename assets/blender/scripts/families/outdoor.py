"""Garden and terrace: barbecues, outdoor seating, tables, loungers, planters,
parasols and lanterns. Materials are teak, rattan, powder-coated metal and
outdoor fabric so they read as outdoor pieces."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import leaf_crown, leg_set, pot, stem, table_top, flower, upholstered_seat

# --- Barbecues (1.40 x 0.60 x 1.15) ----------------------------------------------------------------


def bbq_01(a):
    # Gas grill cart with side shelves (like the one in the garden today, refined).
    w, d = 0.8, 0.55
    a.box("metal_black", (w, d, 0.72), (0, 0, 0.1 + 0.36), bevel=0.01)
    for sx in (-1, 1):
        a.box("stainless", (w / 2 - 0.02, 0.02, 0.58), (sx * w / 4, -d / 2 - 0.006, 0.47), bevel=0.006)
        a.add(tube([(sx * 0.06, -d / 2 - 0.02, 0.62), (sx * 0.06, -d / 2 - 0.04, 0.62), (sx * 0.06, -d / 2 - 0.04, 0.42), (sx * 0.06, -d / 2 - 0.02, 0.42)], 0.008, 6), "chrome")
        a.box("teak", (0.3, d - 0.04, 0.03), (sx * (w / 2 + 0.15), 0, 0.9), bevel=0.006)
        a.add(tube([(sx * (w / 2 + 0.01), -d / 2 + 0.04, 0.88), (sx * (w / 2 + 0.24), -d / 2 + 0.04, 0.88)], 0.008, 6), "metal_black")
    for sx in (-1, 1):
        a.add(cylinder(0.05, 0.03, (sx * (w / 2 - 0.06), d / 2 - 0.07, 0.05), segments=14, axis="X"), "rubber")
        a.add(cylinder(0.02, 0.1, (sx * (w / 2 - 0.06), -d / 2 + 0.07, 0.05), segments=10), "metal_black")
    a.box("stainless", (w + 0.02, d, 0.16), (0, 0, 0.9), bevel=0.01)
    for k in range(4):
        a.add(cylinder(0.022, 0.025, (-0.27 + k * 0.18, -d / 2 - 0.012, 0.9), segments=12, axis="Y"), "metal_black")
    hood = cylinder(0.27, w, (0, 0, 0), segments=20, axis="X")
    bmesh.ops.delete(hood, geom=[v for v in hood.verts if v.co.z < -0.001], context="VERTS")
    bmesh.ops.scale(hood, vec=Vector((1, 1.0, 0.8)), verts=hood.verts)
    bmesh.ops.translate(hood, vec=Vector((0, 0.0, 0.98)), verts=hood.verts)
    a.add(hood, "metal_black")
    a.box("stainless", (w + 0.01, 0.02, 0.02), (0, -0.27, 0.985))
    a.add(tube([(-0.25, -0.27, 1.05), (-0.25, -0.33, 1.07), (0.25, -0.33, 1.07), (0.25, -0.27, 1.05)], 0.01, 6), "chrome")
    a.add(cylinder(0.012, 0.03, (0.2, 0.0, 1.21), segments=10), "chrome")


def bbq_02(a):
    # Round kettle grill on three legs with an ash catcher and a wooden handle.
    kettle = [(0.0, 0.0), (0.12, 0.01), (0.22, 0.06), (0.28, 0.14), (0.3, 0.22)]
    a.add(lathe(kettle, at=(0, 0, 0.62), segments=28, cap_top=False), "terracotta")
    lid = [(0.302, 0.0), (0.29, 0.08), (0.24, 0.17), (0.14, 0.23), (0.0, 0.25)]
    a.add(lathe(lid, at=(0, 0, 0.84), segments=28, cap_bottom=False), "terracotta")
    a.add(torus(0.3, 0.008, at=(0, 0, 0.84), segments=28, minor_segments=4), "chrome")
    a.box("wood_dark", (0.12, 0.03, 0.03), (0, 0.0, 1.12), bevel=0.01)
    for sx in (-1, 1):
        a.box("chrome", (0.01, 0.01, 0.03), (sx * 0.05, 0.0, 1.095))
    a.add(cylinder(0.025, 0.02, (0.0, -0.1, 1.06), segments=12), "chrome")  # vent
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        a.add(tube([(math.cos(ang) * 0.2, math.sin(ang) * 0.2, 0.66), (math.cos(ang) * 0.32, math.sin(ang) * 0.32, 0.0)], 0.014, 8), "metal_black")
    a.add(torus(0.22, 0.008, at=(0, 0, 0.3), segments=24, minor_segments=4), "metal_black")
    a.add(cylinder(0.16, 0.06, (0, 0, 0.5), segments=20), "stainless")
    a.add(cylinder(0.08, 0.03, (0.28, 0.12, 0.04), segments=14, axis="X"), "rubber")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.3, 0.0, 0.8), (sx * 0.36, 0.0, 0.8), (sx * 0.36, 0.0, 0.74), (sx * 0.3, 0.0, 0.74)], 0.008, 6), "chrome")


def bbq_03(a):
    # Built-in brick and stone barbecue with a chimney hood and a wood store.
    w, d = 1.4, 0.6
    a.box("terracotta", (w, d, 0.85), (0, 0, 0.425), bevel=0.01)
    for k in range(6):
        z = 0.07 + k * 0.14
        a.box("rust", (w + 0.004, d + 0.004, 0.012), (0, 0, z))
    a.box("stone", (w + 0.06, d + 0.06, 0.06), (0, 0, 0.88), bevel=0.01)
    a.box("charcoal", (0.6, 0.02, 0.3), (-0.25, -d / 2 - 0.0, 0.5))
    for k in range(5):
        a.add(cylinder(0.045, 0.24, (-0.4 + k * 0.075, -d / 2 + 0.06, 0.4 + (k % 2) * 0.09), segments=8, axis="Y"), "wood_mid")
    a.box("metal_black", (0.6, d - 0.1, 0.02), (0.3, 0, 0.92))
    for k in range(8):
        a.box("chrome", (0.008, d - 0.12, 0.008), (0.06 + k * 0.07, 0, 0.935))
    a.box("fire_glow", (0.5, d - 0.16, 0.01), (0.3, 0, 0.912))
    a.add(prism([(-0.4, 0.0), (0.4, 0.0), (0.12, 0.35), (-0.12, 0.35)], d * 0.9, at=(0.3, 0.02, 1.25), axis="Y"), "stone")
    for sx in (-1, 1):
        a.box("terracotta", (0.1, d * 0.8, 0.34), (0.3 + sx * 0.33, 0.04, 1.08), bevel=0.008)
    a.box("stone", (0.24, 0.24, 0.3), (0.3, 0.02, 1.75), bevel=0.01)
    a.box("teak", (0.5, d - 0.1, 0.03), (-0.42, 0, 0.925), bevel=0.006)


# --- Garden sofas (2.00 x 0.85 x 0.75) ----------------------------------------------------------------


def garden_sofa_01(a):
    # Rattan sofa with cream cushions.
    upholstered_seat(a, 2.0, 0.85, 0.75, seat_h=0.42, arm="track", arm_w=0.14, arm_h=0.6, back="cushions", seats=2, backs=3,
                     fabric="rattan", legs="square", leg_mat="teak", leg_h=0.06)
    for i in range(2):
        x = -0.43 + 0.86 * i
        a.add(cushion((0.84, 0.66, 0.13), at=(x, -0.09, 0.42), round_=0.045, crown=0.15), "outdoor_fabric")
    for i in range(3):
        x = -0.57 + 0.57 * i
        a.add(cushion((0.55, 0.16, 0.36), at=(x, 0.22, 0.62), round_=0.06, crown=0.2, rot=(-0.18, 0, 0)), "outdoor_fabric")
    a.add(cushion((0.4, 0.12, 0.4), at=(-0.6, 0.06, 0.66), round_=0.06, crown=0.35, rot=(-0.3, 0, 0.2)), "outdoor_stripe")


def garden_sofa_02(a):
    # Teak slatted bench-sofa with a striped seat pad.
    w, d = 2.0, 0.8
    leg_set(a, "teak", w, d, 0.4, style="square", inset=0.04, thick=0.06)
    for k in range(6):
        a.box("teak", (w - 0.04, 0.1, 0.025), (0, -d / 2 + 0.08 + k * 0.115, 0.4), bevel=0.005)
    for sx in (-1, 1):
        a.box("teak", (0.06, 0.06, 0.82), (sx * (w / 2 - 0.04), d / 2 - 0.04, 0.41), bevel=0.008)
        a.box("teak", (0.07, d, 0.04), (sx * (w / 2 - 0.035), 0, 0.64), bevel=0.01)
        a.box("teak", (0.05, 0.05, 0.24), (sx * (w / 2 - 0.04), -d / 2 + 0.04, 0.52), bevel=0.006)
    for k in range(4):
        a.box("teak", (w - 0.1, 0.025, 0.07), (0, d / 2 - 0.04, 0.5 + k * 0.1), bevel=0.005)
    a.add(cushion((w - 0.14, d - 0.12, 0.08), at=(0, -0.03, 0.455), round_=0.03, crown=0.12), "outdoor_stripe")
    for x in (-0.5, 0.5):
        a.add(cushion((0.42, 0.12, 0.38), at=(x, d / 2 - 0.14, 0.65), round_=0.06, crown=0.3, rot=(-0.25, 0, 0)), "outdoor_fabric")


def garden_sofa_03(a):
    # Modular low lounge: powder-coated frame, deep sage cushions.
    w, d = 2.0, 0.9
    frame_pts = [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]
    for sx in (-1, 1):
        a.add(tube([(sx * (w / 2 - 0.02), -d / 2 + 0.02, 0.0), (sx * (w / 2 - 0.02), -d / 2 + 0.02, 0.55), (sx * (w / 2 - 0.02), d / 2 - 0.02, 0.55), (sx * (w / 2 - 0.02), d / 2 - 0.02, 0.0)], 0.018, 8), "charcoal")
    a.add(tube([(-(w / 2 - 0.02), d / 2 - 0.02, 0.7), (w / 2 - 0.02, d / 2 - 0.02, 0.7)], 0.018, 8), "charcoal")
    for sx in (-1, 1):
        a.add(tube([(sx * (w / 2 - 0.02), d / 2 - 0.02, 0.55), (sx * (w / 2 - 0.02), d / 2 - 0.02, 0.7)], 0.018, 8), "charcoal")
    a.box("charcoal", (w - 0.05, d - 0.05, 0.05), (0, 0, 0.17), bevel=0.01)
    a.add(cushion((w - 0.08, d - 0.1, 0.18), at=(0, -0.03, 0.29), round_=0.06, crown=0.1), "sage")
    for x in (-0.48, 0.48):
        a.add(cushion((0.9, 0.2, 0.36), at=(x, d / 2 - 0.14, 0.53), round_=0.08, crown=0.15, rot=(-0.12, 0, 0)), "sage")
    a.add(cushion((0.4, 0.12, 0.38), at=(0.6, 0.1, 0.55), round_=0.06, crown=0.35, rot=(-0.3, 0, -0.15)), "ochre")


# --- Garden armchairs (0.80 x 0.80 x 0.75) --------------------------------------------------------------


def garden_armchair_01(a):
    # Rattan egg-ish lounge chair.
    a.add(cylinder(0.28, 0.06, (0, 0, 0.03), segments=24, bevel=0.01), "charcoal")
    a.add(cylinder(0.035, 0.22, (0, 0, 0.17), segments=10), "charcoal")
    shell = [(0.06, 0.0), (0.3, 0.04), (0.38, 0.14), (0.4, 0.26)]
    a.add(lathe(shell, at=(0, 0, 0.26), segments=24, cap_top=False), "rattan")
    from parts import arc_wall
    a.add(arc_wall(0.4, 0.36, 0.5, 0.86, math.radians(-10), math.radians(190), segments=20), "rattan")
    a.add(cushion((0.6, 0.56, 0.12), at=(0, -0.02, 0.48), round_=0.06, crown=0.2), "outdoor_fabric")
    a.add(cushion((0.46, 0.12, 0.34), at=(0, 0.22, 0.66), round_=0.06, crown=0.3, rot=(-0.2, 0, 0)), "outdoor_stripe")


def garden_armchair_02(a):
    # Adirondack-style chair in painted wood.
    w = 0.74
    a.add(prism([(-0.4, 0.0), (-0.36, 0.0), (0.0, 0.32), (0.25, 0.32), (0.3, 0.38), (-0.4, 0.38)], 0.04, at=(-w / 2 + 0.06, 0, 0), axis="X"), "sage")
    a.add(prism([(-0.4, 0.0), (-0.36, 0.0), (0.0, 0.32), (0.25, 0.32), (0.3, 0.38), (-0.4, 0.38)], 0.04, at=(w / 2 - 0.06, 0, 0), axis="X"), "sage")
    for k in range(6):
        y = -0.36 + k * 0.08
        z = 0.4 - 0.08 * (k / 5)
        a.box("sage", (w - 0.08, 0.065, 0.02), (0, y, z), bevel=0.004)
    for k in range(5):
        x = -0.22 + k * 0.11
        hgt = 0.62 + 0.08 * math.cos((k - 2) / 2 * 1.2)
        a.box("sage", (0.085, 0.022, hgt), (x, 0.22 + 0.0, 0.34 + hgt / 2 - 0.05), rot=(-0.35, 0, 0), bevel=0.004)
    for sx in (-1, 1):
        a.box("sage", (0.13, 0.62, 0.022), (sx * (w / 2 - 0.02), -0.02, 0.6), bevel=0.006)
        a.box("sage", (0.045, 0.045, 0.6), (sx * (w / 2 - 0.04), -0.3, 0.3), bevel=0.004)
    a.box("sage", (w - 0.04, 0.03, 0.06), (0, 0.4, 0.86), rot=(-0.35, 0, 0), bevel=0.006)


# --- Garden chairs (0.50 x 0.55, seat 0.45) ----------------------------------------------------------


def garden_chair_01(a):
    # Folding bistro chair: slatted wooden seat and back, metal frame.
    sh = 0.45
    for sx in (-1, 1):
        x = sx * 0.2
        a.add(tube([(x, -0.22, 0.0), (x, 0.18, 0.88)], 0.012, 8), "metal_black")
        a.add(tube([(x, 0.2, 0.0), (x, -0.1, sh)], 0.012, 8), "metal_black")
    for k in range(5):
        a.box("teak", (0.44, 0.06, 0.018), (0, -0.17 + k * 0.07, sh), bevel=0.004)
    for k in range(3):
        a.box("teak", (0.42, 0.018, 0.06), (0, 0.13 + k * 0.025, 0.66 + k * 0.08), rot=(-0.4, 0, 0), bevel=0.004)


def garden_chair_02(a):
    # Woven cord chair with a sage frame.
    sh = 0.45
    for sx in (-1, 1):
        a.add(tube([(sx * 0.22, -0.22, 0.0), (sx * 0.22, -0.22, sh), (sx * 0.22, 0.2, sh), (sx * 0.22, 0.24, 0.0)], 0.014, 8), "sage")
        a.add(tube([(sx * 0.22, 0.2, sh), (sx * 0.22, 0.25, 0.82)], 0.014, 8), "sage")
    a.add(tube([(-0.22, 0.25, 0.82), (0.22, 0.25, 0.82)], 0.014, 8), "sage")
    for k in range(9):
        x = -0.18 + k * 0.045
        a.add(tube([(x, -0.22, sh), (x, 0.2, sh - 0.01)], 0.006, 5), "cream")
        a.add(tube([(x, 0.2, sh), (x, 0.245, 0.8)], 0.006, 5), "cream")
    a.add(cushion((0.4, 0.38, 0.05), at=(0, -0.01, sh + 0.03), round_=0.02, crown=0.15), "terracotta")


def garden_chair_03(a):
    # Rounded resin/cafe chair in cream.
    sh = 0.44
    leg_set(a, "cream", 0.46, 0.46, sh, style="tapered", inset=0.03, thick=0.05)
    a.add(prism(rounded_rect(0.48, 0.46, 0.12, 5), 0.04, at=(0, 0, sh), axis="Z"), "cream")
    from parts import arc_wall
    back = arc_wall(0.27, 0.245, 0.0, 0.3, math.radians(20), math.radians(160), segments=14)
    bmesh.ops.translate(back, vec=Vector((0, 0.0, sh + 0.02)), verts=back.verts)
    a.add(back, "cream")


# --- Garden tables (1.60 x 0.90 x 0.74) ---------------------------------------------------------------


def garden_table_01(a):
    # Teak slatted dining table.
    w, d, h = 1.6, 0.9, 0.74
    for k in range(9):
        a.box("teak", (w, d / 9 - 0.012, 0.03), (0, -d / 2 + d / 9 * (k + 0.5), h - 0.015), bevel=0.004)
    a.box("teak", (w - 0.04, 0.06, 0.06), (0, -d / 2 + 0.06, h - 0.06), bevel=0.006)
    a.box("teak", (w - 0.04, 0.06, 0.06), (0, d / 2 - 0.06, h - 0.06), bevel=0.006)
    leg_set(a, "teak", w, d, h - 0.03, style="square", inset=0.06, thick=0.06)
    a.add(cylinder(0.025, 0.04, (0, 0, h + 0.02), segments=10), "chrome")  # parasol hole collar


def garden_table_02(a):
    # Round mosaic bistro table on a black metal base.
    h = 0.74
    a.add(cylinder(0.45, 0.03, (0, 0, h - 0.015), segments=32, bevel=0.006), "metal_black")
    r = rng(22)
    mats = ("terracotta", "ceramic_blue", "cream", "ochre", "sage")
    for i in range(-4, 5):
        for j in range(-4, 5):
            x, y = i * 0.09, j * 0.09
            if x * x + y * y < 0.39 ** 2:
                a.box(mats[r.randrange(len(mats))], (0.082, 0.082, 0.006), (x, y, h + 0.003))
    a.add(cylinder(0.03, h - 0.05, (0, 0, (h - 0.05) / 2 + 0.02), segments=12), "metal_black")
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        a.add(tube([(0, 0, 0.2), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.0)], 0.014, 8), "metal_black")
    a.add(tube([(0, 0, h - 0.06), (0.2, 0, h - 0.03)], 0.01, 6), "metal_black")


def garden_table_03(a):
    # Picnic table with attached benches (pergola).
    w, d, h = 1.8, 0.75, 0.74
    for k in range(5):
        a.box("wood_light", (w, d / 5 - 0.012, 0.035), (0, -d / 2 + d / 5 * (k + 0.5), h - 0.0175), bevel=0.004)
    for sy in (-1, 1):
        for k in range(2):
            a.box("wood_light", (w, 0.13, 0.035), (0, sy * (d / 2 + 0.22 + k * 0.14 - 0.07), 0.44), bevel=0.004)
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.2)
        a.add(tube([(x, -(d / 2 + 0.33), 0.0), (x, 0.0, h - 0.035)], 0.03, 6), "wood_mid")
        a.add(tube([(x, d / 2 + 0.33, 0.0), (x, 0.0, h - 0.035)], 0.03, 6), "wood_mid")
        a.box("wood_mid", (0.06, d + 0.8, 0.07), (x, 0, 0.39), bevel=0.006)


# --- Sun loungers (1.95 x 0.66) ---------------------------------------------------------------------


def _lounger_frame(a, mat, L, W, seat_z, legs="square"):
    leg_set(a, mat, W, L, seat_z - 0.05, style=legs, inset=0.05, thick=0.05)
    for sx in (-1, 1):
        a.box(mat, (0.05, L, 0.08), (sx * (W / 2 - 0.025), 0, seat_z - 0.05), bevel=0.006)


def garden_lounger_01(a):
    # Teak lounger with an adjustable back and a cream pad (head at +Y).
    L, W, sz = 1.95, 0.66, 0.34
    _lounger_frame(a, "teak", L, W, sz)
    for k in range(10):
        y = -L / 2 + 0.06 + k * 0.12
        a.box("teak", (W - 0.06, 0.09, 0.025), (0, y, sz), bevel=0.004)
    back = cushion((W - 0.08, 0.72, 0.08), at=(0, 0, 0), round_=0.03, crown=0.12)
    from mathutils import Matrix
    bmesh.ops.rotate(back, cent=(0, 0, 0), matrix=Matrix.Rotation(0.75, 3, "X"), verts=back.verts)
    bmesh.ops.translate(back, vec=Vector((0, L / 2 - 0.3, sz + 0.28)), verts=back.verts)
    a.add(back, "outdoor_fabric")
    a.add(cushion((W - 0.08, 1.2, 0.07), at=(0, -0.3, sz + 0.05), round_=0.03, crown=0.12), "outdoor_fabric")
    a.add(cushion((W - 0.16, 0.18, 0.1), at=(0, L / 2 - 0.2, sz + 0.55), round_=0.05, crown=0.3, rot=(0.75, 0, 0)), "outdoor_stripe")
    for sx in (-1, 1):
        a.add(cylinder(0.06, 0.04, (sx * (W / 2 - 0.02), L / 2 - 0.08, 0.06), segments=14, axis="X"), "rubber")


def garden_lounger_02(a):
    # Rattan daybed lounger with a curved backrest and a thick sage mattress.
    L, W = 1.95, 0.7
    a.box("rattan", (W, L, 0.28), (0, 0, 0.16), bevel=0.04)
    leg_set(a, "charcoal", W, L, 0.04, style="square", inset=0.06, thick=0.05)
    pts = [(-L / 2, 0.3), (L / 2 - 0.5, 0.3), (L / 2 - 0.05, 0.75), (L / 2, 0.75), (L / 2, 0.3)]
    for sx in (-1, 1):
        a.add(prism([(-0.0, 0.28), (0.5, 0.28), (0.5, 0.72), (0.45, 0.72)], 0.04, at=(sx * (W / 2 - 0.02), L / 2 - 0.5, 0.0), axis="X", rot=(0, 0, 0)), "rattan")
    a.add(cushion((W - 0.06, L - 0.5, 0.12), at=(0, -0.24, 0.34), round_=0.05, crown=0.1), "sage")
    back = cushion((W - 0.08, 0.6, 0.12), at=(0, 0, 0), round_=0.05, crown=0.1)
    from mathutils import Matrix
    bmesh.ops.rotate(back, cent=(0, 0, 0), matrix=Matrix.Rotation(0.9, 3, "X"), verts=back.verts)
    bmesh.ops.translate(back, vec=Vector((0, L / 2 - 0.25, 0.53)), verts=back.verts)
    a.add(back, "sage")
    a.add(cushion((0.4, 0.12, 0.3), at=(0, L / 2 - 0.35, 0.62), round_=0.05, crown=0.3, rot=(0.9, 0, 0)), "cream")


def garden_lounger_03(a):
    # Canvas sling deck chair lounger on a white metal frame.
    L, W = 1.9, 0.62
    for sx in (-1, 1):
        x = sx * (W / 2 - 0.02)
        a.add(tube([(x, -L / 2, 0.0), (x, -L / 2 + 0.05, 0.32), (x, L / 2 - 0.55, 0.32), (x, L / 2 - 0.1, 0.85), (x, L / 2 - 0.05, 0.85)], 0.016, 8), "white_paint")
        a.add(tube([(x, L / 2 - 0.55, 0.32), (x, L / 2 - 0.4, 0.0)], 0.016, 8), "white_paint")
        a.add(tube([(x, -L / 2 + 0.5, 0.32), (x, -L / 2 + 0.45, 0.0)], 0.016, 8), "white_paint")
    sling = bmesh.new()
    rows = []
    path = [(-L / 2 + 0.06, 0.3), (-0.2, 0.26), (L / 2 - 0.55, 0.28), (L / 2 - 0.12, 0.8)]
    for y, z in path:
        rows.append([sling.verts.new((x * (W / 2 - 0.03), y, z)) for x in (-1, 1)])
    for i in range(len(rows) - 1):
        sling.faces.new((rows[i][0], rows[i][1], rows[i + 1][1], rows[i + 1][0]))
    bmesh.ops.solidify(sling, geom=sling.faces[:], thickness=0.008)
    a.add(sling, "outdoor_stripe")
    a.add(cushion((W - 0.12, 0.16, 0.08), at=(0, L / 2 - 0.2, 0.74), round_=0.04, crown=0.3, rot=(1.0, 0, 0)), "outdoor_fabric")


# --- Planters (0.60 x 1.00) -------------------------------------------------------------------------


def planter_01(a):
    # Tall terracotta urn with a clipped ball shrub.
    top = pot(a, "terracotta", 0.24, 0.55, shape="footed")
    r = rng(31)
    for k in range(80):
        u, v = r.uniform(0, 2 * math.pi), r.uniform(-1, 1)
        rad = 0.24 * math.sqrt(1 - v * v)
        a.add(leaf(0.07, 0.04, at=(math.cos(u) * rad, math.sin(u) * rad, top + 0.2 + v * 0.22), yaw=u, pitch=r.uniform(-0.4, 0.6), bend=0.1, thickness=0.004, segments=2), ("leaf", "leaf_dark")[k % 2])
    a.add(sphere(0.21, (0, 0, top + 0.2), scale=(1, 1, 1.0), segments=12, rings=8), "leaf_dark")


def planter_02(a):
    # Wooden trough planter with lavender spikes.
    w, d = 0.9, 0.36
    a.box("teak", (w, d, 0.36), (0, 0, 0.22), bevel=0.01)
    for k in range(5):
        a.box("teak", (w + 0.006, d + 0.006, 0.008), (0, 0, 0.08 + k * 0.07))
    leg_set(a, "teak", w, d, 0.04, style="square", inset=0.03, thick=0.05)
    a.box("soil", (w - 0.04, d - 0.04, 0.01), (0, 0, 0.395))
    r = rng(32)
    for k in range(28):
        x, y = r.uniform(-w / 2 + 0.06, w / 2 - 0.06), r.uniform(-d / 2 + 0.06, d / 2 - 0.06)
        top = (x + r.uniform(-0.05, 0.05), y + r.uniform(-0.04, 0.04), 0.66 + r.uniform(-0.06, 0.08))
        stem(a, [(x, y, 0.4), top], 0.004)
        a.add(sphere(0.018, (top[0], top[1], top[2] + 0.04), scale=(0.8, 0.8, 3.0), segments=6, rings=5), "flower_lilac")
    leaf_crown(a, 33, (0, 0, 0.4), 12, 0.16, 0.04, mats=("sage", "leaf_light"), pitch=(0.6, 1.2))


def planter_03(a):
    # Concrete cylinder planter with a small palm.
    top = pot(a, "concrete", 0.22, 0.42, shape="cylinder", rim=False)
    stem(a, [(0, 0, top - 0.02), (0.02, 0.0, top + 0.3), (0.0, 0.02, top + 0.55)], 0.03, "wood_dark")
    leaf_crown(a, 34, (0.0, 0.02, top + 0.55), 9, 0.45, 0.16, mats=("leaf", "leaf_light"), pitch=(-0.1, 0.4), bend=(0.4, 0.7))


# --- Parasols (2.00 x 2.30) -------------------------------------------------------------------------


def parasol_01(a):
    # Round market parasol with a fringe, on a stone base.
    a.add(cylinder(0.25, 0.08, (0, 0, 0.04), segments=24, bevel=0.01), "stone")
    a.add(cylinder(0.02, 2.25, (0, 0, 1.165), segments=10), "teak")
    canopy = [(1.0, 0.0), (0.7, 0.16), (0.35, 0.28), (0.04, 0.35), (0.0, 0.36)]
    a.add(lathe(canopy, at=(0, 0, 1.85), segments=16, cap_bottom=False), "outdoor_fabric")
    for k in range(16):
        ang = 2 * math.pi * (k + 0.5) / 16
        a.add(prism([(-0.1, 0.0), (0.1, 0.0), (0.0, -0.09)], 0.005, at=(math.cos(ang) * 0.99, math.sin(ang) * 0.99, 1.85), axis="Y",
                    rot=(0, 0, ang + math.pi / 2)), "outdoor_stripe")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        a.add(tube([(0, 0, 1.6), (math.cos(ang) * 0.6, math.sin(ang) * 0.6, 1.97)], 0.006, 4), "teak")
    a.add(sphere(0.04, (0, 0, 2.23), segments=10, rings=6), "teak")


def parasol_02(a):
    # Square cantilever parasol (offset canopy, cross base).
    a.box("charcoal", (0.9, 0.08, 0.06), (0, 0, 0.03), bevel=0.01)
    a.box("charcoal", (0.08, 0.9, 0.06), (0, 0, 0.03), bevel=0.01)
    a.add(cylinder(0.03, 2.2, (0, 0.0, 1.16), segments=10), "charcoal")
    a.add(tube([(0, 0, 2.2), (0, -0.4, 2.3), (0, -0.9, 2.28)], 0.022, 8), "charcoal")
    canopy = prism(rounded_rect(1.8, 1.8, 0.05, 2), 0.02, at=(0, 0, 0), axis="Z")
    for v in canopy.verts:
        d = max(abs(v.co.x), abs(v.co.y)) / 0.9
        v.co.z -= 0.28 * d
    bmesh.ops.translate(canopy, vec=Vector((0, -0.9, 2.28)), verts=canopy.verts)
    a.add(canopy, "outdoor_stripe")
    a.add(cylinder(0.01, 0.2, (0, -0.9, 2.2), segments=8), "charcoal")


# --- Lanterns (0.25 x 0.50) -------------------------------------------------------------------------


def garden_lantern_01(a):
    # Black metal box lantern with a candle.
    s = 0.22
    a.box("metal_black", (s, s, 0.03), (0, 0, 0.015), bevel=0.004)
    a.box("metal_black", (s + 0.02, s + 0.02, 0.03), (0, 0, 0.4), bevel=0.004)
    a.add(prism([(-s / 2 - 0.01, 0.0), (s / 2 + 0.01, 0.0), (0.02, 0.07), (-0.02, 0.07)], s + 0.02, at=(0, 0, 0.415)), "metal_black")
    a.add(torus(0.035, 0.007, at=(0, 0, 0.51), segments=12, minor_segments=4, rot=(math.pi / 2, 0, 0)), "metal_black")
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.018, 0.018, 0.37), (sx * (s / 2 - 0.009), sy * (s / 2 - 0.009), 0.2))
    a.box("glass", (s - 0.03, s - 0.03, 0.36), (0, 0, 0.21))
    a.add(cylinder(0.035, 0.12, (0, 0, 0.09), segments=12), "cream")
    a.add(sphere(0.012, (0, 0, 0.165), scale=(1, 1, 1.8), segments=8, rings=6), "fire_glow")


def garden_lantern_02(a):
    # Rattan woven lantern with a glowing core.
    prof = [(0.06, 0.0)]
    for k in range(1, 10):
        t = k / 10
        prof.append((0.06 + 0.08 * math.sin(math.pi * t), 0.4 * t))
    prof.append((0.04, 0.4))
    a.add(lathe(prof, segments=14), "lamp_glow")
    for k in range(10):
        ang = 2 * math.pi * k / 10
        pts = [((r + 0.004) * math.cos(ang), (r + 0.004) * math.sin(ang), z) for r, z in prof]
        a.add(tube(pts, 0.005, 4), "rattan")
    a.add(torus(0.045, 0.008, at=(0, 0, 0.43), segments=12, minor_segments=4, rot=(math.pi / 2, 0, 0)), "leather_tan")


def garden_lantern_03(a):
    # Stone pagoda-style path light.
    a.add(cylinder(0.12, 0.05, (0, 0, 0.025), segments=8), "stone")
    a.add(cylinder(0.05, 0.2, (0, 0, 0.15), segments=8), "stone")
    a.box("stone", (0.18, 0.18, 0.14), (0, 0, 0.32), bevel=0.01)
    a.box("lamp_glow", (0.1, 0.19, 0.08), (0, 0, 0.32))
    a.box("lamp_glow", (0.19, 0.1, 0.08), (0, 0, 0.32))
    a.add(prism([(-0.16, 0.0), (0.16, 0.0), (0.0, 0.12)], 0.3, at=(0, 0, 0.39)), "stone")
    a.add(sphere(0.03, (0, 0, 0.52), segments=8, rings=6), "stone")


def bbq_04(a):
    # Kamado egg grill set into a teak table with two side shelves.
    w, d = 1.4, 0.6
    leg_set(a, "teak", w, d, 0.78, style="square", inset=0.03, thick=0.06)
    a.box("teak", (w, d, 0.04), (0, 0, 0.78), bevel=0.008)
    a.box("teak", (w - 0.08, d - 0.08, 0.025), (0, 0, 0.2), bevel=0.004)
    for sy in (-1, 1):
        a.box("teak", (w - 0.08, 0.025, 0.1), (0, sy * (d / 2 - 0.02), 0.72), bevel=0.004)
    egg = [(0.0, 0.42), (0.16, 0.44), (0.25, 0.55), (0.28, 0.7), (0.27, 0.82)]
    a.add(lathe(egg, at=(0, 0, 0), segments=28, cap_top=False), "sage")
    lid = [(0.272, 0.0), (0.26, 0.1), (0.2, 0.2), (0.1, 0.25), (0.0, 0.26)]
    a.add(lathe(lid, at=(0, 0, 0.83), segments=28, cap_bottom=False), "sage")
    a.add(torus(0.275, 0.01, at=(0, 0, 0.83), segments=28, minor_segments=4), "metal_black")
    a.add(cylinder(0.05, 0.06, (0, 0, 1.11), segments=14), "metal_black")
    a.add(cylinder(0.06, 0.01, (0, 0, 1.145), segments=14), "metal_black")
    a.add(tube([(0, -0.25, 0.97), (0, -0.33, 0.97), (0, -0.33, 0.93)], 0.012, 6), "metal_black")
    a.box("wood_dark", (0.14, 0.03, 0.03), (0, -0.34, 0.975), bevel=0.008)
    a.box("metal_black", (0.1, 0.01, 0.06), (0, -0.25, 0.5))
    for x in (-0.5, 0.5):
        a.box("wood_mid", (0.25, 0.18, 0.03), (x, 0.05, 0.815), bevel=0.006)
    a.add(cylinder(0.06, 0.15, (0.52, -0.12, 0.875), segments=14), "ceramic_white")
    for k in range(3):
        a.add(cylinder(0.005, 0.3, (0.5 + k * 0.025, -0.12, 0.95), segments=6, rot=(0.1 * (k - 1), 0.1, 0)), "stainless")


def garden_sofa_04(a):
    # Pallet sofa: two stacked pallets, a pallet back and thick outdoor cushions.
    w, d = 2.0, 0.85
    for z in (0.0, 0.14):
        for k in range(9):
            x = -w / 2 + 0.06 + k * (w - 0.12) / 8
            a.box("wood_light", (0.1, d, 0.022), (x, 0, z + 0.131), bevel=0.003)
        for y in (-d / 2 + 0.05, 0.0, d / 2 - 0.05):
            a.box("wood_light", (w, 0.09, 0.1), (0, y, z + 0.06), bevel=0.006)
    for k in range(7):
        z = 0.32 + k * 0.065
        a.box("wood_light", (w, 0.022, 0.055), (0, d / 2 - 0.04, z), bevel=0.003)
    for x in (-w / 2 + 0.05, 0.0, w / 2 - 0.05):
        a.box("wood_light", (0.09, 0.08, 0.5), (x, d / 2 - 0.0, 0.53), bevel=0.006)
    for i in range(2):
        a.add(cushion((w / 2 - 0.02, d - 0.12, 0.15), at=(-w / 4 + i * w / 2, -0.06, 0.36), round_=0.05, crown=0.15), "outdoor_fabric")
    for x, mat in ((-0.55, "outdoor_stripe"), (0.0, "outdoor_fabric"), (0.55, "terracotta")):
        a.add(cushion((0.55, 0.16, 0.42), at=(x, d / 2 - 0.16, 0.62), round_=0.06, crown=0.25, rot=(-0.2, 0, 0)), mat)
    a.add(cushion((0.38, 0.12, 0.38), at=(0.72, 0.1, 0.6), round_=0.06, crown=0.35, rot=(-0.3, 0, -0.25)), "ochre")


def garden_table_04(a):
    # White cast-metal oval table with a lattice top and curved legs.
    w, d, h = 1.6, 0.9, 0.75
    ring = [((w / 2 - 0.025) * math.cos(2 * math.pi * k / 48), (d / 2 - 0.025) * math.sin(2 * math.pi * k / 48), h - 0.02) for k in range(49)]
    a.add(tube(ring, 0.025, 8), "white_paint")
    inner = cylinder(0.5, 0.006, segments=40)
    bmesh.ops.scale(inner, vec=Vector((w - 0.12, d - 0.12, 1.0)), verts=inner.verts)
    bmesh.ops.translate(inner, vec=Vector((0, 0, h - 0.031)), verts=inner.verts)
    a.add(inner, "charcoal")
    for k in range(-7, 8):
        x = k * 0.09
        half = (d - 0.12) / 2 * math.sqrt(max(0.0, 1 - (x / ((w - 0.12) / 2)) ** 2))
        if half > 0.02:
            a.box("white_paint", (0.018, half * 2, 0.024), (x, 0, h - 0.018))
    for k in range(-4, 5):
        y = k * 0.09
        half = (w - 0.12) / 2 * math.sqrt(max(0.0, 1 - (y / ((d - 0.12) / 2)) ** 2))
        if half > 0.02:
            a.box("white_paint", (half * 2, 0.018, 0.024), (0, y, h - 0.018))
    for sx in (-1, 1):
        for sy in (-1, 1):
            leg = []
            for k in range(9):
                t = k / 8
                spread = 0.21 * t * t
                leg.append((sx * (0.45 + spread), sy * (0.22 + spread * 0.55), (h - 0.03) * (1 - t)))
            a.add(tube(leg, 0.02, 8), "white_paint")
    zr = 0.25
    t = 1 - zr / (h - 0.03)
    rx, ry = (0.45 + 0.21 * t * t) * math.sqrt(2), (0.22 + 0.21 * t * t * 0.55) * math.sqrt(2)
    a.add(tube([(rx * math.cos(2 * math.pi * k / 40), ry * math.sin(2 * math.pi * k / 40), zr) for k in range(41)], 0.012, 6), "white_paint")


def garden_lounger_04(a):
    # White resin lounger with a curved body, back wheels and a sage cushion.
    L, W = 1.95, 0.68
    prof = [(-L / 2, 0.24), (-L / 2 + 0.3, 0.3), (0.1, 0.32), (0.3, 0.36), (0.55, 0.6), (L / 2 - 0.05, 0.86)]
    for (y0, z0), (y1, z1) in zip(prof, prof[1:]):
        ln = math.hypot(y1 - y0, z1 - z0)
        ang = math.atan2(z1 - z0, y1 - y0)
        a.box("white_paint", (W, ln + 0.03, 0.04), (0, (y0 + y1) / 2, (z0 + z1) / 2), rot=(ang, 0, 0), bevel=0.012)
    for sx in (-1, 1):
        a.box("white_paint", (0.05, 0.08, 0.24), (sx * (W / 2 - 0.05), -L / 2 + 0.12, 0.12), bevel=0.01)
        a.box("white_paint", (0.05, 0.1, 0.3), (sx * (W / 2 - 0.05), 0.3, 0.17), bevel=0.01)
        a.add(cylinder(0.08, 0.04, (sx * (W / 2 - 0.02), L / 2 - 0.25, 0.08), segments=16, axis="X", bevel=0.008), "charcoal")
        a.box("white_paint", (0.05, 0.12, 0.42), (sx * (W / 2 - 0.05), L / 2 - 0.25, 0.3), rot=(-0.3, 0, 0), bevel=0.01)
    for (y0, z0), (y1, z1) in zip(prof, prof[1:]):
        ln = math.hypot(y1 - y0, z1 - z0)
        ang = math.atan2(z1 - z0, y1 - y0)
        a.add(cushion((W - 0.1, ln + 0.04, 0.06), at=(0, (y0 + y1) / 2, (z0 + z1) / 2 + 0.045), round_=0.025, crown=0.1, rot=(ang, 0, 0)), "sage")
    a.add(cushion((W - 0.2, 0.16, 0.1), at=(0, L / 2 - 0.2, 0.86), round_=0.05, crown=0.3, rot=(0.95, 0, 0)), "outdoor_fabric")


def planter_04(a):
    # Raised cedar herb bed on legs with rosemary, basil and chives.
    w, d = 1.0, 0.5
    leg_set(a, "teak", w, d, 0.75, style="square", inset=0.03, thick=0.06)
    for k in range(3):
        z = 0.5 + k * 0.09
        for sy in (-1, 1):
            a.box("teak", (w, 0.025, 0.085), (0, sy * (d / 2 - 0.0125), z), bevel=0.004)
        for sx in (-1, 1):
            a.box("teak", (0.025, d, 0.085), (sx * (w / 2 - 0.0125), 0, z), bevel=0.004)
    a.box("teak", (w - 0.05, d - 0.05, 0.02), (0, 0, 0.46))
    a.box("soil", (w - 0.05, d - 0.05, 0.02), (0, 0, 0.68))
    a.box("teak", (w - 0.08, d - 0.08, 0.02), (0, 0, 0.15), bevel=0.003)
    r = rng(41)
    for k in range(7):
        x, y = -0.38 + k * 0.025, r.uniform(-0.1, 0.1)
        stem(a, [(x, y, 0.69), (x + r.uniform(-0.03, 0.03), y, 0.69 + r.uniform(0.2, 0.28))], r=0.004)
        for j in range(5):
            a.add(leaf(0.05, 0.012, at=(x, y, 0.75 + j * 0.035), yaw=j * 1.7, pitch=0.9, bend=0.1, thickness=0.003), "leaf_dark")
    leaf_crown(a, 42, (0.0, 0.0, 0.69), 16, 0.11, 0.07, mats=("leaf_light", "leaf"), pitch=(0.2, 0.8))
    for k in range(18):
        x, y = 0.25 + r.uniform(-0.12, 0.12), r.uniform(-0.12, 0.12)
        stem(a, [(x, y, 0.69), (x, y, 0.69 + r.uniform(0.12, 0.2))], r=0.003, mat="leaf")
    for k in range(4):
        a.add(sphere(0.012, (0.25 + r.uniform(-0.1, 0.1), r.uniform(-0.1, 0.1), 0.87), segments=8, rings=5), "flower_lilac")
    a.box("wood_light", (0.12, 0.01, 0.06), (-0.3, -d / 2 - 0.006, 0.6), bevel=0.002)


def parasol_03(a):
    # Thatched straw parasol: teak pole, hexagonal cone of layered straw.
    a.add(cylinder(0.25, 0.08, (0, 0, 0.04), segments=24, bevel=0.015), "concrete")
    a.add(cylinder(0.035, 2.2, (0, 0, 1.1), segments=10), "teak")
    for layer, (r0, z0, r1, z1) in enumerate(((1.1, 1.72, 0.65, 2.0), (0.75, 1.92, 0.3, 2.18), (0.35, 2.12, 0.02, 2.3))):
        cone = lathe([(r0, 0.0), (r1, z1 - z0)], segments=6, cap_bottom=False, cap_top=(layer == 2))
        bmesh.ops.translate(cone, vec=Vector((0, 0, z0)), verts=cone.verts)
        a.add(cone, "wicker" if layer % 2 == 0 else "rattan")
        fringe = lathe([(r0 + 0.01, 0.0), (r0 - 0.02, 0.06)], segments=6, cap_bottom=False, cap_top=False)
        bmesh.ops.translate(fringe, vec=Vector((0, 0, z0 - 0.05)), verts=fringe.verts)
        a.add(fringe, "rattan")
    for k in range(6):
        ang = 2 * math.pi * k / 6 + math.pi / 6
        a.add(tube([(0, 0, 1.6), (math.cos(ang) * 0.95, math.sin(ang) * 0.95, 1.74)], 0.012, 6), "teak")


def garden_lantern_04(a):
    # Paper lantern post: a teak post with a curved arm and three glowing paper lanterns.
    a.add(cylinder(0.12, 0.05, (0, 0, 0.025), segments=16, bevel=0.01), "stone")
    a.box("teak", (0.06, 0.06, 1.5), (0, 0, 0.775), bevel=0.008)
    arm = [(0, 0, 1.45), (0.15, 0, 1.5), (0.35, 0, 1.48), (0.55, 0, 1.4)]
    a.add(tube(arm, 0.015, 8), "teak")
    for k, (x, drop, r, mat) in enumerate(((0.2, 0.25, 0.08, "lampshade"), (0.38, 0.35, 0.1, "pink_light"), (0.54, 0.22, 0.07, "lampshade"))):
        top = 1.49 - 0.0 if k == 0 else (1.48 if k == 1 else 1.41)
        cz = top - drop
        a.add(tube([(x, 0, top), (x, 0, cz + r)], 0.002, 4), "charcoal")
        a.add(sphere(r, (x, 0, cz), scale=(1, 1, 0.9), segments=14, rings=8), mat)
        for z in (-0.5, 0.0, 0.5):
            rr = r * math.sqrt(1 - z * z) * 1.01
            a.add(torus(rr, 0.003, at=(x, 0, cz + z * r * 0.9), segments=14, minor_segments=3), "wicker")
        a.add(cylinder(r * 0.4, 0.015, (x, 0, cz + r * 0.9), segments=10), "charcoal")


FAMILIES = [
    {"family": "bbq", "group": "outdoor", "category": "outdoor", "room": "terrace", "replaces": "_barbecue() in villa_garden_extras.gd",
     "priority": 1, "target": (None, None, None), "tolerance": 0.2, "tri_budget": 8000, "collision": "box",
     "variants": [
         {"id": "bbq_01", "name": "Gas grill cart", "build": bbq_01, "desc": "Black cart with stainless doors, side shelves, knobs, rounded hood and wheels."},
         {"id": "bbq_02", "name": "Terracotta kettle grill", "build": bbq_02, "desc": "Round kettle and lid on three legs with an ash pan and a wooden handle."},
         {"id": "bbq_03", "name": "Brick and stone barbecue", "build": bbq_03, "desc": "Built-in brick base with a wood store, glowing grill, stone chimney hood and teak shelf."},
         {"id": "bbq_04", "name": "Kamado grill table", "build": bbq_04, "desc": "Sage ceramic egg grill set into a teak table with side boards and a tool jar."},
     ]},
    {"family": "garden_sofa", "group": "outdoor", "category": "outdoor", "room": "lounge corner, pergola",
     "replaces": "_sofa_block() lounge corner", "priority": 1, "target": (2.0, 0.85, None), "tolerance": 0.12,
     "tri_budget": 7000, "collision": "box", "anchors": {"seat_height": 0.42},
     "variants": [
         {"id": "garden_sofa_01", "name": "Rattan garden sofa", "build": garden_sofa_01, "desc": "Woven rattan frame with cream seat and back cushions and a striped pillow."},
         {"id": "garden_sofa_02", "name": "Teak slatted sofa", "build": garden_sofa_02, "desc": "Slatted teak bench-sofa with a striped seat pad and two pillows."},
         {"id": "garden_sofa_03", "name": "Low lounge sofa", "build": garden_sofa_03, "desc": "Charcoal tube frame with deep sage cushions and an ochre pillow."},
         {"id": "garden_sofa_04", "name": "Pallet sofa", "build": garden_sofa_04, "desc": "Two stacked light-wood pallets and a pallet back with thick cream, striped and terracotta cushions."},
     ]},
    {"family": "garden_armchair", "group": "outdoor", "category": "outdoor", "room": "lounge corner, pool deck",
     "replaces": "(new seat type)", "priority": 2, "target": (0.8, 0.8, None), "tolerance": 0.15, "tri_budget": 5000,
     "collision": "box",
     "variants": [
         {"id": "garden_armchair_01", "name": "Rattan bowl chair", "build": garden_armchair_01, "desc": "Rattan bowl on a pedestal with a cream cushion and a striped back pad."},
         {"id": "garden_armchair_02", "name": "Sage Adirondack chair", "build": garden_armchair_02, "desc": "Painted slatted chair with a fan back and wide armrests."},
     ]},
    {"family": "garden_chair", "group": "outdoor", "category": "outdoor", "room": "pergola, balcony", "replaces": "picnic benches, balcony_chair1-2",
     "priority": 2, "target": (0.5, 0.5, None), "tolerance": 0.2, "tri_budget": 3000, "collision": "box",
     "anchors": {"seat_height": 0.45},
     "variants": [
         {"id": "garden_chair_01", "name": "Folding bistro chair", "build": garden_chair_01, "desc": "Black metal X frame with teak seat and back slats."},
         {"id": "garden_chair_02", "name": "Woven cord chair", "build": garden_chair_02, "desc": "Sage tube frame with cream cord seat and back and a terracotta pad."},
         {"id": "garden_chair_03", "name": "Cream cafe chair", "build": garden_chair_03, "desc": "Rounded cream seat with a curved low back on tapered legs."},
     ]},
    {"family": "garden_table", "group": "outdoor", "category": "outdoor", "room": "pergola, balcony, terrace",
     "replaces": "picnic_table, balcony_table, lounger side table", "priority": 2, "target": (None, None, 0.75), "tolerance": 0.06,
     "tri_budget": 4500, "collision": "box", "anchors": {"top_height": 0.74},
     "variants": [
         {"id": "garden_table_01", "name": "Teak dining table", "build": garden_table_01, "desc": "1.6 m slatted teak table with a parasol collar."},
         {"id": "garden_table_02", "name": "Mosaic bistro table", "build": garden_table_02, "desc": "Round tiled top in terracotta, blue, cream, ochre and sage on a tripod base."},
         {"id": "garden_table_03", "name": "Picnic table", "build": garden_table_03, "desc": "Light wood picnic table with attached benches and A-frame legs."},
         {"id": "garden_table_04", "name": "White lattice oval table", "build": garden_table_04, "desc": "White cast-metal oval table with a lattice top, curved legs and a ring stretcher."},
     ]},
    {"family": "garden_lounger", "group": "outdoor", "category": "outdoor", "room": "pool deck", "replaces": "_lounger() in villa_exterior.gd",
     "priority": 1, "target": (0.68, 1.95, None), "tolerance": 0.1, "tri_budget": 4000, "collision": "box",
     "notes": "Length runs along Y with the head at +Y; the live loungers lie along X with feet toward +X (rotate 90 degrees).",
     "variants": [
         {"id": "garden_lounger_01", "name": "Teak lounger", "build": garden_lounger_01, "desc": "Slatted teak lounger with raised back, cream pad, striped head pillow and wheels."},
         {"id": "garden_lounger_02", "name": "Rattan daybed lounger", "build": garden_lounger_02, "desc": "Woven rattan base with curved sides and a thick sage mattress."},
         {"id": "garden_lounger_03", "name": "Sling deck lounger", "build": garden_lounger_03, "desc": "White metal frame with a striped canvas sling and a head pillow."},
         {"id": "garden_lounger_04", "name": "Curved resin lounger", "build": garden_lounger_04, "desc": "White curved lounger body with back wheels and a segmented sage cushion."},
     ]},
    {"family": "planter", "group": "outdoor", "category": "plants", "room": "terrace, pergola, pool deck",
     "replaces": "PergolaPot, PotPlant (villa_garden_extras.gd)", "priority": 2, "target": (None, None, None), "tolerance": 0.2,
     "tri_budget": 8000, "collision": "cylinder r 0.25",
     "variants": [
         {"id": "planter_01", "name": "Urn with ball shrub", "build": planter_01, "desc": "Tall terracotta urn with a clipped round shrub."},
         {"id": "planter_02", "name": "Lavender trough", "build": planter_02, "desc": "Teak trough planter full of lavender spikes."},
         {"id": "planter_03", "name": "Concrete palm pot", "build": planter_03, "desc": "Plain concrete cylinder with a small palm."},
         {"id": "planter_04", "name": "Raised herb bed", "build": planter_04,
          "desc": "Cedar raised bed on legs with rosemary, basil and flowering chives and a little plant label."},
     ]},
    {"family": "parasol", "group": "outdoor", "category": "outdoor", "room": "pool deck, terrace", "replaces": "lounger side table parasol",
     "priority": 3, "target": (None, None, 2.3), "tolerance": 0.1, "tri_budget": 2500, "collision": "cylinder r 0.25 (base only)",
     "variants": [
         {"id": "parasol_01", "name": "Market parasol", "build": parasol_01, "desc": "Round cream canopy with a striped fringe on a teak pole."},
         {"id": "parasol_02", "name": "Cantilever parasol", "build": parasol_02, "desc": "Square striped canopy offset from a charcoal post on a cross base."},
         {"id": "parasol_03", "name": "Straw parasol", "build": parasol_03,
          "desc": "Three tiers of hexagonal thatched straw on a teak pole with a concrete base."},
     ]},
    {"family": "garden_lantern", "group": "outdoor", "category": "outdoor", "room": "pergola, paths, terrace",
     "replaces": "Lantern (pergola dressing)", "priority": 3, "target": (None, None, None), "tolerance": 0.2, "tri_budget": 2500,
     "collision": "none",
     "variants": [
         {"id": "garden_lantern_01", "name": "Box candle lantern", "build": garden_lantern_01, "desc": "Black metal frame, glass sides and a lit candle."},
         {"id": "garden_lantern_02", "name": "Woven rattan lantern", "build": garden_lantern_02, "desc": "Glowing rounded core inside rattan ribs with a leather loop."},
         {"id": "garden_lantern_03", "name": "Stone path light", "build": garden_lantern_03, "desc": "Small stone pagoda light with glowing windows."},
         {"id": "garden_lantern_04", "name": "Paper lantern post", "build": garden_lantern_04,
          "desc": "Teak post with a curved arm holding three glowing paper lanterns."},
     ]},
]
