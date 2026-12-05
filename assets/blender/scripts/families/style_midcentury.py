"""Style library 3: mid-century modern. Walnut and teak, tapered splayed legs, organic curves,
mustard, teal and burnt orange with brass."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, rng
from parts import cabinet, leg_set, shade, upholstered_seat, bed_linen, table_top
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "mid_century", "midcentury"


def _splay_legs(a, mat, w, d, h, inset=0.08, splay=0.05, r=0.02):
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - inset), sy * (d / 2 - inset)
            a.add(cylinder(r * 0.6, h, (x + sx * splay / 2, y + sy * splay / 2, h / 2), r2=r, segments=10,
                           rot=(-sy * math.atan2(splay, h), sx * math.atan2(splay, h), 0)), mat)


def _shell(a, mat, z, w=0.46, d=0.44, back_h=0.36):
    """Moulded one-piece seat shell: seat dish plus a curved back, as one colour."""
    seat = cushion((w, d, 0.04), (0, -0.02, z), round_=0.02, crown=0.4)
    a.add(seat, mat)
    pts = [(math.cos(t) * w / 2, math.sin(t) * 0.1) for t in [math.pi * k / 16 for k in range(17)]]
    ring = []
    for k in range(9):
        hh = back_h * k / 8
        spread = 1.0 + 0.12 * math.sin(math.pi * k / 8)
        ring.append([(x * spread, d / 2 - 0.06 + y + 0.05 * (k / 8) ** 2, z + 0.02 + hh) for x, y in pts])
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in row] for row in ring]
    for i in range(8):
        for j in range(16):
            bm.faces.new((vs[i][j], vs[i][j + 1], vs[i + 1][j + 1], vs[i + 1][j]))
    bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=0.012)
    a.add(bm, mat)


def sofa(a):
    # Mustard sofa on a walnut plinth frame with tapered legs, tight buttoned back, bolster arms.
    w, d = 2.1, 0.86
    _splay_legs(a, "wood_walnut", w, d, 0.2, inset=0.1, splay=0.04)
    a.box("wood_walnut", (w, d, 0.06), (0, 0, 0.23), bevel=0.01)
    a.box("mustard", (w - 0.04, d - 0.04, 0.12), (0, 0, 0.32), bevel=0.03)
    for k in range(3):
        a.add(cushion((0.62, 0.62, 0.13), (-0.65 + k * 0.65, -0.1, 0.44), round_=0.04, crown=0.15), "mustard")
    a.add(cushion((w - 0.2, 0.18, 0.4), (0, d / 2 - 0.09, 0.58), round_=0.05, crown=0.08, rot=(-0.1, 0, 0)), "mustard")
    for k in range(5):
        a.add(sphere(0.012, (-0.8 + k * 0.4, d / 2 - 0.19, 0.62), segments=6, rings=4), "wood_walnut")
    for sx in (-1, 1):
        a.add(cylinder(0.11, d - 0.06, (sx * (w / 2 - 0.1), 0, 0.5), segments=16, axis="Y", bevel=0.03), "mustard")
    a.add(cushion((0.42, 0.13, 0.42), (-0.6, d / 2 - 0.3, 0.66), round_=0.06, crown=0.35, rot=(-0.3, 0, 0.15)), "teal")
    a.add(cushion((0.42, 0.13, 0.42), (0.6, d / 2 - 0.3, 0.66), round_=0.06, crown=0.35, rot=(-0.3, 0, -0.1)), "burnt_orange")


def armchair(a):
    # Lounge chair with matching ottoman: walnut shell, dark leather cushions, five-star swivel base.
    for k in range(5):
        ang = 2 * math.pi * k / 5 + math.pi / 2
        a.add(tube([(0, 0.08, 0.2), (math.cos(ang) * 0.36, 0.08 + math.sin(ang) * 0.36, 0.03)], 0.014, 6), "metal_black")
    a.add(cylinder(0.04, 0.16, (0, 0.08, 0.26), segments=12), "metal_black")
    a.box("wood_walnut", (0.78, 0.7, 0.04), (0, 0.08, 0.36), rot=(0.1, 0, 0), bevel=0.02)
    a.add(cushion((0.62, 0.6, 0.12), (0, 0.04, 0.43), round_=0.05, crown=0.3, rot=(0.1, 0, 0)), "leather_dark")
    a.box("wood_walnut", (0.76, 0.04, 0.55), (0, 0.42, 0.66), rot=(-0.35, 0, 0), bevel=0.02)
    a.add(cushion((0.6, 0.12, 0.5), (0, 0.36, 0.67), round_=0.05, crown=0.3, rot=(-0.35, 0, 0)), "leather_dark")
    a.add(cushion((0.5, 0.1, 0.2), (0, 0.5, 1.0), round_=0.04, crown=0.3, rot=(-0.4, 0, 0)), "leather_dark")
    a.box("wood_walnut", (0.52, 0.035, 0.24), (0, 0.55, 1.0), rot=(-0.4, 0, 0), bevel=0.015)
    for sx in (-1, 1):
        a.box("wood_walnut", (0.08, 0.5, 0.035), (sx * 0.38, 0.06, 0.6), bevel=0.012)
        a.add(cushion((0.1, 0.46, 0.05), (sx * 0.38, 0.06, 0.635), round_=0.02, crown=0.2), "leather_dark")
        a.box("metal_black", (0.02, 0.04, 0.24), (sx * 0.38, 0.22, 0.48))
    # Ottoman in front.
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        a.add(tube([(0, -0.62, 0.15), (math.cos(ang) * 0.26, -0.62 + math.sin(ang) * 0.26, 0.02)], 0.012, 6), "metal_black")
    a.box("wood_walnut", (0.56, 0.44, 0.035), (0, -0.62, 0.22), bevel=0.015)
    a.add(cushion((0.52, 0.42, 0.12), (0, -0.62, 0.29), round_=0.05, crown=0.3), "leather_dark")


def coffee_table(a):
    # Walnut surfboard coffee table on splayed tapered legs.
    pts = []
    for k in range(40):
        t = 2 * math.pi * k / 40
        pts.append((0.7 * math.cos(t), 0.3 * math.sin(t) * (1.0 - 0.15 * math.cos(t))))
    a.add(prism(pts, 0.03, at=(0, 0, 0.385), axis="Z"), "wood_walnut")
    _splay_legs(a, "wood_walnut", 0.9, 0.36, 0.37, inset=0.04, splay=0.08)
    a.add(lathe([(0.03, 0.0), (0.08, 0.05), (0.04, 0.16), (0.02, 0.2)], at=(-0.3, 0.02, 0.4), segments=14), "burnt_orange")
    a.box("teal", (0.26, 0.2, 0.02), (0.2, 0.0, 0.41), rot=(0, 0, -0.2), bevel=0.003)
    a.add(cylinder(0.09, 0.012, (0.25, -0.02, 0.427), segments=20), "charcoal")


def side_table(a):
    # Round walnut top on three brass hairpin legs, a little lower shelf.
    a.add(cylinder(0.24, 0.025, (0, 0, 0.5375), segments=32, bevel=0.006), "wood_walnut")
    a.add(cylinder(0.17, 0.016, (0, 0, 0.2), segments=28), "wood_walnut")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.2 - s * 0.03, s * 0.2 + c * 0.03, 0.525), (c * 0.22, s * 0.22, 0.01), (c * 0.2 + s * 0.03, s * 0.2 - c * 0.03, 0.525)], 0.006, 6), "brass")
    a.add(lathe([(0.04, 0.0), (0.05, 0.08), (0.03, 0.12)], at=(0.05, 0.0, 0.55), segments=14), "teal")


def tv_unit(a):
    # Long walnut credenza: two sliding teal doors with circular pulls and a slatted centre, splayed legs.
    w, d, h = 1.9, 0.45, 0.62
    _splay_legs(a, "wood_walnut", w, d, 0.2, inset=0.12, splay=0.04)
    a.box("wood_walnut", (w, d, h - 0.2), (0, 0, 0.2 + (h - 0.2) / 2), bevel=0.006)
    for sx in (-1, 1):
        a.box("teal", (0.6, 0.016, h - 0.26), (sx * 0.6, -d / 2 - 0.008, 0.2 + (h - 0.2) / 2))
        a.add(torus(0.03, 0.006, at=(sx * 0.4, -d / 2 - 0.018, 0.42), segments=14, minor_segments=4, rot=(math.pi / 2, 0, 0)), "brass")
    for k in range(14):
        a.box("wood_dark", (0.025, 0.014, h - 0.26), (-0.27 + k * 0.042, -d / 2 - 0.007, 0.2 + (h - 0.2) / 2))
    a.box("charcoal", (0.4, 0.34, 0.06), (0.4, 0.0, h + 0.03), bevel=0.006)
    a.add(cylinder(0.15, 0.004, (0.38, 0.0, h + 0.062), segments=24), "charcoal")
    a.add(lathe([(0.05, 0.0), (0.09, 0.12), (0.05, 0.25), (0.03, 0.3)], at=(-0.6, 0.05, h), segments=16), "mustard")


def bookshelf(a):
    # Walnut wall unit on a ladder frame: open shelves with books, a mustard drop-front cabinet, ceramics.
    w, d, h = 1.0, 0.36, 1.9
    for sx in (-1, 1):
        a.box("wood_walnut", (0.03, 0.03, h), (sx * (w / 2 - 0.015), 0.14, h / 2))
        a.box("wood_walnut", (0.03, 0.03, h), (sx * (w / 2 - 0.015), -0.14, h / 2))
        for z in (0.3, 0.9, 1.5):
            a.box("wood_walnut", (0.03, 0.28, 0.02), (sx * (w / 2 - 0.015), 0, z))
    for z in (0.15, 0.75, 1.35, 1.85):
        a.box("wood_walnut", (w - 0.04, d - 0.04, 0.022), (0, 0, z), bevel=0.004)
    a.box("wood_walnut", (w - 0.06, d - 0.06, 0.4), (0, 0, 0.98), bevel=0.004)
    a.box("mustard", (w - 0.08, 0.014, 0.36), (0, -d / 2 + 0.02, 0.98))
    a.add(torus(0.025, 0.005, at=(0, -d / 2 + 0.01, 1.1), segments=12, minor_segments=4, rot=(math.pi / 2, 0, 0)), "brass")
    books(a, -0.42, 0.0, 0.161, 8, ("teal", "burnt_orange", "mustard", "cream", "wood_dark"), h=0.26)
    books(a, 0.1, 0.0, 1.361, 6, ("cream", "teal", "burnt_orange"), h=0.24)
    a.add(lathe([(0.05, 0.0), (0.09, 0.1), (0.05, 0.22), (0.03, 0.26)], at=(0.3, 0.0, 0.161), segments=16), "teal")
    a.add(lathe([(0.04, 0.0), (0.07, 0.05), (0.03, 0.12), (0.035, 0.14)], at=(-0.3, 0.0, 1.361), segments=14), "burnt_orange")
    a.add(sphere(0.06, (0.3, 0.0, 0.83), segments=12, rings=8), "brass")


def floor_lamp(a):
    # Three-arm brass floor lamp with cone shades in teal, mustard and orange on a tripod.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(math.cos(ang) * 0.26, math.sin(ang) * 0.26, 0.0), (0, 0, 0.35)], 0.012, 6), "wood_walnut")
    a.add(cylinder(0.012, 1.1, (0, 0, 0.9), segments=8), "brass")
    for k, mat in enumerate(("teal", "mustard", "burnt_orange")):
        ang = 2 * math.pi * k / 3 + 0.3
        c, s = math.cos(ang), math.sin(ang)
        z = 1.3 + k * 0.12
        a.add(tube([(0, 0, z), (c * 0.3, s * 0.3, z + 0.15)], 0.006, 6), "brass")
        a.add(lathe([(0.02, 0.0), (0.11, -0.16), (0.1, -0.165), (0.015, -0.005)], at=(c * 0.3, s * 0.3, z + 0.15), segments=18), mat)


def table_lamp(a):
    # Mushroom lamp: orange glossy dome on a white ceramic stem.
    a.add(lathe([(0.09, 0.0), (0.06, 0.04), (0.035, 0.12), (0.035, 0.24)], segments=20), "ceramic_white")
    shade(a, "burnt_orange", 0.18, 0.0, 0.14, 0.24, style="dome")


def rug_(a):
    # Cream rug with mid-century circles and arcs in mustard, teal and orange.
    rug(a, 2.4, 1.7, "cream", border="wood_walnut")
    for x, y, r, mat in ((-0.7, 0.2, 0.28, "mustard"), (-0.1, -0.3, 0.22, "teal"), (0.6, 0.25, 0.32, "burnt_orange"), (0.35, -0.4, 0.14, "mustard"), (-0.45, -0.45, 0.12, "burnt_orange")):
        a.add(cylinder(r, 0.003, (x, y, 0.0135), segments=28), mat)
        a.add(torus(r * 0.6, 0.012, at=(x, y, 0.016), segments=24, minor_segments=3), "cream")


def wall_art(a):
    # Abstract print of circles and half-moons in a walnut frame.
    y = framed(a, 0.7, 0.9, "wood_walnut", "cream", frame_w=0.035)
    a.add(cylinder(0.14, 0.004, (-0.08, y, 0.6), segments=28, axis="Y"), "mustard")
    a.add(prism([(math.cos(t) * 0.16, math.sin(t) * 0.16) for t in [math.pi * k / 14 for k in range(15)]], 0.004, at=(0.1, y - 0.002, 0.3), axis="Y"), "teal")
    a.add(prism([(math.cos(t) * 0.1, -math.sin(t) * 0.1) for t in [math.pi * k / 12 for k in range(13)]], 0.004, at=(0.12, y - 0.002, 0.72), axis="Y"), "burnt_orange")
    a.box("charcoal", (0.4, 0.004, 0.012), (0.0, y - 0.003, 0.45))


def plant(a):
    # Monstera in a tapered white pot on a walnut tripod plant stand.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(math.cos(ang) * 0.22, math.sin(ang) * 0.22, 0.0), (math.cos(ang) * 0.15, math.sin(ang) * 0.15, 0.3)], 0.014, 6), "wood_walnut")
    a.add(torus(0.15, 0.012, at=(0, 0, 0.3), segments=20, minor_segments=4), "wood_walnut")
    start = len(a.parts)
    plant_in(a, "monstera", "ceramic_white", seed=73, scale=1.1, pot_shape="taper", pot_r=0.17, pot_h=0.28)
    for bm, _ in a.parts[start:]:
        for v in bm.verts:
            v.co.z += 0.29


def dining_table(a):
    # Walnut racetrack table with a slim apron on splayed tapered legs.
    table_top(a, "wood_walnut", 1.9, 0.95, 0.75, t=0.03, shape="racetrack")
    a.add(prism(rounded_rect(1.6, 0.7, 0.3, 6), 0.06, at=(0, 0, 0.69), axis="Z"), "wood_walnut")
    _splay_legs(a, "wood_walnut", 1.5, 0.75, 0.72, inset=0.05, splay=0.07, r=0.025)
    a.add(lathe([(0.03, 0.0), (0.1, 0.03), (0.13, 0.06)], at=(0, 0, 0.75), segments=20, cap_top=False), "teal")


def dining_chair(a):
    # Moulded mustard shell chair on walnut dowel legs with black wire braces.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(tube([(sx * 0.21, sy * 0.21, 0.0), (sx * 0.13, sy * 0.12, 0.42)], 0.014, 8), "wood_walnut")
    for sy in (-1, 1):
        a.add(tube([(-0.17, sy * 0.17, 0.2), (0.17, sy * 0.17, 0.2)], 0.004, 4), "metal_black")
    a.add(tube([(-0.17, -0.17, 0.2), (0.17, 0.17, 0.2)], 0.004, 4), "metal_black")
    _shell(a, "mustard", 0.44)


def sideboard(a):
    # Walnut sideboard with burnt orange drawers between two doors, long brass pulls.
    cabinet(a, 1.6, 0.46, 0.78, body="wood_walnut", front="wood_walnut", columns=(("door",), ("drawer", "drawer", "drawer"), ("door",)),
            leg_h=0.2, legs="tapered", leg_mat="wood_walnut", handle="bar", handle_mat="brass")
    for k in range(3):
        a.box("burnt_orange", (0.5, 0.004, 0.16), (0, -0.247, 0.33 + k * 0.183))
    a.add(sphere(0.09, (0.5, 0.0, 0.88), scale=(1, 1, 1.2), segments=14, rings=10), "teal")
    a.add(lathe([(0.02, 0.0), (0.12, 0.02), (0.13, 0.04)], at=(-0.45, 0.0, 0.78), segments=18, cap_top=False), "brass")


def pendant_lamp(a):
    # Sputnik chandelier: brass ball with rods ending in small glowing bulbs.
    ceiling_cord(a, 1.0, 0.6, canopy="brass", cord="brass")
    a.add(sphere(0.07, (0, 0, 0.5), segments=14, rings=10), "brass")
    rr = rng(9)
    dirs = []
    golden = math.pi * (3 - math.sqrt(5))
    for k in range(18):
        zz = 1 - 2 * (k + 0.5) / 18
        rad = math.sqrt(1 - zz * zz)
        dirs.append((math.cos(golden * k) * rad, math.sin(golden * k) * rad, zz))
    for dx, dy, dz in dirs:
        tip = (dx * 0.42, dy * 0.42, 0.5 + dz * 0.42)
        a.add(tube([(dx * 0.06, dy * 0.06, 0.5 + dz * 0.06), tip], 0.005, 4), "brass")
        a.add(sphere(0.028, tip, segments=8, rings=5), "lamp_glow")


def bed_double(a):
    # Low walnut platform bed with a wide headboard that runs into two floating side shelves; teal duvet.
    w, l = 1.6, 2.05
    _splay_legs(a, "wood_walnut", w, l, 0.18, inset=0.1, splay=0.03)
    a.box("wood_walnut", (w + 0.06, l, 0.14), (0, 0, 0.25), bevel=0.012)
    bed_linen(a, w, l, 0.52, duvet="teal", sheet="cream", pillows=("cream", "cream"), throw="mustard", extra_pillows=("burnt_orange",))
    a.box("wood_walnut", (w + 1.1, 0.05, 0.55), (0, l / 2 + 0.03, 0.57), bevel=0.012)
    for sx in (-1, 1):
        a.box("wood_walnut", (0.45, 0.38, 0.04), (sx * (w / 2 + 0.3), l / 2 - 0.17, 0.5), bevel=0.008)
        a.box("burnt_orange", (0.4, 0.016, 0.1), (sx * (w / 2 + 0.3), l / 2 - 0.36, 0.43))
        a.box("wood_walnut", (0.45, 0.38, 0.016), (sx * (w / 2 + 0.3), l / 2 - 0.17, 0.38))
    a.add(cushion((w - 0.1, 0.12, 0.35), (0, l / 2 - 0.04, 0.72), round_=0.05, crown=0.1), "cream")


def nightstand(a):
    # Walnut nightstand with an orange drawer and an open cubby, on splayed legs; mushroom lamp.
    _splay_legs(a, "wood_walnut", 0.48, 0.38, 0.22, inset=0.06, splay=0.04)
    a.box("wood_walnut", (0.5, 0.4, 0.3), (0, 0, 0.37), bevel=0.006)
    a.box("burnt_orange", (0.44, 0.012, 0.11), (0, -0.206, 0.45))
    a.add(torus(0.02, 0.004, at=(0, -0.214, 0.45), segments=10, minor_segments=3, rot=(math.pi / 2, 0, 0)), "brass")
    a.box("wood_dark", (0.44, 0.34, 0.14), (0, 0.01, 0.3))
    a.add(lathe([(0.05, 0.0), (0.03, 0.03), (0.02, 0.12)], at=(0.1, 0.05, 0.52), segments=14), "ceramic_white")
    shade(a, "mustard", 0.1, 0.0, 0.08, 0.64, style="dome")


def wardrobe(a):
    # Walnut wardrobe with two doors, long vertical brass pulls and splayed legs.
    cabinet(a, 1.2, 0.58, 1.95, body="wood_walnut", front="wood_walnut", columns=(("door",), ("door",)),
            leg_h=0.2, legs="tapered", leg_mat="wood_walnut", handle="bar", handle_mat="brass")
    a.box("wood_dark", (0.004, 0.004, 1.6), (0, -0.3, 1.07))


def dresser(a):
    # Low walnut dresser: six drawers with sculpted pulls, splayed legs; a teal vase and a record.
    cabinet(a, 1.5, 0.46, 0.8, body="wood_walnut", front="wood_walnut", columns=(("drawer", "drawer", "drawer"), ("drawer", "drawer", "drawer")),
            leg_h=0.2, legs="tapered", leg_mat="wood_walnut", handle="cutout")
    a.add(lathe([(0.04, 0.0), (0.07, 0.12), (0.03, 0.24), (0.04, 0.27)], at=(0.5, 0.0, 0.8), segments=16), "teal")
    a.box("charcoal", (0.31, 0.31, 0.006), (-0.4, 0.02, 0.803), rot=(0, 0, 0.2))


def desk(a):
    # Walnut desk with a floating drawer pod and splayed legs; a brass lamp.
    a.box("wood_walnut", (1.3, 0.62, 0.03), (0, 0, 0.745), bevel=0.008)
    _splay_legs(a, "wood_walnut", 1.3, 0.62, 0.73, inset=0.06, splay=0.06)
    a.box("wood_walnut", (0.45, 0.48, 0.12), (0.35, 0.0, 0.67), bevel=0.006)
    for k in range(2):
        a.box("mustard", (0.42, 0.012, 0.05), (0.35, -0.246, 0.7 - k * 0.058))
    a.add(cylinder(0.07, 0.015, (-0.45, 0.15, 0.7675), segments=16), "brass")
    a.add(tube([(-0.45, 0.15, 0.77), (-0.45, 0.15, 1.0), (-0.32, 0.05, 1.08)], 0.008, 6), "brass")
    a.add(lathe([(0.02, 0.0), (0.08, -0.1), (0.075, -0.105), (0.015, -0.005)], at=(-0.3, 0.03, 1.09), segments=16), "teal")


def desk_chair(a):
    # Teal moulded shell on a black five-star swivel base.
    for k in range(5):
        ang = 2 * math.pi * k / 5 + math.pi / 2
        a.add(tube([(0, 0, 0.1), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.03)], 0.013, 6), "metal_black")
        a.add(sphere(0.022, (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.022), segments=8, rings=5), "rubber")
    a.add(cylinder(0.025, 0.3, (0, 0, 0.25), segments=10), "metal_black")
    _shell(a, "teal", 0.44)


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Mid-century sofa", "Mustard sofa on a walnut frame with tapered legs, bolster arms and buttoned back."),
    item("armchair", armchair, "Lounge chair and ottoman", "Walnut-shell lounge chair with dark leather cushions and its ottoman on swivel bases."),
    item("coffee_table", coffee_table, "Surfboard coffee table", "Walnut surfboard table on splayed legs with a vase, a book and a record."),
    item("side_table", side_table, "Hairpin side table", "Round walnut side table on brass hairpin legs."),
    item("tv_unit", tv_unit, "Walnut credenza", "Long walnut credenza with teal sliding doors, a slatted centre and a record player."),
    item("bookshelf", bookshelf, "Walnut wall unit", "Ladder-frame walnut unit with a mustard drop-front, books and ceramics."),
    item("floor_lamp", floor_lamp, "Three-cone floor lamp", "Brass floor lamp with teal, mustard and orange cone shades on a walnut tripod."),
    item("table_lamp", table_lamp, "Mushroom lamp", "Orange dome mushroom lamp on a white ceramic stem."),
    item("rug", rug_, "Circles rug", "Cream rug with circles in mustard, teal and orange."),
    item("wall_art", wall_art, "Abstract circles print", "Circles and half-moons print in a walnut frame."),
    item("plant", plant, "Monstera on a stand", "Monstera in a white pot on a walnut tripod plant stand."),
    item("dining_table", dining_table, "Walnut racetrack table", "Racetrack walnut dining table on splayed legs with a teal bowl."),
    item("dining_chair", dining_chair, "Shell dining chair", "Mustard moulded shell chair on walnut dowel legs with wire braces."),
    item("sideboard", sideboard, "Walnut sideboard", "Walnut sideboard with orange drawer fronts and brass pulls."),
    item("pendant_lamp", pendant_lamp, "Sputnik chandelier", "Brass sputnik chandelier with glowing bulb tips."),
    item("bed_double", bed_double, "Walnut platform bed", "Low walnut bed with a wide headboard and built-in side shelves, teal duvet."),
    item("nightstand", nightstand, "Mid-century nightstand", "Walnut nightstand with an orange drawer, cubby and mushroom lamp."),
    item("wardrobe", wardrobe, "Walnut wardrobe", "Walnut two-door wardrobe with brass bar pulls on tapered legs."),
    item("dresser", dresser, "Walnut lowboy", "Six-drawer walnut lowboy with a teal vase and a record."),
    item("desk", desk, "Walnut desk", "Walnut desk with a floating mustard drawer pod and a brass lamp."),
    item("desk_chair", desk_chair, "Shell swivel chair", "Teal moulded shell on a five-star swivel base."),
])

from families.style_common import attach  # noqa: E402
from families.style_midcentury_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
