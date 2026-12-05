"""Style library 6: bohemian. Rattan and cane, terracotta and jewel tones, macramé,
kilim patterns, layered cushions and many plants."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import cabinet, leg_set, shade, bed_linen
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "bohemian", "boho"
JEWELS = ("emerald", "mustard", "plum", "terracotta", "macrame", "teal", "rust")


def _pillows(a, n, x0, x1, y, z, seed=1, size=0.4):
    rr = rng(seed)
    for k in range(n):
        x = x0 + (x1 - x0) * (k / max(1, n - 1))
        a.add(cushion((size, 0.13, size), (x, y, z), round_=0.06, crown=0.35, rot=(-0.3, 0, rr.uniform(-0.25, 0.25))), JEWELS[(k + seed) % len(JEWELS)])
        if k % 2 == 0:
            for c in range(4):
                cx = x + (-1 if c < 2 else 1) * size * 0.48
                cz = z + (-1 if c % 2 else 1) * size * 0.48
                a.add(sphere(0.015, (cx, y - 0.03, cz), segments=6, rings=4), "macrame")


def _cane(a, x, y, z, w, h, frame="teak", t=0.02):
    """Cane-webbed panel facing -Y: frame plus a fine grid."""
    a.box(frame, (w, t, h), (x, y, z), bevel=0.004)
    a.box("rattan", (w - 0.06, t * 0.4, h - 0.06), (x, y - t * 0.4, z))
    n = max(1, int((w - 0.06) / 0.03))
    for k in range(n + 1):
        a.box("wicker", (0.004, 0.004, h - 0.06), (x - (w - 0.06) / 2 + k * (w - 0.06) / n, y - t * 0.65, z))
    m = max(1, int((h - 0.06) / 0.03))
    for k in range(m + 1):
        a.box("wicker", (w - 0.06, 0.004, 0.004), (x, y - t * 0.7, z - (h - 0.06) / 2 + k * (h - 0.06) / m))


def _tassel_fringe(a, x0, x1, y, z, mat="macrame", n=10):
    for k in range(n):
        x = x0 + (x1 - x0) * k / (n - 1)
        a.add(cylinder(0.006, 0.06, (x, y, z - 0.03), segments=4), mat)


def sofa(a):
    # Low terracotta velvet sofa piled with jewel-tone pillows and a kilim throw with tassels.
    w, d = 2.2, 0.95
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.03, 0.1, (sx * (w / 2 - 0.1), sy * (d / 2 - 0.1), 0.05), r2=0.04, segments=10), "teak")
    a.box("terracotta", (w, d, 0.2), (0, 0, 0.2), bevel=0.05)
    a.add(cushion((w - 0.1, d - 0.25, 0.14), (0, -0.1, 0.36), round_=0.06, crown=0.15), "terracotta")
    a.add(cushion((w, 0.22, 0.42), (0, d / 2 - 0.11, 0.5), round_=0.08, crown=0.1), "terracotta")
    for sx in (-1, 1):
        a.add(cushion((0.18, d, 0.32), (sx * (w / 2 - 0.09), 0, 0.42), round_=0.08, crown=0.1), "terracotta")
    _pillows(a, 6, -0.82, 0.82, 0.2, 0.6, seed=2)
    a.box("rust", (0.6, 0.7, 0.02), (-0.7, 0.0, 0.445), rot=(0.05, 0, 0.1), bevel=0.008)
    for k in range(5):
        a.box(("mustard", "plum", "macrame")[k % 3], (0.6, 0.06, 0.004), (-0.7, -0.25 + k * 0.12, 0.457), rot=(0.05, 0, 0.1))
    _tassel_fringe(a, -0.98, -0.42, -0.36, 0.44)


def armchair(a):
    # Rattan peacock chair: woven seat on a waisted base with a huge fan back and a cushion.
    a.add(lathe([(0.3, 0.0), (0.18, 0.15), (0.14, 0.25), (0.26, 0.42), (0.32, 0.44)], segments=24, cap_top=False), "rattan")
    for k in range(5):
        a.add(torus(0.18 + (0.3 - 0.18) * abs(2 - k) / 2 * 0.9, 0.006, at=(0, 0, 0.04 + k * 0.09), segments=24, minor_segments=3), "wicker")
    a.add(cylinder(0.32, 0.04, (0, 0, 0.44), segments=28), "rattan")
    fan = []
    for k in range(25):
        t = math.pi * k / 24
        fan.append((math.cos(t) * 0.7, 0.55 + math.sin(t) * 0.85))
    fan = [(0.3, 0.44)] + fan[1:-1] + [(-0.3, 0.44)]
    a.add(prism(fan, 0.04, at=(0, 0.28, 0), axis="Y", rot=(-0.12, 0, 0)), "rattan")
    for k in range(1, 12):
        t = math.pi * k / 12
        a.add(tube([(0, 0.25, 0.5), (math.cos(t) * 0.68, 0.25 + 0.12, 0.55 + math.sin(t) * 0.82)], 0.006, 4), "wicker")
    for r in (0.3, 0.5):
        arc = [(math.cos(math.pi * k / 16) * r * 1.2, 0.25 + 0.06, 0.55 + math.sin(math.pi * k / 16) * r * 1.4) for k in range(17)]
        a.add(tube(arc, 0.008, 4), "wicker")
    a.add(cushion((0.56, 0.5, 0.1), (0, -0.03, 0.51), round_=0.05, crown=0.3), "mustard")
    a.add(cushion((0.4, 0.13, 0.36), (0, 0.15, 0.72), round_=0.06, crown=0.35, rot=(-0.3, 0, 0)), "emerald")


def coffee_table(a):
    # Moroccan tray table: big round engraved brass tray on a folding carved wood stand.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.3, -0.3, 0.0), (-sx * 0.3, 0.3, 0.38)], 0.02, 6), "teak")
        a.add(tube([(sx * 0.3, 0.3, 0.0), (-sx * 0.3, -0.3, 0.38)], 0.02, 6), "teak")
    a.add(cylinder(0.45, 0.02, (0, 0, 0.4), segments=40), "brass")
    a.add(torus(0.45, 0.014, at=(0, 0, 0.415), segments=40, minor_segments=5), "brass")
    for r in (0.15, 0.3):
        a.add(torus(r, 0.004, at=(0, 0, 0.411), segments=36, minor_segments=3), "gold")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        a.add(sphere(0.015, (math.cos(ang) * 0.22, math.sin(ang) * 0.22, 0.411), scale=(1, 1, 0.3), segments=6, rings=4), "gold")
    a.add(lathe([(0.04, 0.0), (0.06, 0.08), (0.02, 0.14), (0.025, 0.2)], at=(0.1, 0.05, 0.41), segments=16), "teal")
    for k in range(2):
        a.add(lathe([(0.02, 0.0), (0.035, 0.07), (0.03, 0.08)], at=(-0.12 + k * 0.08, -0.1, 0.41), segments=12, cap_top=False), "glass")


def side_table(a):
    # Glazed ceramic garden stool in emerald with pierced bands.
    a.add(lathe([(0.15, 0.0), (0.17, 0.03), (0.19, 0.2), (0.17, 0.4), (0.15, 0.43), (0.0, 0.44)], segments=24), "emerald")
    for z in (0.12, 0.3):
        for k in range(8):
            ang = 2 * math.pi * k / 8
            a.add(cylinder(0.025, 0.02, (math.cos(ang) * 0.185, math.sin(ang) * 0.185, z), segments=8, rot=(0, math.pi / 2, ang)), "gold")
    for z in (0.03, 0.42):
        a.add(torus(0.165, 0.008, at=(0, 0, z), segments=24, minor_segments=3), "gold")
    a.add(lathe([(0.03, 0.0), (0.05, 0.05), (0.025, 0.1), (0.03, 0.11)], at=(0.04, 0.03, 0.44), segments=12), "terracotta")


def tv_unit(a):
    # Teak low cabinet with cane-webbed doors, a trailing pothos and candles.
    w, d, h = 1.6, 0.42, 0.6
    leg_set(a, "teak", w, d, 0.14, style="tapered", inset=0.06, thick=0.05)
    a.box("teak", (w, d, h - 0.14), (0, 0, 0.14 + (h - 0.14) / 2), bevel=0.006)
    for k in range(3):
        _cane(a, -w / 3 + k * w / 3, -d / 2 - 0.01, 0.14 + (h - 0.14) / 2, w / 3 - 0.02, h - 0.18)
    start = len(a.parts)
    plant_in(a, "pothos", "terracotta", seed=5, pot_r=0.08, pot_h=0.12)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0.6, 0.0, h)), verts=bm.verts)
    for k in range(3):
        a.add(cylinder(0.03, 0.08 + 0.04 * k, (-0.5 + k * 0.08, 0.05, h + 0.04 + 0.02 * k), segments=12), "cream")


def bookshelf(a):
    # Bamboo étagère: five open shelves with baskets, trailing plants, books and pottery.
    w, d, h = 0.9, 0.38, 1.8
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.018, h, (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), h / 2), segments=8), "rattan")
            for k in range(6):
                a.add(torus(0.02, 0.004, at=(sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), 0.25 + k * 0.3), segments=8, minor_segments=3), "wicker")
    zs = (0.08, 0.48, 0.88, 1.28, 1.68)
    for z in zs:
        a.box("rattan", (w, d, 0.02), (0, 0, z))
        for k in range(int(w / 0.06)):
            a.box("wicker", (0.045, d - 0.02, 0.006), (-w / 2 + 0.03 + k * 0.06, 0, z + 0.013))
    a.add(lathe([(0.0, 0.0), (0.16, 0.0), (0.18, 0.22), (0.17, 0.22), (0.15, 0.01), (0.0, 0.01)], at=(-0.2, 0.0, 0.096), segments=10), "wicker")
    books(a, 0.05, 0.0, 0.496, 6, ("plum", "mustard", "emerald", "terracotta"), h=0.24)
    for shelf, x in ((0.896, -0.2), (1.696, 0.2)):
        start = len(a.parts)
        plant_in(a, "pothos", "terracotta", seed=int(shelf * 10), pot_r=0.07, pot_h=0.11)
        for bm, _ in a.parts[start:]:
            bmesh.ops.translate(bm, vec=Vector((x, 0.0, shelf)), verts=bm.verts)
    a.add(lathe([(0.05, 0.0), (0.09, 0.1), (0.04, 0.2), (0.05, 0.22)], at=(0.25, 0.0, 0.896), segments=14), "mustard")
    a.add(lathe([(0.04, 0.0), (0.06, 0.06), (0.02, 0.14), (0.03, 0.16)], at=(-0.2, 0.0, 1.296), segments=14), "teal")
    a.add(sphere(0.06, (0.2, 0.0, 1.36), segments=10, rings=7), "macrame")


def floor_lamp(a):
    # Rattan floor lamp with a big woven ball shade on a slim stem.
    a.add(cylinder(0.16, 0.025, (0, 0, 0.0125), segments=24), "rattan")
    a.add(cylinder(0.014, 1.1, (0, 0, 0.57), segments=8), "rattan")
    a.add(sphere(0.25, (0, 0, 1.35), segments=20, rings=12), "lamp_glow")
    for k in range(10):
        a.add(torus(0.255, 0.008, at=(0, 0, 1.35), segments=24, minor_segments=3, rot=(math.pi / 2, 0, math.pi * k / 10)), "rattan")
    for k in range(5):
        z = 1.35 - 0.2 + k * 0.1
        r = math.sqrt(max(0.0, 0.255 ** 2 - (z - 1.35) ** 2))
        a.add(torus(r, 0.008, at=(0, 0, z), segments=24, minor_segments=3), "rattan")


def table_lamp(a):
    # Moroccan brass lantern lamp: faceted body with pierced panels and a dome top.
    a.add(cylinder(0.08, 0.03, (0, 0, 0.015), segments=8), "brass")
    a.add(lathe([(0.06, 0.0), (0.1, 0.06), (0.1, 0.2), (0.06, 0.26)], at=(0, 0, 0.03), segments=8), "lamp_glow")
    for k in range(8):
        ang = 2 * math.pi * k / 8 + math.pi / 8
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.06, s * 0.06, 0.03), (c * 0.102, s * 0.102, 0.09), (c * 0.102, s * 0.102, 0.23), (c * 0.06, s * 0.06, 0.29)], 0.005, 4), "brass")
        for z in (0.12, 0.17, 0.22):
            a.add(sphere(0.008, (c * 0.104, s * 0.104, z), segments=6, rings=4), "brass")
    a.add(lathe([(0.065, 0.0), (0.05, 0.05), (0.0, 0.1)], at=(0, 0, 0.29), segments=8), "brass")
    a.add(torus(0.02, 0.004, at=(0, 0, 0.4), segments=10, minor_segments=3, rot=(math.pi / 2, 0, 0)), "brass")


def rug_(a):
    # Kilim rug with stepped diamonds in rust, mustard, plum and cream, tasselled ends.
    rug(a, 2.4, 1.6, "rust", border="plum", fringe="macrame")
    for k in range(4):
        x = -0.85 + k * 0.57
        for s, mat in ((0.24, "mustard"), (0.17, "cream"), (0.1, "plum"), (0.04, "emerald")):
            a.add(prism([(0.0, -s * 1.5), (s, 0.0), (0.0, s * 1.5), (-s, 0.0)], 0.003, at=(x, 0, 0.0135 + 0.0005 * (0.3 - s) * 10), axis="Z"), mat)
    for sy in (-1, 1):
        for k in range(20):
            a.add(prism([(-0.03, 0.0), (0.03, 0.0), (0.0, sy * 0.05)], 0.003, at=(-1.0 + k * 0.105, sy * 0.62, 0.0135), axis="Z"), "mustard")


def wall_art(a):
    # Macramé wall hanging: a driftwood dowel with knotted cords and a fringe.
    a.add(cylinder(0.018, 0.8, (0, 0, 0.95), segments=10, axis="X"), "wood_mid")
    a.add(tube([(-0.35, 0, 0.95), (0, 0, 1.15), (0.35, 0, 0.95)], 0.004, 4), "macrame")
    n = 16
    for k in range(n):
        x = -0.3 + 0.6 * k / (n - 1)
        depth = 0.55 + 0.2 * math.cos(math.pi * (k / (n - 1) - 0.5))
        a.add(cylinder(0.006, depth, (x, 0, 0.95 - depth / 2), segments=4), "macrame")
    for row in range(5):
        z = 0.85 - row * 0.08
        for k in range(row, n - 1 - row, 2):
            x = -0.3 + 0.6 * (k + 0.5) / (n - 1)
            a.add(sphere(0.018, (x, -0.005, z), scale=(1.3, 0.6, 1), segments=6, rings=4), "macrame")
    for k in range(4):
        a.add(sphere(0.02, (-0.15 + k * 0.1, -0.01, 0.62), segments=8, rings=5), ("terracotta", "mustard")[k % 2])


def plant(a):
    # Bird-of-paradise style palm in a terracotta pot with a woven plant belly basket.
    plant_in(a, "palm", "terracotta", seed=17, scale=1.25, pot_shape="belly", pot_r=0.2, pot_h=0.34)
    for k in range(4):
        a.add(torus(0.205, 0.008, at=(0, 0, 0.06 + k * 0.07), segments=24, minor_segments=3), "macrame")


def dining_table(a):
    # Round mango-wood table on a carved hourglass pedestal.
    a.add(cylinder(0.6, 0.04, (0, 0, 0.74), segments=40, bevel=0.01), "teak")
    a.add(lathe([(0.35, 0.0), (0.33, 0.04), (0.14, 0.12), (0.09, 0.35), (0.14, 0.6), (0.3, 0.68), (0.32, 0.72)], segments=24), "teak")
    for z in (0.2, 0.35, 0.5):
        a.add(torus(0.1 + 0.02 * abs(z - 0.35) * 10, 0.01, at=(0, 0, z), segments=20, minor_segments=3), "wood_dark")
    a.add(cylinder(0.15, 0.01, (0, 0, 0.765), segments=24), "macrame")
    for k in range(3):
        a.add(cylinder(0.025, 0.1 + 0.05 * k, (-0.05 + 0.05 * k, 0.02 * k, 0.77 + 0.05 + 0.025 * k), segments=10), ("terracotta", "mustard", "plum")[k])


def dining_chair(a):
    # Rattan loop chair: bent cane frame with a woven back and a round seat cushion.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.22, -0.22, 0.0), (sx * 0.22, -0.2, 0.44), (sx * 0.23, 0.0, 0.46), (sx * 0.22, 0.2, 0.44), (sx * 0.22, 0.22, 0.0)], 0.016, 8), "rattan")
    a.box("rattan", (0.46, 0.44, 0.03), (0, 0, 0.45))
    loop = [(math.cos(t) * 0.24, 0.2 + 0.05 * math.sin(t) * 0, 0.46 + 0.36 * math.sin(t) ** 0.8 if math.sin(t) > 0 else 0.46) for t in [math.pi * k / 18 for k in range(19)]]
    a.add(tube(loop, 0.016, 8), "rattan")
    for k in range(1, 10):
        x = -0.24 + 0.48 * k / 10
        top = 0.46 + 0.36 * max(0.0, 1 - (x / 0.24) ** 2) ** 0.4
        a.add(cylinder(0.005, top - 0.47, (x, 0.2, 0.47 + (top - 0.47) / 2), segments=4), "wicker")
    a.add(cylinder(0.2, 0.05, (0, -0.02, 0.49), segments=20, bevel=0.02), "emerald")


def sideboard(a):
    # Painted sideboard with mosaic tile doors in jewel colours, on turned teak legs.
    w, d, h = 1.5, 0.45, 0.82
    leg_set(a, "teak", w, d, 0.16, style="turned", inset=0.06, thick=0.06)
    a.box("teak", (w, d, h - 0.16), (0, 0, 0.16 + (h - 0.16) / 2), bevel=0.006)
    cols = ("teal", "mustard", "terracotta", "cream", "emerald", "plum")
    for door in range(3):
        cx = -w / 3 + door * w / 3
        a.box("teal", (w / 3 - 0.02, 0.02, h - 0.22), (cx, -d / 2 - 0.01, 0.16 + (h - 0.16) / 2))
        for i in range(5):
            for j in range(6):
                a.box(cols[(i * 2 + j + door) % 6], (0.075, 0.006, 0.075), (cx - 0.18 + i * 0.09, -d / 2 - 0.024, 0.24 + j * 0.088))
        a.add(sphere(0.016, (cx + 0.2 * (1 if door < 2 else -1), -d / 2 - 0.035, 0.5), segments=8, rings=5), "brass")
    a.add(lathe([(0.06, 0.0), (0.1, 0.1), (0.05, 0.22), (0.07, 0.26)], at=(-0.5, 0.0, h), segments=16), "terracotta")
    for k in range(5):
        a.add(tube([(-0.5, 0.0, h + 0.24), (-0.5 + math.cos(k) * 0.15, math.sin(k) * 0.1, h + 0.55)], 0.004, 4), "stem")
        a.add(sphere(0.04, (-0.5 + math.cos(k) * 0.15, math.sin(k) * 0.1, h + 0.58), scale=(0.6, 0.6, 1.8), segments=6, rings=5), "macrame")


def pendant_lamp(a):
    # Big woven rattan bell pendant.
    ceiling_cord(a, 1.0, 0.55, canopy="rattan", cord="macrame")
    a.add(lathe([(0.04, 0.0), (0.1, -0.03), (0.22, -0.15), (0.3, -0.3), (0.32, -0.36), (0.3, -0.37), (0.0, -0.05)], at=(0, 0, 0.56), segments=28), "rattan")
    prof = [(0.04, 0.0), (0.1, -0.03), (0.22, -0.15), (0.3, -0.3), (0.32, -0.36)]
    for k in range(7):
        dz = -0.02 - k * 0.05
        for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
            if z1 <= dz <= z0:
                r = r0 + (r1 - r0) * (dz - z0) / (z1 - z0)
                a.add(torus(r + 0.006, 0.008, at=(0, 0, 0.56 + dz), segments=28, minor_segments=3), "wood_mid")
                break
    for k in range(16):
        ang = 2 * math.pi * k / 16
        a.add(tube([(math.cos(ang) * (r0 + 0.006), math.sin(ang) * (r0 + 0.006), 0.56 + z0) for r0, z0 in prof], 0.005, 4), "wood_mid")
    a.add(sphere(0.05, (0, 0, 0.26), segments=10, rings=6), "lamp_glow")


def bed_double(a):
    # Low teak platform bed with an arched rattan headboard, mustard and terracotta layers, many pillows.
    w, l = 1.6, 2.05
    a.box("teak", (w + 0.1, l + 0.05, 0.22), (0, 0, 0.11), bevel=0.02)
    bed_linen(a, w, l, 0.46, duvet="mustard", sheet="macrame", pillows=("terracotta", "macrame"), throw="plum")
    arch = [(math.cos(t) * (w / 2 + 0.1), math.sin(t) * 0.75) for t in [math.pi * k / 20 for k in range(21)]]
    a.add(prism([(w / 2 + 0.1, 0.0)] + [(u, v + 0.45) for u, v in arch] + [(-(w / 2 + 0.1), 0.0)], 0.05, at=(0, l / 2 + 0.03, 0), axis="Y"), "rattan")
    for k in range(1, 20):
        t = math.pi * k / 20
        a.add(tube([(0, l / 2 + 0.0, 0.5), (math.cos(t) * (w / 2 + 0.05), l / 2, 0.45 + math.sin(t) * 0.7)], 0.006, 4), "wicker")
    _pillows(a, 3, -0.45, 0.45, l / 2 - 0.45, 0.66, seed=4, size=0.36)
    _tassel_fringe(a, -0.8, 0.8, -l / 2 + 0.13, 0.48, mat="plum", n=14)


def nightstand(a):
    # Round woven rattan drum bedside with a lid and a brass lantern.
    a.add(lathe([(0.0, 0.0), (0.22, 0.0), (0.24, 0.05), (0.24, 0.5), (0.23, 0.52), (0.0, 0.52)], segments=24), "rattan")
    for k in range(10):
        a.add(torus(0.242, 0.006, at=(0, 0, 0.06 + k * 0.045), segments=24, minor_segments=3), "wicker")
    a.add(cylinder(0.25, 0.03, (0, 0, 0.535), segments=24, bevel=0.008), "rattan")
    a.add(cylinder(0.06, 0.18, (0.08, 0.02, 0.64), segments=8), "lamp_glow")
    a.add(cylinder(0.065, 0.02, (0.08, 0.02, 0.74), segments=8), "brass")
    a.add(cylinder(0.065, 0.02, (0.08, 0.02, 0.56), segments=8), "brass")


def wardrobe(a):
    # Teak wardrobe with cane-webbed doors and turned legs.
    w, d, h = 1.1, 0.58, 1.95
    leg_set(a, "teak", w, d, 0.15, style="turned", inset=0.06, thick=0.06)
    a.box("teak", (w, d, h - 0.15), (0, 0, 0.15 + (h - 0.15) / 2), bevel=0.006)
    a.box("teak", (w + 0.05, d + 0.03, 0.04), (0, -0.01, h - 0.02), bevel=0.008)
    for sx in (-1, 1):
        _cane(a, sx * w / 4, -d / 2 - 0.01, 0.15 + (h - 0.15) / 2, w / 2 - 0.03, h - 0.25)
        a.add(sphere(0.018, (sx * 0.05, -d / 2 - 0.035, 1.05), segments=8, rings=5), "brass")


def dresser(a):
    # Painted teal chest of drawers with brass knobs and a stencilled flower on each drawer.
    cabinet(a, 1.0, 0.46, 0.95, body="teal", front="teal", top="teak", columns=(("drawer", "drawer", "drawer", "drawer"),),
            leg_h=0.12, legs="turned", leg_mat="teak", handle="knob", handle_mat="brass")
    for k in range(4):
        z = 0.12 + 0.015 + (0.95 - 0.12 - 0.025 - 0.03) / 4 * (k + 0.5)
        for sx in (-1, 1):
            for p in range(5):
                ang = 2 * math.pi * p / 5
                a.add(sphere(0.014, (sx * 0.3 + math.cos(ang) * 0.02, -0.25, z + math.sin(ang) * 0.02), scale=(1, 0.3, 1), segments=6, rings=4), "mustard")
    a.add(lathe([(0.05, 0.0), (0.08, 0.1), (0.05, 0.2)], at=(-0.3, 0.0, 0.95), segments=14), "terracotta")
    a.add(sphere(0.1, (-0.3, 0.0, 1.22), scale=(1.2, 1.2, 1), segments=10, rings=7), "leaf")


def desk(a):
    # Teak writing desk with a cane-front drawer, rattan legs, a plant and a lantern.
    a.box("teak", (1.2, 0.6, 0.035), (0, 0, 0.74), bevel=0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.022, 0.72, (sx * 0.55, sy * 0.25, 0.36), segments=8), "rattan")
            for k in range(4):
                a.add(torus(0.024, 0.004, at=(sx * 0.55, sy * 0.25, 0.15 + k * 0.15), segments=8, minor_segments=3), "wicker")
    a.box("teak", (0.8, 0.5, 0.1), (0, 0, 0.67))
    _cane(a, 0, -0.26, 0.67, 0.75, 0.08)
    start = len(a.parts)
    plant_in(a, "pothos", "terracotta", seed=21, pot_r=0.07, pot_h=0.1)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((-0.45, 0.15, 0.7575)), verts=bm.verts)
    books(a, 0.3, 0.12, 0.7575, 4, ("plum", "mustard", "emerald"), h=0.2, t=0.035, lean=0.25)


def desk_chair(a):
    # Cane-back wooden chair with an emerald seat pad.
    for sx in (-1, 1):
        a.add(cylinder(0.018, 0.45, (sx * 0.2, -0.2, 0.225), segments=8), "teak")
        a.add(tube([(sx * 0.2, 0.2, 0.0), (sx * 0.2, 0.2, 0.45), (sx * 0.19, 0.24, 0.88)], 0.018, 8), "teak")
    a.box("teak", (0.44, 0.44, 0.03), (0, 0, 0.46))
    a.add(cushion((0.4, 0.4, 0.05), (0, 0, 0.5), round_=0.02, crown=0.25), "emerald")
    _cane(a, 0, 0.23, 0.69, 0.36, 0.3)


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Boho velvet sofa", "Low terracotta velvet sofa piled with jewel pillows and a tasselled kilim throw."),
    item("armchair", armchair, "Peacock chair", "Rattan peacock chair with a fan back and mustard and emerald cushions."),
    item("coffee_table", coffee_table, "Moroccan tray table", "Engraved brass tray on a folding wood stand with tea glasses and a vase."),
    item("side_table", side_table, "Ceramic garden stool", "Emerald glazed garden stool with gold studs."),
    item("tv_unit", tv_unit, "Cane TV cabinet", "Teak cabinet with cane-webbed doors, a trailing pothos and candles."),
    item("bookshelf", bookshelf, "Bamboo étagère", "Bamboo shelves with baskets, trailing plants, books and pottery."),
    item("floor_lamp", floor_lamp, "Rattan ball lamp", "Rattan floor lamp with a woven ball shade."),
    item("table_lamp", table_lamp, "Moroccan lantern lamp", "Faceted brass lantern lamp with pierced panels."),
    item("rug", rug_, "Kilim rug", "Rust kilim with stepped diamonds and tasselled ends."),
    item("wall_art", wall_art, "Macramé hanging", "Macramé wall hanging on a driftwood dowel with beads."),
    item("plant", plant, "Bird of paradise", "Tall palm in a terracotta pot wrapped in macramé."),
    item("dining_table", dining_table, "Mango pedestal table", "Round mango wood table on a carved hourglass pedestal with candles."),
    item("dining_chair", dining_chair, "Rattan loop chair", "Rattan loop-back chair with an emerald seat cushion."),
    item("sideboard", sideboard, "Mosaic sideboard", "Sideboard with jewel mosaic doors, a terracotta vase and pampas."),
    item("pendant_lamp", pendant_lamp, "Woven bell pendant", "Large woven rattan bell pendant."),
    item("bed_double", bed_double, "Rattan arch bed", "Low teak bed with an arched rattan headboard, layered mustard and plum."),
    item("nightstand", nightstand, "Rattan drum bedside", "Round woven rattan bedside with a brass lantern."),
    item("wardrobe", wardrobe, "Cane wardrobe", "Teak wardrobe with cane-webbed doors on turned legs."),
    item("dresser", dresser, "Painted teal dresser", "Teal chest with brass knobs, stencilled flowers and a plant."),
    item("desk", desk, "Boho writing desk", "Teak desk on wrapped rattan legs with a cane drawer and a pothos."),
    item("desk_chair", desk_chair, "Cane-back chair", "Teak chair with a cane back and an emerald seat pad."),
])

from families.style_common import attach  # noqa: E402
from families.style_bohemian_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
