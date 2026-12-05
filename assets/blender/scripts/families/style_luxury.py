"""Style library 7: modern luxury. Marble, velvet in emerald, blush and navy,
brushed gold, smoked glass, fluted walnut and big soft curves."""

import math

from olh_kit import cushion, cylinder, lathe, prism, sphere, torus, tube
from parts import arc_wall, cabinet, leg_set, table_top, bed_linen, shade
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "modern_luxury", "luxury"


def _veins(a, z, w, d, seed=0, n=3):
    """Thin grey veins drawn on a marble top at height z."""
    for k in range(n):
        y0 = -d / 2 + d * (k + 0.6) / (n + 0.2)
        pts = []
        for i in range(7):
            x = -w / 2 * 0.9 + w * 0.9 * i / 6
            pts.append((x, y0 + 0.04 * math.sin(i * 1.7 + seed + k), z))
        a.add(tube(pts, 0.003, 3, caps=False), "marble_vein")


def _flutes(a, x, y, z, w, h, mat="wood_walnut", pitch=0.035):
    """Vertical half-round flutes on a front facing -Y, centred at (x, y, z)."""
    n = max(2, int(w / pitch))
    for k in range(n):
        fx = x - w / 2 + (k + 0.5) * w / n
        a.add(cylinder(w / n * 0.48, h, (fx, y, z), segments=8), mat)


def _channels(a, r_out, r_in, z0, z1, a0, a1, n, mat):
    """Channel-tufted curved back: n separate rounded ribs."""
    step = (a1 - a0) / n
    for k in range(n):
        a.add(arc_wall(r_out, r_in, z0, z1, a0 + k * step + 0.004, a0 + (k + 1) * step - 0.004, segments=4), mat)


def sofa(a):
    # Curved emerald velvet sofa with a channel-tufted back on a brushed gold plinth.
    a0, a1 = 0.42, math.pi - 0.42
    a.add(arc_wall(1.15, 0.62, 0.0, 0.08, a0 + 0.03, a1 - 0.03, segments=24, top_round=False), "gold")
    a.add(arc_wall(1.22, 0.5, 0.08, 0.3, a0, a1, segments=24, top_round=False), "velvet_emerald")
    a.add(arc_wall(1.06, 0.48, 0.3, 0.44, a0 + 0.02, a1 - 0.02, segments=24), "velvet_emerald")
    _channels(a, 1.24, 1.05, 0.08, 0.82, a0, a1, 12, "velvet_emerald")
    for ang, mat in ((1.1, "velvet_blush"), (1.5, "gold"), (1.95, "velvet_blush")):
        r = 0.93
        a.add(cushion((0.42, 0.13, 0.42), (math.cos(ang) * r, math.sin(ang) * r, 0.62), round_=0.06, crown=0.35,
                      rot=(-0.3, 0, ang - math.pi / 2)), mat if mat != "gold" else "velvet_navy")


def armchair(a):
    # Blush velvet shell chair with channel back on a gold swivel disc.
    a.add(cylinder(0.3, 0.02, (0, 0, 0.01), segments=32, bevel=0.005), "gold")
    a.add(cylinder(0.04, 0.2, (0, 0, 0.12), segments=12), "gold")
    a.add(cylinder(0.36, 0.2, (0, 0, 0.32), segments=32, bevel=0.04), "velvet_blush")
    a.add(cylinder(0.33, 0.08, (0, -0.02, 0.45), segments=32, bevel=0.035), "velvet_blush")
    _channels(a, 0.4, 0.31, 0.22, 0.82, -0.35, math.pi + 0.35, 9, "velvet_blush")


def coffee_table(a):
    # Nesting pair of round marble tables on gold drums, with a book and a bowl.
    for (x, y, r, h) in ((-0.15, 0.05, 0.5, 0.4), (0.42, -0.25, 0.3, 0.32)):
        a.add(cylinder(r * 0.62, h - 0.04, (x, y, (h - 0.04) / 2), segments=32), "gold")
        for k in range(16):
            ang = 2 * math.pi * k / 16
            a.add(cylinder(0.008, h - 0.06, (x + math.cos(ang) * r * 0.63, y + math.sin(ang) * r * 0.63, (h - 0.04) / 2), segments=4), "brass")
        a.add(cylinder(r, 0.04, (x, y, h - 0.02), segments=40, bevel=0.01), "marble")
        for k in range(3):
            ang = k * 2.1 + r
            a.add(tube([(x + math.cos(ang) * r * 0.9, y + math.sin(ang) * r * 0.9, h + 0.001),
                        (x + math.cos(ang + 0.6) * r * 0.3, y + math.sin(ang + 0.6) * r * 0.3, h + 0.001),
                        (x + math.cos(ang + 1.9) * r * 0.85, y + math.sin(ang + 1.9) * r * 0.85, h + 0.001)], 0.003, 3, caps=False), "marble_vein")
    books(a, -0.35, 0.05, 0.4, 3, ("velvet_navy", "cream", "velvet_emerald"), h=0.2, t=0.03, lean=0.0)
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.12, 0.05), (0.13, 0.07), (0.12, 0.07), (0.05, 0.01), (0.0, 0.01)], at=(0.0, 0.15, 0.4), segments=20), "gold")


def side_table(a):
    # Gold cube frame side table with a smoked glass top and a marble shelf.
    s, h = 0.45, 0.55
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("gold", (0.016, 0.016, h), (sx * (s / 2 - 0.008), sy * (s / 2 - 0.008), h / 2))
    for z in (0.008, h - 0.008):
        for sx in (-1, 1):
            a.box("gold", (0.016, s, 0.016), (sx * (s / 2 - 0.008), 0, z))
            a.box("gold", (s, 0.016, 0.016), (0, sx * (s / 2 - 0.008), z))
    a.box("smoked_glass", (s - 0.01, s - 0.01, 0.012), (0, 0, h + 0.006))
    a.box("marble", (s - 0.03, s - 0.03, 0.025), (0, 0, 0.18))
    a.add(sphere(0.08, (0.05, 0.0, h + 0.09), segments=16, rings=10), "velvet_emerald")


def tv_unit(a):
    # Long fluted walnut media console with a marble top on a gold plinth.
    w, d, h = 1.9, 0.45, 0.55
    a.box("gold", (w - 0.1, d - 0.08, 0.08), (0, 0, 0.04))
    a.box("wood_walnut", (w, d, h - 0.1), (0, 0, 0.08 + (h - 0.1) / 2), bevel=0.006)
    for k in range(4):
        _flutes(a, -w / 2 + w / 8 + k * w / 4, -d / 2 - 0.006, 0.08 + (h - 0.1) / 2, w / 4 - 0.015, h - 0.14)
        a.box("gold", (0.012, 0.03, 0.18), (-w / 2 + w / 4 * (k + 1) - 0.04 if k % 2 == 0 else -w / 2 + w / 4 * k + 0.04, -d / 2 - 0.03, 0.08 + (h - 0.1) / 2))
    a.box("marble", (w + 0.02, d + 0.02, 0.03), (0, 0, h - 0.005), bevel=0.004)
    _veins(a, h + 0.011, w, d, seed=2)
    a.add(lathe([(0.05, 0.0), (0.1, 0.12), (0.06, 0.28), (0.04, 0.32), (0.05, 0.34)], at=(0.7, 0.0, h + 0.01), segments=20), "smoked_glass")
    a.add(sphere(0.07, (-0.7, 0.0, h + 0.08), segments=14, rings=9), "gold")


def bookshelf(a):
    # Gold frame étagère with smoked glass shelves, books, vases and a sculpture.
    w, d, h = 1.0, 0.38, 1.9
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("gold", (0.02, 0.02, h), (sx * (w / 2 - 0.01), sy * (d / 2 - 0.01), h / 2))
    zs = (0.05, 0.47, 0.89, 1.31, 1.73)
    for z in zs:
        a.box("smoked_glass", (w - 0.02, d - 0.02, 0.012), (0, 0, z))
        for sy in (-1, 1):
            a.box("gold", (w, 0.02, 0.02), (0, sy * (d / 2 - 0.01), z - 0.016))
    a.box("gold", (w, 0.02, 0.02), (0, 0, h - 0.01))
    books(a, -0.4, 0.0, 0.056, 7, ("velvet_navy", "cream", "velvet_emerald", "velvet_blush"), h=0.26)
    a.add(lathe([(0.06, 0.0), (0.11, 0.1), (0.05, 0.26), (0.06, 0.3)], at=(0.3, 0.0, 0.476), segments=20), "marble")
    books(a, -0.3, 0.0, 0.476, 4, ("cream", "velvet_navy"), h=0.24, t=0.035, lean=0.3)
    a.add(torus(0.1, 0.025, at=(-0.2, 0.0, 1.02), segments=24, minor_segments=8, rot=(math.pi / 2, 0, 0)), "gold")
    a.add(cylinder(0.06, 0.04, (-0.2, 0.0, 0.915), segments=16), "marble")
    a.add(lathe([(0.04, 0.0), (0.08, 0.08), (0.03, 0.22), (0.04, 0.24)], at=(0.25, 0.0, 0.896), segments=16), "velvet_blush")
    books(a, 0.05, 0.0, 1.316, 5, ("velvet_emerald", "cream", "velvet_navy"), h=0.24)
    a.add(sphere(0.09, (-0.25, 0.0, 1.41), segments=16, rings=10), "smoked_glass")
    a.add(lathe([(0.07, 0.0), (0.09, 0.05), (0.09, 0.12), (0.07, 0.14)], at=(0.2, 0.0, 1.736), segments=16), "gold")


def floor_lamp(a):
    # Arc lamp: marble block, brushed gold arc and a gold dome shade.
    a.box("marble", (0.3, 0.3, 0.12), (0, 0.35, 0.06), bevel=0.01)
    pts = [(0, 0.35, 0.12)]
    for k in range(1, 13):
        t = k / 12
        pts.append((0, 0.35 - 0.75 * t, 0.12 + 1.75 * math.sin(t * math.pi * 0.62)))
    a.add(tube(pts, 0.012, 8), "gold")
    end = pts[-1]
    a.add(lathe([(0.0, 0.0), (0.04, -0.01), (0.15, -0.1), (0.2, -0.18), (0.19, -0.185), (0.0, -0.03)], at=(end[0], end[1], end[2] + 0.02), segments=24), "gold")
    a.add(sphere(0.05, (end[0], end[1], end[2] - 0.11), segments=10, rings=6), "lamp_glow")


def table_lamp(a):
    # Marble cylinder base, gold stem and an opal globe.
    a.add(cylinder(0.08, 0.08, (0, 0, 0.04), segments=24, bevel=0.006), "marble")
    a.add(cylinder(0.01, 0.2, (0, 0, 0.18), segments=8), "gold")
    a.add(cylinder(0.035, 0.02, (0, 0, 0.29), segments=16), "gold")
    a.add(sphere(0.12, (0, 0, 0.41), segments=20, rings=12), "lamp_glow")


def rug_(a):
    # Navy wool rug with a fine double border and a pale art-deco fan motif.
    rug(a, 2.6, 1.8, "velvet_navy", border="damask")
    for sy in (-1, 1):
        a.box("damask", (2.6 - 0.36, 0.015, 0.003), (0, sy * (0.9 - 0.16), 0.0135))
    for sx in (-1, 1):
        a.box("damask", (0.015, 1.8 - 0.36, 0.003), (sx * (1.3 - 0.16), 0, 0.0135))
    for r in (0.18, 0.3, 0.42):
        a.add(arc_wall(r + 0.008, r - 0.008, 0.012, 0.015, 0.0, math.pi, segments=20, top_round=False), "damask")
    for k in range(7):
        ang = math.pi * (k + 0.5) / 7
        a.add(tube([(0.0, 0.0, 0.0135), (math.cos(ang) * 0.42, math.sin(ang) * 0.42, 0.0135)], 0.005, 3), "damask")


def wall_art(a):
    # Large gallery canvas in a slim gold frame: blush disc, emerald arch, a gold line.
    w, h, z0 = 0.9, 1.1, 0.0
    y = framed(a, w, h, "gold", "cream", frame_w=0.02, depth=0.035, z0=z0)
    a.add(cylinder(0.2, 0.004, (0.12, y, 0.72), segments=32, axis="Y"), "velvet_blush")
    arch = [(0.17, 0.0)] + [(math.cos(math.pi * k / 16) * 0.17, 0.3 + math.sin(math.pi * k / 16) * 0.17) for k in range(17)] + [(-0.17, 0.0)]
    a.add(prism(arch, 0.004, at=(-0.12, y - 0.001, 0.2), axis="Y"), "velvet_emerald")
    a.add(tube([(-0.35, y - 0.004, 0.28), (0.0, y - 0.004, 0.45), (0.35, y - 0.004, 0.36)], 0.006, 4), "gold")


def plant(a):
    # Olive tree in a tall white cylinder planter on a gold foot ring.
    plant_in(a, "olive", "matte_white", seed=31, scale=1.15, pot_shape="cylinder", pot_r=0.2, pot_h=0.5, foot=0.03)
    a.add(torus(0.19, 0.012, at=(0, 0, 0.015), segments=28, minor_segments=5), "gold")


def dining_table(a):
    # Oval marble table on twin sculpted walnut pedestals with gold collars.
    table_top(a, "marble", 2.1, 1.05, 0.76, t=0.045, shape="oval", segments=48)
    _veins(a, 0.761, 1.6, 0.7, seed=5, n=2)
    for sx in (-1, 1):
        a.add(lathe([(0.22, 0.0), (0.2, 0.03), (0.09, 0.2), (0.08, 0.5), (0.16, 0.68), (0.18, 0.715)], at=(sx * 0.55, 0, 0), segments=28), "wood_walnut")
        a.add(torus(0.085, 0.012, at=(sx * 0.55, 0, 0.35), segments=20, minor_segments=5), "gold")
    for k in range(3):
        a.add(cylinder(0.04, 0.22 - 0.05 * k, (-0.12 + 0.12 * k, 0.0, 0.76 + (0.22 - 0.05 * k) / 2), r2=0.012, segments=12), "gold")


def dining_chair(a):
    # Navy velvet channel-back chair on slim gold legs.
    leg_set(a, "gold", 0.48, 0.5, 0.42, style="tapered", inset=0.04, thick=0.035)
    a.add(cushion((0.48, 0.48, 0.1), (0, -0.01, 0.47), round_=0.04, crown=0.2), "velvet_navy")
    _channels(a, 0.26, 0.19, 0.48, 0.9, 0.15, math.pi - 0.15, 6, "velvet_navy")


def sideboard(a):
    # Fluted walnut sideboard with a marble top, gold legs and a sculptural vase.
    w, d, h = 1.7, 0.46, 0.8
    leg_set(a, "gold", w, d, 0.16, style="tapered", inset=0.08, thick=0.04)
    a.box("wood_walnut", (w, d, h - 0.16), (0, 0, 0.16 + (h - 0.16) / 2), bevel=0.008)
    for k in range(3):
        _flutes(a, -w / 3 + k * w / 3, -d / 2 - 0.006, 0.16 + (h - 0.16) / 2, w / 3 - 0.02, h - 0.22)
    for x in (-w / 6, w / 6):
        a.box("gold", (0.012, 0.03, 0.22), (x, -d / 2 - 0.03, 0.5))
    a.box("marble", (w + 0.02, d + 0.02, 0.03), (0, 0, h + 0.015), bevel=0.004)
    _veins(a, h + 0.031, w, d, seed=7)
    a.add(lathe([(0.06, 0.0), (0.12, 0.12), (0.08, 0.3), (0.05, 0.38), (0.07, 0.42)], at=(-0.5, 0.0, h + 0.03), segments=20), "velvet_blush")
    for k in range(3):
        a.add(cylinder(0.035, 0.15 + 0.08 * k, (0.45 + k * 0.08, 0.02, h + 0.03 + (0.15 + 0.08 * k) / 2), segments=12), ("gold", "smoked_glass", "marble")[k])


def pendant_lamp(a):
    # Two-tier gold ring chandelier with opal glass globes.
    ceiling_cord(a, 1.0, 0.5, canopy="gold", cord="gold")
    for r, z, n in ((0.38, 0.38, 10), (0.22, 0.5, 6)):
        a.add(torus(r, 0.01, at=(0, 0, z), segments=32, minor_segments=4), "gold")
        for k in range(n):
            ang = 2 * math.pi * k / n
            x, y = math.cos(ang) * r, math.sin(ang) * r
            a.add(cylinder(0.008, 0.06, (x, y, z + 0.03), segments=6), "gold")
            a.add(sphere(0.065, (x, y, z + 0.12), segments=12, rings=7), "lamp_glow")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 0.5), (math.cos(ang) * 0.38, math.sin(ang) * 0.38, 0.38)], 0.006, 4), "gold")
        a.add(tube([(0, 0, 0.5), (math.cos(ang + 0.5) * 0.22, math.sin(ang + 0.5) * 0.22, 0.5)], 0.006, 4), "gold")


def bed_double(a):
    # Upholstered blush velvet bed with a tall channel-tufted headboard and cream bedding.
    w, l = 1.6, 2.1
    a.box("gold", (w - 0.1, l - 0.1, 0.06), (0, 0, 0.03))
    a.box("velvet_blush", (w + 0.12, l, 0.3), (0, 0, 0.21), bevel=0.05)
    bed_linen(a, w, l, 0.52, duvet="cream", sheet="white_paint", pillows=("velvet_blush", "cream"), throw="velvet_emerald",
              extra_pillows=("velvet_emerald",))
    n = 10
    hw = w + 0.4
    for k in range(n):
        x = -hw / 2 + (k + 0.5) * hw / n
        a.box("velvet_blush", (hw / n - 0.01, 0.12, 1.15), (x, l / 2 + 0.06, 0.06 + 1.15 / 2), bevel=0.04, segments=3)
    a.box("gold", (hw + 0.02, 0.13, 0.015), (0, l / 2 + 0.06, 1.215))


def nightstand(a):
    # Walnut two-drawer bedside with a marble top, gold legs and a globe lamp.
    cabinet(a, 0.55, 0.42, 0.58, body="wood_walnut", front="wood_walnut", top="marble", columns=(("drawer", "drawer"),),
            leg_h=0.16, legs="tapered", leg_mat="gold", handle="bar", handle_mat="gold")
    a.add(cylinder(0.05, 0.04, (0.12, 0.05, 0.6), segments=16), "marble")
    a.add(cylinder(0.006, 0.08, (0.12, 0.05, 0.66), segments=6), "gold")
    a.add(sphere(0.08, (0.12, 0.05, 0.76), segments=16, rings=10), "lamp_glow")


def wardrobe(a):
    # Walnut wardrobe with smoked glass doors in gold frames, on a gold plinth.
    cabinet(a, 1.3, 0.6, 2.1, body="wood_walnut", front="wood_walnut", columns=(("glass",), ("glass",)),
            leg_h=0.08, legs="plinth", leg_mat="gold", handle="bar", handle_mat="gold")
    for sx in (-1, 1):
        x = sx * 1.3 / 4
        a.box("smoked_glass", (1.3 / 2 - 0.08, 0.006, 1.88), (x, -0.335, 1.08))
        for sz in (-1, 1):
            a.box("gold", (1.3 / 2 - 0.07, 0.01, 0.014), (x, -0.34, 1.08 + sz * 0.94))
        for sxx in (-1, 1):
            a.box("gold", (0.014, 0.01, 1.9), (x + sxx * (1.3 / 4 - 0.04), -0.34, 1.08))
        a.box("gold", (1.3 / 2 - 0.07, 0.01, 0.014), (x, -0.34, 1.3))
        a.add(cylinder(0.01, 0.4, (sx * 0.06, -0.37, 1.1), segments=8), "gold")
        for z in (0.92, 1.28):
            a.box("gold", (0.012, 0.03, 0.012), (sx * 0.06, -0.355, z))


def dresser(a):
    # Navy lacquer six-drawer dresser with gold bars, a marble top and a round gold mirror.
    cabinet(a, 1.3, 0.48, 0.82, body="velvet_navy", front="velvet_navy", top="marble",
            columns=(("drawer", "drawer", "drawer"), ("drawer", "drawer", "drawer")),
            leg_h=0.14, legs="tapered", leg_mat="gold", handle="bar", handle_mat="gold")
    a.add(torus(0.36, 0.02, at=(0, 0.2, 0.82 + 0.42), segments=40, minor_segments=6, rot=(math.pi / 2, 0, 0)), "gold")
    a.add(cylinder(0.355, 0.01, (0, 0.2, 0.82 + 0.42), segments=40, axis="Y"), "mirror")
    a.add(lathe([(0.0, 0.0), (0.1, 0.0), (0.12, 0.02), (0.11, 0.02), (0.0, 0.005)], at=(0.4, -0.05, 0.84), segments=20), "gold")
    a.add(lathe([(0.04, 0.0), (0.06, 0.08), (0.03, 0.16), (0.04, 0.18)], at=(-0.45, -0.05, 0.84), segments=16), "marble")


def desk(a):
    # Marble-top writing desk on gold sled legs with a walnut drawer box and a lamp.
    w, d, h = 1.4, 0.65, 0.75
    for sx in (-1, 1):
        a.add(tube([(sx * 0.62, -0.28, h - 0.03), (sx * 0.62, -0.28, 0.01), (sx * 0.62, 0.28, 0.01), (sx * 0.62, 0.28, h - 0.03)], 0.014, 8), "gold")
        a.add(tube([(sx * 0.62, -0.28, h - 0.03), (sx * 0.62, 0.28, h - 0.03)], 0.014, 8), "gold")
    a.box("wood_walnut", (0.7, 0.5, 0.1), (0.2, 0.0, h - 0.09), bevel=0.006)
    a.box("gold", (0.18, 0.02, 0.012), (0.2, -0.26, h - 0.09))
    a.box("marble", (w, d, 0.03), (0, 0, h - 0.015), bevel=0.004)
    _veins(a, h + 0.001, w, d, seed=9, n=2)
    a.add(cylinder(0.06, 0.02, (-0.5, 0.18, h + 0.01), segments=16), "gold")
    a.add(tube([(-0.5, 0.18, h + 0.02), (-0.5, 0.18, h + 0.4), (-0.38, 0.12, h + 0.44)], 0.007, 6), "gold")
    a.add(lathe([(0.0, 0.0), (0.03, -0.01), (0.08, -0.06), (0.0, -0.02)], at=(-0.36, 0.11, h + 0.44), segments=16), "gold")
    books(a, 0.35, 0.15, h, 3, ("velvet_navy", "cream", "velvet_emerald"), h=0.22, t=0.035, lean=0.0)


def desk_chair(a):
    # Emerald velvet swivel tub chair on a gold pedestal.
    a.add(cylinder(0.25, 0.02, (0, 0, 0.01), segments=28, bevel=0.005), "gold")
    a.add(cylinder(0.03, 0.3, (0, 0, 0.17), segments=12), "gold")
    a.add(cylinder(0.27, 0.12, (0, 0, 0.38), segments=28, bevel=0.03), "velvet_emerald")
    a.add(cylinder(0.25, 0.07, (0, -0.01, 0.47), segments=28, bevel=0.03), "velvet_emerald")
    a.add(arc_wall(0.3, 0.23, 0.36, 0.8, -0.2, math.pi + 0.2, segments=20), "velvet_emerald")


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Curved velvet sofa", "Curved emerald velvet sofa with a channel-tufted back on a gold plinth."),
    item("armchair", armchair, "Velvet shell chair", "Blush velvet channel-back shell chair on a gold swivel disc."),
    item("coffee_table", coffee_table, "Marble nesting tables", "Pair of round marble tables on gold drums with books and a bowl."),
    item("side_table", side_table, "Gold cube side table", "Gold frame cube with a smoked glass top and a marble shelf."),
    item("tv_unit", tv_unit, "Fluted media console", "Fluted walnut console with a marble top on a gold plinth."),
    item("bookshelf", bookshelf, "Gold glass étagère", "Gold frame shelves with smoked glass, books, vases and a ring sculpture."),
    item("floor_lamp", floor_lamp, "Marble arc lamp", "Gold arc lamp on a marble block with a dome shade."),
    item("table_lamp", table_lamp, "Opal globe lamp", "Marble base, gold stem and an opal glass globe."),
    item("rug", rug_, "Deco navy rug", "Navy rug with a fine double border and an art deco fan."),
    item("wall_art", wall_art, "Gallery canvas", "Large canvas with blush and emerald shapes in a slim gold frame."),
    item("plant", plant, "Olive in white planter", "Olive tree in a tall white planter on a gold ring."),
    item("dining_table", dining_table, "Oval marble table", "Oval marble table on twin walnut pedestals with gold collars."),
    item("dining_chair", dining_chair, "Navy channel chair", "Navy velvet channel-back dining chair on gold legs."),
    item("sideboard", sideboard, "Fluted marble sideboard", "Fluted walnut sideboard with a marble top and gold legs."),
    item("pendant_lamp", pendant_lamp, "Globe ring chandelier", "Two-tier gold ring chandelier with opal globes."),
    item("bed_double", bed_double, "Blush channel bed", "Blush velvet bed with a tall channel-tufted headboard."),
    item("nightstand", nightstand, "Marble-top bedside", "Walnut bedside with a marble top, gold legs and a globe lamp."),
    item("wardrobe", wardrobe, "Smoked glass wardrobe", "Walnut wardrobe with gold-framed smoked glass doors."),
    item("dresser", dresser, "Navy lacquer dresser", "Navy six-drawer dresser with gold bars and a round gold mirror."),
    item("desk", desk, "Marble writing desk", "Marble desk on gold sled legs with a walnut drawer and a lamp."),
    item("desk_chair", desk_chair, "Velvet swivel chair", "Emerald velvet tub chair on a gold pedestal."),
])

from families.style_common import attach  # noqa: E402
from families.style_luxury_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
