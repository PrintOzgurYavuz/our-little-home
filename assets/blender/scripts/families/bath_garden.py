"""Backlog batches 12-14: bathrooms (towel stands, laundry baskets, toilets,
bathtubs) and the garden (park benches, swings, bird baths, fire tables,
outdoor rugs)."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import leg_set, pot, leaf_crown, turned_leg


def _scaled(bm, sx=1.0, sy=1.0, sz=1.0, at=(0, 0, 0)):
    bmesh.ops.scale(bm, vec=Vector((sx, sy, sz)), verts=bm.verts)
    bmesh.ops.translate(bm, vec=Vector(at), verts=bm.verts)
    return bm


def _towel(a, mat, x, y, z, w, drop_front, drop_back, t=0.02, stripe=None):
    """Towel folded over a bar at (x, y, z): two hanging flaps and a rounded fold."""
    a.add(cylinder(0.022, w, (x, y, z + 0.008), segments=10, axis="X"), mat)
    a.box(mat, (w, t, drop_front), (x, y - 0.02, z - drop_front / 2), bevel=0.008)
    a.box(mat, (w, t, drop_back), (x, y + 0.02, z - drop_back / 2), bevel=0.008)
    if stripe:
        a.box(stripe, (w + 0.002, t + 0.004, 0.03), (x, y - 0.02, z - drop_front + 0.07))


# --- Towel stands (0.55 x 0.30 x 1.00) -----------------------------------------------


def towel_stand_01(a):
    # Oak ladder leaning on the wall, towels on two rungs.
    w = 0.5
    foot_y, top_y = -0.13, 0.13
    for sx in (-1, 1):
        a.box("oak", (0.04, 0.035, 1.02), (sx * w / 2, 0, 0.5), rot=(-math.atan2(top_y - foot_y, 1.0), 0, 0), bevel=0.006)
    for k, z in enumerate((0.2, 0.45, 0.7, 0.92)):
        y = foot_y + (top_y - foot_y) * z / 1.0
        a.add(cylinder(0.014, w, (0, y, z), segments=10, axis="X"), "oak")
    _towel(a, "cream", 0, foot_y + 0.26 * 0.7, 0.7, 0.42, 0.42, 0.3, stripe="sage")
    _towel(a, "pink_light", 0, foot_y + 0.26 * 0.45, 0.45, 0.36, 0.24, 0.18)


def towel_stand_02(a):
    # Brass valet stand: round base, two posts, two bars at different heights.
    a.box("brass", (0.4, 0.05, 0.02), (0, 0, 0.01), bevel=0.006)
    for sx in (-1, 1):
        a.add(cylinder(0.04, 0.02, (sx * 0.22, 0, 0.01), segments=16, bevel=0.005), "brass")
        a.add(cylinder(0.011, 0.95, (sx * 0.22, 0, 0.485), segments=10), "brass")
        a.add(sphere(0.018, (sx * 0.22, 0, 0.97), segments=10, rings=6), "brass")
    a.add(cylinder(0.01, 0.48, (0, -0.06, 0.92), segments=10, axis="X"), "brass")
    a.add(cylinder(0.01, 0.48, (0, 0.06, 0.7), segments=10, axis="X"), "brass")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.22, 0, 0.92), (sx * 0.22, -0.06, 0.92)], 0.01, 6), "brass")
        a.add(tube([(sx * 0.22, 0, 0.7), (sx * 0.22, 0.06, 0.7)], 0.01, 6), "brass")
    _towel(a, "white_paint", 0, -0.06, 0.92, 0.4, 0.45, 0.3, stripe="navy")
    _towel(a, "ochre", 0, 0.06, 0.7, 0.3, 0.2, 0.25)


# --- Laundry baskets (0.45 x 0.45 x 0.55) ---------------------------------------------


def laundry_basket_01(a):
    # Woven wicker basket with a lid and a knob.
    prof = [(0.17, 0.0), (0.2, 0.08), (0.215, 0.3), (0.21, 0.5)]
    a.add(lathe(prof, segments=28), "wicker")
    for z, r in ((0.1, 0.203), (0.22, 0.212), (0.34, 0.214), (0.46, 0.211)):
        a.add(torus(r, 0.006, at=(0, 0, z), segments=28, minor_segments=4), "rattan")
    a.add(lathe([(0.225, 0.0), (0.225, 0.02), (0.18, 0.04), (0.0, 0.045)], at=(0, 0, 0.5), segments=28), "rattan")
    a.add(sphere(0.025, (0, 0, 0.555), scale=(1, 1, 0.7), segments=10, rings=6), "wood_mid")


def laundry_basket_02(a):
    # Linen hamper on an oak X frame.
    for sy in (-1, 1):
        y = sy * 0.2
        a.add(tube([(-0.2, y, 0.0), (0.2, y, 0.55)], 0.016, 8), "oak")
        a.add(tube([(0.2, y, 0.0), (-0.2, y, 0.55)], 0.016, 8), "oak")
    for sx in (-1, 1):
        a.add(cylinder(0.014, 0.42, (sx * 0.2, 0, 0.55), segments=8, axis="Y"), "oak")
    bag = lathe([(0.09, 0.0), (0.18, 0.06), (0.2, 0.3), (0.2, 0.42)], segments=20, cap_top=False)
    _scaled(bag, 1.0, 0.98, 1.0, (0, 0, 0.12))
    a.add(bag, "linen")
    for sx in (-1, 1):
        a.box("linen", (0.03, 0.4, 0.06), (sx * 0.19, 0, 0.52), bevel=0.01)
    a.add(cushion((0.3, 0.26, 0.04), at=(0.02, -0.01, 0.53), round_=0.02, crown=0.4, rot=(0.1, 0.05, 0.3)), "pink_light")


def laundry_basket_03(a):
    # Seagrass belly basket with rope handles and a folded towel.
    prof = [(0.14, 0.0), (0.2, 0.1), (0.225, 0.25), (0.21, 0.42), (0.19, 0.5)]
    a.add(lathe(prof, segments=28, cap_top=False), "wicker")
    a.add(cylinder(0.185, 0.01, (0, 0, 0.3), segments=24), "linen_shadow")
    for k in range(6):
        a.add(torus(0.2 + 0.02 * math.sin(math.pi * (k + 1) / 7), 0.007, at=(0, 0, 0.07 + k * 0.07), segments=28, minor_segments=4), "rattan")
    for sx in (-1, 1):
        loop = [(sx * 0.19, -0.05, 0.46), (sx * 0.23, -0.04, 0.52), (sx * 0.24, 0.0, 0.54), (sx * 0.23, 0.04, 0.52), (sx * 0.19, 0.05, 0.46)]
        a.add(tube(loop, 0.012, 6), "linen")
    a.add(cushion((0.26, 0.2, 0.08), at=(0, 0, 0.47), round_=0.035, crown=0.3, rot=(0.15, 0, 0.4)), "sage")


# --- Toilets (0.40 x 0.65 x 0.80), cistern against the wall at +Y ----------------------


def _bowl(a, y0, z0, h, mat="ceramic_white"):
    """Oval bowl body whose top rim is at z0 + h, centred at y0."""
    body = lathe([(0.12, 0.0), (0.15, h * 0.4), (0.19, h * 0.85), (0.19, h)], segments=28)
    _scaled(body, 1.0, 1.32, 1.0, (0, y0, z0))
    a.add(body, mat)
    seat = torus(0.165, 0.025, segments=28, minor_segments=6)
    _scaled(seat, 1.0, 1.32, 0.5, (0, y0, z0 + h + 0.01))
    a.add(seat, mat)
    lid = cylinder(0.19, 0.022, segments=28, bevel=0.008)
    _scaled(lid, 1.0, 1.32, 1.0, (0, y0, z0 + h + 0.035))
    a.add(lid, mat)


def toilet_01(a):
    # Close-coupled: pedestal, bowl and a rounded cistern with a chrome button.
    ped = lathe([(0.11, 0.0), (0.09, 0.1), (0.1, 0.22)], segments=24)
    _scaled(ped, 1.0, 1.5, 1.0, (0, -0.02, 0.0))
    a.add(ped, "ceramic_white")
    _bowl(a, -0.06, 0.2, 0.2)
    a.add(prism(rounded_rect(0.38, 0.17, 0.04, 4), 0.38, at=(0, 0.235, 0.6), axis="Z"), "ceramic_white")
    a.add(prism(rounded_rect(0.4, 0.19, 0.05, 4), 0.03, at=(0, 0.235, 0.805), axis="Z"), "ceramic_white")
    a.add(cylinder(0.025, 0.01, (0, 0.235, 0.825), segments=16), "chrome")


def toilet_02(a):
    # Wall-hung bowl on a boxed-in frame with a brass flush plate and a ledge.
    a.box("white_paint", (0.5, 0.18, 1.0), (0, 0.24, 0.5), bevel=0.01)
    a.box("travertine", (0.54, 0.22, 0.03), (0, 0.24, 1.015), bevel=0.006)
    a.box("brass", (0.22, 0.008, 0.15), (0, 0.148, 0.82), bevel=0.003)
    for x in (-0.05, 0.05):
        a.box("brass", (0.09, 0.006, 0.12), (x, 0.143, 0.82), bevel=0.003)
    _bowl(a, -0.08, 0.24, 0.18)
    body = lathe([(0.12, 0.0), (0.13, 0.2)], segments=20)
    _scaled(body, 1.0, 1.0, 1.0, (0, 0.06, 0.24))
    a.add(body, "ceramic_white")
    a.add(cylinder(0.06, 0.05, (0, -0.02, 1.06), segments=16), "ceramic_glaze")
    leaf_crown(a, 11, (0, -0.02, 1.08), 7, 0.12, 0.03, pitch=(0.5, 1.1))


# --- Bathtubs (1.70 x 0.80 x 0.55) --------------------------------------------------


def _tub_shell(r, h, wall, outer_mat, inner_mat, a, sx, rim=True, foot_h=0.0):
    outer = lathe([(r * 0.82, 0.0), (r * 0.95, h * 0.35), (r, h)], segments=40, cap_top=False)
    _scaled(outer, sx, 1.0, 1.0, (0, 0, foot_h))
    a.add(outer, outer_mat)
    inner = lathe([(0.0, 0.05), (r * 0.75, 0.06), (r * 0.9, h * 0.4), (r - wall, h)], segments=40, cap_bottom=False, cap_top=False)
    _scaled(inner, sx * (r - wall * 0.5) / r, (r - wall) / r + 0.03, 1.0, (0, 0, foot_h))
    a.add(inner, inner_mat)
    if rim:
        ring = torus(r - wall / 2, wall / 2 + 0.005, segments=40, minor_segments=8)
        _scaled(ring, sx, 1.0, 1.0, (0, 0, foot_h + h))
        a.add(ring, outer_mat if rim == "outer" else inner_mat)


def bathtub_01(a):
    # Freestanding oval tub in white with a floor-standing brass mixer.
    r, h = 0.4, 0.55
    _tub_shell(r, h - 0.025, 0.05, "ceramic_white", "ceramic_white", a, 1.7 / 0.8 * 0.95, rim=True)
    a.add(cylinder(0.012, 0.9, (0.84, 0.0, 0.45), segments=10), "brass")
    a.add(tube([(0.84, 0.0, 0.9), (0.84, 0.0, 0.95), (0.74, 0.0, 0.95), (0.7, 0.0, 0.9)], 0.011, 8), "brass")
    a.add(cylinder(0.05, 0.01, (0.84, 0.0, 0.005), segments=16), "brass")


def bathtub_02(a):
    # Clawfoot roll-top: sage outside, white inside, rolled rim, four brass feet.
    r, h, foot = 0.4, 0.42, 0.1
    _tub_shell(r, h, 0.055, "sage", "ceramic_white", a, 1.7 / 0.8 * 0.95, rim="inner", foot_h=foot)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 0.55, sy * 0.24
            a.add(sphere(0.045, (x, y, foot + 0.02), scale=(1, 1, 1.1), segments=12, rings=8), "brass")
            a.add(cylinder(0.03, foot, (x + sx * 0.01, y + sy * 0.01, foot / 2), r2=0.022, segments=10), "brass")
            a.add(sphere(0.032, (x + sx * 0.02, y + sy * 0.02, 0.02), scale=(1.2, 1.2, 0.7), segments=10, rings=6), "brass")
    a.add(tube([(-0.78, 0.0, foot + h - 0.02), (-0.82, 0.0, foot + h + 0.08), (-0.72, 0.0, foot + h + 0.12)], 0.012, 8), "brass")


# --- Park benches (1.60 x 0.60 x 0.85) ------------------------------------------------


def park_bench_01(a):
    # Cast-iron scroll ends with teak slats on the seat and back.
    w = 1.6
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.06)
        a.add(tube([(x, -0.26, 0.0), (x, -0.24, 0.2), (x, -0.22, 0.42)], 0.02, 8), "metal_black")
        a.add(tube([(x, 0.22, 0.0), (x, 0.18, 0.42), (x, 0.24, 0.62), (x, 0.28, 0.84)], 0.02, 8), "metal_black")
        a.add(tube([(x, -0.26, 0.42), (x, 0.2, 0.42)], 0.02, 8), "metal_black")
        scroll = [(x, -0.3, 0.6), (x, -0.27, 0.66), (x, -0.2, 0.66), (x, -0.12, 0.62), (x, 0.0, 0.62), (x, 0.17, 0.62)]
        a.add(tube(scroll, 0.018, 8), "metal_black")
        a.add(tube([(x, -0.25, 0.42), (x, -0.29, 0.52), (x, -0.3, 0.6)], 0.018, 8), "metal_black")
        a.add(torus(0.035, 0.009, at=(x, -0.25, 0.63), segments=12, minor_segments=4, rot=(0, math.pi / 2, 0)), "metal_black")
        a.add(tube([(x, -0.24, 0.05), (x, 0.21, 0.05)], 0.014, 6), "metal_black")
    for k in range(5):
        y = -0.24 + k * 0.105
        a.box("teak", (w, 0.085, 0.03), (0, y, 0.445), bevel=0.006)
    for k in range(4):
        t = (k + 0.5) / 4
        y, z = 0.2 + 0.08 * t, 0.5 + 0.32 * t
        a.box("teak", (w, 0.025, 0.07), (0, y, z), rot=(-0.24, 0, 0), bevel=0.006)


def park_bench_02(a):
    # Teak garden bench with curved arms and a lattice back.
    w, d = 1.55, 0.6
    leg_set(a, "teak", w, d, 0.42, style="square", inset=0.03, thick=0.06)
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.03)
        a.box("teak", (0.06, 0.06, 0.48), (x, d / 2 - 0.03, 0.66), bevel=0.008)
        a.box("teak", (0.06, 0.06, 0.24), (x, -d / 2 + 0.03, 0.54), bevel=0.008)
        arm = [(x, -d / 2 - 0.03, 0.66), (x, -d / 2 + 0.1, 0.68), (x, 0.1, 0.66), (x, d / 2 - 0.03, 0.65)]
        a.add(tube(arm, 0.03, 8), "teak")
        a.box("teak", (0.04, d - 0.06, 0.06), (x, 0, 0.12), bevel=0.006)
    for k in range(6):
        y = -d / 2 + 0.06 + k * 0.088
        a.box("teak", (w - 0.12, 0.07, 0.03), (0, y, 0.435), bevel=0.006)
    a.box("teak", (w - 0.06, 0.05, 0.08), (0, d / 2 - 0.03, 0.88), bevel=0.012)
    a.box("teak", (w - 0.06, 0.05, 0.06), (0, d / 2 - 0.03, 0.5), bevel=0.008)
    n = 13
    for k in range(n):
        x = -(w - 0.12) / 2 + (w - 0.12) * (k + 0.5) / n
        a.box("teak", (0.035, 0.025, 0.36), (x, d / 2 - 0.03, 0.69), bevel=0.004)
    a.add(cushion((w - 0.16, d - 0.1, 0.07), at=(0, -0.01, 0.485), round_=0.03, crown=0.12), "outdoor_stripe")


def park_bench_03(a):
    # Backless bench: two stone blocks and a thick oak plank.
    w = 1.6
    for sx in (-1, 1):
        a.box("stone", (0.3, 0.42, 0.37), (sx * 0.55, 0, 0.185), bevel=0.03)
    a.box("teak", (w, 0.45, 0.08), (0, 0, 0.41), bevel=0.015)
    for k in range(3):
        a.box("wood_dark", (w + 0.002, 0.006, 0.08), (0, -0.075 + k * 0.075, 0.41))
    a.add(cushion((0.5, 0.38, 0.08), at=(-0.35, 0, 0.49), round_=0.035, crown=0.2), "ochre")


# --- Garden swings (2.00 x 1.20 x 2.00) -------------------------------------------------


def garden_swing_01(a):
    # A-frame swing bench in white-painted wood with linen cushions on chains.
    w, d, h = 2.0, 1.2, 2.0
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.05)
        a.add(tube([(x, -d / 2 + 0.05, 0.0), (x, 0.0, h - 0.05)], 0.04, 4), "white_paint")
        a.add(tube([(x, d / 2 - 0.05, 0.0), (x, 0.0, h - 0.05)], 0.04, 4), "white_paint")
        a.box("white_paint", (0.06, d - 0.2, 0.06), (x, 0, 0.5), bevel=0.008)
    a.box("white_paint", (w + 0.04, 0.1, 0.1), (0, 0, h - 0.05), bevel=0.012)
    sw = 1.5
    seat_z = 0.48
    a.box("white_paint", (sw, 0.5, 0.05), (0, -0.05, seat_z), bevel=0.01)
    a.box("white_paint", (sw, 0.05, 0.42), (0, 0.2, seat_z + 0.24), rot=(-0.15, 0, 0), bevel=0.01)
    for sx in (-1, 1):
        a.box("white_paint", (0.05, 0.5, 0.04), (sx * sw / 2, -0.05, seat_z + 0.24), bevel=0.008)
        a.box("white_paint", (0.04, 0.04, 0.24), (sx * sw / 2, -0.28, seat_z + 0.12), bevel=0.006)
        for y in (-0.28, 0.2):
            a.add(tube([(sx * sw / 2, y, seat_z + (0.24 if y < 0 else 0.45)), (sx * sw / 2, 0.0, h - 0.1)], 0.006, 4), "metal")
    a.add(cushion((sw - 0.08, 0.46, 0.08), at=(0, -0.06, seat_z + 0.065), round_=0.035, crown=0.15), "outdoor_fabric")
    for x, mat in ((-0.45, "outdoor_stripe"), (0.45, "ochre")):
        a.add(cushion((0.4, 0.12, 0.36), at=(x, 0.1, seat_z + 0.28), round_=0.05, crown=0.35, rot=(-0.3, 0, 0)), mat)


def garden_swing_02(a):
    # Hanging rattan egg chair on a curved black stand.
    a.add(cylinder(0.42, 0.04, (0, 0, 0.02), segments=32, bevel=0.01), "metal_black")
    stand = [(0.0, 0.32, 0.04), (0.0, 0.36, 0.8), (0.0, 0.3, 1.5), (0.0, 0.1, 1.9), (0.0, -0.12, 1.95), (0.0, -0.2, 1.88)]
    a.add(tube(stand, 0.035, 10), "metal_black")
    a.add(tube([(0.0, -0.2, 1.88), (0.0, -0.2, 1.72)], 0.008, 6), "metal")
    egg = lathe([(0.0, 0.0), (0.22, 0.05), (0.38, 0.25), (0.42, 0.55), (0.36, 0.85), (0.2, 1.05), (0.0, 1.12)], segments=24)
    bmesh.ops.scale(egg, vec=Vector((1.0, 0.9, 1.0)), verts=egg.verts)
    # Open the front: delete faces facing -Y between the knees and the shoulders.
    cut = [f for f in egg.faces if f.calc_center_median().y < -0.12 and 0.3 < f.calc_center_median().z < 0.95]
    bmesh.ops.delete(egg, geom=cut, context="FACES")
    bmesh.ops.translate(egg, vec=Vector((0, -0.2, 0.55)), verts=egg.verts)
    a.add(egg, "rattan")
    for z in (0.75, 1.0, 1.25):
        r = 0.4 if z < 1.2 else 0.36
        ring = torus(r * 1.01, 0.008, segments=24, minor_segments=4)
        bmesh.ops.scale(ring, vec=Vector((1.0, 0.9, 1.0)), verts=ring.verts)
        cut = [v for v in ring.verts if v.co.y < -0.12]
        bmesh.ops.delete(ring, geom=cut, context="VERTS")
        bmesh.ops.translate(ring, vec=Vector((0, -0.2, z)), verts=ring.verts)
        a.add(ring, "wicker")
    a.add(cushion((0.62, 0.5, 0.12), at=(0, -0.24, 0.72), round_=0.06, crown=0.3), "outdoor_fabric")
    a.add(cushion((0.46, 0.14, 0.42), at=(0, -0.02, 1.0), round_=0.06, crown=0.3, rot=(-0.25, 0, 0)), "outdoor_stripe")


# --- Bird baths (0.50 x 0.50 x 0.75) ----------------------------------------------------


def bird_bath_01(a):
    # Carved stone bird bath: stepped plinth, baluster, shallow basin with water and a bird.
    prof = [(0.17, 0.0), (0.17, 0.05), (0.13, 0.07), (0.07, 0.12), (0.06, 0.3), (0.09, 0.4), (0.06, 0.5), (0.06, 0.6), (0.1, 0.63),
            (0.24, 0.68), (0.25, 0.72), (0.21, 0.72), (0.18, 0.69), (0.0, 0.68)]
    a.add(lathe(prof, segments=32, cap_top=False), "stone")
    a.add(cylinder(0.205, 0.006, (0, 0, 0.7), segments=32), "glass")
    a.add(sphere(0.035, (0.17, 0.05, 0.75), scale=(1.4, 0.9, 0.9), segments=10, rings=6), "rust")
    a.add(sphere(0.022, (0.21, 0.05, 0.78), segments=10, rings=6), "rust")
    a.add(cylinder(0.006, 0.02, (0.235, 0.05, 0.78), r2=0.001, segments=6, axis="X"), "ochre")
    a.add(prism([(0.0, -0.01), (0.06, 0.0), (0.0, 0.01)], 0.008, at=(0.12, 0.05, 0.77), axis="Y"), "rust")


def bird_bath_02(a):
    # Glazed ceramic bowl on a black metal tripod, a few pebbles.
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.2, s * 0.2, 0.0), (c * 0.14, s * 0.14, 0.4), (c * 0.15, s * 0.15, 0.62)], 0.011, 8), "metal_black")
    a.add(torus(0.16, 0.01, at=(0, 0, 0.62), segments=24, minor_segments=4), "metal_black")
    a.add(torus(0.12, 0.008, at=(0, 0, 0.25), segments=24, minor_segments=4), "metal_black")
    a.add(lathe([(0.0, 0.58), (0.1, 0.585), (0.2, 0.63), (0.25, 0.7), (0.23, 0.7), (0.19, 0.66), (0.0, 0.64)], segments=32, cap_top=False), "ceramic_glaze")
    a.add(cylinder(0.215, 0.006, (0, 0, 0.685), segments=32), "glass")
    for k, (x, y) in enumerate(((0.05, 0.03), (-0.06, 0.05), (0.0, -0.08), (0.09, -0.05))):
        a.add(sphere(0.022, (x, y, 0.66), scale=(1.2, 1, 0.6), segments=8, rings=5), ("stone", "concrete", "cream", "stone")[k])


# --- Fire tables (1.00 x 1.00 x 0.45) ---------------------------------------------------


def fire_table_01(a):
    # Square concrete fire table, glass wind guard and glowing coals.
    a.box("concrete", (1.0, 1.0, 0.38), (0, 0, 0.19), bevel=0.02)
    a.box("concrete", (1.04, 1.04, 0.05), (0, 0, 0.405), bevel=0.012)
    a.box("metal_black", (0.48, 0.48, 0.012), (0, 0, 0.434), bevel=0.003)
    a.box("charcoal", (0.42, 0.42, 0.02), (0, 0, 0.44))
    r = __import__("olh_kit").rng(5)
    for k in range(26):
        a.add(sphere(0.032, (r.uniform(-0.17, 0.17), r.uniform(-0.17, 0.17), 0.452), scale=(1.2, 1, 0.6), segments=8, rings=4),
              "charcoal" if k % 4 else "stone")
    for x, y, hgt in ((0.0, 0.0, 0.2), (0.09, 0.05, 0.14), (-0.08, -0.04, 0.15), (0.03, -0.1, 0.11), (-0.1, 0.08, 0.1)):
        a.add(lathe([(0.05, 0.0), (0.055, hgt * 0.3), (0.03, hgt * 0.7), (0.0, hgt)], at=(x, y, 0.45), segments=8), "fire_glow")


def fire_table_02(a):
    # Round metal fire bowl on three legs with logs and flames.
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.42, s * 0.42, 0.0), (c * 0.34, s * 0.34, 0.25)], 0.018, 8), "metal_black")
    a.add(lathe([(0.0, 0.2), (0.25, 0.22), (0.42, 0.33), (0.48, 0.42), (0.45, 0.42), (0.39, 0.35), (0.22, 0.27), (0.0, 0.26)],
                segments=36, cap_top=False), "rust")
    a.add(torus(0.47, 0.012, at=(0, 0, 0.42), segments=36, minor_segments=4), "metal_black")
    for ang in (0.2, 1.3, 2.4):
        c, s = math.cos(ang), math.sin(ang)
        a.add(cylinder(0.04, 0.42, (0, 0, 0.32), segments=8, axis="X", rot=(0, 0.25, ang)), "wood_dark")
    for k, (x, y, hgt) in enumerate(((0.0, 0.0, 0.3), (0.08, 0.04, 0.2), (-0.07, -0.03, 0.22), (0.02, -0.08, 0.16))):
        a.add(lathe([(0.06, 0.0), (0.065, hgt * 0.3), (0.035, hgt * 0.7), (0.0, hgt)], at=(x, y, 0.33), segments=8), "fire_glow")


# --- Outdoor rugs (2.00 x 3.00) ----------------------------------------------------------


def outdoor_rug_01(a):
    # Striped jute-look rug with fringed ends.
    w, l = 2.0, 3.0
    a.box("rug_wool", (w, l, 0.012), (0, 0, 0.006), bevel=0.004)
    for k, mat in enumerate(("terracotta", "cream", "outdoor_stripe", "cream", "terracotta")):
        a.box(mat, (w - 0.1, 0.08, 0.004), (0, -1.0 + k * 0.5, 0.013))
    for sy in (-1, 1):
        for k in range(30):
            x = -w / 2 + 0.05 + k * (w - 0.1) / 29
            a.box("linen", (0.012, 0.07, 0.004), (x, sy * (l / 2 + 0.035), 0.004))


def outdoor_rug_02(a):
    # Round braided rug in sage and cream rings.
    for k, (r, mat) in enumerate(((1.0, "sage"), (0.86, "cream"), (0.7, "outdoor_stripe"), (0.5, "cream"), (0.3, "sage"))):
        a.add(cylinder(r, 0.012 + k * 0.0006, (0, 0, (0.012 + k * 0.0006) / 2), segments=48, bevel=0.003), mat)
    a.add(torus(1.0, 0.008, at=(0, 0, 0.008), segments=48, minor_segments=4), "linen_shadow")


def outdoor_rug_03(a):
    # Geometric diamonds on cream with a terracotta border.
    w, l = 2.0, 3.0
    a.box("outdoor_fabric", (w, l, 0.012), (0, 0, 0.006), bevel=0.004)
    a.box("terracotta", (w - 0.1, l - 0.1, 0.004), (0, 0, 0.0125))
    a.box("outdoor_fabric", (w - 0.24, l - 0.24, 0.004), (0, 0, 0.0145))
    for i in range(3):
        for j in range(5):
            x, y = -0.6 + i * 0.6, -1.08 + j * 0.54
            mat = "ochre" if (i + j) % 2 else "sage"
            a.add(prism([(0.0, -0.2), (0.17, 0.0), (0.0, 0.2), (-0.17, 0.0)], 0.004, at=(x, y, 0.0165), axis="Z"), mat)


FAMILIES = [
    {"family": "towel_stand", "group": "bath", "category": "decor", "room": "ensuite, WC",
     "replaces": "towel_stand", "priority": 2,
     "target": (0.55, None, 1.0), "tolerance": 0.2, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "towel_stand_01", "name": "Oak ladder towel rail", "build": towel_stand_01,
          "desc": "Oak ladder leaning on the wall with a striped cream towel and a pink hand towel."},
         {"id": "towel_stand_02", "name": "Brass valet stand", "build": towel_stand_02,
          "desc": "Freestanding brass stand on a flat foot with two staggered bars, a white and an ochre towel."},
     ]},
    {"family": "laundry_basket", "group": "bath", "category": "decor", "room": "ensuite, bedrooms",
     "replaces": "laundry_basket", "priority": 3,
     "target": (0.45, 0.45, 0.55), "tolerance": 0.15, "tri_budget": 3500, "collision": "cylinder",
     "variants": [
         {"id": "laundry_basket_01", "name": "Lidded wicker basket", "build": laundry_basket_01,
          "desc": "Tapered woven basket with rattan bands, a lid and a wooden knob."},
         {"id": "laundry_basket_02", "name": "Linen X-frame hamper", "build": laundry_basket_02,
          "desc": "Linen bag hung in a crossed oak frame with a pink towel on top."},
         {"id": "laundry_basket_03", "name": "Seagrass belly basket", "build": laundry_basket_03,
          "desc": "Round-bellied seagrass basket with rope handles and a folded sage towel."},
     ]},
    {"family": "toilet", "group": "bath", "category": "furniture", "room": "WC, ensuite",
     "replaces": "toilet_wc, toilet", "priority": 3,
     "target": (None, 0.65, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "box",
     "notes": "Cistern or frame against the wall (+Y in Blender, -Z in Godot).",
     "variants": [
         {"id": "toilet_01", "name": "Close-coupled toilet", "build": toilet_01,
          "desc": "White ceramic pedestal bowl with seat, closed lid and a rounded cistern with a chrome button."},
         {"id": "toilet_02", "name": "Wall-hung toilet", "build": toilet_02,
          "desc": "Wall-hung bowl on a boxed-in frame with a brass flush plate, travertine ledge and a small plant."},
     ]},
    {"family": "bathtub", "group": "bath", "category": "furniture", "room": "ensuite",
     "replaces": "bathtub", "priority": 2,
     "target": (1.7, 0.8, None), "tolerance": 0.1, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "bathtub_01", "name": "Freestanding oval tub", "build": bathtub_01,
          "desc": "White oval tub with a rolled rim and a floor-standing brass mixer."},
         {"id": "bathtub_02", "name": "Clawfoot roll-top tub", "build": bathtub_02,
          "desc": "Sage-painted outside, white inside, rolled rim, brass ball-and-claw feet and a brass spout."},
     ]},
    {"family": "park_bench", "group": "garden", "category": "outdoor", "room": "garden, park, pergola",
     "replaces": "park benches, picnic benches", "priority": 2,
     "target": (1.6, None, None), "tolerance": 0.12, "tri_budget": 5000, "collision": "box",
     "anchors": {"seat_height": 0.45},
     "variants": [
         {"id": "park_bench_01", "name": "Cast-iron park bench", "build": park_bench_01,
          "desc": "Black scrolled cast-iron ends with teak slats on the seat and the reclined back."},
         {"id": "park_bench_02", "name": "Teak garden bench", "build": park_bench_02,
          "desc": "Teak bench with curved arms, a slatted back and a striped seat cushion."},
         {"id": "park_bench_03", "name": "Stone and plank bench", "build": park_bench_03,
          "desc": "Backless bench: a thick teak plank on two stone blocks with an ochre cushion."},
     ]},
    {"family": "garden_swing", "group": "garden", "category": "outdoor", "room": "garden lawn, pergola",
     "replaces": "(new garden seat)", "priority": 2,
     "target": (None, None, 2.0), "tolerance": 0.1, "tri_budget": 7000, "collision": "box",
     "variants": [
         {"id": "garden_swing_01", "name": "A-frame swing bench", "build": garden_swing_01,
          "desc": "White A-frame with a hanging bench on chains, linen seat cushion and two pillows."},
         {"id": "garden_swing_02", "name": "Rattan egg chair", "build": garden_swing_02,
          "desc": "Open-fronted rattan egg chair hanging from a curved black stand, cream and striped cushions."},
     ]},
    {"family": "bird_bath", "group": "garden", "category": "outdoor", "room": "garden",
     "replaces": "(new garden decor)", "priority": 3,
     "target": (0.5, 0.5, None), "tolerance": 0.15, "tri_budget": 2500, "collision": "cylinder",
     "variants": [
         {"id": "bird_bath_01", "name": "Stone bird bath", "build": bird_bath_01,
          "desc": "Turned stone plinth, baluster and basin with water and a little robin on the rim."},
         {"id": "bird_bath_02", "name": "Ceramic tripod bird bath", "build": bird_bath_02,
          "desc": "Glazed teal bowl with water and pebbles on a black metal tripod."},
     ]},
    {"family": "fire_table", "group": "garden", "category": "outdoor", "room": "pergola, terrace",
     "replaces": "pergola fire table", "priority": 2,
     "target": (1.0, 1.0, None), "tolerance": 0.08, "tri_budget": 4000, "collision": "box",
     "variants": [
         {"id": "fire_table_01", "name": "Concrete fire table", "build": fire_table_01,
          "desc": "Square concrete table with a black burner tray, lava stones and low flames."},
         {"id": "fire_table_02", "name": "Rust fire bowl", "build": fire_table_02,
          "desc": "Wide rust-coloured bowl on three black legs with crossed logs and flames."},
     ]},
    {"family": "outdoor_rug", "group": "garden", "category": "outdoor", "room": "pergola, terrace, balcony",
     "replaces": "pergola outdoor rug", "priority": 3,
     "target": (2.0, None, None), "tolerance": 0.06, "tri_budget": 3500, "collision": "none",
     "variants": [
         {"id": "outdoor_rug_01", "name": "Striped jute rug", "build": outdoor_rug_01,
          "desc": "Natural rug with terracotta, cream and sage stripes and fringed ends."},
         {"id": "outdoor_rug_02", "name": "Round braided rug", "build": outdoor_rug_02,
          "desc": "Two-metre round rug in sage and cream rings."},
         {"id": "outdoor_rug_03", "name": "Diamond pattern rug", "build": outdoor_rug_03,
          "desc": "Cream rug with a terracotta border and alternating ochre and sage diamonds."},
     ]},
]
