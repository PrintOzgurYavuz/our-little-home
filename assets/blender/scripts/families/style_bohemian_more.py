"""Bohemian variants 02 and 03."""

import math

import bmesh
from mathutils import Vector

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, table_top, bed_linen, shade, arc_wall
from families.style_common import rug, framed, plant_in, ceiling_cord, books

JEWELS = ("emerald", "mustard", "plum", "terracotta", "teal", "rust")


def _lift(a, start, dx, dy, dz):
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((dx, dy, dz)), verts=bm.verts)


def sofa(a):
    # Floor-level lounge: thick mattress, bolsters and a heap of cushions on a kilim.
    a.box("rust", (2.2, 1.0, 0.012), (0, 0, 0.006))
    a.add(cushion((2.0, 0.85, 0.2), (0, 0, 0.11), round_=0.06, crown=0.1), "mustard")
    a.add(cylinder(0.12, 2.0, (0, 0.36, 0.3), segments=16, axis="X", bevel=0.03), "plum")
    for k in range(5):
        a.add(cushion((0.42, 0.14, 0.4), (-0.8 + k * 0.4, 0.22, 0.38), round_=0.06, crown=0.35, rot=(-0.35, 0, 0.1 * (k - 2))), JEWELS[k])


def armchair(a):
    # Hanging egg-shaped rattan chair on a stand.
    a.add(cylinder(0.32, 0.04, (0, 0.1, 0.02), segments=24), "metal_black")
    a.add(tube([(0, 0.35, 0.04), (0, 0.38, 1.6), (0, 0.15, 1.9), (0, 0.0, 1.85)], 0.025, 8), "metal_black")
    a.add(cylinder(0.006, 0.2, (0, 0.0, 1.75), segments=4), "metal_black")
    a.add(arc_wall(0.48, 0.44, 0.35, 1.5, -0.5, math.pi + 0.5, segments=22), "rattan")
    a.add(lathe([(0.0, 0.0), (0.45, 0.05), (0.48, 0.12)], at=(0, 0, 0.3), segments=24), "rattan")
    for k in range(5):
        a.add(arc_wall(0.485, 0.47, 0.5 + k * 0.2, 0.51 + k * 0.2, -0.5, math.pi + 0.5, segments=16, top_round=False), "wicker")
    a.add(cushion((0.7, 0.6, 0.1), (0, 0.0, 0.47), round_=0.05, crown=0.3), "cream")
    a.add(cushion((0.4, 0.12, 0.38), (0, 0.25, 0.72), round_=0.06, crown=0.35, rot=(-0.3, 0, 0)), "terracotta")


def coffee_table(a):
    # Low carved wood table with a geometric inlay top.
    leg_set(a, "teak", 0.9, 0.9, 0.3, style="square", inset=0.06, thick=0.07)
    a.box("teak", (1.0, 1.0, 0.06), (0, 0, 0.33), bevel=0.01)
    for i in range(4):
        for j in range(4):
            a.add(prism([(0, -0.07), (0.07, 0), (0, 0.07), (-0.07, 0)], 0.004, at=(-0.33 + i * 0.22, -0.33 + j * 0.22, 0.362), axis="Z"), ("macrame", "terracotta")[(i + j) % 2])
    a.add(lathe([(0.05, 0.0), (0.08, 0.08), (0.04, 0.16)], at=(0.2, 0.2, 0.36), segments=14), "teal")


def side_table(a):
    # Moroccan pouf with stitched panels.
    a.add(cylinder(0.27, 0.36, (0, 0, 0.18), segments=24, bevel=0.06), "terracotta")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        a.add(tube([(math.cos(ang) * 0.272, math.sin(ang) * 0.272, 0.04), (math.cos(ang) * 0.272, math.sin(ang) * 0.272, 0.32)], 0.004, 3), "macrame")
    a.add(torus(0.12, 0.006, at=(0, 0, 0.361), segments=20, minor_segments=3), "macrame")


def tv_unit(a):
    # Painted teal cabinet with carved arch doors and brass knobs.
    w, d, h = 1.5, 0.45, 0.66
    leg_set(a, "teak", w, d, 0.12, style="turned", inset=0.06, thick=0.06)
    a.box("teal", (w, d, h - 0.12), (0, 0, 0.12 + (h - 0.12) / 2), bevel=0.008)
    for k in range(3):
        x = -w / 3 + k * w / 3
        arch = [(0.2, 0.0), (0.2, 0.25)] + [(math.cos(math.pi * t / 12) * 0.2, 0.25 + math.sin(math.pi * t / 12) * 0.14) for t in range(13)] + [(-0.2, 0.25), (-0.2, 0.0)]
        a.add(prism(arch, 0.012, at=(x, -d / 2 - 0.006, 0.16), axis="Y"), "mustard")
        a.add(sphere(0.016, (x + 0.12, -d / 2 - 0.02, 0.36), segments=8, rings=5), "brass")
    a.box("teak", (w + 0.03, d + 0.03, 0.03), (0, 0, h + 0.015))


def bookshelf(a):
    # Arched teak bookcase crowded with books, baskets and a trailing plant.
    w, h, d = 0.9, 1.9, 0.35
    arch = [(w / 2, 0.0), (w / 2, h - w / 2)] + [(math.cos(math.pi * t / 16) * w / 2, h - w / 2 + math.sin(math.pi * t / 16) * w / 2) for t in range(17)] + [(-w / 2, h - w / 2), (-w / 2, 0.0)]
    a.add(prism(arch, 0.03, at=(0, d / 2 - 0.015, 0), axis="Y"), "teak")
    for sx in (-1, 1):
        a.box("teak", (0.04, d, h - w / 2), (sx * (w / 2 - 0.02), 0, (h - w / 2) / 2))
    for z in (0.05, 0.45, 0.85, 1.25):
        a.box("teak", (w, d, 0.03), (0, 0, z))
    books(a, -0.4, 0.0, 0.065, 9, ("plum", "mustard", "emerald", "terracotta", "teal"), h=0.28)
    a.add(lathe([(0.0, 0.0), (0.15, 0.0), (0.17, 0.2), (0.16, 0.2), (0.14, 0.01), (0.0, 0.01)], at=(-0.2, 0.0, 0.465), segments=10), "wicker")
    books(a, 0.05, 0.0, 0.865, 7, ("terracotta", "emerald", "mustard"), h=0.26)
    start = len(a.parts)
    plant_in(a, "pothos", "terracotta", seed=111, pot_r=0.07, pot_h=0.11)
    _lift(a, start, 0.0, 0.0, 1.265)


def floor_lamp(a):
    # Tall paper-and-bamboo tiered lantern lamp.
    a.add(cylinder(0.14, 0.02, (0, 0, 0.01), segments=20), "rattan")
    a.add(cylinder(0.012, 0.4, (0, 0, 0.22), segments=8), "rattan")
    for k, r in enumerate((0.16, 0.2, 0.18)):
        z = 0.42 + k * 0.36
        a.add(lathe([(r * 0.7, 0.0), (r, 0.1), (r, 0.24), (r * 0.7, 0.34)], at=(0, 0, z), segments=20, cap_bottom=False, cap_top=False), "lampshade")
        for j in range(4):
            a.add(torus(r * (0.85 if j in (0, 3) else 1.0), 0.004, at=(0, 0, z + 0.02 + j * 0.1), segments=20, minor_segments=3), "rattan")
    a.add(cylinder(0.08, 0.004, (0, 0, 0.43), segments=12), "lamp_glow")


def table_lamp(a):
    # Gourd lamp with a fringed shade.
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.11, 0.08), (0.07, 0.17), (0.09, 0.24), (0.02, 0.3)], segments=20), "terracotta")
    a.add(cylinder(0.006, 0.05, (0, 0, 0.325), segments=6), "brass")
    shade(a, "mustard", 0.16, 0.1, 0.16, 0.33, style="drum", segments=20)
    for k in range(20):
        ang = 2 * math.pi * k / 20
        a.add(cylinder(0.004, 0.05, (math.cos(ang) * 0.16, math.sin(ang) * 0.16, 0.31), segments=3), "macrame")


def rug_(a):
    # Round jute rug with a jewel border pattern.
    rug(a, 2.0, 2.0, "wicker", round_=True, stripes=(("terracotta", 0.82, 0.88), ("emerald", 0.72, 0.76), ("macrame", 0.3, 0.36)))


def wall_art(a):
    # Woven wall baskets: five plates of different sizes.
    for x, z, r, mat in ((0.0, 0.5, 0.25, "wicker"), (-0.38, 0.62, 0.15, "rattan"), (0.36, 0.7, 0.17, "macrame"), (-0.32, 0.25, 0.12, "terracotta"), (0.34, 0.28, 0.13, "rattan")):
        a.add(lathe([(0.0, 0.0), (r, 0.03), (r, 0.035), (0.0, 0.01)], at=(x, 0.0, z), segments=24, rot=(-math.pi / 2, 0, 0)), mat)
        a.add(torus(r * 0.6, 0.004, at=(x, -0.025, z), segments=20, minor_segments=3, rot=(math.pi / 2, 0, 0)), "wood_mid")


def plant(a):
    # Hanging macramé planter with a trailing pothos.
    for k in range(4):
        ang = 2 * math.pi * k / 4
        a.add(tube([(0, 0, 1.5), (math.cos(ang) * 0.12, math.sin(ang) * 0.12, 0.9), (math.cos(ang) * 0.14, math.sin(ang) * 0.14, 0.7)], 0.006, 4), "macrame")
    a.add(torus(0.03, 0.01, at=(0, 0, 1.52), segments=10, minor_segments=4), "wood_mid")
    start = len(a.parts)
    plant_in(a, "pothos", "terracotta", seed=121, pot_r=0.13, pot_h=0.16)
    _lift(a, start, 0.0, 0.0, 0.6)
    for k in range(6):
        ang = 2 * math.pi * k / 6
        a.add(tube([(math.cos(ang) * 0.14, math.sin(ang) * 0.14, 0.72), (math.cos(ang) * 0.22, math.sin(ang) * 0.22, 0.35), (math.cos(ang) * 0.2, math.sin(ang) * 0.2, 0.1)], 0.004, 3), "stem")
        for t in range(4):
            a.add(sphere(0.03, (math.cos(ang) * (0.18 + 0.01 * t), math.sin(ang) * (0.18 + 0.01 * t), 0.6 - t * 0.14), scale=(1, 0.4, 0.8), segments=6, rings=4), "leaf")


def dining_table(a):
    # Rectangular teak table on carved block legs.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(lathe([(0.05, 0.0), (0.06, 0.05), (0.04, 0.2), (0.06, 0.4), (0.04, 0.6), (0.05, 0.72)], at=(sx * 0.8, sy * 0.38, 0), segments=8), "teak")
    table_top(a, "teak", 1.9, 0.9, 0.76, t=0.05, shape="rect")
    a.box("macrame", (1.5, 0.3, 0.004), (0, 0, 0.762))
    for k in range(3):
        a.add(cylinder(0.03, 0.12 + 0.04 * k, (-0.2 + 0.2 * k, 0.0, 0.76 + 0.06 + 0.02 * k), segments=10), JEWELS[k])


def dining_chair(a):
    # Wishbone-free woven seat chair in teak with an emerald cushion and a curved back.
    leg_set(a, "teak", 0.46, 0.46, 0.44, style="turned", inset=0.03, thick=0.045)
    a.box("rattan", (0.46, 0.46, 0.03), (0, 0, 0.455))
    a.add(cushion((0.4, 0.4, 0.05), (0, 0, 0.49), round_=0.02, crown=0.3), "emerald")
    a.add(arc_wall(0.26, 0.23, 0.6, 0.84, math.pi / 2 - 0.8, math.pi / 2 + 0.8, segments=12), "teak")
    for sx in (-1, 1):
        a.add(cylinder(0.02, 0.4, (sx * 0.2, 0.18, 0.66), segments=8), "teak")


def sideboard(a):
    # Carved teak sideboard with bone-inlay style diamond pattern.
    cabinet(a, 1.6, 0.46, 0.85, body="teak", front="teak", columns=(("door",), ("door",), ("door",)),
            leg_h=0.12, legs="turned", leg_mat="teak", handle="knob", handle_mat="brass")
    for k in range(3):
        x = -1.6 / 3 + k * 1.6 / 3
        for i in range(3):
            for j in range(4):
                a.add(prism([(0, -0.05), (0.05, 0), (0, 0.05), (-0.05, 0)], 0.004, at=(x - 0.12 + i * 0.12, -0.25, 0.25 + j * 0.13), axis="Y"), "macrame")


def pendant_lamp(a):
    # Moroccan pierced brass lantern pendant.
    ceiling_cord(a, 1.0, 0.6, canopy="brass", cord="brass")
    a.add(lathe([(0.03, 0.0), (0.16, -0.12), (0.2, -0.3), (0.12, -0.45), (0.0, -0.5)], at=(0, 0, 0.6), segments=8), "lamp_glow")
    for k in range(8):
        ang = 2 * math.pi * k / 8 + math.pi / 8
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.03, s * 0.03, 0.6), (c * 0.165, s * 0.165, 0.48), (c * 0.205, s * 0.205, 0.3), (c * 0.125, s * 0.125, 0.15), (0, 0, 0.1)], 0.006, 4), "brass")
        for z in (0.36, 0.42, 0.24):
            a.add(sphere(0.012, (c * 0.2, s * 0.2, z), segments=6, rings=4), "brass")


def bed_double(a):
    # Canopy bed with draped macramé fabric and a jewel bedspread.
    w, l = 1.6, 2.05
    a.box("teak", (w + 0.1, l + 0.05, 0.25), (0, 0, 0.125), bevel=0.02)
    bed_linen(a, w, l, 0.48, duvet="emerald", sheet="macrame", pillows=("mustard", "plum"), throw="terracotta",
              extra_pillows=("teal", "rust"))
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.025, 2.0, (sx * (w / 2 + 0.05), sy * (l / 2 + 0.02), 1.0), segments=8), "teak")
    for sy in (-1, 1):
        a.add(cylinder(0.02, w + 0.1, (0, sy * (l / 2 + 0.02), 2.0), segments=8, axis="X"), "teak")
    for sx in (-1, 1):
        a.add(cylinder(0.02, l + 0.05, (sx * (w / 2 + 0.05), 0, 2.0), segments=8, axis="Y"), "teak")
        for sy in (-1, 1):
            for k in range(3):
                a.box("macrame", (0.012, 0.09, 1.65), (sx * (w / 2 + 0.05) - sx * (0.03 + k * 0.035), sy * (l / 2 + 0.02) - sy * 0.05, 1.17), rot=(0, 0, sx * sy * 0.5 + k * 0.15))
    for sy in (-1, 1):
        for k in range(9):
            a.box("macrame", (0.18, 0.012, 0.12 + 0.04 * (k % 2)), (-w / 2 + 0.1 + k * (w - 0.2) / 8, sy * (l / 2 + 0.03), 1.93 - 0.02 * (k % 2)))


def nightstand(a):
    # Carved octagonal side table with a brass tray top.
    a.add(lathe([(0.2, 0.0), (0.2, 0.05), (0.14, 0.1), (0.14, 0.45), (0.2, 0.5)], segments=8), "teak")
    for k in range(8):
        ang = 2 * math.pi * k / 8 + math.pi / 8
        a.add(prism([(-0.04, 0.0), (0.04, 0.0), (0.04, 0.2)] + [(math.cos(math.pi * t / 6) * 0.04, 0.2 + math.sin(math.pi * t / 6) * 0.04) for t in range(7)] + [(-0.04, 0.2)], 0.004, at=(math.cos(ang) * 0.13, math.sin(ang) * 0.13, 0.15), axis="Y", rot=(0, 0, ang + math.pi / 2)), "macrame")
    a.add(cylinder(0.23, 0.03, (0, 0, 0.515), segments=24), "brass")
    a.add(lathe([(0.03, 0.0), (0.05, 0.04), (0.03, 0.1), (0.04, 0.12)], at=(0.08, 0.0, 0.53), segments=12), "glass")


def wardrobe(a):
    # Painted mustard armoire with arched panels and brass hardware.
    w, d, h = 1.2, 0.6, 2.0
    leg_set(a, "teak", w, d, 0.12, style="turned", inset=0.06, thick=0.06)
    a.box("mustard", (w, d, h - 0.12), (0, 0, 0.12 + (h - 0.12) / 2), bevel=0.008)
    a.box("teak", (w + 0.05, d + 0.03, 0.05), (0, -0.01, h + 0.02))
    for sx in (-1, 1):
        x = sx * w / 4
        arch = [(0.22, 0.0), (0.22, 1.2)] + [(math.cos(math.pi * t / 12) * 0.22, 1.2 + math.sin(math.pi * t / 12) * 0.2) for t in range(13)] + [(-0.22, 1.2), (-0.22, 0.0)]
        a.add(prism(arch, 0.012, at=(x, -d / 2 - 0.006, 0.25), axis="Y"), "teal")
        a.add(sphere(0.02, (sx * 0.05, -d / 2 - 0.02, 1.05), segments=8, rings=5), "brass")


def dresser(a):
    # Patchwork drawer chest with each drawer front a different jewel colour.
    w, d, h = 1.0, 0.46, 0.95
    leg_set(a, "teak", w, d, 0.12, style="turned", inset=0.06, thick=0.05)
    a.box("teak", (w, d, h - 0.12), (0, 0, 0.12 + (h - 0.12) / 2), bevel=0.006)
    k = 0
    for row in range(4):
        z = 0.2 + row * 0.19
        for col in range(2):
            a.box(JEWELS[k % 6], (w / 2 - 0.04, 0.012, 0.16), ((col - 0.5) * w / 2, -d / 2 - 0.006, z))
            a.add(sphere(0.014, ((col - 0.5) * w / 2, -d / 2 - 0.018, z), segments=8, rings=5), "brass")
            k += 1


def desk(a):
    # Rattan-wrapped desk with a teak top and a hanging plant shelf.
    for sx in (-1, 1):
        a.add(lathe([(0.0, 0.0), (0.12, 0.0), (0.12, 0.72), (0.0, 0.72)], at=(sx * 0.5, 0, 0), segments=12, rot=(0, 0, 0)), "rattan")
        for k in range(7):
            a.add(torus(0.123, 0.005, at=(sx * 0.5, 0, 0.06 + k * 0.1), segments=12, minor_segments=3), "wicker")
    table_top(a, "teak", 1.3, 0.6, 0.76, t=0.04, shape="racetrack")
    start = len(a.parts)
    plant_in(a, "cactus", "terracotta", seed=131, pot_r=0.06, pot_h=0.09)
    _lift(a, start, -0.45, 0.15, 0.76)
    books(a, 0.35, 0.15, 0.76, 3, ("plum", "teal", "mustard"), h=0.22, t=0.035)


def desk_chair(a):
    # Round rattan bucket chair on a teak base.
    a.add(cylinder(0.25, 0.08, (0, 0, 0.04), segments=20), "teak")
    a.add(lathe([(0.2, 0.0), (0.28, 0.32)], at=(0, 0, 0.08), segments=24, cap_bottom=True, cap_top=False), "rattan")
    a.add(arc_wall(0.32, 0.28, 0.4, 0.82, -0.3, math.pi + 0.3, segments=20), "rattan")
    a.add(cylinder(0.26, 0.08, (0, 0, 0.44), segments=24, bevel=0.03), "plum")


MORE = {
    "sofa": [(sofa, "Floor lounge", "Floor mattress lounge with a bolster and jewel cushions."),
             (("v1", {"terracotta": "emerald", "emerald": "terracotta"}), "Boho sofa, emerald", "The velvet sofa in emerald.")],
    "armchair": [(armchair, "Hanging egg chair", "Rattan hanging chair on a black stand."),
                 (("v1", {"mustard": "plum", "emerald": "terracotta"}), "Peacock chair, plum", "The peacock chair with plum cushions.")],
    "coffee_table": [(coffee_table, "Inlay coffee table", "Low teak table with a diamond inlay top."),
                     (("v1", {"brass": "metal_black", "gold": "brass"}), "Tray table, black", "The tray table with a black tray.")],
    "side_table": [(side_table, "Leather pouf", "Terracotta stitched pouf."),
                   (("v2", {"terracotta": "plum"}), "Pouf, plum", "Plum stitched pouf.")],
    "tv_unit": [(tv_unit, "Arched teal cabinet", "Teal cabinet with mustard arch doors."),
                (("v2", {"teal": "plum", "mustard": "terracotta"}), "Arched cabinet, plum", "Plum cabinet with terracotta arches.")],
    "bookshelf": [(bookshelf, "Arched bookcase", "Arched teak bookcase with books, a basket and a plant."),
                  (("v1", {"rattan": "teak"}), "Etagere, teak", "The étagère in teak.")],
    "floor_lamp": [(floor_lamp, "Tiered lantern lamp", "Paper and bamboo tiered lantern."),
                   (("v1", {"rattan": "wicker"}), "Ball lamp, dark wicker", "The ball lamp in dark wicker.")],
    "table_lamp": [(table_lamp, "Fringed gourd lamp", "Terracotta gourd lamp with a fringed shade."),
                   (("v2", {"mustard": "emerald", "terracotta": "macrame"}), "Fringed lamp, emerald", "Emerald fringed lamp on a pale gourd.")],
    "rug": [(rug_, "Round jute rug", "Round jute rug with a jewel border."),
            (("v1", {"rust": "teal", "plum": "emerald"}), "Kilim rug, teal", "The kilim in teal.")],
    "wall_art": [(wall_art, "Wall baskets", "Five woven wall plates."),
                 (("v1", {"terracotta": "emerald", "mustard": "plum"}), "Macrame hanging, jewel beads", "The hanging with other beads.")],
    "plant": [(plant, "Macrame hanger", "Hanging macramé planter with a trailing pothos."),
              (("v1", {"macrame": "plum"}), "Palm, plum wrap", "The palm with a plum wrap.")],
    "dining_table": [(dining_table, "Carved leg table", "Teak table on carved legs with a runner."),
                     (("v1", {"teak": "wood_dark"}), "Pedestal table, dark", "The pedestal table in dark wood.")],
    "dining_chair": [(dining_chair, "Woven seat chair", "Teak chair with a woven seat and an emerald cushion."),
                     (("v1", {"emerald": "mustard"}), "Loop chair, mustard", "The loop chair with a mustard cushion.")],
    "sideboard": [(sideboard, "Inlay sideboard", "Teak sideboard with diamond inlay doors."),
                  (("v1", {"teal": "plum"}), "Mosaic sideboard, plum", "The mosaic sideboard on plum.")],
    "pendant_lamp": [(pendant_lamp, "Moroccan lantern pendant", "Pierced brass lantern pendant."),
                     (("v1", {"rattan": "wicker"}), "Bell pendant, dark", "The woven bell in dark wicker.")],
    "bed_double": [(bed_double, "Canopy bed", "Teak canopy bed with draped fabric."),
                   (("v1", {"mustard": "emerald", "plum": "mustard"}), "Arch bed, emerald", "The arch bed with emerald bedding.")],
    "nightstand": [(nightstand, "Octagon side table", "Carved octagonal table with a brass tray."),
                   (("v1", {"brass": "metal_black"}), "Drum bedside, black lantern", "The drum bedside with a black lantern.")],
    "wardrobe": [(wardrobe, "Mustard arch armoire", "Mustard armoire with teal arch panels."),
                 (("v2", {"mustard": "teal", "teal": "mustard"}), "Arch armoire, teal", "Teal armoire with mustard arches.")],
    "dresser": [(dresser, "Patchwork chest", "Chest with jewel-coloured drawer fronts."),
                (("v1", {"teal": "plum"}), "Painted dresser, plum", "The painted dresser in plum.")],
    "desk": [(desk, "Rattan drum desk", "Teak top on rattan drum legs with a cactus."),
             (("v1", {"teak": "wood_dark"}), "Boho desk, dark", "The boho desk in dark wood.")],
    "desk_chair": [(desk_chair, "Rattan bucket chair", "Round rattan bucket chair with a plum seat."),
                   (("v1", {"emerald": "terracotta"}), "Cane chair, terracotta", "The cane chair with a terracotta pad.")],
}
