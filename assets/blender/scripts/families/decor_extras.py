"""Extra decoration: cushions, throws, book stacks, candle holders, trays,
sculptures, baskets, lanterns, clocks, desk pieces, cloches, kitchen jars,
bookends and wall hangings. Front is -Y in Blender (+Z in Godot).
Only palette materials from olh_kit.PALETTE are used, so every piece fits the
material customisation rules in content/materials.json."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import leaf_crown, pot, stem, flower

# --- Shared helpers -----------------------------------------------------------------


def _upright_cushion(a, mat, w, h, t, crown=0.35, round_=0.05):
    """A cushion standing up: width X, thickness Y, height Z."""
    a.add(cushion((w, h, t), at=(0, 0, 0), round_=round_, crown=crown, rot=(math.pi / 2, 0, 0)), mat)
    # cushion() bulges along its own Z; turned up, that bulge faces front and back.
    return a.parts[-1][0]


def _lift(bm, z):
    bmesh.ops.translate(bm, vec=Vector((0, 0, z)), verts=bm.verts)


def _piping(a, mat, w, h, y, r=0.007, z0=0.0):
    hw, hh = w / 2 - 0.02, h / 2 - 0.02
    pts = []
    for cx, cz, start in ((hw, hh, 0), (-hw, hh, 90), (-hw, -hh, 180), (hw, -hh, 270)):
        for k in range(4):
            ang = math.radians(start + 90 * k / 3)
            pts.append((cx + 0.02 * math.cos(ang), y, z0 + cz + 0.02 * math.sin(ang)))
    pts.append(pts[0])
    a.add(tube(pts, r, 6, caps=False), mat)


def _book(a, mat, size, at, rot=(0, 0, 0), page="book_cream"):
    """A closed book: cover box with a page block showing on three sides."""
    w, d, h = size
    a.box(mat, size, at, bevel=0.002, rot=rot)
    if rot == (0, 0, 0):
        a.box(page, (w - 0.006, d - 0.004, h * 0.8), (at[0] + 0.002, at[1], at[2]))


def _flat_book(a, mat, w, d, t, z, x=0.0, y=0.0, yaw=0.0):
    a.box(mat, (w, d, t), (x, y, z + t / 2), bevel=0.002, rot=(0, 0, yaw))
    a.box("book_cream", (w - 0.01, d - 0.006, t * 0.7), (x + 0.004 * math.cos(yaw), y + 0.004 * math.sin(yaw), z + t / 2), rot=(0, 0, yaw))


def _taper(a, x, y, z, h=0.2, mat="cream"):
    a.add(cylinder(0.011, h, (x, y, z + h / 2), r2=0.009, segments=10), mat)
    a.add(sphere(0.008, (x, y, z + h + 0.012), scale=(1, 1, 1.8), segments=8, rings=5), "fire_glow")


def _pillar(a, x, y, z, r, h, mat="cream"):
    a.add(cylinder(r, h, (x, y, z + h / 2), segments=18, bevel=0.003), mat)
    a.add(sphere(0.007, (x, y, z + h + 0.012), scale=(1, 1, 1.8), segments=8, rings=5), "fire_glow")


def _tassel(a, mat, at, length=0.06):
    x, y, z = at
    a.add(sphere(0.01, (x, y, z), segments=8, rings=5), mat)
    a.add(cylinder(0.009, length, (x, y, z - length / 2), r2=0.014, segments=8), mat)


# --- Cushions (0.45 x 0.15 x 0.45, standing) --------------------------------------------------


def cushion_01(a):
    # Linen square with sage piping.
    w = h = 0.45
    _lift(_upright_cushion(a, "linen", w, h, 0.15), h / 2)
    _piping(a, "sage", w, h, 0.0, z0=h / 2)


def cushion_02(a):
    # Emerald velvet with a deep centre button.
    w = h = 0.45
    _lift(_upright_cushion(a, "velvet_emerald", w, h, 0.16, crown=0.45), h / 2)
    for y in (-0.082, 0.082):
        a.add(sphere(0.018, (0, y, h / 2), scale=(1, 0.5, 1), segments=10, rings=6), "velvet_emerald")


def cushion_03(a):
    # Ticking stripe cushion: blue stripes on cream.
    w = h = 0.45
    _lift(_upright_cushion(a, "cream", w, h, 0.14), h / 2)
    for k in range(-3, 4):
        a.box("dusty_blue", (0.022, 0.004, h - 0.08), (k * 0.055, -0.077, h / 2))


def cushion_04(a):
    # Chunky knit: cream with raised cable ridges.
    w = h = 0.45
    _lift(_upright_cushion(a, "cream", w, h, 0.15, crown=0.3), h / 2)
    for x in (-0.13, -0.045, 0.045, 0.13):
        pts = [(x + 0.012 * math.sin(k * 1.4), -0.076, 0.05 + k * 0.035) for k in range(11)]
        a.add(tube(pts, 0.011, 6), "matte_white")


def cushion_05(a):
    # Mustard lumbar cushion with a tasselled band.
    w, h = 0.55, 0.3
    _lift(_upright_cushion(a, "mustard", w, h, 0.13), h / 2)
    a.box("terracotta", (0.07, 0.11, h - 0.03), (0, 0, h / 2), bevel=0.01)
    for sx in (-1, 1):
        _tassel(a, "mustard", (sx * (w / 2 - 0.005), 0.0, h - 0.03), 0.05)


def cushion_06(a):
    # Round blush velvet cushion with a pleated centre.
    r, t = 0.21, 0.13
    prof = [(0.0, -t / 2), (r * 0.7, -t / 2), (r * 0.97, -t * 0.3), (r, 0.0), (r * 0.97, t * 0.3), (r * 0.7, t / 2), (0.0, t / 2)]
    bm = lathe(prof, segments=32, axis="Y")
    _lift(bm, r)
    a.add(bm, "velvet_blush")
    for k in range(16):
        ang = 2 * math.pi * k / 16
        a.box("pink_light", (0.004, 0.008, r * 0.8), (math.cos(ang) * r * 0.42, -t / 2 - 0.002, r + math.sin(ang) * r * 0.42),
              rot=(0, -ang + math.pi / 2, 0))
    a.add(sphere(0.02, (0, -t / 2 - 0.006, r), scale=(1, 0.6, 1), segments=10, rings=6), "velvet_blush")


def cushion_07(a):
    # Kilim cushion: terracotta with ochre diamonds and corner tassels.
    w = h = 0.45
    _lift(_upright_cushion(a, "terracotta", w, h, 0.14), h / 2)
    for x in (-0.12, 0.0, 0.12):
        a.add(prism([(0, -0.07), (0.05, 0), (0, 0.07), (-0.05, 0)], 0.004, at=(x, -0.072, h / 2), axis="Y"), "ochre")
        a.add(prism([(0, -0.03), (0.022, 0), (0, 0.03), (-0.022, 0)], 0.004, at=(x, -0.075, h / 2), axis="Y"), "navy")
    for sx in (-1, 1):
        for sz in (0.02, h - 0.02):
            _tassel(a, "ochre", (sx * (w / 2 - 0.01), 0.0, sz), 0.045)


def cushion_08(a):
    # Fluffy sheepskin cushion.
    w = h = 0.42
    _lift(_upright_cushion(a, "sheepskin", w, h, 0.16, crown=0.4, round_=0.07), h / 2)
    r = rng(8)
    for _ in range(46):
        x, z = r.uniform(-0.17, 0.17), r.uniform(0.05, 0.37)
        a.add(sphere(r.uniform(0.02, 0.032), (x, -0.08, z), scale=(1, 0.6, 1), segments=6, rings=4), "sheepskin")


# --- Throws (folded, 0.50 x 0.36) ---------------------------------------------------------------


def _folded(a, mat, w, d, layers, t=0.018, z0=0.0):
    z = z0
    for k in range(layers):
        a.box(mat, (w, d - k * 0.004, t), (0, 0, z + t / 2), bevel=t * 0.45, segments=3)
        z += t * 0.92
    # The rolled fold on the front edge.
    a.add(cylinder(layers * t * 0.5, w, (0, -d / 2, z0 + layers * t * 0.5), segments=14, axis="X"), mat)
    return z


def throw_01(a):
    # Folded oatmeal throw with fringed ends.
    w, d = 0.5, 0.36
    top = _folded(a, "linen", w, d, 4)
    for k in range(14):
        x = -w / 2 + 0.02 + k * (w - 0.04) / 13
        a.add(tube([(x, d / 2, top - 0.01), (x, d / 2 + 0.045, 0.004)], 0.003, 4), "linen")


def throw_02(a):
    # Plaid wool throw: rust with charcoal and cream checks.
    w, d = 0.5, 0.36
    top = _folded(a, "rust", w, d, 4)
    for x in (-0.15, 0.0, 0.15):
        a.box("charcoal", (0.03, d - 0.02, 0.003), (x, 0.0, top + 0.0005))
    for y in (-0.1, 0.05):
        a.box("cream", (w - 0.02, 0.012, 0.003), (0, y, top + 0.002))


def throw_03(a):
    # Chunky knit throw rolled in a loose spiral.
    w = 0.52
    a.add(cylinder(0.1, w, (0, 0, 0.1), segments=20, axis="X"), "cream")
    a.add(torus(0.06, 0.012, at=(w / 2 - 0.004, 0, 0.1), segments=16, minor_segments=5, rot=(0, math.pi / 2, 0)), "matte_white")
    a.add(torus(0.035, 0.01, at=(w / 2 + 0.002, 0, 0.1), segments=14, minor_segments=5, rot=(0, math.pi / 2, 0)), "matte_white")
    for x in (-0.18, -0.06, 0.06, 0.18):
        a.add(torus(0.101, 0.01, at=(x, 0, 0.1), segments=20, minor_segments=5, rot=(0, math.pi / 2, 0)), "matte_white")


def throw_04(a):
    # Two folded throws stacked: sage linen on a dusty blue waffle.
    w, d = 0.5, 0.36
    top = _folded(a, "dusty_blue", w, d, 3)
    top = _folded(a, "sage", w - 0.04, d - 0.03, 3, z0=top)
    a.box("cream", (0.16, 0.004, 0.03), (0.12, -d / 2 + 0.012, top - 0.025))


# --- Book stacks (coffee table styling, about 0.30 x 0.22) --------------------------------------


def book_stack_01(a):
    # Three big books with a brass sphere on top.
    z = 0.0
    for k, (mat, w, d, t) in enumerate((("book_blue", 0.32, 0.24, 0.035), ("book_cream", 0.29, 0.22, 0.03), ("charcoal", 0.26, 0.2, 0.028))):
        _flat_book(a, mat, w, d, t, z, yaw=(k - 1) * 0.08)
        z += t
    a.cyl("brass", 0.035, 0.012, (0.04, 0.0, z + 0.006), segments=16)
    a.add(sphere(0.045, (0.04, 0.0, z + 0.057), segments=16, rings=10), "brass")


def book_stack_02(a):
    # Two books and a little potted fern.
    _flat_book(a, "book_sage", 0.3, 0.23, 0.04, 0.0)
    _flat_book(a, "book_rust", 0.26, 0.2, 0.032, 0.04, yaw=0.12)
    a.add(lathe([(0.04, 0.0), (0.05, 0.07), (0.055, 0.08)], at=(-0.04, 0.0, 0.072), segments=16), "ceramic_white")
    a.add(cylinder(0.048, 0.01, (-0.04, 0.0, 0.142), segments=16), "soil")
    leaf_crown(a, 21, (-0.04, 0.0, 0.145), 11, 0.13, 0.04, pitch=(0.3, 0.9), bend=(0.2, 0.5))


def book_stack_03(a):
    # Books with a glass hurricane and pillar candle.
    _flat_book(a, "book_cream", 0.3, 0.23, 0.03, 0.0)
    _flat_book(a, "charcoal", 0.27, 0.21, 0.035, 0.03, yaw=-0.1)
    z = 0.065
    a.cyl("clear_glass", 0.06, 0.006, (0.0, 0.0, z + 0.003), segments=20)
    a.add(lathe([(0.06, 0.0), (0.062, 0.18)], at=(0, 0, z), segments=24, cap_bottom=False, cap_top=False), "clear_glass")
    _pillar(a, 0.0, 0.0, z + 0.006, 0.035, 0.09)


def book_stack_04(a):
    # Upright books between two walnut bookends.
    for sx in (-1, 1):
        a.box("wood_walnut", (0.02, 0.15, 0.16), (sx * 0.15, 0, 0.08), bevel=0.004)
        a.box("wood_walnut", (0.1, 0.15, 0.012), (sx * 0.11, 0, 0.006), bevel=0.003)
    x = -0.135
    for k, (mat, t, h) in enumerate((("book_rust", 0.035, 0.22), ("book_sage", 0.03, 0.2), ("book_blue", 0.04, 0.23),
                                     ("book_cream", 0.028, 0.19), ("charcoal", 0.036, 0.21), ("book_sage", 0.03, 0.2))):
        _book(a, mat, (t, 0.14, h), (x + t / 2, 0.0, 0.012 + h / 2))
        x += t + 0.002
    a.box("book_rust", (0.03, 0.14, 0.2), (x + 0.04, 0.0, 0.1), rot=(0, 0.3, 0), bevel=0.002)


def book_stack_05(a):
    # Magazines fanned under a book and reading glasses.
    for k, mat in enumerate(("dusty_blue", "rose", "cream")):
        a.box(mat, (0.22, 0.29, 0.006), (k * 0.02 - 0.02, k * 0.01, 0.003 + k * 0.006), rot=(0, 0, -0.15 + k * 0.12))
    _flat_book(a, "book_blue", 0.26, 0.2, 0.03, 0.018, yaw=0.05)
    z = 0.05
    for sx in (-1, 1):
        a.add(torus(0.022, 0.0025, at=(sx * 0.03, -0.03, z + 0.003), segments=16, minor_segments=4), "metal_black")
    a.add(tube([(-0.008, -0.03, z + 0.003), (0.008, -0.03, z + 0.003)], 0.002, 4), "metal_black")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.052, -0.03, z + 0.003), (sx * 0.055, 0.06, z + 0.003)], 0.0022, 4), "metal_black")


def book_stack_06(a):
    # Leaning books with a bud vase and a sprig.
    _flat_book(a, "charcoal", 0.3, 0.22, 0.035, 0.0)
    a.box("book_sage", (0.035, 0.18, 0.24), (-0.1, 0.0, 0.035 + 0.115), rot=(0, -0.25, 0), bevel=0.002)
    a.box("book_cream", (0.03, 0.17, 0.22), (-0.065, 0.0, 0.035 + 0.11), rot=(0, -0.25, 0), bevel=0.002)
    a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.038, 0.05), (0.012, 0.12), (0.016, 0.14)], at=(0.08, 0.0, 0.035), segments=16), "terracotta")
    stem(a, [(0.08, 0.0, 0.17), (0.09, 0.0, 0.26), (0.11, 0.0, 0.32)], 0.003)
    for k in range(5):
        a.add(leaf(0.04, 0.015, at=(0.085 + k * 0.006, 0.0, 0.2 + k * 0.025), yaw=k * 2.4, pitch=0.5, bend=0.2), "leaf_light")


# --- Candle holders -------------------------------------------------------------------------------


def candle_holder_01(a):
    # Three brass candlesticks of different heights with cream tapers.
    for x, h in ((-0.07, 0.18), (0.0, 0.24), (0.07, 0.14)):
        a.add(lathe([(0.04, 0.0), (0.04, 0.008), (0.02, 0.02), (0.012, 0.04), (0.018, h * 0.5), (0.01, h * 0.55),
                     (0.01, h - 0.02), (0.022, h - 0.008), (0.022, h)], at=(x, 0, 0), segments=16), "brass")
        _taper(a, x, 0.0, h, 0.16)


def candle_holder_02(a):
    # Glass hurricane on a wooden base with a fat pillar candle.
    a.add(cylinder(0.1, 0.03, (0, 0, 0.015), segments=24, bevel=0.006), "wood_mid")
    a.add(lathe([(0.075, 0.0), (0.09, 0.08), (0.085, 0.2), (0.07, 0.3)], at=(0, 0, 0.03), segments=28, cap_bottom=False, cap_top=False), "clear_glass")
    _pillar(a, 0.0, 0.0, 0.03, 0.05, 0.12)


def candle_holder_03(a):
    # Ceramic chamberstick with a finger loop.
    a.add(lathe([(0.0, 0.0), (0.08, 0.0), (0.085, 0.015), (0.07, 0.02), (0.02, 0.025), (0.018, 0.06), (0.026, 0.065)], segments=24), "ceramic_glaze")
    a.add(torus(0.025, 0.007, at=(0.09, 0.0, 0.03), segments=14, minor_segments=5, rot=(math.pi / 2, 0, 0)), "ceramic_glaze")
    _taper(a, 0.0, 0.0, 0.065, 0.13)


def candle_holder_04(a):
    # Three amber tealight glasses on a marble slab.
    a.box("marble", (0.3, 0.11, 0.015), (0, 0, 0.0075), bevel=0.004)
    for x in (-0.09, 0.0, 0.09):
        a.add(lathe([(0.03, 0.0), (0.034, 0.07)], at=(x, 0, 0.015), segments=18, cap_top=False), "smoked_glass")
        a.add(cylinder(0.022, 0.015, (x, 0, 0.03), segments=14), "cream")
        a.add(sphere(0.006, (x, 0, 0.048), scale=(1, 1, 1.8), segments=8, rings=5), "fire_glow")


def candle_holder_05(a):
    # Black iron five-arm candelabra.
    a.add(cylinder(0.08, 0.02, (0, 0, 0.01), segments=20, bevel=0.004), "metal_black")
    a.add(cylinder(0.01, 0.22, (0, 0, 0.12), segments=10), "metal_black")
    for k, x in enumerate((-0.16, -0.08, 0.08, 0.16)):
        h = 0.28 if abs(x) > 0.1 else 0.3
        a.add(tube([(0, 0, 0.18), (x * 0.6, 0, 0.17), (x, 0, 0.2), (x, 0, h)], 0.006, 6), "metal_black")
        a.add(cylinder(0.02, 0.008, (x, 0, h + 0.004), segments=12), "metal_black")
        _taper(a, x, 0.0, h + 0.008, 0.12)
    a.add(cylinder(0.02, 0.008, (0, 0, 0.234), segments=12), "metal_black")
    _taper(a, 0.0, 0.0, 0.238, 0.14)


def candle_holder_06(a):
    # Chunky turned oak pillar holders, a pair.
    for x, h, ch in ((-0.06, 0.1, 0.1), (0.06, 0.16, 0.07)):
        a.add(lathe([(0.045, 0.0), (0.048, 0.02), (0.035, h * 0.5), (0.045, h - 0.01), (0.04, h)], at=(x, 0, 0), segments=20), "oak")
        _pillar(a, x, 0.0, h, 0.035, ch)


# --- Decorative trays ------------------------------------------------------------------------


def _tray(a, mat, w, d, h=0.035, r=0.03, wall=0.01):
    a.add(prism(rounded_rect(w, d, r, 5), 0.008, at=(0, 0, 0.004), axis="Z"), mat)
    outer = rounded_rect(w, d, r, 5)
    for i in range(len(outer)):
        p, q = outer[i], outer[(i + 1) % len(outer)]
        mx, my = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
        ln = math.hypot(q[0] - p[0], q[1] - p[1])
        ang = math.atan2(q[1] - p[1], q[0] - p[0])
        a.box(mat, (ln + 0.002, wall, h), (mx, my, h / 2), rot=(0, 0, ang))


def tray_01(a):
    # White marble tray with two perfume bottles and a dish.
    _tray(a, "marble", 0.32, 0.18, h=0.02)
    a.add(lathe([(0.03, 0.0), (0.032, 0.09), (0.012, 0.1), (0.012, 0.115)], at=(-0.09, 0.02, 0.008), segments=16), "clear_glass")
    a.add(sphere(0.018, (-0.09, 0.02, 0.135), segments=12, rings=8), "gold")
    a.box("clear_glass", (0.06, 0.04, 0.07), (-0.02, 0.03, 0.043), bevel=0.006)
    a.box("gold", (0.03, 0.025, 0.02), (-0.02, 0.03, 0.088), bevel=0.003)
    a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.045, 0.015), (0.047, 0.018)], at=(0.08, -0.02, 0.008), segments=20), "ceramic_white")


def tray_02(a):
    # Round rattan tray with two mugs.
    a.add(cylinder(0.18, 0.01, (0, 0, 0.005), segments=32), "rattan")
    a.add(torus(0.175, 0.014, at=(0, 0, 0.022), segments=32, minor_segments=6), "rattan")
    for k in range(24):
        ang = 2 * math.pi * k / 24
        a.box("wicker", (0.006, 0.016, 0.03), (math.cos(ang) * 0.175, math.sin(ang) * 0.175, 0.02), rot=(0, 0, ang))
    for x, mat in ((-0.06, "ceramic_white"), (0.07, "terracotta")):
        a.add(lathe([(0.035, 0.0), (0.04, 0.09)], at=(x, 0.02, 0.01), segments=18, cap_top=False), mat)
        a.add(cylinder(0.036, 0.004, (x, 0.02, 0.085), segments=18), "wood_dark")
        a.add(torus(0.025, 0.006, at=(x + 0.05, 0.02, 0.055), segments=12, minor_segments=4, rot=(math.pi / 2, 0, 0)), mat)


def tray_03(a):
    # Walnut serving tray with cut-out handles and a teapot.
    w, d = 0.46, 0.3
    _tray(a, "wood_walnut", w, d, h=0.05, wall=0.012)
    a.add(lathe([(0.04, 0.0), (0.07, 0.04), (0.075, 0.08), (0.05, 0.12), (0.03, 0.13), (0.0, 0.135)], at=(-0.05, 0.0, 0.008), segments=22), "ceramic_blue")
    a.add(sphere(0.012, (-0.05, 0.0, 0.15), segments=10, rings=6), "ceramic_blue")
    a.add(tube([(0.015, 0.0, 0.06), (0.06, 0.0, 0.08), (0.08, 0.0, 0.12)], 0.009, 6), "ceramic_blue")
    a.add(torus(0.04, 0.008, at=(-0.12, 0.0, 0.08), segments=14, minor_segments=4, rot=(math.pi / 2, 0, 0)), "ceramic_blue")
    for x in (0.12, 0.17):
        a.add(lathe([(0.025, 0.0), (0.03, 0.05)], at=(x, -0.05, 0.008), segments=14, cap_top=False), "ceramic_white")


def tray_04(a):
    # Round brass tray with a carafe and two glasses.
    a.add(cylinder(0.17, 0.006, (0, 0, 0.003), segments=36), "brass")
    a.add(torus(0.168, 0.006, at=(0, 0, 0.01), segments=36, minor_segments=5), "brass")
    a.add(lathe([(0.05, 0.0), (0.055, 0.06), (0.04, 0.12), (0.018, 0.16), (0.02, 0.2)], at=(-0.05, 0.03, 0.006), segments=20, cap_top=False), "clear_glass")
    for x, y in ((0.07, 0.04), (0.06, -0.07)):
        a.add(lathe([(0.025, 0.0), (0.03, 0.09)], at=(x, y, 0.006), segments=16, cap_top=False), "clear_glass")


def tray_05(a):
    # Black lacquer tray with a candle, a small bowl and a remote.
    _tray(a, "charcoal", 0.36, 0.2, h=0.03)
    _pillar(a, -0.1, 0.03, 0.008, 0.035, 0.08, mat="matte_white")
    a.add(lathe([(0.0, 0.0), (0.025, 0.0), (0.045, 0.03)], at=(0.03, 0.03, 0.008), segments=18, cap_top=False), "ceramic_glaze")
    a.box("charcoal", (0.05, 0.16, 0.018), (0.12, -0.0, 0.017), bevel=0.006, rot=(0, 0, 0.15))


# --- Sculptures and objets -------------------------------------------------------------------


def sculpture_01(a):
    # Brass ring standing on a travertine block.
    a.box("travertine", (0.14, 0.08, 0.05), (0, 0, 0.025), bevel=0.004)
    a.add(torus(0.1, 0.012, at=(0, 0, 0.152), segments=36, minor_segments=8, rot=(math.pi / 2, 0, 0)), "brass")


def sculpture_02(a):
    # Balanced pebble cairn.
    r = rng(2)
    z = 0.0
    for k, (rad, mat) in enumerate(((0.07, "stone"), (0.058, "charcoal"), (0.05, "concrete"), (0.04, "stone"), (0.03, "warm_grey"))):
        h = rad * 0.55
        a.add(sphere(rad, (r.uniform(-0.008, 0.008), r.uniform(-0.008, 0.008), z + h), scale=(1.15, 1.0, 0.55), segments=14, rings=8), mat)
        z += h * 2 - 0.006


def sculpture_03(a):
    # Faceted ceramic orb on a walnut plinth.
    a.add(cylinder(0.06, 0.04, (0, 0, 0.02), segments=6, bevel=0.003), "wood_walnut")
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.08)
    _lift(bm, 0.115)
    a.add(bm, "ceramic_white")


def sculpture_04(a):
    # Carved wooden bird on a twig.
    a.add(sphere(0.05, (0, 0, 0.09), scale=(1.5, 0.8, 0.8), segments=14, rings=8), "oak")
    a.add(sphere(0.03, (0.06, 0, 0.125), segments=12, rings=8), "oak")
    a.add(cylinder(0.008, 0.025, (0.098, 0, 0.125), r2=0.0, segments=8, axis="X"), "ochre")
    a.add(prism([(0, 0), (-0.07, 0.03), (-0.07, -0.01)], 0.02, at=(-0.06, 0, 0.085), axis="Y"), "wood_dark")
    a.add(cylinder(0.008, 0.05, (0, 0, 0.025), segments=8), "wood_dark")
    a.box("wood_dark", (0.12, 0.05, 0.012), (0, 0, 0.006), bevel=0.004)


def sculpture_05(a):
    # Trefoil knot in matte black on a marble disc.
    a.add(cylinder(0.07, 0.015, (0, 0, 0.0075), segments=28, bevel=0.003), "marble")
    pts = []
    for k in range(73):
        t = 2 * math.pi * k / 72
        x = math.sin(t) + 2 * math.sin(2 * t)
        y = math.cos(t) - 2 * math.cos(2 * t)
        z = -math.sin(3 * t)
        pts.append((x * 0.022, z * 0.022, 0.12 + y * 0.022))
    a.add(tube(pts, 0.009, 8, caps=False), "metal_black")
    a.add(cylinder(0.006, 0.06, (0, 0, 0.045), segments=8), "metal_black")


def sculpture_06(a):
    # Two terracotta arches leaning together.
    for k, (sx, mat) in enumerate(((-1, "terracotta"), (1, "cream"))):
        pts = [(-0.06, 0.0), (-0.06, 0.12)]
        for j in range(1, 10):
            ang = math.pi * j / 10
            pts.append((-0.06 * math.cos(ang), 0.12 + 0.06 * math.sin(ang)))
        pts += [(0.06, 0.12), (0.06, 0.0), (0.03, 0.0), (0.03, 0.12)]
        for j in range(9, 0, -1):
            ang = math.pi * j / 10
            pts.append((-0.03 * math.cos(ang), 0.12 + 0.03 * math.sin(ang)))
        pts += [(-0.03, 0.12), (-0.03, 0.0)]
        a.add(prism(pts, 0.03, at=(sx * 0.03, sx * 0.02, 0), axis="Y", rot=(0, 0, sx * 0.35)), mat)


def sculpture_07(a):
    # Stacked discs column in sage, cream and terracotta.
    z = 0.0
    for k, (r, h, mat) in enumerate(((0.06, 0.03, "sage"), (0.045, 0.05, "cream"), (0.055, 0.025, "terracotta"),
                                     (0.035, 0.06, "sage"), (0.05, 0.02, "cream"), (0.03, 0.04, "terracotta"))):
        a.add(cylinder(r, h, (0, 0, z + h / 2), segments=24, bevel=min(0.006, h * 0.3)), mat)
        z += h


def sculpture_08(a):
    # Abstract wave: a twisted ribbon of walnut.
    bm = bmesh.new()
    rows = []
    for i in range(25):
        t = i / 24
        ang = t * math.pi * 1.2
        cx, cz = math.cos(t * math.pi) * 0.08, 0.04 + t * 0.2
        row = []
        for s in (-1, 1):
            off = 0.03 * s
            row.append(bm.verts.new((cx + off * math.cos(ang), off * math.sin(ang), cz)))
        rows.append(row)
    for i in range(24):
        bm.faces.new((rows[i][0], rows[i + 1][0], rows[i + 1][1], rows[i][1]))
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.012)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    a.add(bm, "wood_walnut")
    a.add(cylinder(0.07, 0.04, (0.08, 0, 0.02), segments=24, bevel=0.004), "travertine")


# --- Baskets -----------------------------------------------------------------------------------


def _woven(a, mat, r_bottom, r_top, h, z0=0.0, rows=8, accent=None):
    a.add(lathe([(0.0, 0.0), (r_bottom, 0.0), (r_top, h)], at=(0, 0, z0), segments=28, cap_top=False), mat)
    for k in range(1, rows + 1):
        t = k / (rows + 1)
        rr = r_bottom + (r_top - r_bottom) * t + 0.003
        a.add(torus(rr, 0.005, at=(0, 0, z0 + h * t), segments=28, minor_segments=4), accent if accent and k % 3 == 0 else mat)
    a.add(torus(r_top, 0.012, at=(0, 0, z0 + h), segments=28, minor_segments=6), mat)


def basket_01(a):
    # Seagrass belly basket with rope handles.
    a.add(lathe([(0.0, 0.0), (0.16, 0.0), (0.2, 0.12), (0.18, 0.3)], segments=30, cap_top=False), "rattan")
    for k in range(1, 9):
        z = 0.035 * k
        rr = 0.16 + 0.04 * min(1, z / 0.12) - (0.02 * max(0, z - 0.12) / 0.18) + 0.003
        a.add(torus(rr, 0.006, at=(0, 0, z), segments=30, minor_segments=4), "wicker")
    a.add(torus(0.18, 0.014, at=(0, 0, 0.3), segments=30, minor_segments=6), "wicker")
    for sx in (-1, 1):
        a.add(torus(0.035, 0.009, at=(sx * 0.19, 0, 0.27), segments=14, minor_segments=5, rot=(math.pi / 2, 0, math.pi / 2)), "macrame")


def basket_02(a):
    # Black wire basket holding rolled towels.
    w, d, h = 0.38, 0.28, 0.22
    for k in range(5):
        z = k * h / 4
        hw, hd = w / 2, d / 2
        a.add(tube([(-hw, -hd, z), (hw, -hd, z), (hw, hd, z), (-hw, hd, z), (-hw, -hd, z)], 0.004, 4, caps=False), "metal_black")
    for x in (-w / 2, -w / 6, w / 6, w / 2):
        for y in (-d / 2, d / 2):
            a.add(tube([(x, y, 0.0), (x, y, h)], 0.004, 4), "metal_black")
    a.box("metal_black", (w, d, 0.006), (0, 0, 0.003))
    for k, mat in enumerate(("cream", "sage", "cream")):
        a.add(cylinder(0.06, d - 0.03, (-0.12 + k * 0.12, 0, 0.065), segments=16, axis="Y"), mat)
    for k, mat in enumerate(("sage", "cream")):
        a.add(cylinder(0.055, d - 0.04, (-0.06 + k * 0.12, 0, 0.17), segments=16, axis="Y"), mat)


def basket_03(a):
    # Tall woven log basket with a folded blanket inside.
    _woven(a, "wicker", 0.17, 0.19, 0.42, rows=10)
    a.box("rust", (0.3, 0.06, 0.2), (0.0, 0.03, 0.42), bevel=0.025, rot=(0.25, 0, 0))
    a.box("rust", (0.3, 0.06, 0.16), (0.0, -0.06, 0.4), bevel=0.025, rot=(-0.4, 0, 0))


def basket_04(a):
    # Small lidded basket with a leather tab.
    _woven(a, "rattan", 0.1, 0.11, 0.14, rows=5, accent="wicker")
    a.add(cylinder(0.118, 0.025, (0, 0, 0.152), segments=28, bevel=0.006), "rattan")
    a.box("leather_tan", (0.03, 0.006, 0.05), (0, -0.115, 0.145), bevel=0.002)
    a.add(sphere(0.008, (0, -0.12, 0.13), segments=8, rings=5), "brass")


def basket_05(a):
    # Two-tone storage basket with a striped band.
    _woven(a, "macrame", 0.15, 0.17, 0.26, rows=8, accent="charcoal")
    for sx in (-1, 1):
        a.box("leather_dark", (0.008, 0.06, 0.02), (sx * 0.17, 0, 0.23), bevel=0.002)


# --- Lanterns -----------------------------------------------------------------------------------


def lantern_01(a):
    # Black metal lantern with glass panes and a pillar candle.
    s, h = 0.18, 0.3
    a.box("metal_black", (s, s, 0.02), (0, 0, 0.01), bevel=0.003)
    a.box("metal_black", (s, s, 0.02), (0, 0, h - 0.01), bevel=0.003)
    for x in (-1, 1):
        for y in (-1, 1):
            a.box("metal_black", (0.012, 0.012, h - 0.04), (x * (s / 2 - 0.006), y * (s / 2 - 0.006), h / 2))
    for k in range(4):
        ang = k * math.pi / 2
        a.box("clear_glass", (s - 0.02, 0.003, h - 0.04), (math.sin(ang) * (s / 2 - 0.006), -math.cos(ang) * (s / 2 - 0.006), h / 2), rot=(0, 0, ang))
    a.add(cylinder(s * 0.4, 0.06, (0, 0, h + 0.03), r2=0.01, segments=4, rot=(0, 0, math.pi / 4)), "metal_black")
    a.add(torus(0.025, 0.005, at=(0, 0, h + 0.075), segments=14, minor_segments=4, rot=(math.pi / 2, 0, 0)), "metal_black")
    _pillar(a, 0, 0, 0.02, 0.035, 0.12)


def lantern_02(a):
    # Moroccan brass lantern with pointed dome.
    a.add(lathe([(0.07, 0.0), (0.08, 0.02), (0.08, 0.04)], segments=8), "brass")
    a.add(lathe([(0.08, 0.04), (0.09, 0.2)], segments=8, cap_bottom=False, cap_top=False), "smoked_glass")
    for k in range(8):
        ang = 2 * math.pi * k / 8
        a.add(tube([(math.cos(ang) * 0.08, math.sin(ang) * 0.08, 0.04), (math.cos(ang) * 0.09, math.sin(ang) * 0.09, 0.2)], 0.004, 4), "brass")
    a.add(lathe([(0.09, 0.2), (0.095, 0.21), (0.06, 0.27), (0.015, 0.32), (0.0, 0.34)], segments=8), "brass")
    a.add(torus(0.02, 0.004, at=(0, 0, 0.36), segments=12, minor_segments=4, rot=(math.pi / 2, 0, 0)), "brass")
    a.add(sphere(0.06, (0, 0, 0.11), segments=10, rings=6), "fire_glow")


def lantern_03(a):
    # Whitewashed wooden lantern with a rope handle.
    s, h = 0.22, 0.34
    for z in (0.015, h - 0.015):
        a.box("chalk_white", (s, s, 0.03), (0, 0, z), bevel=0.004)
    for x in (-1, 1):
        for y in (-1, 1):
            a.box("chalk_white", (0.025, 0.025, h - 0.06), (x * (s / 2 - 0.0125), y * (s / 2 - 0.0125), h / 2))
    for k in range(4):
        ang = k * math.pi / 2
        a.box("clear_glass", (s - 0.04, 0.003, h - 0.06), (math.sin(ang) * (s / 2 - 0.0125), -math.cos(ang) * (s / 2 - 0.0125), h / 2), rot=(0, 0, ang))
    pts = [(-0.07, 0, h)] + [(-0.07 * math.cos(math.pi * k / 8), 0, h + 0.08 * math.sin(math.pi * k / 8)) for k in range(1, 8)] + [(0.07, 0, h)]
    a.add(tube(pts, 0.008, 6), "macrame")
    _pillar(a, -0.03, 0.02, 0.03, 0.03, 0.14)
    _pillar(a, 0.04, -0.03, 0.03, 0.025, 0.09)


def lantern_04(a):
    # Round paper floor lantern on three short legs.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(math.cos(ang) * 0.08, math.sin(ang) * 0.08, 0.0), (math.cos(ang) * 0.05, math.sin(ang) * 0.05, 0.1)], 0.007, 6), "wood_mid")
    prof = [(0.04, 0.1)] + [(0.05 + 0.16 * math.sin(math.pi * t / 10), 0.1 + 0.36 * t / 10) for t in range(1, 10)] + [(0.05, 0.46)]
    a.add(lathe(prof, segments=24), "lamp_glow")
    for t in range(1, 10):
        a.add(torus(0.05 + 0.16 * math.sin(math.pi * t / 10) + 0.002, 0.0025, at=(0, 0, 0.1 + 0.36 * t / 10), segments=24, minor_segments=3), "lampshade")


# --- Clocks --------------------------------------------------------------------------------------


def _clock_face(a, r, at, face="cream", hands="charcoal", ticks=12):
    x, y, z = at
    a.add(cylinder(r, 0.004, (x, y, z), segments=28, axis="Y"), face)
    for k in range(ticks):
        ang = 2 * math.pi * k / ticks
        a.box(hands, (0.004, 0.003, r * 0.14), (x + math.sin(ang) * r * 0.82, y - 0.003, z + math.cos(ang) * r * 0.82), rot=(0, ang, 0))
    a.box(hands, (0.005, 0.003, r * 0.55), (x + 0.0, y - 0.004, z + r * 0.25), rot=(0, 0.0, 0))
    a.box(hands, (0.004, 0.003, r * 0.75), (x + r * 0.3, y - 0.005, z - r * 0.15), rot=(0, 2.0, 0))


def clock_01(a):
    # Twin-bell alarm clock in mint.
    r = 0.06
    a.add(cylinder(r, 0.04, (0, 0, 0.075), segments=28, axis="Y", bevel=0.006), "appliance_mint")
    _clock_face(a, r * 0.85, (0, -0.021, 0.075))
    for sx in (-1, 1):
        a.add(sphere(0.026, (sx * 0.04, 0, 0.14), scale=(1, 1, 0.7), segments=12, rings=6), "chrome")
        a.add(tube([(sx * 0.035, 0, 0.01), (sx * 0.045, 0.0, 0.03)], 0.004, 6), "chrome")
    a.add(tube([(-0.02, 0, 0.15), (0, 0, 0.16), (0.02, 0, 0.15)], 0.003, 6), "chrome")


def clock_02(a):
    # Walnut mantel clock with an arched top.
    w, h, d = 0.26, 0.2, 0.08
    pts = [(-w / 2, 0.0), (w / 2, 0.0), (w / 2, h * 0.55)] + [(w / 2 * math.cos(math.pi * k / 12), h * 0.55 + h * 0.45 * math.sin(math.pi * k / 12)) for k in range(1, 12)] + [(-w / 2, h * 0.55)]
    a.add(prism(pts, d, at=(0, 0, 0.02), axis="Y"), "wood_walnut")
    a.box("wood_walnut", (w + 0.03, d + 0.02, 0.02), (0, 0, 0.01), bevel=0.004)
    a.add(torus(0.065, 0.006, at=(0, -d / 2 - 0.002, 0.13), segments=28, minor_segments=5, rot=(math.pi / 2, 0, 0)), "brass")
    _clock_face(a, 0.06, (0, -d / 2 - 0.001, 0.13))


def clock_03(a):
    # Minimal concrete cube clock.
    a.box("concrete", (0.12, 0.08, 0.12), (0, 0, 0.06), bevel=0.01)
    _clock_face(a, 0.045, (0, -0.041, 0.06), face="concrete", hands="metal_black")


def clock_04(a):
    # Brass carriage clock with glass sides and a handle.
    w, d, h = 0.1, 0.08, 0.13
    a.box("brass", (w + 0.02, d + 0.02, 0.015), (0, 0, 0.0075), bevel=0.003)
    a.box("brass", (w + 0.016, d + 0.016, 0.015), (0, 0, h - 0.0075), bevel=0.003)
    for x in (-1, 1):
        for y in (-1, 1):
            a.box("brass", (0.01, 0.01, h - 0.03), (x * w / 2, y * d / 2, h / 2))
    a.box("clear_glass", (w - 0.01, d - 0.01, h - 0.03), (0, 0, h / 2))
    _clock_face(a, 0.035, (0, -d / 2 - 0.003, h * 0.55), face="white_paint")
    pts = [(-0.035, 0, h)] + [(-0.035 * math.cos(math.pi * k / 8), 0, h + 0.035 * math.sin(math.pi * k / 8)) for k in range(1, 8)] + [(0.035, 0, h)]
    a.add(tube(pts, 0.004, 6), "brass")


# --- Desk pieces ---------------------------------------------------------------------------------


def desk_decor_01(a):
    # Globe on a walnut stand with a brass meridian.
    a.add(lathe([(0.07, 0.0), (0.07, 0.015), (0.02, 0.03), (0.012, 0.09)], segments=20), "wood_walnut")
    a.add(sphere(0.12, (0, 0, 0.22), segments=24, rings=14), "dusty_blue")
    r = rng(5)
    for _ in range(9):
        th, ph = r.uniform(0, 2 * math.pi), r.uniform(0.4, 2.6)
        x, y, z = math.sin(ph) * math.cos(th), math.sin(ph) * math.sin(th), math.cos(ph)
        a.add(sphere(r.uniform(0.025, 0.045), (x * 0.115, y * 0.115, 0.22 + z * 0.115), scale=(1, 1, 0.35), segments=8, rings=4,
                     rot=(0, ph, th)), "sage")
    a.add(torus(0.13, 0.005, at=(0, 0, 0.22), segments=36, minor_segments=4, rot=(math.pi / 2, 0, 0.3)), "brass")


def desk_decor_02(a):
    # Hourglass in a walnut frame.
    for z in (0.006, 0.194):
        a.add(cylinder(0.05, 0.012, (0, 0, z), segments=20, bevel=0.003), "wood_walnut")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(cylinder(0.006, 0.18, (math.cos(ang) * 0.042, math.sin(ang) * 0.042, 0.1), segments=8), "wood_walnut")
    prof = [(0.0, 0.012), (0.032, 0.02), (0.034, 0.05), (0.02, 0.085), (0.005, 0.1), (0.02, 0.115), (0.034, 0.15), (0.032, 0.18), (0.0, 0.188)]
    a.add(lathe(prof, segments=20), "clear_glass")
    a.add(lathe([(0.0, 0.014), (0.03, 0.02), (0.03, 0.035), (0.0, 0.05)], segments=16), "travertine")
    a.add(lathe([(0.0, 0.12), (0.024, 0.13), (0.0, 0.14)], segments=16), "travertine")


def desk_decor_03(a):
    # Ceramic pen cup with pencils and a ruler.
    a.add(lathe([(0.0, 0.0), (0.04, 0.0), (0.042, 0.11)], segments=20, cap_top=False), "terracotta")
    r = rng(3)
    for k, mat in enumerate(("mustard", "sage", "rose", "charcoal", "mustard", "dusty_blue")):
        x, y = r.uniform(-0.022, 0.022), r.uniform(-0.022, 0.022)
        top = (x * 2.2, y * 2.2, 0.17 + r.uniform(0, 0.03))
        a.add(tube([(x, y, 0.01), top], 0.0045, 6), mat)
        a.add(cylinder(0.0045, 0.012, (top[0], top[1], top[2] + 0.004), r2=0.0, segments=6), "wood_light")
    a.box("oak", (0.03, 0.004, 0.2), (0.02, -0.01, 0.1), rot=(0.1, 0.12, 0))


def desk_decor_04(a):
    # Oak letter rack with envelopes and a postcard.
    a.box("oak", (0.22, 0.1, 0.015), (0, 0, 0.0075), bevel=0.003)
    for y in (-0.035, 0.0, 0.035):
        a.box("oak", (0.22, 0.008, 0.06 + (y + 0.035) * 0.8), (0, y, 0.03 + (y + 0.035) * 0.4 + 0.0075), bevel=0.002)
    for k, (y, mat, h) in enumerate(((-0.018, "cream", 0.1), (0.018, "pink_light", 0.11), (0.05, "white_paint", 0.12))):
        a.box(mat, (0.17, 0.003, h), (0.01 * (k - 1), y, 0.015 + h / 2), rot=(0.04, 0, 0))
    a.box("dusty_blue", (0.14, 0.003, 0.1), (0.02, 0.06, 0.07), rot=(0.12, 0, 0.05))


def desk_decor_05(a):
    # Brass magnifier, glass paperweight and a little notebook.
    _flat_book(a, "leather_tan", 0.15, 0.21, 0.02, 0.0, x=-0.06)
    a.add(torus(0.035, 0.005, at=(0.08, -0.03, 0.006), segments=24, minor_segments=5), "brass")
    a.add(cylinder(0.034, 0.004, (0.08, -0.03, 0.006), segments=24), "clear_glass")
    a.add(cylinder(0.007, 0.08, (0.12, 0.03, 0.007), segments=8, axis="Y", rot=(0, 0, 0.8)), "wood_dark")
    a.add(sphere(0.035, (0.07, 0.07, 0.025), scale=(1, 1, 0.75), segments=16, rings=10), "clear_glass")
    a.add(sphere(0.018, (0.07, 0.07, 0.022), segments=10, rings=6), "teal")


# --- Cloches and terrariums ---------------------------------------------------------------------


def cloche_01(a):
    # Glass cloche on an oak disc over a succulent.
    a.add(cylinder(0.11, 0.025, (0, 0, 0.0125), segments=28, bevel=0.005), "oak")
    pot(a, "terracotta", 0.04, 0.05, foot=0.0)
    for part in a.parts[-3:]:
        _lift(part[0], 0.025)
    for k in range(9):
        ang = 2 * math.pi * k / 9
        a.add(sphere(0.022, (math.cos(ang) * 0.02, math.sin(ang) * 0.02, 0.09), scale=(0.6, 0.6, 1.2), segments=8, rings=5,
                     rot=(0.5 * math.sin(ang), 0.5 * math.cos(ang), 0)), "leaf_light")
    prof = [(0.095, 0.0), (0.095, 0.12)] + [(0.095 * math.cos(math.pi / 2 * k / 6) + 0.001, 0.12 + 0.09 * math.sin(math.pi / 2 * k / 6)) for k in range(1, 7)]
    a.add(lathe(prof, at=(0, 0, 0.025), segments=28, cap_bottom=False), "clear_glass")
    a.add(sphere(0.015, (0, 0, 0.245), segments=10, rings=6), "clear_glass")


def cloche_02(a):
    # Brass geometric terrarium with ferns and moss.
    s, h = 0.22, 0.26
    pts_base = [(math.cos(2 * math.pi * k / 6) * s / 2, math.sin(2 * math.pi * k / 6) * s / 2) for k in range(6)]
    a.add(prism(pts_base, 0.01, at=(0, 0, 0.005), axis="Z"), "brass")
    a.add(prism([(x * 0.97, y * 0.97) for x, y in pts_base], 0.03, at=(0, 0, 0.025), axis="Z"), "soil")
    for k in range(6):
        x, y = pts_base[k]
        nx, ny = pts_base[(k + 1) % 6]
        a.add(tube([(x, y, 0.0), (x, y, h * 0.6), (0, 0, h)], 0.003, 4), "brass")
        a.add(tube([(x, y, h * 0.6), (nx, ny, h * 0.6)], 0.003, 4, caps=True), "brass")
        a.add(tube([(x, y, 0.01), (nx, ny, 0.01)], 0.003, 4, caps=True), "brass")
    leaf_crown(a, 13, (0.02, 0.01, 0.04), 9, 0.09, 0.03, pitch=(0.5, 1.2), bend=(0.2, 0.5))
    for k in range(5):
        a.add(sphere(0.02, (math.cos(k) * 0.06, math.sin(k) * 0.06, 0.043), scale=(1, 1, 0.4), segments=8, rings=4), "leaf_dark")
    a.add(sphere(0.02, (-0.05, -0.03, 0.05), scale=(1, 0.8, 0.6), segments=8, rings=5), "stone")


def cloche_03(a):
    # Round bottle garden on a cork stopper stand.
    a.add(cylinder(0.07, 0.02, (0, 0, 0.01), segments=24, bevel=0.004), "wood_mid")
    a.add(lathe([(0.0, 0.02), (0.09, 0.05), (0.13, 0.16), (0.11, 0.27), (0.05, 0.32), (0.035, 0.36), (0.04, 0.38)], segments=28, cap_top=False), "clear_glass")
    a.add(cylinder(0.034, 0.03, (0, 0, 0.385), r2=0.038, segments=16), "wood_light")
    a.add(cylinder(0.1, 0.04, (0, 0, 0.065), segments=24), "soil")
    leaf_crown(a, 17, (0.0, 0.0, 0.085), 13, 0.11, 0.035, mats=("leaf", "leaf_dark"), pitch=(0.4, 1.2), bend=(0.1, 0.4))


def cloche_04(a):
    # Bell jar over a single dried rose on a marble foot.
    a.add(cylinder(0.075, 0.02, (0, 0, 0.01), segments=24, bevel=0.004), "marble")
    stem(a, [(0, 0, 0.02), (0.005, 0, 0.1), (0, 0, 0.17)], 0.003)
    for k in range(3):
        a.add(leaf(0.03, 0.014, at=(0, 0, 0.07 + k * 0.03), yaw=k * 2.1, pitch=0.6, bend=0.2), "leaf_dark")
    a.add(sphere(0.022, (0, 0, 0.185), scale=(1, 1, 0.9), segments=12, rings=8), "faded_rose")
    for k in range(6):
        ang = 2 * math.pi * k / 6
        a.add(sphere(0.012, (math.cos(ang) * 0.016, math.sin(ang) * 0.016, 0.19), scale=(1, 1, 0.5), segments=6, rings=4), "faded_rose")
    prof = [(0.06, 0.0), (0.06, 0.18)] + [(0.06 * math.cos(math.pi / 2 * k / 6) + 0.001, 0.18 + 0.06 * math.sin(math.pi / 2 * k / 6)) for k in range(1, 7)]
    a.add(lathe(prof, at=(0, 0, 0.02), segments=24, cap_bottom=False), "clear_glass")
    a.add(sphere(0.012, (0, 0, 0.27), segments=10, rings=6), "brass")


# --- Kitchen jars ---------------------------------------------------------------------------------


def storage_jar_01(a):
    # Three glass jars with oak lids: pasta, lentils, coffee beans.
    for k, (h, fill) in enumerate(((0.22, "ochre"), (0.17, "rust"), (0.13, "wood_dark"))):
        x = -0.1 + k * 0.1
        a.add(lathe([(0.04, 0.0), (0.042, h)], at=(x, 0, 0), segments=20, cap_top=False), "clear_glass")
        a.add(cylinder(0.038, h * 0.6, (x, 0, h * 0.3 + 0.003), segments=18), fill)
        a.add(cylinder(0.045, 0.025, (x, 0, h + 0.0125), segments=20, bevel=0.004), "oak")


def storage_jar_02(a):
    # Ceramic canister trio with brass knobs.
    for k, (r, h, mat) in enumerate(((0.06, 0.18, "cream"), (0.05, 0.14, "sage"), (0.042, 0.11, "terracotta"))):
        x = -0.11 + k * 0.105
        a.add(lathe([(0.0, 0.0), (r, 0.0), (r, h)], at=(x, 0, 0), segments=22), mat)
        a.add(cylinder(r + 0.004, 0.02, (x, 0, h + 0.01), segments=22, bevel=0.004), mat)
        a.add(sphere(0.012, (x, 0, h + 0.03), segments=10, rings=6), "brass")


def storage_jar_03(a):
    # Olive oil and vinegar bottles on a slate board.
    a.box("charcoal", (0.24, 0.12, 0.012), (0, 0, 0.006), bevel=0.003)
    for x, mat, h in ((-0.05, "smoked_glass", 0.24), (0.05, "clear_glass", 0.2)):
        a.add(lathe([(0.0, 0.0), (0.035, 0.0), (0.035, h * 0.6), (0.012, h * 0.8), (0.011, h)], at=(x, 0, 0.012), segments=18), mat)
        a.add(cylinder(0.013, 0.02, (x, 0, h + 0.022), segments=10), "brass" if x < 0 else "wood_dark")
    # Golden oil showing through the clear bottle.
    a.add(cylinder(0.031, 0.1, (0.05, 0, 0.012 + 0.05), segments=16), "ochre")


def storage_jar_04(a):
    # Wall-free spice rack: oak tiers of little jars.
    a.box("oak", (0.3, 0.1, 0.012), (0, 0, 0.006), bevel=0.003)
    a.box("oak", (0.3, 0.012, 0.2), (0, 0.044, 0.1), bevel=0.003)
    a.box("oak", (0.3, 0.06, 0.012), (0, 0.02, 0.11), bevel=0.003)
    fills = ("rust", "ochre", "leaf", "burnt_orange", "stone", "leaf_dark")
    for row, z in enumerate((0.012, 0.116)):
        for k in range(5):
            x = -0.12 + k * 0.06
            fill = fills[(k + row * 2) % len(fills)]
            a.add(lathe([(0.02, 0.0), (0.021, 0.07)], at=(x, 0.01 if row else -0.015, z), segments=12, cap_top=False), "clear_glass")
            a.add(cylinder(0.018, 0.045, (x, 0.01 if row else -0.015, z + 0.024), segments=12), fill)
            a.add(cylinder(0.022, 0.015, (x, 0.01 if row else -0.015, z + 0.078), segments=12), "metal_black")


# --- Bookends (pairs) --------------------------------------------------------------------------------


def bookend_01(a):
    # Marble half-moon bookends: flat side faces the books, the curve faces out.
    r = 0.08
    for sx in (-1, 1):
        pts = [(sx * r * math.sin(math.pi * k / 14), r - r * math.cos(math.pi * k / 14)) for k in range(15)]
        if sx < 0:
            pts.reverse()
        a.add(prism(pts, 0.12, at=(sx * 0.1, 0, 0), axis="Y"), "marble")


def bookend_02(a):
    # Brass geometric bookends.
    for sx in (-1, 1):
        a.box("brass", (0.1, 0.12, 0.006), (sx * 0.13, 0, 0.003))
        a.add(prism([(-0.06, 0.0), (0.06, 0.0), (0.0, 0.16)], 0.006, at=(sx * (0.13 - 0.05), 0, 0), axis="X"), "brass")
        a.add(prism([(-0.04, 0.02), (0.04, 0.02), (0.0, 0.12)], 0.005, at=(sx * (0.13 - 0.046), 0, 0), axis="X"), "metal_black")


def bookend_03(a):
    # Wooden arch bookends with books held between.
    for sx in (-1, 1):
        pts = [(-0.06, 0.0), (0.06, 0.0), (0.06, 0.1)] + [(0.06 * math.cos(math.pi * k / 10), 0.1 + 0.06 * math.sin(math.pi * k / 10)) for k in range(1, 10)] + [(-0.06, 0.1)]
        a.add(prism(pts, 0.04, at=(sx * 0.15, 0, 0), axis="X"), "oak")
    x = -0.125
    for mat, t, h in (("book_blue", 0.03, 0.2), ("book_cream", 0.035, 0.18), ("book_rust", 0.03, 0.21), ("book_sage", 0.04, 0.19),
                      ("charcoal", 0.03, 0.17), ("book_blue", 0.035, 0.2), ("book_cream", 0.03, 0.18)):
        _book(a, mat, (t, 0.14, h), (x + t / 2, 0, h / 2))
        x += t + 0.002


def bookend_04(a):
    # Concrete cube bookends with a little cactus on one.
    for sx in (-1, 1):
        a.box("concrete", (0.1, 0.1, 0.1), (sx * 0.13, 0, 0.05), bevel=0.006)
    a.add(lathe([(0.025, 0.0), (0.03, 0.04)], at=(0.13, 0, 0.1), segments=14), "terracotta")
    a.add(sphere(0.022, (0.13, 0, 0.16), scale=(0.7, 0.7, 1.4), segments=10, rings=8), "leaf")
    a.add(sphere(0.012, (0.15, 0, 0.165), scale=(0.7, 0.7, 1.2), segments=8, rings=6, rot=(0, 0.6, 0)), "leaf")


# --- Wall hangings (hang on a wall; back at +Y) -------------------------------------------------


def wall_hanging_01(a):
    # Macrame hanging on a driftwood dowel.
    a.add(cylinder(0.012, 0.62, (0, 0, 0.88), segments=10, axis="X"), "wood_light")
    r = rng(11)
    for k in range(18):
        x = -0.26 + k * 0.03
        ln = 0.55 + 0.25 * math.cos(math.pi * (k - 8.5) / 18) + r.uniform(-0.02, 0.02)
        pts = [(x, 0, 0.87)]
        for j in range(1, 7):
            z = 0.87 - ln * j / 6
            pts.append((x + 0.012 * math.sin(j * 1.7 + k), 0.0, z))
        a.add(tube(pts, 0.005, 5), "macrame")
    for row in range(3):
        for k in range(8 - row):
            a.add(sphere(0.016, (-0.21 + row * 0.03 + k * 0.06, -0.006, 0.78 - row * 0.07), segments=8, rings=5), "macrame")


def wall_hanging_02(a):
    # Woven tapestry with rust arches and tassels.
    w, h = 0.5, 0.65
    a.add(cylinder(0.01, w + 0.1, (0, 0, h + 0.15), segments=10, axis="X"), "wood_dark")
    a.box("cream", (w, 0.012, h), (0, 0, h / 2 + 0.15), bevel=0.003)
    for k, (r, mat) in enumerate(((0.2, "rust"), (0.15, "ochre"), (0.1, "terracotta"))):
        pts = [(-r, 0.0)] + [(-r * math.cos(math.pi * j / 14), r * math.sin(math.pi * j / 14)) for j in range(1, 14)] + [(r, 0.0)]
        a.add(prism(pts, 0.004, at=(0, -0.008 - k * 0.002, 0.28), axis="Y"), mat)
    for k in range(9):
        _tassel(a, "rust" if k % 2 else "ochre", (-w / 2 + 0.03 + k * (w - 0.06) / 8, 0.0, 0.14), 0.09)


def wall_hanging_03(a):
    # Three hand-painted plates on the wall.
    for k, (x, z, r, mat, rim) in enumerate(((-0.2, 0.3, 0.13, "ceramic_white", "ceramic_blue"), (0.08, 0.45, 0.16, "cream", "terracotta"),
                                            (0.22, 0.15, 0.1, "ceramic_white", "sage"))):
        a.add(lathe([(0.0, 0.0), (r * 0.6, 0.0), (r, 0.015), (r, 0.02)], at=(x, 0.0, z), segments=28, axis="-Y"), mat)
        a.add(torus(r * 0.85, 0.008, at=(x, -0.014, z), segments=28, minor_segments=4, rot=(math.pi / 2, 0, 0)), rim)
        a.add(torus(r * 0.4, 0.006, at=(x, -0.005, z), segments=24, minor_segments=4, rot=(math.pi / 2, 0, 0)), rim)
        a.add(cylinder(r * 0.18, 0.004, (x, -0.003, z), segments=20, axis="Y"), rim)


def wall_hanging_04(a):
    # Pennant garland of little fabric flags.
    mats = ("rose", "cream", "sage", "mustard", "dusty_blue", "terracotta")
    pts = []
    for k in range(13):
        t = k / 12
        pts.append((-0.6 + 1.2 * t, 0.0, 0.3 - 0.12 * math.sin(math.pi * t)))
    a.add(tube(pts, 0.003, 4), "macrame")
    for k in range(11):
        t = (k + 0.5) / 11
        x = -0.6 + 1.2 * t
        z = 0.3 - 0.12 * math.sin(math.pi * t)
        a.add(prism([(-0.045, 0.0), (0.045, 0.0), (0.0, -0.11)], 0.003, at=(x, 0.0, z), axis="Y"), mats[k % len(mats)])


# --- Families -----------------------------------------------------------------------------------

FAMILIES = [
    {"family": "cushion", "group": "decor_extras", "category": "decor", "room": "sofas, armchairs, beds",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 6000, "collision": "none",
     "notes": "Standing upright; lean against a sofa back or bed headboard.",
     "variants": [
         {"id": "cushion_01", "name": "Piped linen cushion", "build": cushion_01, "desc": "Natural linen square with sage piping."},
         {"id": "cushion_02", "name": "Buttoned velvet cushion", "build": cushion_02, "desc": "Plump emerald velvet with a deep centre button."},
         {"id": "cushion_03", "name": "Ticking stripe cushion", "build": cushion_03, "desc": "Cream cotton with dusty blue stripes."},
         {"id": "cushion_04", "name": "Cable knit cushion", "build": cushion_04, "desc": "Chunky cream knit with raised cables."},
         {"id": "cushion_05", "name": "Mustard lumbar cushion", "build": cushion_05, "desc": "Long mustard cushion with a terracotta band and tassels."},
         {"id": "cushion_06", "name": "Round pleated cushion", "build": cushion_06, "desc": "Blush velvet round with pleats to a button."},
         {"id": "cushion_07", "name": "Kilim cushion", "build": cushion_07, "desc": "Terracotta weave with ochre and navy diamonds and corner tassels."},
         {"id": "cushion_08", "name": "Sheepskin cushion", "build": cushion_08, "desc": "Fluffy cream sheepskin cushion."},
     ]},
    {"family": "throw_blanket", "group": "decor_extras", "category": "decor", "room": "sofas, beds, baskets",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 3000, "collision": "none",
     "variants": [
         {"id": "throw_blanket_01", "name": "Fringed linen throw", "build": throw_01, "desc": "Folded oatmeal throw with fringed ends."},
         {"id": "throw_blanket_02", "name": "Plaid wool throw", "build": throw_02, "desc": "Folded rust wool with charcoal and cream checks."},
         {"id": "throw_blanket_03", "name": "Rolled knit throw", "build": throw_03, "desc": "Chunky cream knit rolled up with cable rings."},
         {"id": "throw_blanket_04", "name": "Stacked throws", "build": throw_04, "desc": "Sage linen folded on a dusty blue waffle throw."},
     ]},
    {"family": "book_stack", "group": "decor_extras", "category": "decor", "room": "coffee tables, shelves, desks",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 4000, "collision": "none",
     "variants": [
         {"id": "book_stack_01", "name": "Books with brass orb", "build": book_stack_01, "desc": "Three big books with a brass sphere on top."},
         {"id": "book_stack_02", "name": "Books with fern", "build": book_stack_02, "desc": "Two books and a little potted fern."},
         {"id": "book_stack_03", "name": "Books with hurricane", "build": book_stack_03, "desc": "Books under a glass hurricane with a pillar candle."},
         {"id": "book_stack_04", "name": "Books between bookends", "build": book_stack_04, "desc": "A row of books held by walnut bookends."},
         {"id": "book_stack_05", "name": "Magazines and glasses", "build": book_stack_05, "desc": "Fanned magazines, a book and reading glasses."},
         {"id": "book_stack_06", "name": "Leaning books with bud vase", "build": book_stack_06, "desc": "Leaning books beside a terracotta bud vase."},
     ]},
    {"family": "candle_holder", "group": "decor_extras", "category": "decor", "room": "tables, mantels, shelves",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 4000, "collision": "none",
     "notes": "Flames use the glowing fire_glow material; add a small OmniLight3D for real light.",
     "variants": [
         {"id": "candle_holder_01", "name": "Brass candlestick trio", "build": candle_holder_01, "desc": "Three turned brass candlesticks with cream tapers."},
         {"id": "candle_holder_02", "name": "Glass hurricane", "build": candle_holder_02, "desc": "Glass hurricane on a wooden base with a pillar candle."},
         {"id": "candle_holder_03", "name": "Ceramic chamberstick", "build": candle_holder_03, "desc": "Glazed chamberstick with a finger loop and a taper."},
         {"id": "candle_holder_04", "name": "Tealight trio", "build": candle_holder_04, "desc": "Three smoked tealight glasses on a marble slab."},
         {"id": "candle_holder_05", "name": "Iron candelabra", "build": candle_holder_05, "desc": "Black iron five-arm candelabra with tapers."},
         {"id": "candle_holder_06", "name": "Oak pillar holders", "build": candle_holder_06, "desc": "A pair of chunky turned oak holders with pillar candles."},
     ]},
    {"family": "deco_tray", "group": "decor_extras", "category": "decor", "room": "coffee tables, dressers, kitchen",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 5000, "collision": "none",
     "variants": [
         {"id": "deco_tray_01", "name": "Marble vanity tray", "build": tray_01, "desc": "White marble tray with perfume bottles and a dish."},
         {"id": "deco_tray_02", "name": "Rattan tray with mugs", "build": tray_02, "desc": "Round rattan tray with two mugs."},
         {"id": "deco_tray_03", "name": "Walnut tea tray", "build": tray_03, "desc": "Walnut serving tray with a blue teapot and cups."},
         {"id": "deco_tray_04", "name": "Brass carafe tray", "build": tray_04, "desc": "Round brass tray with a glass carafe and two glasses."},
         {"id": "deco_tray_05", "name": "Lacquer catch-all tray", "build": tray_05, "desc": "Black tray with a candle, a small bowl and a remote."},
     ]},
    {"family": "sculpture", "group": "decor_extras", "category": "decor", "room": "shelves, sideboards, desks",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 4000, "collision": "none",
     "variants": [
         {"id": "sculpture_01", "name": "Brass ring sculpture", "build": sculpture_01, "desc": "Brass ring standing on a travertine block."},
         {"id": "sculpture_02", "name": "Pebble cairn", "build": sculpture_02, "desc": "Five balanced stones in greys."},
         {"id": "sculpture_03", "name": "Faceted orb", "build": sculpture_03, "desc": "Faceted white ceramic orb on a walnut plinth."},
         {"id": "sculpture_04", "name": "Wooden bird", "build": sculpture_04, "desc": "Carved oak bird on a little stand."},
         {"id": "sculpture_05", "name": "Knot sculpture", "build": sculpture_05, "desc": "Black trefoil knot on a marble disc."},
         {"id": "sculpture_06", "name": "Leaning arches", "build": sculpture_06, "desc": "Two terracotta and cream arches leaning together."},
         {"id": "sculpture_07", "name": "Disc column", "build": sculpture_07, "desc": "Stacked discs in sage, cream and terracotta."},
         {"id": "sculpture_08", "name": "Walnut wave", "build": sculpture_08, "desc": "Twisted walnut ribbon on a travertine base."},
     ]},
    {"family": "deco_basket", "group": "decor_extras", "category": "decor", "room": "living, bedrooms, bathroom",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 6000, "collision": "cylinder",
     "variants": [
         {"id": "deco_basket_01", "name": "Seagrass belly basket", "build": basket_01, "desc": "Round seagrass basket with rope handles."},
         {"id": "deco_basket_02", "name": "Wire towel basket", "build": basket_02, "desc": "Black wire basket of rolled towels."},
         {"id": "deco_basket_03", "name": "Log basket with blanket", "build": basket_03, "desc": "Tall woven basket with a rust blanket."},
         {"id": "deco_basket_04", "name": "Lidded rattan basket", "build": basket_04, "desc": "Small rattan basket with a lid and leather tab."},
         {"id": "deco_basket_05", "name": "Striped rope basket", "build": basket_05, "desc": "Cotton rope basket with charcoal bands."},
     ]},
    {"family": "lantern", "group": "decor_extras", "category": "decor", "room": "floors, terrace, mantels",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 4000, "collision": "box",
     "variants": [
         {"id": "lantern_01", "name": "Black metal lantern", "build": lantern_01, "desc": "Black lantern with glass panes and a pillar candle."},
         {"id": "lantern_02", "name": "Moroccan lantern", "build": lantern_02, "desc": "Brass lantern with smoked glass and a pointed dome."},
         {"id": "lantern_03", "name": "Whitewashed lantern", "build": lantern_03, "desc": "White wooden lantern with a rope handle and two candles."},
         {"id": "lantern_04", "name": "Paper floor lantern", "build": lantern_04, "desc": "Round ribbed paper lantern on three short legs."},
     ]},
    {"family": "table_clock", "group": "decor_extras", "category": "decor", "room": "nightstands, mantels, desks",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 3000, "collision": "none",
     "variants": [
         {"id": "table_clock_01", "name": "Twin-bell alarm clock", "build": clock_01, "desc": "Mint alarm clock with chrome bells."},
         {"id": "table_clock_02", "name": "Walnut mantel clock", "build": clock_02, "desc": "Arched walnut mantel clock with a brass bezel."},
         {"id": "table_clock_03", "name": "Concrete cube clock", "build": clock_03, "desc": "Minimal concrete cube with black hands."},
         {"id": "table_clock_04", "name": "Carriage clock", "build": clock_04, "desc": "Brass carriage clock with glass sides."},
     ]},
    {"family": "desk_decor", "group": "decor_extras", "category": "decor", "room": "study, desks",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 4000, "collision": "none",
     "variants": [
         {"id": "desk_decor_01", "name": "Desk globe", "build": desk_decor_01, "desc": "Blue globe on a walnut stand with a brass meridian."},
         {"id": "desk_decor_02", "name": "Hourglass", "build": desk_decor_02, "desc": "Glass hourglass in a walnut frame."},
         {"id": "desk_decor_03", "name": "Pen cup", "build": desk_decor_03, "desc": "Terracotta cup of coloured pencils and a ruler."},
         {"id": "desk_decor_04", "name": "Letter rack", "build": desk_decor_04, "desc": "Oak letter rack with envelopes and a postcard."},
         {"id": "desk_decor_05", "name": "Notebook and magnifier", "build": desk_decor_05, "desc": "Leather notebook, brass magnifier and a glass paperweight."},
     ]},
    {"family": "cloche", "group": "decor_extras", "category": "decor", "room": "shelves, tables",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 5000, "collision": "none",
     "variants": [
         {"id": "cloche_01", "name": "Succulent cloche", "build": cloche_01, "desc": "Glass dome on oak over a little succulent."},
         {"id": "cloche_02", "name": "Geometric terrarium", "build": cloche_02, "desc": "Brass hexagon terrarium with ferns and moss."},
         {"id": "cloche_03", "name": "Bottle garden", "build": cloche_03, "desc": "Round glass bottle garden with a cork stopper."},
         {"id": "cloche_04", "name": "Rose bell jar", "build": cloche_04, "desc": "Bell jar over a single dried rose."},
     ]},
    {"family": "storage_jar", "group": "decor_extras", "category": "decor", "room": "kitchen",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 4000, "collision": "none",
     "variants": [
         {"id": "storage_jar_01", "name": "Pantry jars", "build": storage_jar_01, "desc": "Three glass jars with oak lids: pasta, lentils and coffee."},
         {"id": "storage_jar_02", "name": "Canister trio", "build": storage_jar_02, "desc": "Cream, sage and terracotta canisters with brass knobs."},
         {"id": "storage_jar_03", "name": "Oil and vinegar", "build": storage_jar_03, "desc": "Two glass bottles on a slate board."},
         {"id": "storage_jar_04", "name": "Spice rack", "build": storage_jar_04, "desc": "Oak two-tier rack of little spice jars."},
     ]},
    {"family": "bookend", "group": "decor_extras", "category": "decor", "room": "shelves, desks",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 3000, "collision": "none",
     "variants": [
         {"id": "bookend_01", "name": "Marble half-moons", "build": bookend_01, "desc": "A pair of white marble half-moon bookends."},
         {"id": "bookend_02", "name": "Brass triangles", "build": bookend_02, "desc": "A pair of brass and black triangle bookends."},
         {"id": "bookend_03", "name": "Oak arches with books", "build": bookend_03, "desc": "Oak arch bookends holding seven books."},
         {"id": "bookend_04", "name": "Concrete cubes", "build": bookend_04, "desc": "Concrete cube bookends with a little cactus."},
     ]},
    {"family": "wall_hanging", "group": "decor_extras", "category": "decor", "room": "walls",
     "replaces": "(new)", "priority": 3, "target": (None, None, None), "tolerance": 0.3, "tri_budget": 6000, "collision": "none",
     "notes": "Hangs flat on a wall; the back is at +Y in Blender.",
     "variants": [
         {"id": "wall_hanging_01", "name": "Macrame hanging", "build": wall_hanging_01, "desc": "Cotton macrame on a driftwood dowel."},
         {"id": "wall_hanging_02", "name": "Arch tapestry", "build": wall_hanging_02, "desc": "Cream weave with rust and ochre arches and tassels."},
         {"id": "wall_hanging_03", "name": "Plate wall", "build": wall_hanging_03, "desc": "Three painted plates in blue, terracotta and sage."},
         {"id": "wall_hanging_04", "name": "Pennant garland", "build": wall_hanging_04, "desc": "A swag of little fabric flags."},
     ]},
]
