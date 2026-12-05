"""Style library 8: classic and traditional. Mahogany, mouldings, turned wood,
deep buttoned upholstery, damask and burgundy, brass and gilt."""

import math

from olh_kit import cushion, cylinder, lathe, prism, sphere, torus, tube
from parts import upholstered_seat, leg_set, turned_leg, table_top, apron, bed_linen, shade
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "classic", "classic"


def _panel(a, x, y, z, w, h, mat="mahogany"):
    """Raised and moulded panel on a front facing -Y (y is the front surface)."""
    a.box(mat, (w, 0.012, h), (x, y - 0.006, z), bevel=0.003)
    for sz in (-1, 1):
        a.box(mat, (w - 0.03, 0.01, 0.012), (x, y - 0.016, z + sz * (h / 2 - 0.021)), bevel=0.003)
    for sx in (-1, 1):
        a.box(mat, (0.012, 0.01, h - 0.03), (x + sx * (w / 2 - 0.021), y - 0.016, z), bevel=0.003)
    a.box(mat, (w - 0.09, 0.014, h - 0.09), (x, y - 0.012, z), bevel=0.012, segments=1)


def _crown(a, w, d, z, mat="mahogany"):
    """Stepped cornice on top of a case whose top is at z."""
    a.box(mat, (w + 0.03, d + 0.015, 0.025), (0, -0.0075, z + 0.0125), bevel=0.004)
    a.box(mat, (w + 0.07, d + 0.035, 0.035), (0, -0.0175, z + 0.0425), bevel=0.008)
    a.box(mat, (w + 0.09, d + 0.045, 0.02), (0, -0.0225, z + 0.07), bevel=0.004)


def _bun_feet(a, w, d, h=0.08, mat="mahogany", inset=0.06):
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.045, h * 0.4), (0.035, h * 0.85), (0.03, h)], at=(sx * (w / 2 - inset), sy * (d / 2 - inset), 0), segments=12), mat)


def _bail(a, x, y, z, mat="brass"):
    """Brass bail pull: backplate and a hanging loop, on a front facing -Y."""
    a.add(cylinder(0.03, 0.004, (x, y - 0.002, z), segments=12, axis="Y", rot=(0, 0, 0)), mat)
    a.add(tube([(x - 0.035, y - 0.01, z + 0.01), (x - 0.03, y - 0.02, z - 0.02), (x + 0.03, y - 0.02, z - 0.02), (x + 0.035, y - 0.01, z + 0.01)], 0.004, 4), mat)


def _buttons(a, x0, x1, z0, z1, y, nx, nz, mat):
    for i in range(nx):
        for j in range(nz):
            x = x0 + (x1 - x0) * (i + (0.5 if j % 2 else 0.0)) / max(1, nx - 1)
            if x > x1 + 1e-6:
                continue
            a.add(sphere(0.012, (x, y, z0 + (z1 - z0) * j / max(1, nz - 1)), segments=6, rings=4), mat)


def _drawer_case(a, w, d, h, rows, foot_h=0.1, mat="mahogany", top="mahogany", knob="brass"):
    """Chest on bun feet with graduated drawers, each with two bail pulls."""
    _bun_feet(a, w, d, foot_h, mat)
    body_h = h - foot_h - 0.03
    a.box(mat, (w, d, body_h), (0, 0, foot_h + body_h / 2), bevel=0.006)
    a.box(top, (w + 0.04, d + 0.03, 0.03), (0, -0.01, h - 0.015), bevel=0.008)
    a.box(mat, (w + 0.02, d + 0.02, 0.03), (0, -0.005, foot_h + 0.015), bevel=0.006)
    total = sum(rows)
    z = h - 0.03 - 0.012
    for r in rows:
        dh = (body_h - 0.05) * r / total
        zc = z - dh / 2
        a.box(mat, (w - 0.05, 0.016, dh - 0.012), (0, -d / 2 - 0.008, zc), bevel=0.004)
        for sx in (-1, 1):
            _bail(a, sx * w * 0.25, -d / 2 - 0.016, zc + 0.01, knob)
        z -= dh


def sofa(a):
    # Burgundy Chesterfield: rolled arms and deep-buttoned back on turned bun feet.
    w, d, h = 2.2, 0.95, 0.78
    upholstered_seat(a, w, d, h, seat_h=0.46, arm="roll", arm_w=0.2, arm_h=0.78, back="tight", seats=3,
                     fabric="burgundy", legs="bun", leg_mat="mahogany", leg_h=0.09, back_d=0.22)
    _buttons(a, -0.8, 0.8, 0.58, 0.74, 0.475 - 0.22 - 0.006, 9, 2, "burgundy")
    for sx in (-1, 1):
        for k in range(5):
            a.add(sphere(0.012, (sx * (w / 2 - 0.1 + 0.11 * 0.05 * sx), -d / 2 + 0.1 + k * 0.18, 0.69), segments=6, rings=4), "burgundy")
    for sx in (-1, 1):
        a.add(cushion((0.42, 0.13, 0.42), (sx * 0.6, 0.15, 0.68), round_=0.06, crown=0.35, rot=(-0.3, 0, sx * 0.15)), "damask")
        a.add(torus(0.18, 0.012, at=(sx * 0.6, 0.08, 0.66), segments=16, minor_segments=4, rot=(math.pi / 2 - 0.3, 0, sx * 0.15)), "gold")


def armchair(a):
    # Damask wingback chair with rolled arms on turned mahogany legs.
    upholstered_seat(a, 0.86, 0.9, 1.15, seat_h=0.45, arm="roll", arm_w=0.14, arm_h=0.66, back="tight", seats=1,
                     fabric="damask", legs="turned", leg_mat="mahogany", leg_h=0.16, back_d=0.2, wings=True)
    a.add(cushion((0.42, 0.13, 0.4), (0, 0.1, 0.66), round_=0.06, crown=0.35, rot=(-0.3, 0, 0)), "burgundy")


def coffee_table(a):
    # Mahogany coffee table with a moulded top, turned legs, a shelf and a silver tea tray.
    w, d, h = 1.2, 0.65, 0.46
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(h - 0.04, 0.03, (sx * (w / 2 - 0.07), sy * (d / 2 - 0.07), 0)), "mahogany")
    apron(a, "mahogany", w, d, h - 0.05, inset=0.07, hgt=0.07)
    a.box("mahogany", (w - 0.1, d - 0.1, 0.02), (0, 0, 0.12))
    table_top(a, "mahogany", w, d, h, t=0.04, shape="soft", bevel=0.01)
    a.box("mahogany", (w - 0.02, d - 0.02, 0.012), (0, 0, h - 0.045))
    a.add(prism([(-0.25, -0.16), (0.25, -0.16), (0.25, 0.16), (-0.25, 0.16)], 0.015, at=(0.1, 0, h + 0.0075), axis="Z"), "chrome")
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.07, 0.06), (0.06, 0.11), (0.03, 0.13), (0.0, 0.14)], at=(0.05, 0.0, h + 0.015), segments=16), "chrome")
    for k in range(2):
        a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.04, 0.05), (0.0, 0.05)], at=(0.23, -0.07 + k * 0.14, h + 0.015), segments=12, cap_top=False), "ceramic_white")
    books(a, -0.42, 0.0, h, 3, ("burgundy", "deco_green", "damask"), h=0.24, t=0.035, lean=0.0)


def side_table(a):
    # Tripod tilt-top wine table: round top on a turned column with three curved feet.
    a.add(cylinder(0.27, 0.025, (0, 0, 0.6), segments=32, bevel=0.006), "mahogany")
    a.add(torus(0.27, 0.01, at=(0, 0, 0.61), segments=32, minor_segments=4), "mahogany")
    a.add(lathe([(0.03, 0.12), (0.05, 0.16), (0.035, 0.22), (0.045, 0.32), (0.025, 0.48), (0.04, 0.55), (0.03, 0.59)], segments=14), "mahogany")
    for k in range(3):
        ang = 2 * math.pi * k / 3 + math.pi / 2
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.02, s * 0.02, 0.17), (c * 0.14, s * 0.14, 0.1), (c * 0.24, s * 0.24, 0.02), (c * 0.27, s * 0.27, 0.0)], 0.02, 6), "mahogany")
    a.add(lathe([(0.04, 0.0), (0.07, 0.06), (0.05, 0.14), (0.03, 0.18), (0.04, 0.2)], at=(0.05, 0.05, 0.625), segments=14), "ceramic_blue")


def tv_unit(a):
    # Mahogany low cabinet with raised-panel doors, drawers and bail pulls.
    w, d, h = 1.6, 0.48, 0.72
    _bun_feet(a, w, d, 0.08)
    a.box("mahogany", (w, d, h - 0.08 - 0.03), (0, 0, 0.08 + (h - 0.11) / 2), bevel=0.006)
    a.box("mahogany", (w + 0.04, d + 0.03, 0.03), (0, -0.01, h - 0.015), bevel=0.008)
    for k in range(4):
        x = -w / 2 + w / 8 + k * w / 4
        a.box("mahogany", (w / 4 - 0.02, 0.016, 0.12), (x, -d / 2 - 0.008, h - 0.11), bevel=0.004)
        _bail(a, x, -d / 2 - 0.016, h - 0.1)
        _panel(a, x, -d / 2, 0.08 + 0.23, w / 4 - 0.03, 0.38)
        a.add(sphere(0.014, (x + (0.12 if k % 2 == 0 else -0.12), -d / 2 - 0.03, 0.34), segments=8, rings=5), "brass")
    a.add(lathe([(0.06, 0.0), (0.09, 0.05), (0.05, 0.15), (0.08, 0.26), (0.06, 0.3)], at=(0.55, 0.0, h), segments=16), "ceramic_blue")
    for k in range(2):
        a.add(lathe([(0.05, 0.0), (0.02, 0.02), (0.015, 0.2), (0.025, 0.22)], at=(-0.55 + k * 0.12, 0.0, h), segments=10), "brass")
        a.add(cylinder(0.01, 0.12, (-0.55 + k * 0.12, 0.0, h + 0.28), segments=8), "cream")


def bookshelf(a):
    # Tall mahogany library bookcase: cornice, open shelves of books above, panelled cupboard below.
    w, d, h = 1.1, 0.4, 2.0
    a.box("mahogany", (w + 0.03, d + 0.02, 0.1), (0, -0.01, 0.05), bevel=0.006)
    a.box("mahogany", (w, d, 0.7), (0, 0, 0.45), bevel=0.004)
    for sx in (-1, 1):
        _panel(a, sx * w / 4, -d / 2, 0.45, w / 2 - 0.05, 0.6)
        a.add(sphere(0.014, (sx * 0.06, -d / 2 - 0.03, 0.5), segments=8, rings=5), "brass")
    a.box("mahogany", (w + 0.02, d + 0.02, 0.04), (0, -0.005, 0.82), bevel=0.006)
    top = h - 0.1
    for sx in (-1, 1):
        a.box("mahogany", (0.035, d, top - 0.84), (sx * (w / 2 - 0.0175), 0, 0.84 + (top - 0.84) / 2), bevel=0.004)
    a.box("mahogany", (w, 0.02, top - 0.84), (0, d / 2 - 0.01, 0.84 + (top - 0.84) / 2))
    a.box("mahogany", (w, d, 0.03), (0, 0, top - 0.015))
    _crown(a, w, d, top)
    a.box("mahogany", (w + 0.09, d + 0.045, 0.03), (0, -0.0225, h - 0.015), bevel=0.004)
    for i, z in enumerate((0.84, 1.2, 1.56)):
        if i:
            a.box("mahogany", (w - 0.07, d - 0.03, 0.02), (0, -0.005, z))
        books(a, -0.46 + 0.03 * i, 0.0, z + 0.01, 22 - 4 * i, ("burgundy", "deco_green", "damask", "velvet_navy", "leather_dark"), h=0.28)
    a.add(lathe([(0.04, 0.0), (0.07, 0.06), (0.04, 0.16), (0.05, 0.18)], at=(0.38, 0.0, 1.57), segments=14), "ceramic_white")


def floor_lamp(a):
    # Brass candlestick floor lamp with a pleated cream shade.
    a.add(lathe([(0.0, 0.0), (0.17, 0.0), (0.17, 0.02), (0.12, 0.05), (0.05, 0.07), (0.03, 0.12)], segments=24), "brass")
    a.add(lathe([(0.016, 0.0), (0.016, 0.5), (0.03, 0.54), (0.016, 0.58), (0.016, 1.12), (0.035, 1.16), (0.02, 1.2)], at=(0, 0, 0.12), segments=12), "brass")
    shade(a, "lampshade", 0.24, 0.15, 0.3, 1.26, style="pleated")


def table_lamp(a):
    # Blue and white ginger-jar lamp with a pleated shade.
    a.add(cylinder(0.08, 0.025, (0, 0, 0.0125), segments=20), "wood_walnut")
    a.add(lathe([(0.06, 0.0), (0.11, 0.06), (0.12, 0.16), (0.08, 0.27), (0.05, 0.29), (0.05, 0.31)], at=(0, 0, 0.025), segments=24), "ceramic_white")
    for z, r in ((0.11, 0.122), (0.2, 0.115)):
        a.add(torus(r, 0.006, at=(0, 0, z), segments=24, minor_segments=3), "velvet_navy")
    for k in range(6):
        ang = 2 * math.pi * k / 6
        a.add(sphere(0.025, (math.cos(ang) * 0.12, math.sin(ang) * 0.12, 0.155), scale=(0.3, 1, 1), segments=6, rings=4, rot=(0, 0, ang)), "velvet_navy")
    a.add(cylinder(0.008, 0.1, (0, 0, 0.385), segments=8), "brass")
    shade(a, "lampshade", 0.17, 0.11, 0.2, 0.42, style="pleated")


def rug_(a):
    # Persian rug: burgundy field, navy border and a damask centre medallion.
    rug(a, 2.8, 2.0, "burgundy", border="velvet_navy")
    for sy in (-1, 1):
        a.box("velvet_navy", (2.8 - 0.1, 0.16, 0.003), (0, sy * (1.0 - 0.13), 0.0135))
    for sx in (-1, 1):
        a.box("velvet_navy", (0.16, 2.0 - 0.1, 0.003), (sx * (1.4 - 0.13), 0, 0.0135))
    for sy in (-1, 1):
        for k in range(14):
            a.add(prism([(-0.04, 0), (0, 0.04), (0.04, 0), (0, -0.04)], 0.002, at=(-1.2 + k * 0.185, sy * 0.87, 0.0155), axis="Z"), "damask")
    for s, mat in ((0.5, "damask"), (0.38, "velvet_navy"), (0.26, "burgundy"), (0.14, "gold")):
        pts = [(math.cos(2 * math.pi * k / 16) * s * (1.0 if k % 2 == 0 else 0.82) * 1.3, math.sin(2 * math.pi * k / 16) * s * (1.0 if k % 2 == 0 else 0.82)) for k in range(16)]
        a.add(prism(pts, 0.003, at=(0, 0, 0.0135 + (0.5 - s) * 0.004), axis="Z"), mat if mat != "gold" else "deco_green")
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.14, 0.003, (sx * 1.0, sy * 0.6, 0.0145), segments=16), "damask")


def wall_art(a):
    # Oil landscape in a deep carved gilt frame.
    w, h = 1.0, 0.8
    a.box("gold", (w, 0.06, h), (0, 0, h / 2), bevel=0.012, segments=2)
    a.box("gold", (w - 0.1, 0.02, h - 0.1), (0, -0.035, h / 2), bevel=0.006)
    y = -0.047
    a.box("dusty_blue", (w - 0.16, 0.004, 0.36), (0, y, h / 2 + 0.12))
    a.add(prism([(-0.42, 0.0), (0.42, 0.0), (0.42, 0.14), (0.15, 0.24), (-0.1, 0.16), (-0.3, 0.26), (-0.42, 0.18)], 0.004, at=(0, y - 0.001, 0.08), axis="Y"), "deco_green")
    a.add(prism([(-0.42, 0.0), (0.42, 0.0), (0.42, 0.06), (0.0, 0.1), (-0.42, 0.07)], 0.004, at=(0, y - 0.002, 0.08), axis="Y"), "avocado")
    a.add(cylinder(0.04, 0.004, (0.22, y - 0.002, 0.6), segments=16, axis="Y"), "cream")
    for k, x in enumerate((-0.25, -0.18)):
        a.add(sphere(0.06 + 0.01 * k, (x, y - 0.004, 0.42 + 0.02 * k), scale=(0.8, 0.2, 1.2), segments=8, rings=6), "leaf_dark")
        a.box("wood_dark", (0.01, 0.004, 0.08), (x, y - 0.003, 0.34))


def plant(a):
    # Kentia palm in a blue and white jardinière on a turned mahogany stand.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(turned_leg(0.4, 0.022, (math.cos(ang) * 0.14, math.sin(ang) * 0.14, 0)), "mahogany")
    a.add(cylinder(0.2, 0.03, (0, 0, 0.415), segments=24, bevel=0.006), "mahogany")
    start = len(a.parts)
    plant_in(a, "palm", "ceramic_white", seed=41, scale=0.95, pot_shape="belly", pot_r=0.17, pot_h=0.3)
    import bmesh
    from mathutils import Vector
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0, 0, 0.43)), verts=bm.verts)
    a.add(torus(0.185, 0.008, at=(0, 0, 0.53), segments=24, minor_segments=3), "velvet_navy")
    a.add(torus(0.17, 0.008, at=(0, 0, 0.66), segments=24, minor_segments=3), "velvet_navy")


def dining_table(a):
    # Mahogany dining table on heavy turned legs with a moulded apron and a candelabra.
    w, d, h = 2.0, 1.0, 0.76
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(h - 0.04, 0.045, (sx * (w / 2 - 0.1), sy * (d / 2 - 0.1), 0)), "mahogany")
    apron(a, "mahogany", w, d, h - 0.05, inset=0.1, hgt=0.1)
    table_top(a, "mahogany", w, d, h, t=0.045, shape="soft", bevel=0.012)
    a.add(lathe([(0.07, 0.0), (0.03, 0.03), (0.015, 0.2), (0.03, 0.24), (0.015, 0.26)], at=(0, 0, h), segments=14), "brass")
    for k in range(5):
        x = -0.2 + k * 0.1
        z = h + 0.28 - 0.04 * abs(k - 2)
        a.add(tube([(0, 0, h + 0.24), (x * 0.6, 0, h + 0.25), (x, 0, z - 0.03)], 0.006, 4), "brass")
        a.add(cylinder(0.018, 0.02, (x, 0, z - 0.02), segments=10), "brass")
        a.add(cylinder(0.01, 0.14, (x, 0, z + 0.06), segments=8), "cream")


def dining_chair(a):
    # Queen Anne style chair: turned legs, vase splat back and a damask drop-in seat.
    leg_set(a, "mahogany", 0.48, 0.48, 0.44, style="turned", inset=0.04, thick=0.05)
    a.box("mahogany", (0.48, 0.48, 0.05), (0, 0, 0.445), bevel=0.006)
    a.add(cushion((0.42, 0.42, 0.06), (0, -0.01, 0.49), round_=0.02, crown=0.3), "damask")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.2, 0.22, 0.47), (sx * 0.2, 0.24, 0.8), (sx * 0.17, 0.25, 0.98)], 0.018, 8), "mahogany")
    a.add(tube([(-0.17, 0.25, 0.98), (0.0, 0.26, 1.0), (0.17, 0.25, 0.98)], 0.022, 8), "mahogany")
    vase = [(-0.04, 0.0), (0.04, 0.0), (0.09, 0.15), (0.05, 0.3), (0.07, 0.42), (-0.07, 0.42), (-0.05, 0.3), (-0.09, 0.15)]
    a.add(prism(vase, 0.02, at=(0, 0.24, 0.52), axis="Y", rot=(-0.06, 0, 0)), "mahogany")


def sideboard(a):
    # Mahogany sideboard: three drawers over panelled doors, bail pulls, a brass candelabra and a bowl.
    w, d, h = 1.7, 0.5, 0.92
    leg_set(a, "mahogany", w, d, 0.16, style="turned", inset=0.06, thick=0.06)
    a.box("mahogany", (w, d, h - 0.19), (0, 0, 0.16 + (h - 0.19) / 2), bevel=0.006)
    a.box("mahogany", (w + 0.04, d + 0.03, 0.03), (0, -0.01, h - 0.015), bevel=0.008)
    for k in range(3):
        x = -w / 3 + k * w / 3
        a.box("mahogany", (w / 3 - 0.02, 0.016, 0.13), (x, -d / 2 - 0.008, h - 0.115), bevel=0.004)
        _bail(a, x, -d / 2 - 0.016, h - 0.105)
        _panel(a, x, -d / 2, 0.16 + 0.27, w / 3 - 0.04, 0.46)
        a.add(sphere(0.014, (x + 0.2, -d / 2 - 0.03, 0.45), segments=8, rings=5), "brass")
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.07, 0.03), (0.16, 0.1), (0.17, 0.12), (0.15, 0.12), (0.06, 0.05), (0.0, 0.05)], at=(0.4, 0.0, h), segments=24), "chrome")
    for k in range(3):
        a.add(sphere(0.045, (0.37 + k * 0.04, 0.02 * (k - 1), h + 0.12), segments=10, rings=6), ("flower_orange", "leaf_light", "burgundy")[k])
    a.add(lathe([(0.07, 0.0), (0.03, 0.03), (0.015, 0.25), (0.03, 0.28)], at=(-0.45, 0.0, h), segments=14), "brass")
    for sx in (-1, 0, 1):
        a.add(tube([(-0.45, 0, h + 0.26), (-0.45 + sx * 0.12, 0, h + 0.3)], 0.006, 4), "brass")
        a.add(cylinder(0.01, 0.14, (-0.45 + sx * 0.12, 0, h + 0.38), segments=8), "cream")


def pendant_lamp(a):
    # Gilt candle chandelier with crystal drops.
    ceiling_cord(a, 1.0, 0.62, canopy="gold", cord="gold")
    a.add(lathe([(0.01, 0.0), (0.04, 0.04), (0.08, 0.12), (0.05, 0.2), (0.025, 0.28), (0.02, 0.35), (0.03, 0.38)], at=(0, 0, 0.26), segments=16), "gold")
    a.add(sphere(0.035, (0, 0, 0.24), segments=10, rings=6), "glass")
    n = 8
    for k in range(n):
        ang = 2 * math.pi * k / n
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.05, s * 0.05, 0.36), (c * 0.2, s * 0.2, 0.3), (c * 0.34, s * 0.34, 0.36), (c * 0.36, s * 0.36, 0.42)], 0.008, 5), "gold")
        a.add(cylinder(0.025, 0.012, (c * 0.36, s * 0.36, 0.43), segments=10), "gold")
        a.add(cylinder(0.01, 0.08, (c * 0.36, s * 0.36, 0.475), segments=6), "cream")
        a.add(sphere(0.012, (c * 0.36, s * 0.36, 0.53), scale=(1, 1, 1.6), segments=6, rings=4), "lamp_glow")
        a.add(sphere(0.014, (c * 0.27, s * 0.27, 0.27), scale=(1, 1, 1.8), segments=5, rings=4), "glass")
    a.add(torus(0.22, 0.004, at=(0, 0, 0.3), segments=32, minor_segments=3), "glass")


def bed_double(a):
    # Mahogany four-poster with turned posts, canopy rails, a panelled headboard and damask bedding.
    w, l, ph = 1.7, 2.15, 2.1
    a.box("mahogany", (w, l, 0.3), (0, 0, 0.3), bevel=0.012)
    bed_linen(a, w - 0.1, l - 0.1, 0.62, duvet="damask", sheet="cream", pillows=("cream", "cream"), throw="burgundy",
              extra_pillows=("burgundy", "deco_green", "burgundy"))
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(ph, 0.05, (sx * (w / 2 + 0.02), sy * (l / 2 + 0.02), 0)), "mahogany")
            a.add(sphere(0.04, (sx * (w / 2 + 0.02), sy * (l / 2 + 0.02), ph + 0.03), scale=(1, 1, 1.3), segments=10, rings=6), "mahogany")
    for sy in (-1, 1):
        a.box("mahogany", (w + 0.04, 0.05, 0.08), (0, sy * (l / 2 + 0.02), ph - 0.04), bevel=0.006)
    for sx in (-1, 1):
        a.box("mahogany", (0.05, l + 0.04, 0.08), (sx * (w / 2 + 0.02), 0, ph - 0.04), bevel=0.006)
    a.box("mahogany", (w, 0.05, 0.85), (0, l / 2 + 0.02, 0.55 + 0.425), bevel=0.01)
    for sx in (-1, 0, 1):
        _panel(a, sx * (w / 3), l / 2 - 0.005, 1.0, w / 3 - 0.05, 0.6)
    a.box("mahogany", (w, 0.05, 0.42), (0, -l / 2 - 0.02, 0.45 + 0.21), bevel=0.01)


def nightstand(a):
    # Mahogany bedside: drawer over a panelled door on turned legs, with a ginger-jar lamp.
    w, d, h = 0.5, 0.42, 0.66
    leg_set(a, "mahogany", w, d, 0.14, style="turned", inset=0.04, thick=0.05)
    a.box("mahogany", (w, d, h - 0.17), (0, 0, 0.14 + (h - 0.17) / 2), bevel=0.006)
    a.box("mahogany", (w + 0.03, d + 0.02, 0.03), (0, -0.005, h - 0.015), bevel=0.008)
    a.box("mahogany", (w - 0.04, 0.016, 0.11), (0, -d / 2 - 0.008, h - 0.1), bevel=0.004)
    _bail(a, 0, -d / 2 - 0.016, h - 0.095)
    _panel(a, 0, -d / 2, 0.14 + 0.16, w - 0.06, 0.28)
    a.add(sphere(0.014, (0.17, -d / 2 - 0.03, 0.32), segments=8, rings=5), "brass")
    a.add(lathe([(0.04, 0.0), (0.07, 0.05), (0.07, 0.11), (0.04, 0.16), (0.03, 0.17)], at=(0.08, 0.04, h), segments=16), "ceramic_white")
    a.add(cylinder(0.006, 0.06, (0.08, 0.04, h + 0.2), segments=6), "brass")
    shade(a, "lampshade", 0.11, 0.07, 0.13, h + 0.21, style="pleated", segments=16)


def wardrobe(a):
    # Mahogany armoire: cornice, two tall raised-panel doors, drawers below, bun feet.
    w, d, h = 1.25, 0.6, 2.05
    _bun_feet(a, w, d, 0.09)
    a.box("mahogany", (w + 0.03, d + 0.02, 0.06), (0, -0.01, 0.12), bevel=0.006)
    a.box("mahogany", (w, d, h - 0.25), (0, 0, 0.15 + (h - 0.25) / 2), bevel=0.004)
    _crown(a, w, d, h - 0.1)
    for sx in (-1, 1):
        a.box("mahogany", (w / 2 - 0.02, 0.016, 0.2), (sx * w / 4, -d / 2 - 0.008, 0.27), bevel=0.004)
        _bail(a, sx * w / 4, -d / 2 - 0.016, 0.28)
        _panel(a, sx * w / 4, -d / 2, 0.42 + 0.33, w / 2 - 0.05, 0.62)
        _panel(a, sx * w / 4, -d / 2, 1.13 + 0.38, w / 2 - 0.05, 0.72)
        a.add(cylinder(0.012, 0.012, (sx * 0.03, -d / 2 - 0.03, 1.1), segments=8, axis="Y"), "brass")
        a.add(sphere(0.016, (sx * 0.05, -d / 2 - 0.035, 1.1), segments=8, rings=5), "brass")


def dresser(a):
    # Mahogany chest of drawers with graduated drawers, bail pulls and a swing mirror.
    _drawer_case(a, 1.05, 0.5, 0.92, rows=(0.8, 1.0, 1.1, 1.2))
    for sx in (-1, 1):
        a.add(lathe([(0.02, 0.0), (0.03, 0.04), (0.015, 0.1), (0.015, 0.4), (0.025, 0.44)], at=(sx * 0.32, 0.12, 0.92), segments=10), "mahogany")
    a.add(sphere(0.25, (0, 0.13, 1.22), scale=(0.8, 0.06, 1.0), segments=24, rings=10), "mahogany")
    a.add(sphere(0.225, (0, 0.11, 1.22), scale=(0.8, 0.04, 1.0), segments=24, rings=10), "mirror")
    a.add(lathe([(0.0, 0.0), (0.07, 0.0), (0.09, 0.02), (0.08, 0.02), (0.0, 0.005)], at=(-0.35, -0.08, 0.92), segments=16), "chrome")


def desk(a):
    # Partners' desk: mahogany pedestals with drawers and a green leather inset top.
    w, d, h = 1.5, 0.75, 0.76
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.22)
        a.box("mahogany", (0.44, d - 0.02, h - 0.12), (x, 0, 0.05 + (h - 0.12) / 2), bevel=0.006)
        a.box("mahogany", (0.46, d, 0.05), (x, 0, 0.025), bevel=0.006)
        for k in range(3):
            z = 0.12 + k * 0.19
            a.box("mahogany", (0.4, 0.016, 0.17), (x, -d / 2 + 0.002, z + 0.085), bevel=0.004)
            a.add(sphere(0.014, (x, -d / 2 - 0.015, z + 0.1), segments=8, rings=5), "brass")
    a.box("mahogany", (w - 0.88, d - 0.04, 0.1), (0, 0, h - 0.12))
    a.box("mahogany", (w - 0.9, 0.016, 0.08), (0, -d / 2 + 0.012, h - 0.12), bevel=0.004)
    a.box("mahogany", (w, d, 0.04), (0, 0, h - 0.02), bevel=0.008)
    a.box("deco_green", (w - 0.12, d - 0.12, 0.004), (0, 0, h + 0.002))
    a.box("gold", (w - 0.11, 0.006, 0.005), (0, -(d - 0.12) / 2, h + 0.002))
    a.box("gold", (w - 0.11, 0.006, 0.005), (0, (d - 0.12) / 2, h + 0.002))
    a.add(cylinder(0.06, 0.015, (-0.5, 0.2, h + 0.0075), segments=16), "brass")
    a.add(cylinder(0.008, 0.3, (-0.5, 0.2, h + 0.16), segments=8), "brass")
    a.add(prism([(-0.14, 0.0), (0.14, 0.0), (0.12, 0.06), (-0.12, 0.06)], 0.12, at=(-0.5, 0.12, h + 0.3), axis="Y"), "deco_green")
    books(a, 0.35, 0.2, h, 3, ("burgundy", "leather_dark", "damask"), h=0.24, t=0.035)


def desk_chair(a):
    # Buttoned leather captain's chair on a four-star brass-capped base.
    for k in range(4):
        ang = 2 * math.pi * k / 4 + math.pi / 4
        a.add(tube([(0, 0, 0.12), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.04)], 0.022, 6), "mahogany")
        a.add(sphere(0.03, (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.03), segments=8, rings=5), "brass")
    a.add(cylinder(0.035, 0.3, (0, 0, 0.25), segments=12), "brass")
    a.add(cylinder(0.27, 0.08, (0, 0, 0.44), segments=28, bevel=0.03), "leather_dark")
    from parts import arc_wall
    a.add(arc_wall(0.3, 0.22, 0.42, 0.82, -0.3, math.pi + 0.3, segments=20), "leather_dark")
    for k in range(9):
        ang = -0.1 + (math.pi + 0.2) * k / 8
        for z in (0.62, 0.74):
            a.add(sphere(0.01, (math.cos(ang) * 0.218, math.sin(ang) * 0.218, z), segments=6, rings=4), "brass")


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Chesterfield sofa", "Burgundy Chesterfield with rolled arms, a buttoned back and damask pillows."),
    item("armchair", armchair, "Damask wingback", "Damask wingback chair with rolled arms on turned mahogany legs."),
    item("coffee_table", coffee_table, "Mahogany coffee table", "Mahogany table with turned legs, a shelf and a silver tea tray."),
    item("side_table", side_table, "Tripod wine table", "Round tilt-top table on a turned column with three curved feet."),
    item("tv_unit", tv_unit, "Panelled low cabinet", "Mahogany cabinet with raised-panel doors, drawers and candlesticks.", budget=5000),
    item("bookshelf", bookshelf, "Library bookcase", "Tall mahogany bookcase with a cornice, books and a panelled cupboard."),
    item("floor_lamp", floor_lamp, "Candlestick floor lamp", "Brass candlestick floor lamp with a pleated shade."),
    item("table_lamp", table_lamp, "Ginger jar lamp", "Blue and white ginger-jar lamp with a pleated shade."),
    item("rug", rug_, "Persian rug", "Burgundy Persian rug with a navy border and a medallion."),
    item("wall_art", wall_art, "Gilt landscape", "Oil landscape in a deep carved gilt frame."),
    item("plant", plant, "Palm on a stand", "Kentia palm in a blue and white jardinière on a turned stand."),
    item("dining_table", dining_table, "Mahogany dining table", "Turned-leg mahogany table with a brass candelabra."),
    item("dining_chair", dining_chair, "Queen Anne chair", "Mahogany chair with a vase splat back and a damask seat."),
    item("sideboard", sideboard, "Mahogany sideboard", "Drawers over panelled doors, a fruit bowl and a candelabra."),
    item("pendant_lamp", pendant_lamp, "Gilt chandelier", "Eight-arm gilt candle chandelier with crystal drops."),
    item("bed_double", bed_double, "Four-poster bed", "Mahogany four-poster with a panelled headboard and damask bedding."),
    item("nightstand", nightstand, "Mahogany bedside", "Drawer over a panelled door with a ginger-jar lamp."),
    item("wardrobe", wardrobe, "Mahogany armoire", "Armoire with a cornice, raised-panel doors and drawers on bun feet."),
    item("dresser", dresser, "Chest with swing mirror", "Graduated mahogany drawers with bail pulls and an oval mirror."),
    item("desk", desk, "Partners' desk", "Pedestal desk with a green leather top and a banker's lamp."),
    item("desk_chair", desk_chair, "Captain's chair", "Buttoned leather swivel chair on a brass-capped base."),
])

from families.style_common import attach  # noqa: E402
from families.style_classic_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
