"""Living room: sofas, armchairs, coffee tables, TV units, televisions."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import (apron, arc_wall, cabinet, leg_set, table_top, upholstered_seat, pot, leaf_crown)

# --- Sofas (2.40 x 0.95 x 0.85) ------------------------------------------------------


def sofa_01(a):
    upholstered_seat(a, 2.4, 0.95, 0.85, arm="track", arm_w=0.17, arm_h=0.64, back="cushions", seats=3, backs=3,
                     fabric="linen", legs="tapered", leg_mat="wood_mid",
                     pillows=[("pink_fabric", -0.78, 0.15), ("ochre", 0.8, -0.12)])


def sofa_02(a):
    upholstered_seat(a, 2.4, 0.95, 0.84, arm="roll", arm_w=0.2, arm_h=0.66, back="tight", seats=2,
                     fabric="sofa", legs="bun", leg_mat="wood_dark", back_round=0.09,
                     pillows=[("cream", -0.7, 0.18), ("rose", 0.72, -0.15)])


def sofa_03(a):
    # Mid-century: wooden arms, slim cushions, splayed legs.
    upholstered_seat(a, 2.4, 0.92, 0.82, arm="wood", arm_w=0.06, arm_h=0.6, back="cushions", seats=2, backs=2,
                     fabric="rose", legs="splayed", leg_mat="wood_walnut", leg_h=0.18,
                     pillows=[("sage", -0.85, 0.2)])


def sofa_04(a):
    # Soft cloud sofa: plinth, sloped arms, channel back.
    upholstered_seat(a, 2.4, 0.96, 0.8, arm="slope", arm_w=0.24, arm_h=0.6, back="channel", seats=1,
                     fabric="cream", legs="plinth", leg_mat="wood_dark", leg_h=0.06,
                     pillows=[("terracotta", -0.62, 0.1), ("sage", 0.6, -0.1), ("ochre", 0.15, 0.05)])


def sofa_05(a):
    # Terracotta corduroy sofa: low track arms, channel back, walnut plinth.
    upholstered_seat(a, 2.4, 0.98, 0.78, arm="track", arm_w=0.2, arm_h=0.56, back="channel", seats=3,
                     fabric="terracotta", legs="plinth", leg_mat="wood_walnut", leg_h=0.07, back_round=0.07,
                     pillows=[("cream", -0.78, 0.12), ("ochre", 0.8, -0.1)])
    # Corduroy wales on the arm fronts.
    for side in (-1, 1):
        x = side * (1.2 - 0.1)
        for k in range(6):
            a.box("terracotta", (0.012, 0.01, 0.42), (x - 0.075 + k * 0.03, -0.495, 0.33), bevel=0.004)


def sofa_06(a):
    # Leather chesterfield-style sofa: arms as high as the back, deep button tufting.
    w, d, h = 2.4, 0.95, 0.78
    upholstered_seat(a, w, d, h, arm="roll", arm_w=0.22, arm_h=0.76, back="tight", seats=3,
                     fabric="leather_tan", legs="turned", leg_mat="wood_dark", leg_h=0.1, back_round=0.06)
    inner = w - 2 * 0.22
    yb = d / 2 - 0.2 - 0.004
    for row, z in enumerate((0.56, 0.64, 0.72)):
        n = 9 if row % 2 == 0 else 8
        for k in range(n):
            x = -inner / 2 + 0.08 + (inner - 0.16) * (k + (0.0 if row % 2 == 0 else 0.5)) / (8)
            a.add(sphere(0.011, (x, yb, z), scale=(1, 0.6, 1), segments=8, rings=4), "leather_dark")
    for side in (-1, 1):
        for z in (0.3, 0.45):
            for y in (-0.3, -0.1, 0.1, 0.3):
                a.add(sphere(0.01, (side * (w / 2 + 0.002), y, z), scale=(0.6, 1, 1), segments=8, rings=4), "leather_dark")


# --- Armchairs (0.90 x 0.90 x 0.80) ---------------------------------------------------


def armchair_01(a):
    # Wingback reading chair.
    upholstered_seat(a, 0.86, 0.88, 1.02, arm="roll", arm_w=0.14, arm_h=0.62, back="tight", seats=1, fabric="sofa",
                     legs="turned", leg_mat="wood_dark", wings=True, back_round=0.08)


def armchair_02(a):
    # Round tub chair: curved shell, round cushion, short legs.
    leg_set(a, "wood_mid", 0.6, 0.6, 0.12, style="tapered", inset=0.04, thick=0.045)
    a.add(cylinder(0.42, 0.26, (0, 0, 0.12 + 0.13), segments=28, bevel=0.03), "velvet")
    a.add(cushion((0.62, 0.62, 0.12), at=(0, -0.04, 0.43), round_=0.06, crown=0.2), "velvet")
    shell = arc_wall(0.45, 0.33, 0.2, 0.74, math.radians(-25), math.radians(205), segments=24)
    bmesh.ops.translate(shell, vec=Vector((0, 0.0, 0)), verts=shell.verts)
    a.add(shell, "velvet")
    a.add(cushion((0.44, 0.1, 0.24), at=(0, 0.24, 0.6), round_=0.045, crown=0.3, rot=(-0.2, 0, 0)), "cream")


def armchair_03(a):
    # Mid-century lounge chair: open wooden frame, loose cushions.
    w, d = 0.82, 0.86
    for side in (-1, 1):
        x = side * (w / 2 - 0.03)
        a.add(tube([(x, -d / 2 + 0.06, 0.0), (x, -d / 2 + 0.1, 0.58), (x, d / 2 - 0.08, 0.58)], 0.022, 8), "wood_walnut")
        a.add(tube([(x, d / 2 - 0.06, 0.0), (x, d / 2 - 0.12, 0.3)], 0.022, 8), "wood_walnut")
        a.box("wood_walnut", (0.07, d * 0.78, 0.03), (x, 0.0, 0.6), bevel=0.012)
    a.box("wood_walnut", (w - 0.06, 0.04, 0.04), (0, -d / 2 + 0.1, 0.27), bevel=0.008)
    a.box("wood_walnut", (w - 0.06, 0.04, 0.04), (0, d / 2 - 0.14, 0.27), bevel=0.008)
    a.add(cushion((w - 0.1, d - 0.18, 0.13), at=(0, -0.03, 0.36), round_=0.045, crown=0.15, rot=(0.08, 0, 0)), "ochre")
    back = cushion((w - 0.12, 0.13, 0.52), at=(0, d / 2 - 0.12, 0.64), round_=0.05, crown=0.15, rot=(-0.32, 0, 0))
    a.add(back, "ochre")
    a.add(tube([(-w / 2 + 0.06, d / 2 - 0.1, 0.3), (-w / 2 + 0.06, d / 2 + 0.0, 0.84), (w / 2 - 0.06, d / 2 + 0.0, 0.84), (w / 2 - 0.06, d / 2 - 0.1, 0.3)], 0.018, 8), "wood_walnut")


def armchair_04(a):
    # Cane armchair: oak frame, woven panels, linen cushions.
    w, d = 0.82, 0.82
    leg_set(a, "oak", w, d, 0.62, style="square", inset=0.03, thick=0.045)
    for y in (-d / 2 + 0.03, d / 2 - 0.03):
        a.box("oak", (w - 0.06, 0.035, 0.05), (0, y, 0.33), bevel=0.006)
    for x in (-w / 2 + 0.03, w / 2 - 0.03):
        a.box("oak", (0.06, d + 0.02, 0.035), (x, 0, 0.635), bevel=0.01)
        a.box("rattan", (0.012, d - 0.08, 0.26), (x, 0, 0.48))
        a.box("oak", (0.035, d - 0.06, 0.04), (x, 0, 0.35), bevel=0.006)
    a.box("oak", (w, 0.05, 0.05), (0, d / 2 - 0.03, 0.85), bevel=0.01)
    for x in (-w / 2 + 0.03, w / 2 - 0.03):
        a.box("oak", (0.045, 0.045, 0.26), (x, d / 2 - 0.03, 0.74), bevel=0.006)
    a.box("rattan", (w - 0.08, 0.012, 0.44), (0, d / 2 - 0.03, 0.6))
    a.add(cushion((w - 0.08, d - 0.08, 0.12), at=(0, 0, 0.42), round_=0.04, crown=0.15), "linen")
    a.add(cushion((w - 0.14, 0.12, 0.36), at=(0, d / 2 - 0.12, 0.66), round_=0.05, crown=0.25, rot=(-0.15, 0, 0)), "linen")


def armchair_05(a):
    # Pink boucle shell chair on a swivel disc base.
    a.add(cylinder(0.26, 0.02, (0, 0, 0.01), segments=32, bevel=0.006), "brass")
    a.add(cylinder(0.05, 0.12, (0, 0, 0.08), segments=16), "brass")
    a.add(cushion((0.78, 0.76, 0.22), at=(0, -0.02, 0.25), round_=0.11, crown=0.1), "boucle")
    shell = arc_wall(0.43, 0.3, 0.22, 0.76, math.radians(-15), math.radians(195), segments=28)
    a.add(shell, "boucle")
    a.add(cushion((0.6, 0.62, 0.1), at=(0, -0.05, 0.4), round_=0.05, crown=0.25), "boucle")


def armchair_06(a):
    # Leather sling chair: oak side frames, leather seat slung between rails.
    w, d = 0.76, 0.86
    for side in (-1, 1):
        x = side * (w / 2 - 0.03)
        a.add(tube([(x, -d / 2 + 0.05, 0.0), (x, -d / 2 + 0.05, 0.58), (x, d / 2 - 0.2, 0.58)], 0.025, 10), "oak")
        a.add(tube([(x, d / 2 - 0.05, 0.0), (x, d / 2 - 0.05, 0.86)], 0.025, 10), "oak")
        a.add(tube([(x, -d / 2 + 0.05, 0.12), (x, d / 2 - 0.05, 0.12)], 0.018, 8), "oak")
        a.box("leather_tan", (0.07, d * 0.6, 0.03), (x, -0.08, 0.6), bevel=0.012)
    for y in (-d / 2 + 0.05, d / 2 - 0.05):
        a.add(tube([(-w / 2 + 0.03, y, 0.12), (w / 2 - 0.03, y, 0.12)], 0.018, 8), "oak")
    # Sling: a chain of slightly tilted leather strips from the front rail to the back top.
    pts = [(-d / 2 + 0.07, 0.44), (-0.2, 0.36), (0.0, 0.34), (0.16, 0.38), (0.26, 0.5), (0.32, 0.66), (0.36, 0.84)]
    for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
        ln = math.hypot(y1 - y0, z1 - z0)
        ang = math.atan2(z1 - z0, y1 - y0)
        a.box("leather_tan", (w - 0.1, ln + 0.02, 0.012), (0, (y0 + y1) / 2, (z0 + z1) / 2), rot=(ang, 0, 0), bevel=0.004)
    a.add(tube([(-w / 2 + 0.03, -d / 2 + 0.07, 0.44), (w / 2 - 0.03, -d / 2 + 0.07, 0.44)], 0.02, 8), "oak")
    a.add(tube([(-w / 2 + 0.03, 0.36, 0.84), (w / 2 - 0.03, 0.36, 0.84)], 0.02, 8), "oak")
    a.add(cushion((0.4, 0.1, 0.3), at=(0, 0.26, 0.6), round_=0.045, crown=0.3, rot=(-0.5, 0, 0)), "cream")


# --- Coffee tables (1.20 x 0.70 x 0.40) ----------------------------------------------


def coffee_table_01(a):
    table_top(a, "oak", 1.2, 0.7, 0.4, t=0.04, shape="soft")
    leg_set(a, "oak", 1.08, 0.58, 0.36, style="square", inset=0.02, thick=0.05)
    a.box("oak", (1.04, 0.56, 0.022), (0, 0, 0.12), bevel=0.004)
    a.box("book_sage", (0.26, 0.19, 0.04), (-0.3, 0.05, 0.151), bevel=0.003)
    a.box("book_cream", (0.24, 0.17, 0.035), (-0.3, 0.05, 0.188), bevel=0.003)


def coffee_table_02(a):
    table_top(a, "wood_walnut", 1.2, 0.7, 0.4, t=0.035, shape="oval", segments=40)
    for k in range(4):
        ang = math.radians(45 + 90 * k)
        x, y = math.cos(ang) * 0.42, math.sin(ang) * 0.22
        a.add(tube([(x * 1.18, y * 1.25, 0.0), (x, y, 0.37)], 0.02, 10), "wood_walnut")


def coffee_table_03(a):
    # Storage trunk table with woven basket drawers.
    w, d, h = 1.2, 0.7, 0.4
    a.box("wood_light", (w, d, h - 0.07), (0, 0, 0.03 + (h - 0.07) / 2), bevel=0.02)
    a.box("wood_light", (w + 0.02, d + 0.02, 0.04), (0, 0, h - 0.02), bevel=0.012)
    for x in (-w / 2 + 0.04, w / 2 - 0.04):
        for y in (-d / 2 + 0.04, d / 2 - 0.04):
            a.add(cylinder(0.028, 0.03, (x, y, 0.015), segments=10), "wood_dark")
    for x in (-0.28, 0.28):
        a.box("wood_dark", (0.5, 0.01, 0.25), (x, -d / 2 + 0.004, 0.2))
        a.box("wicker", (0.46, 0.04, 0.22), (x, -d / 2 - 0.01, 0.2), bevel=0.02)
        a.add(tube([(x - 0.06, -d / 2 - 0.03, 0.28), (x - 0.04, -d / 2 - 0.055, 0.29), (x + 0.04, -d / 2 - 0.055, 0.29), (x + 0.06, -d / 2 - 0.03, 0.28)], 0.006, 6), "leather_tan")


def coffee_table_04(a):
    # Travertine racetrack top on a solid racetrack pedestal.
    a.add(prism(rounded_rect(1.2, 0.7, 0.349, 10), 0.05, at=(0, 0, 0.375), axis="Z"), "travertine")
    a.add(prism(rounded_rect(0.8, 0.36, 0.179, 10), 0.35, at=(0, 0, 0.175), axis="Z"), "travertine")
    for z in (0.12, 0.24):
        a.add(prism(rounded_rect(0.805, 0.365, 0.18, 10), 0.006, at=(0, 0, z), axis="Z"), "stone")


def coffee_table_05(a):
    # Nesting pair: a round oak table and a lower black one tucked under it.
    a.add(cylinder(0.35, 0.03, (-0.2, 0.0, 0.385), segments=36, bevel=0.008), "oak")
    for k in range(3):
        ang = math.radians(90 + 120 * k)
        a.add(tube([(-0.2 + math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.0), (-0.2 + math.cos(ang) * 0.27, math.sin(ang) * 0.27, 0.37)], 0.018, 10), "oak")
    a.add(cylinder(0.25, 0.025, (0.33, -0.08, 0.3125), segments=32, bevel=0.006), "metal_black")
    for k in range(3):
        ang = math.radians(30 + 120 * k)
        a.add(tube([(0.33 + math.cos(ang) * 0.22, -0.08 + math.sin(ang) * 0.22, 0.0), (0.33 + math.cos(ang) * 0.2, -0.08 + math.sin(ang) * 0.2, 0.3)], 0.012, 8), "metal_black")


# --- TV units (1.80 x 0.45 x 0.50) ----------------------------------------------------


def tv_unit_01(a):
    cabinet(a, 1.8, 0.45, 0.5, body="oak", front="oak", columns=(("slats",), ("slats",), ("slats",)), leg_h=0.12,
            legs="tapered", leg_mat="oak", handle="none")


def tv_unit_02(a):
    cabinet(a, 1.8, 0.45, 0.5, body="white_paint", front="white_paint", top="oak",
            columns=(("door",), ("open", "open"), ("door",)), leg_h=0.1, legs="tapered", leg_mat="oak", handle="knob")
    a.box("book_rust", (0.22, 0.17, 0.05), (0.0, 0.02, 0.33), bevel=0.003)
    a.box("book_blue", (0.2, 0.16, 0.04), (0.0, 0.02, 0.375), bevel=0.003)


def tv_unit_03(a):
    # Low walnut bench with open cubbies and a record rack.
    cabinet(a, 1.8, 0.42, 0.46, body="wood_walnut", front="wood_walnut",
            columns=(("drawer",), ("open",), ("open",), ("drawer",)), leg_h=0.16, legs="hairpin", leg_mat="metal_black",
            handle="cutout")
    for k in range(9):
        a.box(("book_rust", "book_cream", "book_sage", "book_blue", "charcoal")[k % 5], (0.01, 0.3, 0.27),
              (-0.4 + k * 0.018, 0.0, 0.31), rot=(0, 0.06 * ((k % 3) - 1), 0))


# --- Televisions (1.45 wide screen) -----------------------------------------------------


def television_01(a):
    # Slim wall-mount: thin bezel, flush back.
    a.box("metal_black", (1.45, 0.04, 0.84), (0, 0, 0.42), bevel=0.006)
    a.box("screen", (1.41, 0.004, 0.8), (0, -0.021, 0.425))
    a.box("metal_black", (0.5, 0.03, 0.3), (0, 0.035, 0.45), bevel=0.01)
    a.box("chrome", (0.03, 0.004, 0.012), (0, -0.022, 0.012))


def television_02(a):
    # On a pedestal stand.
    a.box("charcoal", (1.45, 0.05, 0.84), (0, 0, 0.18 + 0.42), bevel=0.01)
    a.box("screen", (1.41, 0.004, 0.8), (0, -0.026, 0.18 + 0.425))
    a.add(prism(rounded_rect(0.5, 0.3, 0.06, 4), 0.02, at=(0, 0.02, 0.01), axis="Z"), "metal_black")
    a.box("metal_black", (0.08, 0.04, 0.22), (0, 0.02, 0.12), bevel=0.01)
    a.box("chrome", (0.03, 0.004, 0.012), (0, -0.027, 0.2))


def television_03(a):
    # Picture-frame TV: oak frame and cream mat, art-like when off.
    a.box("oak", (1.5, 0.05, 0.89), (0, 0, 0.445), bevel=0.008)
    a.box("cream", (1.44, 0.004, 0.83), (0, -0.026, 0.445))
    a.box("screen", (1.32, 0.004, 0.72), (0, -0.029, 0.445))
    a.box("charcoal", (1.4, 0.02, 0.8), (0, 0.03, 0.445), bevel=0.01)


def tv_unit_04(a):
    # White lacquer unit on a recessed plinth: fluted drawers left, open oak cubby right.
    w, d, h = 1.8, 0.45, 0.5
    a.box("charcoal", (w - 0.08, d - 0.06, 0.06), (0, 0.0, 0.03), bevel=0.004)
    zc, bh = 0.06 + (h - 0.06) / 2, h - 0.06
    a.box("white_paint", (w - 0.6, d, bh), (-0.3, 0, zc), bevel=0.01)
    a.box("white_paint", (0.6, d, 0.03), (w / 2 - 0.3, 0, h - 0.015), bevel=0.006)
    a.box("white_paint", (0.6, d, 0.03), (w / 2 - 0.3, 0, 0.075), bevel=0.006)
    a.box("white_paint", (0.03, d, bh), (w / 2 - 0.015, 0, zc), bevel=0.006)
    a.box("oak", (0.57, 0.02, bh - 0.06), (w / 2 - 0.315, d / 2 - 0.01, zc))
    a.box("oak", (0.57, d - 0.03, 0.02), (w / 2 - 0.315, 0.0, 0.3))
    for k in range(2):
        cx = -w / 2 + 0.32 + k * 0.58
        a.box("white_paint", (0.56, 0.02, h - 0.12), (cx, -d / 2 - 0.006, 0.06 + (h - 0.06) / 2), bevel=0.004)
        for j in range(11):
            a.box("white_paint", (0.022, 0.012, h - 0.14), (cx - 0.25 + j * 0.05, -d / 2 - 0.018, 0.06 + (h - 0.06) / 2), bevel=0.004)
        a.box("brass", (0.12, 0.012, 0.012), (cx, -d / 2 - 0.022, h - 0.06), bevel=0.003)
    for k, mat in enumerate(("book_rust", "book_cream", "book_sage")):
        a.box(mat, (0.03, 0.26, 0.18), (w / 2 - 0.5 + k * 0.035, -0.02, 0.4), bevel=0.003)
    a.add(lathe([(0.04, 0.0), (0.07, 0.06), (0.05, 0.14), (0.03, 0.16)], at=(w / 2 - 0.18, -0.02, 0.31), segments=14), "ceramic_glaze")


def television_04(a):
    # Retro-styled flat TV in a walnut case on tapered legs.
    w = 1.45
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(tube([(sx * 0.6, sy * 0.12, 0.0), (sx * 0.55, sy * 0.06, 0.42)], 0.016, 8), "wood_walnut")
    a.box("wood_walnut", (1.2, 0.18, 0.04), (0, 0, 0.44), bevel=0.01)
    a.box("wood_walnut", (w, 0.09, 0.86), (0, 0.0, 0.46 + 0.43), bevel=0.03)
    a.box("screen", (w - 0.1, 0.004, 0.76), (0, -0.046, 0.46 + 0.43))
    a.box("brass", (0.06, 0.006, 0.012), (0, -0.046, 0.48))
    a.add(cylinder(0.018, 0.012, (w / 2 - 0.08, -0.05, 0.48), segments=12, axis="Y"), "brass")


FAMILIES = [
    {"family": "sofa", "group": "living", "category": "furniture", "room": "living", "replaces": "sofa", "priority": 1,
     "target": (2.4, 0.95, 0.85), "tolerance": 0.12, "tri_budget": 9000, "collision": "box",
     "anchors": {"seat_height": 0.44},
     "variants": [
         {"id": "sofa_01", "name": "Linen track-arm sofa", "build": sofa_01,
          "desc": "Three seat and three back cushions, square track arms, tapered wooden legs, pink and ochre pillows."},
         {"id": "sofa_02", "name": "Sage rolled-arm sofa", "build": sofa_02,
          "desc": "Tight rounded back, rolled arms, two long seat cushions on dark bun feet; cream and rose pillows."},
         {"id": "sofa_03", "name": "Rose mid-century sofa", "build": sofa_03,
          "desc": "Open walnut armrests on posts, slim cushions, splayed legs; a lighter, airier silhouette."},
         {"id": "sofa_04", "name": "Cream cloud sofa", "build": sofa_04,
          "desc": "Low plinth base, deep sloped arms, channel-tufted back and one long bench cushion; three accent pillows."},
         {"id": "sofa_05", "name": "Terracotta corduroy sofa", "build": sofa_05,
          "desc": "Low track arms with corduroy wales, channel back, three seat cushions on a walnut plinth."},
         {"id": "sofa_06", "name": "Tan chesterfield sofa", "build": sofa_06,
          "desc": "Rolled arms level with the back, button-tufted tan leather, turned dark feet."},
     ]},
    {"family": "armchair", "group": "living", "category": "furniture", "room": "living, study, master, girl, upper hall",
     "replaces": "armchair_w, armchair_e, reading_armchair, armchair_master, armchair_girl, armchair_uphall", "priority": 1,
     "target": (0.9, 0.9, 0.85), "tolerance": 0.2, "tri_budget": 7000, "collision": "box",
     "variants": [
         {"id": "armchair_01", "name": "Sage wingback", "build": armchair_01,
          "desc": "Tall back with wings, rolled arms and turned dark legs: the reading chair."},
         {"id": "armchair_02", "name": "Velvet tub chair", "build": armchair_02,
          "desc": "Round curved shell, round seat cushion and a cream lumbar pillow on short tapered legs."},
         {"id": "armchair_03", "name": "Walnut lounge chair", "build": armchair_03,
          "desc": "Open bent walnut frame with ochre loose cushions, reclined back."},
         {"id": "armchair_04", "name": "Oak cane armchair", "build": armchair_04,
          "desc": "Straight oak frame with woven cane panels and linen cushions."},
         {"id": "armchair_05", "name": "Boucle swivel shell chair", "build": armchair_05,
          "desc": "Soft pink boucle shell and seat on a round brass swivel base."},
         {"id": "armchair_06", "name": "Leather sling chair", "build": armchair_06,
          "desc": "Open oak frame with a tan leather sling seat and a cream lumbar pillow."},
     ]},
    {"family": "coffee_table", "group": "living", "category": "furniture", "room": "living", "replaces": "coffee_table",
     "priority": 1, "target": (1.2, 0.7, 0.4), "tolerance": 0.15, "tri_budget": 4000, "collision": "box",
     "variants": [
         {"id": "coffee_table_01", "name": "Oak shelf coffee table", "build": coffee_table_01,
          "desc": "Soft-cornered oak top, square legs, lower shelf with books and a no props on top (room decor adds those)."},
         {"id": "coffee_table_02", "name": "Oval walnut coffee table", "build": coffee_table_02,
          "desc": "Oval walnut top on four splayed round legs."},
         {"id": "coffee_table_03", "name": "Basket trunk table", "build": coffee_table_03,
          "desc": "Chunky light-wood trunk with two woven basket drawers."},
         {"id": "coffee_table_04", "name": "Travertine pedestal table", "build": coffee_table_04,
          "desc": "Rounded travertine top on a solid racetrack pedestal with two fine grooves."},
         {"id": "coffee_table_05", "name": "Nesting table pair", "build": coffee_table_05,
          "desc": "Round oak tripod table with a lower black table tucked under one side."},
     ]},
    {"family": "tv_unit", "group": "living", "category": "furniture", "room": "living", "replaces": "tv_unit", "priority": 1,
     "target": (1.8, 0.45, 0.5), "tolerance": 0.15, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "tv_unit_01", "name": "Slatted oak media unit", "build": tv_unit_01,
          "desc": "Three slatted oak doors on tapered legs."},
         {"id": "tv_unit_02", "name": "Painted media unit", "build": tv_unit_02,
          "desc": "Cream painted doors with brass knobs, oak top and an open middle with books."},
         {"id": "tv_unit_03", "name": "Walnut record bench", "build": tv_unit_03,
          "desc": "Low walnut bench on black hairpin legs with cut-out drawers and a record rack."},
         {"id": "tv_unit_04", "name": "Fluted white media unit", "build": tv_unit_04,
          "desc": "White lacquer unit on a recessed plinth with two fluted drawers and an open oak cubby with books and a vase."},
     ]},
    {"family": "television", "group": "living", "category": "appliances", "room": "living",
     "replaces": "A01_living_tv (villa_artworks 'tv' frame)", "priority": 1,
     "target": (1.47, None, None), "tolerance": 0.06, "tri_budget": 1500, "collision": "none",
     "variants": [
         {"id": "television_01", "name": "Slim wall TV", "build": television_01,
          "desc": "Thin black bezel and a wall bracket at the back."},
         {"id": "television_02", "name": "TV on pedestal", "build": television_02,
          "desc": "Charcoal set on a rounded pedestal foot for standing on a unit."},
         {"id": "television_03", "name": "Picture-frame TV", "build": television_03,
          "desc": "Oak frame and cream mat so it reads as a picture when off."},
         {"id": "television_04", "name": "Walnut retro TV", "build": television_04,
          "desc": "Flat screen in a rounded walnut case on four tapered legs with brass details.",
          "notes": "Floor-standing: 1.35 m tall with its legs; for the wall frame use the other three."},
     ]},
]
