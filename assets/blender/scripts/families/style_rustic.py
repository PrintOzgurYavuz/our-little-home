"""Style library 5: rustic farmhouse. Knotty pine, distressed white, wrought iron,
linen and plaid, baskets, chunky timber and turned legs."""

import math

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import cabinet, leg_set, shade, upholstered_seat, bed_linen, turned_leg
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "rustic", "rustic"


def _turned_legs(a, mat, w, d, h, inset=0.06, r=0.035):
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(h, r, (sx * (w / 2 - inset), sy * (d / 2 - inset), 0.0)), mat)


def _plaid(a, at, size, base, line, rot=(0, 0, 0)):
    """Cushion with a simple plaid: base cushion plus thin crossing bands on its front."""
    x, y, z = at
    a.add(cushion(size, at, round_=0.06, crown=0.35, rot=rot), base)
    for k in (-1, 1):
        a.box(line, (0.03, 0.01, size[2] * 0.9), (x + k * size[0] * 0.2, y - size[1] / 2 - 0.004, z), rot=rot)
        a.box(line, (size[0] * 0.9, 0.01, 0.03), (x, y - size[1] / 2 - 0.004, z + k * size[2] * 0.2), rot=rot)


def _x_panel(a, mat, x, y, z, w, h, t=0.03):
    ang = math.atan2(h, w)
    ln = math.hypot(w, h) - 0.02
    a.box(mat, (ln, t, 0.045), (x, y, z), rot=(0, ang, 0))
    a.box(mat, (ln, t, 0.045), (x, y, z), rot=(0, -ang, 0))


def sofa(a):
    # Slipcovered linen roll-arm sofa on pine bun feet with plaid pillows.
    upholstered_seat(a, 2.15, 0.95, 0.86, seat_h=0.46, arm="roll", arm_w=0.18, arm_h=0.64, back="cushions", seats=3, backs=3,
                     fabric="chalk_white", legs="bun", leg_mat="knotty_pine", leg_h=0.1)
    _plaid(a, (-0.62, 0.2, 0.68), (0.42, 0.13, 0.42), "rust", "cream", rot=(-0.3, 0, 0.12))
    _plaid(a, (0.62, 0.2, 0.68), (0.42, 0.13, 0.42), "sage", "cream", rot=(-0.3, 0, -0.12))
    a.box("rust", (0.55, 0.5, 0.03), (0.75, -0.05, 0.62), rot=(0.05, 0, 0.3), bevel=0.012)


def armchair(a):
    # Farmhouse wingback in rust check with roll arms on pine bun feet.
    upholstered_seat(a, 0.85, 0.9, 1.1, seat_h=0.46, arm="roll", arm_w=0.15, arm_h=0.64, back="tight", seats=1, backs=1,
                     fabric="rust", legs="bun", leg_mat="knotty_pine", leg_h=0.1, wings=True)
    _plaid(a, (0, 0.15, 0.66), (0.4, 0.13, 0.36), "cream", "rust", rot=(-0.25, 0, 0))


def coffee_table(a):
    # Chunky knotty pine coffee table with X-braced ends and a plank shelf; lantern and basket.
    w, d, h = 1.3, 0.7, 0.45
    a.box("knotty_pine", (w, d, 0.06), (0, 0, h - 0.03), bevel=0.008)
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.08)
        for sy in (-1, 1):
            a.box("knotty_pine", (0.08, 0.08, h - 0.06), (x, sy * (d / 2 - 0.06), (h - 0.06) / 2), bevel=0.006)
        a.box("knotty_pine", (0.06, d - 0.12, 0.06), (x, 0, 0.06))
    _x_panel(a, "knotty_pine", 0, -d / 2 + 0.06, 0.21, w - 0.25, 0.26)
    a.box("knotty_pine", (w - 0.2, d - 0.12, 0.03), (0, 0, 0.1))
    a.add(lathe([(0.0, 0.0), (0.2, 0.0), (0.21, 0.12), (0.2, 0.12), (0.19, 0.01), (0.0, 0.01)], at=(0.3, 0.0, 0.115), segments=18), "wicker")
    a.box("metal_black", (0.14, 0.14, 0.02), (-0.3, 0.05, 0.46))
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.012, 0.012, 0.18), (-0.3 + sx * 0.06, 0.05 + sy * 0.06, 0.56))
    a.add(prism([(-0.08, 0.0), (0.08, 0.0), (0.0, 0.06)], 0.16, at=(-0.3, 0.05, 0.65), axis="Y"), "metal_black")
    a.add(cylinder(0.035, 0.1, (-0.3, 0.05, 0.52), segments=12), "cream")
    a.add(sphere(0.012, (-0.3, 0.05, 0.585), scale=(1, 1, 1.6), segments=8, rings=5), "fire_glow")


def side_table(a):
    # Tree-stump side table: bark sides and a pale sanded top with growth rings.
    a.add(lathe([(0.17, 0.0), (0.2, 0.02), (0.18, 0.08), (0.17, 0.4), (0.175, 0.45)], segments=14), "wood_dark")
    a.add(cylinder(0.172, 0.012, (0, 0, 0.456), segments=24), "knotty_pine")
    for r in (0.04, 0.08, 0.12, 0.155):
        a.add(torus(r, 0.003, at=(0, 0, 0.462), segments=24, minor_segments=3), "wood_mid")
    a.add(lathe([(0.04, 0.0), (0.05, 0.08), (0.035, 0.12), (0.04, 0.13)], at=(0.05, 0.03, 0.462), segments=12), "cream")
    for k in range(3):
        a.add(sphere(0.02, (0.04 + 0.02 * k, 0.03, 0.62 + 0.02 * k), segments=8, rings=5), "flower_lilac")


def tv_unit(a):
    # Distressed white farmhouse console: X-front barn doors, open middle with two baskets, pine top.
    w, d, h = 1.7, 0.45, 0.72
    a.box("chalk_white", (w, d, h - 0.04), (0, 0, (h - 0.04) / 2 + 0.02), bevel=0.006)
    a.box("knotty_pine", (w + 0.04, d + 0.04, 0.04), (0, 0, h - 0.02), bevel=0.008)
    for sx in (-1, 1):
        x = sx * 0.58
        a.box("chalk_white", (0.5, 0.02, 0.56), (x, -d / 2 - 0.01, 0.36))
        for z in (0.1, 0.62):
            a.box("chalk_white", (0.5, 0.03, 0.05), (x, -d / 2 - 0.025, z))
        _x_panel(a, "chalk_white", x, -d / 2 - 0.025, 0.36, 0.44, 0.47)
        a.add(sphere(0.016, (x - sx * 0.2, -d / 2 - 0.05, 0.4), segments=8, rings=5), "metal_black")
    a.box("wood_dark", (0.56, 0.01, 0.6), (0, d / 2 - 0.02, 0.34))
    a.box("chalk_white", (0.6, d - 0.04, 0.025), (0, 0, 0.36))
    for z in (0.06, 0.38):
        a.add(lathe([(0.0, 0.0), (0.22, 0.0), (0.24, 0.24), (0.23, 0.24), (0.21, 0.01), (0.0, 0.01)], at=(0, 0.0, z), segments=8, rot=(0, 0, math.pi / 8)), "wicker")
    a.add(lathe([(0.06, 0.0), (0.09, 0.12), (0.05, 0.22), (0.06, 0.24)], at=(0.55, 0.05, h), segments=14), "chalk_white")


def bookshelf(a):
    # Knotty pine open bookcase with a crown top, wicker baskets, jars and books.
    w, d, h = 1.0, 0.36, 1.9
    for sx in (-1, 1):
        a.box("knotty_pine", (0.04, d, h - 0.05), (sx * (w / 2 - 0.02), 0, (h - 0.05) / 2), bevel=0.004)
    a.box("knotty_pine", (w + 0.08, d + 0.04, 0.05), (0, -0.01, h - 0.025), bevel=0.01)
    a.box("knotty_pine", (w + 0.04, d + 0.02, 0.04), (0, -0.005, h - 0.07), bevel=0.01)
    a.box("wood_mid", (w - 0.04, 0.02, h - 0.1), (0, d / 2 - 0.01, (h - 0.1) / 2))
    zs = (0.06, 0.48, 0.9, 1.32)
    for z in zs:
        a.box("knotty_pine", (w - 0.04, d - 0.02, 0.035), (0, 0, z))
    for k in range(2):
        a.add(lathe([(0.0, 0.0), (0.2, 0.0), (0.21, 0.26), (0.2, 0.26), (0.19, 0.01), (0.0, 0.01)], at=(-0.22 + k * 0.44, 0.0, 0.0775), segments=8, rot=(0, 0, math.pi / 8)), "wicker")
    books(a, -0.4, 0.0, 0.4975, 7, ("rust", "cream", "sage", "navy", "knotty_pine"), h=0.26)
    for k in range(3):
        a.add(cylinder(0.05, 0.16 - 0.02 * k, (0.15 + k * 0.11, 0.0, 0.9175 + 0.08 - 0.01 * k), segments=14), "glass")
        a.add(cylinder(0.052, 0.02, (0.15 + k * 0.11, 0.0, 0.9175 + 0.17 - 0.02 * k), segments=14), "metal_black")
    books(a, -0.4, 0.0, 1.3375, 5, ("cream", "rust", "sage"), h=0.22)
    a.add(lathe([(0.06, 0.0), (0.08, 0.15), (0.06, 0.2)], at=(0.25, 0.0, 1.3375), segments=14), "chalk_white")


def floor_lamp(a):
    # Wrought iron floor lamp with a twisted stem, three scroll feet and a burlap drum shade.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(0, 0, 0.18), (c * 0.15, s * 0.15, 0.06), (c * 0.24, s * 0.24, 0.02), (c * 0.27, s * 0.27, 0.06)], 0.012, 6), "metal_black")
    pts = [(0.004 * math.cos(k * 1.6), 0.004 * math.sin(k * 1.6), 0.18 + k * 0.05) for k in range(25)]
    a.add(tube(pts, 0.012, 6), "metal_black")
    a.add(sphere(0.03, (0, 0, 0.7), segments=10, rings=6), "metal_black")
    shade(a, "wicker", 0.22, 0.2, 0.3, 1.32)


def table_lamp(a):
    # Stoneware crock lamp with a linen shade.
    a.add(lathe([(0.08, 0.0), (0.1, 0.03), (0.1, 0.2), (0.07, 0.24), (0.05, 0.25)], segments=20), "chalk_white")
    a.add(torus(0.1, 0.006, at=(0, 0, 0.14), segments=20, minor_segments=3), "navy")
    a.add(cylinder(0.01, 0.08, (0, 0, 0.29), segments=8), "metal_black")
    shade(a, "linen", 0.17, 0.13, 0.2, 0.3)


def rug_(a):
    # Oval braided rug in rust, cream, sage and navy rings.
    mats = ("rust", "cream", "sage", "navy", "cream", "rust", "wood_mid")
    for k, mat in enumerate(mats):
        r = 0.95 - k * 0.13
        a.add(torus(r, 0.05, at=(0, 0, 0.012), segments=40, minor_segments=4), mat)
        for v in a.parts[-1][0].verts:
            v.co.y *= 0.72
            v.co.z = min(v.co.z, 0.022) * 0.8 + 0.004
    a.add(cylinder(0.12, 0.016, (0, 0, 0.009), segments=20), "rust")


def wall_art(a):
    # Eucalyptus wreath hanging by a linen ribbon from a pine plank.
    a.box("knotty_pine", (0.7, 0.03, 0.12), (0, 0, 0.8), bevel=0.006)
    a.add(tube([(0, -0.02, 0.8), (0, -0.03, 0.55)], 0.006, 4), "linen")
    rr = rng(31)
    for k in range(26):
        t = 2 * math.pi * k / 26
        x, z = math.cos(t) * 0.25, 0.3 + math.sin(t) * 0.25
        a.add(leaf(0.09, 0.05, at=(x, -0.03, z), yaw=t + 1.6, pitch=1.5, bend=0.1), ("sage", "leaf_light", "leaf")[k % 3])
    a.add(torus(0.25, 0.012, at=(0, -0.03, 0.3), segments=26, minor_segments=4, rot=(math.pi / 2, 0, 0)), "wood_dark")
    a.add(sphere(0.03, (0, -0.04, 0.55), scale=(1.4, 0.6, 1), segments=8, rings=5), "linen")


def plant(a):
    # Little olive tree in a galvanised bucket with handles.
    plant_in(a, "olive", "steel_raw", seed=11, scale=0.9, pot_shape="taper", pot_r=0.18, pot_h=0.3)
    a.add(tube([(-0.18, 0.0, 0.28), (-0.12, 0.0, 0.42), (0.12, 0.0, 0.42), (0.18, 0.0, 0.28)], 0.005, 4), "steel_raw")


def dining_table(a):
    # Farmhouse trestle table: thick pine planks on two trestle feet with a stretcher and pegs.
    w, d = 2.0, 0.95
    for k in range(4):
        a.box("knotty_pine", (w, d / 4 - 0.004, 0.06), (0, -d / 2 + d / 8 + k * d / 4, 0.73), bevel=0.004)
    a.box("knotty_pine", (w - 0.1, 0.08, 0.04), (0, -d / 2 + 0.06, 0.68))
    a.box("knotty_pine", (w - 0.1, 0.08, 0.04), (0, d / 2 - 0.06, 0.68))
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.25)
        a.box("knotty_pine", (0.1, d - 0.15, 0.07), (x, 0, 0.035), bevel=0.01)
        a.box("knotty_pine", (0.1, d - 0.25, 0.06), (x, 0, 0.67), bevel=0.01)
        a.box("knotty_pine", (0.12, 0.12, 0.6), (x, 0, 0.37), bevel=0.01)
    a.box("knotty_pine", (w - 0.5, 0.08, 0.08), (0, 0, 0.3), bevel=0.006)
    for sx in (-1, 1):
        a.add(cylinder(0.02, 0.18, (sx * (w / 2 - 0.25 + sx * 0.08), 0, 0.3), segments=8, axis="Y"), "wood_dark")
    a.box("linen", (w - 0.4, 0.35, 0.004), (0, 0, 0.762))
    a.add(lathe([(0.0, 0.0), (0.15, 0.0), (0.16, 0.08), (0.15, 0.08), (0.14, 0.01), (0.0, 0.01)], at=(0, 0, 0.764), segments=8), "wicker")


def dining_chair(a):
    # Painted ladder-back chair with a woven rush seat.
    for sx in (-1, 1):
        a.add(cylinder(0.018, 0.46, (sx * 0.2, -0.19, 0.23), segments=10), "chalk_white")
        a.add(cylinder(0.018, 0.98, (sx * 0.2, 0.19, 0.49), segments=10), "chalk_white")
        a.add(sphere(0.024, (sx * 0.2, 0.19, 0.99), segments=8, rings=6), "chalk_white")
        for z in (0.12, 0.25):
            a.add(cylinder(0.009, 0.38, (sx * 0.2, 0, z), segments=6, axis="Y"), "chalk_white")
    a.box("chalk_white", (0.44, 0.42, 0.03), (0, 0, 0.45))
    a.box("wicker", (0.4, 0.38, 0.025), (0, 0, 0.472))
    for k in range(3):
        a.add(prism([(-0.2, 0.0), (0.2, 0.0), (0.2, 0.06), (0.0, 0.075), (-0.2, 0.06)], 0.02, at=(0, 0.19, 0.6 + k * 0.13), axis="Y"), "chalk_white")
    a.add(cylinder(0.009, 0.4, (0, -0.19, 0.14), segments=6, axis="X"), "chalk_white")


def sideboard(a):
    # Farmhouse buffet in chalk white with a pine top, cup pulls and a stack of plates.
    cabinet(a, 1.6, 0.46, 0.86, body="chalk_white", front="chalk_white", top="knotty_pine",
            columns=(("drawer", "door"), ("drawer", "door"), ("drawer", "door")), leg_h=0.1, legs="turned", leg_mat="chalk_white",
            handle="knob", handle_mat="metal_black", overhang=0.025)
    for k in range(5):
        a.add(cylinder(0.12, 0.012, (-0.45, 0.0, 0.875 + k * 0.014), segments=20), ("ceramic_white", "cream")[k % 2])
    a.add(lathe([(0.08, 0.0), (0.1, 0.15), (0.08, 0.2), (0.05, 0.22)], at=(0.2, 0.05, 0.86), segments=16), "cream")
    a.add(tube([(0.12, 0.05, 1.02), (0.2, 0.05, 1.12), (0.28, 0.05, 1.02)], 0.006, 4), "metal_black")
    for k in range(3):
        a.add(sphere(0.05, (0.15 + k * 0.05, 0.05 + 0.02 * k, 1.1), segments=8, rings=6), ("sage", "leaf_light", "flower_cream")[k])


def pendant_lamp(a):
    # Wagon-wheel chandelier in wrought iron with six candle bulbs, on chains.
    a.add(cylinder(0.07, 0.02, (0, 0, 0.99), segments=14), "metal_black")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 0.98), (math.cos(ang) * 0.38, math.sin(ang) * 0.38, 0.28)], 0.005, 4), "metal_black")
    a.add(torus(0.4, 0.025, at=(0, 0, 0.25), segments=36, minor_segments=6), "wood_dark")
    a.add(torus(0.4, 0.008, at=(0, 0, 0.25), segments=36, minor_segments=4), "metal_black")
    for k in range(8):
        a.box("wood_dark", (0.8, 0.03, 0.03), (0, 0, 0.25), rot=(0, 0, math.pi * k / 8))
    a.add(cylinder(0.06, 0.06, (0, 0, 0.25), segments=12), "wood_dark")
    for k in range(6):
        ang = 2 * math.pi * k / 6
        x, y = math.cos(ang) * 0.4, math.sin(ang) * 0.4
        a.add(cylinder(0.02, 0.1, (x, y, 0.32), segments=10), "cream")
        a.add(sphere(0.014, (x, y, 0.385), scale=(1, 1, 1.8), segments=8, rings=5), "lamp_glow")


def bed_double(a):
    # Wrought iron bed with curved head and foot rails, ball finials and a patchwork quilt.
    w, l = 1.6, 2.05
    for end, top in ((-1, 0.75), (1, 1.25)):
        y = end * (l / 2 + 0.02)
        for sx in (-1, 1):
            a.add(cylinder(0.022, top, (sx * (w / 2 + 0.03), y, top / 2), segments=10), "metal_black")
            a.add(sphere(0.035, (sx * (w / 2 + 0.03), y, top + 0.02), segments=10, rings=6), "brass")
        arc = [(x, y, top - 0.12 + 0.12 * math.cos(math.pi * x / (w + 0.06))) for x in [-(w / 2 + 0.03) + (w + 0.06) * k / 16 for k in range(17)]]
        a.add(tube(arc, 0.016, 6), "metal_black")
        for k in range(9):
            x = -w / 2 + 0.1 + k * (w - 0.2) / 8
            ztop = top - 0.12 + 0.12 * math.cos(math.pi * x / (w + 0.06))
            a.add(cylinder(0.008, ztop - 0.35, (x, y, 0.35 + (ztop - 0.35) / 2), segments=6), "metal_black")
        a.add(cylinder(0.014, w + 0.06, (0, y, 0.35), segments=8, axis="X"), "metal_black")
    for sx in (-1, 1):
        a.box("metal_black", (0.03, l, 0.05), (sx * (w / 2 + 0.03), 0, 0.3))
    bed_linen(a, w, l, 0.58, duvet="cream", sheet="chalk_white", pillows=("cream", "cream"), throw=None, extra_pillows=("rust",))
    cols = ("rust", "sage", "navy", "cream", "damask")
    for i in range(6):
        for j in range(4):
            a.box(cols[(i + j * 2) % 5], (w / 6 - 0.008, 0.24, 0.004), (-w / 2 + w / 12 + i * w / 6, -l / 2 + 0.25 + j * 0.26, 0.672))


def nightstand(a):
    # Pine nightstand on turned legs with a drawer, a lower shelf and a basket.
    _turned_legs(a, "knotty_pine", 0.5, 0.4, 0.6, inset=0.03, r=0.03)
    a.box("knotty_pine", (0.54, 0.44, 0.03), (0, 0, 0.615), bevel=0.006)
    a.box("knotty_pine", (0.46, 0.36, 0.14), (0, 0, 0.53))
    a.box("knotty_pine", (0.42, 0.012, 0.1), (0, -0.186, 0.53))
    a.add(sphere(0.016, (0, -0.2, 0.53), segments=8, rings=5), "metal_black")
    a.box("knotty_pine", (0.46, 0.36, 0.02), (0, 0, 0.15))
    a.add(lathe([(0.0, 0.0), (0.15, 0.0), (0.16, 0.14), (0.15, 0.14), (0.14, 0.01), (0.0, 0.01)], at=(0, 0, 0.16), segments=8, rot=(0, 0, math.pi / 8)), "wicker")
    a.add(cylinder(0.05, 0.1, (0.12, 0.05, 0.68), segments=10), "glass")
    a.add(cylinder(0.02, 0.05, (0.12, 0.05, 0.75), segments=8), "cream")


def wardrobe(a):
    # Distressed white farmhouse armoire with a crown, raised panel doors and black cup knobs.
    w, d, h = 1.2, 0.6, 2.05
    a.box("chalk_white", (w, d, h - 0.15), (0, 0, 0.1 + (h - 0.15) / 2), bevel=0.006)
    a.box("chalk_white", (w + 0.04, d + 0.03, 0.1), (0, -0.01, 0.05), bevel=0.01)
    a.box("chalk_white", (w + 0.1, d + 0.06, 0.06), (0, -0.02, h - 0.03), bevel=0.012)
    a.box("chalk_white", (w + 0.06, d + 0.04, 0.04), (0, -0.015, h - 0.08), bevel=0.01)
    for sx in (-1, 1):
        x = sx * w / 4
        a.box("chalk_white", (w / 2 - 0.02, 0.02, h - 0.3), (x, -d / 2 - 0.01, 0.12 + (h - 0.3) / 2 + 0.02))
        for z in (0.6, 1.45):
            a.box("chalk_white", (w / 2 - 0.14, 0.015, 0.6), (x, -d / 2 - 0.025, z), bevel=0.012)
        a.add(sphere(0.018, (sx * 0.06, -d / 2 - 0.04, 1.05), segments=8, rings=5), "metal_black")


def dresser(a):
    # Knotty pine chest of five drawers with iron cup pulls on bun feet.
    cabinet(a, 1.0, 0.48, 1.05, body="knotty_pine", front="knotty_pine", columns=(("drawer", "drawer", "drawer", "drawer", "drawer"),),
            leg_h=0.08, legs="bun", leg_mat="knotty_pine", handle="none", overhang=0.02)
    for k in range(5):
        z = 0.08 + 0.015 + (1.05 - 0.08 - 0.025 - 0.03) / 5 * (4 - k + 0.5)
        for sx in (-1, 1):
            a.add(lathe([(0.035, 0.0), (0.03, -0.02), (0.0, -0.022)], at=(sx * 0.25, -0.25, z + 0.01), segments=10, rot=(math.pi / 2, 0, 0)), "metal_black")


def desk(a):
    # Farmhouse writing desk on turned legs with two drawers, a lantern and a stack of books.
    _turned_legs(a, "knotty_pine", 1.2, 0.6, 0.72, inset=0.05, r=0.035)
    a.box("knotty_pine", (1.25, 0.65, 0.04), (0, 0, 0.74), bevel=0.008)
    a.box("knotty_pine", (1.1, 0.5, 0.12), (0, 0, 0.66))
    for sx in (-1, 1):
        a.box("knotty_pine", (0.45, 0.012, 0.09), (sx * 0.27, -0.256, 0.66))
        a.add(sphere(0.014, (sx * 0.27, -0.268, 0.66), segments=8, rings=5), "metal_black")
    books(a, 0.3, 0.1, 0.76, 3, ("rust", "cream", "navy"), h=0.04, t=0.18)
    a.add(cylinder(0.04, 0.1, (-0.4, 0.15, 0.81), segments=10), "glass")
    a.add(cylinder(0.045, 0.02, (-0.4, 0.15, 0.87), segments=10), "metal_black")
    a.add(tube([(-0.44, 0.15, 0.88), (-0.4, 0.15, 0.94), (-0.36, 0.15, 0.88)], 0.004, 4), "metal_black")


def desk_chair(a):
    # Windsor chair: saddle seat, splayed legs, spindle back with a bow.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(tube([(sx * 0.24, sy * 0.24, 0.0), (sx * 0.17, sy * 0.16, 0.44)], 0.016, 8), "knotty_pine")
    a.add(tube([(-0.22, 0.0, 0.18), (0.22, 0.0, 0.18)], 0.01, 6), "knotty_pine")
    a.add(prism(rounded_rect(0.46, 0.44, 0.12, 4), 0.045, at=(0, 0, 0.46), axis="Z"), "knotty_pine")
    bow = [(math.sin(t) * 0.2, 0.2 + 0.02 * math.cos(t), 0.48 + 0.48 * math.cos(t * 0.8)) for t in [-1.5 + 3.0 * k / 16 for k in range(17)]]
    a.add(tube(bow, 0.014, 6), "knotty_pine")
    for k in range(7):
        x = -0.15 + k * 0.05
        ztop = 0.48 + 0.48 * math.cos(math.asin(max(-1, min(1, x / 0.2))) * 0.8) - 0.02
        a.add(cylinder(0.007, ztop - 0.48, (x, 0.2, 0.48 + (ztop - 0.48) / 2), segments=6), "knotty_pine")
    a.add(cushion((0.36, 0.34, 0.035), (0, -0.02, 0.5), round_=0.015, crown=0.2), "rust")


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Farmhouse roll-arm sofa", "Slipcovered linen roll-arm sofa on pine bun feet with plaid pillows and a throw."),
    item("armchair", armchair, "Farmhouse wingback", "Rust wingback with roll arms on bun feet and a plaid pillow."),
    item("coffee_table", coffee_table, "Pine X coffee table", "Chunky knotty pine table with an X front, a basket and an iron lantern."),
    item("side_table", side_table, "Tree stump table", "Bark-sided stump side table with growth rings and lavender."),
    item("tv_unit", tv_unit, "Farmhouse console", "Chalk white console with X barn doors, baskets and a pine top."),
    item("bookshelf", bookshelf, "Pine bookcase", "Knotty pine bookcase with a crown, baskets, jars and books."),
    item("floor_lamp", floor_lamp, "Wrought iron lamp", "Twisted wrought iron floor lamp with a burlap drum shade."),
    item("table_lamp", table_lamp, "Crock lamp", "Stoneware crock lamp with a blue band and a linen shade."),
    item("rug", rug_, "Braided rug", "Oval braided rug in rust, cream, sage and navy."),
    item("wall_art", wall_art, "Eucalyptus wreath", "Eucalyptus wreath hanging from a pine plank on a linen ribbon."),
    item("plant", plant, "Olive in a bucket", "Little olive tree in a galvanised bucket."),
    item("dining_table", dining_table, "Farmhouse trestle table", "Thick pine trestle table with a linen runner and a basket."),
    item("dining_chair", dining_chair, "Ladder-back chair", "Chalk white ladder-back chair with a rush seat."),
    item("sideboard", sideboard, "Farmhouse buffet", "Chalk white buffet with a pine top, plates and a jug of greenery."),
    item("pendant_lamp", pendant_lamp, "Wagon wheel chandelier", "Wagon-wheel chandelier with six candle bulbs on iron chains."),
    item("bed_double", bed_double, "Iron farmhouse bed", "Wrought iron bed with brass finials and a patchwork quilt."),
    item("nightstand", nightstand, "Pine nightstand", "Pine nightstand on turned legs with a drawer, a basket and a candle jar."),
    item("wardrobe", wardrobe, "Farmhouse armoire", "Chalk white armoire with a crown and raised panel doors."),
    item("dresser", dresser, "Pine chest", "Knotty pine five-drawer chest with iron cup pulls."),
    item("desk", desk, "Farmhouse writing desk", "Pine writing desk on turned legs with books and a lantern."),
    item("desk_chair", desk_chair, "Windsor chair", "Pine Windsor chair with a bow back and a rust seat pad."),
])

from families.style_common import attach  # noqa: E402
from families.style_rustic_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
