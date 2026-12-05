"""Lighting, rugs, plants, vases, hall and bathroom pieces, toys."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import cabinet, flower, leaf_crown, leg_set, pot, shade, stem, table_top

# --- Floor lamps (0.40 x 1.60) ----------------------------------------------------------------


def floor_lamp_01(a):
    # Tripod oak legs, linen drum shade.
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        a.add(tube([(math.cos(ang) * 0.2, math.sin(ang) * 0.2, 0.0), (0, 0, 1.0)], 0.014, 8), "oak")
    a.add(cylinder(0.012, 0.32, (0, 0, 1.14), segments=8), "brass")
    shade(a, "lampshade", 0.2, 0.19, 0.3, 1.27, style="drum")


def floor_lamp_02(a):
    # Arc lamp: weighted base, brass arc, dome shade.
    a.add(cylinder(0.15, 0.04, (0, 0.0, 0.02), segments=24, bevel=0.01), "stone")
    pts = [(0.0, 0.0, 0.04), (0.0, 0.0, 1.1)]
    for k in range(1, 13):
        phi = math.radians(150 * k / 12)
        pts.append((0.0, -0.35 + 0.35 * math.cos(phi), 1.1 + 0.35 * math.sin(phi)))
    a.add(tube(pts, 0.012, 8), "brass")
    end = pts[-1]
    a.add(cylinder(0.01, 0.08, (end[0], end[1], end[2] - 0.04), segments=8), "brass")
    shade(a, "brass", 0.17, 0.04, 0.17, end[2] - 0.25, style="dome")


def floor_lamp_03(a):
    # Paper lantern on a slim black stand.
    a.add(cylinder(0.13, 0.025, (0, 0, 0.0125), segments=20, bevel=0.006), "metal_black")
    a.add(cylinder(0.01, 1.1, (0, 0, 0.58), segments=8), "metal_black")
    prof = [(0.03, 0.0)]
    for k in range(1, 12):
        t = k / 12
        prof.append((0.06 + 0.15 * math.sin(math.pi * t), 0.42 * t))
    prof.append((0.03, 0.42))
    bm = lathe(prof, at=(0, 0, 1.12), segments=20)
    a.add(bm, "lamp_glow")
    for k in range(1, 6):
        z = 1.12 + 0.42 * k / 6
        r = 0.06 + 0.15 * math.sin(math.pi * k / 6) + 0.003
        a.add(torus(r, 0.003, at=(0, 0, z), segments=20, minor_segments=3), "lampshade")


def floor_lamp_04(a):
    # Pleated shade on a turned wooden column.
    a.add(lathe([(0.15, 0.0), (0.15, 0.03), (0.06, 0.06), (0.03, 0.12), (0.025, 0.4), (0.04, 0.48), (0.025, 0.56),
                 (0.022, 1.1), (0.035, 1.16), (0.015, 1.2)], segments=20), "wood_mid")
    a.add(cylinder(0.008, 0.12, (0, 0, 1.26), segments=8), "brass")
    shade(a, "pink_light", 0.24, 0.14, 0.3, 1.24, style="pleated")


# --- Table lamps (0.30 x 0.45) -------------------------------------------------------------------


def table_lamp_01(a):
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.11, 0.08), (0.12, 0.14), (0.08, 0.2), (0.03, 0.24), (0.03, 0.26)], segments=24), "ceramic_glaze")
    a.add(cylinder(0.007, 0.06, (0, 0, 0.29), segments=8), "brass")
    shade(a, "lampshade", 0.15, 0.11, 0.17, 0.27, style="drum")


def table_lamp_02(a):
    # Mushroom lamp.
    a.add(lathe([(0.0, 0.0), (0.1, 0.0), (0.1, 0.015), (0.04, 0.04), (0.03, 0.28)], segments=24), "terracotta")
    prof = [(0.03, 0.27)]
    for k in range(9):
        ang = math.pi / 2 * (1 - k / 8)
        prof.append((0.15 * math.cos(ang) + 0.001, 0.27 + 0.13 * math.sin(ang)))
    prof = [(0.15, 0.27)] + [(r, z) for r, z in reversed(prof[1:])]
    a.add(lathe([(0.15, 0.27)] + [(0.15 * math.cos(math.pi / 2 * k / 8), 0.27 + 0.13 * math.sin(math.pi / 2 * k / 8)) for k in range(1, 9)],
                segments=24, cap_bottom=True, cap_top=False), "terracotta")
    a.add(cylinder(0.14, 0.004, (0, 0, 0.268), segments=24), "lamp_glow")


def table_lamp_03(a):
    # Brass task lamp with a hinged arm.
    a.add(cylinder(0.1, 0.025, (0, 0, 0.0125), segments=24, bevel=0.006), "brass")
    a.add(tube([(0.0, 0.0, 0.02), (0.0, 0.02, 0.26), (0.0, -0.1, 0.42)], 0.009, 8), "brass")
    a.add(sphere(0.016, (0.0, 0.02, 0.26), segments=10, rings=6), "brass")
    shade(a, "sage", 0.07, 0.03, 0.09, 0.33, style="dome")


def table_lamp_04(a):
    # Little house night light (kids' rooms).
    w, d = 0.2, 0.16
    a.box("white_paint", (w, d, 0.16), (0, 0, 0.08), bevel=0.01)
    a.add(prism([(-w / 2 - 0.02, 0.0), (w / 2 + 0.02, 0.0), (0.0, 0.11)], d + 0.03, at=(0, 0, 0.16)), "pink_fabric")
    a.box("lamp_glow", (0.05, 0.004, 0.06), (-0.045, -d / 2 - 0.001, 0.09))
    a.box("lamp_glow", (0.05, 0.004, 0.06), (0.045, -d / 2 - 0.001, 0.09))
    a.box("wood_mid", (0.04, 0.004, 0.08), (0.0, -d / 2 - 0.001, 0.04))
    a.box("white_paint", (0.03, 0.03, 0.06), (0.05, 0.02, 0.27), bevel=0.004)


# --- Rugs (2.00 x 3.00 base, fitted to each room) ------------------------------------------------


def _rug_base(a, mat, w, l, shape="rect", h=0.012):
    if shape == "rect":
        a.box(mat, (w, l, h), (0, 0, h / 2), bevel=0.004)
    elif shape == "oval":
        bm = cylinder(w / 2, h, (0, 0, 0), segments=48, bevel=0.003)
        bmesh.ops.scale(bm, vec=Vector((1, l / w, 1)), verts=bm.verts)
        bmesh.ops.translate(bm, vec=Vector((0, 0, h / 2)), verts=bm.verts)
        a.add(bm, mat)
    elif shape == "rounded":
        a.add(prism(rounded_rect(w, l, 0.25, 6), h, at=(0, 0, h / 2), axis="Z"), mat)


def rug_01(a):
    # Striped flat-weave with fringes.
    w, l = 2.0, 3.0
    _rug_base(a, "rug_wool", w, l)
    for k, mat in enumerate(("terracotta", "ochre", "sage", "ochre", "terracotta")):
        y = -1.0 + k * 0.5
        a.box(mat, (w - 0.1, 0.12, 0.004), (0, y, 0.014))
    for y in (-l / 2, l / 2):
        for k in range(24):
            x = -w / 2 + 0.06 + (w - 0.12) * k / 23
            a.box("cream", (0.012, 0.07, 0.004), (x, y + math.copysign(0.035, y), 0.003))


def rug_02(a):
    # Oval braided rug: concentric rings.
    w, l = 2.0, 3.0
    for k, mat in enumerate(("rose", "cream", "sage", "linen", "terracotta", "cream")):
        s = 1.0 - k * 0.15
        bm = cylinder(w / 2 * s, 0.014 + k * 0.001, (0, 0, 0), segments=48, bevel=0.003)
        bmesh.ops.scale(bm, vec=Vector((1, (l - (1 - s) * 0.0) / w, 1)), verts=bm.verts)
        bmesh.ops.translate(bm, vec=Vector((0, 0, (0.014 + k * 0.001) / 2)), verts=bm.verts)
        a.add(bm, mat)


def rug_03(a):
    # Soft rounded rug with a diamond border (geometric).
    w, l = 2.0, 3.0
    _rug_base(a, "cream", w, l, shape="rounded")
    a.add(prism(rounded_rect(w - 0.24, l - 0.24, 0.16, 6), 0.004, at=(0, 0, 0.014), axis="Z"), "denim")
    a.add(prism(rounded_rect(w - 0.36, l - 0.36, 0.12, 6), 0.004, at=(0, 0, 0.016), axis="Z"), "cream")
    for k in range(5):
        y = -1.0 + k * 0.5
        a.add(prism([(0.0, -0.16), (0.16, 0.0), (0.0, 0.16), (-0.16, 0.0)], 0.004, at=(0, y, 0.018), axis="Z"), "ochre")


def rug_04(a):
    # Shaggy wool rug: soft tufts across a cream base.
    w, l = 2.0, 3.0
    _rug_base(a, "rug_wool", w, l, shape="rounded", h=0.02)
    r = rng(404)
    for i in range(11):
        for j in range(16):
            x = -w / 2 + 0.12 + (w - 0.24) * i / 10 + r.uniform(-0.03, 0.03)
            y = -l / 2 + 0.12 + (l - 0.24) * j / 15 + r.uniform(-0.03, 0.03)
            a.add(sphere(0.07, (x, y, 0.022), scale=(1, 1, 0.25), segments=6, rings=3), "cream" if (i + j) % 3 else "linen")


# --- Plants (0.50 x 0.90) ----------------------------------------------------------------------------


def plant_01(a):
    # Fiddle-leaf style: broad leaves up a stem in a terracotta pot.
    top = pot(a, "terracotta", 0.18, 0.3, shape="taper")
    stem(a, [(0, 0, top - 0.02), (0.01, 0.0, 0.55), (-0.01, 0.01, 0.85)], 0.012, "wood_dark")
    r = rng(1)
    for k in range(14):
        z = 0.45 + 0.42 * k / 13
        yaw = k * 2.3 + r.uniform(-0.3, 0.3)
        a.add(leaf(0.18 - 0.04 * k / 13, 0.12, at=(0.0, 0.0, z), yaw=yaw, pitch=r.uniform(0.0, 0.5), bend=0.2), ("leaf", "leaf_dark")[k % 2])


def plant_02(a):
    # Snake plant: tall upright blades in a white pot.
    top = pot(a, "ceramic_white", 0.17, 0.26, shape="cylinder")
    r = rng(2)
    for k in range(13):
        ang = k * 2.4
        rad = r.uniform(0.0, 0.1)
        x, y = math.cos(ang) * rad, math.sin(ang) * rad
        ln = r.uniform(0.4, 0.62)
        a.add(leaf(ln, 0.07, at=(x, y, top - 0.02), yaw=ang, pitch=r.uniform(1.25, 1.5), bend=0.05, thickness=0.008), ("leaf_dark", "leaf_light")[k % 2])


def plant_03(a):
    # Leafy monstera-like bush in a woven basket.
    top = pot(a, "wicker", 0.2, 0.34, shape="belly", rim=True)
    for k in range(5):
        ang = k * 1.26
        stem(a, [(0, 0, top - 0.02), (math.cos(ang) * 0.06, math.sin(ang) * 0.06, top + 0.18 + 0.05 * (k % 3))], 0.007)
    leaf_crown(a, 3, (0, 0, top + 0.12), 14, 0.3, 0.24, mats=("leaf", "leaf_dark"), pitch=(0.45, 1.25), bend=(0.25, 0.5),
               height_jitter=0.16)


def plant_04(a):
    # Olive tree: thin trunk and a round crown of small leaves.
    top = pot(a, "stone", 0.17, 0.26, shape="footed")
    stem(a, [(0, 0, top - 0.02), (0.02, 0.0, 0.4), (-0.02, 0.01, 0.6)], 0.015, "wood_dark")
    r = rng(4)
    for k in range(150):
        u = r.uniform(0, 2 * math.pi)
        v = r.uniform(-0.9, 1.0)
        rad = 0.22 * math.sqrt(max(0.0, 1 - v * v)) * r.uniform(0.55, 1.0)
        x, y, z = math.cos(u) * rad, math.sin(u) * rad, 0.7 + v * 0.18
        a.add(leaf(0.085, 0.03, at=(x, y, z), yaw=u + r.uniform(-0.6, 0.6), pitch=r.uniform(-0.5, 0.7), bend=0.1,
                   thickness=0.003, segments=2), ("leaf_light", "sage", "leaf")[k % 3])
    for k in range(5):
        ang = k * 1.25
        stem(a, [(-0.02, 0.01, 0.6), (math.cos(ang) * 0.12, math.sin(ang) * 0.12, 0.66 + 0.04 * (k % 2))], 0.006, "wood_dark")


def plant_05(a):
    # Trailing pothos on a wooden stand (for shelves and corners).
    leg_set(a, "wood_mid", 0.28, 0.28, 0.5, style="splayed", inset=0.03, thick=0.03, splay=0.03)
    a.box("wood_mid", (0.3, 0.3, 0.02), (0, 0, 0.5), bevel=0.005)
    top = 0.51 + 0.22
    a.add(lathe([(0.11, 0.51), (0.15, 0.73)], segments=20), "ceramic_glaze")
    a.add(cylinder(0.145, 0.01, (0, 0, top - 0.02), segments=20), "soil")
    leaf_crown(a, 5, (0, 0, top - 0.02), 10, 0.14, 0.09, mats=("leaf_light", "leaf"), pitch=(0.2, 0.8), bend=(0.1, 0.3))
    r = rng(55)
    for k in range(4):
        ang = k * 1.6 + 0.3
        pts = [(math.cos(ang) * 0.14, math.sin(ang) * 0.14, top - 0.01)]
        for s in range(1, 6):
            pts.append((math.cos(ang) * (0.16 + 0.015 * s), math.sin(ang) * (0.16 + 0.015 * s), top - 0.07 * s))
        stem(a, pts, 0.004, "stem")
        for p in pts[1:]:
            a.add(leaf(0.06, 0.045, at=p, yaw=ang + r.uniform(-1, 1), pitch=r.uniform(-0.3, 0.4), bend=0.1, thickness=0.003, segments=3), "leaf_light")


# --- Flower vases (0.20 x 0.45) ----------------------------------------------------------------------


def _bouquet(a, seed, base, count, height, spread, mats, size=0.035, petals=6):
    r = rng(seed)
    for k in range(count):
        ang = r.uniform(0, 2 * math.pi)
        rad = r.uniform(0.2, 1.0) * spread
        top = (base[0] + math.cos(ang) * rad, base[1] + math.sin(ang) * rad, base[2] + height * r.uniform(0.75, 1.0))
        stem(a, [base, ((base[0] + top[0]) / 2, (base[1] + top[1]) / 2, (base[2] + top[2]) / 2 - 0.02), top], 0.004)
        flower(a, top, size * r.uniform(0.8, 1.15), mats[k % len(mats)], petals=petals)
        if k % 2 == 0:
            mid = ((base[0] + top[0]) / 2, (base[1] + top[1]) / 2, (base[2] + top[2]) / 2)
            a.add(leaf(0.06, 0.025, at=mid, yaw=ang, pitch=0.5, bend=0.2, thickness=0.003, segments=3), "leaf")


def flower_vase_01(a):
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.075, 0.06), (0.07, 0.14), (0.035, 0.2), (0.03, 0.22), (0.04, 0.24)], segments=20), "ceramic_white")
    _bouquet(a, 11, (0, 0, 0.22), 7, 0.22, 0.09, ("flower_pink", "flower_cream"))


def flower_vase_02(a):
    # Tulips in a ribbed glass-green jar.
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.065, 0.16), (0.055, 0.18)], segments=16), "ceramic_glaze")
    r = rng(12)
    for k in range(6):
        ang = k * 1.05
        top = (math.cos(ang) * 0.06, math.sin(ang) * 0.06, 0.38 + r.uniform(-0.04, 0.04))
        stem(a, [(0, 0, 0.16), top], 0.004)
        a.add(lathe([(0.0, -0.005), (0.022, 0.01), (0.026, 0.035), (0.018, 0.055), (0.0, 0.06)], at=top, segments=8), ("flower_orange", "flower_pink")[k % 2])
        a.add(leaf(0.12, 0.03, at=(0, 0, 0.17), yaw=ang + 0.4, pitch=1.0, bend=0.3, thickness=0.003), "leaf_light")


def flower_vase_03(a):
    # Wild meadow bunch in a terracotta jug with a handle.
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.08, 0.08), (0.07, 0.15), (0.045, 0.2), (0.05, 0.22)], segments=20), "terracotta")
    a.add(tube([(0.06, 0.0, 0.18), (0.11, 0.0, 0.16), (0.1, 0.0, 0.08), (0.075, 0.0, 0.07)], 0.009, 6), "terracotta")
    _bouquet(a, 13, (0, 0, 0.2), 9, 0.2, 0.12, ("flower_yellow", "flower_lilac", "flower_cream"), size=0.025, petals=5)


def flower_vase_04(a):
    # Single dried pampas-like stems in a tall cream bottle.
    a.add(lathe([(0.0, 0.0), (0.045, 0.0), (0.06, 0.12), (0.04, 0.24), (0.016, 0.3), (0.02, 0.32)], segments=20), "cream")
    r = rng(14)
    for k in range(5):
        ang = k * 1.3
        top = (math.cos(ang) * 0.1, math.sin(ang) * 0.1, 0.55 + r.uniform(-0.05, 0.05))
        stem(a, [(0, 0, 0.3), top], 0.003, "ochre")
        a.add(sphere(0.025, (top[0], top[1], top[2] + 0.04), scale=(0.7, 0.7, 2.2), segments=8, rings=6), "flower_cream")


# --- Vases (0.20 x 0.30) ---------------------------------------------------------------------------


def vase_01(a):
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.11, 0.1), (0.09, 0.2), (0.04, 0.26), (0.045, 0.3)], segments=24), "ceramic_blue")


def vase_02(a):
    # Bud vase trio on a little tray.
    a.box("oak", (0.3, 0.12, 0.015), (0, 0, 0.0075), bevel=0.004)
    for k, (h, mat) in enumerate(((0.18, "terracotta"), (0.24, "cream"), (0.14, "sage"))):
        x = -0.09 + k * 0.09
        a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.04, h * 0.4), (0.015, h * 0.85), (0.02, h)], at=(x, 0, 0.015), segments=16), mat)


def vase_03(a):
    # Round ribbed vase.
    prof = [(0.0, 0.0)]
    for k in range(1, 13):
        t = k / 12
        prof.append((0.04 + 0.08 * math.sin(math.pi * t * 0.95), 0.25 * t))
    bm = lathe(prof + [(0.04, 0.25)], segments=32)
    for v in bm.verts:
        ang = math.atan2(v.co.y, v.co.x)
        f = 1 + 0.04 * math.cos(12 * ang)
        v.co.x *= f
        v.co.y *= f
    a.add(bm, "ochre")


# --- Console tables (1.20 x 0.40 x 0.80) ----------------------------------------------------------------


def console_table_01(a):
    w, d, h = 1.2, 0.38, 0.8
    table_top(a, "oak", w, d, h, t=0.03)
    leg_set(a, "metal_black", w, d, h - 0.03, style="metal", inset=0.02)
    a.box("oak", (w - 0.06, d - 0.04, 0.025), (0, 0, 0.2), bevel=0.004)
    for x in (-0.3, 0.3):
        a.box("wicker", (0.34, d - 0.1, 0.16), (x, 0, 0.29), bevel=0.02)


def console_table_02(a):
    # Half-moon console in cream with a drawer.
    w, d, h = 1.2, 0.4, 0.8
    pts = [(math.cos(math.pi * k / 24) * w / 2, -math.sin(math.pi * k / 24) * d * 2 + d / 2) for k in range(25)]
    pts = [(p[0], max(-d / 2, p[1])) for p in pts]
    a.add(prism(pts, 0.03, at=(0, 0, h - 0.015), axis="Z"), "wood_light")
    a.add(prism([(p[0] * 0.95, p[1] * 0.95 + 0.01) for p in pts], 0.12, at=(0, 0, h - 0.09), axis="Z"), "white_paint")
    for x, y in ((-0.45, 0.12), (0.45, 0.12), (-0.25, -0.1), (0.25, -0.1)):
        a.add(cylinder(0.015, h - 0.15, (x, y, (h - 0.15) / 2), r2=0.022, segments=10), "white_paint")
    a.add(sphere(0.016, (0, -d / 2 - 0.01, h - 0.09), segments=10, rings=6), "brass")


def console_table_03(a):
    cabinet(a, 1.2, 0.36, 0.8, body="wood_walnut", front="wood_walnut", columns=(("drawer", "slats"), ("drawer", "slats")),
            leg_h=0.12, legs="tapered", leg_mat="wood_walnut", handle="cutout")


# --- Wall mirrors (0.60 x 0.90, hung on the wall: back at +Y) ---------------------------------------


def wall_mirror_01(a):
    # Arched oak mirror.
    pts = [(0.3, 0.0)] + [(0.3 * math.cos(math.pi * k / 16), 0.6 + 0.3 * math.sin(math.pi * k / 16)) for k in range(17)] + [(-0.3, 0.0)]
    a.add(prism(pts, 0.035, at=(0, 0, 0)), "oak")
    inner = [(0.25, 0.05)] + [(0.25 * math.cos(math.pi * k / 16), 0.6 + 0.25 * math.sin(math.pi * k / 16)) for k in range(17)] + [(-0.25, 0.05)]
    a.add(prism(inner, 0.006, at=(0, -0.018, 0)), "mirror")


def wall_mirror_02(a):
    # Round brass mirror with a leather strap.
    a.add(torus(0.3, 0.02, at=(0, 0, 0.36), segments=40, minor_segments=8, rot=(math.pi / 2, 0, 0)), "brass")
    a.add(cylinder(0.29, 0.006, (0, 0.006, 0.36), segments=40, axis="Y"), "mirror")
    a.add(tube([(0.0, 0.012, 0.66), (0.0, 0.012, 0.9)], 0.01, 6), "leather_tan")
    a.box("leather_tan", (0.03, 0.006, 0.26), (0, 0.016, 0.77), bevel=0.003)


def wall_mirror_03(a):
    # Rattan sunburst mirror.
    a.add(cylinder(0.2, 0.01, (0, 0.0, 0.45), segments=32, axis="Y"), "mirror")
    a.add(torus(0.21, 0.018, at=(0, 0, 0.45), segments=32, minor_segments=6, rot=(math.pi / 2, 0, 0)), "rattan")
    for k in range(24):
        ang = 2 * math.pi * k / 24
        r0, r1 = 0.22, 0.42 if k % 2 == 0 else 0.34
        a.add(tube([(math.cos(ang) * r0, 0.006, 0.45 + math.sin(ang) * r0), (math.cos(ang) * r1, 0.006, 0.45 + math.sin(ang) * r1)], 0.007, 5), "rattan")


# --- Coat stands (0.45 x 1.80) --------------------------------------------------------------------------


def coat_stand_01(a):
    a.add(lathe([(0.2, 0.0), (0.2, 0.02), (0.05, 0.05), (0.03, 0.1), (0.025, 1.7), (0.04, 1.75), (0.0, 1.8)], segments=16), "wood_mid")
    for k in range(6):
        ang = 2 * math.pi * k / 6
        z = 1.62 if k % 2 == 0 else 1.5
        a.add(tube([(math.cos(ang) * 0.02, math.sin(ang) * 0.02, z - 0.05), (math.cos(ang) * 0.12, math.sin(ang) * 0.12, z + 0.04)], 0.01, 6), "wood_mid")
        a.add(sphere(0.018, (math.cos(ang) * 0.13, math.sin(ang) * 0.13, z + 0.05), segments=8, rings=6), "brass")
    a.add(prism([(-0.17, 0.0), (0.17, 0.0), (0.2, -0.05), (0.14, -0.75), (-0.14, -0.75), (-0.2, -0.05)], 0.07, at=(0.13, 0.0, 1.62), axis="X"), "ochre")


def coat_stand_02(a):
    # Ladder-style oak coat rack with a shelf and hooks.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.2, -0.18, 0.0), (sx * 0.18, 0.0, 1.8)], 0.02, 8), "oak")
        a.add(tube([(sx * 0.2, 0.18, 0.0), (sx * 0.18, 0.0, 1.8)], 0.02, 8), "oak")
    a.box("oak", (0.44, 0.24, 0.02), (0, 0, 0.35), bevel=0.004)
    a.box("oak", (0.42, 0.03, 0.05), (0, -0.01, 1.55), bevel=0.006)
    for x in (-0.12, 0.0, 0.12):
        a.add(tube([(x, -0.03, 1.55), (x, -0.07, 1.53), (x, -0.075, 1.58)], 0.006, 6), "metal_black")
    a.box("wicker", (0.3, 0.2, 0.14), (0, 0, 0.43), bevel=0.02)


# --- Vanities (1.20 x 0.50 x 0.85) ---------------------------------------------------------------------


def _basin(a, x, top, shape="round"):
    if shape == "round":
        a.add(lathe([(0.0, 0.0), (0.12, 0.0), (0.18, 0.1), (0.19, 0.12)], at=(x, -0.02, top), segments=24), "ceramic_white")
        a.add(cylinder(0.16, 0.004, (x, -0.02, top + 0.11), segments=24), "glass")
    else:
        a.box("ceramic_white", (0.5, 0.36, 0.12), (x, -0.02, top + 0.06), bevel=0.03)
        a.box("glass", (0.42, 0.28, 0.004), (x, -0.02, top + 0.115))
    a.add(tube([(x, 0.16, top), (x, 0.16, top + 0.24), (x, 0.08, top + 0.26)], 0.012, 8), "chrome")


def vanity_01(a):
    cabinet(a, 1.2, 0.5, 0.85, body="oak", front="oak", top="ceramic_white", columns=(("drawer", "drawer"), ("drawer", "drawer")),
            leg_h=0.12, legs="tapered", leg_mat="oak", handle="bar", handle_mat="brass", top_t=0.03)
    _basin(a, 0.0, 0.85, "round")


def vanity_02(a):
    # Painted sage vanity with two doors and a stone top with an integrated basin.
    cabinet(a, 1.2, 0.5, 0.85, body="sage", front="sage", top="stone", columns=(("door",), ("door",)), leg_h=0.08, legs="plinth",
            leg_mat="wood_dark", handle="knob", handle_mat="brass", top_t=0.04)
    _basin(a, 0.0, 0.85, "rect")


def vanity_03(a):
    # Open walnut washstand with a towel bar and basket shelf.
    w, d, h = 1.2, 0.5, 0.85
    table_top(a, "wood_walnut", w, d, h, t=0.04)
    leg_set(a, "wood_walnut", w, d, h - 0.04, style="square", inset=0.03, thick=0.05)
    a.box("wood_walnut", (w - 0.06, d - 0.06, 0.025), (0, 0, 0.2), bevel=0.004)
    for x in (-0.3, 0.3):
        a.box("wicker", (0.4, d - 0.14, 0.15), (x, 0, 0.29), bevel=0.02)
    a.add(tube([(-w / 2 - 0.03, -d / 2 + 0.06, 0.62), (-w / 2 - 0.05, -d / 2 + 0.06, 0.62), (-w / 2 - 0.05, d / 2 - 0.06, 0.62), (-w / 2 - 0.03, d / 2 - 0.06, 0.62)], 0.008, 6), "brass")
    a.box("cream", (0.03, 0.3, 0.3), (-w / 2 - 0.05, 0.0, 0.5), bevel=0.01)
    _basin(a, 0.15, 0.85, "round")


# --- Toys --------------------------------------------------------------------------------------------------


def toy_01(a):
    # Teddy bear (sitting).
    a.add(sphere(0.12, (0, 0.02, 0.12), scale=(1, 0.9, 1.05), segments=14, rings=10), "plush")
    a.add(sphere(0.095, (0, 0.0, 0.3), segments=14, rings=10), "plush")
    for sx in (-1, 1):
        a.add(sphere(0.035, (sx * 0.07, 0.0, 0.38), scale=(1, 0.6, 1), segments=10, rings=6), "plush")
        a.add(sphere(0.045, (sx * 0.12, -0.04, 0.17), scale=(0.8, 0.8, 1.3), segments=10, rings=8), "plush")
        a.add(sphere(0.05, (sx * 0.07, -0.11, 0.05), scale=(0.9, 1.3, 0.8), segments=10, rings=8), "plush")
    a.add(sphere(0.04, (0, -0.08, 0.28), scale=(1, 0.8, 0.8), segments=10, rings=8), "cream")
    a.add(sphere(0.012, (0, -0.115, 0.29), segments=8, rings=6), "charcoal")
    for sx in (-1, 1):
        a.add(sphere(0.01, (sx * 0.035, -0.085, 0.33), segments=8, rings=6), "charcoal")
    a.add(torus(0.075, 0.012, at=(0, 0.0, 0.22), segments=16, minor_segments=5), "pink_fabric")


def toy_02(a):
    # Rocking horse.
    w = 0.22
    for sx in (-1, 1):
        pts = [(sx * w / 2, -0.4 + 0.8 * k / 16, 0.06 * (1 - ((k / 16 - 0.5) * 2) ** 2) * -1 + 0.06) for k in range(17)]
        a.add(tube(pts, 0.015, 8), "wood_mid")
    for y in (-0.22, 0.22):
        for sx in (-1, 1):
            a.add(tube([(sx * w / 2, y, 0.03), (sx * 0.05, y * 0.7, 0.3)], 0.016, 8), "wood_mid")
    a.add(cushion((0.13, 0.48, 0.14), at=(0, 0, 0.36), round_=0.05, crown=0.1), "cream")
    a.add(cushion((0.1, 0.12, 0.26), at=(0, -0.24, 0.5), round_=0.04, crown=0.1, rot=(-0.4, 0, 0)), "cream")
    a.add(cushion((0.1, 0.18, 0.1), at=(0, -0.33, 0.6), round_=0.04, crown=0.1), "cream")
    a.add(cushion((0.03, 0.16, 0.18), at=(0, -0.2, 0.62), round_=0.012, crown=0.0, rot=(-0.3, 0, 0)), "terracotta")
    a.add(cushion((0.14, 0.18, 0.03), at=(0, 0.02, 0.44), round_=0.012, crown=0.0), "rose")
    a.add(tube([(0, 0.24, 0.4), (0, 0.32, 0.36), (0, 0.36, 0.28)], 0.018, 6), "terracotta")
    a.add(tube([(-0.09, -0.3, 0.58), (0.09, -0.3, 0.58)], 0.008, 6), "wood_dark")


def toy_03(a):
    # Stack of wooden toy blocks and a little ball.
    r = rng(303)
    mats = ("ochre", "sage", "rose", "denim", "cream", "terracotta")
    k = 0
    for level, count in enumerate((3, 2, 1)):
        for i in range(count):
            x = (i - (count - 1) / 2) * 0.085
            a.box(mats[k % len(mats)], (0.08, 0.08, 0.08), (x, r.uniform(-0.005, 0.005), 0.04 + level * 0.081), bevel=0.006, rot=(0, 0, r.uniform(-0.12, 0.12)))
            k += 1
    a.add(sphere(0.06, (0.2, -0.05, 0.06), segments=14, rings=10), "terracotta")
    a.add(torus(0.059, 0.006, at=(0.2, -0.05, 0.06), segments=16, minor_segments=4), "cream")


def console_table_04(a):
    # Waterfall walnut console: one bent board top and sides, a lower shelf and a drawer.
    w, d, h = 1.2, 0.4, 0.8
    t = 0.035
    r = 0.06
    prof = [(-w / 2, 0.0), (-w / 2 + t, 0.0), (-w / 2 + t, h - t - r)]
    for k in range(1, 6):
        ang = math.pi / 2 * k / 6
        prof.append((-w / 2 + t + r - r * math.cos(ang), h - t - r + r * math.sin(ang)))
    prof += [(w / 2 - t - r, h - t)]
    for k in range(1, 6):
        ang = math.pi / 2 * k / 6
        prof.append((w / 2 - t - r + r * math.sin(ang), h - t - r + r * math.cos(ang)))
    prof += [(w / 2 - t, 0.0), (w / 2, 0.0), (w / 2, h - r)]
    for k in range(1, 6):
        ang = math.pi / 2 * k / 6
        prof.append((w / 2 - r + r * math.cos(ang), h - r + r * math.sin(ang)))
    prof += [(-w / 2 + r, h)]
    for k in range(1, 6):
        ang = math.pi / 2 * k / 6
        prof.append((-w / 2 + r - r * math.sin(ang), h - r + r * math.cos(ang)))
    a.add(prism(prof, d, at=(0, 0, 0), axis="Y"), "wood_walnut")
    a.box("wood_walnut", (w - 2 * t, d - 0.03, 0.025), (0, 0.0, 0.18), bevel=0.004)
    a.box("wood_walnut", (0.5, d - 0.02, 0.1), (0, 0.0, h - t - 0.05), bevel=0.004)
    a.box("wood_dark", (0.12, 0.006, 0.02), (0, -d / 2 + 0.0, h - t - 0.05))
    for k, mat in enumerate(("book_blue", "book_cream")):
        a.box(mat, (0.26, 0.2, 0.035), (-0.3, 0.0, 0.2075 + k * 0.035), rot=(0, 0, 0.1 * k), bevel=0.003)


def vanity_04(a):
    # Travertine top on a fluted oak base with two drawers and a round vessel basin.
    w, d, h = 1.2, 0.5, 0.85
    a.box("oak", (w - 0.04, d - 0.04, 0.1), (0, 0.0, 0.05), bevel=0.005)
    a.box("oak", (w, d, h - 0.14), (0, 0, 0.1 + (h - 0.14) / 2), bevel=0.006)
    n = 22
    for k in range(n):
        x = -w / 2 + 0.03 + k * (w - 0.06) / (n - 1)
        a.add(cylinder(0.017, h - 0.2, (x, -d / 2 - 0.004, 0.13 + (h - 0.2) / 2), segments=8), "oak")
    a.box("travertine", (w + 0.02, d + 0.02, 0.04), (0, 0, h - 0.02), bevel=0.006)
    for x in (-0.3, 0.3):
        a.box("brass", (0.14, 0.012, 0.014), (x, -d / 2 - 0.025, h - 0.1), bevel=0.003)
    _basin(a, 0.0, h, "round")
    a.add(cylinder(0.05, 0.12, (-0.45, 0.1, h + 0.06), segments=14), "ceramic_glaze")
    a.add(sphere(0.04, (0.45, 0.12, h + 0.03), scale=(1.4, 1, 0.6), segments=10, rings=6), "cream")


def floor_lamp_05(a):
    # Globe lamp: travertine base, slim brass stem and an opal glass ball.
    a.add(cylinder(0.16, 0.035, (0, 0, 0.0175), segments=28, bevel=0.008), "travertine")
    a.add(cylinder(0.011, 1.36, (0, 0, 0.035 + 0.68), segments=10), "brass")
    a.add(cylinder(0.035, 0.04, (0, 0, 1.4), segments=14), "brass")
    a.add(sphere(0.16, (0, 0, 1.44 + 0.0), segments=20, rings=12, scale=(1, 1, 0.98)), "lampshade")


def floor_lamp_06(a):
    # Mushroom floor lamp: a flared column and a big blush dome.
    a.add(lathe([(0.17, 0.0), (0.17, 0.02), (0.08, 0.06), (0.045, 0.14), (0.04, 1.3), (0.05, 1.42)], segments=24), "pink_light")
    shade(a, "pink_fabric", 0.3, 0.0, 0.19, 1.41, style="dome")


def table_lamp_05(a):
    # Brass candlestick lamp with a pleated cream shade.
    a.add(lathe([(0.075, 0.0), (0.075, 0.012), (0.03, 0.03), (0.02, 0.06), (0.03, 0.08), (0.016, 0.1), (0.014, 0.26), (0.03, 0.27), (0.012, 0.29)], segments=16), "brass")
    a.add(cylinder(0.008, 0.08, (0, 0, 0.32), segments=8), "brass")
    shade(a, "lampshade", 0.13, 0.08, 0.17, 0.29, style="pleated", segments=16)


def table_lamp_06(a):
    # Moon lamp: glowing cratered sphere on a little walnut stand.
    a.add(cylinder(0.08, 0.035, (0, 0, 0.0175), segments=20, bevel=0.008), "wood_walnut")
    a.add(cylinder(0.03, 0.03, (0, 0, 0.05), r2=0.04, segments=16), "wood_walnut")
    a.add(sphere(0.13, (0, 0, 0.19), segments=20, rings=12), "lampshade")
    r = rng(14)
    for k in range(9):
        th = r.uniform(0, 2 * math.pi)
        ph = r.uniform(-0.3, 1.2)
        cx, cy, cz = math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph)
        rad = r.uniform(0.016, 0.03)
        d = 0.13 - rad * 0.8
        a.add(sphere(rad, (cx * d, cy * d, 0.19 + cz * d), segments=8, rings=5), "linen")


def rug_05(a):
    # Oval rug with a scalloped edge: cream body, rose scallops, sage centre medallion.
    w, l = 2.0, 3.0
    _rug_base(a, "cream", w - 0.2, l - 0.2, shape="oval")
    n = 30
    for k in range(n):
        t = 2 * math.pi * k / n
        x, y = (w / 2 - 0.12) * math.cos(t), (l / 2 - 0.12) * math.sin(t)
        a.add(cylinder(0.13, 0.011, (x, y, 0.0055), segments=16, bevel=0.003), "rose")
    medal = cylinder(0.5, 0.004, segments=32)
    bmesh.ops.scale(medal, vec=Vector((1.0, 1.4, 1.0)), verts=medal.verts)
    bmesh.ops.translate(medal, vec=Vector((0, 0, 0.0145)), verts=medal.verts)
    a.add(medal, "sage")


def rug_06(a):
    # Checkerboard rug in sage and cream with a narrow cream border.
    w, l = 2.0, 3.0
    _rug_base(a, "cream", w, l)
    nx, ny = 6, 9
    cw, cl = (w - 0.16) / nx, (l - 0.16) / ny
    for i in range(nx):
        for j in range(ny):
            if (i + j) % 2 == 0:
                a.box("sage", (cw, cl, 0.004), (-w / 2 + 0.08 + cw * (i + 0.5), -l / 2 + 0.08 + cl * (j + 0.5), 0.0135))


def plant_06(a):
    # Bird of paradise: tall stems with big paddle leaves in a terracotta pot.
    top = pot(a, "terracotta", 0.17, 0.3, shape="taper")
    r = rng(6)
    for k in range(9):
        ang = k * 2.4 + r.uniform(-0.2, 0.2)
        lean = r.uniform(0.1, 0.3)
        hgt = r.uniform(0.3, 0.48)
        bx, by = math.cos(ang) * 0.03, math.sin(ang) * 0.03
        tx, ty = bx + math.cos(ang) * lean * hgt, by + math.sin(ang) * lean * hgt
        stem(a, [(bx, by, top - 0.02), (tx, ty, top + hgt)], r=0.008)
        a.add(leaf(r.uniform(0.3, 0.38), 0.13, at=(tx, ty, top + hgt - 0.02), yaw=ang, pitch=r.uniform(1.05, 1.3), bend=0.12, thickness=0.006),
              ("leaf", "leaf_dark")[k % 2])
    a.add(prism([(0.0, 0.0), (0.09, 0.02), (0.0, 0.035)], 0.012, at=(0.06, 0.02, top + 0.4), axis="Y"), "flower_orange")
    a.add(prism([(0.0, 0.0), (0.05, -0.025), (0.06, 0.04)], 0.01, at=(0.1, 0.02, top + 0.42), axis="Y"), "navy")


def plant_07(a):
    # Fiddle-leaf fig: one trunk with broad rounded leaves, white belly pot.
    top = pot(a, "ceramic_white", 0.16, 0.28, shape="belly")
    trunk = [(0.0, 0.0, top - 0.02), (0.02, 0.0, top + 0.25), (0.0, 0.02, top + 0.5), (0.01, 0.0, top + 0.62)]
    a.add(tube(trunk, 0.014, 8), "wood_mid")
    r = rng(7)
    for k in range(16):
        z = top + 0.22 + k * 0.026
        ang = k * 2.4
        a.add(leaf(r.uniform(0.15, 0.2), 0.12, at=(0.01, 0.005, z), yaw=ang, pitch=r.uniform(0.25, 0.7), bend=0.15, thickness=0.006),
              ("leaf_dark", "leaf")[k % 2])


def plant_08(a):
    # Cactus trio in a long concrete trough: a tall branched one, a barrel and a small one.
    a.box("concrete", (0.5, 0.2, 0.16), (0, 0, 0.08), bevel=0.012)
    a.box("soil", (0.47, 0.17, 0.01), (0, 0, 0.155))
    a.add(cylinder(0.045, 0.62, (-0.14, 0, 0.16 + 0.31), segments=12, bevel=0.03), "leaf")
    for sx, z0, z1 in ((-1, 0.36, 0.58), (1, 0.46, 0.66)):
        x0 = -0.14 + sx * 0.04
        a.add(tube([(x0, 0, z0), (x0 + sx * 0.06, 0, z0 + 0.02), (x0 + sx * 0.07, 0, z1)], 0.026, 10), "leaf")
        a.add(sphere(0.026, (x0 + sx * 0.07, 0, z1), segments=10, rings=6), "leaf")
    a.add(sphere(0.045, (-0.14, 0, 0.78), segments=12, rings=8), "leaf")
    a.add(sphere(0.012, (-0.14, 0, 0.83), segments=8, rings=5), "flower_pink")
    a.add(sphere(0.08, (0.04, 0, 0.23), scale=(1, 1, 0.9), segments=14, rings=10), "leaf_dark")
    a.add(sphere(0.014, (0.04, 0, 0.305), segments=8, rings=5), "flower_yellow")
    a.add(cylinder(0.035, 0.12, (0.17, 0.02, 0.22), segments=10, bevel=0.02), "leaf_light")


def flower_vase_05(a):
    # Sunflowers in a tin pitcher.
    a.add(lathe([(0.07, 0.0), (0.09, 0.06), (0.085, 0.18), (0.07, 0.22), (0.08, 0.24)], segments=20, cap_top=False), "stainless")
    a.add(prism([(0.07, 0.235), (0.11, 0.25), (0.07, 0.215)], 0.04, at=(0, -0.0, 0), axis="Y", rot=(0, 0, 0)), "stainless")
    a.add(tube([(-0.075, 0.0, 0.2), (-0.13, 0.0, 0.19), (-0.13, 0.0, 0.08), (-0.085, 0.0, 0.06)], 0.008, 6), "stainless")
    r = rng(15)
    for k, (dx, dy, hgt) in enumerate(((0.0, 0.0, 0.5), (0.07, 0.03, 0.42), (-0.06, -0.04, 0.44))):
        stem(a, [(0, 0, 0.2), (dx, dy, hgt)], r=0.006)
        a.add(leaf(0.09, 0.05, at=(dx * 0.6, dy * 0.6, 0.3 + k * 0.03), yaw=k * 2.1, pitch=0.5, bend=0.2), "leaf")
        flower(a, (dx, dy, hgt), 0.065, "flower_yellow", centre="wood_dark", petals=11)


def vase_04(a):
    # Ribbed terracotta amphora with two loop handles.
    prof = [(0.05, 0.0), (0.06, 0.02), (0.11, 0.1), (0.12, 0.16), (0.09, 0.24), (0.045, 0.28), (0.04, 0.31), (0.055, 0.33)]
    a.add(lathe(prof, segments=24, cap_top=False), "terracotta")
    for z in (0.08, 0.12, 0.16, 0.2):
        rr = 0.11 if z < 0.2 else 0.105
        a.add(torus(rr + 0.004, 0.004, at=(0, 0, z), segments=24, minor_segments=4), "rust")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.045, 0, 0.3), (sx * 0.1, 0, 0.3), (sx * 0.1, 0, 0.24), (sx * 0.085, 0, 0.21)], 0.008, 6), "terracotta")


def vase_05(a):
    # Footed fluted glaze bowl piled with lemons.
    a.add(lathe([(0.07, 0.0), (0.07, 0.015), (0.03, 0.03), (0.025, 0.08), (0.06, 0.1), (0.14, 0.15), (0.15, 0.17), (0.13, 0.17), (0.0, 0.12)], segments=28), "ceramic_glaze")
    for k in range(14):
        ang = 2 * math.pi * k / 14
        a.box("ceramic_glaze", (0.012, 0.03, 0.06), (math.cos(ang) * 0.115, math.sin(ang) * 0.115, 0.135), rot=(0, 0.6, ang))
    lemons = [(0.05, 0.0, 0.16), (-0.05, 0.03, 0.16), (0.0, -0.06, 0.16), (-0.02, 0.06, 0.17), (0.01, 0.0, 0.215)]
    for k, (x, y, z) in enumerate(lemons):
        a.add(sphere(0.045, (x, y, z), scale=(1.25, 0.95, 0.95), segments=12, rings=8, rot=(0, 0, k)), "flower_yellow")
    a.add(leaf(0.07, 0.03, at=(0.01, 0.0, 0.25), yaw=0.5, pitch=0.2, bend=0.2), "leaf")


def wall_mirror_04(a):
    # Scalloped blush mirror: oval glass ringed by soft scallops.
    w, h = 0.6, 0.9
    n = 22
    for k in range(n):
        t = 2 * math.pi * k / n
        x, z = (w / 2 - 0.05) * math.cos(t), h / 2 + (h / 2 - 0.05) * math.sin(t)
        a.add(cylinder(0.06, 0.03, (x, 0.0, z), segments=12, axis="Y"), "pink_light")
    back = cylinder(0.5, 0.03, segments=36, axis="Y")
    bmesh.ops.scale(back, vec=Vector((w - 0.1, 1.0, h - 0.1)), verts=back.verts)
    bmesh.ops.translate(back, vec=Vector((0, 0.0, h / 2)), verts=back.verts)
    a.add(back, "pink_light")
    glass = cylinder(0.5, 0.004, segments=36, axis="Y")
    bmesh.ops.scale(glass, vec=Vector((w - 0.16, 1.0, h - 0.16)), verts=glass.verts)
    bmesh.ops.translate(glass, vec=Vector((0, -0.017, h / 2)), verts=glass.verts)
    a.add(glass, "mirror")


def toy_04(a):
    # Wooden toy train: engine with a chimney and two wagons with blocks.
    def wheels(x0):
        for dx in (-0.04, 0.04):
            for sy in (-1, 1):
                a.add(cylinder(0.025, 0.015, (x0 + dx, sy * 0.05, 0.025), segments=12, axis="Y"), "charcoal")
    a.box("rose", (0.16, 0.09, 0.06), (0.17, 0, 0.065), bevel=0.01)
    a.box("rose", (0.07, 0.09, 0.07), (0.12, 0, 0.13), bevel=0.01)
    a.box("wood_mid", (0.08, 0.1, 0.012), (0.12, 0, 0.17), bevel=0.003)
    a.add(cylinder(0.035, 0.09, (0.21, 0, 0.1), segments=12, axis="X"), "rose")
    a.add(cylinder(0.014, 0.05, (0.23, 0, 0.15), r2=0.02, segments=10), "charcoal")
    wheels(0.17)
    for k, (x, mat) in enumerate(((0.0, "denim"), (-0.17, "sage"))):
        a.box(mat, (0.14, 0.09, 0.05), (x, 0, 0.06), bevel=0.008)
        wheels(x)
        for j, bm in enumerate(("ochre", "pink_fabric", "flower_yellow")):
            a.box(bm, (0.035, 0.035, 0.035), (x - 0.04 + j * 0.04, 0, 0.1 + 0.0175), bevel=0.004)
        a.box("wood_dark", (0.03, 0.01, 0.01), (x + 0.085, 0, 0.05))


def toy_05(a):
    # Dollhouse: open front, two floors, pink roof and a little door.
    w, d, h = 0.5, 0.28, 0.4
    a.box("white_paint", (w, d, 0.02), (0, 0, 0.01), bevel=0.003)
    a.box("white_paint", (w, 0.02, h), (0, d / 2 - 0.01, h / 2), bevel=0.003)
    for sx in (-1, 1):
        a.box("white_paint", (0.02, d, h), (sx * (w / 2 - 0.01), 0, h / 2), bevel=0.003)
    a.box("white_paint", (w, d, 0.02), (0, 0, h / 2), bevel=0.003)
    a.box("white_paint", (0.02, d, h / 2 - 0.02), (0.05, 0, h * 0.25), bevel=0.003)
    for k, mat in enumerate(("pink_light", "sage")):
        a.box(mat, (w - 0.04, 0.004, h / 2 - 0.03), (0, d / 2 - 0.022, h * 0.25 + k * h / 2))
    roof = [(-w / 2 - 0.03, 0.0), (w / 2 + 0.03, 0.0), (0.0, 0.2)]
    a.add(prism(roof, d + 0.04, at=(0, 0, h), axis="Y"), "pink_fabric")
    a.box("ochre", (0.04, 0.03, 0.08), (-0.15, -0.01, 0.06), bevel=0.004)
    a.box("rose", (0.12, 0.08, 0.04), (0.14, 0.02, 0.04), bevel=0.01)
    a.box("leaf_light", (0.1, 0.06, 0.06), (-0.12, 0.04, 0.25), bevel=0.01)
    a.add(cylinder(0.03, 0.06, (0.15, 0.02, 0.24), segments=10), "ochre")


def toy_06(a):
    # Plush bunny: sitting body, round head, long ears, cotton tail and a bow.
    a.add(sphere(0.11, (0, 0.02, 0.11), scale=(1, 0.95, 1.05), segments=14, rings=10), "pink_light")
    a.add(sphere(0.085, (0, -0.01, 0.27), segments=14, rings=10), "pink_light")
    for sx in (-1, 1):
        a.add(sphere(0.03, (sx * 0.035, 0.0, 0.4), scale=(0.9, 0.5, 2.6), segments=10, rings=8, rot=(0, sx * 0.25, 0)), "pink_light")
        a.add(sphere(0.02, (sx * 0.037, -0.012, 0.4), scale=(0.8, 0.3, 2.2), segments=8, rings=6, rot=(0, sx * 0.25, 0)), "rose")
        a.add(sphere(0.04, (sx * 0.06, -0.09, 0.04), scale=(0.9, 1.4, 0.7), segments=10, rings=6), "pink_light")
        a.add(sphere(0.01, (sx * 0.03, -0.08, 0.29), segments=8, rings=5), "charcoal")
        a.add(sphere(0.03, (sx * 0.04, -0.11, 0.21), scale=(0.7, 0.7, 1.0), segments=8, rings=6), "pink_light")
    a.add(sphere(0.012, (0, -0.09, 0.26), segments=8, rings=5), "rose")
    a.add(sphere(0.035, (0, 0.13, 0.08), segments=10, rings=6), "white_paint")
    for sx in (-1, 1):
        a.add(sphere(0.02, (sx * 0.025, -0.06, 0.2), scale=(1.2, 0.6, 0.8), segments=8, rings=5), "sage")


def coat_stand_03(a):
    # Bentwood coat tree: curved feet, an umbrella ring and S-hooks at the top.
    a.add(lathe([(0.03, 0.0), (0.025, 1.7), (0.035, 1.76), (0.0, 1.8)], segments=12), "wood_dark")
    for k in range(4):
        ang = math.pi / 2 * k + math.pi / 4
        c, s = math.cos(ang), math.sin(ang)
        foot = [(c * 0.02, s * 0.02, 0.3), (c * 0.12, s * 0.12, 0.2), (c * 0.22, s * 0.22, 0.04), (c * 0.25, s * 0.25, 0.01)]
        a.add(tube(foot, 0.016, 8), "wood_dark")
        hook = [(c * 0.02, s * 0.02, 1.55), (c * 0.12, s * 0.12, 1.6), (c * 0.17, s * 0.17, 1.68), (c * 0.15, s * 0.15, 1.73), (c * 0.11, s * 0.11, 1.71)]
        a.add(tube(hook, 0.012, 6), "wood_dark")
        low = [(c * 0.02, s * 0.02, 1.35), (c * 0.11, s * 0.11, 1.4), (c * 0.14, s * 0.14, 1.46), (c * 0.12, s * 0.12, 1.49)]
        a.add(tube(low, 0.01, 6), "wood_dark")
    a.add(torus(0.17, 0.012, at=(0, 0, 0.45), segments=24, minor_segments=5), "wood_dark")
    for k in range(4):
        ang = math.pi / 2 * k
        a.add(tube([(0, 0, 0.45), (math.cos(ang) * 0.17, math.sin(ang) * 0.17, 0.45)], 0.008, 6), "wood_dark")
    a.add(tube([(0.12, 0.08, 0.02), (0.13, 0.08, 0.6), (0.12, 0.08, 0.72), (0.08, 0.08, 0.75)], 0.012, 6), "navy")
    a.add(cylinder(0.035, 0.45, (0.125, 0.08, 0.3), r2=0.015, segments=8), "navy")


FAMILIES = [
    {"family": "floor_lamp", "group": "decor", "category": "decor", "room": "living, study, master, girl, upper hall",
     "replaces": "floorlamp_living, floorlamp_study, floorlamp_master, floorlamp_girl, floorlamp_uphall", "priority": 2,
     "target": (None, None, 1.6), "tolerance": 0.12, "tri_budget": 3500, "collision": "cylinder r 0.15",
     "notes": "Shade insides use the emissive lamp_glow material; a real light still needs an OmniLight3D.",
     "variants": [
         {"id": "floor_lamp_01", "name": "Tripod drum lamp", "build": floor_lamp_01, "desc": "Three oak legs and a linen drum shade."},
         {"id": "floor_lamp_02", "name": "Brass arc lamp", "build": floor_lamp_02, "desc": "Stone base, brass arc and a brass dome over a reading spot."},
         {"id": "floor_lamp_03", "name": "Paper lantern lamp", "build": floor_lamp_03, "desc": "Round ribbed paper lantern on a slim black stand."},
         {"id": "floor_lamp_04", "name": "Pleated column lamp", "build": floor_lamp_04, "desc": "Turned wooden column and a blush pleated shade."},
         {"id": "floor_lamp_05", "name": "Opal globe lamp", "build": floor_lamp_05,
          "desc": "Glowing opal globe on a slim brass stem with a travertine base."},
         {"id": "floor_lamp_06", "name": "Mushroom floor lamp", "build": floor_lamp_06,
          "desc": "Flared blush column under a big pink dome that glows from below."},
     ]},
    {"family": "table_lamp", "group": "decor", "category": "decor", "room": "nightstands, desks",
     "replaces": "lamp_girl, lamp_boy, _table_lamp() dressing", "priority": 3, "target": (None, None, None), "tolerance": 0.25,
     "tri_budget": 2500, "collision": "none",
     "variants": [
         {"id": "table_lamp_01", "name": "Glazed gourd lamp", "build": table_lamp_01, "desc": "Sage glazed ceramic gourd with a drum shade."},
         {"id": "table_lamp_02", "name": "Terracotta mushroom lamp", "build": table_lamp_02, "desc": "Rounded mushroom cap on a slim stem."},
         {"id": "table_lamp_03", "name": "Brass task lamp", "build": table_lamp_03, "desc": "Bent brass arm and a small sage dome."},
         {"id": "table_lamp_04", "name": "Little house night light", "build": table_lamp_04, "desc": "Cream house with a pink roof and glowing windows."},
         {"id": "table_lamp_05", "name": "Brass candlestick lamp", "build": table_lamp_05,
          "desc": "Turned brass candlestick base with a pleated cream shade."},
         {"id": "table_lamp_06", "name": "Moon lamp", "build": table_lamp_06,
          "desc": "Glowing cratered moon on a little walnut stand: a night light for the children's rooms."},
     ]},
    {"family": "rug", "group": "decor", "category": "decor", "room": "all rooms",
     "replaces": "rug_living, rug_study, rug_master, rug_master_corner, rug_girl, rug_boy, rug_hall_*, rug_uphall", "priority": 2,
     "target": (2.0, 3.0, None), "tolerance": 0.08, "tri_budget": 9000, "collision": "none",
     "notes": "Built at 2 x 3 m; scale in X/Z to the room's rug rectangle (patterns stretch slightly).",
     "variants": [
         {"id": "rug_01", "name": "Striped flat-weave", "build": rug_01, "desc": "Wool base with terracotta, ochre and sage stripes and fringed ends."},
         {"id": "rug_02", "name": "Braided oval", "build": rug_02, "desc": "Concentric rose, cream, sage and terracotta rings."},
         {"id": "rug_03", "name": "Diamond border rug", "build": rug_03, "desc": "Rounded cream rug with a denim border and ochre diamonds."},
         {"id": "rug_04", "name": "Shaggy wool rug", "build": rug_04, "desc": "Soft tufts over a rounded cream base."},
         {"id": "rug_05", "name": "Scalloped oval rug", "build": rug_05,
          "desc": "Cream oval with a rose scalloped edge and a sage medallion."},
         {"id": "rug_06", "name": "Checkerboard rug", "build": rug_06,
          "desc": "Sage and cream checks with a narrow cream border."},
     ]},
    {"family": "plant", "group": "decor", "category": "plants", "room": "all rooms",
     "replaces": "plant_l1, plant_l2, plant_hall, plant_master, plant_uphall, plant_bath, plant_girl, plant_boy (cacti today)",
     "priority": 2, "target": (None, None, 0.9), "tolerance": 0.2, "tri_budget": 9000, "collision": "cylinder r 0.18",
     "variants": [
         {"id": "plant_01", "name": "Fiddle-leaf tree", "build": plant_01, "desc": "Broad leaves up a single stem in a terracotta pot."},
         {"id": "plant_02", "name": "Snake plant", "build": plant_02, "desc": "Tall upright two-tone blades in a white cylinder pot."},
         {"id": "plant_03", "name": "Leafy basket plant", "build": plant_03, "desc": "Wide arching leaves in a woven belly basket."},
         {"id": "plant_04", "name": "Little olive tree", "build": plant_04, "desc": "Thin trunk and a round crown of small silvery leaves in a stone pot."},
         {"id": "plant_05", "name": "Pothos on a stand", "build": plant_05, "desc": "Trailing vines from a glazed pot on a splayed wooden stand."},
         {"id": "plant_06", "name": "Bird of paradise", "build": plant_06,
          "desc": "Tall stems of big paddle leaves and one orange flower in a terracotta pot."},
         {"id": "plant_07", "name": "Fiddle-leaf fig", "build": plant_07,
          "desc": "Single trunk with broad dark leaves in a white belly pot."},
         {"id": "plant_08", "name": "Cactus trio", "build": plant_08,
          "desc": "Branched column cactus, a barrel cactus and a small one in a concrete trough, two with flowers."},
     ]},
    {"family": "flower_vase", "group": "decor", "category": "plants", "room": "tables, consoles, nightstands",
     "replaces": "_vase() dressing (villa_furniture)", "priority": 3, "target": (None, None, None), "tolerance": 0.35,
     "tri_budget": 6000, "collision": "none",
     "variants": [
         {"id": "flower_vase_01", "name": "Pink and cream posy", "build": flower_vase_01, "desc": "Round white vase with pink and cream flowers."},
         {"id": "flower_vase_02", "name": "Tulips in a jar", "build": flower_vase_02, "desc": "Orange and pink tulips with long leaves."},
         {"id": "flower_vase_03", "name": "Meadow jug", "build": flower_vase_03, "desc": "Terracotta jug of small yellow, lilac and cream flowers."},
         {"id": "flower_vase_04", "name": "Dried grasses bottle", "build": flower_vase_04, "desc": "Tall cream bottle with soft dried plumes."},
         {"id": "flower_vase_05", "name": "Sunflower pitcher", "build": flower_vase_05,
          "desc": "Three sunflowers in a tin pitcher with a handle and spout."},
     ]},
    {"family": "vase", "group": "decor", "category": "decor", "room": "shelves, consoles", "replaces": "ceramic dressing",
     "priority": 3, "target": (None, None, 0.27), "tolerance": 0.3, "tri_budget": 2500, "collision": "none",
     "variants": [
         {"id": "vase_01", "name": "Blue amphora vase", "build": vase_01, "desc": "Glazed blue belly vase."},
         {"id": "vase_02", "name": "Bud vase trio", "build": vase_02, "desc": "Three small bottles on an oak tray."},
         {"id": "vase_03", "name": "Ribbed ochre vase", "build": vase_03, "desc": "Round ribbed vase in warm ochre."},
         {"id": "vase_04", "name": "Ribbed amphora", "build": vase_04,
          "desc": "Terracotta amphora with ribbing and two loop handles."},
         {"id": "vase_05", "name": "Lemon bowl", "build": vase_05,
          "desc": "Footed fluted teal bowl piled with lemons and one leaf."},
     ]},
    {"family": "console_table", "group": "decor", "category": "furniture", "room": "halls",
     "replaces": "console_hall0, hall_console, shoe_bench", "priority": 2, "target": (1.2, 0.4, 0.8), "tolerance": 0.12,
     "tri_budget": 4500, "collision": "box",
     "variants": [
         {"id": "console_table_01", "name": "Oak and iron console", "build": console_table_01, "desc": "Oak top and shelf on black legs with two baskets."},
         {"id": "console_table_02", "name": "Half-moon console", "build": console_table_02, "desc": "Cream demilune with a drawer and a brass knob."},
         {"id": "console_table_03", "name": "Walnut slat console", "build": console_table_03, "desc": "Two drawers over slatted doors on tapered legs."},
         {"id": "console_table_04", "name": "Walnut waterfall console", "build": console_table_04,
          "desc": "One bent walnut board forms top and sides, with a slim drawer and a lower shelf with books."},
     ]},
    {"family": "wall_mirror", "group": "decor", "category": "decor", "room": "hall, bathrooms, bedrooms",
     "replaces": "A09_hall_mirror, vanity mirror", "priority": 2, "target": (None, None, 0.9), "tolerance": 0.12,
     "tri_budget": 3000, "collision": "none",
     "notes": "Hangs on a wall: its back faces +Y (Godot -Z) like every other asset; origin at the bottom centre.",
     "variants": [
         {"id": "wall_mirror_01", "name": "Arched oak mirror", "build": wall_mirror_01, "desc": "Tall arched mirror in an oak frame."},
         {"id": "wall_mirror_02", "name": "Round brass mirror", "build": wall_mirror_02, "desc": "Round brass ring mirror on a leather strap."},
         {"id": "wall_mirror_03", "name": "Rattan sunburst", "build": wall_mirror_03, "desc": "Small round mirror inside long and short rattan rays."},
         {"id": "wall_mirror_04", "name": "Scalloped blush mirror", "build": wall_mirror_04,
          "desc": "Oval mirror inside a soft blush scalloped frame."},
     ]},
    {"family": "coat_stand", "group": "decor", "category": "furniture", "room": "entrance hall", "replaces": "coat_stand",
     "priority": 3, "target": (None, None, 1.8), "tolerance": 0.06, "tri_budget": 3000, "collision": "cylinder r 0.2",
     "variants": [
         {"id": "coat_stand_01", "name": "Turned coat stand", "build": coat_stand_01, "desc": "Turned wooden pole with six brass-tipped hooks and an ochre coat."},
         {"id": "coat_stand_02", "name": "A-frame coat rack", "build": coat_stand_02, "desc": "Oak A-frame with a hook rail, shoe shelf and a basket."},
         {"id": "coat_stand_03", "name": "Bentwood coat tree", "build": coat_stand_03,
          "desc": "Dark bentwood tree with curled feet, S-hooks, an umbrella ring and a navy umbrella."},
     ]},
    {"family": "vanity", "group": "decor", "category": "furniture", "room": "ensuite, WC", "replaces": "vanity, sink_wc",
     "priority": 2, "target": (1.2, 0.5, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "box",
     "anchors": {"counter_height": 0.85},
     "variants": [
         {"id": "vanity_01", "name": "Oak drawer vanity", "build": vanity_01, "desc": "Four drawers, white top, round vessel basin and chrome tap."},
         {"id": "vanity_02", "name": "Sage door vanity", "build": vanity_02, "desc": "Painted sage doors, stone top with a rectangular basin."},
         {"id": "vanity_03", "name": "Walnut washstand", "build": vanity_03, "desc": "Open walnut stand with baskets, towel bar and a vessel basin."},
         {"id": "vanity_04", "name": "Fluted oak vanity", "build": vanity_04,
          "desc": "Fluted oak base with brass bar pulls, travertine top, white vessel basin, a soap jar and a folded towel."},
     ]},
    {"family": "toy", "group": "decor", "category": "decor", "room": "girl's and boy's rooms", "replaces": "_teddy(), ball_boy",
     "priority": 3, "target": (None, None, None), "tolerance": 0.2, "tri_budget": 5000, "collision": "none",
     "variants": [
         {"id": "toy_01", "name": "Teddy bear", "build": toy_01, "desc": "Sitting plush bear with a pink ribbon."},
         {"id": "toy_02", "name": "Rocking horse", "build": toy_02, "desc": "Small cream rocking horse on curved runners."},
         {"id": "toy_03", "name": "Toy blocks", "build": toy_03, "desc": "Pyramid of wooden blocks and a striped ball."},
         {"id": "toy_04", "name": "Wooden toy train", "build": toy_04,
          "desc": "Rose engine with a chimney pulling two wagons of coloured blocks."},
         {"id": "toy_05", "name": "Dollhouse", "build": toy_05,
          "desc": "Open-front white dollhouse with two floors, a pink roof and tiny furniture."},
         {"id": "toy_06", "name": "Plush bunny", "build": toy_06,
          "desc": "Sitting pink bunny with long ears, a cotton tail and a sage bow."},
     ]},
]
