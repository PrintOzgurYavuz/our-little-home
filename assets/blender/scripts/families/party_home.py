"""Backlog batches 19-24: the birthday, living-room and bedroom extras,
children's rooms, kitchen counter and garden extras."""

import math

import bmesh
from mathutils import Matrix, Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import cabinet, flower, leaf_crown, leg_set, pot, shade, stem, table_top, turned_leg, upholstered_seat


def _flame(a, x, y, z, h=0.03):
    a.add(cylinder(0.0015, 0.01, (x, y, z + 0.005), segments=4), "charcoal")
    a.add(lathe([(0.0, 0.0), (0.007, 0.008), (0.0, h)], at=(x, y, z + 0.008), segments=8), "fire_glow")


# --- Birthday cakes (0.35 x 0.35 x 0.35) ---------------------------------------------


def birthday_cake_01(a):
    # Two-tier cream cake with pink drips, berries and lit candles on a glass-and-brass stand.
    a.add(lathe([(0.08, 0.0), (0.08, 0.01), (0.02, 0.03), (0.015, 0.08), (0.17, 0.09), (0.17, 0.1), (0.0, 0.1)], segments=32), "brass")
    a.add(cylinder(0.14, 0.1, (0, 0, 0.15), segments=32, bevel=0.01), "cream")
    a.add(cylinder(0.095, 0.08, (0, 0, 0.24), segments=28, bevel=0.01), "cream")
    for r_, z_top, n in ((0.14, 0.2, 18), (0.095, 0.28, 13)):
        a.add(torus(r_ - 0.003, 0.012, at=(0, 0, z_top - 0.002), segments=28, minor_segments=5), "pink_light")
        rr = rng(int(r_ * 1000))
        for k in range(n):
            ang = 2 * math.pi * k / n
            ln = rr.uniform(0.02, 0.05)
            a.add(sphere(0.012, (math.cos(ang) * (r_ + 0.002), math.sin(ang) * (r_ + 0.002), z_top - ln / 2), scale=(1, 1, ln / 0.024), segments=6, rings=4), "pink_light")
    for k in range(9):
        ang = 2 * math.pi * k / 9
        mat = ("rust", "navy", "rose")[k % 3]
        a.add(sphere(0.012, (math.cos(ang) * 0.065, math.sin(ang) * 0.065, 0.29), segments=8, rings=5), mat)
    for k in range(5):
        ang = 2 * math.pi * k / 5 + 0.3
        x, y = math.cos(ang) * 0.035, math.sin(ang) * 0.035
        a.add(cylinder(0.005, 0.06, (x, y, 0.31), segments=6), ("pink_fabric", "sage", "flower_yellow", "denim", "white_paint")[k])
        _flame(a, x, y, 0.34)


def birthday_cake_02(a):
    # Round chocolate cake on a plate: sprinkles, cream swirls and a heart topper.
    a.add(cylinder(0.17, 0.012, (0, 0, 0.006), segments=32, bevel=0.004), "ceramic_white")
    a.add(cylinder(0.13, 0.12, (0, 0, 0.072), segments=32, bevel=0.012), "wood_dark")
    a.add(cylinder(0.131, 0.012, (0, 0, 0.07), segments=32), "cream")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        a.add(lathe([(0.016, 0.0), (0.012, 0.012), (0.0, 0.028)], at=(math.cos(ang) * 0.105, math.sin(ang) * 0.105, 0.132), segments=8), "cream")
    rr = rng(19)
    for k in range(40):
        ang, rad = rr.uniform(0, 2 * math.pi), rr.uniform(0.0, 0.085)
        a.box(("pink_fabric", "flower_yellow", "sage", "white_paint")[k % 4], (0.012, 0.004, 0.004),
              (math.cos(ang) * rad, math.sin(ang) * rad, 0.134), rot=(0, 0, rr.uniform(0, 3.1)))
    heart = []
    for k in range(24):
        t = 2 * math.pi * k / 24
        heart.append((0.004 * 16 * math.sin(t) ** 3, 0.004 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))))
    a.add(prism(heart, 0.008, at=(0, 0, 0.23), axis="Y"), "rose")
    for sx in (-1, 1):
        a.add(cylinder(0.002, 0.08, (sx * 0.02, 0, 0.17), segments=4), "brass")
    for k in range(3):
        x = -0.06 + k * 0.06
        a.add(cylinder(0.005, 0.05, (x, 0.05, 0.157), segments=6), "pink_light")
        _flame(a, x, 0.05, 0.182)


# --- Balloons (0.60 x 0.60 x 1.80) --------------------------------------------------------


def _balloon(a, x, y, z, r, mat, heart=False):
    if heart:
        # Puffy foil heart: stacked heart prisms, thickest in the middle, facing front (-Y).
        def _heart(k):
            pts = []
            for i in range(28):
                t = 2 * math.pi * i / 28
                pts.append((x + k * r * 0.07 * 16 * math.sin(t) ** 3,
                            z + k * r * 0.07 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))))
            return pts
        for k, th in ((1.0, 0.06), (0.86, 0.11), (0.66, 0.15)):
            a.add(prism(_heart(k), th, at=(0, y, 0), axis="Y"), mat)
        return z - r * 0.07 * 17
    a.add(sphere(r, (x, y, z), scale=(1, 1, 1.15), segments=16, rings=12), mat)
    a.add(lathe([(0.0, 0.0), (0.012, 0.012), (0.006, 0.02)], at=(x, y, z - r * 1.15 - 0.018), segments=8), mat)
    return z - r * 1.15 - 0.018


def balloons_01(a):
    # Five round balloons on strings tied to a little weight.
    a.add(cylinder(0.05, 0.06, (0, 0, 0.03), segments=14, bevel=0.01), "brass")
    spots = [(0.0, 0.0, 1.62, "pink_fabric"), (0.2, 0.06, 1.5, "flower_yellow"), (-0.19, 0.05, 1.48, "sage"), (0.1, -0.16, 1.38, "denim"), (-0.08, 0.18, 1.33, "cream")]
    for x, y, z, mat in spots:
        bottom = _balloon(a, x, y, z, 0.15, mat)
        a.add(tube([(x, y, bottom), (x * 0.5, y * 0.5, bottom * 0.6), (0.0, 0.0, 0.06)], 0.002, 4), "linen_shadow")


def balloons_02(a):
    # Rose heart balloons and gold round ones on ribbons, tied to a gift-box weight.
    a.box("pink_light", (0.1, 0.1, 0.08), (0, 0, 0.04), bevel=0.006)
    a.box("brass", (0.104, 0.02, 0.084), (0, 0, 0.04))
    spots = [(0.0, 0.0, 1.62, "rose", True), (0.22, 0.05, 1.48, "brass", False), (-0.2, 0.04, 1.46, "rose", True), (0.06, -0.18, 1.35, "brass", False), (-0.06, 0.2, 1.32, "pink_light", True)]
    for x, y, z, mat, heart in spots:
        bottom = _balloon(a, x, y, z, 0.15, mat, heart=heart)
        a.add(tube([(x, y, bottom), (x * 0.4, y * 0.4, bottom * 0.55), (0.0, 0.0, 0.08)], 0.002, 4), "cream")


# --- Party decor ------------------------------------------------------------------------


def party_decor_01(a):
    # Bunting garland strung between two little posts.
    for sx in (-1, 1):
        a.add(cylinder(0.08, 0.03, (sx * 0.9, 0, 0.015), segments=12, bevel=0.006), "stone")
        a.add(cylinder(0.012, 1.4, (sx * 0.9, 0, 0.73), segments=8), "white_paint")
        a.add(sphere(0.022, (sx * 0.9, 0, 1.44), segments=8, rings=6), "brass")
    pts = [(-0.9 + 1.8 * k / 20, 0, 1.38 - 0.18 * math.sin(math.pi * k / 20)) for k in range(21)]
    a.add(tube(pts, 0.003, 4), "linen_shadow")
    cols = ("pink_fabric", "sage", "flower_yellow", "cream", "denim", "terracotta")
    for k in range(1, 20, 2):
        x, _, z = pts[k]
        a.add(prism([(-0.05, 0.0), (0.05, 0.0), (0.0, -0.11)], 0.004, at=(x, 0, z - 0.003), axis="Y"), cols[(k // 2) % 6])


def party_decor_02(a):
    # Brass champagne bucket with ice, a bottle and two coupe glasses on a small tray.
    a.add(cylinder(0.2, 0.012, (0, 0, 0.006), segments=28, bevel=0.004), "brass")
    a.add(lathe([(0.08, 0.012), (0.1, 0.05), (0.11, 0.2), (0.115, 0.22)], at=(-0.05, 0, 0), segments=24, cap_top=False), "brass")
    for sx in (-1, 1):
        a.add(torus(0.025, 0.005, at=(-0.05 + sx * 0.115, 0, 0.17), segments=10, minor_segments=4, rot=(math.pi / 2, 0, 0)), "brass")
    for k in range(7):
        ang = 2 * math.pi * k / 7
        a.box("glass", (0.04, 0.04, 0.035), (-0.05 + math.cos(ang) * 0.07, math.sin(ang) * 0.07, 0.2), rot=(0.3 * k, 0.2, 0.5 * k), bevel=0.008)
    bottle = lathe([(0.04, 0.0), (0.04, 0.2), (0.015, 0.26), (0.013, 0.31), (0.016, 0.32)], segments=16)
    bmesh.ops.rotate(bottle, cent=(0, 0, 0), matrix=Matrix.Rotation(0.25, 3, "Y"), verts=bottle.verts)
    bmesh.ops.translate(bottle, vec=Vector((-0.05, 0, 0.06)), verts=bottle.verts)
    a.add(bottle, "leaf_dark")
    a.add(cylinder(0.018, 0.05, (-0.05 + 0.3 * math.sin(0.25), 0, 0.06 + 0.3 * math.cos(0.25)), segments=10, rot=(0, 0.25, 0)), "brass")
    a.box("cream", (0.06, 0.004, 0.06), (-0.05 + 0.15 * math.sin(0.25), -0.04, 0.06 + 0.15 * math.cos(0.25)), rot=(0, 0.25, 0))
    for x in (0.1, 0.16):
        a.add(lathe([(0.03, 0.0), (0.03, 0.004), (0.004, 0.01), (0.004, 0.1), (0.045, 0.12), (0.05, 0.14)], at=(x, 0.06 if x < 0.15 else -0.05, 0.012), segments=16, cap_top=False), "glass")
        a.add(cylinder(0.04, 0.004, (x, 0.06 if x < 0.15 else -0.05, 0.142), segments=14), "flower_yellow")

# --- Poufs (0.55 x 0.55 x 0.42) -------------------------------------------------------


def _ring_pts(w, d, r, z):
    pts = [(x, y, z) for x, y in rounded_rect(w, d, r, steps=3)]
    return pts + [pts[0]]


def pouf_01(a):
    # Chunky knitted round pouf: barrel body wrapped in raised cable ribs, button in the top.
    prof = [(0.0, 0.0), (0.22, 0.0), (0.26, 0.04), (0.275, 0.2), (0.265, 0.34), (0.23, 0.4), (0.12, 0.42), (0.0, 0.42)]
    a.add(lathe(prof, segments=32), "cream")
    n = 18
    for k in range(n):
        ang = 2 * math.pi * k / n
        c, s = math.cos(ang), math.sin(ang)
        pts = [(c * (r_ + 0.006), s * (r_ + 0.006), z) for r_, z in prof[1:-1]]
        a.add(tube(pts, 0.016, 6), "linen")
    a.add(torus(0.06, 0.012, at=(0, 0, 0.418), segments=16, minor_segments=5), "linen")
    a.add(sphere(0.022, (0, 0, 0.42), scale=(1, 1, 0.6), segments=10, rings=6), "linen_shadow")


def pouf_02(a):
    # Tan leather ottoman cube with contrast piping and a stitched seam band.
    a.add(cushion((0.5, 0.5, 0.4), (0, 0, 0.215), round_=0.04, crown=0.08), "leather_tan")
    for z in (0.03, 0.4):
        a.add(tube(_ring_pts(0.49, 0.49, 0.05, z), 0.008, 6), "leather_dark")
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.02, 0.016, (sx * 0.2, sy * 0.2, 0.008), segments=8), "leather_dark")
    a.box("leather_dark", (0.12, 0.02, 0.035), (0, -0.252, 0.3), bevel=0.008)


def pouf_03(a):
    # Round velvet ottoman, deep-buttoned top, on four brass tapered feet with a brass band.
    a.add(cylinder(0.27, 0.025, (0, 0, 0.1), segments=32), "brass")
    a.add(lathe([(0.0, 0.11), (0.27, 0.11), (0.275, 0.3), (0.26, 0.37), (0.2, 0.405), (0.0, 0.415)], segments=32), "velvet")
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        x, y = math.cos(ang) * 0.2, math.sin(ang) * 0.2
        a.add(cylinder(0.012, 0.09, (x, y, 0.045), r2=0.02, segments=10), "brass")
    a.add(sphere(0.014, (0, 0, 0.412), scale=(1, 1, 0.6), segments=8, rings=5), "brass")
    for ring, n in ((0.1, 6), (0.19, 12)):
        for k in range(n):
            ang = 2 * math.pi * k / n + (0.26 if n == 12 else 0)
            z = 0.405 if ring < 0.15 else 0.385
            a.add(sphere(0.012, (math.cos(ang) * ring, math.sin(ang) * ring, z), scale=(1, 1, 0.6), segments=8, rings=5), "brass")
            a.add(sphere(0.02, (math.cos(ang) * ring, math.sin(ang) * ring, z - 0.004), scale=(1, 1, 0.35), segments=8, rings=5), "plush")


# --- Bar carts (0.80 x 0.45 x 0.85) ----------------------------------------------------


def _bottle(a, x, y, z, h, r, glass, cap="brass"):
    a.add(lathe([(r, 0.0), (r, h * 0.62), (r * 0.35, h * 0.8), (r * 0.3, h * 0.95)], at=(x, y, z), segments=12), glass)
    a.add(cylinder(r * 0.36, h * 0.08, (x, y, z + h * 0.97), segments=8), cap)


def _tumbler(a, x, y, z, mat="glass"):
    a.add(lathe([(0.032, 0.0), (0.035, 0.08), (0.032, 0.08), (0.028, 0.008), (0.0, 0.008)], at=(x, y, z), segments=12, cap_bottom=True, cap_top=False), mat)


def bar_cart_01(a):
    # Brass two-tier bar cart: mirror trays with gallery rails, loop handle, wheels; bottles below, glasses above.
    w, d = 0.7, 0.42
    for tz in (0.2, 0.6):
        a.box("mirror", (w, d, 0.012), (0, 0, tz))
        a.add(tube(_ring_pts(w, d, 0.02, tz + 0.045), 0.006, 6), "brass")
        a.add(tube(_ring_pts(w, d, 0.02, tz + 0.006), 0.01, 6), "brass")
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - 0.01), sy * (d / 2 - 0.01)
            top = 0.85 if sx > 0 else 0.66
            a.add(cylinder(0.011, top - 0.08, (x, y, 0.08 + (top - 0.08) / 2), segments=10), "brass")
            if sx < 0:
                a.add(torus(0.045, 0.012, at=(x, y, 0.06), segments=16, minor_segments=5, rot=(math.pi / 2, 0, 0)), "rubber")
                a.add(cylinder(0.015, 0.03, (x, y, 0.06), segments=8, axis="Y"), "brass")
            else:
                a.add(sphere(0.022, (x, y, 0.07), segments=8, rings=6), "brass")
    hx = w / 2 - 0.01
    a.add(tube([(hx, -d / 2 + 0.01, 0.85), (hx + 0.06, -d / 2 + 0.03, 0.85), (hx + 0.06, d / 2 - 0.03, 0.85), (hx, d / 2 - 0.01, 0.85)], 0.012, 8), "brass")
    for k, (mat, h) in enumerate((("leaf_dark", 0.3), ("ochre", 0.26), ("glass", 0.28), ("rose", 0.24))):
        _bottle(a, -0.24 + k * 0.15, 0.04 * (-1) ** k, 0.206, h, 0.04, mat)
    a.add(lathe([(0.06, 0.0), (0.065, 0.09), (0.04, 0.14), (0.018, 0.16), (0.022, 0.19)], at=(-0.2, 0.05, 0.606), segments=14), "glass")
    a.add(sphere(0.022, (-0.2, 0.05, 0.81), segments=8, rings=6), "glass")
    for k in range(4):
        _tumbler(a, 0.0 + (k % 2) * 0.08, -0.06 + (k // 2) * 0.09, 0.606)
    a.add(cylinder(0.07, 0.01, (0.22, 0.0, 0.611), segments=16), "wood_walnut")
    for k in range(3):
        a.add(sphere(0.03, (0.2 + 0.03 * k, -0.01 + 0.02 * (k % 2), 0.64), segments=10, rings=6), ("flower_yellow", "leaf_light", "flower_orange")[k])


def bar_cart_02(a):
    # Oak trolley: lipped tray top, lower shelf, two big spoked wheels at one end and a turned handle.
    w, d = 0.72, 0.42
    for tz, lip in ((0.72, 0.05), (0.26, 0.03)):
        a.box("oak", (w, d, 0.018), (0, 0, tz))
        for sy in (-1, 1):
            a.box("oak", (w, 0.014, lip), (0, sy * (d / 2 - 0.007), tz + lip / 2), bevel=0.003)
        for sx in (-1, 1):
            a.box("oak", (0.014, d, lip), (sx * (w / 2 - 0.007), 0, tz + lip / 2), bevel=0.003)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - 0.02), sy * (d / 2 + 0.012)
            a.box("oak", (0.035, 0.024, 0.74), (x, y, 0.37 + (0.04 if sx < 0 else 0.0)), bevel=0.004)
    for sy in (-1, 1):
        y = sy * (d / 2 + 0.035)
        x = -w / 2 + 0.02
        a.add(torus(0.15, 0.018, at=(x, y, 0.16), segments=24, minor_segments=6, rot=(math.pi / 2, 0, 0)), "wood_dark")
        a.add(cylinder(0.025, 0.04, (x, y, 0.16), segments=10, axis="Y"), "metal_black")
        for k in range(6):
            ang = math.pi * k / 6
            a.box("oak", (0.29, 0.012, 0.016), (x, y, 0.16), rot=(0, ang, 0))
    a.add(cylinder(0.012, d + 0.1, (-w / 2 + 0.02, 0, 0.16), segments=8, axis="Y"), "metal_black")
    a.add(cylinder(0.016, d + 0.04, (w / 2 + 0.03, 0, 0.82), segments=10, axis="Y"), "oak")
    for sy in (-1, 1):
        a.box("oak", (0.05, 0.02, 0.03), (w / 2 + 0.005, sy * (d / 2 + 0.012), 0.82))
    for k in range(3):
        _bottle(a, -0.2 + k * 0.12, 0.05, 0.28, 0.26, 0.036, ("leaf_dark", "glass", "ochre")[k], cap="charcoal")
    a.add(lathe([(0.07, 0.0), (0.1, 0.06), (0.105, 0.065)], at=(0.12, 0.0, 0.73), segments=16, cap_top=False), "ceramic_white")
    for k in range(4):
        a.add(sphere(0.03, (0.1 + 0.03 * (k % 2), -0.02 + 0.03 * (k // 2), 0.775), segments=8, rings=6), ("rust", "flower_yellow", "leaf_light", "rust")[k])
    _tumbler(a, -0.12, -0.06, 0.73)
    _tumbler(a, -0.2, 0.04, 0.73)


# --- Pianos (1.50 x 0.60 x 1.25) ------------------------------------------------------


def _upright(a, body, trim, keys_y=-0.2):
    w = 1.5
    # Main case behind the keys.
    a.box(body, (w, 0.36, 1.2), (0, 0.12, 0.6), bevel=0.006)
    a.box(body, (w + 0.03, 0.4, 0.04), (0, 0.11, 1.22), bevel=0.01)
    # Cheeks and the keybed.
    for sx in (-1, 1):
        a.box(body, (0.06, 0.4, 0.34), (sx * (w / 2 - 0.03), -0.08, 0.84), bevel=0.01)
        a.box(body, (0.08, 0.08, 0.66), (sx * (w / 2 - 0.08), -0.24, 0.33), bevel=0.008)
        a.box(body, (0.12, 0.12, 0.03), (sx * (w / 2 - 0.08), -0.24, 0.015), bevel=0.006)
    a.box(body, (w - 0.12, 0.36, 0.06), (0, -0.1, 0.69), bevel=0.004)
    a.box(body, (w - 0.18, 0.02, 0.1), (0, -0.275, 0.7), bevel=0.004)
    # Keys: 52 naturals, sharps in the usual 2-3 pattern.
    kw, n = 1.24 / 52, 52
    x0 = -0.62 + kw / 2
    for k in range(n):
        a.box("white_paint", (kw - 0.002, 0.14, 0.02), (x0 + k * kw, -0.19, 0.73))
    for k in range(n - 1):
        if (k + 5) % 7 in (0, 1, 3, 4, 5):
            a.box("charcoal", (kw * 0.55, 0.09, 0.022), (x0 + (k + 0.5) * kw, -0.165, 0.745))
    # Fallboard folded back, music desk, lower panel, pedals.
    a.box(body, (w - 0.14, 0.04, 0.16), (0, -0.07, 0.83), bevel=0.004)
    a.box(body, (0.7, 0.025, 0.22), (0, -0.05, 1.03), rot=(-0.15, 0, 0), bevel=0.004)
    a.box(trim, (w - 0.3, 0.01, 0.5), (0, -0.065, 0.36), bevel=0.003)
    a.box(trim, (w - 0.4, 0.012, 0.36), (0, -0.07, 0.36), bevel=0.003)
    a.box(body, (0.4, 0.08, 0.06), (0, -0.09, 0.07), bevel=0.006)
    for k in (-1, 0, 1):
        a.box("brass", (0.03, 0.09, 0.015), (k * 0.07, -0.16, 0.07), rot=(0.12, 0, 0), bevel=0.004)


def _piano_bench(a, mat, y):
    a.add(cushion((0.72, 0.34, 0.06), (0, y, 0.48), round_=0.02, crown=0.1), mat)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.018, 0.45, (sx * 0.31, y + sy * 0.13, 0.225), r2=0.024, segments=8), mat)
    a.box(mat, (0.62, 0.02, 0.06), (0, y, 0.12))


def piano_01(a):
    # Walnut upright with brass pedals, a carved lower panel and its matching bench.
    _upright(a, "wood_walnut", "wood_dark")
    _piano_bench(a, "wood_walnut", -0.62)
    a.add(cushion((0.66, 0.3, 0.04), (0, -0.62, 0.52), round_=0.015, crown=0.15), "leather_dark")
    a.box("cream", (0.22, 0.01, 0.28), (-0.12, -0.075, 1.12), rot=(-0.15, 0, 0))
    a.box("cream", (0.22, 0.01, 0.28), (0.12, -0.075, 1.12), rot=(-0.15, 0, 0))


def piano_02(a):
    # Painted cream upright with brass swing candle holders, a lace runner and a framed photo.
    _upright(a, "appliance_cream", "cream")
    for sx in (-1, 1):
        x = sx * 0.62
        a.add(tube([(x, -0.06, 1.0), (x, -0.14, 1.02), (x + sx * 0.03, -0.18, 1.04)], 0.007, 6), "brass")
        a.add(cylinder(0.035, 0.012, (x + sx * 0.03, -0.18, 1.05), segments=12), "brass")
        a.add(cylinder(0.011, 0.1, (x + sx * 0.03, -0.18, 1.105), segments=8), "cream")
        _flame(a, x + sx * 0.03, -0.18, 1.155)
    a.box("white_paint", (0.9, 0.3, 0.004), (0, 0.12, 1.242))
    # A little framed photo leaning on the lid.
    a.box("brass", (0.14, 0.012, 0.11), (0.45, 0.14, 1.3), rot=(0.18, 0, 0), bevel=0.003)
    a.box("cream", (0.11, 0.004, 0.08), (0.45, 0.133, 1.3), rot=(0.18, 0, 0))


# --- Magazine racks (0.40 x 0.30 x 0.50) ----------------------------------------------


def magazine_rack_01(a):
    # Walnut X-frame with a tan leather sling holding magazines.
    for sx in (-1, 1):
        x = sx * 0.19
        for sy in (-1, 1):
            a.add(tube([(x, sy * 0.15, 0.0), (x, -sy * 0.12, 0.48)], 0.012, 8), "wood_walnut")
    for sy in (-1, 1):
        a.add(cylinder(0.012, 0.4, (0, sy * 0.12, 0.48), segments=10, axis="X"), "brass")
    sling = [(0.12, 0.48), (0.1, 0.3), (0.05, 0.18), (0.0, 0.16), (-0.05, 0.18), (-0.1, 0.3), (-0.12, 0.48)]
    outer = [(y, z) for y, z in sling]
    inner = [(y * 0.9, z + 0.012) for y, z in reversed(sling)]
    a.add(prism(outer + inner, 0.34, axis="X"), "leather_tan")
    mats = ("pink_light", "navy", "cream", "sage")
    for k in range(4):
        a.box(mats[k], (0.3, 0.012, 0.32), (0.0, -0.04 + k * 0.025, 0.33), rot=(0.15 - 0.1 * k, 0, 0))


def magazine_rack_02(a):
    # Round woven basket with rope handles and a knitted throw folded over its rim.
    a.add(lathe([(0.0, 0.0), (0.17, 0.0), (0.2, 0.05), (0.21, 0.42), (0.2, 0.42), (0.19, 0.06), (0.0, 0.015)], segments=28), "wicker")
    for k in range(9):
        z = 0.06 + k * 0.042
        a.add(torus(0.205, 0.008, at=(0, 0, z), segments=28, minor_segments=4), "rattan")
    a.add(torus(0.205, 0.014, at=(0, 0, 0.42), segments=28, minor_segments=5), "rattan")
    for sx in (-1, 1):
        a.add(torus(0.045, 0.01, at=(sx * 0.205, 0, 0.36), segments=12, minor_segments=4, rot=(0, math.pi / 2, 0)), "linen_shadow")
    # Throw: a soft roll inside, falling over the front rim as a draped panel.
    a.add(cushion((0.34, 0.24, 0.12), (0, 0.02, 0.4), round_=0.05, crown=0.3), "sage")
    drape = [(-0.08, 0.46), (-0.13, 0.43), (-0.215, 0.38), (-0.225, 0.2), (-0.235, 0.18), (-0.205, 0.38), (-0.12, 0.42)]
    a.add(prism(drape, 0.26, axis="X"), "sage")
    for k in range(6):
        a.add(cylinder(0.005, 0.04, (-0.11 + k * 0.044, -0.232, 0.165), segments=4), "linen")


# --- Dressing tables (1.10 x 0.45 x 0.78, mirror above) ---------------------------------


def _kidney(w, d, n=40):
    pts = []
    for k in range(n):
        t = 2 * math.pi * k / n
        x, y = w / 2 * math.cos(t), d / 2 * math.sin(t)
        if y < 0:
            y *= 1.0 - 0.5 * math.exp(-(x / (w * 0.22)) ** 2)
        pts.append((x, y))
    return pts


def _skirt(outline, z0, z1, pleat=0.008):
    """Vertical fabric wall along a closed outline with little pleat ripples."""
    bm = bmesh.new()
    lo, hi = [], []
    for k, (x, y) in enumerate(outline):
        ln = math.hypot(x, y) or 1.0
        off = pleat if k % 2 else -pleat
        px, py = x + x / ln * off, y + y / ln * off
        lo.append(bm.verts.new((px * 1.03, py * 1.03, z0)))
        hi.append(bm.verts.new((x, y, z1)))
    n = len(outline)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    bm.faces.new(list(reversed(lo)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def _perfume(a, x, y, z, mat="rose", h=0.08):
    a.add(cylinder(0.022, h * 0.7, (x, y, z + h * 0.35), segments=10, bevel=0.004), mat)
    a.add(sphere(0.014, (x, y, z + h * 0.85), segments=8, rings=5), "brass")


def dressing_table_01(a):
    # Kidney dressing table in a pleated blush skirt, glass-look top, round brass mirror, perfumes.
    out = _kidney(1.1, 0.45)
    a.add(prism(out, 0.03, at=(0, 0, 0.765), axis="Z"), "white_paint")
    a.add(_skirt(out, 0.0, 0.75), "pink_light")
    a.add(tube([(x * 1.005, y * 1.005, 0.748) for x, y in out] + [(out[0][0] * 1.005, out[0][1] * 1.005, 0.748)], 0.008, 5), "rose")
    a.add(torus(0.3, 0.018, at=(0, 0.16, 1.12), segments=36, minor_segments=6, rot=(math.pi / 2, 0, 0)), "brass")
    a.add(cylinder(0.3, 0.01, (0, 0.16, 1.12), segments=36, axis="Y"), "mirror")
    for sx in (-1, 1):
        a.add(cylinder(0.008, 0.36, (sx * 0.3, 0.17, 0.96), segments=8), "brass")
        a.add(sphere(0.02, (sx * 0.3, 0.17, 0.79), segments=8, rings=5), "brass")
    a.add(cylinder(0.1, 0.008, (0.32, -0.02, 0.784), segments=20), "brass")
    for k, mat in enumerate(("rose", "glass", "flower_lilac")):
        _perfume(a, 0.27 + k * 0.05, -0.02 + 0.03 * (k % 2), 0.788, mat, 0.07 + 0.02 * (k % 2))
    a.add(lathe([(0.04, 0.0), (0.05, 0.04), (0.04, 0.09), (0.045, 0.1)], at=(-0.36, 0.0, 0.78), segments=12), "ceramic_white")
    for k in range(3):
        flower(a, (-0.37 + 0.02 * k, 0.0, 0.12 + 0.78 + 0.01 * k), 0.03, ("flower_pink", "flower_cream", "flower_pink")[k])


def dressing_table_02(a):
    # Oak dressing table with three drawers, a tri-fold mirror and a round upholstered stool.
    a.box("oak", (1.1, 0.45, 0.035), (0, 0, 0.76), bevel=0.006)
    leg_set(a, "oak", 1.1, 0.45, 0.745, style="tapered", inset=0.05, thick=0.05)
    a.box("oak", (1.0, 0.36, 0.14), (0, 0, 0.67), bevel=0.003)
    for k, x in enumerate((-0.35, 0.0, 0.35)):
        a.box("oak", (0.3, 0.012, 0.11), (x, -0.185, 0.67), bevel=0.003)
        a.add(sphere(0.013, (x, -0.195, 0.67), segments=8, rings=5), "brass")
    # Tri-fold mirror on a low plinth.
    a.box("oak", (0.86, 0.14, 0.05), (0, 0.12, 0.8025), bevel=0.004)
    a.box("oak", (0.42, 0.03, 0.62), (0, 0.15, 1.14), bevel=0.006)
    a.box("mirror", (0.36, 0.034, 0.56), (0, 0.148, 1.14))
    for sx in (-1, 1):
        ang = sx * 0.45
        cx = sx * (0.21 + 0.11 * math.cos(ang))
        cy = 0.15 - 0.11 * math.sin(abs(ang))
        a.box("oak", (0.22, 0.03, 0.5), (cx, cy, 1.08), rot=(0, 0, ang), bevel=0.005)
        a.box("mirror", (0.17, 0.034, 0.44), (cx, cy - 0.002, 1.08), rot=(0, 0, ang))
    # Stool tucked half under the front.
    a.add(cushion((0.4, 0.4, 0.09), (0, -0.33, 0.44), round_=0.04, crown=0.2), "boucle")
    a.add(cylinder(0.2, 0.04, (0, -0.33, 0.39), segments=24), "oak")
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        x, y = math.cos(ang) * 0.14, -0.33 + math.sin(ang) * 0.14
        a.add(tube([(x * 1.25, -0.33 + (y + 0.33) * 1.25, 0.0), (x, y, 0.38)], 0.014, 8), "oak")


# --- Floor mirrors (0.60 x 0.40 x 1.70) -----------------------------------------------


def _arch(w, h, n=14):
    r = w / 2
    pts = [(r, 0.0), (r, h - r)]
    pts += [(r * math.cos(math.pi * k / n), h - r + r * math.sin(math.pi * k / n)) for k in range(1, n)]
    pts += [(-r, h - r), (-r, 0.0)]
    return pts


def floor_mirror_01(a):
    # Tall arched mirror in a slim black frame, leaning back against the wall.
    tilt = (-0.12, 0, 0)
    a.add(prism(_arch(0.6, 1.7), 0.03, at=(0, 0.1, 0.0), axis="Y", rot=tilt), "metal_black")
    inner = [(x * 0.9, 0.04 + z * (1.62 / 1.7)) for x, z in _arch(0.6, 1.7)]
    a.add(prism(inner, 0.034, at=(0, 0.098, 0.0), axis="Y", rot=tilt), "mirror")
    a.box("rubber", (0.5, 0.03, 0.012), (0, 0.1, 0.006))


def floor_mirror_02(a):
    # Cheval mirror: oval glass swinging between two oak uprights on splayed feet.
    for sx in (-1, 1):
        x = sx * 0.29
        a.add(cylinder(0.02, 1.5, (x, 0.0, 0.79), r2=0.017, segments=10), "oak")
        a.box("oak", (0.05, 0.4, 0.05), (x, 0.0, 0.035), bevel=0.012)
        a.add(sphere(0.026, (x, 0.0, 1.56), segments=10, rings=6), "oak")
        a.add(cylinder(0.022, 0.04, (sx * 0.255, 0.0, 0.95), segments=10, axis="X"), "brass")
    a.add(cylinder(0.014, 0.56, (0, 0.0, 0.2), segments=8, axis="X"), "oak")
    oval = [(0.24 * math.cos(2 * math.pi * k / 40), 0.95 + 0.58 * math.sin(2 * math.pi * k / 40)) for k in range(40)]
    rot = (-0.08, 0, 0)
    a.add(prism([(u, v - 0.95) for u, v in oval], 0.03, at=(0, 0, 0.95), axis="Y", rot=rot), "oak")
    a.add(prism([(u * 0.88, (v - 0.95) * 0.93) for u, v in oval], 0.034, at=(0, -0.002, 0.95), axis="Y", rot=rot), "mirror")


# --- Clothes rail (1.20 x 0.45 x 1.60) ------------------------------------------------


def _garment(a, y_shift, x, mat, kind):
    if kind == "dress":
        poly = [(-0.05, 1.42), (-0.14, 1.36), (-0.12, 1.12), (-0.24, 0.66), (0.24, 0.66), (0.12, 1.12), (0.14, 1.36), (0.05, 1.42)]
    elif kind == "shirt":
        poly = [(-0.05, 1.42), (-0.2, 1.36), (-0.21, 1.2), (-0.17, 1.2), (-0.17, 0.92), (0.17, 0.92), (0.17, 1.2), (0.21, 1.2), (0.2, 1.36), (0.05, 1.42)]
    else:
        poly = [(-0.05, 1.42), (-0.22, 1.35), (-0.24, 0.8), (0.24, 0.8), (0.22, 1.35), (0.05, 1.42)]
    a.add(prism([(u + y_shift, v) for u, v in poly], 0.03, at=(x, 0, 0), axis="X"), mat)
    a.add(tube([(x, -0.18, 1.41), (x, 0.0, 1.5), (x, 0.18, 1.41), (x, -0.18, 1.41)], 0.004, 4), "brass")
    a.add(tube([(x, 0.0, 1.5), (x, 0.0, 1.56), (x, 0.02, 1.575)], 0.004, 4), "brass")


def clothes_rail_01(a):
    # Brass clothes rail on an oak shelf base: dresses, a shirt and a coat; folded knits and a basket below.
    w = 1.2
    a.box("oak", (w, 0.45, 0.03), (0, 0, 0.12), bevel=0.004)
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.02)
        a.box("brass", (0.025, 0.45, 0.025), (x, 0, 0.0125))
        a.add(cylinder(0.014, 1.58, (x, 0, 0.8), segments=10), "brass")
    a.add(cylinder(0.014, w - 0.02, (0, 0, 1.58), segments=10, axis="X"), "brass")
    items = [("dress", "rose"), ("shirt", "cream"), ("coat", "ochre"), ("dress", "navy"), ("shirt", "sage"), ("dress", "pink_light"), ("coat", "linen_shadow")]
    for k, (kind, mat) in enumerate(items):
        _garment(a, 0.0, -0.42 + k * 0.14, mat, kind)
    for k, mat in enumerate(("cream", "rust", "sage")):
        a.box(mat, (0.3, 0.26, 0.05), (-0.3, 0.0, 0.16 + k * 0.05), rot=(0, 0, 0.05 * (k - 1)), bevel=0.015)
    a.add(lathe([(0.0, 0.0), (0.14, 0.0), (0.16, 0.18), (0.15, 0.18), (0.13, 0.01), (0.0, 0.01)], at=(0.3, 0.0, 0.135), segments=20), "wicker")
    for sx in (-1, 1):
        a.box("leather_tan", (0.1, 0.24, 0.05), (0.05 + sx * 0.06, -0.04, 0.16), bevel=0.02)


# --- Children's rooms ------------------------------------------------------------------


def _panel(p1, p2, p3, t=0.006):
    """Thin triangle of cloth between three points (closed, so it shows from both sides)."""
    bm = bmesh.new()
    v1, v2, v3 = Vector(p1), Vector(p2), Vector(p3)
    n = (v2 - v1).cross(v3 - v1).normalized() * (t / 2)
    a = [bm.verts.new(v + n) for v in (v1, v2, v3)]
    b = [bm.verts.new(v - n) for v in (v1, v2, v3)]
    bm.faces.new(a)
    bm.faces.new(list(reversed(b)))
    for i in range(3):
        j = (i + 1) % 3
        bm.faces.new((a[i], b[i], b[j], a[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def teepee_01(a):
    # Linen play tent: five poles, open front with tied-back flaps, a little bunting and a floor cushion.
    apex = Vector((0, 0.03, 1.38))
    angs = [math.radians(d) for d in (-126, -54, 18, 90, 162)]
    base = [Vector((math.cos(t) * 0.6, math.sin(t) * 0.6, 0.0)) for t in angs]
    for b in base:
        top = b + (apex - b) * 1.16
        a.add(tube([tuple(b), tuple(top)], 0.016, 8), "wood_light")
    for i in range(1, 5):
        j = (i + 1) % 5
        a.add(_panel(tuple(base[i]), tuple(base[j]), tuple(apex + Vector((0, 0, -0.03)))), "linen" if i % 2 else "cream")
    # Front flaps folded back to each side.
    for i, side in ((0, 1), (1, -1)):
        b = base[i]
        mid = b + (apex - b) * 0.55
        a.add(_panel(tuple(b), tuple(b + (base[1 - i] - b) * 0.18), tuple(mid)), "linen")
        a.add(torus(0.035, 0.006, at=tuple(b + (apex - b) * 0.35), segments=10, minor_segments=4), "rose")
    # Bunting across the doorway.
    l, r = base[0] + (apex - base[0]) * 0.62, base[1] + (apex - base[1]) * 0.62
    pts = [l + (r - l) * (k / 8) + Vector((0, 0, -0.06 * math.sin(math.pi * k / 8))) for k in range(9)]
    a.add(tube([tuple(p) for p in pts], 0.003, 4), "linen_shadow")
    for k in range(1, 8):
        p = pts[k]
        a.add(prism([(-0.025, 0.0), (0.025, 0.0), (0.0, -0.06)], 0.003, at=(p.x, p.y - 0.004, p.z), axis="Y"), ("pink_fabric", "flower_yellow", "sage", "denim")[k % 4])
    a.add(cylinder(0.42, 0.08, (0, 0.05, 0.04), segments=28, bevel=0.03), "pink_light")
    a.add(cushion((0.32, 0.12, 0.22), (0.12, 0.25, 0.18), round_=0.05, crown=0.25, rot=(0.2, 0, 0.3)), "sage")
    a.add(sphere(0.07, (-0.15, 0.1, 0.15), segments=10, rings=7), "leather_tan")
    for sx in (-1, 1):
        a.add(sphere(0.03, (-0.15 + sx * 0.055, 0.1, 0.21), segments=8, rings=5), "leather_tan")


def toy_chest_01(a):
    # Sage painted toy chest, lid propped open, a teddy, ball and blocks peeking out.
    w, d, h = 0.8, 0.45, 0.48
    a.box("sage", (w, d, 0.03), (0, 0, 0.065))
    for sy in (-1, 1):
        a.box("sage", (w, 0.03, h - 0.05), (0, sy * (d / 2 - 0.015), 0.05 + (h - 0.05) / 2), bevel=0.005)
    for sx in (-1, 1):
        a.box("sage", (0.03, d, h - 0.05), (sx * (w / 2 - 0.015), 0, 0.05 + (h - 0.05) / 2), bevel=0.005)
        a.add(torus(0.04, 0.008, at=(sx * (w / 2 + 0.006), 0, 0.36), segments=12, minor_segments=4, rot=(0, math.pi / 2, 0)), "linen_shadow")
    a.box("sage", (w + 0.02, d + 0.02, 0.06), (0, 0, 0.03), bevel=0.008)
    a.box("white_paint", (0.36, 0.006, 0.2), (0, -d / 2 - 0.003, 0.28), bevel=0.003)
    for k, mat in enumerate(("rose", "flower_yellow", "denim")):
        a.add(prism([(-0.03, 0.0), (0.03, 0.0), (0.0, 0.05)], 0.008, at=(-0.08 + k * 0.08, -d / 2 - 0.008, 0.25), axis="Y"), mat)
    # Lid stands open, leaning back.
    a.box("sage", (w + 0.02, 0.03, d + 0.02), (0, d / 2 + 0.04, h + d / 2 - 0.02), rot=(-0.18, 0, 0), bevel=0.008)
    # Toys.
    a.add(sphere(0.1, (-0.18, 0.02, 0.46), segments=12, rings=8), "leather_tan")
    for sx in (-1, 1):
        a.add(sphere(0.04, (-0.18 + sx * 0.08, 0.02, 0.55), segments=8, rings=6), "leather_tan")
    a.add(sphere(0.035, (-0.18, -0.08, 0.44), segments=8, rings=6), "cream")
    for sx in (-1, 1):
        a.add(sphere(0.012, (-0.18 + sx * 0.035, -0.088, 0.48), segments=6, rings=4), "charcoal")
    a.add(sphere(0.09, (0.12, 0.05, 0.45), segments=14, rings=10), "rose")
    a.add(torus(0.09, 0.01, at=(0.12, 0.05, 0.45), segments=16, minor_segments=4, rot=(0.6, 0.3, 0)), "white_paint")
    for k, mat in enumerate(("flower_yellow", "denim", "rust")):
        a.box(mat, (0.07, 0.07, 0.07), (0.28 - k * 0.04, -0.09 + k * 0.03, 0.46 + 0.03 * k), rot=(0.2 * k, 0.3, 0.4 * k), bevel=0.008)


def _kid_chair(a, x, face, mat):
    # face: +1 faces +X, -1 faces -X. Seat 0.3 high.
    a.box(mat, (0.3, 0.3, 0.025), (x, 0, 0.3), bevel=0.006)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.013, 0.29, (x + sx * 0.12, sy * 0.12, 0.145), segments=8), mat)
    bx = x - face * 0.135
    for sy in (-1, 1):
        a.add(cylinder(0.013, 0.28, (bx, sy * 0.12, 0.45), segments=8), mat)
    a.box(mat, (0.03, 0.29, 0.07), (bx, 0, 0.56), bevel=0.01)
    for k in (-1, 0, 1):
        a.add(cylinder(0.007, 0.2, (bx, k * 0.06, 0.42), segments=6), mat)


def kids_table_01(a):
    # Little round white table with two pastel chairs, paper and crayons on top.
    a.add(cylinder(0.3, 0.025, (0, 0, 0.49), segments=28, bevel=0.006), "white_paint")
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        a.add(tube([(math.cos(ang) * 0.24, math.sin(ang) * 0.24, 0.0), (math.cos(ang) * 0.18, math.sin(ang) * 0.18, 0.48)], 0.016, 8), "wood_light")
    _kid_chair(a, -0.45, 1, "pink_light")
    _kid_chair(a, 0.45, -1, "appliance_mint")
    a.box("white_paint", (0.21, 0.297, 0.002), (-0.05, 0.02, 0.504), rot=(0, 0, 0.2))
    a.add(sphere(0.03, (-0.06, 0.04, 0.506), scale=(1, 1, 0.05), segments=10, rings=4), "flower_yellow")
    for k, mat in enumerate(("rose", "denim", "leaf", "flower_orange")):
        a.add(cylinder(0.005, 0.08, (0.12, -0.08 + k * 0.014, 0.508), segments=6, axis="X", rot=(0, 0, 0.1 * k)), mat)


def rocking_chair_01(a):
    # Oak spindle-back rocking chair with a seat cushion and a knitted throw on one arm.
    for sx in (-1, 1):
        x = sx * 0.26
        pts = [(x, -0.48 + 0.96 * k / 12, 0.03 + 0.9 * (-0.48 + 0.96 * k / 12) ** 2 * (1.0 if k < 6 else 0.55)) for k in range(13)]
        a.add(tube(pts, 0.018, 8), "oak")
        a.add(tube([(x, -0.2, 0.05), (x, -0.22, 0.42)], 0.018, 8), "oak")
        a.add(tube([(x, 0.18, 0.06), (x, 0.2, 0.42)], 0.018, 8), "oak")
        a.add(tube([(x, 0.2, 0.42), (x, 0.26, 1.02)], 0.018, 8), "oak")
        a.add(tube([(x, -0.22, 0.42), (x, -0.24, 0.62)], 0.015, 8), "oak")
        a.box("oak", (0.07, 0.46, 0.025), (x + sx * 0.01, -0.02, 0.63), rot=(0.03, 0, 0), bevel=0.008)
    a.box("oak", (0.56, 0.44, 0.03), (0, -0.01, 0.43), bevel=0.01)
    a.box("oak", (0.56, 0.05, 0.07), (0, 0.265, 1.0), bevel=0.015)
    for k in range(7):
        x = -0.21 + k * 0.07
        a.add(tube([(x, 0.205, 0.45), (x, 0.258, 0.97)], 0.008, 6), "oak")
    a.add(cushion((0.5, 0.42, 0.06), (0, -0.02, 0.475), round_=0.025, crown=0.2), "flower_cream")
    a.add(cushion((0.12, 0.5, 0.05), (0.27, -0.02, 0.665), round_=0.02, crown=0.2), "sage")
    a.box("sage", (0.02, 0.4, 0.22), (0.32, -0.02, 0.55), rot=(0, 0.1, 0), bevel=0.008)


def easel_01(a):
    # Child's A-frame easel: drawing paper with a sun and a house, crayon tray and a paper roll on top.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.3, -0.12, 0.0), (sx * 0.24, 0.0, 1.12)], 0.016, 8), "wood_light")
        a.add(tube([(sx * 0.3, 0.32, 0.0), (sx * 0.24, 0.02, 1.08)], 0.014, 8), "wood_light")
    a.box("white_paint", (0.5, 0.02, 0.5), (0, -0.04, 0.8), rot=(-0.11, 0, 0), bevel=0.004)
    a.box("cream", (0.42, 0.004, 0.4), (0, -0.052, 0.8), rot=(-0.11, 0, 0))
    a.add(cylinder(0.045, 0.004, (-0.1, -0.058, 0.9), segments=14, axis="Y", rot=(-0.11, 0, 0)), "flower_yellow")
    a.box("rose", (0.12, 0.004, 0.1), (0.07, -0.056, 0.72), rot=(-0.11, 0, 0))
    a.add(prism([(-0.075, 0.0), (0.075, 0.0), (0.0, 0.07)], 0.004, at=(0.07, -0.058, 0.77), axis="Y", rot=(-0.11, 0, 0)), "rust")
    a.box("leaf", (0.4, 0.004, 0.03), (0, -0.055, 0.66), rot=(-0.11, 0, 0))
    a.box("wood_light", (0.56, 0.08, 0.02), (0, -0.09, 0.54), bevel=0.003)
    a.box("wood_light", (0.56, 0.01, 0.03), (0, -0.13, 0.555))
    for k, mat in enumerate(("rose", "denim", "leaf", "flower_yellow", "flower_orange")):
        a.add(cylinder(0.006, 0.08, (-0.15 + k * 0.05, -0.09, 0.556), segments=6, axis="X", rot=(0, 0, 0.3)), mat)
    a.add(cylinder(0.04, 0.5, (0, 0.0, 1.13), segments=14, axis="X"), "cream")
    for sx in (-1, 1):
        a.add(cylinder(0.015, 0.02, (sx * 0.255, 0.0, 1.13), segments=8, axis="X"), "wood_light")
    a.box("wood_light", (0.56, 0.02, 0.02), (0, 0.12, 0.4))


# --- Kitchen counter -------------------------------------------------------------------


def _cup(a, x, y, z, mat="ceramic_white", coffee=True):
    a.add(cylinder(0.034, 0.006, (x, y, z + 0.003), segments=14), mat)
    a.add(lathe([(0.02, 0.0), (0.026, 0.05), (0.022, 0.05), (0.017, 0.006), (0.0, 0.006)], at=(x, y, z + 0.006), segments=14, cap_top=False), mat)
    a.add(torus(0.013, 0.004, at=(x + 0.03, y, z + 0.033), segments=10, minor_segments=4, rot=(math.pi / 2, 0, 0)), mat)
    if coffee:
        a.add(cylinder(0.022, 0.004, (x, y, z + 0.046), segments=12), "wood_dark")


def coffee_machine_01(a):
    # Cream espresso machine: chrome drip tray, gauge, steam wand, portafilter and two cups.
    a.box("appliance_cream", (0.3, 0.28, 0.06), (0, 0.01, 0.03), bevel=0.012)
    a.box("appliance_cream", (0.3, 0.14, 0.3), (0, 0.08, 0.2), bevel=0.02)
    a.box("appliance_cream", (0.3, 0.27, 0.07), (0, 0.015, 0.315), bevel=0.02)
    a.box("chrome", (0.24, 0.12, 0.012), (0, -0.06, 0.066))
    for k in range(6):
        a.box("charcoal", (0.2, 0.006, 0.002), (0, -0.1 + k * 0.016, 0.0725))
    a.add(cylinder(0.036, 0.04, (0, -0.06, 0.262), segments=16), "chrome")
    a.add(cylinder(0.034, 0.025, (0, -0.06, 0.232), segments=16), "chrome")
    a.add(tube([(0.0, -0.09, 0.232), (0.0, -0.2, 0.228)], 0.011, 8), "charcoal")
    a.add(cylinder(0.035, 0.012, (-0.07, -0.123, 0.315), segments=16, axis="Y"), "chrome")
    a.add(cylinder(0.028, 0.004, (-0.07, -0.131, 0.315), segments=16, axis="Y"), "white_paint")
    a.box("charcoal", (0.002, 0.002, 0.02), (-0.07, -0.134, 0.32), rot=(0, 0.6, 0))
    a.add(tube([(0.11, -0.03, 0.28), (0.12, -0.1, 0.27), (0.12, -0.11, 0.17)], 0.006, 6), "chrome")
    a.add(sphere(0.016, (0.11, -0.12, 0.3), segments=8, rings=5), "charcoal")
    for x in (-0.03, 0.04):
        _cup(a, x, -0.06, 0.072, coffee=x < 0)
    for k in range(3):
        a.add(lathe([(0.018, 0.0), (0.026, 0.05), (0.0, 0.05)], at=(-0.08 + k * 0.07, 0.07, 0.35), segments=12, rot=(math.pi, 0, 0)), "ceramic_white")


def coffee_machine_02(a):
    # Pour-over set on a wooden tray: copper gooseneck kettle, glass carafe with dripper, coffee jar.
    a.box("wood_mid", (0.44, 0.22, 0.016), (0, 0, 0.008), bevel=0.004)
    for sy in (-1, 1):
        a.box("wood_mid", (0.44, 0.01, 0.022), (0, sy * 0.105, 0.019))
    a.add(lathe([(0.065, 0.0), (0.075, 0.03), (0.075, 0.11), (0.05, 0.13), (0.03, 0.14)], at=(-0.13, 0.0, 0.016), segments=20), "rust")
    a.add(sphere(0.012, (-0.13, 0.0, 0.16), segments=8, rings=5), "charcoal")
    a.add(tube([(-0.07, 0.0, 0.04), (-0.03, 0.0, 0.07), (-0.02, 0.0, 0.14), (0.01, 0.0, 0.17)], 0.007, 6), "rust")
    a.add(tube([(-0.2, 0.0, 0.05), (-0.235, 0.0, 0.1), (-0.21, 0.0, 0.15), (-0.17, 0.0, 0.145)], 0.009, 6), "charcoal")
    a.add(lathe([(0.05, 0.0), (0.06, 0.04), (0.04, 0.1), (0.035, 0.11)], at=(0.07, 0.0, 0.016), segments=16, cap_top=False), "glass")
    a.add(cylinder(0.045, 0.03, (0.07, 0.0, 0.045), segments=14), "wood_dark")
    a.add(lathe([(0.02, 0.0), (0.06, 0.07), (0.065, 0.075)], at=(0.07, 0.0, 0.126), segments=16, cap_top=False), "ceramic_white")
    a.add(cylinder(0.05, 0.005, (0.07, 0.0, 0.195), segments=14), "cream")
    a.add(cylinder(0.04, 0.11, (0.18, 0.02, 0.071), segments=16), "glass")
    a.add(cylinder(0.038, 0.06, (0.18, 0.02, 0.046), segments=16), "wood_dark")
    a.add(cylinder(0.043, 0.02, (0.18, 0.02, 0.136), segments=16), "wood_light")


def kettle_01(a):
    # Retro mint kettle on its round base: plump body, curved spout, arched handle, chrome trim.
    a.add(cylinder(0.09, 0.025, (0, 0, 0.0125), segments=24, bevel=0.006), "appliance_mint")
    a.add(lathe([(0.08, 0.025), (0.11, 0.06), (0.115, 0.1), (0.1, 0.16), (0.06, 0.19), (0.0, 0.195)], segments=24), "appliance_mint")
    a.add(torus(0.108, 0.006, at=(0, 0, 0.07), segments=24, minor_segments=4), "chrome")
    a.add(cylinder(0.05, 0.012, (0, 0, 0.196), segments=16), "chrome")
    a.add(sphere(0.018, (0, 0, 0.215), scale=(1, 1, 0.8), segments=10, rings=6), "charcoal")
    a.add(tube([(0.09, 0.0, 0.08), (0.15, 0.0, 0.12), (0.18, 0.0, 0.17)], 0.016, 8), "appliance_mint")
    a.add(tube([(-0.07, 0.0, 0.17), (-0.03, 0.0, 0.25), (0.05, 0.0, 0.25), (0.07, 0.0, 0.18)], 0.012, 8), "charcoal")
    a.box("chrome", (0.02, 0.006, 0.012), (-0.1, -0.03, 0.02))


def toaster_01(a):
    # Two-slot retro toaster in cream with a chrome band, lever and two slices popped up.
    a.add(cushion((0.28, 0.17, 0.18), (0, 0, 0.1), round_=0.05, crown=0.05), "appliance_cream")
    a.box("chrome", (0.284, 0.174, 0.03), (0, 0, 0.06), bevel=0.012)
    for sy in (-1, 1):
        a.box("charcoal", (0.2, 0.03, 0.005), (0, sy * 0.04, 0.19))
        a.box("ochre", (0.17, 0.02, 0.1), (0, sy * 0.04, 0.22), bevel=0.012)
    a.box("charcoal", (0.03, 0.03, 0.015), (0.155, 0.0, 0.14), bevel=0.004)
    a.add(cylinder(0.014, 0.01, (-0.07, -0.088, 0.1), segments=12, axis="Y"), "chrome")
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.01, 0.012, (sx * 0.11, sy * 0.06, 0.006), segments=8), "rubber")


def stand_mixer_01(a):
    # Mint tilt-head stand mixer with a stainless bowl and a beater down in it.
    a.box("appliance_mint", (0.36, 0.22, 0.04), (0.02, 0, 0.02), bevel=0.015)
    a.add(cushion((0.12, 0.17, 0.28), (0.14, 0, 0.18), round_=0.05, crown=0.0), "appliance_mint")
    a.add(cushion((0.36, 0.17, 0.13), (0.04, 0, 0.33), round_=0.06, crown=0.1), "appliance_mint")
    a.add(cylinder(0.05, 0.03, (-0.15, 0, 0.33), segments=16, axis="X"), "chrome")
    a.add(torus(0.08, 0.008, at=(0.06, 0, 0.27), segments=20, minor_segments=4), "chrome")
    a.add(lathe([(0.05, 0.0), (0.06, 0.01), (0.11, 0.08), (0.12, 0.16), (0.11, 0.16), (0.1, 0.08), (0.05, 0.02), (0.0, 0.02)], at=(-0.05, 0, 0.04), segments=24), "stainless")
    a.add(cylinder(0.008, 0.08, (-0.05, 0, 0.23), segments=6), "chrome")
    for k in range(2):
        ang = k * math.pi / 2
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(-0.05 + c * 0.0, s * 0.0, 0.19), (-0.05 + c * 0.05, s * 0.05, 0.12), (-0.05, 0.0, 0.08), (-0.05 - c * 0.05, -s * 0.05, 0.12), (-0.05, 0.0, 0.19)], 0.004, 4), "chrome")
    a.add(cylinder(0.012, 0.03, (0.19, -0.04, 0.32), segments=8, axis="X"), "chrome")


def fruit_bowl_01(a):
    # Turned wooden bowl heaped with apples, oranges, a pear, grapes and bananas.
    a.add(lathe([(0.06, 0.0), (0.07, 0.012), (0.15, 0.07), (0.16, 0.09), (0.15, 0.09), (0.13, 0.06), (0.06, 0.024), (0.0, 0.024)], segments=28), "wood_walnut")
    fruits = [(-0.06, -0.04, 0.08, 0.04, "rust"), (0.05, -0.05, 0.08, 0.042, "flower_orange"), (0.0, 0.06, 0.08, 0.04, "leaf_light"),
              (0.07, 0.04, 0.085, 0.04, "flower_orange"), (-0.07, 0.04, 0.085, 0.038, "rust"), (0.0, -0.005, 0.13, 0.04, "rust")]
    for x, y, z, r, mat in fruits:
        a.add(sphere(r, (x, y, z), scale=(1, 1, 0.92), segments=12, rings=8), mat)
        if mat != "flower_orange":
            a.add(cylinder(0.003, 0.02, (x, y, z + r * 0.95), segments=4), "stem")
    a.add(sphere(0.035, (-0.02, -0.08, 0.13), scale=(1, 1, 1.4), segments=10, rings=8, rot=(0.4, 0, 0)), "leaf_light")
    rr = rng(23)
    for k in range(12):
        a.add(sphere(0.012, (0.09 + rr.uniform(-0.025, 0.025), -0.0 + rr.uniform(-0.03, 0.03), 0.11 + rr.uniform(-0.01, 0.03)), segments=6, rings=4), "flower_lilac")
    for k in range(3):
        ang = -0.3 + k * 0.18
        a.add(tube([(-0.12, 0.0 + k * 0.02, 0.14), (-0.05, -0.02 + k * 0.02, 0.17 + 0.005 * k), (0.03, 0.0 + k * 0.02, 0.15)], 0.016, 6), "flower_yellow")
    a.add(cylinder(0.008, 0.03, (-0.125, 0.02, 0.145), segments=6, axis="X"), "stem")


def bread_board_01(a):
    # Oak bread board with a scored sourdough loaf, two cut slices and a bread knife.
    a.add(prism(rounded_rect(0.42, 0.26, 0.04, 4), 0.022, at=(0, 0, 0.011), axis="Z"), "oak")
    a.add(prism(rounded_rect(0.12, 0.06, 0.03, 4), 0.022, at=(0.25, 0, 0.011), axis="Z"), "oak")
    a.add(cylinder(0.012, 0.024, (0.28, 0, 0.011), segments=10), "wood_dark")
    loaf = sphere(0.1, (-0.04, 0.02, 0.06), scale=(1.4, 0.95, 0.62), segments=18, rings=10)
    a.add(loaf, "ochre")
    for k in range(3):
        a.box("cream", (0.012, 0.11, 0.008), (-0.1 + k * 0.06, 0.02, 0.118 - 0.008 * abs(k - 1)), rot=(0, 0.25 * (k - 1), 0.3))
    for k in range(2):
        a.box("cream", (0.012, 0.11, 0.08), (0.1 + k * 0.03, -0.02, 0.05), rot=(0, 0.55 + 0.1 * k, 0), bevel=0.01)
        a.box("ochre", (0.014, 0.112, 0.082), (0.1 + k * 0.03, -0.02, 0.05), rot=(0, 0.55 + 0.1 * k, 0), bevel=0.012)
    a.box("stainless", (0.22, 0.025, 0.003), (0.0, -0.1, 0.024))
    a.box("wood_dark", (0.1, 0.022, 0.016), (0.16, -0.1, 0.03), bevel=0.005)


# --- Garden extras ---------------------------------------------------------------------


def _tpot(a, x, y, z, r, h, mat="terracotta", plant=None, seed=1):
    a.add(lathe([(r * 0.72, 0.0), (r, h)], at=(x, y, z), segments=14), mat)
    a.add(torus(r, 0.01, at=(x, y, z + h), segments=14, minor_segments=4), mat)
    a.add(cylinder(r * 0.95, 0.01, (x, y, z + h - 0.015), segments=14), "soil")
    if plant == "flowers":
        rr = rng(seed)
        for k in range(5):
            ang = 2 * math.pi * k / 5 + rr.uniform(0, 0.5)
            px, py = x + math.cos(ang) * r * 0.5, y + math.sin(ang) * r * 0.5
            a.add(sphere(r * 0.45, (px, py, z + h + r * 0.2), segments=8, rings=5), ("leaf", "leaf_light")[k % 2])
            a.add(sphere(r * 0.3, (px, py, z + h + r * 0.5), segments=8, rings=5), ("flower_pink", "flower_cream", "flower_lilac", "flower_orange", "flower_pink")[(k + seed) % 5])
    elif plant == "herb":
        leaf_crown(a, seed, (x, y, z + h - 0.01), 7, r * 1.6, r * 0.5, pitch=(0.2, 0.8))


def _rose(a, x, y, z, mat, r=0.03):
    a.add(sphere(r, (x, y, z), scale=(1, 1, 0.8), segments=8, rings=5), mat)
    a.add(torus(r * 0.75, r * 0.35, at=(x, y, z - r * 0.15), segments=8, minor_segments=4), mat)


def hammock_01(a):
    # Striped fabric hammock with a pillow, on a curved laminated wood stand.
    for sy in (-1, 1):
        a.box("teak", (2.2, 0.08, 0.08), (0, sy * 0.42, 0.04), bevel=0.01)
    a.box("teak", (0.08, 0.92, 0.06), (0, 0, 0.11), bevel=0.01)
    for sx in (-1, 1):
        pts = [(sx * (1.05 + 0.42 * (k / 8) ** 1.4), 0.0, 0.08 + 1.1 * math.sin(math.pi / 2 * k / 8)) for k in range(9)]
        for sy in (-1, 1):
            a.add(tube([(p[0], sy * 0.42 * (1 - k / 8) , p[2]) for k, p in enumerate(pts)], 0.04, 8), "teak")
        a.add(cylinder(0.025, 0.1, (sx * 1.47, 0.0, 1.16), segments=8), "metal_black")
    # Spreader bars, ropes, sagging bed.
    nx, ny = 14, 6
    bm = bmesh.new()
    top, bot = [], []
    for i in range(nx + 1):
        u = -1 + 2 * i / nx
        row_t, row_b = [], []
        for j in range(ny + 1):
            v = -1 + 2 * j / ny
            x, y = u * 0.95, v * 0.42 * (1 - 0.08 * abs(u))
            z = 0.88 - 0.4 * (1 - u * u) - 0.05 * (v * v) * (1 - u * u)
            row_t.append(bm.verts.new((x, y, z + 0.01)))
            row_b.append(bm.verts.new((x, y, z - 0.01)))
        top.append(row_t)
        bot.append(row_b)
    for i in range(nx):
        for j in range(ny):
            bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
            bm.faces.new((bot[i][j], bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j]))
    for i in range(nx):
        bm.faces.new((top[i][0], bot[i][0], bot[i + 1][0], top[i + 1][0]))
        bm.faces.new((top[i][ny], top[i + 1][ny], bot[i + 1][ny], bot[i][ny]))
    for i in (0, nx):
        for j in range(ny):
            bm.faces.new((top[i][j], top[i][j + 1], bot[i][j + 1], bot[i][j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    a.add(bm, "outdoor_stripe")
    for sx in (-1, 1):
        a.add(cylinder(0.015, 0.92, (sx * 0.97, 0.0, 0.89), segments=8, axis="Y"), "teak")
        for k in range(5):
            y = -0.4 + k * 0.2
            a.add(tube([(sx * 0.97, y, 0.89), (sx * 1.45, 0.0, 1.12)], 0.004, 4), "linen")
    a.add(cushion((0.22, 0.5, 0.12), (-0.72, 0.0, 0.66), round_=0.05, crown=0.3, rot=(0, 0.5, 0)), "cream")


def rose_arch_01(a):
    # Black iron garden arch with lattice sides, smothered in climbing roses.
    w, d, h = 1.2, 0.45, 2.3
    r = w / 2
    for sy in (-1, 1):
        y = sy * d / 2
        arc = [(r * math.cos(math.pi * k / 16), y, h - r + r * math.sin(math.pi * k / 16)) for k in range(17)]
        a.add(tube([(r, y, 0.0)] + arc + [(-r, y, 0.0)], 0.014, 6), "metal_black")
    for sx in (-1, 1):
        for k in range(5):
            z = 0.25 + k * 0.32
            a.add(cylinder(0.008, d, (sx * r, 0, z), segments=6, axis="Y"), "metal_black")
        a.add(tube([(sx * r, -d / 2, 0.1), (sx * r, d / 2, 1.5)], 0.006, 4), "metal_black")
        a.add(tube([(sx * r, d / 2, 0.1), (sx * r, -d / 2, 1.5)], 0.006, 4), "metal_black")
    for k in range(1, 16, 2):
        ang = math.pi * k / 16
        a.add(cylinder(0.008, d, (r * math.cos(ang), 0, h - r + r * math.sin(ang)), segments=6, axis="Y"), "metal_black")
    rr = rng(24)
    # Foliage clumps and roses climbing up both sides and over the top.
    path = [(r, z) for z in (0.3, 0.7, 1.1, 1.5)] + [(r * math.cos(math.pi * k / 10), h - r + r * math.sin(math.pi * k / 10)) for k in range(0, 11)] + [(-r, z) for z in (1.4, 1.0, 0.6)]
    for k, (x, z) in enumerate(path):
        for _ in range(3):
            y = rr.uniform(-d / 2 - 0.03, d / 2 + 0.03)
            a.add(sphere(rr.uniform(0.06, 0.085), (x + rr.uniform(-0.06, 0.06), y, z + rr.uniform(-0.06, 0.06)), scale=(1, 1.15, 0.8),
                         rot=(0, 0, rr.uniform(0, 3)), segments=10, rings=6), ("leaf", "leaf_dark", "leaf_light")[rr.randrange(3)])
        for _ in range(3):
            y = rr.choice((-1, 1)) * (d / 2 + 0.07) + rr.uniform(-0.03, 0.03)
            _rose(a, x + rr.uniform(-0.08, 0.08), y, z + rr.uniform(-0.08, 0.08), ("flower_pink", "rose", "flower_cream")[rr.randrange(3)], r=0.04)
    for sx in (-1, 1):
        a.add(cylinder(0.12, 0.05, (sx * r, 0, 0.025), segments=12), "soil")


def fountain_01(a):
    # Two-tier stone fountain: wide basin of water, fluted column, upper bowl and a pineapple finial.
    a.add(lathe([(0.0, 0.0), (0.72, 0.0), (0.75, 0.05), (0.72, 0.4), (0.76, 0.44), (0.66, 0.46), (0.64, 0.12), (0.0, 0.12)], segments=36), "stone")
    a.add(cylinder(0.66, 0.02, (0, 0, 0.36), segments=36), "glass")
    a.add(lathe([(0.16, 0.0), (0.12, 0.08), (0.09, 0.3), (0.12, 0.5), (0.14, 0.56)], at=(0, 0, 0.36), segments=16), "stone")
    a.add(lathe([(0.0, 0.0), (0.12, 0.0), (0.36, 0.12), (0.4, 0.16), (0.37, 0.17), (0.0, 0.1)], at=(0, 0, 0.9), segments=28), "stone")
    a.add(cylinder(0.34, 0.012, (0, 0, 1.04), segments=28), "glass")
    a.add(lathe([(0.06, 0.0), (0.04, 0.12), (0.06, 0.2), (0.0, 0.32)], at=(0, 0, 1.04), segments=12), "stone")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.4, s * 0.4, 1.06), (c * 0.44, s * 0.44, 0.9), (c * 0.46, s * 0.46, 0.38)], 0.008, 4), "glass")
    for k in range(3):
        a.add(torus(0.15 + 0.1 * k, 0.006, at=(0, 0, 0.372), segments=24, minor_segments=3), "white_paint")


def wheelbarrow_01(a):
    # Wooden wheelbarrow with a spoked front wheel, carrying three pots of flowers.
    a.add(torus(0.17, 0.025, at=(0, -0.62, 0.2), segments=20, minor_segments=6, rot=(0, math.pi / 2, 0)), "rubber")
    a.add(cylinder(0.04, 0.06, (0, -0.62, 0.2), segments=12, axis="X"), "metal_black")
    for k in range(6):
        a.box("metal_black", (0.012, 0.3, 0.012), (0, -0.62, 0.2), rot=(math.pi * k / 6, 0, 0))
    for sx in (-1, 1):
        a.add(tube([(sx * 0.05, -0.62, 0.2), (sx * 0.22, -0.2, 0.38), (sx * 0.28, 0.4, 0.5), (sx * 0.3, 0.75, 0.6)], 0.022, 8), "wood_mid")
        a.add(cylinder(0.026, 0.14, (sx * 0.3, 0.78, 0.61), segments=8, axis="Y", rot=(0.12, 0, 0)), "charcoal")
        a.add(tube([(sx * 0.24, 0.3, 0.42), (sx * 0.27, 0.36, 0.0)], 0.018, 8), "wood_mid")
    # Slatted tray.
    a.box("wood_light", (0.5, 0.55, 0.025), (0, -0.05, 0.4), bevel=0.004)
    for sx in (-1, 1):
        a.box("wood_light", (0.025, 0.62, 0.2), (sx * 0.27, -0.05, 0.5), rot=(0, sx * 0.15, 0), bevel=0.004)
    a.box("wood_light", (0.58, 0.025, 0.2), (0, -0.37, 0.5), rot=(-0.3, 0, 0), bevel=0.004)
    a.box("wood_light", (0.56, 0.025, 0.18), (0, 0.255, 0.49), bevel=0.004)
    for k, (x, y) in enumerate(((-0.12, -0.15), (0.12, -0.12), (0.0, 0.1))):
        _tpot(a, x, y, 0.413, 0.09, 0.15, plant="flowers", seed=k + 3)


def watering_can_01(a):
    # Galvanised watering can: oval body, long spout with a rose head and a top handle.
    body = lathe([(0.1, 0.0), (0.11, 0.02), (0.11, 0.22), (0.1, 0.24), (0.04, 0.26), (0.0, 0.26)], segments=24)
    bmesh.ops.scale(body, vec=Vector((1.15, 0.8, 1.0)), verts=body.verts)
    a.add(body, "stainless")
    a.add(torus(0.105, 0.007, at=(0, 0, 0.02), segments=24, minor_segments=4), "metal")
    a.add(torus(0.105, 0.007, at=(0, 0, 0.22), segments=24, minor_segments=4), "metal")
    a.add(tube([(-0.11, 0.0, 0.05), (-0.25, 0.0, 0.2), (-0.33, 0.0, 0.29)], 0.016, 8), "stainless")
    a.add(cylinder(0.035, 0.03, (-0.345, 0.0, 0.305), r2=0.02, segments=12, rot=(0, -0.9, 0)), "metal")
    a.add(tube([(0.12, 0.0, 0.2), (0.1, 0.0, 0.32), (-0.02, 0.0, 0.34), (-0.06, 0.0, 0.26)], 0.011, 6), "stainless")
    a.add(tube([(0.13, 0.0, 0.18), (0.18, 0.0, 0.14), (0.13, 0.0, 0.06)], 0.01, 6), "stainless")


def potting_bench_01(a):
    # Weathered potting bench: worktop, slatted lower shelf, back with a shelf of pots, hooks and tools.
    w, d = 1.2, 0.5
    a.box("wood_light", (w, d, 0.035), (0, 0, 0.88), bevel=0.004)
    for sx in (-1, 1):
        for sy in (-1, 1):
            hgt = 1.45 if sy > 0 else 0.88
            a.box("wood_mid", (0.05, 0.05, hgt), (sx * (w / 2 - 0.03), sy * (d / 2 - 0.03), hgt / 2), bevel=0.004)
    for k in range(5):
        a.box("wood_mid", (w - 0.08, 0.08, 0.02), (0, -0.19 + k * 0.095, 0.22), bevel=0.003)
    a.box("wood_light", (w, 0.02, 0.5), (0, d / 2 - 0.015, 1.15), bevel=0.003)
    a.box("wood_light", (w, 0.16, 0.025), (0, d / 2 - 0.1, 1.3), bevel=0.003)
    for k in range(4):
        _tpot(a, -0.4 + k * 0.26, d / 2 - 0.1, 1.3125, 0.05, 0.08, plant="herb" if k % 2 else None, seed=k)
    for k in range(3):
        _tpot(a, -0.35 + k * 0.1, -0.05 + 0.08 * (k % 2), 0.2325, 0.07, 0.1, plant=None)
    _tpot(a, 0.2, -0.05, 0.8975, 0.1, 0.14, plant="flowers", seed=7)
    a.box("wood_mid", (0.32, 0.2, 0.04), (-0.25, -0.02, 0.918), bevel=0.003)
    for k in range(6):
        leaf_crown(a, 30 + k, (-0.36 + (k % 3) * 0.1, -0.06 + (k // 3) * 0.08, 0.93), 3, 0.04, 0.02, pitch=(0.3, 0.7))
    a.add(tube([(0.42, -0.1, 0.9), (0.52, -0.15, 0.9)], 0.012, 6), "wood_dark")
    a.box("stainless", (0.1, 0.05, 0.008), (0.36, -0.08, 0.9), rot=(0, 0, 0.45), bevel=0.003)
    for k, x in enumerate((-0.3, 0.0, 0.3)):
        a.add(cylinder(0.006, 0.04, (x, d / 2 - 0.045, 1.05), segments=6, axis="Y"), "metal_black")
    a.add(tube([(-0.3, d / 2 - 0.06, 1.05), (-0.3, d / 2 - 0.06, 0.95)], 0.008, 6), "wood_dark")
    a.box("stainless", (0.06, 0.012, 0.1), (-0.3, d / 2 - 0.06, 0.9), bevel=0.003)
    a.add(torus(0.08, 0.012, at=(0.3, d / 2 - 0.06, 1.0), segments=14, minor_segments=4, rot=(math.pi / 2, 0, 0)), "leaf")


def mailbox_01(a):
    # Post-mounted mailbox: round-topped sage box with a red flag on a white post.
    a.box("white_paint", (0.09, 0.09, 1.1), (0, 0.05, 0.55), bevel=0.006)
    a.box("white_paint", (0.18, 0.3, 0.03), (0, 0.0, 1.115), bevel=0.004)
    prof = [(0.1, 0.0)] + [(0.1 * math.cos(math.pi * k / 10), 0.16 + 0.1 * math.sin(math.pi * k / 10)) for k in range(11)] + [(-0.1, 0.0)]
    a.add(prism([(u, v + 1.13) for u, v in prof], 0.44, at=(0, -0.02, 0), axis="Y"), "sage")
    a.add(prism([(u * 1.04, v * 1.02 + 1.128) for u, v in prof], 0.014, at=(0, -0.245, 0), axis="Y"), "leaf_dark")
    a.box("brass", (0.04, 0.012, 0.012), (0, -0.258, 1.36))
    a.box("rust", (0.012, 0.012, 0.18), (0.108, 0.05, 1.33))
    a.box("rust", (0.006, 0.08, 0.05), (0.108, 0.02, 1.39))


def garden_gnome_01(a):
    # Small garden gnome: red pointed hat, white beard, blue coat, brown boots, holding a lantern.
    for sx in (-1, 1):
        a.add(sphere(0.035, (sx * 0.04, -0.02, 0.025), scale=(1, 1.4, 0.7), segments=10, rings=6), "wood_dark")
    a.add(lathe([(0.09, 0.03), (0.085, 0.12), (0.065, 0.19), (0.0, 0.21)], segments=18), "denim")
    a.add(torus(0.075, 0.012, at=(0, 0, 0.12), segments=18, minor_segments=4), "leather_dark")
    a.add(sphere(0.055, (0, 0, 0.24), segments=14, rings=10), "pink_light")
    a.add(sphere(0.016, (0, -0.055, 0.24), segments=8, rings=5), "rose")
    for sx in (-1, 1):
        a.add(sphere(0.008, (sx * 0.022, -0.048, 0.26), segments=6, rings=4), "charcoal")
    a.add(lathe([(0.0, 0.0), (0.05, 0.03), (0.055, 0.08), (0.0, 0.12)], at=(0, -0.035, 0.12), segments=12, rot=(0.15, 0, 0)), "white_paint")
    hat = lathe([(0.065, 0.0), (0.05, 0.06), (0.025, 0.12), (0.0, 0.17)], segments=16)
    bmesh.ops.rotate(hat, cent=(0, 0, 0), matrix=Matrix.Rotation(0.25, 3, "Y"), verts=hat.verts)
    bmesh.ops.translate(hat, vec=Vector((0, 0, 0.265)), verts=hat.verts)
    a.add(hat, "rust")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.07, 0.0, 0.17), (sx * 0.09, -0.04, 0.12), (sx * 0.06, -0.07, 0.1)], 0.018, 6), "denim")
        a.add(sphere(0.018, (sx * 0.06, -0.075, 0.1), segments=8, rings=5), "pink_light")
    a.add(tube([(0.06, -0.08, 0.1), (0.07, -0.09, 0.03)], 0.003, 4), "metal_black")
    a.box("metal_black", (0.035, 0.035, 0.05), (0.07, -0.09, 0.025), bevel=0.004)
    a.add(cylinder(0.012, 0.03, (0.07, -0.09, 0.025), segments=8), "fire_glow")


FAMILIES = [
    {"family": "birthday_cake", "group": "party", "category": "decor", "room": "kitchen, dining table",
     "replaces": "(new: the birthday)", "priority": 2,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "cylinder",
     "variants": [
         {"id": "birthday_cake_01", "name": "Two-tier drip cake", "build": birthday_cake_01,
          "desc": "Cream two-tier cake with pink drips, berries and five lit candles on a brass stand."},
         {"id": "birthday_cake_02", "name": "Chocolate heart cake", "build": birthday_cake_02,
          "desc": "Chocolate cake with cream swirls, sprinkles, a rose heart topper and three lit candles."},
     ]},
    {"family": "balloons", "group": "party", "category": "decor", "room": "living, garden",
     "replaces": "(new: the birthday)", "priority": 2,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 5000, "collision": "none",
     "variants": [
         {"id": "balloons_01", "name": "Pastel balloon bundle", "build": balloons_01,
          "desc": "Five pastel balloons on strings tied to a brass weight."},
         {"id": "balloons_02", "name": "Heart and gold balloons", "build": balloons_02,
          "desc": "Rose heart balloons and gold round ones tied to a little gift box."},
     ]},
    {"family": "party_decor", "group": "party", "category": "decor", "room": "garden, living",
     "replaces": "(new: the birthday)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 4000, "collision": "none",
     "variants": [
         {"id": "party_decor_01", "name": "Bunting garland", "build": party_decor_01,
          "desc": "Colourful pennant garland strung between two white posts on stone feet."},
         {"id": "party_decor_02", "name": "Champagne bucket", "build": party_decor_02,
          "desc": "Brass ice bucket with a bottle on a tray beside two filled coupe glasses."},
     ]},
    {"family": "pouf", "group": "living", "category": "furniture", "room": "living, bedroom",
     "replaces": "(new)", "priority": 3,
     "target": (0.55, 0.55, 0.42), "tolerance": 0.15, "tri_budget": 4000, "collision": "cylinder",
     "variants": [
         {"id": "pouf_01", "name": "Knitted pouf", "build": pouf_01, "desc": "Chunky cream knitted round pouf with raised cable ribs."},
         {"id": "pouf_02", "name": "Leather cube ottoman", "build": pouf_02, "desc": "Tan leather cube ottoman with dark piping and a pull tab."},
         {"id": "pouf_03", "name": "Velvet tufted ottoman", "build": pouf_03, "desc": "Round velvet ottoman, deep-buttoned top, on brass feet with a brass band."},
     ]},
    {"family": "bar_cart", "group": "living", "category": "furniture", "room": "living, dining",
     "replaces": "(new)", "priority": 3,
     "target": (0.8, 0.5, 0.85), "tolerance": 0.15, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "bar_cart_01", "name": "Brass bar cart", "build": bar_cart_01, "desc": "Brass two-tier cart with mirror trays, bottles below, decanter, glasses and lemons on top."},
         {"id": "bar_cart_02", "name": "Oak trolley", "build": bar_cart_02, "desc": "Oak trolley with a lipped tray, big spoked wheels, bottles and a fruit bowl."},
     ]},
    {"family": "piano", "group": "living", "category": "furniture", "room": "living",
     "replaces": "(new)", "priority": 3,
     "target": (1.5, None, 1.25), "tolerance": 0.12, "tri_budget": 8000, "collision": "box",
     "notes": "Depth includes the bench in front (piano_01).",
     "variants": [
         {"id": "piano_01", "name": "Walnut upright piano", "build": piano_01, "desc": "Walnut upright piano with open music, brass pedals and a matching bench."},
         {"id": "piano_02", "name": "Cream upright piano", "build": piano_02, "desc": "Painted cream upright with brass candle holders, a runner and a small framed photo."},
     ]},
    {"family": "magazine_rack", "group": "living", "category": "decor", "room": "living",
     "replaces": "(new)", "priority": 4,
     "target": (0.4, None, 0.5), "tolerance": 0.15, "tri_budget": 3600, "collision": "box",
     "variants": [
         {"id": "magazine_rack_01", "name": "Leather sling rack", "build": magazine_rack_01, "desc": "Walnut X-frame with a tan leather sling holding magazines."},
         {"id": "magazine_rack_02", "name": "Blanket basket", "build": magazine_rack_02, "desc": "Round woven basket with rope handles and a sage throw over the rim."},
     ]},
    {"family": "dressing_table", "group": "bedroom", "category": "furniture", "room": "bedroom",
     "replaces": "(new)", "priority": 3,
     "target": (1.1, None, None), "tolerance": 0.12, "tri_budget": 6000, "collision": "box",
     "notes": "Height includes the mirror; depth includes the stool on dressing_table_02.",
     "variants": [
         {"id": "dressing_table_01", "name": "Skirted kidney table", "build": dressing_table_01, "desc": "Kidney dressing table in a pleated blush skirt with a round brass mirror, perfumes and flowers."},
         {"id": "dressing_table_02", "name": "Oak tri-fold table", "build": dressing_table_02, "desc": "Oak dressing table with three drawers, a tri-fold mirror and a boucle stool."},
     ]},
    {"family": "floor_mirror", "group": "bedroom", "category": "decor", "room": "bedroom, hall",
     "replaces": "(new)", "priority": 3,
     "target": (0.6, None, 1.7), "tolerance": 0.12, "tri_budget": 1500, "collision": "box",
     "variants": [
         {"id": "floor_mirror_01", "name": "Arched leaning mirror", "build": floor_mirror_01, "desc": "Tall arched mirror in a slim black frame, leaning against the wall."},
         {"id": "floor_mirror_02", "name": "Cheval mirror", "build": floor_mirror_02, "desc": "Oval mirror swinging between two oak uprights on splayed feet."},
     ]},
    {"family": "clothes_rail", "group": "bedroom", "category": "furniture", "room": "bedroom, dressing",
     "replaces": "(new)", "priority": 4,
     "target": (1.2, 0.45, 1.6), "tolerance": 0.12, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "clothes_rail_01", "name": "Brass clothes rail", "build": clothes_rail_01, "desc": "Brass rail on an oak shelf base with dresses, shirts and coats, folded knits, a basket and shoes."},
     ]},
    {"family": "teepee", "group": "kids", "category": "decor", "room": "kids room",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 3000, "collision": "cylinder",
     "variants": [
         {"id": "teepee_01", "name": "Play teepee", "build": teepee_01, "desc": "Linen play tent with five poles, tied-back flaps, bunting, a floor cushion and a teddy."},
     ]},
    {"family": "toy_chest", "group": "kids", "category": "furniture", "room": "kids room",
     "replaces": "(new)", "priority": 4,
     "target": (0.8, None, None), "tolerance": 0.12, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "toy_chest_01", "name": "Painted toy chest", "build": toy_chest_01, "desc": "Sage toy chest with the lid open, a teddy, a beach ball and blocks peeking out."},
     ]},
    {"family": "kids_table", "group": "kids", "category": "furniture", "room": "kids room",
     "replaces": "(new)", "priority": 4,
     "target": (None, 0.6, None), "tolerance": 0.12, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "kids_table_01", "name": "Little table and chairs", "build": kids_table_01, "desc": "Small round white table with a pink and a mint chair, paper and crayons."},
     ]},
    {"family": "rocking_chair", "group": "kids", "category": "furniture", "room": "nursery, living",
     "replaces": "(new)", "priority": 4,
     "target": (0.6, 0.95, 1.05), "tolerance": 0.15, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "rocking_chair_01", "name": "Oak rocking chair", "build": rocking_chair_01, "desc": "Oak spindle-back rocking chair with a cream cushion and a sage throw over the arm."},
     ]},
    {"family": "easel", "group": "kids", "category": "decor", "room": "kids room",
     "replaces": "(new)", "priority": 4,
     "target": (0.6, None, 1.15), "tolerance": 0.12, "tri_budget": 2000, "collision": "box",
     "variants": [
         {"id": "easel_01", "name": "Drawing easel", "build": easel_01, "desc": "Child's A-frame easel with a sun-and-house drawing, a crayon tray and a paper roll."},
     ]},
    {"family": "coffee_machine", "group": "kitchen_counter", "category": "appliances", "room": "kitchen",
     "replaces": "(new)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "coffee_machine_01", "name": "Cream espresso machine", "build": coffee_machine_01, "desc": "Cream espresso machine with chrome tray, gauge, steam wand, portafilter and two cups."},
         {"id": "coffee_machine_02", "name": "Pour-over set", "build": coffee_machine_02, "desc": "Copper gooseneck kettle, glass carafe with a ceramic dripper and a coffee jar on a tray."},
     ]},
    {"family": "kettle", "group": "kitchen_counter", "category": "appliances", "room": "kitchen",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 2000, "collision": "cylinder",
     "variants": [
         {"id": "kettle_01", "name": "Retro mint kettle", "build": kettle_01, "desc": "Plump mint kettle with a chrome band, curved spout and black handle on its base."},
     ]},
    {"family": "toaster", "group": "kitchen_counter", "category": "appliances", "room": "kitchen",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 2000, "collision": "box",
     "variants": [
         {"id": "toaster_01", "name": "Retro toaster", "build": toaster_01, "desc": "Two-slot cream toaster with a chrome band and two slices popped up."},
     ]},
    {"family": "stand_mixer", "group": "kitchen_counter", "category": "appliances", "room": "kitchen",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "stand_mixer_01", "name": "Mint stand mixer", "build": stand_mixer_01, "desc": "Mint tilt-head stand mixer with a stainless bowl and a whisk."},
     ]},
    {"family": "fruit_bowl", "group": "kitchen_counter", "category": "decor", "room": "kitchen, dining table",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 3000, "collision": "cylinder",
     "variants": [
         {"id": "fruit_bowl_01", "name": "Fruit bowl", "build": fruit_bowl_01, "desc": "Walnut bowl heaped with apples, oranges, a pear, grapes and bananas."},
     ]},
    {"family": "bread_board", "group": "kitchen_counter", "category": "decor", "room": "kitchen",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 1500, "collision": "box",
     "variants": [
         {"id": "bread_board_01", "name": "Bread board", "build": bread_board_01, "desc": "Oak board with a scored sourdough loaf, two slices and a bread knife."},
     ]},
    {"family": "hammock", "group": "garden_extras", "category": "outdoor", "room": "garden",
     "replaces": "(new)", "priority": 3,
     "target": (3.0, 1.0, 1.2), "tolerance": 0.12, "tri_budget": 3500, "collision": "box",
     "variants": [
         {"id": "hammock_01", "name": "Hammock on a stand", "build": hammock_01, "desc": "Striped fabric hammock with a pillow on a curved teak stand."},
     ]},
    {"family": "rose_arch", "group": "garden_extras", "category": "outdoor", "room": "garden path",
     "replaces": "(new)", "priority": 3,
     "target": (1.3, None, 2.3), "tolerance": 0.15, "tri_budget": 16000, "collision": "none",
     "notes": "Walk-through: give it side colliders only if needed.",
     "variants": [
         {"id": "rose_arch_01", "name": "Rose arch", "build": rose_arch_01, "desc": "Black iron garden arch smothered in climbing roses in pink and cream."},
     ]},
    {"family": "fountain", "group": "garden_extras", "category": "outdoor", "room": "garden",
     "replaces": "(new)", "priority": 3,
     "target": (1.5, 1.5, 1.4), "tolerance": 0.12, "tri_budget": 5000, "collision": "cylinder",
     "variants": [
         {"id": "fountain_01", "name": "Tiered stone fountain", "build": fountain_01, "desc": "Two-tier stone fountain with water in the basins, falling streams and ripples."},
     ]},
    {"family": "wheelbarrow", "group": "garden_extras", "category": "outdoor", "room": "garden",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 4500, "collision": "box",
     "variants": [
         {"id": "wheelbarrow_01", "name": "Wheelbarrow of flowers", "build": wheelbarrow_01, "desc": "Wooden wheelbarrow carrying three terracotta pots of flowers."},
     ]},
    {"family": "watering_can", "group": "garden_extras", "category": "outdoor", "room": "garden",
     "replaces": "(new)", "priority": 4,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 1500, "collision": "box",
     "variants": [
         {"id": "watering_can_01", "name": "Zinc watering can", "build": watering_can_01, "desc": "Galvanised watering can with a long spout and rose head."},
     ]},
    {"family": "potting_bench", "group": "garden_extras", "category": "outdoor", "room": "garden",
     "replaces": "(new)", "priority": 4,
     "target": (1.2, 0.5, 1.45), "tolerance": 0.12, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "potting_bench_01", "name": "Potting bench", "build": potting_bench_01, "desc": "Potting bench with herb pots on a back shelf, a seed tray, tools and stacked pots."},
     ]},
    {"family": "mailbox", "group": "garden_extras", "category": "outdoor", "room": "front garden",
     "replaces": "(new)", "priority": 5,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 800, "collision": "box",
     "notes": "Model only; no mail logic.",
     "variants": [
         {"id": "mailbox_01", "name": "Post mailbox", "build": mailbox_01, "desc": "Round-topped sage mailbox with a red flag on a white post."},
     ]},
    {"family": "garden_gnome", "group": "garden_extras", "category": "outdoor", "room": "garden",
     "replaces": "(new)", "priority": 5,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 2000, "collision": "none",
     "variants": [
         {"id": "garden_gnome_01", "name": "Garden gnome", "build": garden_gnome_01, "desc": "Little gnome with a red hat, white beard and a lantern."},
     ]},
]
