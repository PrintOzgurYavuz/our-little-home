"""Style library 4: industrial. Black steel and raw metal, reclaimed wood, concrete,
cognac leather, exposed bulbs and pipes."""

import math

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, rng
from parts import cabinet, upholstered_seat, bed_linen
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books


STYLE, SUFFIX = "industrial", "industrial"


def _planks(a, w, d, t, z, n, mat="reclaimed", along="X"):
    """A top made of n planks with small gaps, a few nail heads."""
    for k in range(n):
        if along == "X":
            pw = d / n
            a.box(mat, (w, pw - 0.004, t), (0, -d / 2 + pw * (k + 0.5), z), bevel=0.003)
        else:
            pw = w / n
            a.box(mat, (pw - 0.004, d, t), (-w / 2 + pw * (k + 0.5), 0, z), bevel=0.003)


def _pipe(a, pts, r=0.016):
    a.add(tube(pts, r, 8), "metal_black")
    for p in (pts[0], pts[-1]):
        a.add(cylinder(r * 2.2, 0.01, p, segments=10), "metal_black")


def _bulb(a, x, y, z, r=0.04):
    a.add(cylinder(r * 0.4, 0.04, (x, y, z + 0.02), segments=10), "brass")
    a.add(sphere(r, (x, y, z - r * 0.9), scale=(1, 1, 1.35), segments=12, rings=8), "lamp_glow")


def _wheel(a, x, y, r=0.06):
    a.add(cylinder(r, 0.03, (x, y, r), segments=16, axis="X"), "metal_black")
    a.add(cylinder(r * 0.4, 0.034, (x, y, r), segments=10, axis="X"), "steel_raw")
    a.box("metal_black", (0.04, 0.03, 0.05), (x, y, 2 * r + 0.02))


def sofa(a):
    # Cognac leather sofa with deep channel back on a black steel frame.
    w, d = 2.1, 0.92
    for sx in (-1, 1):
        a.box("metal_black", (0.03, d, 0.03), (sx * (w / 2 - 0.05), 0, 0.015))
        for sy in (-1, 1):
            a.box("metal_black", (0.03, 0.03, 0.18), (sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), 0.09))
    a.box("metal_black", (w - 0.1, 0.03, 0.03), (0, d / 2 - 0.05, 0.165))
    upholstered_seat(a, w, d, 0.84, seat_h=0.46, arm="track", arm_w=0.16, arm_h=0.62, back="channel", seats=2,
                     fabric="cognac", legs="none", leg_h=0.16, back_round=0.03,
                     pillows=[("warm_grey", -0.6, 0.1)])
    a.box("charcoal", (0.5, 0.6, 0.02), (0.55, 0.0, 0.66), rot=(0.1, 0.1, 0.2), bevel=0.008)


def armchair(a):
    # Leather sling chair: black steel tube frame with a cognac leather seat and back.
    for sx in (-1, 1):
        x = sx * 0.34
        a.add(tube([(x, -0.38, 0.0), (x, -0.36, 0.62), (x, 0.32, 0.62), (x, 0.36, 0.0)], 0.016, 8), "metal_black")
        a.add(tube([(x, 0.3, 0.3), (x, 0.42, 0.85)], 0.016, 8), "metal_black")
    a.add(cylinder(0.016, 0.68, (0, -0.36, 0.25), segments=8, axis="X"), "metal_black")
    seat = [(-0.36, 0.42), (-0.1, 0.33), (0.25, 0.31), (0.3, 0.33), (0.25, 0.34), (-0.1, 0.35), (-0.36, 0.44)]
    a.add(prism(seat, 0.64, axis="X"), "cognac")
    a.box("cognac", (0.64, 0.025, 0.55), (0, 0.35, 0.6), rot=(-0.25, 0, 0), bevel=0.01)
    for sx in (-1, 1):
        for z in (0.36, 0.78):
            a.add(cylinder(0.012, 0.012, (sx * 0.3, 0.35 + (z - 0.6) * 0.25, z), segments=8, axis="Y"), "brass")
    a.add(cushion((0.4, 0.12, 0.3), (0, 0.24, 0.56), round_=0.05, crown=0.3, rot=(-0.3, 0, 0)), "warm_grey")


def coffee_table(a):
    # Factory cart coffee table: reclaimed plank top on a black steel frame with cast-iron wheels.
    w, d = 1.2, 0.7
    for sx in (-1, 1):
        for sy in (-1, 1):
            _wheel(a, sx * (w / 2 - 0.1), sy * (d / 2 - 0.08))
    a.box("metal_black", (w, d, 0.03), (0, 0, 0.19))
    _planks(a, w - 0.02, d - 0.02, 0.05, 0.23, 6)
    for sx in (-1, 1):
        a.box("metal_black", (0.03, d, 0.1), (sx * (w / 2 - 0.015), 0, 0.23))
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(sphere(0.008, (sx * (w / 2 - 0.03), sy * (d / 2 - 0.04), 0.258), segments=6, rings=4), "steel_raw")
    books(a, -0.3, 0.0, 0.255, 3, ("charcoal", "cognac", "warm_grey"), h=0.04, t=0.18)
    a.add(cylinder(0.05, 0.12, (0.3, 0.05, 0.315), segments=14), "concrete")


def side_table(a):
    # Old oil drum side table: ribbed rust-red steel drum with a reclaimed wood lid.
    a.add(cylinder(0.22, 0.5, (0, 0, 0.25), segments=28), "rust")
    for z in (0.12, 0.38):
        a.add(torus(0.222, 0.01, at=(0, 0, z), segments=28, minor_segments=4), "rust")
    a.add(torus(0.215, 0.012, at=(0, 0, 0.5), segments=28, minor_segments=4), "steel_raw")
    a.add(cylinder(0.24, 0.04, (0, 0, 0.52), segments=28), "reclaimed")
    a.add(cylinder(0.04, 0.12, (0.08, 0.05, 0.6), segments=12), "glass")


def tv_unit(a):
    # Reclaimed-wood TV console on a black steel frame, two wire-mesh doors and an open middle.
    w, d, h = 1.8, 0.45, 0.6
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.03, 0.03, h), (sx * (w / 2 - 0.015), sy * (d / 2 - 0.015), h / 2))
    for z in (0.08, h - 0.02):
        _planks(a, w, d, 0.04, z, 3)
    a.box("reclaimed", (w - 0.06, d - 0.06, 0.03), (0, 0, 0.33))
    for sx in (-1, 1):
        x = sx * 0.6
        a.box("metal_black", (0.55, 0.02, 0.44), (x, -d / 2, 0.34))
        a.box("reclaimed", (0.5, 0.01, 0.4), (x, -d / 2 + 0.03, 0.34))
        for k in range(7):
            a.box("metal_black", (0.005, 0.006, 0.4), (x - 0.24 + k * 0.08, -d / 2 - 0.012, 0.34))
        for k in range(5):
            a.box("metal_black", (0.5, 0.006, 0.005), (x, -d / 2 - 0.012, 0.16 + k * 0.09))
    books(a, -0.2, 0.0, 0.345, 6, ("charcoal", "cognac", "warm_grey"), h=0.22)
    a.add(cylinder(0.06, 0.18, (0.5, 0.05, h + 0.11), segments=14), "concrete")


def bookshelf(a):
    # Black pipe shelving with flanges and five reclaimed plank shelves.
    w, d, h = 1.1, 0.32, 1.9
    zs = [0.1, 0.5, 0.9, 1.3, 1.7]
    for sx in (-1, 1):
        for sy in (-1, 1):
            _pipe(a, [(sx * (w / 2 - 0.08), sy * (d / 2 - 0.06), 0.0), (sx * (w / 2 - 0.08), sy * (d / 2 - 0.06), h)])
    for z in zs:
        _planks(a, w, d, 0.035, z, 2)
    books(a, -0.45, 0.0, 0.1175, 9, ("charcoal", "cognac", "warm_grey", "cream", "rust"), h=0.26)
    books(a, 0.1, 0.0, 0.9175, 6, ("cream", "charcoal", "cognac"), h=0.24)
    a.add(lathe([(0.0, 0.0), (0.12, 0.0), (0.13, 0.14), (0.12, 0.14), (0.11, 0.01), (0.0, 0.01)], at=(-0.25, 0.0, 0.5175), segments=8), "steel_raw")
    a.add(cylinder(0.07, 0.12, (0.3, 0.0, 1.3775), segments=14), "concrete")
    a.add(sphere(0.07, (0.3, 0.0, 1.47), segments=10, rings=6), "leaf")
    _bulb(a, -0.3, 0.0, 1.95)


def floor_lamp(a):
    # Studio tripod lamp: black tripod with a big steel spotlight drum tilted forward.
    for k in range(3):
        ang = 2 * math.pi * k / 3 + math.pi / 2
        a.add(tube([(math.cos(ang) * 0.4, math.sin(ang) * 0.4, 0.0), (0, 0, 1.1)], 0.015, 6), "metal_black")
    a.add(cylinder(0.018, 0.4, (0, 0, 1.3), segments=8), "metal_black")
    a.add(cylinder(0.2, 0.3, (0, -0.06, 1.55), segments=24, axis="Y", rot=(0.4, 0, 0)), "steel_raw")
    a.add(cylinder(0.18, 0.01, (0, -0.21, 1.49), segments=24, axis="Y", rot=(0.4, 0, 0)), "lamp_glow")
    a.add(torus(0.2, 0.012, at=(0, -0.2, 1.49), segments=24, minor_segments=4, rot=(math.pi / 2 + 0.4, 0, 0)), "metal_black")


def table_lamp(a):
    # Pipe-fitting lamp: black pipes on a wood block with a caged Edison bulb.
    a.box("reclaimed", (0.22, 0.14, 0.05), (0, 0, 0.025), bevel=0.006)
    _pipe(a, [(-0.06, 0.0, 0.05), (-0.06, 0.0, 0.38), (0.1, 0.0, 0.38)], r=0.014)
    _bulb(a, 0.1, 0.0, 0.36, r=0.045)
    for k in range(6):
        ang = 2 * math.pi * k / 6
        a.add(tube([(0.1, 0.0, 0.35), (0.1 + math.cos(ang) * 0.06, math.sin(ang) * 0.06, 0.29), (0.1, 0.0, 0.22)], 0.003, 4), "metal_black")


def rug_(a):
    # Faded vintage rug in charcoal and rust.
    rug(a, 2.4, 1.7, "warm_grey", border="rust", stripes=[("charcoal", -0.35, -0.3), ("rust", -0.08, 0.08), ("charcoal", 0.3, 0.35)], fringe="cream")
    for k in range(5):
        a.add(prism([(0.0, -0.12), (0.14, 0.0), (0.0, 0.12), (-0.14, 0.0)], 0.003, at=(-0.8 + k * 0.4, 0, 0.0165), axis="Z"), "charcoal")


def wall_art(a):
    # Blueprint of a little house in a black metal frame.
    y = framed(a, 0.9, 0.7, "metal_black", "navy", frame_w=0.02, depth=0.02)
    lines = [((-0.25, 0.2), (0.25, 0.2)), ((-0.25, 0.2), (-0.25, 0.45)), ((0.25, 0.2), (0.25, 0.45)),
             ((-0.3, 0.45), (0.0, 0.6)), ((0.0, 0.6), (0.3, 0.45)), ((-0.08, 0.2), (-0.08, 0.36)), ((0.08, 0.2), (0.08, 0.36)),
             ((0.12, 0.3), (0.2, 0.3)), ((-0.35, 0.12), (0.35, 0.12))]
    for (x0, z0), (x1, z1) in lines:
        a.add(tube([(x0, y - 0.002, z0), (x1, y - 0.002, z1)], 0.003, 4), "white_paint")


def plant(a):
    # Rubber-plant style fig in a tall concrete cylinder.
    plant_in(a, "fiddle", "concrete", seed=88, scale=0.95, pot_shape="cylinder", pot_r=0.18, pot_h=0.42)


def dining_table(a):
    # Thick reclaimed plank table on black steel U-frame legs with a stretcher.
    w, d = 2.0, 0.95
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.15)
        a.add(tube([(x, -d / 2 + 0.06, 0.0), (x, -d / 2 + 0.06, 0.7), (x, d / 2 - 0.06, 0.7), (x, d / 2 - 0.06, 0.0)], 0.022, 4), "metal_black")
    a.box("metal_black", (w - 0.3, 0.04, 0.04), (0, 0, 0.12))
    _planks(a, w, d, 0.06, 0.73, 5, along="X")


def dining_chair(a):
    # Metal café chair in raw steel with a curved back and cross braces.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(tube([(sx * 0.22, sy * 0.22, 0.0), (sx * 0.19, sy * 0.19, 0.45)], 0.012, 6), "steel_raw")
    a.add(prism(rounded_rect(0.42, 0.42, 0.04, 3), 0.02, at=(0, 0, 0.46), axis="Z"), "steel_raw")
    arc = []
    for k in range(11):
        t = -0.9 + 1.8 * k / 10
        arc.append((math.sin(t) * 0.21, 0.2 + 0.04 * (1 - math.cos(t)) * -1 + 0.04, 0.0))
    for z in (0.62, 0.8):
        a.add(tube([(x, y, z) for x, y, _ in arc], 0.03 if z > 0.7 else 0.01, 6), "steel_raw")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.19, 0.2, 0.46), (sx * 0.19, 0.22, 0.82)], 0.012, 6), "steel_raw")
    for k in range(3):
        a.add(cylinder(0.015, 0.006, (-0.06 + k * 0.06, 0.24, 0.8), segments=8, axis="Y"), "metal_black")
    a.add(tube([(-0.19, -0.19, 0.15), (0.19, 0.19, 0.15)], 0.007, 4), "steel_raw")
    a.add(tube([(0.19, -0.19, 0.15), (-0.19, 0.19, 0.15)], 0.007, 4), "steel_raw")


def sideboard(a):
    # Reclaimed-wood sideboard with two sliding barn doors on a black rail, steel legs.
    w, d, h = 1.7, 0.45, 0.85
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.04, 0.04, 0.15), (sx * (w / 2 - 0.04), sy * (d / 2 - 0.04), 0.075))
    a.box("reclaimed", (w, d, h - 0.15), (0, 0, 0.15 + (h - 0.15) / 2), bevel=0.004)
    a.box("metal_black", (w - 0.04, 0.02, 0.025), (0, -d / 2 - 0.02, h - 0.06))
    for k, x in enumerate((-0.4, 0.25)):
        a.box("reclaimed", (0.7, 0.025, h - 0.25), (x, -d / 2 - 0.03, 0.15 + (h - 0.15) / 2 - 0.02), bevel=0.004)
        for xx in (x - 0.3, x + 0.3):
            a.box("metal_black", (0.03, 0.006, 0.1), (xx, -d / 2 - 0.045, h - 0.1))
            a.add(cylinder(0.025, 0.012, (xx, -d / 2 - 0.035, h - 0.06), segments=12, axis="Y"), "metal_black")
        a.box("metal_black", (0.7, 0.006, 0.03), (x, -d / 2 - 0.045, 0.35))
        a.box("metal_black", (0.7, 0.006, 0.03), (x, -d / 2 - 0.045, 0.7))
        a.add(tube([(x + 0.25 * (-1) ** k, -d / 2 - 0.05, 0.42), (x + 0.25 * (-1) ** k, -d / 2 - 0.08, 0.45), (x + 0.25 * (-1) ** k, -d / 2 - 0.08, 0.6), (x + 0.25 * (-1) ** k, -d / 2 - 0.05, 0.63)], 0.008, 6), "metal_black")
    a.add(cylinder(0.08, 0.2, (0.5, 0.05, h + 0.1), segments=16), "concrete")


def pendant_lamp(a):
    # Black enamel factory dome pendant with a white inside.
    ceiling_cord(a, 1.0, 0.45, canopy="metal_black", cord="metal_black")
    a.add(cylinder(0.04, 0.08, (0, 0, 0.42), segments=14), "metal_black")
    a.add(lathe([(0.04, 0.0), (0.12, -0.05), (0.23, -0.17), (0.25, -0.2), (0.24, -0.205), (0.0, -0.02)], at=(0, 0, 0.38), segments=28), "metal_black")
    a.add(lathe([(0.03, -0.02), (0.22, -0.18), (0.0, -0.18)], at=(0, 0, 0.38), segments=28), "white_paint")
    _bulb(a, 0, 0, 0.3, r=0.05)


def bed_double(a):
    # Black steel pipe bed with a reclaimed plank headboard and charcoal and grey linen.
    w, l = 1.6, 2.05
    for sx in (-1, 1):
        _pipe(a, [(sx * (w / 2 + 0.02), -l / 2, 0.0), (sx * (w / 2 + 0.02), -l / 2, 0.55)], r=0.022)
        _pipe(a, [(sx * (w / 2 + 0.02), l / 2, 0.0), (sx * (w / 2 + 0.02), l / 2, 1.15)], r=0.022)
        a.box("metal_black", (0.04, l, 0.08), (sx * (w / 2 + 0.02), 0, 0.28))
    a.add(cylinder(0.022, w + 0.04, (0, -l / 2, 0.55), segments=8, axis="X"), "metal_black")
    a.add(cylinder(0.022, w + 0.04, (0, l / 2, 1.15), segments=8, axis="X"), "metal_black")
    a.box("metal_black", (w, l, 0.04), (0, 0, 0.3))
    for k in range(4):
        a.box("reclaimed", (w, 0.035, 0.15), (0, l / 2, 0.55 + k * 0.155), bevel=0.004)
    bed_linen(a, w, l, 0.55, duvet="warm_grey", sheet="cream", pillows=("charcoal", "cream"), throw="rust")


def nightstand(a):
    # Rust-red steel tool cabinet on castors: three drawers with pull bars and label slots.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.03, 0.025, (sx * 0.18, sy * 0.13, 0.03), segments=12, axis="X"), "rubber")
    a.box("rust", (0.46, 0.36, 0.45), (0, 0, 0.29), bevel=0.01)
    for k in range(3):
        z = 0.15 + k * 0.14
        a.box("rust", (0.42, 0.012, 0.12), (0, -0.186, z), bevel=0.004)
        a.box("steel_raw", (0.2, 0.02, 0.016), (0, -0.2, z + 0.03), bevel=0.004)
        a.box("cream", (0.06, 0.004, 0.025), (-0.14, -0.193, z + 0.03))
    _pipe(a, [(0.1, 0.05, 0.515), (0.1, 0.05, 0.75), (0.0, 0.05, 0.75)], r=0.012)
    _bulb(a, 0.0, 0.05, 0.73, r=0.035)


def wardrobe(a):
    # Three-door steel locker wardrobe with vent slots, lift handles and number plates.
    w, d, h = 1.1, 0.5, 1.9
    a.box("metal_black", (w, d, 0.08), (0, 0, 0.04))
    a.box("steel_raw", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.006)
    fw = w / 3
    for k in range(3):
        x = -w / 2 + fw * (k + 0.5)
        a.box("steel_raw", (fw - 0.012, 0.012, h - 0.14), (x, -d / 2 - 0.006, 0.08 + (h - 0.08) / 2), bevel=0.003)
        for j in range(5):
            a.box("metal_black", (0.18, 0.006, 0.012), (x, -d / 2 - 0.013, h - 0.2 - j * 0.03))
            a.box("metal_black", (0.18, 0.006, 0.012), (x, -d / 2 - 0.013, 0.3 + j * 0.03))
        a.box("metal_black", (0.03, 0.02, 0.12), (x + fw / 2 - 0.05, -d / 2 - 0.02, 1.0), bevel=0.005)
        a.box("brass", (0.06, 0.004, 0.035), (x, -d / 2 - 0.013, h - 0.36))


def dresser(a):
    # Apothecary chest: reclaimed wood with a grid of small drawers, cup pulls and label holders.
    w, d, h = 1.2, 0.45, 1.0
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.04, 0.04, 0.12), (sx * (w / 2 - 0.04), sy * (d / 2 - 0.04), 0.06))
    a.box("reclaimed", (w, d, h - 0.12), (0, 0, 0.12 + (h - 0.12) / 2), bevel=0.004)
    cols, rows = 5, 4
    cw, rh = (w - 0.04) / cols, (h - 0.16) / rows
    for c in range(cols):
        for r in range(rows):
            x = -w / 2 + 0.02 + cw * (c + 0.5)
            z = 0.14 + rh * (r + 0.5)
            a.box("reclaimed", (cw - 0.01, 0.015, rh - 0.01), (x, -d / 2 - 0.008, z))
            a.box("steel_raw", (0.07, 0.02, 0.02), (x, -d / 2 - 0.02, z - 0.03), bevel=0.006)
            a.box("cream", (0.05, 0.004, 0.022), (x, -d / 2 - 0.017, z + 0.035))


def desk(a):
    # Reclaimed plank desk on black pipe legs with a lower shelf; laptop and pipe lamp.
    w, d = 1.4, 0.65
    for sx in (-1, 1):
        for sy in (-1, 1):
            _pipe(a, [(sx * (w / 2 - 0.06), sy * (d / 2 - 0.06), 0.0), (sx * (w / 2 - 0.06), sy * (d / 2 - 0.06), 0.72)])
    _planks(a, w, d, 0.04, 0.74, 4)
    _planks(a, w - 0.1, d - 0.1, 0.03, 0.2, 3)
    a.box("steel_raw", (0.34, 0.24, 0.016), (-0.1, -0.05, 0.768), bevel=0.004)
    books(a, 0.3, 0.0, 0.215, 5, ("charcoal", "cognac", "cream"), h=0.22)
    _pipe(a, [(0.5, 0.15, 0.76), (0.5, 0.15, 1.05), (0.38, 0.15, 1.05)], r=0.012)
    _bulb(a, 0.38, 0.15, 1.03, r=0.035)


def desk_chair(a):
    # Drafting stool: round wooden seat on a black crank column and four steel feet with a foot ring.
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        a.add(tube([(0, 0, 0.3), (math.cos(ang) * 0.28, math.sin(ang) * 0.28, 0.0)], 0.014, 6), "metal_black")
    a.add(torus(0.2, 0.01, at=(0, 0, 0.18), segments=24, minor_segments=4), "metal_black")
    a.add(cylinder(0.025, 0.25, (0, 0, 0.42), segments=10), "steel_raw")
    a.add(cylinder(0.2, 0.04, (0, 0, 0.56), segments=24, bevel=0.01), "reclaimed")
    a.add(tube([(-0.15, 0.12, 0.58), (-0.17, 0.16, 0.85), (0.17, 0.16, 0.85), (0.15, 0.12, 0.58)], 0.012, 6), "metal_black")
    a.box("reclaimed", (0.36, 0.03, 0.12), (0, 0.17, 0.82), bevel=0.008)


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Industrial leather sofa", "Cognac leather sofa with a channel back on a black steel frame."),
    item("armchair", armchair, "Leather sling chair", "Black steel tube chair with a cognac leather sling seat and back."),
    item("coffee_table", coffee_table, "Factory cart table", "Reclaimed plank coffee table on a steel frame with cast-iron wheels."),
    item("side_table", side_table, "Oil drum side table", "Rust-red steel drum with a reclaimed wood lid."),
    item("tv_unit", tv_unit, "Steel and wood TV console", "Reclaimed wood console with wire-mesh doors on a black steel frame."),
    item("bookshelf", bookshelf, "Pipe shelving", "Black pipe shelving with reclaimed plank shelves, books and a bulb."),
    item("floor_lamp", floor_lamp, "Studio tripod lamp", "Black tripod lamp with a steel spotlight drum."),
    item("table_lamp", table_lamp, "Pipe Edison lamp", "Black pipe lamp with a caged Edison bulb on a wood block."),
    item("rug", rug_, "Faded vintage rug", "Faded grey rug with rust and charcoal bands and diamonds."),
    item("wall_art", wall_art, "House blueprint", "House blueprint print in a black metal frame."),
    item("plant", plant, "Fig in concrete", "Fig tree in a tall concrete cylinder."),
    item("dining_table", dining_table, "Plank trestle table", "Thick reclaimed plank table on black steel U-legs."),
    item("dining_chair", dining_chair, "Metal café chair", "Raw steel café chair with a curved back and cross braces."),
    item("sideboard", sideboard, "Barn-door sideboard", "Reclaimed wood sideboard with sliding barn doors on a black rail."),
    item("pendant_lamp", pendant_lamp, "Factory dome pendant", "Black enamel factory dome with an Edison bulb."),
    item("bed_double", bed_double, "Pipe bed", "Black steel pipe bed with a plank headboard and grey linen."),
    item("nightstand", nightstand, "Tool cabinet nightstand", "Rust-red steel tool cabinet on castors with a pipe lamp."),
    item("wardrobe", wardrobe, "Locker wardrobe", "Three-door steel locker wardrobe with vents and number plates."),
    item("dresser", dresser, "Apothecary chest", "Reclaimed apothecary chest with twenty small drawers and labels."),
    item("desk", desk, "Pipe desk", "Reclaimed plank desk on pipe legs with a shelf, laptop and bulb lamp."),
    item("desk_chair", desk_chair, "Drafting stool", "Wooden drafting stool on a steel crank column with a foot ring."),
])

from families.style_common import attach  # noqa: E402
from families.style_industrial_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
