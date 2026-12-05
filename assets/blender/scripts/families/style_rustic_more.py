"""Rustic variants 02 and 03."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, turned_leg, table_top, bed_linen, bed_frame, shade, apron
from families.style_common import rug, framed, plant_in, ceiling_cord, books


def _log(a, p0, p1, r, mat="knotty_pine"):
    a.add(tube([p0, p1], r, 8), mat)


def sofa(a):
    # Linen slipcover sofa with a skirt and roll arms, plaid pillows.
    upholstered_seat(a, 2.1, 0.95, 0.85, seat_h=0.45, arm="roll", arm_w=0.18, arm_h=0.66, back="cushions", seats=3, backs=3,
                     fabric="linen", legs="none", leg_h=0.05, back_d=0.22, pillows=(("rust", -0.6, 0.1), ("sage", 0.6, -0.1)))


def armchair(a):
    # Log-frame cabin chair with cream cushions.
    for sx in (-1, 1):
        _log(a, (sx * 0.34, -0.32, 0.0), (sx * 0.34, -0.32, 0.6), 0.04)
        _log(a, (sx * 0.34, 0.32, 0.0), (sx * 0.34, 0.34, 0.9), 0.04)
        _log(a, (sx * 0.34, -0.38, 0.6), (sx * 0.34, 0.36, 0.6), 0.035)
    for y in (-0.32, 0.32):
        _log(a, (-0.34, y, 0.3), (0.34, y, 0.3), 0.035)
    _log(a, (-0.34, 0.34, 0.85), (0.34, 0.34, 0.85), 0.035)
    a.add(cushion((0.62, 0.62, 0.14), (0, -0.02, 0.4), round_=0.05, crown=0.2), "cream")
    a.add(cushion((0.6, 0.14, 0.42), (0, 0.27, 0.62), round_=0.06, crown=0.2, rot=(-0.2, 0, 0)), "cream")


def coffee_table(a):
    # Trunk slab coffee table: thick live-edge round on a stump.
    a.add(cylinder(0.2, 0.32, (0, 0, 0.16), segments=14), "wood_dark")
    pts = [(math.cos(2 * math.pi * k / 20) * 0.5 * (1 + 0.05 * math.sin(5 * k)), math.sin(2 * math.pi * k / 20) * 0.38 * (1 + 0.05 * math.cos(3 * k))) for k in range(20)]
    a.add(prism(pts, 0.08, at=(0, 0, 0.36), axis="Z"), "knotty_pine")
    for r in (0.12, 0.24, 0.34):
        a.add(torus(r, 0.004, at=(0, 0, 0.401), segments=24, minor_segments=3), "wood_mid")


def side_table(a):
    # Painted chalk-white stool table with a crackled top.
    leg_set(a, "chalk_white", 0.38, 0.38, 0.55, style="splayed", inset=0.05, thick=0.045, splay=0.03)
    a.box("chalk_white", (0.42, 0.42, 0.04), (0, 0, 0.57), bevel=0.01)
    a.box("knotty_pine", (0.3, 0.3, 0.02), (0, 0, 0.2))


def tv_unit(a):
    # Barn-door media console with an X brace on each sliding door.
    w, d, h = 1.6, 0.45, 0.7
    a.box("knotty_pine", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.006)
    a.box("wood_dark", (w - 0.1, d - 0.08, 0.08), (0, 0, 0.04))
    for sx in (-1, 1):
        x = sx * w / 4
        a.box("chalk_white", (w / 2 - 0.04, 0.02, h - 0.18), (x, -d / 2 - 0.012, 0.4))
        a.add(tube([(x - 0.33, -d / 2 - 0.025, 0.17), (x + 0.33, -d / 2 - 0.025, 0.63)], 0.012, 4), "chalk_white")
        a.add(tube([(x + 0.33, -d / 2 - 0.025, 0.17), (x - 0.33, -d / 2 - 0.025, 0.63)], 0.012, 4), "chalk_white")
    a.add(cylinder(0.008, w, (0, -d / 2 - 0.03, h - 0.03), segments=6, axis="X"), "metal_black")


def bookshelf(a):
    # Open pine shelves with iron brackets, baskets and crockery.
    w, h, d = 1.0, 1.85, 0.35
    for sx in (-1, 1):
        a.box("knotty_pine", (0.05, d, h), (sx * (w / 2 - 0.025), 0, h / 2), bevel=0.005)
    for z in (0.08, 0.5, 0.92, 1.34, 1.8):
        a.box("knotty_pine", (w, d, 0.04), (0, 0, z), bevel=0.004)
    for x in (-0.25, 0.25):
        a.add(lathe([(0.0, 0.0), (0.18, 0.0), (0.2, 0.24), (0.19, 0.24), (0.17, 0.01), (0.0, 0.01)], at=(x, 0.0, 0.1), segments=10), "wicker")
    for k in range(4):
        a.add(lathe([(0.0, 0.0), (0.09, 0.0), (0.1, 0.012), (0.0, 0.012)], at=(-0.25, 0.0, 0.52 + k * 0.013), segments=16), "chalk_white")
    a.add(lathe([(0.05, 0.0), (0.07, 0.12), (0.05, 0.18)], at=(0.2, 0.0, 0.52), segments=14), "sage")
    books(a, -0.4, 0.0, 0.94, 8, ("rust", "navy", "cream", "sage"), h=0.26)
    a.add(lathe([(0.06, 0.0), (0.08, 0.06), (0.06, 0.18), (0.02, 0.22), (0.03, 0.24)], at=(0.25, 0.0, 1.36), segments=14), "glass")


def floor_lamp(a):
    # Iron tripod lamp with a burlap drum shade.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 0.5), (math.cos(ang) * 0.25, math.sin(ang) * 0.25, 0.0)], 0.012, 6), "metal_black")
    a.add(cylinder(0.012, 1.0, (0, 0, 0.98), segments=8), "metal_black")
    shade(a, "linen", 0.22, 0.2, 0.3, 1.42, style="drum")


def table_lamp(a):
    # Mason jar lamp with a linen shade.
    a.add(cylinder(0.08, 0.025, (0, 0, 0.0125), segments=16), "knotty_pine")
    a.add(lathe([(0.065, 0.0), (0.07, 0.15), (0.05, 0.18), (0.05, 0.2)], at=(0, 0, 0.025), segments=20), "glass")
    a.add(cylinder(0.052, 0.02, (0, 0, 0.235), segments=16), "metal_black")
    a.add(cylinder(0.006, 0.06, (0, 0, 0.27), segments=6), "metal_black")
    shade(a, "linen", 0.15, 0.12, 0.16, 0.3, style="drum")


def rug_(a):
    # Braided oval rug in rust, cream and navy rings.
    for k, (r, mat) in enumerate(((0.85, "rust"), (0.72, "cream"), (0.58, "navy"), (0.44, "rust"), (0.3, "cream"), (0.16, "navy"))):
        a.add(torus(r, 0.06, at=(0, 0, 0.02), segments=40, minor_segments=4, rot=(0, 0, 0)), mat)
    import bmesh
    from mathutils import Vector
    for bm, _ in a.parts:
        bmesh.ops.scale(bm, vec=Vector((1.35, 1.0, 0.3)), verts=bm.verts)


def wall_art(a):
    # Wooden farmhouse sign: plank board with a painted wreath.
    for k in range(3):
        a.box("knotty_pine", (0.9, 0.025, 0.14), (0, 0, 0.07 + k * 0.145), bevel=0.004)
    a.add(torus(0.13, 0.025, at=(0, -0.02, 0.22), segments=20, minor_segments=5, rot=(math.pi / 2, 0, 0)), "leaf_dark")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        a.add(sphere(0.015, (math.cos(ang) * 0.13, -0.04, 0.22 + math.sin(ang) * 0.13), segments=6, rings=4), "rust")
    a.add(tube([(-0.05, -0.04, 0.09), (0.0, -0.04, 0.11), (0.05, -0.04, 0.09)], 0.008, 4), "rust")


def plant(a):
    # Lavender in a terracotta-free wooden crate.
    a.box("wood_mid", (0.42, 0.28, 0.2), (0, 0, 0.1), bevel=0.004)
    a.box("soil", (0.38, 0.24, 0.02), (0, 0, 0.19))
    import random
    rr = random.Random(7)
    for k in range(26):
        x, y = rr.uniform(-0.17, 0.17), rr.uniform(-0.1, 0.1)
        top = 0.45 + rr.uniform(-0.06, 0.08)
        a.add(tube([(x, y, 0.2), (x + rr.uniform(-0.05, 0.05), y + rr.uniform(-0.04, 0.04), top)], 0.004, 3), "stem")
        a.add(sphere(0.018, (x, y, top + 0.02), scale=(1, 1, 2.2), segments=5, rings=4), "flower_lilac")


def dining_table(a):
    # Round farmhouse pedestal table with a turned column and a quarter base.
    a.add(turned_leg(0.68, 0.09, (0, 0, 0.04)), "chalk_white")
    for k in range(4):
        ang = math.pi / 2 * k + math.pi / 4
        a.box("chalk_white", (0.6, 0.09, 0.06), (math.cos(ang) * 0.22, math.sin(ang) * 0.22, 0.04), rot=(0, 0, ang), bevel=0.01)
    table_top(a, "knotty_pine", 1.2, 1.2, 0.76, t=0.045, shape="round", segments=40)


def dining_chair(a):
    # Ladder-back chair with a rush seat.
    for sx in (-1, 1):
        a.add(turned_leg(0.44, 0.022, (sx * 0.2, -0.2, 0.0)), "knotty_pine")
        a.add(cylinder(0.022, 1.0, (sx * 0.2, 0.2, 0.5), segments=8), "knotty_pine")
        a.add(sphere(0.026, (sx * 0.2, 0.2, 1.01), segments=8, rings=5), "knotty_pine")
    a.box("knotty_pine", (0.44, 0.44, 0.03), (0, 0, 0.45))
    a.box("wicker", (0.38, 0.38, 0.02), (0, 0, 0.47))
    for k in range(3):
        a.box("knotty_pine", (0.38, 0.02, 0.06), (0, 0.2, 0.62 + k * 0.12), bevel=0.008)


def sideboard(a):
    # Pine hutch base with chicken-wire doors and drawers.
    cabinet(a, 1.5, 0.48, 0.9, body="knotty_pine", front="knotty_pine", top="wood_dark",
            columns=(("drawer", "door"), ("drawer", "door"), ("drawer", "door")),
            leg_h=0.1, legs="bun", leg_mat="wood_dark", handle="knob", handle_mat="metal_black")
    for sx in (-1, 0, 1):
        for k in range(6):
            a.box("metal_black", (0.003, 0.004, 0.42), (sx * 0.5 - 0.15 + k * 0.06, -0.265, 0.36))


def pendant_lamp(a):
    # Wagon wheel chandelier with candle bulbs.
    ceiling_cord(a, 1.0, 0.5, canopy="metal_black", cord="metal_black")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 0.5), (math.cos(ang) * 0.4, math.sin(ang) * 0.4, 0.3)], 0.005, 4), "metal_black")
    a.add(torus(0.4, 0.03, at=(0, 0, 0.3), segments=32, minor_segments=5), "wood_dark")
    a.add(cylinder(0.06, 0.06, (0, 0, 0.3), segments=12), "wood_dark")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        a.add(tube([(0, 0, 0.3), (math.cos(ang) * 0.38, math.sin(ang) * 0.38, 0.3)], 0.012, 5), "wood_dark")
        a.add(cylinder(0.012, 0.08, (math.cos(ang) * 0.4, math.sin(ang) * 0.4, 0.37), segments=8), "cream")
        a.add(sphere(0.014, (math.cos(ang) * 0.4, math.sin(ang) * 0.4, 0.43), scale=(1, 1, 1.5), segments=6, rings=4), "lamp_glow")


def bed_double(a):
    # Log bed with a quilt.
    w, l = 1.6, 2.05
    for sx in (-1, 1):
        _log(a, (sx * (w / 2 + 0.05), l / 2, 0.0), (sx * (w / 2 + 0.05), l / 2, 1.1), 0.06)
        _log(a, (sx * (w / 2 + 0.05), -l / 2, 0.0), (sx * (w / 2 + 0.05), -l / 2, 0.7), 0.06)
        _log(a, (sx * (w / 2 + 0.05), -l / 2, 0.3), (sx * (w / 2 + 0.05), l / 2, 0.3), 0.05)
    for y, hs in ((l / 2, (0.5, 0.75, 1.0)), (-l / 2, (0.4, 0.62))):
        for z in hs:
            _log(a, (-(w / 2 + 0.05), y, z), (w / 2 + 0.05, y, z), 0.045)
    a.box("wood_dark", (w, l, 0.06), (0, 0, 0.3))
    bed_linen(a, w, l, 0.55, duvet="navy", sheet="cream", pillows=("cream", "cream"), throw="rust")
    for k in range(4):
        for j in range(3):
            a.box(("rust", "sage", "cream")[(k + j) % 3], (0.3, 0.3, 0.004), (-0.6 + k * 0.4, -0.1 - j * 0.3, 0.641))


def nightstand(a):
    # Small pine bedside with a basket shelf and a drawer.
    leg_set(a, "knotty_pine", 0.45, 0.38, 0.6, style="square", inset=0.025, thick=0.045)
    a.box("knotty_pine", (0.48, 0.4, 0.03), (0, 0, 0.615))
    a.box("knotty_pine", (0.4, 0.34, 0.12), (0, 0, 0.53))
    a.add(sphere(0.016, (0, -0.18, 0.53), segments=8, rings=5), "metal_black")
    a.box("knotty_pine", (0.4, 0.34, 0.02), (0, 0, 0.12))
    a.add(lathe([(0.0, 0.0), (0.14, 0.0), (0.15, 0.16), (0.14, 0.16), (0.13, 0.01), (0.0, 0.01)], at=(0, 0, 0.13), segments=10), "wicker")


def wardrobe(a):
    # Knotty pine armoire with board-and-batten doors and iron hinges.
    w, d, h = 1.2, 0.6, 2.0
    a.box("knotty_pine", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.006)
    a.box("wood_dark", (w + 0.06, d + 0.04, 0.06), (0, -0.01, h - 0.02))
    a.box("wood_dark", (w - 0.1, d - 0.08, 0.08), (0, 0, 0.04))
    for sx in (-1, 1):
        x = sx * w / 4
        for k in range(4):
            a.box("knotty_pine", (w / 8 - 0.008, 0.016, h - 0.2), (x - w / 4 + w / 16 + k * w / 8, -d / 2 - 0.008, h / 2 + 0.02))
        for z in (0.4, 1.0, 1.6):
            a.box("knotty_pine", (w / 2 - 0.04, 0.02, 0.08), (x, -d / 2 - 0.02, z))
        for z in (0.4, 1.6):
            a.box("metal_black", (0.14, 0.006, 0.03), (sx * (w / 2 - 0.09), -d / 2 - 0.032, z))
        a.box("metal_black", (0.02, 0.012, 0.16), (sx * 0.05, -d / 2 - 0.035, 1.0))


def dresser(a):
    # Chalk-white chest with pine top and cup pulls.
    cabinet(a, 1.0, 0.48, 0.9, body="chalk_white", front="chalk_white", top="knotty_pine",
            columns=(("drawer", "drawer", "drawer"), ("drawer", "drawer", "drawer")),
            leg_h=0.1, legs="bun", leg_mat="chalk_white", handle="bar", handle_mat="metal_black")
    a.add(lathe([(0.06, 0.0), (0.09, 0.08), (0.06, 0.2), (0.07, 0.22)], at=(0.3, 0.0, 0.9), segments=14), "chalk_white")
    a.add(sphere(0.1, (0.3, 0.0, 1.22), segments=10, rings=7), "leaf_light")


def desk(a):
    # Farmhouse writing desk with turned legs and two drawers.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(0.72, 0.03, (sx * 0.55, sy * 0.25, 0.0)), "chalk_white")
    apron(a, "chalk_white", 1.2, 0.6, 0.7, inset=0.05, hgt=0.12)
    for sx in (-1, 1):
        a.box("chalk_white", (0.4, 0.015, 0.09), (sx * 0.25, -0.26, 0.66))
        a.add(sphere(0.014, (sx * 0.25, -0.275, 0.66), segments=8, rings=5), "metal_black")
    table_top(a, "knotty_pine", 1.25, 0.65, 0.76, t=0.04, shape="rect")
    a.add(lathe([(0.04, 0.0), (0.05, 0.15), (0.035, 0.18)], at=(-0.45, 0.15, 0.76), segments=12), "glass")


def desk_chair(a):
    # Windsor chair with spindle back.
    leg_set(a, "knotty_pine", 0.46, 0.44, 0.44, style="splayed", inset=0.06, thick=0.04, splay=0.04)
    a.add(cylinder(0.24, 0.04, (0, 0, 0.46), segments=24), "knotty_pine")
    pts = [(math.cos(t) * 0.24, 0.05 + math.sin(t) * 0.16, 0.9) for t in [math.pi * k / 12 for k in range(13)]]
    a.add(tube(pts, 0.016, 6), "knotty_pine")
    for k in range(1, 12):
        t = math.pi * k / 12
        a.add(tube([(math.cos(t) * 0.2, 0.05 + math.sin(t) * 0.13, 0.48), (math.cos(t) * 0.24, 0.05 + math.sin(t) * 0.16, 0.9)], 0.007, 4), "knotty_pine")


MORE = {
    "sofa": [(sofa, "Slipcover sofa", "Linen slipcover sofa with roll arms and plaid pillows."),
             (("v1", {"rust": "navy", "sage": "rust"}), "Rustic sofa, navy", "The rustic sofa with navy accents.")],
    "armchair": [(armchair, "Log cabin chair", "Log-frame cabin chair with cream cushions."),
                 (("v1", {"rust": "sage"}), "Rustic armchair, sage", "The armchair in sage.")],
    "coffee_table": [(coffee_table, "Stump slab table", "Live-edge pine slab on a stump."),
                     (("v1", {"knotty_pine": "wood_dark"}), "Rustic coffee table, dark", "The coffee table in dark wood.")],
    "side_table": [(side_table, "Painted stool table", "Chalk-white stool table with a pine shelf."),
                   (("v2", {"chalk_white": "sage"}), "Painted stool table, sage", "Sage stool table with a pine shelf.")],
    "tv_unit": [(tv_unit, "Barn door console", "Pine console with white barn doors on a rail."),
                (("v2", {"chalk_white": "navy"}), "Barn door console, navy", "Pine console with navy barn doors.")],
    "bookshelf": [(bookshelf, "Pine open shelves", "Pine shelves with baskets, plates and books."),
                  (("v1", {"knotty_pine": "wood_dark"}), "Rustic bookshelf, dark", "The bookshelf in dark wood.")],
    "floor_lamp": [(floor_lamp, "Iron tripod lamp", "Iron tripod lamp with a linen drum shade."),
                   (("v1", {"wicker": "linen"}), "Rustic floor lamp, linen", "The floor lamp with a linen shade.")],
    "table_lamp": [(table_lamp, "Mason jar lamp", "Mason jar lamp with a linen shade."),
                   (("v1", {"navy": "sage"}), "Rustic table lamp, sage", "The crock lamp in sage.")],
    "rug": [(rug_, "Braided oval rug", "Braided oval rug in rust, cream and navy."),
            (("v2", {"navy": "sage", "rust": "wood_mid"}), "Braided rug, sage", "Braided rug in sage, cream and brown.")],
    "wall_art": [(wall_art, "Plank wreath sign", "Pine plank sign with a painted wreath."),
                 (("v2", {"knotty_pine": "chalk_white"}), "Wreath sign, white", "White plank sign with a wreath.")],
    "plant": [(plant, "Lavender crate", "Lavender in a wooden crate."),
              (("v2", {"flower_lilac": "flower_cream"}), "White heather crate", "White flowering plant in a crate.")],
    "dining_table": [(dining_table, "Round pedestal table", "Round pine table on a white turned pedestal."),
                     (("v1", {"knotty_pine": "wood_dark"}), "Farmhouse table, dark", "The trestle table in dark wood.")],
    "dining_chair": [(dining_chair, "Ladder-back chair", "Pine ladder-back chair with a rush seat."),
                     (("v1", {"chalk_white": "sage"}), "Rustic chair, sage", "The painted chair in sage.")],
    "sideboard": [(sideboard, "Chicken-wire hutch", "Pine hutch with chicken-wire doors."),
                  (("v1", {"chalk_white": "sage"}), "Rustic sideboard, sage", "The sideboard painted sage.")],
    "pendant_lamp": [(pendant_lamp, "Wagon wheel chandelier", "Wagon wheel chandelier with candle bulbs."),
                     (("v1", {"metal_black": "rust"}), "Rustic pendant, rust", "The pendant in rust.")],
    "bed_double": [(bed_double, "Log bed", "Log bed with a patchwork quilt."),
                   (("v1", {"navy": "sage", "damask": "cream"}), "Iron bed, sage bedding", "The iron bed with sage bedding.")],
    "nightstand": [(nightstand, "Basket bedside", "Pine bedside with a drawer and a basket."),
                   (("v1", {"knotty_pine": "chalk_white"}), "Rustic bedside, white", "The bedside painted white.")],
    "wardrobe": [(wardrobe, "Batten armoire", "Pine armoire with board-and-batten doors."),
                 (("v1", {"chalk_white": "sage"}), "Rustic wardrobe, sage", "The wardrobe painted sage.")],
    "dresser": [(dresser, "White cup-pull chest", "Chalk-white chest with a pine top."),
                (("v2", {"chalk_white": "navy"}), "Cup-pull chest, navy", "Navy chest with a pine top.")],
    "desk": [(desk, "Farmhouse writing desk", "White turned-leg desk with a pine top."),
             (("v2", {"chalk_white": "sage"}), "Farmhouse desk, sage", "Sage writing desk with a pine top.")],
    "desk_chair": [(desk_chair, "Windsor chair", "Pine Windsor chair with a spindle back."),
                   (("v2", {"knotty_pine": "chalk_white"}), "Windsor chair, white", "White painted Windsor chair.")],
}
