"""Kitchen and dining: refrigerators, dining tables, dining chairs, bar stools."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import apron, leg_set, table_top, turned_leg

# --- Refrigerators (1.26 x 0.65 x 2.05, double width) -------------------------------------


def _door_handle(a, mat, x, y, z0, z1, style="bar"):
    if style == "bar":
        a.add(tube([(x, y, z0), (x, y - 0.045, z0), (x, y - 0.045, z1), (x, y, z1)], 0.012, 8), mat)
    elif style == "lever":
        a.box(mat, (0.03, 0.05, 0.14), (x, y - 0.025, (z0 + z1) / 2), bevel=0.012)
    elif style == "recess":
        a.box(mat, (0.025, 0.012, z1 - z0), (x, y - 0.004, (z0 + z1) / 2), bevel=0.004)


def refrigerator_01(a):
    # French doors over a freezer drawer, stainless.
    w, d, h = 1.26, 0.65, 2.05
    a.box("charcoal", (w, d - 0.05, h), (0, 0.025, h / 2), bevel=0.01)
    a.box("charcoal", (w - 0.04, 0.05, 0.08), (0, -d / 2 + 0.05, 0.04))
    split = 0.72
    for side in (-1, 1):
        a.box("stainless", (w / 2 - 0.006, 0.06, h - split - 0.02), (side * w / 4, -d / 2 + 0.03, split + (h - split) / 2), bevel=0.012)
        _door_handle(a, "chrome", side * 0.05, -d / 2, split + 0.35, h - 0.25)
    a.box("stainless", (w - 0.008, 0.06, split - 0.1), (0, -d / 2 + 0.03, 0.08 + (split - 0.1) / 2), bevel=0.012)
    a.add(tube([(-0.3, -d / 2, split - 0.08), (-0.3, -d / 2 - 0.045, split - 0.08), (0.3, -d / 2 - 0.045, split - 0.08), (0.3, -d / 2, split - 0.08)], 0.012, 8), "chrome")
    a.box("screen_on", (0.12, 0.004, 0.07), (-w / 4, -d / 2 - 0.001, 1.55), bevel=0.004)


def refrigerator_02(a):
    # Retro rounded fridge-freezer pair in mint with chrome lever handles.
    w, d, h = 1.26, 0.66, 2.0
    for side in (-1, 1):
        cx = side * w / 4
        body = prism(rounded_rect(w / 2 - 0.01, h - 0.08, 0.1, 6), d - 0.04, at=(cx, 0.02, 0.08 + (h - 0.08) / 2))
        a.add(body, "appliance_mint")
        a.box("appliance_mint", (w / 2 - 0.05, 0.03, h - 0.16), (cx, -d / 2 + 0.015, 0.08 + (h - 0.08) / 2), bevel=0.04)
        a.box("chrome", (w / 2 - 0.05, 0.012, 0.02), (cx, -d / 2 - 0.0, 1.32), bevel=0.004)
        _door_handle(a, "chrome", cx - side * 0.22, -d / 2, 1.38, 1.6, style="lever")
        _door_handle(a, "chrome", cx - side * 0.22, -d / 2, 1.05, 1.25, style="lever")
        a.box("chrome", (0.12, 0.006, 0.03), (cx, -d / 2 - 0.002, 1.82), bevel=0.004)  # badge
        for x in (cx - 0.22, cx + 0.22):
            for y in (-d / 2 + 0.06, d / 2 - 0.06):
                a.add(cylinder(0.025, 0.08, (x, y, 0.04), r2=0.018, segments=10), "chrome")


def refrigerator_03(a):
    # Side-by-side in warm white with a water dispenser and long bar handles.
    w, d, h = 1.26, 0.65, 2.05
    a.box("appliance", (w, d - 0.05, h), (0, 0.025, h / 2), bevel=0.012)
    for side in (-1, 1):
        a.box("appliance", (w / 2 - 0.006, 0.055, h - 0.1), (side * w / 4, -d / 2 + 0.03, 0.05 + (h - 0.1) / 2), bevel=0.014)
        _door_handle(a, "stainless", side * 0.06, -d / 2 + 0.002, 0.55, 1.75)
    a.box("charcoal", (0.24, 0.02, 0.36), (-w / 4, -d / 2 - 0.004, 1.2), bevel=0.02)
    a.box("stainless", (0.06, 0.04, 0.04), (-w / 4, -d / 2 - 0.02, 1.33), bevel=0.01)
    a.box("screen_on", (0.1, 0.004, 0.05), (-w / 4, -d / 2 - 0.015, 1.43), bevel=0.004)
    a.box("charcoal", (w - 0.04, 0.03, 0.05), (0, -d / 2 + 0.05, 0.025))


# --- Dining tables (2.40 x 1.00 x 0.75) ---------------------------------------------------


def dining_table_01(a):
    # Farmhouse oak: turned legs and an apron.
    w, d, h = 2.4, 1.0, 0.75
    table_top(a, "oak", w, d, h, t=0.05, bevel=0.01)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(h - 0.05, 0.045, (sx * (w / 2 - 0.12), sy * (d / 2 - 0.1), 0.0)), "wood_mid")
    apron(a, "wood_mid", w - 0.16, d - 0.12, h - 0.1, inset=0.06, hgt=0.09)


def dining_table_02(a):
    # Walnut trestle table.
    w, d, h = 2.4, 0.98, 0.75
    table_top(a, "wood_walnut", w, d, h, t=0.045, shape="soft", bevel=0.01)
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.35)
        a.box("wood_walnut", (0.08, d - 0.18, 0.06), (x, 0, 0.03), bevel=0.012)
        a.box("wood_walnut", (0.08, d - 0.28, 0.06), (x, 0, h - 0.075), bevel=0.012)
        a.add(prism([(-0.05, 0.06), (0.05, 0.06), (0.035, h - 0.1), (-0.035, h - 0.1)], 0.1, at=(x, 0, 0), axis="X"), "wood_walnut")
    a.box("wood_walnut", (w - 0.72, 0.05, 0.07), (0, 0, 0.3), bevel=0.01)


def dining_table_03(a):
    # Racetrack top in cream on two oak pedestal columns.
    w, d, h = 2.4, 1.0, 0.75
    table_top(a, "white_paint", w, d, h, t=0.04, shape="racetrack")
    a.add(prism(rounded_rect(w - 0.02, d - 0.02, d / 2 - 0.02, 8), 0.02, at=(0, 0, h - 0.05), axis="Z"), "oak")
    for sx in (-1, 1):
        x = sx * 0.62
        a.add(lathe([(0.3, 0.0), (0.3, 0.03), (0.12, 0.08), (0.1, 0.4), (0.13, h - 0.06), (0.15, h - 0.05)], at=(x, 0, 0), segments=24), "oak")


def dining_table_04(a):
    # Ash sawhorse table: two X-crossed leg frames under a pale plank top.
    w, d, h = 2.4, 1.0, 0.75
    for k in range(4):
        a.box("wood_light", (w, d / 4 - 0.006, 0.045), (0, -d / 2 + d / 8 + k * d / 4, h - 0.0225), bevel=0.006)
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.3)
        for sy in (-1, 1):
            a.add(tube([(x - 0.18, sy * (d / 2 - 0.12), 0.0), (x + 0.18, sy * (d / 2 - 0.12), h - 0.05)], 0.028, 4), "wood_light")
            a.add(tube([(x + 0.18, sy * (d / 2 - 0.12), 0.0), (x - 0.18, sy * (d / 2 - 0.12), h - 0.05)], 0.028, 4), "wood_light")
        a.box("wood_light", (0.06, d - 0.16, 0.06), (x, 0, h - 0.075), bevel=0.008)
        a.box("wood_light", (0.05, d - 0.2, 0.05), (x, 0, (h - 0.05) / 2), bevel=0.008)


def dining_table_05(a):
    # Industrial: black steel frame legs and a chunky oak top with a breadboard end.
    w, d, h = 2.4, 1.0, 0.75
    a.box("oak", (w - 0.1, d, 0.06), (0, 0, h - 0.03), bevel=0.01)
    for sx in (-1, 1):
        a.box("wood_mid", (0.05, d, 0.06), (sx * (w / 2 - 0.025), 0, h - 0.03), bevel=0.01)
        x = sx * (w / 2 - 0.25)
        for sy in (-1, 1):
            a.box("metal_black", (0.06, 0.06, h - 0.06), (x, sy * (d / 2 - 0.08), (h - 0.06) / 2), bevel=0.004)
        a.box("metal_black", (0.06, d - 0.1, 0.06), (x, 0, h - 0.09), bevel=0.004)
        a.box("metal_black", (0.06, d - 0.1, 0.04), (x, 0, 0.02), bevel=0.004)
    a.box("metal_black", (w - 0.5, 0.04, 0.04), (0, 0, 0.18), bevel=0.003)


# --- Dining chairs (seat 0.45, back about 0.88) ---------------------------------------------


def dining_chair_01(a):
    # Spindle-back (windsor-like) with a curved top rail.
    s, sh = 0.44, 0.45
    a.add(prism(rounded_rect(s, s, 0.08, 4), 0.035, at=(0, 0, sh - 0.0175), axis="Z"), "oak")
    leg_set(a, "oak", s - 0.04, s - 0.04, sh - 0.035, style="splayed", inset=0.04, thick=0.04, splay=0.025)
    rail = [(-0.2, 0.2, 0.86), (-0.1, 0.235, 0.88), (0.0, 0.245, 0.885), (0.1, 0.235, 0.88), (0.2, 0.2, 0.86)]
    a.add(tube(rail, 0.022, 8), "oak")
    for k in range(5):
        t = k / 4
        x = -0.17 + 0.34 * t
        y = 0.19 + 0.04 * math.sin(math.pi * t)
        a.add(tube([(x * 0.85, 0.17, sh), (x, y, 0.865)], 0.009, 6), "oak")
    for x in (-0.19, 0.19):
        a.add(tube([(x * 0.95, 0.17, sh), (x, 0.2, 0.86)], 0.014, 8), "oak")


def dining_chair_02(a):
    # Upholstered linen parsons chair.
    s, sh = 0.46, 0.47
    leg_set(a, "wood_dark", s, s, sh - 0.08, style="tapered", inset=0.04, thick=0.04)
    a.add(cushion((s, s, 0.1), at=(0, 0, sh - 0.05), round_=0.03, crown=0.1), "linen")
    a.add(cushion((s, 0.08, 0.5), at=(0, s / 2 - 0.04, sh + 0.22), round_=0.035, crown=0.05, rot=(-0.08, 0, 0)), "linen")
    for x in (-s / 2 + 0.04, s / 2 - 0.04):
        a.add(cylinder(0.016, 0.3, (x, s / 2 - 0.04, sh - 0.25), segments=8), "wood_dark")


def dining_chair_03(a):
    # Bentwood cafe chair: round seat, looped back.
    sh = 0.46
    a.add(cylinder(0.215, 0.04, (0, 0, sh - 0.02), segments=24, bevel=0.01), "wood_dark")
    a.add(cylinder(0.2, 0.012, (0, 0, sh + 0.004), segments=24), "rattan")
    for k in range(4):
        ang = math.radians(45 + 90 * k)
        x, y = math.cos(ang) * 0.16, math.sin(ang) * 0.16
        a.add(tube([(x * 1.25, y * 1.25, 0.0), (x, y, sh - 0.04)], 0.013, 8), "wood_dark")
    a.add(torus(0.16, 0.009, at=(0, 0, 0.2), segments=20, minor_segments=6), "wood_dark")
    # Bentwood back: an outer and an inner arch rising from the seat rim.
    for rx, rz, thick in ((0.17, 0.42, 0.013), (0.09, 0.27, 0.009)):
        arch = []
        for k in range(15):
            t = math.pi * k / 14
            arch.append((math.cos(t) * rx, 0.17 + 0.03 * math.sin(t), sh + rz * math.sin(t)))
        a.add(tube(arch, thick, 8), "wood_dark")


def dining_chair_04(a):
    # Mid-century: curved plywood back, rose seat pad, splayed legs.
    s, sh = 0.45, 0.46
    leg_set(a, "wood_walnut", s - 0.04, s - 0.04, sh - 0.04, style="splayed", inset=0.03, thick=0.042, splay=0.03)
    a.box("wood_walnut", (s, s - 0.02, 0.025), (0, 0, sh - 0.045), bevel=0.008)
    a.add(cushion((s - 0.03, s - 0.05, 0.05), at=(0, -0.01, sh - 0.01), round_=0.022, crown=0.15), "rose")
    from parts import arc_wall
    back = arc_wall(0.42, 0.4, 0.0, 0.17, math.radians(65), math.radians(115), segments=10, top_round=False)
    bmesh.ops.translate(back, vec=Vector((0, -0.2, sh + 0.24)), verts=back.verts)
    a.add(back, "wood_walnut")
    for x in (-0.14, 0.14):
        a.add(tube([(x, 0.17, sh - 0.04), (x, 0.2, sh + 0.25)], 0.014, 8), "wood_walnut")


def dining_chair_05(a):
    # Painted sage ladder-back chair with a woven rush seat.
    s, sh = 0.44, 0.45
    for sx in (-1, 1):
        a.add(cylinder(0.017, sh, (sx * (s / 2 - 0.03), -(s / 2 - 0.03), sh / 2), segments=10), "sage")
        a.add(tube([(sx * (s / 2 - 0.03), s / 2 - 0.03, 0.0), (sx * (s / 2 - 0.03), s / 2 - 0.02, sh), (sx * (s / 2 - 0.035), s / 2 + 0.01, 0.9)], 0.018, 10), "sage")
        a.add(sphere(0.022, (sx * (s / 2 - 0.035), s / 2 + 0.012, 0.905), segments=10, rings=6), "sage")
    for z in (0.62, 0.72, 0.82):
        a.add(prism([(-0.03, 0.0), (0.03, 0.0), (0.03, 0.06), (-0.03, 0.06)], s - 0.07, at=(0, s / 2 - 0.0 + 0.004 * (z - 0.6) * 20, z), axis="X"), "sage")
    a.box("sage", (s - 0.04, s - 0.04, 0.03), (0, 0, sh - 0.015), bevel=0.006)
    for k in range(9):
        y = -s / 2 + 0.04 + k * (s - 0.08) / 8
        a.box("wicker", (s - 0.06, 0.04, 0.02), (0, y, sh + 0.006), bevel=0.008)
    for z in (0.15,):
        for sy in (-1, 1):
            a.add(tube([(-(s / 2 - 0.03), sy * (s / 2 - 0.03), z), (s / 2 - 0.03, sy * (s / 2 - 0.03), z)], 0.009, 6), "sage")


def dining_chair_06(a):
    # Upholstered velvet chair with a curved, wrap-around back on walnut legs.
    from parts import arc_wall
    sh = 0.47
    leg_set(a, "wood_walnut", 0.44, 0.44, sh - 0.1, style="tapered", inset=0.05, thick=0.042)
    a.add(cushion((0.48, 0.47, 0.12), at=(0, -0.01, sh - 0.05), round_=0.05, crown=0.12), "rose")
    back = arc_wall(0.25, 0.19, sh - 0.08, 0.84, math.radians(10), math.radians(170), segments=18)
    bmesh.ops.translate(back, vec=Vector((0, -0.04, 0)), verts=back.verts)
    a.add(back, "rose")


# --- Bar stools (seat 0.65) -------------------------------------------------------------------


def bar_stool_01(a):
    sh = 0.65
    a.add(cylinder(0.19, 0.045, (0, 0, sh - 0.0225), segments=24, bevel=0.012), "oak")
    for k in range(4):
        ang = math.radians(45 + 90 * k)
        x, y = math.cos(ang) * 0.13, math.sin(ang) * 0.13
        a.add(tube([(x * 1.35, y * 1.35, 0.0), (x, y, sh - 0.045)], 0.016, 8), "oak")
    a.add(torus(0.155, 0.011, at=(0, 0, 0.24), segments=20, minor_segments=6), "brass")


def bar_stool_02(a):
    sh = 0.66
    a.add(cushion((0.4, 0.38, 0.07), at=(0, 0, sh - 0.035), round_=0.03, crown=0.15), "leather_tan")
    leg_set(a, "metal_black", 0.36, 0.36, sh - 0.07, style="metal", inset=0.02)
    a.box("metal_black", (0.34, 0.018, 0.018), (0, -0.16, 0.22))
    a.box("metal_black", (0.018, 0.34, 0.018), (0.16, 0, 0.26))
    a.box("metal_black", (0.018, 0.34, 0.018), (-0.16, 0, 0.26))
    a.add(tube([(-0.16, 0.16, sh - 0.07), (-0.16, 0.18, sh + 0.2), (0.16, 0.18, sh + 0.2), (0.16, 0.16, sh - 0.07)], 0.01, 8), "metal_black")
    a.add(cushion((0.32, 0.04, 0.1), at=(0, 0.19, sh + 0.17), round_=0.018, crown=0.1), "leather_tan")


def bar_stool_03(a):
    sh = 0.65
    a.add(lathe([(0.15, 0.0), (0.18, 0.12), (0.13, sh * 0.5), (0.17, sh - 0.06), (0.19, sh - 0.05)], segments=24), "rattan")
    for k in range(5):
        a.add(torus(0.13 + 0.035 * math.sin(math.pi * (k + 0.5) / 5), 0.006, at=(0, 0, 0.08 + k * 0.11), segments=20, minor_segments=4), "wicker")
    a.add(cushion((0.38, 0.38, 0.07), at=(0, 0, sh - 0.01), round_=0.04, crown=0.2), "sage")


def bar_stool_04(a):
    # Oak counter stool with a cane back panel and a brass footrest ring.
    sh, s = 0.65, 0.4
    leg_set(a, "oak", s - 0.02, s - 0.02, sh - 0.04, style="splayed", inset=0.03, thick=0.04, splay=0.03)
    a.add(prism(rounded_rect(s, s - 0.02, 0.06, 4), 0.035, at=(0, 0, sh - 0.0175), axis="Z"), "oak")
    a.add(cushion((s - 0.04, s - 0.05, 0.05), at=(0, -0.01, sh + 0.015), round_=0.02, crown=0.2), "linen")
    for sx in (-1, 1):
        a.add(tube([(sx * (s / 2 - 0.04), s / 2 - 0.04, sh - 0.02), (sx * (s / 2 - 0.035), s / 2 - 0.0, 0.94)], 0.016, 8), "oak")
    a.box("oak", (s - 0.04, 0.03, 0.05), (0, s / 2 + 0.002, 0.925), bevel=0.008)
    a.box("oak", (s - 0.04, 0.03, 0.03), (0, s / 2 - 0.022, 0.73), bevel=0.006)
    a.box("rattan", (s - 0.1, 0.008, 0.2), (0, s / 2 - 0.01, 0.82), rot=(-0.1, 0, 0))
    a.add(torus(0.17, 0.01, at=(0, 0, 0.24), segments=20, minor_segments=6), "brass")


def refrigerator_04(a):
    # Integrated fridge: oak panel doors like tall cabinets, leather pulls, a top cupboard.
    w, d, h = 1.26, 0.65, 2.05
    a.box("white_paint", (w, d - 0.05, h), (0, 0.025, h / 2), bevel=0.006)
    a.box("charcoal", (w - 0.04, 0.05, 0.08), (0, -d / 2 + 0.05, 0.04))
    split = 1.72
    for side in (-1, 1):
        cx = side * w / 4
        a.box("oak", (w / 2 - 0.008, 0.05, split - 0.1), (cx, -d / 2 + 0.025, 0.08 + (split - 0.1) / 2), bevel=0.008)
        a.box("oak", (w / 2 - 0.1, 0.006, split - 0.24), (cx, -d / 2 - 0.002, 0.08 + (split - 0.1) / 2))
        a.box("oak", (w / 2 - 0.008, 0.05, h - split - 0.02), (cx, -d / 2 + 0.025, split + (h - split) / 2), bevel=0.008)
        a.box("leather_tan", (0.025, 0.018, 0.3), (side * 0.05, -d / 2 - 0.006, 1.1), bevel=0.006)
        a.box("leather_tan", (0.12, 0.018, 0.025), (side * 0.12, -d / 2 - 0.006, split + 0.07), bevel=0.006)


FAMILIES = [
    {"family": "refrigerator", "group": "kitchen", "category": "appliances", "room": "kitchen", "replaces": "fridge",
     "priority": 1, "target": (1.26, 0.65, 2.05), "tolerance": 0.12, "tri_budget": 4000, "collision": "box",
     "notes": "The live fridge carries PhotoPlacementSurface magnet doors (villa.fridge.door.left/right). A swap must keep those surfaces; the doors here sit at the same front plane (y = -0.325).",
     "variants": [
         {"id": "refrigerator_01", "name": "Stainless French-door fridge", "build": refrigerator_01,
          "desc": "Two upper doors over a wide freezer drawer, chrome bar handles and a small display."},
         {"id": "refrigerator_02", "name": "Mint retro fridge pair", "build": refrigerator_02,
          "desc": "Two rounded mint units with chrome lever handles, trim strips, badges and short legs."},
         {"id": "refrigerator_03", "name": "Warm white side-by-side", "build": refrigerator_03,
          "desc": "Tall full-height doors, long stainless bars and a water dispenser niche."},
         {"id": "refrigerator_04", "name": "Oak-panel integrated fridge", "build": refrigerator_04,
          "desc": "Fridge hidden behind oak cabinet doors with leather pulls and a top cupboard, front plane at y = -0.325."},
     ]},
    {"family": "dining_table", "group": "kitchen", "category": "furniture", "room": "kitchen / dining",
     "replaces": "dining_table", "priority": 1, "target": (2.4, 1.0, 0.75), "tolerance": 0.1, "tri_budget": 4000,
     "collision": "box", "anchors": {"top_height": 0.75},
     "variants": [
         {"id": "dining_table_01", "name": "Farmhouse oak table", "build": dining_table_01,
          "desc": "Thick oak top, apron and four turned legs."},
         {"id": "dining_table_02", "name": "Walnut trestle table", "build": dining_table_02,
          "desc": "Soft-cornered walnut top on two tapered trestles joined by a stretcher."},
         {"id": "dining_table_03", "name": "Cream racetrack table", "build": dining_table_03,
          "desc": "Rounded racetrack top with an oak edge on two turned pedestal columns."},
         {"id": "dining_table_04", "name": "Ash sawhorse table", "build": dining_table_04,
          "desc": "Pale plank top on two X-crossed sawhorse frames with stretchers."},
         {"id": "dining_table_05", "name": "Steel and oak table", "build": dining_table_05,
          "desc": "Chunky oak top with breadboard ends on black steel frame legs."},
     ]},
    {"family": "dining_chair", "group": "kitchen", "category": "furniture", "room": "kitchen, balcony, kids' rooms",
     "replaces": "chair_d1-4, balcony_chair1-2, chair_girl, chair_boy", "priority": 1,
     "target": (0.46, 0.46, 0.88), "tolerance": 0.18, "tri_budget": 4000, "collision": "box",
     "anchors": {"seat_height": 0.46},
     "variants": [
         {"id": "dining_chair_01", "name": "Oak spindle chair", "build": dining_chair_01,
          "desc": "Soft-square seat, splayed legs, curved top rail over five spindles."},
         {"id": "dining_chair_02", "name": "Linen parsons chair", "build": dining_chair_02,
          "desc": "Fully upholstered linen seat and back on dark tapered legs."},
         {"id": "dining_chair_03", "name": "Bentwood cafe chair", "build": dining_chair_03,
          "desc": "Round cane-topped seat, looped bentwood back and a leg ring."},
         {"id": "dining_chair_04", "name": "Walnut shell-back chair", "build": dining_chair_04,
          "desc": "Curved walnut backrest on two posts, rose seat pad, splayed legs."},
         {"id": "dining_chair_05", "name": "Sage ladder-back chair", "build": dining_chair_05,
          "desc": "Painted sage frame with three curved back slats, ball finials and a woven rush seat."},
         {"id": "dining_chair_06", "name": "Rose wrap-back chair", "build": dining_chair_06,
          "desc": "Upholstered rose seat and curved wrap-around back on walnut legs."},
     ]},
    {"family": "bar_stool", "group": "kitchen", "category": "furniture", "room": "kitchen island", "replaces": "stool1-3",
     "priority": 2, "target": (0.4, 0.4, 0.75), "tolerance": 0.3, "tri_budget": 3000, "collision": "box",
     "anchors": {"seat_height": 0.65},
     "variants": [
         {"id": "bar_stool_01", "name": "Oak stool with brass ring", "build": bar_stool_01,
          "desc": "Round oak seat on four splayed legs with a brass foot ring."},
         {"id": "bar_stool_02", "name": "Leather counter stool", "build": bar_stool_02,
          "desc": "Black metal frame, tan leather seat and a low back pad."},
         {"id": "bar_stool_03", "name": "Rattan drum stool", "build": bar_stool_03,
          "desc": "Woven rattan drum body with a sage seat cushion."},
         {"id": "bar_stool_04", "name": "Cane-back counter stool", "build": bar_stool_04,
          "desc": "Oak stool with a cane back panel, linen seat pad and a brass foot ring."},
     ]},
]
