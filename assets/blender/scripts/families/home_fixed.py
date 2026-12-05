"""Alternatives for the pieces of the house that used to be fixed: the kitchen
run, the island, the shower, the small WC basin, the kids' low shelf and ball,
hall runners and bath mats, ceiling lamps, framed prints, garden trees, the
pool-side record cabinet and its speaker.

Front is -Y in Blender (+Z in Godot); origin at the bottom centre. Only
palette materials from olh_kit.PALETTE are used, so every piece takes the
material choices of content/materials.json."""

import math

from olh_kit import box, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, rng
from parts import shade, pot, leaf_crown

# --- Kitchen run (4.80 x 0.65, worktop 0.90, wall units up to 2.30) ---------------------

RUN_W, RUN_D, RUN_TOP = 4.8, 0.65, 0.9


def _handle(a, mat, kind, x, y, z, vertical=False, length=0.14):
    if kind == "bar":
        if vertical:
            a.add(tube([(x, y + 0.012, z - length / 2), (x, y - 0.012, z - length / 2), (x, y - 0.012, z + length / 2), (x, y + 0.012, z + length / 2)], 0.006, 6), mat)
        else:
            a.add(tube([(x - length / 2, y + 0.012, z), (x - length / 2, y - 0.012, z), (x + length / 2, y - 0.012, z), (x + length / 2, y + 0.012, z)], 0.006, 6), mat)
    elif kind == "knob":
        a.add(sphere(0.016, (x, y - 0.006, z), scale=(1, 0.8, 1), segments=10, rings=6), mat)
    elif kind == "edge":
        a.box(mat, (length if not vertical else 0.012, 0.016, 0.012 if not vertical else length), (x, y, z))


def _sink(a, x, top, metal="stainless", tap="chrome"):
    a.box(metal, (0.62, 0.46, 0.012), (x, -0.02, top + 0.006), bevel=0.004)
    a.box("charcoal", (0.5, 0.36, 0.01), (x, -0.02, top + 0.009))
    a.add(cylinder(0.02, 0.02, (x, -0.02, top + 0.016), segments=12), metal)
    tx, ty = x, RUN_D / 2 - 0.12
    a.add(cylinder(0.022, 0.03, (tx, ty, top + 0.015), segments=12), tap)
    a.add(tube([(tx, ty, top + 0.02), (tx, ty, top + 0.3), (tx, ty - 0.03, top + 0.34), (tx, ty - 0.2, top + 0.34), (tx, ty - 0.22, top + 0.3)], 0.012, 8), tap)
    a.box(tap, (0.015, 0.06, 0.015), (tx + 0.05, ty, top + 0.06))


def _hob(a, x, top, glass="charcoal", ring="metal"):
    a.box(glass, (0.58, 0.5, 0.008), (x, -0.02, top + 0.004), bevel=0.002)
    for dx, dy, r in ((-0.14, -0.13, 0.08), (0.14, -0.13, 0.065), (-0.14, 0.12, 0.065), (0.14, 0.12, 0.08)):
        a.add(torus(r, 0.005, at=(x + dx, -0.02 + dy, top + 0.009), segments=20, minor_segments=4), ring)


def _oven(a, x, front_y, metal="stainless"):
    a.box(metal, (0.58, 0.02, 0.7), (x, front_y - 0.002, 0.48), bevel=0.004)
    a.box("smoked_glass", (0.46, 0.006, 0.36), (x, front_y - 0.014, 0.44))
    a.box(metal, (0.5, 0.025, 0.02), (x, front_y - 0.03, 0.7), bevel=0.006)
    a.box("screen", (0.46, 0.006, 0.06), (x, front_y - 0.014, 0.78))


def kitchen_run(a, fronts, top_mat, body, handle, handle_mat, upper="cabinets", upper_mat=None,
                hood_mat="stainless", splash="white_paint", plinth_mat=None, sink_metal="stainless", tap="chrome"):
    w, d, top = RUN_W, RUN_D, RUN_TOP
    front_y = -d / 2 + 0.03
    upper_mat = upper_mat or fronts
    plinth_mat = plinth_mat or body
    # Carcass, plinth and worktop.
    a.box(plinth_mat, (w - 0.02, d - 0.1, 0.1), (0, 0.02, 0.05))
    a.box(body, (w - 0.02, d - 0.04, top - 0.14), (0, 0.02, 0.1 + (top - 0.14) / 2))
    a.box(top_mat, (w, d, 0.04), (0, 0, top - 0.02), bevel=0.004)
    bays = 8
    bay = (w - 0.02) / bays
    hob_bay, sink_bay = 2, 6
    for i in range(bays):
        x = -w / 2 + 0.01 + bay * (i + 0.5)
        if i == hob_bay:
            _oven(a, x, front_y)
            continue
        if i in (0, bays - 1):
            # Three drawers at the ends.
            for k in range(3):
                z = 0.12 + (top - 0.18) * (k + 0.5) / 3
                a.box(fronts, (bay - 0.008, 0.02, (top - 0.18) / 3 - 0.008), (x, front_y - 0.01, z), bevel=0.003)
                _handle(a, handle_mat, handle, x, front_y - 0.022, z + (top - 0.18) / 6 - 0.04, length=0.16)
        else:
            a.box(fronts, (bay - 0.008, 0.02, top - 0.18), (x, front_y - 0.01, 0.12 + (top - 0.18) / 2), bevel=0.003)
            side = 1 if i % 2 else -1
            _handle(a, handle_mat, handle, x + side * (bay / 2 - 0.06), front_y - 0.022, top - 0.2, vertical=True)
    hob_x = -w / 2 + 0.01 + bay * (hob_bay + 0.5)
    sink_x = -w / 2 + 0.01 + bay * (sink_bay + 0.5)
    _hob(a, hob_x, top)
    _sink(a, sink_x, top, sink_metal, tap)
    # Splashback.
    a.box(splash, (w, 0.012, 0.55), (0, d / 2 - 0.006, top + 0.275))
    # Hood over the hob.
    a.box(hood_mat, (0.7, 0.42, 0.12), (hob_x, d / 2 - 0.21, top + 0.75), bevel=0.01)
    a.box(hood_mat, (0.3, 0.26, 0.68), (hob_x, d / 2 - 0.13, top + 1.15 + 0.06), bevel=0.006)
    # Wall units or open shelves.
    for i in range(bays):
        if abs(i - hob_bay) <= 0:
            continue
        x = -w / 2 + 0.01 + bay * (i + 0.5)
        if upper == "cabinets":
            a.box(upper_mat, (bay - 0.01, 0.34, 0.7), (x, d / 2 - 0.17, top + 1.05), bevel=0.004)
            side = 1 if i % 2 else -1
            _handle(a, handle_mat, handle, x + side * (bay / 2 - 0.06), d / 2 - 0.345, top + 0.78, vertical=True, length=0.12)
        elif upper == "glass":
            a.box(upper_mat, (bay - 0.01, 0.34, 0.7), (x, d / 2 - 0.17, top + 1.05), bevel=0.004)
            a.box("clear_glass", (bay - 0.1, 0.006, 0.58), (x, d / 2 - 0.343, top + 1.05))
            for k in range(2):
                a.box("ceramic_white", (bay * 0.5, 0.18, 0.02), (x, d / 2 - 0.15, top + 0.9 + k * 0.25))
    if upper == "shelves":
        for k in range(2):
            z = top + 0.6 + k * 0.4
            for span in ((-w / 2 + 0.05, hob_x - 0.45), (hob_x + 0.45, w / 2 - 0.05)):
                length = span[1] - span[0]
                cx = (span[0] + span[1]) / 2
                a.box(upper_mat, (length, 0.26, 0.035), (cx, d / 2 - 0.13, z), bevel=0.004)
                r = rng(int(z * 100))
                for j in range(int(length / 0.35)):
                    px = span[0] + 0.15 + j * 0.35
                    kind = r.random()
                    if kind < 0.4:
                        a.add(cylinder(0.05, 0.14, (px, d / 2 - 0.13, z + 0.0875), segments=12), "ceramic_white")
                    elif kind < 0.7:
                        a.add(cylinder(0.04, 0.16, (px, d / 2 - 0.13, z + 0.0975), segments=12), "clear_glass")
                    else:
                        a.box("ceramic_glaze", (0.2, 0.18, 0.05), (px, d / 2 - 0.13, z + 0.0425), bevel=0.01)


def kitchen_run_01(a):
    # Sage shaker fronts, brass knobs, oak worktop, cream wall units.
    kitchen_run(a, "sage", "oak", "sage", "knob", "brass", upper="cabinets", upper_mat="cream", splash="ceramic_white", tap="brass", sink_metal="ceramic_white")


def kitchen_run_02(a):
    # White handleless fronts, marble worktop, open oak shelves.
    kitchen_run(a, "laminate_white", "marble", "laminate_white", "edge", "stainless", upper="shelves", upper_mat="oak", splash="marble", hood_mat="matte_white")


def kitchen_run_03(a):
    # Walnut fronts, concrete worktop, black bar pulls, black hood.
    kitchen_run(a, "wood_walnut", "concrete", "wood_walnut", "bar", "metal_black", upper="cabinets", upper_mat="wood_walnut", hood_mat="metal_black", splash="concrete", tap="metal_black")


def kitchen_run_04(a):
    # Navy fronts, white marble, brass bars and glass-front wall units.
    kitchen_run(a, "navy", "marble", "navy", "bar", "brass", upper="glass", upper_mat="navy", splash="ceramic_white", tap="brass")


# --- Kitchen island (2.60 x 1.20 x 0.92) --------------------------------------------------


def _island(a, body, top_mat, fronts, handle, handle_mat, waterfall=False, shelves=False, legs=None):
    w, d, h = 2.6, 1.2, 0.92
    t = 0.05
    over = 0.25  # Seating overhang on the back (+Y) side.
    a.box(top_mat, (w, d, t), (0, 0, h - t / 2), bevel=0.006)
    body_d = d - over
    by = -over / 2
    if waterfall:
        for sx in (-1, 1):
            a.box(top_mat, (t, d, h - t), (sx * (w / 2 - t / 2), 0, (h - t) / 2), bevel=0.004)
        a.box(body, (w - 2 * t - 0.02, body_d - 0.04, h - t - 0.1), (0, by + 0.02, 0.1 + (h - t - 0.1) / 2))
    elif legs:
        a.box(body, (w - 0.3, body_d - 0.04, h - t - 0.1), (0, by + 0.02, 0.1 + (h - t - 0.1) / 2))
        for sx in (-1, 1):
            for sy in (-1, 1):
                a.add(cylinder(0.04, h - t, (sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), (h - t) / 2), r2=0.03, segments=12), legs)
    else:
        a.box(body, (w - 0.02, body_d - 0.04, h - t - 0.1), (0, by + 0.02, 0.1 + (h - t - 0.1) / 2))
    a.box("charcoal", (w - 0.12, body_d - 0.12, 0.1), (0, by + 0.02, 0.05))
    front_y = by - body_d / 2 + 0.02
    inner = w - 0.3 if (legs or waterfall) else w - 0.04
    n = 4
    for i in range(n):
        x = -inner / 2 + inner * (i + 0.5) / n
        if shelves and i in (0, n - 1):
            a.box("wood_dark", (inner / n - 0.02, 0.01, h - t - 0.16), (x, front_y + 0.3, 0.1 + (h - t - 0.1) / 2))
            for k in range(2):
                a.box(body, (inner / n - 0.02, body_d - 0.1, 0.02), (x, by, 0.12 + k * 0.36))
            a.add(cylinder(0.09, 0.2, (x, front_y + 0.2, 0.47 + 0.1), segments=14), "ceramic_glaze")
            continue
        a.box(fronts, (inner / n - 0.01, 0.02, h - t - 0.16), (x, front_y - 0.01, 0.1 + (h - t - 0.1) / 2), bevel=0.003)
        _handle(a, handle_mat, handle, x, front_y - 0.022, h - t - 0.12, length=0.18)


def kitchen_island_01(a):
    # White marble waterfall island with sage doors and brass bars.
    _island(a, "sage", "marble", "sage", "bar", "brass", waterfall=True)


def kitchen_island_02(a):
    # Oak butcher-block top on a cream body with open end shelves.
    _island(a, "cream", "oak", "cream", "knob", "wood_dark", shelves=True)


def kitchen_island_03(a):
    # Concrete slab on a walnut body standing on black legs.
    _island(a, "wood_walnut", "concrete", "wood_walnut", "bar", "metal_black", legs="metal_black")


def kitchen_island_04(a):
    # Two-tone navy island with a white top and stainless edge pulls.
    _island(a, "navy", "laminate_white", "navy", "edge", "stainless")


# --- Shower (1.30 x 1.30, glass 2.0) ------------------------------------------------------


def _shower(a, tray, metal, frame=None, duckboard=False, head="rain", glass="clear_glass"):
    s = 1.3
    a.box(tray, (s, s, 0.06), (0, 0, 0.03), bevel=0.01)
    a.add(cylinder(0.06, 0.004, (0.25, 0.25, 0.062), segments=16), metal)
    if duckboard:
        for k in range(9):
            a.box("teak", (s * 0.7, 0.07, 0.025), (0, -s * 0.35 + k * 0.0875, 0.075), bevel=0.004)
    # Glass panel on the front (the entry stays open on the right).
    panel = 0.8
    px = -s / 2 + panel / 2
    a.box(glass, (panel, 0.012, 1.95), (px, -s / 2 + 0.02, 0.06 + 1.95 / 2))
    a.box(frame or metal, (panel, 0.025, 0.02), (px, -s / 2 + 0.02, 0.06 + 1.95))
    a.box(frame or metal, (0.025, 0.025, 1.95), (px - panel / 2, -s / 2 + 0.02, 0.06 + 1.95 / 2))
    if frame:
        for z in (0.06 + 0.65, 0.06 + 1.3):
            a.box(frame, (panel, 0.02, 0.02), (px, -s / 2 + 0.02, z))
        a.box(frame, (0.02, 0.02, 1.95), (px, -s / 2 + 0.02, 0.06 + 1.95 / 2))
    # Fittings on the back wall (+Y).
    wy = s / 2 - 0.03
    a.box(metal, (0.12, 0.04, 0.12), (0, wy, 1.1), bevel=0.01)
    a.add(cylinder(0.025, 0.04, (0, wy - 0.03, 1.1), segments=12, axis="Y"), metal)
    a.add(tube([(0, wy, 1.1), (0, wy, 2.05)], 0.013, 8), metal)
    if head == "rain":
        a.add(tube([(0, wy, 2.05), (0, wy - 0.3, 2.05)], 0.012, 8), metal)
        a.add(cylinder(0.14, 0.015, (0, wy - 0.36, 2.03), segments=24), metal)
    else:
        a.add(tube([(0, wy, 1.9), (0, wy - 0.12, 1.95)], 0.012, 8), metal)
        a.add(cylinder(0.05, 0.08, (0, wy - 0.15, 1.92), r2=0.035, segments=16, rot=(math.radians(-60), 0, 0)), metal)
    # A shelf niche with two bottles.
    a.box(metal, (0.3, 0.12, 0.015), (0.4, wy - 0.05, 1.2))
    a.add(cylinder(0.03, 0.16, (0.33, wy - 0.05, 1.29), segments=10), "pink_light")
    a.add(cylinder(0.028, 0.14, (0.45, wy - 0.05, 1.28), segments=10), "sage")


def shower_01(a):
    # White tray, chrome rain head, clear glass.
    _shower(a, "ceramic_white", "chrome")


def shower_02(a):
    # Travertine tray, brushed brass fittings, teak duckboard.
    _shower(a, "travertine", "brass", duckboard=True)


def shower_03(a):
    # Black-framed grid glass on a grey tray with a black hand shower.
    _shower(a, "concrete", "metal_black", frame="metal_black", head="hand")


# --- Small WC basin (0.55 x 0.42 x 0.85) --------------------------------------------------


def _basin_bowl(a, mat, z, r=0.2, depth=0.12, shape="round"):
    if shape == "round":
        a.add(lathe([(0.06, 0.0), (r * 0.8, depth * 0.4), (r, depth), (r - 0.012, depth), (r * 0.75, depth * 0.35), (0.0, 0.02)], at=(0, -0.02, z), segments=24, cap_bottom=True, cap_top=False), mat)
    else:
        a.box(mat, (r * 2, r * 1.6, depth), (0, -0.02, z + depth / 2), bevel=0.02)
        a.box("charcoal", (r * 1.7, r * 1.3, 0.01), (0, -0.02, z + depth - 0.004))


def _basin_tap(a, metal, z, y=0.14):
    a.add(cylinder(0.018, 0.12, (0, y, z + 0.06), segments=12), metal)
    a.add(tube([(0, y, z + 0.11), (0, y - 0.1, z + 0.11), (0, y - 0.11, z + 0.09)], 0.009, 8), metal)
    a.box(metal, (0.05, 0.012, 0.012), (0.035, y, z + 0.115))


def wc_basin_01(a):
    # Classic white pedestal basin with a chrome tap.
    a.add(lathe([(0.11, 0.0), (0.08, 0.05), (0.06, 0.4), (0.09, 0.7), (0.0, 0.7)], at=(0, 0.02, 0), segments=20), "ceramic_white")
    a.box("ceramic_white", (0.55, 0.4, 0.1), (0, 0, 0.75), bevel=0.04)
    a.box("charcoal", (0.42, 0.26, 0.01), (0, -0.02, 0.8))
    _basin_tap(a, "chrome", 0.8)


def wc_basin_02(a):
    # Round ceramic bowl on a floating oak shelf with a towel.
    a.box("oak", (0.55, 0.42, 0.05), (0, 0, 0.7), bevel=0.006)
    a.box("oak", (0.5, 0.02, 0.4), (0, 0.2, 0.5))
    _basin_bowl(a, "ceramic_glaze", 0.725, r=0.17, depth=0.11)
    _basin_tap(a, "brass", 0.725, y=0.17)
    a.box("linen", (0.36, 0.06, 0.24), (0, -0.19, 0.56), bevel=0.02)
    # A woven basket on the floor under the shelf.
    a.add(cylinder(0.15, 0.26, (0, 0.02, 0.13), r2=0.17, segments=18), "wicker")
    a.add(cylinder(0.13, 0.08, (0, 0.02, 0.26), segments=14), "linen")


def wc_basin_03(a):
    # Marble-topped stand on black legs with a square basin.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.025, 0.025, 0.72), (sx * 0.25, sy * 0.18, 0.36))
    a.box("metal_black", (0.52, 0.38, 0.02), (0, 0, 0.18))
    a.box("wicker", (0.3, 0.26, 0.14), (0, 0, 0.26), bevel=0.02)
    a.box("marble", (0.55, 0.42, 0.04), (0, 0, 0.74), bevel=0.004)
    _basin_bowl(a, "ceramic_white", 0.76, r=0.15, depth=0.1, shape="square")
    _basin_tap(a, "metal_black", 0.76, y=0.17)


# --- Kids' low shelf (1.40 x 0.35 x 1.00) -------------------------------------------------


def _books_row(a, x0, x1, y, z, h, seed):
    r = rng(seed)
    x = x0
    mats = ["book_blue", "book_rust", "book_sage", "book_cream", "mustard", "teal"]
    while x < x1 - 0.03:
        t = 0.02 + r.random() * 0.02
        bh = h * (0.7 + r.random() * 0.3)
        a.box(mats[int(r.random() * len(mats))], (t, 0.18, bh), (x + t / 2, y, z + bh / 2), bevel=0.002)
        x += t + 0.003


def low_shelf_01(a):
    # White cube shelf, three by two, with books, a basket and a toy car.
    w, d, h = 1.4, 0.35, 1.0
    t = 0.025
    a.box("matte_white", (w, d, t), (0, 0, h - t / 2))
    a.box("matte_white", (w, d, t), (0, 0, t / 2))
    a.box("matte_white", (w, d, t), (0, 0, h / 2))
    for k in range(4):
        a.box("matte_white", (t, d, h), (-w / 2 + t / 2 + k * (w - t) / 3, 0, h / 2))
    a.box("matte_white", (w, 0.01, h), (0, d / 2 - 0.005, h / 2))
    cw = (w - t) / 3
    _books_row(a, -w / 2 + t, -w / 2 + cw, 0.0, h / 2 + t / 2, 0.3, 3)
    a.box("wicker", (cw - 0.06, d - 0.06, 0.3), (0, 0, t + 0.15), bevel=0.02)
    a.box("pink_light", (cw - 0.08, d - 0.08, 0.26), (w / 2 - cw / 2 - t / 2, 0, t + 0.13), bevel=0.03)
    a.box("red_vinyl", (0.2, 0.1, 0.07), (0, 0, h / 2 + t / 2 + 0.05), bevel=0.02)
    for sx in (-0.06, 0.06):
        a.add(cylinder(0.025, 0.11, (sx, 0, h / 2 + t / 2 + 0.025), segments=10, axis="Y"), "charcoal")
    _books_row(a, w / 2 - cw, w / 2 - t, 0.0, h / 2 + t / 2, 0.32, 5)


def low_shelf_02(a):
    # Oak ladder-style shelf with three boards and storage tubs.
    w, d, h = 1.4, 0.35, 1.0
    for sx in (-1, 1):
        a.box("oak", (0.04, 0.04, h), (sx * (w / 2 - 0.02), d / 2 - 0.02, h / 2))
        a.box("oak", (0.04, 0.04, h), (sx * (w / 2 - 0.02), -d / 2 + 0.02, h / 2))
    for k, z in enumerate((0.08, 0.45, 0.8)):
        a.box("oak", (w, d, 0.025), (0, 0, z), bevel=0.003)
    for k, mat in enumerate(("dusty_blue", "mustard", "sage")):
        a.box(mat, (0.38, d - 0.06, 0.28), (-0.45 + k * 0.45, 0, 0.08 + 0.0125 + 0.14), bevel=0.03)
    _books_row(a, -0.6, 0.1, 0, 0.4625, 0.28, 9)
    a.add(sphere(0.09, (0.35, 0, 0.55), segments=14, rings=8), "terracotta")
    a.add(cylinder(0.05, 0.1, (0.35, 0, 0.8125 + 0.05), segments=12), "ceramic_white")
    a.add(sphere(0.07, (0.35, 0, 0.92 + 0.02), segments=10, rings=6), "leaf")


def low_shelf_03(a):
    # Navy house-shaped bookcase with a pitched top and two shelves.
    w, d, h = 1.4, 0.35, 1.0
    wall_h = 0.78
    a.add(prism([(-w / 2, 0.0), (w / 2, 0.0), (w / 2, wall_h), (0.0, h), (-w / 2, wall_h)], 0.02, at=(0, d / 2 - 0.01, 0)), "navy")
    for sx in (-1, 1):
        a.box("navy", (0.025, d, wall_h), (sx * (w / 2 - 0.0125), 0, wall_h / 2))
        ang = math.atan2(h - wall_h, w / 2)
        ln = math.hypot(w / 2, h - wall_h)
        a.box("navy", (ln, d, 0.025), (sx * w / 4, 0, wall_h + (h - wall_h) / 2), rot=(0, sx * ang, 0))
    for z in (0.02, 0.4):
        a.box("white_paint", (w - 0.05, d - 0.02, 0.025), (0, 0, z + 0.0125))
    _books_row(a, -0.62, 0.0, 0, 0.0325, 0.32, 11)
    _books_row(a, 0.1, 0.6, 0, 0.4125, 0.3, 12)
    a.add(sphere(0.11, (0.35, 0, 0.0325 + 0.11), segments=14, rings=8), "retro_yellow")
    a.box("red_vinyl", (0.2, 0.2, 0.2), (-0.4, 0, 0.4125 + 0.1), bevel=0.02)


# --- Ball (0.22) --------------------------------------------------------------------------


def toy_ball_01(a):
    # Black and white football.
    r = 0.11
    a.add(sphere(r, (0, 0, r), segments=18, rings=12), "matte_white")
    for d in ((0, 0, 1), (0.8, 0.3, 0.5), (-0.8, 0.3, 0.5), (0, 0.3, -0.95), (0.5, -0.6, 0.6), (-0.5, -0.6, -0.6), (0.4, -0.9, -0.1), (-0.3, 0.9, 0.2)):
        v = math.sqrt(sum(c * c for c in d))
        n = [c / v for c in d]
        a.add(sphere(0.032, (n[0] * r * 0.76, n[1] * r * 0.76, r + n[2] * r * 0.76), segments=8, rings=5), "charcoal")


def toy_ball_02(a):
    # Orange basketball with dark seams.
    r = 0.11
    a.add(sphere(r, (0, 0, r), segments=18, rings=12), "burnt_orange")
    a.add(torus(r * 1.005, 0.003, at=(0, 0, r), segments=28, minor_segments=4), "charcoal")
    a.add(torus(r * 1.005, 0.003, at=(0, 0, r), segments=28, minor_segments=4, rot=(math.pi / 2, 0, 0)), "charcoal")
    a.add(torus(r * 1.005, 0.003, at=(0, 0, r), segments=28, minor_segments=4, rot=(0, math.pi / 2, 0)), "charcoal")


def toy_ball_03(a):
    # Striped beach ball.
    r = 0.11
    a.add(sphere(r, (0, 0, r), segments=18, rings=12), "matte_white")
    for k, mat in enumerate(("red_vinyl", "retro_yellow", "memphis_teal")):
        a.add(torus(r * 0.995, 0.01, at=(0, 0, r), segments=24, minor_segments=6, rot=(math.pi / 2, 0, k * math.pi / 3)), mat)


def toy_ball_04(a):
    # Volleyball in cream, blue and yellow bands.
    r = 0.11
    a.add(sphere(r, (0, 0, r), segments=18, rings=12), "cream")
    for k, mat in enumerate(("dusty_blue", "mustard")):
        a.add(torus(r * 0.995, 0.009, at=(0, 0, r), segments=24, minor_segments=6, rot=(math.pi / 2 * (k + 1), 0, k * 0.8)), mat)


# --- Runners (1.00 x 4.00) and bath mats (0.70 x 1.10) ------------------------------------


def _flat_rug(a, w, l, base, border=None, border_w=0.06, stripes=None, pattern=None, t=0.012, tassels=None):
    a.box(base, (w, l, t), (0, 0, t / 2), bevel=0.003)
    if border:
        for sx in (-1, 1):
            a.box(border, (border_w, l - 0.02, 0.003), (sx * (w / 2 - border_w / 2 - 0.02), 0, t + 0.0015))
        for sy in (-1, 1):
            a.box(border, (w - 0.04, border_w, 0.003), (0, sy * (l / 2 - border_w / 2 - 0.02), t + 0.0015))
    if stripes:
        n = len(stripes)
        for k, mat in enumerate(stripes):
            y = -l / 2 + l * (k + 0.5) / n
            a.box(mat, (w * 0.7, l / n * 0.25, 0.003), (0, y, t + 0.0015))
    if pattern == "diamonds":
        n = int(l / 0.5)
        for k in range(n):
            y = -l / 2 + 0.25 + k * 0.5
            a.box(border or "terracotta", (0.22, 0.22, 0.003), (0, y, t + 0.0015), rot=(0, 0, math.pi / 4))
    if tassels:
        for sy in (-1, 1):
            for k in range(int(w / 0.05)):
                x = -w / 2 + 0.025 + k * 0.05
                a.box(tassels, (0.012, 0.05, 0.004), (x, sy * (l / 2 + 0.02), 0.002))


def runner_01(a):
    # Cream wool runner with a terracotta border.
    _flat_rug(a, 1.0, 4.0, "rug_wool", border="terracotta")


def runner_02(a):
    # Navy runner with cream diamonds and tassels.
    _flat_rug(a, 1.0, 4.0, "navy", border="cream", pattern="diamonds", tassels="cream")


def runner_03(a):
    # Sage runner with ochre bands.
    _flat_rug(a, 1.0, 4.0, "sage", stripes=["ochre", "cream", "ochre", "cream", "ochre", "cream", "ochre"])


def runner_04(a):
    # Jute-look runner with a black edge.
    _flat_rug(a, 1.0, 4.0, "wicker", border="charcoal", border_w=0.03)


def bath_mat_01(a):
    # Soft white mat with a grey edge.
    a.add(prism(rounded_rect(0.7, 1.1, 0.08, 4), 0.02, at=(0, 0, 0.01), axis="Z"), "sheepskin")
    for sy in (-1, 1):
        a.box("warm_grey", (0.6, 0.05, 0.004), (0, sy * 0.48, 0.022))


def bath_mat_02(a):
    # Teak slatted bath mat.
    for k in range(9):
        a.box("teak", (0.7, 0.09, 0.025), (0, -0.55 + 0.06 + k * 0.1225, 0.0125 + 0.008), bevel=0.004)
    for sx in (-1, 1):
        a.box("teak", (0.05, 1.1, 0.008), (sx * 0.28, 0, 0.004))


def bath_mat_03(a):
    # Blush mat with a pebble pattern.
    a.add(prism(rounded_rect(0.7, 1.1, 0.25, 6), 0.018, at=(0, 0, 0.009), axis="Z"), "velvet_blush")
    r = rng(7)
    for _ in range(14):
        x = (r.random() - 0.5) * 0.5
        y = (r.random() - 0.5) * 0.9
        a.add(prism(rounded_rect(0.06 + r.random() * 0.06, 0.05 + r.random() * 0.05, 0.025, 3), 0.004, at=(x, y, 0.02), axis="Z"), "pink_light")


# --- Ceiling lamps (about 0.5 wide, 0.75 drop) --------------------------------------------


def _canopy(a, mat, top, cord_to):
    a.add(cylinder(0.07, 0.025, (0, 0, top - 0.0125), segments=18), mat)
    a.add(tube([(0, 0, top - 0.02), (0, 0, cord_to)], 0.005, 6), "charcoal")


def ceiling_lamp_01(a):
    # Matte black metal dome.
    top = 0.75
    _canopy(a, "metal_black", top, 0.3)
    a.add(lathe([(0.24, 0.0), (0.22, 0.06), (0.16, 0.16), (0.06, 0.24), (0.03, 0.28), (0.0, 0.3)], segments=28, cap_bottom=False), "metal_black")
    a.add(lathe([(0.23, 0.004), (0.0, 0.004)], segments=28, cap_bottom=False), "lamp_glow")


def ceiling_lamp_02(a):
    # Opal glass globe on a brass rod.
    top = 0.75
    a.add(cylinder(0.06, 0.02, (0, 0, top - 0.01), segments=18), "brass")
    a.add(cylinder(0.008, 0.36, (0, 0, top - 0.2), segments=8), "brass")
    a.add(cylinder(0.035, 0.04, (0, 0, 0.37), segments=14), "brass")
    a.add(sphere(0.18, (0, 0, 0.18), segments=24, rings=14), "lamp_glow")


def ceiling_lamp_03(a):
    # Woven rattan drum pendant.
    top = 0.75
    _canopy(a, "wood_light", top, 0.36)
    shade(a, "rattan", 0.25, 0.25, 0.32, 0.04, style="drum", segments=28)
    a.add(cylinder(0.25, 0.02, (0, 0, 0.36), segments=28), "rattan")


def ceiling_lamp_04(a):
    # Three small brass bell pendants on a round plate.
    top = 0.75
    a.add(cylinder(0.24, 0.02, (0, 0, top - 0.01), segments=24), "brass")
    for k, drop in enumerate((0.25, 0.4, 0.32)):
        ang = k * 2 * math.pi / 3
        x, y = math.cos(ang) * 0.14, math.sin(ang) * 0.14
        z = top - 0.02 - drop
        a.add(tube([(x, y, top - 0.02), (x, y, z + 0.14)], 0.004, 6), "charcoal")
        a.add(lathe([(0.09, 0.0), (0.08, 0.05), (0.04, 0.12), (0.0, 0.14)], at=(x, y, z), segments=18, cap_bottom=False), "brass")
        a.add(sphere(0.035, (x, y, z + 0.02), segments=10, rings=6), "lamp_glow")


def ceiling_lamp_05(a):
    # Pleated linen drum.
    top = 0.75
    _canopy(a, "white_paint", top, 0.4)
    shade(a, "lampshade", 0.24, 0.2, 0.28, 0.12, style="pleated", segments=20)
    a.add(tube([(0, 0, 0.4), (0, 0, 0.3)], 0.006, 6), "brass")


# --- Framed prints ------------------------------------------------------------------------


def _frame(a, w, h, frame_mat, canvas="cream", border=0.04, depth=0.03, mat_board=None):
    a.box(frame_mat, (w, depth, h), (0, 0, h / 2), bevel=0.003)
    inner_w, inner_h = w - 2 * border, h - 2 * border
    if mat_board:
        a.box(mat_board, (inner_w, 0.004, inner_h), (0, -depth / 2 - 0.001, h / 2))
        inner_w -= 0.08
        inner_h -= 0.08
    a.box(canvas, (inner_w, 0.004, inner_h), (0, -depth / 2 - 0.003, h / 2))
    return inner_w, inner_h, -depth / 2 - 0.006


def _flat(a, mat, poly, y, z0):
    """A flat shape on the canvas: poly is [(x, z), ...] counter-clockwise."""
    a.add(prism([(x, z + z0) for x, z in poly], 0.003, at=(0, y, 0)), mat)


def _circle(r, cx, cz, steps=24, start=0.0, end=2 * math.pi):
    pts = [(cx + r * math.cos(start + (end - start) * k / steps), cz + r * math.sin(start + (end - start) * k / steps)) for k in range(steps + 1)]
    return pts


def framed_art_01(a):
    # Three nested arches in terracotta, ochre and blush, oak frame.
    w, h = 0.6, 0.8
    iw, ih, y = _frame(a, w, h, "oak", canvas="cream")
    base = h / 2 - ih / 2 + 0.06
    for k, (mat, r) in enumerate((("terracotta", 0.2), ("ochre", 0.14), ("velvet_blush", 0.08))):
        _flat(a, mat, [(-r, 0.0), (r, 0.0), (r, 0.22)] + [(px, pz) for px, pz in _circle(r, 0, 0.22, 16, 0.0, math.pi)][1:-1] + [(-r, 0.22)], y - 0.001 * k, base)


def framed_art_02(a):
    # Sun over layered hills, black frame, landscape.
    w, h = 1.2, 0.8
    iw, ih, y = _frame(a, w, h, "metal_black", canvas="pink_light", border=0.03)
    z0 = h / 2 - ih / 2
    _flat(a, "mustard", _circle(0.12, 0.15, 0.42, 24)[:-1], y, z0)
    _flat(a, "sage", [(-iw / 2, 0.0), (iw / 2, 0.0), (iw / 2, 0.18), (0.2, 0.3), (-0.1, 0.22), (-iw / 2, 0.32)], y - 0.001, z0)
    _flat(a, "deco_green", [(-iw / 2, 0.0), (iw / 2, 0.0), (iw / 2, 0.08), (0.1, 0.18), (-0.3, 0.1), (-iw / 2, 0.14)], y - 0.002, z0)


def framed_art_03(a):
    # Bold vertical stripes, white frame with a mat.
    w, h = 0.7, 0.9
    iw, ih, y = _frame(a, w, h, "white_paint", canvas="cream", mat_board="linen")
    z0 = h / 2 - ih / 2
    mats = ["navy", "cream", "burnt_orange", "cream", "teal", "cream", "mustard"]
    sw = iw / len(mats)
    for k, mat in enumerate(mats):
        if mat == "cream":
            continue
        x = -iw / 2 + sw * k
        _flat(a, mat, [(x, 0.0), (x + sw, 0.0), (x + sw, ih), (x, ih)], y - 0.001, z0)


def framed_art_04(a):
    # Overlapping circles, gold frame.
    w, h = 0.8, 0.8
    iw, ih, y = _frame(a, w, h, "gold", canvas="chalk_white", border=0.05)
    z0 = h / 2 - ih / 2
    for k, (mat, r, cx, cz) in enumerate((("dusty_blue", 0.2, -0.08, 0.38), ("faded_rose", 0.16, 0.1, 0.24), ("ochre", 0.1, 0.12, 0.48))):
        _flat(a, mat, _circle(r, cx, cz, 28)[:-1], y - 0.001 * k, z0)


def framed_art_05(a):
    # A single big leaf, walnut frame.
    w, h = 0.6, 0.9
    iw, ih, y = _frame(a, w, h, "wood_walnut", canvas="cream")
    z0 = h / 2 - ih / 2
    pts = []
    for k in range(13):
        t = k / 12
        pts.append((0.16 * math.sin(math.pi * t), 0.1 + 0.6 * t))
    for k in range(11, 0, -1):
        t = k / 12
        pts.append((-0.16 * math.sin(math.pi * t), 0.1 + 0.6 * t))
    _flat(a, "leaf", pts, y, z0)
    _flat(a, "leaf_dark", [(-0.006, 0.02), (0.006, 0.02), (0.006, 0.7), (-0.006, 0.7)], y - 0.001, z0)


def framed_art_06(a):
    # Mountain triangles at dusk, black frame, landscape.
    w, h = 1.0, 0.7
    iw, ih, y = _frame(a, w, h, "metal_black", canvas="dusty_blue", border=0.03)
    z0 = h / 2 - ih / 2
    _flat(a, "cream", _circle(0.06, 0.25, 0.48, 20)[:-1], y, z0)
    _flat(a, "navy", [(-iw / 2, 0.0), (0.05, 0.0), (-0.2, 0.42)], y - 0.001, z0)
    _flat(a, "velvet_navy", [(-0.15, 0.0), (iw / 2, 0.0), (iw / 2, 0.1), (0.2, 0.36)], y - 0.002, z0)
    _flat(a, "chalk_white", [(-0.24, 0.35), (-0.16, 0.35), (-0.2, 0.42)], y - 0.003, z0)


def framed_art_07(a):
    # Checker grid in sage and cream, oak frame, square.
    w, h = 0.7, 0.7
    iw, ih, y = _frame(a, w, h, "oak", canvas="cream")
    z0 = h / 2 - ih / 2
    n = 4
    s = iw / n
    for i in range(n):
        for j in range(n):
            if (i + j) % 2:
                x = -iw / 2 + i * s
                _flat(a, "sage" if (i * j) % 3 else "terracotta", [(x, j * s), (x + s, j * s), (x + s, (j + 1) * s), (x, (j + 1) * s)], y - 0.001, z0)


def framed_art_08(a):
    # Soft blobs in blush and plum, white frame, portrait.
    w, h = 0.6, 0.8
    iw, ih, y = _frame(a, w, h, "white_paint", canvas="pink_light", border=0.03)
    z0 = h / 2 - ih / 2
    r = rng(5)
    for k, mat in enumerate(("plum", "velvet_blush", "mustard")):
        cx = (r.random() - 0.5) * 0.25
        cz = 0.15 + k * 0.2
        pts = []
        for s in range(20):
            ang = 2 * math.pi * s / 20
            rad = 0.1 * (1.0 + 0.25 * math.sin(3 * ang + k))
            pts.append((cx + rad * math.cos(ang), cz + rad * 0.8 * math.sin(ang)))
        _flat(a, mat, pts, y - 0.001 * k, z0)


# --- Garden trees (about 3.2 wide, 4.6 tall) ----------------------------------------------


def _trunk(a, mat, h, r0=0.2, r1=0.12):
    a.add(cylinder(r0, h, (0, 0, h / 2), r2=r1, segments=10), mat)


def garden_tree_01(a):
    # Round broadleaf: three canopy blobs.
    _trunk(a, "wood_dark", 2.4)
    for (x, y, z, r, mat) in ((0, 0, 3.1, 1.5, "leaf"), (0.6, 0.3, 2.6, 1.0, "leaf_light"), (-0.55, -0.35, 2.7, 1.05, "leaf_dark")):
        a.add(sphere(r, (x, y, z), scale=(1, 1, 0.85), segments=10, rings=7), mat)


def garden_tree_02(a):
    # Conifer: stacked cones.
    _trunk(a, "wood_dark", 1.0, 0.16, 0.12)
    for k in range(4):
        rad = 1.4 - k * 0.3
        z = 0.7 + k * 0.85
        a.add(cylinder(rad, 1.3, (0, 0, z + 0.65), r2=0.05, segments=12), "leaf_dark" if k % 2 == 0 else "leaf")


def garden_tree_03(a):
    # Birch: white trunk with dark marks and a light, airy crown.
    _trunk(a, "chalk_white", 3.0, 0.14, 0.08)
    r = rng(3)
    for k in range(8):
        z = 0.3 + k * 0.33
        a.box("charcoal", (0.1, 0.02, 0.025), (0.0, -0.13, z), rot=(0, 0, r.random()))
    for (x, y, z, rad) in ((0, 0, 3.6, 1.0), (0.5, 0.2, 3.1, 0.8), (-0.5, -0.1, 3.2, 0.75), (0.1, -0.5, 2.9, 0.7)):
        a.add(sphere(rad, (x, y, z), scale=(1, 1, 1.1), segments=10, rings=7), "leaf_light")


def garden_tree_04(a):
    # Small fruit tree: round crown with oranges.
    _trunk(a, "wood_mid", 1.8, 0.14, 0.1)
    a.add(sphere(1.25, (0, 0, 2.7), scale=(1, 1, 0.9), segments=12, rings=8), "leaf")
    r = rng(4)
    for _ in range(16):
        ang = r.random() * 2 * math.pi
        el = (r.random() - 0.3) * 1.2
        x, y = math.cos(ang) * math.cos(el) * 1.22, math.sin(ang) * math.cos(el) * 1.22
        z = 2.7 + math.sin(el) * 1.1
        a.add(sphere(0.07, (x, y, z), segments=8, rings=5), "flower_orange")


# --- Record cabinet (0.95 x 0.45 x 0.60) and speaker (0.30 x 0.28 x 0.64) ----------------


def _records(a, x0, n, y, z):
    mats = ["book_rust", "ochre", "book_blue", "book_sage", "book_cream"]
    for k in range(n):
        a.box(mats[k % 5], (0.012, 0.31, 0.31), (x0 + k * 0.035, y, z + 0.155))


def record_cabinet_01(a):
    # Walnut mid-century cabinet on brass-tipped legs, open record shelf.
    w, d, h = 0.95, 0.45, 0.6
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.018, 0.14, (sx * (w / 2 - 0.06), sy * (d / 2 - 0.06), 0.07), r2=0.012, segments=8), "wood_walnut")
            a.add(cylinder(0.013, 0.02, (sx * (w / 2 - 0.06), sy * (d / 2 - 0.06), 0.01), segments=8), "brass")
    a.box("wood_walnut", (w, d, 0.025), (0, 0, h - 0.0125), bevel=0.004)
    a.box("wood_walnut", (w, d, 0.02), (0, 0, 0.15))
    for sx in (-1, 1):
        a.box("wood_walnut", (0.02, d, h - 0.16), (sx * (w / 2 - 0.01), 0, 0.14 + (h - 0.16) / 2))
    a.box("wood_walnut", (w, 0.01, h - 0.16), (0, d / 2 - 0.005, 0.14 + (h - 0.16) / 2))
    a.box("wood_walnut", (0.02, d, h - 0.16), (0.12, 0, 0.14 + (h - 0.16) / 2))
    _records(a, -0.4, 9, 0.02, 0.16)
    a.box("wood_walnut", (0.33, 0.02, h - 0.2), (0.3, -d / 2 + 0.01, 0.16 + (h - 0.2) / 2), bevel=0.003)
    a.box("brass", (0.012, 0.016, 0.1), (0.16, -d / 2 - 0.004, 0.4))


def record_cabinet_02(a):
    # Oak cabinet with rattan doors on a plinth.
    w, d, h = 0.95, 0.45, 0.6
    a.box("wood_dark", (w - 0.06, d - 0.06, 0.06), (0, 0, 0.03))
    a.box("oak", (w, d, h - 0.06), (0, 0, 0.06 + (h - 0.06) / 2), bevel=0.006)
    for sx in (-1, 1):
        a.box("oak", (w / 2 - 0.03, 0.02, h - 0.14), (sx * w / 4, -d / 2 - 0.008, 0.06 + (h - 0.06) / 2), bevel=0.004)
        a.box("rattan", (w / 2 - 0.1, 0.006, h - 0.22), (sx * w / 4, -d / 2 - 0.02, 0.06 + (h - 0.06) / 2))
        a.add(sphere(0.014, (sx * 0.04, -d / 2 - 0.03, 0.36), segments=8, rings=5), "brass")


def record_cabinet_03(a):
    # White cabinet with brass edges and an open record cube.
    w, d, h = 0.95, 0.45, 0.6
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("brass", (0.02, 0.02, 0.12), (sx * (w / 2 - 0.03), sy * (d / 2 - 0.03), 0.06))
    a.box("matte_white", (w, d, h - 0.12), (0, 0, 0.12 + (h - 0.12) / 2), bevel=0.005)
    a.box("brass", (w + 0.01, d + 0.01, 0.012), (0, 0, h - 0.006))
    a.box("wood_dark", (0.4, 0.01, h - 0.18), (-0.22, -d / 2 + 0.04, 0.12 + (h - 0.12) / 2))
    _records(a, -0.4, 7, 0.0, 0.14)
    a.box("matte_white", (0.45, 0.02, h - 0.16), (0.23, -d / 2 - 0.008, 0.12 + (h - 0.12) / 2), bevel=0.004)
    a.box("brass", (0.1, 0.014, 0.012), (0.23, -d / 2 - 0.022, h - 0.1))


def _driver(a, x, y, z, r, mat="charcoal"):
    a.add(cylinder(r, 0.012, (x, y, z), segments=18, axis="Y"), mat)
    a.add(cylinder(r * 0.3, 0.016, (x, y - 0.004, z), segments=12, axis="Y"), "metal")


def speaker_01(a):
    # Walnut box with a grey fabric front.
    w, d, h = 0.3, 0.28, 0.64
    a.box("wood_walnut", (w, d, h), (0, 0, h / 2), bevel=0.008)
    a.box("felt_grey", (w - 0.03, 0.008, h - 0.04), (0, -d / 2 - 0.002, h / 2))


def speaker_02(a):
    # Cream retro speaker with visible drivers on short legs.
    w, d, h = 0.3, 0.28, 0.64
    for sx in (-1, 1):
        a.add(cylinder(0.012, 0.1, (sx * 0.1, 0, 0.05), segments=8), "wood_mid")
    a.box("appliance_cream", (w, d, h - 0.1), (0, 0, 0.1 + (h - 0.1) / 2), bevel=0.02)
    _driver(a, 0, -d / 2 - 0.004, 0.3, 0.09)
    _driver(a, 0, -d / 2 - 0.004, 0.52, 0.035)


def speaker_03(a):
    # Black tower with oak sides and three drivers.
    w, d, h = 0.3, 0.28, 0.64
    a.box("charcoal", (w - 0.04, d, h), (0, 0, h / 2), bevel=0.004)
    for sx in (-1, 1):
        a.box("oak", (0.02, d, h), (sx * (w / 2 - 0.01), 0, h / 2), bevel=0.003)
    for z, r in ((0.16, 0.08), (0.36, 0.07), (0.54, 0.03)):
        _driver(a, 0, -d / 2 - 0.004, z, r, "metal_black")


# --- Families -----------------------------------------------------------------------------

FAMILIES = [
    {"family": "kitchen_run", "group": "home_fixed", "category": "furniture", "room": "kitchen", "replaces": "counter_east",
     "priority": 1, "target": (4.8, 0.65, 2.3), "tolerance": 0.12, "tri_budget": 14000, "collision": "box",
     "notes": "Base units, worktop, sink, hob and oven, splashback, hood and wall units in one piece; worktop at 0.90.",
     "variants": [
         {"id": "kitchen_run_01", "name": "Sage shaker kitchen", "build": kitchen_run_01, "desc": "Sage fronts with brass knobs, an oak worktop and cream wall units."},
         {"id": "kitchen_run_02", "name": "White kitchen with open shelves", "build": kitchen_run_02, "desc": "Handleless white fronts, a marble worktop and open oak shelves."},
         {"id": "kitchen_run_03", "name": "Walnut and concrete kitchen", "build": kitchen_run_03, "desc": "Walnut fronts, a concrete worktop, black pulls and a black hood."},
         {"id": "kitchen_run_04", "name": "Navy kitchen with glass units", "build": kitchen_run_04, "desc": "Navy fronts, white marble, brass bars and glass-fronted wall units."},
     ]},
    {"family": "kitchen_island", "group": "home_fixed", "category": "furniture", "room": "kitchen", "replaces": "island",
     "priority": 1, "target": (2.6, 1.2, 0.92), "tolerance": 0.1, "tri_budget": 6000, "collision": "box",
     "anchors": {"top_height": 0.92},
     "variants": [
         {"id": "kitchen_island_01", "name": "Marble waterfall island", "build": kitchen_island_01, "desc": "White marble running down both ends, sage doors."},
         {"id": "kitchen_island_02", "name": "Butcher-block island", "build": kitchen_island_02, "desc": "Oak top on a cream body with open end shelves."},
         {"id": "kitchen_island_03", "name": "Concrete island on legs", "build": kitchen_island_03, "desc": "Concrete slab on a walnut body standing on black legs."},
         {"id": "kitchen_island_04", "name": "Navy two-tone island", "build": kitchen_island_04, "desc": "Navy body with a white top and steel pulls."},
     ]},
    {"family": "shower", "group": "home_fixed", "category": "furniture", "room": "ensuite", "replaces": "shower_base",
     "priority": 1, "target": (1.3, 1.3, None), "tolerance": 0.08, "tri_budget": 4000, "collision": "none",
     "notes": "Fittings on the back wall (+Z back in Godot); glass panel on the front, entry open on the right.",
     "variants": [
         {"id": "shower_01", "name": "White shower with rain head", "build": shower_01, "desc": "White tray, chrome rain head, clear glass."},
         {"id": "shower_02", "name": "Travertine shower in brass", "build": shower_02, "desc": "Stone tray, brass fittings and a teak duckboard."},
         {"id": "shower_03", "name": "Black grid-glass shower", "build": shower_03, "desc": "Black-framed glass, grey tray and a hand shower."},
     ]},
    {"family": "wc_basin", "group": "home_fixed", "category": "furniture", "room": "wc", "replaces": "sink_wc",
     "priority": 1, "target": (0.55, 0.42, None), "tolerance": 0.12, "tri_budget": 3000, "collision": "box",
     "variants": [
         {"id": "wc_basin_01", "name": "Pedestal basin", "build": wc_basin_01, "desc": "Classic white pedestal basin with a chrome tap."},
         {"id": "wc_basin_02", "name": "Bowl on an oak shelf", "build": wc_basin_02, "desc": "Glazed bowl on a floating oak shelf with a towel."},
         {"id": "wc_basin_03", "name": "Marble basin stand", "build": wc_basin_03, "desc": "Marble top on black legs with a basket below."},
     ]},
    {"family": "low_shelf", "group": "home_fixed", "category": "furniture", "room": "boy, girl", "replaces": "shelf_boy",
     "priority": 2, "target": (1.4, 0.35, 1.0), "tolerance": 0.1, "tri_budget": 5000, "collision": "box",
     "variants": [
         {"id": "low_shelf_01", "name": "White cube shelf", "build": low_shelf_01, "desc": "Six cubes with books, baskets and a toy car."},
         {"id": "low_shelf_02", "name": "Oak shelf with tubs", "build": low_shelf_02, "desc": "Three oak boards, coloured tubs, books and a plant."},
         {"id": "low_shelf_03", "name": "House-shaped bookcase", "build": low_shelf_03, "desc": "Navy bookcase with a pitched roof and two shelves."},
     ]},
    {"family": "toy_ball", "group": "home_fixed", "category": "decor", "room": "boy", "replaces": "ball_boy",
     "priority": 3, "target": (0.22, 0.22, 0.22), "tolerance": 0.15, "tri_budget": 2500, "collision": "none",
     "variants": [
         {"id": "toy_ball_01", "name": "Football", "build": toy_ball_01, "desc": "Black and white football."},
         {"id": "toy_ball_02", "name": "Basketball", "build": toy_ball_02, "desc": "Orange basketball with dark seams."},
         {"id": "toy_ball_03", "name": "Beach ball", "build": toy_ball_03, "desc": "White ball with red, yellow and teal stripes."},
         {"id": "toy_ball_04", "name": "Volleyball", "build": toy_ball_04, "desc": "Cream ball with blue and yellow bands."},
     ]},
    {"family": "runner", "group": "home_fixed", "category": "decor", "room": "hall, upper hall", "replaces": "rug_hall_entry, rug_hall_e, rug_uphall",
     "priority": 2, "target": (1.0, 4.0, None), "tolerance": 0.1, "tri_budget": 3000, "collision": "none",
     "notes": "Stretched over the place like the other rugs.",
     "variants": [
         {"id": "runner_01", "name": "Cream runner with terracotta border", "build": runner_01, "desc": "Wool runner with a terracotta border."},
         {"id": "runner_02", "name": "Navy diamond runner", "build": runner_02, "desc": "Navy with cream diamonds and tassels."},
         {"id": "runner_03", "name": "Sage striped runner", "build": runner_03, "desc": "Sage with ochre bands."},
         {"id": "runner_04", "name": "Jute runner", "build": runner_04, "desc": "Woven look with a black edge."},
     ]},
    {"family": "bath_mat", "group": "home_fixed", "category": "decor", "room": "ensuite", "replaces": "rug_bath",
     "priority": 3, "target": (0.7, 1.1, None), "tolerance": 0.1, "tri_budget": 1500, "collision": "none",
     "variants": [
         {"id": "bath_mat_01", "name": "Soft white bath mat", "build": bath_mat_01, "desc": "Thick white mat with grey bands."},
         {"id": "bath_mat_02", "name": "Teak bath mat", "build": bath_mat_02, "desc": "Slatted teak mat."},
         {"id": "bath_mat_03", "name": "Blush pebble mat", "build": bath_mat_03, "desc": "Rounded blush mat with pebble shapes."},
     ]},
    {"family": "ceiling_lamp", "group": "home_fixed", "category": "decor", "room": "every room", "replaces": "LampShade_*",
     "priority": 1, "target": (None, None, None), "tolerance": 0.1, "tri_budget": 3000, "collision": "none",
     "notes": "Hangs from the ceiling: the top of the model is the ceiling plate.",
     "variants": [
         {"id": "ceiling_lamp_01", "name": "Black dome pendant", "build": ceiling_lamp_01, "desc": "Matte black metal dome."},
         {"id": "ceiling_lamp_02", "name": "Opal globe pendant", "build": ceiling_lamp_02, "desc": "Glowing glass globe on a brass rod."},
         {"id": "ceiling_lamp_03", "name": "Rattan drum pendant", "build": ceiling_lamp_03, "desc": "Woven rattan drum."},
         {"id": "ceiling_lamp_04", "name": "Three brass bells", "build": ceiling_lamp_04, "desc": "Three small brass pendants on a round plate."},
         {"id": "ceiling_lamp_05", "name": "Pleated linen drum", "build": ceiling_lamp_05, "desc": "Pleated linen shade on a short cord."},
     ]},
    {"family": "framed_art", "group": "home_fixed", "category": "decor", "room": "every room", "replaces": "A01-A20 artworks",
     "priority": 1, "target": (None, None, None), "tolerance": 0.1, "tri_budget": 2500, "collision": "none",
     "notes": "Wall mounted: the back goes flat against the wall.",
     "variants": [
         {"id": "framed_art_01", "name": "Three arches print", "build": framed_art_01, "desc": "Nested arches in terracotta, ochre and blush, oak frame."},
         {"id": "framed_art_02", "name": "Sun over hills print", "build": framed_art_02, "desc": "Layered green hills under a yellow sun, black frame."},
         {"id": "framed_art_03", "name": "Bold stripes print", "build": framed_art_03, "desc": "Navy, orange, teal and mustard stripes in a white frame."},
         {"id": "framed_art_04", "name": "Circles print", "build": framed_art_04, "desc": "Overlapping circles in a gold frame."},
         {"id": "framed_art_05", "name": "Big leaf print", "build": framed_art_05, "desc": "One green leaf in a walnut frame."},
         {"id": "framed_art_06", "name": "Mountains at dusk print", "build": framed_art_06, "desc": "Navy peaks under a pale moon, black frame."},
         {"id": "framed_art_07", "name": "Checker print", "build": framed_art_07, "desc": "Sage and terracotta checks in an oak frame."},
         {"id": "framed_art_08", "name": "Soft shapes print", "build": framed_art_08, "desc": "Plum, blush and mustard shapes in a white frame."},
     ]},
    {"family": "garden_tree", "group": "home_fixed", "category": "plants", "room": "garden", "replaces": "Tree_*",
     "priority": 2, "target": (None, None, None), "tolerance": 0.2, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "garden_tree_01", "name": "Round broadleaf tree", "build": garden_tree_01, "desc": "Three soft canopy blobs on a dark trunk."},
         {"id": "garden_tree_02", "name": "Conifer", "build": garden_tree_02, "desc": "Stacked green cones."},
         {"id": "garden_tree_03", "name": "Birch", "build": garden_tree_03, "desc": "White trunk with dark marks and a light crown."},
         {"id": "garden_tree_04", "name": "Orange tree", "build": garden_tree_04, "desc": "Round crown with oranges."},
     ]},
    {"family": "record_cabinet", "group": "home_fixed", "category": "furniture", "room": "garden", "replaces": "RecordCabinet",
     "priority": 2, "target": (0.95, 0.45, 0.6), "tolerance": 0.12, "tri_budget": 3000, "collision": "box",
     "notes": "Top at 0.60 so the record player stays on it.",
     "anchors": {"top_height": 0.6},
     "variants": [
         {"id": "record_cabinet_01", "name": "Walnut record cabinet", "build": record_cabinet_01, "desc": "Mid-century walnut on brass-tipped legs, open record shelf."},
         {"id": "record_cabinet_02", "name": "Oak and rattan cabinet", "build": record_cabinet_02, "desc": "Oak cabinet with rattan doors on a plinth."},
         {"id": "record_cabinet_03", "name": "White and brass cabinet", "build": record_cabinet_03, "desc": "White cabinet, brass edges and an open record cube."},
     ]},
    {"family": "speaker", "group": "home_fixed", "category": "appliances", "room": "garden", "replaces": "Speaker",
     "priority": 3, "target": (0.3, 0.28, 0.64), "tolerance": 0.1, "tri_budget": 1500, "collision": "box",
     "variants": [
         {"id": "speaker_01", "name": "Walnut speaker", "build": speaker_01, "desc": "Walnut box with a grey fabric front."},
         {"id": "speaker_02", "name": "Cream retro speaker", "build": speaker_02, "desc": "Cream speaker with two drivers on short legs."},
         {"id": "speaker_03", "name": "Black and oak tower", "build": speaker_03, "desc": "Black tower with oak sides and three drivers."},
     ]},
]
