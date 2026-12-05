"""Bedrooms and study: beds, nightstands, wardrobes, dressers, bookshelves,
desks and desk chairs. Beds: head at +Y (back), feet toward -Y (front)."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import bed_frame, bed_linen, cabinet, leg_set, table_top, turned_leg, arc_wall

MT = 0.55  # mattress top height of every bed in the library


# --- Double beds (2.00 wide x 2.20 long) -----------------------------------------------------


def bed_double_01(a):
    # Channel-tufted linen headboard, upholstered frame.
    w, l = 1.9, 2.15
    bed_frame(a, w, l, MT, frame_mat="linen", rail_h=0.22, leg_h=0.1, legs="tapered", leg_mat="wood_mid")
    n = 8
    for k in range(n):
        x = -w / 2 - 0.02 + (w + 0.04) * (k + 0.5) / n
        a.add(cushion(((w + 0.04) / n * 1.02, 0.1, 0.72), at=(x, l / 2 + 0.03, 0.62), round_=0.05, crown=0.05), "linen")
    bed_linen(a, w, l, MT, duvet="cream", pillows=("white_paint", "white_paint"), extra_pillows=("sage", "pink_fabric"),
              throw="ochre")


def bed_double_02(a):
    # Solid oak: slatted headboard and low footboard.
    w, l = 1.9, 2.15
    bed_frame(a, w, l, MT, frame_mat="oak", rail_h=0.2, leg_h=0.0, legs="none")
    for sx in (-1, 1):
        a.box("oak", (0.07, 0.07, 1.05), (sx * (w / 2 + 0.03), l / 2 + 0.035, 0.525), bevel=0.01)
        a.box("oak", (0.07, 0.07, 0.6), (sx * (w / 2 + 0.03), -l / 2 - 0.035, 0.3), bevel=0.01)
    a.box("oak", (w + 0.13, 0.06, 0.08), (0, l / 2 + 0.035, 1.0), bevel=0.012)
    for k in range(9):
        x = -w / 2 + 0.1 + (w - 0.2) * k / 8
        a.box("oak", (0.08, 0.03, 0.42), (x, l / 2 + 0.035, 0.75), bevel=0.006)
    a.box("oak", (w + 0.06, 0.04, 0.2), (0, -l / 2 - 0.035, 0.42), bevel=0.01)
    bed_linen(a, w, l, MT, duvet="sage", pillows=("cream", "cream"), extra_pillows=("ochre",), throw="linen")


def bed_double_03(a):
    # Arched cane headboard in a rattan frame.
    w, l = 1.9, 2.15
    bed_frame(a, w, l, MT, frame_mat="rattan", rail_h=0.22, leg_h=0.1, legs="square", leg_mat="wood_mid")
    pts = []
    for k in range(17):
        t = math.pi * k / 16
        pts.append((math.cos(t) * (w / 2 + 0.02), 0.62 + 0.45 * math.sin(t) ** 0.7))
    outline = [(w / 2 + 0.02, 0.15)] + pts + [(-(w / 2 + 0.02), 0.15)]
    a.add(prism(outline, 0.07, at=(0, l / 2 + 0.035, 0.0), axis="Y"), "rattan")
    inner = [(x * 0.9, 0.62 + (z - 0.62) * 0.82) for x, z in pts]
    inner = [(w / 2 * 0.9, 0.62)] + inner + [(-(w / 2 * 0.9), 0.62)]
    a.add(prism(inner, 0.08, at=(0, l / 2 + 0.035, 0.0), axis="Y"), "wicker")
    bed_linen(a, w, l, MT, duvet="linen", pillows=("cream", "cream"), extra_pillows=("terracotta", "flower_cream"),
              throw="rust")


def bed_double_04(a):
    # Cream iron bed: tube frame with curved head and foot rails.
    w, l = 1.9, 2.15
    bed_frame(a, w, l, MT, frame_mat="white_paint", rail_h=0.16, leg_h=0.0, legs="none")
    for y, top in ((l / 2 + 0.03, 1.15), (-l / 2 - 0.03, 0.75)):
        for sx in (-1, 1):
            a.add(tube([(sx * (w / 2 + 0.03), y, 0.0), (sx * (w / 2 + 0.03), y, top)], 0.022, 10), "white_paint")
            a.add(sphere(0.035, (sx * (w / 2 + 0.03), y, top + 0.02), segments=12, rings=8), "brass")
        arc = []
        for k in range(21):
            t = k / 20
            arc.append(((t - 0.5) * (w + 0.06), y, top - 0.12 + 0.1 * math.sin(math.pi * t)))
        a.add(tube(arc, 0.016, 8), "white_paint")
        a.add(tube([(-(w / 2 + 0.03), y, 0.4), (w / 2 + 0.03, y, 0.4)], 0.014, 8), "white_paint")
        n = 7
        for k in range(n):
            x = -w / 2 + w * (k + 0.5) / n
            ztop = top - 0.12 + 0.1 * math.sin(math.pi * (k + 0.5) / n) - 0.01
            a.add(tube([(x, y, 0.4), (x, y, ztop)], 0.01, 6), "white_paint")
    bed_linen(a, w, l, MT, duvet="pink_light", pillows=("white_paint", "white_paint"), extra_pillows=("rose",),
              throw="sage")


def bed_double_05(a):
    # Navy velvet wingback bed: tall rounded headboard with side wings, brass studs.
    w, l = 1.9, 2.15
    bed_frame(a, w, l, MT, frame_mat="navy", rail_h=0.26, leg_h=0.08, legs="bun", leg_mat="wood_dark")
    a.add(prism(rounded_rect(w + 0.1, 1.2, 0.22, 6), 0.12, at=(0, l / 2 + 0.06, 0.6), axis="Y"), "navy")
    for sx in (-1, 1):
        a.box("navy", (0.12, 0.3, 0.9), (sx * (w / 2 + 0.0), l / 2 - 0.1, 0.45), bevel=0.05, segments=3)
    for j in range(3):
        for k in range(6):
            x = -0.8 + k * 0.32 + (0.16 if j % 2 else 0.0)
            if abs(x) > 0.82:
                continue
            a.add(sphere(0.014, (x, l / 2 - 0.002, 0.78 + j * 0.15), scale=(1, 0.6, 1), segments=8, rings=4), "brass")
    bed_linen(a, w, l, MT, duvet="cream", pillows=("white_paint", "white_paint"), extra_pillows=("ochre", "rose"),
              throw="sage")


def bed_double_06(a):
    # Four-poster: turned oak posts joined by a canopy frame, sheer drapes tied at the posts.
    w, l = 1.9, 2.15
    bed_frame(a, w, l, MT, frame_mat="oak", rail_h=0.22, leg_h=0.0, legs="none")
    top = 2.05
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(top, 0.04, (sx * (w / 2 + 0.04), sy * (l / 2 + 0.04), 0.0)), "oak")
    for sx in (-1, 1):
        a.box("oak", (0.05, l + 0.14, 0.06), (sx * (w / 2 + 0.04), 0, top - 0.03), bevel=0.01)
    for sy in (-1, 1):
        a.box("oak", (w + 0.14, 0.05, 0.06), (0, sy * (l / 2 + 0.04), top - 0.03), bevel=0.01)
    a.box("oak", (w + 0.04, 0.04, 0.6), (0, l / 2 + 0.04, 0.75), bevel=0.012)
    a.box("oak", (w + 0.04, 0.04, 0.22), (0, -l / 2 - 0.04, 0.45), bevel=0.01)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 + 0.04) - sx * 0.05, sy * (l / 2 + 0.04) - sy * 0.05
            a.add(lathe([(0.08, 0.0), (0.05, 0.55), (0.03, 0.85), (0.06, 1.2), (0.07, 1.5), (0.03, 1.52)], at=(x, y, top - 1.56),
                        segments=12), "cream")
            a.add(torus(0.035, 0.008, at=(x, y, top - 0.72), segments=10, minor_segments=4), "pink_fabric")
    bed_linen(a, w, l, MT, duvet="pink_light", pillows=("white_paint", "white_paint"), extra_pillows=("sage",), throw="linen")


# --- Single / kids' beds (1.40 x 2.00) ------------------------------------------------------


def bed_single_01(a):
    # House-frame kids' bed: oak outline of a little house with a pennant string.
    w, l = 1.0, 1.95
    bed_frame(a, w, l, 0.38, frame_mat="oak", rail_h=0.16, leg_h=0.0, legs="none")
    for y in (l / 2 + 0.02, -l / 2 - 0.02):
        for sx in (-1, 1):
            a.add(tube([(sx * (w / 2 + 0.04), y, 0.0), (sx * (w / 2 + 0.04), y, 0.95)], 0.025, 8), "oak")
        a.add(tube([(-(w / 2 + 0.04), y, 0.95), (0.0, y, 1.35), (w / 2 + 0.04, y, 0.95)], 0.025, 8), "oak")
    a.add(tube([(0.0, l / 2 + 0.02, 1.35), (0.0, -l / 2 - 0.02, 1.35)], 0.025, 8), "oak")
    for sx in (-1, 1):
        a.add(tube([(sx * (w / 2 + 0.04), l / 2 + 0.02, 0.95), (sx * (w / 2 + 0.04), -l / 2 - 0.02, 0.95)], 0.02, 8), "oak")
    for k in range(7):
        y = l / 2 - 0.15 - k * 0.27
        col = ("pink_fabric", "ochre", "sage", "cream")[k % 4]
        a.add(prism([(-0.05, 0.0), (0.05, 0.0), (0.0, -0.09)], 0.01, at=(w / 2 + 0.04, y, 0.94), axis="X"), col)
    bed_linen(a, w, l, 0.38, duvet="pink_light", pillows=("white_paint",), extra_pillows=(), throw="sage", head_clear=0.06)
    a.add(sphere(0.11, (0.2, l / 2 - 0.4, 0.5), scale=(1, 0.8, 1), segments=12, rings=8), "plush")  # plush toy
    a.add(sphere(0.07, (0.2, l / 2 - 0.4, 0.65), segments=12, rings=8), "plush")


def bed_single_02(a):
    # Upholstered daybed-style single with a rounded scalloped headboard.
    w, l = 1.2, 2.0
    bed_frame(a, w, l, 0.5, frame_mat="sage", rail_h=0.22, leg_h=0.1, legs="tapered", leg_mat="oak")
    for k in range(4):
        x = -w / 2 + w * (k + 0.5) / 4
        a.add(cushion((w / 4 + 0.02, 0.12, 0.55), at=(x, l / 2 + 0.04, 0.66), round_=0.1, crown=0.05), "sage")
    a.add(cushion((w + 0.06, 0.13, 0.36), at=(0, l / 2 + 0.04, 0.4), round_=0.05, crown=0.05), "sage")
    bed_linen(a, w, l, 0.5, duvet="cream", pillows=("white_paint",), extra_pillows=("flower_pink",), throw="ochre")


def bed_single_03(a):
    # Captain's bed: painted base with drawers and a simple panel headboard.
    w, l = 1.1, 2.0
    cabinet_h = 0.4
    a.box("white_paint", (w + 0.04, l, cabinet_h), (0, 0, cabinet_h / 2), bevel=0.01)
    for k in range(2):
        y = -l / 2 + 0.25 + k * 0.6 + 0.3
        a.box("denim", (0.02, 0.55, 0.26), (w / 2 + 0.025, y - 0.3, 0.2), bevel=0.006)
        a.add(sphere(0.02, (w / 2 + 0.05, y - 0.3, 0.22), scale=(0.8, 1, 1), segments=10, rings=6), "wood_mid")
    a.box("white_paint", (w + 0.08, 0.06, 0.95), (0, l / 2 + 0.03, 0.475), bevel=0.015)
    a.box("denim", (w - 0.1, 0.02, 0.4), (0, l / 2 - 0.0, 0.7), bevel=0.01)
    a.box("white_paint", (w + 0.08, 0.05, 0.55), (0, -l / 2 - 0.025, 0.275), bevel=0.015)
    bed_linen(a, w, l, 0.58, duvet="navy", pillows=("white_paint",), extra_pillows=("ochre",), throw="outdoor_stripe", head_clear=0.05)


def bed_single_04(a):
    # Montessori floor bed: low oak platform with short rails and round posts.
    w, l = 1.0, 2.0
    a.box("oak", (w + 0.08, l + 0.08, 0.1), (0, 0, 0.05), bevel=0.012)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.035, 0.42, (sx * (w / 2 + 0.035), sy * (l / 2 + 0.035), 0.21), segments=14, bevel=0.01), "oak")
            a.add(sphere(0.04, (sx * (w / 2 + 0.035), sy * (l / 2 + 0.035), 0.44), segments=12, rings=8), "oak")
    a.box("oak", (w + 0.04, 0.03, 0.12), (0, l / 2 + 0.035, 0.34), bevel=0.01)
    a.box("oak", (0.03, l * 0.55, 0.1), (w / 2 + 0.035, l * 0.2, 0.33), bevel=0.01)
    a.box("oak", (0.03, l * 0.55, 0.1), (-(w / 2 + 0.035), -l * 0.2, 0.33), bevel=0.01)
    bed_linen(a, w, l, 0.28, duvet="sage", pillows=("white_paint",), extra_pillows=("flower_yellow",), throw="pink_light", head_clear=0.05)
    a.add(sphere(0.09, (-0.2, l / 2 - 0.35, 0.36), scale=(1, 0.8, 1), segments=12, rings=8), "plush")
    a.add(sphere(0.06, (-0.2, l / 2 - 0.35, 0.48), segments=12, rings=8), "plush")
    for sx in (-1, 1):
        a.add(sphere(0.025, (-0.2 + sx * 0.04, l / 2 - 0.35, 0.535), segments=8, rings=5), "plush")


def bed_single_05(a):
    # Daybed: long side against the wall, back and arm rails, bolsters at both ends.
    w, l = 1.0, 2.0
    bed_frame(a, w, l, 0.46, frame_mat="white_paint", rail_h=0.2, leg_h=0.12, legs="turned", leg_mat="white_paint")
    for sy in (-1, 1):
        a.box("white_paint", (w + 0.06, 0.05, 0.4), (0, sy * (l / 2 + 0.03), 0.62), bevel=0.012)
        for k in range(6):
            x = -w / 2 + 0.1 + k * (w - 0.2) / 5
            a.add(cylinder(0.012, 0.3, (x, sy * (l / 2 + 0.03), 0.62), segments=8), "white_paint")
    a.box("white_paint", (0.05, l + 0.06, 0.08), (w / 2 + 0.03, 0, 0.88), bevel=0.012)
    for k in range(13):
        y = -l / 2 + 0.1 + k * (l - 0.2) / 12
        a.add(cylinder(0.012, 0.4, (w / 2 + 0.03, y, 0.64), segments=8), "white_paint")
    a.add(cushion((w - 0.04, l - 0.04, 0.16), at=(0, 0, 0.38), round_=0.05, crown=0.05), "denim")
    a.add(cushion((w - 0.08, l - 0.12, 0.05), at=(0, 0, 0.47), round_=0.03, crown=0.3), "cream")
    for sy in (-1, 1):
        a.add(cylinder(0.1, w - 0.15, (0, sy * (l / 2 - 0.14), 0.58), segments=18, axis="X", bevel=0.03), "ochre")
    for y in (-0.45, 0.0, 0.45):
        a.add(cushion((0.12, 0.42, 0.38), at=(w / 2 - 0.12, y, 0.66), round_=0.05, crown=0.35, rot=(0, 0.3, 0)),
              ("pink_fabric", "sage", "white_paint")[int((y + 0.45) / 0.45)])


# --- Nightstands (0.50 x 0.45 x 0.52) -----------------------------------------------------


def nightstand_01(a):
    cabinet(a, 0.5, 0.42, 0.52, body="oak", front="oak", columns=(("drawer", "open"),), leg_h=0.14, legs="tapered",
            leg_mat="oak", handle="cutout")


def nightstand_02(a):
    cabinet(a, 0.48, 0.42, 0.55, body="white_paint", front="white_paint", top="wood_light",
            columns=(("drawer", "drawer", "drawer"),), leg_h=0.06, legs="bun", leg_mat="wood_light", handle="knob",
            handle_mat="ceramic_white")


def nightstand_03(a):
    # Round pedestal side table with a lower shelf.
    a.add(cylinder(0.24, 0.03, (0, 0, 0.535), segments=28, bevel=0.008), "wood_walnut")
    a.add(cylinder(0.2, 0.022, (0, 0, 0.2), segments=28, bevel=0.006), "wood_walnut")
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        x, y = math.cos(ang) * 0.17, math.sin(ang) * 0.17
        a.add(tube([(x * 1.15, y * 1.15, 0.0), (x, y, 0.52)], 0.016, 8), "wood_walnut")


def nightstand_04(a):
    # Rounded one-drawer nightstand on slim brass legs, open niche below.
    w, d = 0.5, 0.42
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.011, 0.26, (sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), 0.13), segments=10), "brass")
    a.add(prism(rounded_rect(w, d, 0.08, 6), 0.27, at=(0, 0, 0.255 + 0.135), axis="Z"), "appliance_cream")
    a.add(prism(rounded_rect(w - 0.04, 0.02, 0.009, 2), 0.1, at=(0, -d / 2 - 0.005, 0.46), axis="Z"), "appliance_cream")
    a.box("wood_dark", (w - 0.06, 0.02, 0.1), (0, -d / 2 + 0.006, 0.33))
    a.add(cylinder(0.009, 0.1, (0, -d / 2 - 0.022, 0.51), segments=8, axis="X"), "brass")
    a.add(prism(rounded_rect(w + 0.01, d + 0.01, 0.085, 6), 0.02, at=(0, 0, 0.535), axis="Z"), "oak")


# --- Wardrobes (1.00 x 0.60 x 2.10) ---------------------------------------------------------


def wardrobe_01(a):
    cabinet(a, 1.0, 0.6, 2.1, body="oak", front="oak", columns=(("door", "drawer"), ("door", "drawer")), leg_h=0.1,
            legs="plinth", leg_mat="wood_dark", handle="leather", top_t=0.03)


def wardrobe_02(a):
    # Painted armoire with a soft arched cornice and brass knobs.
    cabinet(a, 1.0, 0.58, 1.98, body="white_paint", front="white_paint", columns=(("door",), ("door",)), leg_h=0.12,
            legs="bun", leg_mat="wood_light", handle="knob", top_t=0.04)
    pts = [(0.52, 0.0), (0.52, 0.04)] + [((0.52 - 1.04 * k / 12), 0.04 + 0.09 * math.sin(math.pi * k / 12)) for k in range(13)] + [(-0.52, 0.0)]
    a.add(prism(pts, 0.6, at=(0, 0, 1.98)), "white_paint")
    for sx in (-1, 1):
        a.box("pink_light", (0.36, 0.006, 1.2), (sx * 0.245, -0.302, 1.15), bevel=0.01)


def wardrobe_03(a):
    # Open-front walnut wardrobe: rail with hanging clothes, shelves, drawer base.
    w, d, h = 1.0, 0.58, 2.1
    a.box("wood_walnut", (0.03, d, h), (-w / 2 + 0.015, 0, h / 2), bevel=0.004)
    a.box("wood_walnut", (0.03, d, h), (w / 2 - 0.015, 0, h / 2), bevel=0.004)
    a.box("wood_walnut", (w, d, 0.03), (0, 0, h - 0.015), bevel=0.004)
    a.box("wood_walnut", (w, 0.02, h), (0, d / 2 - 0.01, h / 2))
    a.box("wood_walnut", (w - 0.06, d, 0.36), (0, 0, 0.18), bevel=0.004)
    a.box("wood_light", (w - 0.08, 0.02, 0.3), (0, -d / 2 - 0.0, 0.19), bevel=0.006)
    a.box("wood_walnut", (w - 0.06, d - 0.04, 0.02), (0, 0, 1.75))
    a.add(cylinder(0.012, w - 0.06, (0, 0.0, 1.68), segments=8, axis="X"), "brass")
    for k, mat in enumerate(("linen", "sage", "cream", "rose", "denim", "ochre")):
        x = -0.36 + k * 0.145
        a.add(tube([(x, 0.0, 1.68), (x, 0.0, 1.62)], 0.004, 4), "brass")
        a.add(prism([(-0.17, 0.0), (0.17, 0.0), (0.2, -0.04), (0.16, -0.7), (-0.16, -0.7), (-0.2, -0.04)], 0.06, at=(x, 0, 1.62), axis="X"), mat)
    for k, mat in enumerate(("book_cream", "linen", "book_sage")):
        a.box(mat, (0.26, 0.34, 0.12), (-0.3 + k * 0.3, 0.0, 1.82), bevel=0.02)


# --- Dressers / sideboards (1.20 x 0.48 x 0.82) ---------------------------------------------


def dresser_01(a):
    cabinet(a, 1.2, 0.48, 0.82, body="wood_mid", front="wood_mid", columns=(("drawer", "drawer", "drawer"), ("drawer", "drawer", "drawer")),
            leg_h=0.1, legs="tapered", leg_mat="wood_mid", handle="knob", handle_mat="brass")


def dresser_02(a):
    cabinet(a, 1.2, 0.46, 0.8, body="white_paint", front="sage", top="oak", columns=(("door",), ("drawer", "drawer", "drawer"), ("door",)),
            leg_h=0.08, legs="plinth", leg_mat="oak", handle="bar", handle_mat="brass")


def dresser_03(a):
    cabinet(a, 1.2, 0.46, 0.8, body="wood_walnut", front="rattan", top="wood_walnut", columns=(("glass",), ("drawer", "drawer"), ("glass",)),
            leg_h=0.16, legs="hairpin", leg_mat="metal_black", handle="leather")


# --- Bookshelves (1.00 x 0.38 x 1.90) --------------------------------------------------------


def _books_row(a, x0, x1, y, z, seed, depth=0.24, tilt_last=True):
    import random
    r = random.Random(seed)
    x = x0
    mats = ("book_rust", "book_sage", "book_blue", "book_cream", "ochre", "rose")
    while x < x1 - 0.04:
        t = r.uniform(0.025, 0.05)
        hgt = r.uniform(0.18, 0.27)
        a.box(r.choice(mats), (t, depth * r.uniform(0.8, 1.0), hgt), (x + t / 2, y, z + hgt / 2), bevel=0.003)
        x += t + 0.003
        if r.random() < 0.12:
            x += r.uniform(0.04, 0.12)


def bookshelf_01(a):
    # Classic oak bookcase with books.
    w, d, h = 1.0, 0.36, 1.9
    a.box("oak", (0.03, d, h), (-w / 2 + 0.015, 0, h / 2), bevel=0.004)
    a.box("oak", (0.03, d, h), (w / 2 - 0.015, 0, h / 2), bevel=0.004)
    a.box("oak", (w, 0.015, h), (0, d / 2 - 0.0075, h / 2))
    a.box("oak", (w + 0.02, d + 0.02, 0.03), (0, 0, h - 0.015), bevel=0.006)
    a.box("oak", (w - 0.06, d, 0.08), (0, 0, 0.04))
    for k, z in enumerate((0.08, 0.5, 0.92, 1.34)):
        a.box("oak", (w - 0.06, d - 0.02, 0.025), (0, 0, z + 0.0125))
        if k < 3:
            _books_row(a, -w / 2 + 0.04, w / 2 - 0.04 - (0.25 if k == 1 else 0), 0.0, z + 0.025, 40 + k)
    _books_row(a, -w / 2 + 0.04, 0.0, 0.0, 1.365, 49)
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.07, 0.12), (0.05, 0.16)], at=(0.3, 0.0, 0.525), segments=16), "ceramic_glaze")


def bookshelf_02(a):
    # Ladder shelf: leaning rails, shelves get deeper toward the bottom.
    w, d, h = 1.0, 0.4, 1.9
    for sx in (-1, 1):
        a.add(tube([(sx * (w / 2 - 0.02), -d / 2 + 0.02, 0.0), (sx * (w / 2 - 0.02), d / 2 - 0.02, h)], 0.02, 8), "wood_walnut")
    for k in range(5):
        t = k / 4.4
        z = 0.06 + t * (h - 0.25)
        y_front = -d / 2 + 0.02 + (d - 0.04) * (z / h)
        depth = d - 0.04 - (d - 0.06) * (z / h) * 0.85
        a.box("wood_walnut", (w - 0.03, depth + 0.06, 0.022), (0, y_front + depth / 2 + 0.01, z + 0.011), bevel=0.005)
        if k < 4:
            _books_row(a, -w / 2 + 0.06, -0.05 + k * 0.08, y_front + depth / 2 + 0.01, z + 0.022, 70 + k, depth=min(0.22, depth))


def bookshelf_03(a):
    # Cube storage in cream with fabric bins (kids' rooms, study).
    w, d, h = 1.0, 0.38, 1.4
    t = 0.025
    n_cols, n_rows = 3, 4
    a.box("white_paint", (w, 0.012, h), (0, d / 2 - 0.006, h / 2))
    for x in [(-w / 2 + t / 2) + k * (w - t) / n_cols for k in range(n_cols + 1)]:
        a.box("white_paint", (t, d, h), (x, 0, h / 2), bevel=0.003)
    for z in [t / 2 + k * (h - t) / n_rows for k in range(n_rows + 1)]:
        a.box("white_paint", (w, d, t), (0, 0, z), bevel=0.003)
    cw, rh = (w - t) / n_cols, (h - t) / n_rows
    bins = ("pink_fabric", "sage", "ochre", "denim", "linen", "rose")
    for c in range(n_cols):
        for r in range(n_rows):
            cx = -w / 2 + t / 2 + cw * (c + 0.5)
            z0 = t + rh * r
            if (c + r) % 2 == 0:
                bw, bh = cw - t - 0.02, rh - t - 0.02
                a.box(bins[(c * 3 + r) % len(bins)], (bw, d - 0.06, bh), (cx, -0.01, z0 + bh / 2 + 0.005), bevel=0.02)
                a.box("leather_tan", (0.08, 0.01, 0.02), (cx, -d / 2 + 0.015, z0 + bh * 0.8), bevel=0.004)
            else:
                _books_row(a, cx - cw / 2 + t, cx + cw / 2 - t, 0.0, z0, 90 + c * 7 + r, depth=0.24)


# --- Desks (1.40 x 0.70 x 0.75) -------------------------------------------------------------


def desk_01(a):
    # Oak writing desk: drawer pedestal on the right, tapered legs.
    w, d, h = 1.4, 0.7, 0.75
    table_top(a, "oak", w, d, h, t=0.035)
    leg_set(a, "oak", w, d, h - 0.035, style="tapered", inset=0.05, thick=0.05)
    a.box("oak", (0.42, d - 0.06, 0.14), (w / 2 - 0.26, 0.0, h - 0.105), bevel=0.006)
    a.box("oak", (0.4, 0.015, 0.11), (w / 2 - 0.26, -d / 2 + 0.03, h - 0.105), bevel=0.004)
    a.add(sphere(0.014, (w / 2 - 0.26, -d / 2 + 0.015, h - 0.105), segments=10, rings=6), "brass")
    a.box("oak", (w - 0.1, 0.02, 0.1), (0, d / 2 - 0.05, h - 0.085))


def desk_02(a):
    # Cream desk with a hutch shelf and walnut top.
    w, d, h = 1.4, 0.65, 0.75
    cabinet_w = 0.4
    a.box("white_paint", (cabinet_w, d - 0.02, h - 0.03), (-w / 2 + cabinet_w / 2, 0, (h - 0.03) / 2), bevel=0.006)
    for k in range(3):
        z = 0.08 + k * 0.215 + 0.1
        a.box("white_paint", (cabinet_w - 0.03, 0.02, 0.2), (-w / 2 + cabinet_w / 2, -d / 2 + 0.0, z), bevel=0.004)
        a.add(sphere(0.014, (-w / 2 + cabinet_w / 2, -d / 2 - 0.015, z + 0.05), segments=10, rings=6), "ceramic_white")
    a.box("white_paint", (0.03, d - 0.02, h - 0.03), (w / 2 - 0.03, 0, (h - 0.03) / 2), bevel=0.004)
    table_top(a, "wood_walnut", w, d, h, t=0.03)
    a.box("white_paint", (w, 0.2, 0.02), (0, d / 2 - 0.1, h + 0.32))
    for x in (-w / 2 + 0.01, w / 2 - 0.01):
        a.box("white_paint", (0.02, 0.2, 0.34), (x, d / 2 - 0.1, h + 0.17))
    a.box("white_paint", (w, 0.02, 0.34), (0, d / 2 - 0.01, h + 0.17))


def desk_03(a):
    # Light trestle-style desk on black metal A-frames.
    w, d, h = 1.4, 0.7, 0.75
    table_top(a, "wood_light", w, d, h, t=0.03, shape="soft")
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.12)
        a.add(tube([(x, -d / 2 + 0.06, 0.0), (x, 0.0, h - 0.03), (x, d / 2 - 0.06, 0.0)], 0.014, 6), "metal_black")
        a.add(tube([(x, -d / 4, 0.3), (x, d / 4, 0.3)], 0.01, 6), "metal_black")
    a.add(tube([(-(w / 2 - 0.12), d / 2 - 0.1, 0.18), (w / 2 - 0.12, d / 2 - 0.1, 0.18)], 0.01, 6), "metal_black")


# --- Desk chairs (seat 0.47) ---------------------------------------------------------------------


def desk_chair_01(a):
    # Upholstered task chair on a five-star base with castors.
    sh = 0.48
    for k in range(5):
        ang = 2 * math.pi * k / 5 + math.pi / 2
        x, y = math.cos(ang) * 0.27, math.sin(ang) * 0.27
        a.add(tube([(0, 0, 0.09), (x, y, 0.06)], 0.018, 6), "metal_black")
        a.add(sphere(0.03, (x, y, 0.03), scale=(1, 0.7, 1), segments=10, rings=6), "rubber")
    a.add(cylinder(0.025, 0.3, (0, 0, 0.24), segments=12), "chrome")
    a.add(cushion((0.48, 0.46, 0.08), at=(0, 0, sh), round_=0.035, crown=0.2), "ochre")
    a.add(tube([(0, 0.15, sh - 0.03), (0, 0.24, sh + 0.05), (0, 0.25, sh + 0.15)], 0.018, 8), "metal_black")
    a.add(cushion((0.44, 0.07, 0.36), at=(0, 0.26, sh + 0.3), round_=0.03, crown=0.2, rot=(-0.1, 0, 0)), "ochre")


def desk_chair_02(a):
    # Wooden swivel captain's chair with a curved spindle back.
    sh = 0.47
    a.add(cylinder(0.24, 0.04, (0, 0, sh - 0.02), segments=24, bevel=0.01), "wood_mid")
    for k in range(4):
        ang = math.radians(45 + 90 * k)
        x, y = math.cos(ang) * 0.24, math.sin(ang) * 0.24
        a.add(tube([(x, y, 0.0), (0, 0, 0.18)], 0.018, 8), "wood_mid")
    a.add(cylinder(0.035, sh - 0.22, (0, 0, 0.18 + (sh - 0.22) / 2), segments=12), "metal")
    arc = []
    for k in range(15):
        ang = math.radians(200 + 140 * k / 14)
        arc.append((math.cos(ang) * 0.23, -math.sin(ang) * 0.23 + 0.0, sh + 0.28))
    a.add(tube(arc, 0.025, 8), "wood_mid")
    for p in arc[1:-1:3]:
        a.add(tube([(p[0] * 0.95, p[1] * 0.95, sh), (p[0], p[1], sh + 0.28)], 0.011, 6), "wood_mid")


def desk_chair_03(a):
    # Kids' / study chair: rounded plywood seat and back in sage, oak legs.
    sh = 0.46
    leg_set(a, "oak", 0.42, 0.42, sh - 0.03, style="tapered", inset=0.03, thick=0.04)
    a.add(prism(rounded_rect(0.44, 0.42, 0.09, 4), 0.03, at=(0, 0, sh - 0.015), axis="Z"), "sage")
    for x in (-0.16, 0.16):
        a.add(tube([(x, 0.18, sh - 0.03), (x, 0.21, sh + 0.24)], 0.013, 8), "oak")
    back = arc_wall(0.5, 0.475, 0.0, 0.2, math.radians(70), math.radians(110), segments=10, top_round=True)
    bmesh.ops.translate(back, vec=Vector((0, -0.28, sh + 0.17)), verts=back.verts)
    a.add(back, "sage")
    a.box("pink_fabric", (0.38, 0.37, 0.03), (0, -0.01, sh + 0.012), bevel=0.012)


def wardrobe_04(a):
    # Oak wardrobe with woven rattan door panels, a cornice and round legs.
    w, d, h = 1.0, 0.6, 2.1
    leg_set(a, "oak", w - 0.04, d - 0.04, 0.12, style="tapered", inset=0.05, thick=0.05)
    a.box("oak", (w, d, h - 0.16), (0, 0, 0.12 + (h - 0.16) / 2), bevel=0.008)
    a.box("oak", (w + 0.04, d + 0.02, 0.04), (0, 0, h - 0.02), bevel=0.01)
    for side in (-1, 1):
        cx = side * w / 4
        a.box("oak", (w / 2 - 0.008, 0.025, h - 0.2), (cx, -d / 2 - 0.008, 0.12 + (h - 0.2) / 2 + 0.02), bevel=0.006)
        for zc, ph in ((1.38, 0.88), (0.6, 0.6)):
            a.box("rattan", (w / 2 - 0.1, 0.008, ph), (cx, -d / 2 - 0.022, zc))
            for k in range(1, 8):
                a.box("wicker", (w / 2 - 0.1, 0.004, 0.006), (cx, -d / 2 - 0.027, zc - ph / 2 + k * ph / 8))
        a.add(cylinder(0.008, 0.18, (side * 0.04, -d / 2 - 0.035, 1.1), segments=8), "brass")
        for z in (1.01, 1.19):
            a.add(cylinder(0.006, 0.03, (side * 0.04, -d / 2 - 0.03, z), segments=6, axis="Y"), "brass")


def dresser_04(a):
    # Pastel pink chest: three graduated drawers, scalloped apron, brass shell pulls.
    w, d, h = 1.2, 0.48, 0.82
    leg_set(a, "wood_light", w - 0.06, d - 0.06, 0.14, style="tapered", inset=0.04, thick=0.045)
    a.box("pink_light", (w, d, h - 0.17), (0, 0, 0.14 + (h - 0.17) / 2), bevel=0.01)
    a.box("oak", (w + 0.03, d + 0.02, 0.03), (0, 0, h - 0.015), bevel=0.008)
    for k in range(5):
        x = -w / 2 + 0.12 + k * (w - 0.24) / 4
        a.add(cylinder(0.06, 0.02, (x, -d / 2 + 0.01, 0.16), segments=16, axis="Y"), "pink_light")
    zs = [(0.27, 0.2), (0.48, 0.19), (0.67, 0.17)]
    for zc, fh in zs:
        a.box("pink_fabric", (w - 0.06, 0.02, fh - 0.01), (0, -d / 2 - 0.006, zc), bevel=0.006)
        for x in (-0.3, 0.3):
            shell = lathe([(0.0, 0.0), (0.035, 0.0), (0.038, 0.01), (0.0, 0.014)], segments=12)
            import bmesh as _b
            from mathutils import Matrix as _M
            _b.ops.rotate(shell, cent=(0, 0, 0), matrix=_M.Rotation(math.pi / 2, 3, "X"), verts=shell.verts)
            _b.ops.scale(shell, vec=Vector((1.0, 1.0, 0.6)), verts=shell.verts)
            _b.ops.translate(shell, vec=Vector((x, -d / 2 - 0.016, zc)), verts=shell.verts)
            a.add(shell, "brass")


def bookshelf_04(a):
    # Arched oak bookcase: glass doors above, two drawers below, books behind glass.
    w, d, h = 1.0, 0.4, 1.95
    body_h = h - 0.25
    a.box("oak", (w, 0.02, body_h), (0, d / 2 - 0.01, body_h / 2 + 0.06), bevel=0.004)
    for sx in (-1, 1):
        a.box("oak", (0.025, d, body_h), (sx * (w / 2 - 0.0125), 0, body_h / 2 + 0.06), bevel=0.004)
    a.box("oak", (w, d, 0.3), (0, 0, 0.06 + 0.15), bevel=0.006)
    arch = [(w / 2, 0.0)] + [(w / 2 * math.cos(math.pi * k / 12), 0.22 * math.sin(math.pi * k / 12)) for k in range(1, 12)] + [(-w / 2, 0.0)]
    a.add(prism(arch, d, at=(0, 0, h - 0.25 + 0.06), axis="Y"), "oak")
    a.box("wood_dark", (w - 0.06, 0.03, 0.06), (0, 0, 0.03), bevel=0.004)
    for x in (-w / 4, w / 4):
        a.box("oak", (w / 2 - 0.03, 0.02, 0.22), (x, -d / 2 - 0.006, 0.19), bevel=0.005)
        a.add(sphere(0.016, (x, -d / 2 - 0.03, 0.19), scale=(1, 0.8, 1), segments=10, rings=6), "brass")
    for side in (-1, 1):
        cx = side * w / 4
        zc, ph, pw = 0.36 + 0.675, 1.35, w / 2 - 0.01
        for dx in (-1, 1):
            a.box("oak", (0.04, 0.022, ph), (cx + dx * (pw / 2 - 0.02), -d / 2 - 0.006, zc), bevel=0.004)
        for dz in (-1, 1):
            a.box("oak", (pw, 0.022, 0.04), (cx, -d / 2 - 0.006, zc + dz * (ph / 2 - 0.02)), bevel=0.004)
        a.box("oak", (pw - 0.06, 0.016, 0.02), (cx, -d / 2 - 0.006, zc + 0.2))
        a.box("oak", (pw - 0.06, 0.016, 0.02), (cx, -d / 2 - 0.006, zc - 0.25))
        a.add(sphere(0.014, (side * 0.04, -d / 2 - 0.03, 1.0), segments=8, rings=5), "brass")
    for z in (0.33, 0.66, 1.0, 1.33):
        a.box("oak", (w - 0.04, d - 0.05, 0.02), (0, 0.01, z + 0.02), bevel=0.003)
        x = -w / 2 + 0.05
        k = 0
        mats = ("book_rust", "book_sage", "book_cream", "book_blue", "charcoal", "book_cream")
        while x < w / 2 - 0.1:
            bw = 0.03 + 0.012 * ((k * 7) % 3)
            bh = 0.2 + 0.03 * ((k * 5) % 4)
            a.box(mats[k % 6], (bw, d - 0.14, bh), (x + bw / 2, 0.03, z + 0.03 + bh / 2), bevel=0.002)
            x += bw + 0.003
            k += 1
            if k % 9 == 0:
                x += 0.12


def desk_04(a):
    # Roll-top style writing desk: drawer pedestals, a curved tambour hood with pigeonholes.
    w, d = 1.4, 0.7
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.2)
        a.box("wood_mid", (0.4, d, 0.7), (x, 0, 0.35), bevel=0.008)
        for k in range(3):
            a.box("wood_mid", (0.36, 0.02, 0.2), (x, -d / 2 - 0.006, 0.12 + k * 0.22), bevel=0.005)
            a.add(sphere(0.014, (x, -d / 2 - 0.03, 0.12 + k * 0.22), scale=(1, 0.8, 1), segments=8, rings=5), "brass")
    a.box("wood_mid", (w, d, 0.04), (0, 0, 0.72), bevel=0.008)
    cy, cz, ry, rz = 0.33, 0.1, 0.33, 0.32
    outer = [(cy - ry * math.sin(math.pi / 2 * k / 12), cz + rz * math.cos(math.pi / 2 * k / 12)) for k in range(13)]
    inner = [(cy - (ry - 0.02) * math.sin(math.pi / 2 * k / 12), cz + (rz - 0.02) * math.cos(math.pi / 2 * k / 12)) for k in range(13)]
    shell = outer + list(reversed(inner))
    a.add(prism(shell, w - 0.06, at=(0, 0, 0.74), axis="X"), "wood_mid")
    for k in range(1, 12):
        t = math.pi / 2 * k / 12
        y, z = cy - (ry + 0.001) * math.sin(t), cz + (rz + 0.001) * math.cos(t)
        a.box("wood_dark", (w - 0.07, 0.004, 0.006), (0, y, 0.74 + z), rot=(t, 0, 0))
    side = [(cy, 0.0), (cy, cz + rz)] + [(cy - ry * math.sin(math.pi / 2 * k / 12), cz + rz * math.cos(math.pi / 2 * k / 12)) for k in range(1, 13)] + [(0.0, 0.0)]
    for sx in (-1, 1):
        a.add(prism(side, 0.03, at=(sx * (w / 2 - 0.015), 0, 0.74), axis="X"), "wood_mid")
    a.box("wood_mid", (w - 0.06, 0.02, 0.42), (0, 0.34, 0.74 + 0.21))
    for x in (-0.4, -0.13, 0.13, 0.4):
        a.box("wood_mid", (0.015, 0.2, 0.25), (x, 0.24, 0.74 + 0.125))
    a.box("wood_mid", (w - 0.06, 0.2, 0.015), (0, 0.24, 0.74 + 0.13))
    a.box("leather_tan", (0.6, 0.4, 0.004), (0, -0.1, 0.742))


def desk_chair_04(a):
    # Cane-back oak swivel chair on castors with a linen seat.
    sh = 0.47
    for k in range(5):
        ang = 2 * math.pi * k / 5 + math.pi / 2
        x, y = math.cos(ang) * 0.26, math.sin(ang) * 0.26
        a.add(tube([(0, 0, 0.1), (x, y, 0.06)], 0.02, 6), "oak")
        a.add(sphere(0.028, (x, y, 0.028), scale=(1, 0.7, 1), segments=10, rings=6), "brass")
    a.add(cylinder(0.03, 0.28, (0, 0, 0.24), segments=12), "brass")
    a.add(cylinder(0.24, 0.04, (0, 0, sh - 0.04), segments=24, bevel=0.01), "oak")
    a.add(cushion((0.44, 0.42, 0.06), at=(0, -0.01, sh + 0.0), round_=0.03, crown=0.2), "linen")
    from parts import arc_wall
    back = arc_wall(0.25, 0.23, sh + 0.1, sh + 0.42, math.radians(30), math.radians(150), segments=14, top_round=True)
    a.add(back, "oak")
    inner = arc_wall(0.243, 0.237, sh + 0.14, sh + 0.38, math.radians(36), math.radians(144), segments=14, top_round=False)
    bmesh.ops.translate(inner, vec=Vector((0, -0.002, 0)), verts=inner.verts)
    a.add(inner, "rattan")
    for ang in (35, 145):
        r = math.radians(ang)
        a.add(tube([(math.cos(r) * 0.2, math.sin(r) * 0.2, sh - 0.03), (math.cos(r) * 0.24, math.sin(r) * 0.24, sh + 0.12)], 0.016, 8), "oak")


FAMILIES = [
    {"family": "bed_double", "group": "bedroom", "category": "furniture", "room": "master bedroom", "replaces": "bed_master",
     "priority": 1, "target": (2.0, 2.25, None), "tolerance": 0.08, "tri_budget": 9000, "collision": "box",
     "anchors": {"mattress_top": MT},
     "notes": "Layout height of bed_master (0.5) is a fitted height; keep these at their own height (uniform scale) when swapping.",
     "variants": [
         {"id": "bed_double_01", "name": "Linen channel bed", "build": bed_double_01,
          "desc": "Upholstered frame with a tall channel-tufted linen headboard, cream duvet, sage and pink cushions."},
         {"id": "bed_double_02", "name": "Oak slatted bed", "build": bed_double_02,
          "desc": "Solid oak posts, slatted headboard and a low footboard; sage duvet."},
         {"id": "bed_double_03", "name": "Arched cane bed", "build": bed_double_03,
          "desc": "Rattan frame with an arched woven cane headboard; linen bedding with terracotta accents."},
         {"id": "bed_double_04", "name": "Cream iron bed", "build": bed_double_04,
          "desc": "Painted tube head and foot rails with spindles and brass finials; blush duvet."},
         {"id": "bed_double_05", "name": "Navy wingback bed", "build": bed_double_05,
          "desc": "Tall rounded navy velvet headboard with side wings and brass studs, on bun feet."},
         {"id": "bed_double_06", "name": "Oak four-poster bed", "build": bed_double_06,
          "desc": "Turned oak posts and canopy frame with cream drapes tied at each post; blush bedding.",
          "notes": "Canopy reaches 2.05 m; check the master bedroom ceiling clearance before using it."},
     ]},
    {"family": "bed_single", "group": "bedroom", "category": "furniture", "room": "girl's and boy's rooms",
     "replaces": "bed_girl, bed_boy", "priority": 1, "target": (None, 2.05, None), "tolerance": 0.08, "tri_budget": 9000,
     "collision": "box",
     "variants": [
         {"id": "bed_single_01", "name": "Little house bed", "build": bed_single_01,
          "desc": "Low oak bed inside a house-shaped frame with pennants and a plush toy.", "anchors": {"mattress_top": 0.38}},
         {"id": "bed_single_02", "name": "Scalloped sage bed", "build": bed_single_02,
          "desc": "Upholstered sage frame with a scalloped headboard on oak legs.", "anchors": {"mattress_top": 0.5}},
         {"id": "bed_single_03", "name": "Captain's bed", "build": bed_single_03,
          "desc": "Painted base with two denim drawers, panel headboard and navy bedding.", "anchors": {"mattress_top": 0.58}},
         {"id": "bed_single_04", "name": "Montessori floor bed", "build": bed_single_04,
          "desc": "Low oak platform with short guard rails, ball-topped posts and a plush bear.", "anchors": {"mattress_top": 0.28}},
         {"id": "bed_single_05", "name": "Spindle daybed", "build": bed_single_05,
          "desc": "White spindle daybed with ochre bolsters and cushions along the wall side.", "anchors": {"mattress_top": 0.47},
          "notes": "Long side faces the room: the back rail is along +X in Blender."},
     ]},
    {"family": "nightstand", "group": "bedroom", "category": "furniture", "room": "bedrooms, study, upper hall",
     "replaces": "nightstand_l/r, nightstand_girl, nightstand_boy_a/b, side_table_study, side_table_uphall", "priority": 2,
     "target": (0.5, 0.45, 0.53), "tolerance": 0.12, "tri_budget": 2500, "collision": "box",
     "variants": [
         {"id": "nightstand_01", "name": "Oak drawer nightstand", "build": nightstand_01,
          "desc": "Drawer with a cut-out pull over an open shelf on tapered legs."},
         {"id": "nightstand_02", "name": "Painted three-drawer stand", "build": nightstand_02,
          "desc": "Cream chest with ceramic knobs on bun feet."},
         {"id": "nightstand_03", "name": "Round walnut side table", "build": nightstand_03,
          "desc": "Round top and lower shelf on three splayed legs."},
         {"id": "nightstand_04", "name": "Rounded cream nightstand", "build": nightstand_04,
          "desc": "Soft-cornered cream box with one drawer and an open niche on slim brass legs, oak top."},
     ]},
    {"family": "wardrobe", "group": "bedroom", "category": "furniture", "room": "bedrooms",
     "replaces": "wardrobe_master (as two units), wardrobe_girl, wardrobe_boy", "priority": 2,
     "target": (1.0, 0.6, 2.1), "tolerance": 0.1, "tri_budget": 4000, "collision": "box",
     "variants": [
         {"id": "wardrobe_01", "name": "Oak wardrobe", "build": wardrobe_01,
          "desc": "Two doors over two drawers, leather pulls, recessed plinth."},
         {"id": "wardrobe_02", "name": "Painted armoire", "build": wardrobe_02,
          "desc": "Cream doors with blush panels, brass knobs, arched cornice and bun feet."},
         {"id": "wardrobe_03", "name": "Open walnut wardrobe", "build": wardrobe_03,
          "desc": "Open front with a brass rail of hanging clothes, top shelf boxes and a drawer base."},
         {"id": "wardrobe_04", "name": "Oak rattan wardrobe", "build": wardrobe_04,
          "desc": "Oak wardrobe with woven rattan door panels, a cornice, tapered legs and brass bar pulls."},
     ]},
    {"family": "dresser", "group": "bedroom", "category": "furniture", "room": "master, study, living",
     "replaces": "dresser_master, dresser_study, sideboard, hall_console (low storage)", "priority": 2,
     "target": (1.2, 0.48, 0.82), "tolerance": 0.12, "tri_budget": 4000, "collision": "box",
     "variants": [
         {"id": "dresser_01", "name": "Six-drawer chest", "build": dresser_01,
          "desc": "Mid-wood chest with six drawers, brass knobs and tapered legs."},
         {"id": "dresser_02", "name": "Sage sideboard", "build": dresser_02,
          "desc": "Cream carcass with sage doors and drawers, oak top and plinth, brass bars."},
         {"id": "dresser_03", "name": "Cane and walnut credenza", "build": dresser_03,
          "desc": "Walnut body, rattan fronts with glass doors, leather pulls, hairpin legs."},
         {"id": "dresser_04", "name": "Pink scalloped chest", "build": dresser_04,
          "desc": "Blush three-drawer chest with a scalloped apron, brass shell pulls and an oak top."},
     ]},
    {"family": "bookshelf", "group": "bedroom", "category": "furniture", "room": "study, boy's room, girl's room",
     "replaces": "bookshelf, shelf_boy", "priority": 2, "target": (1.0, 0.42, None), "tolerance": 0.15, "tri_budget": 10000,
     "collision": "box",
     "variants": [
         {"id": "bookshelf_01", "name": "Oak bookcase", "build": bookshelf_01,
          "desc": "Four shelves of mixed books and a glazed jar, 1.9 m tall."},
         {"id": "bookshelf_02", "name": "Walnut ladder shelf", "build": bookshelf_02,
          "desc": "Leaning ladder rails with shelves narrowing upward, books on each."},
         {"id": "bookshelf_03", "name": "Cube storage", "build": bookshelf_03,
          "desc": "Cream 3x4 cube unit with fabric bins and books, 1.4 m tall (kids' rooms)."},
         {"id": "bookshelf_04", "name": "Arched glass bookcase", "build": bookshelf_04,
          "desc": "Oak bookcase with an arched crown, open glazing-bar doors over full shelves and two drawers below."},
     ]},
    {"family": "desk", "group": "bedroom", "category": "furniture", "room": "study, bedrooms", "replaces": "desk, desk_girl, desk_boy, desk_master",
     "priority": 2, "target": (1.4, 0.7, None), "tolerance": 0.1, "tri_budget": 3000, "collision": "box",
     "anchors": {"top_height": 0.75},
     "variants": [
         {"id": "desk_01", "name": "Oak writing desk", "build": desk_01,
          "desc": "Tapered legs, a drawer box with a brass knob and a modesty board."},
         {"id": "desk_02", "name": "Cream hutch desk", "build": desk_02,
          "desc": "Drawer pedestal, walnut top and a low open hutch shelf."},
         {"id": "desk_03", "name": "Trestle desk", "build": desk_03,
          "desc": "Light soft-cornered top on black metal A-frames."},
         {"id": "desk_04", "name": "Roll-top writing desk", "build": desk_04,
          "desc": "Twin drawer pedestals, a leather writing pad and a curved slatted hood over pigeonholes."},
     ]},
    {"family": "desk_chair", "group": "bedroom", "category": "furniture", "room": "study, bedrooms",
     "replaces": "desk_chair, chair_master", "priority": 2, "target": (0.5, 0.5, None), "tolerance": 0.2,
     "tri_budget": 3000, "collision": "box", "anchors": {"seat_height": 0.47},
     "variants": [
         {"id": "desk_chair_01", "name": "Ochre task chair", "build": desk_chair_01,
          "desc": "Five-star base with castors, upholstered ochre seat and back."},
         {"id": "desk_chair_02", "name": "Captain's swivel chair", "build": desk_chair_02,
          "desc": "Round wooden seat on a swivel column with a curved spindle back."},
         {"id": "desk_chair_03", "name": "Sage school chair", "build": desk_chair_03,
          "desc": "Rounded sage seat and curved back on oak legs with a pink pad."},
         {"id": "desk_chair_04", "name": "Cane-back swivel chair", "build": desk_chair_04,
          "desc": "Oak swivel chair on brass castors with a curved cane back and a linen seat."},
     ]},
]
