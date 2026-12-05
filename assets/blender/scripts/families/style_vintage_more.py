"""Vintage variants 02 and 03. Imported at the end of style_vintage."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, turned_leg, bed_linen, shade
from families.style_common import rug, framed, plant_in, ceiling_cord, books
from families.style_vintage import _round_case, _bands, _stepped


def sofa(a):
    # 1930s channel-back sofa in mustard velvet on a black stepped plinth, with a curved crest.
    w, d = 1.9, 0.88
    _stepped(a, w - 0.1, d - 0.1, 0.0, ((0.0, 0.05), (0.03, 0.04)), "metal_black")
    upholstered_seat(a, w, d, 0.78, seat_h=0.46, arm="track", arm_w=0.2, arm_h=0.6, back="channel", seats=2,
                     fabric="mustard", legs="none", leg_h=0.09, back_d=0.18)
    crest = [(-(w / 2 - 0.2), 0.0)] + [(-(w / 2 - 0.2) + (w - 0.4) * k / 16, 0.06 + 0.1 * math.sin(math.pi * k / 16)) for k in range(17)] + [((w / 2 - 0.2), 0.0)]
    a.add(prism(crest, 0.16, at=(0, d / 2 - 0.09, 0.74), axis="Y"), "mustard")
    for sx in (-1, 1):
        a.add(cylinder(0.1, d - 0.02, (sx * (w / 2 - 0.1), 0, 0.6), segments=16, axis="Y", bevel=0.02), "mustard")
        a.add(cushion((0.38, 0.12, 0.36), (sx * 0.42, 0.14, 0.66), round_=0.06, crown=0.35, rot=(-0.3, 0, sx * 0.15)), "deco_green")


def armchair(a):
    # Shabby-chic wingback in cream linen with turned legs and a faded rose cushion.
    upholstered_seat(a, 0.84, 0.86, 1.08, seat_h=0.45, arm="roll", arm_w=0.15, arm_h=0.66, back="tight", seats=1,
                     fabric="cream", legs="turned", leg_mat="chalk_white", leg_h=0.14, back_d=0.2, wings=True,
                     pillows=(("faded_rose", 0.0, 0.0),))


def coffee_table(a):
    # Steamer trunk coffee table: tan leather body, walnut slats and brass corners.
    w, d, h = 1.0, 0.56, 0.44
    a.box("leather_tan", (w, d, h - 0.02), (0, 0, (h - 0.02) / 2 + 0.02), bevel=0.012)
    for z in (0.12, h - 0.06):
        a.box("wood_walnut", (w + 0.012, d + 0.012, 0.04), (0, 0, z), bevel=0.004)
    for sx in (-1, 1):
        a.box("wood_walnut", (0.06, d + 0.014, h - 0.03), (sx * 0.28, 0, (h - 0.03) / 2 + 0.02), bevel=0.004)
        for sy in (-1, 1):
            a.box("brass", (0.06, 0.06, h - 0.02), (sx * (w / 2 - 0.022), sy * (d / 2 - 0.022), (h - 0.02) / 2 + 0.02), bevel=0.006)
    a.box("brass", (0.08, 0.02, 0.07), (0, -d / 2 - 0.006, h - 0.09), bevel=0.004)
    for sx in (-1, 1):
        a.box("leather_dark", (0.05, 0.03, 0.012), (sx * 0.4, 0, h + 0.004), bevel=0.003)
        a.add(cylinder(0.02, 0.02, (sx * (w / 2 - 0.03), 0, 0.01), segments=8), "metal_black")
    books(a, -0.2, 0.05, h, 2, ("deco_green", "faded_rose"), h=0.2, t=0.035)


def side_table(a):
    # Deco chrome side table: two round glass shelves on three chrome hoops.
    for z, r in ((0.55, 0.26), (0.2, 0.22)):
        a.add(cylinder(r, 0.012, (0, 0, z), segments=32), "glass")
        a.add(torus(r, 0.008, at=(0, 0, z), segments=32, minor_segments=4), "chrome")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.25, s * 0.25, 0.55), (c * 0.24, s * 0.24, 0.3), (c * 0.2, s * 0.2, 0.02), (c * 0.12, s * 0.12, 0.0)], 0.009, 6), "chrome")
    a.add(sphere(0.09, (0.05, 0.03, 0.65), segments=14, rings=9), "ceramic_glaze")
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.07, 0.02), (0.0, 0.025)], at=(-0.12, -0.08, 0.556), segments=14), "mirror")


def tv_unit(a):
    # Painted chalk-white low dresser-style cabinet with glass knobs and a rose vase.
    cabinet(a, 1.5, 0.46, 0.72, body="chalk_white", front="chalk_white", columns=(("drawer", "door"), ("drawer", "door"), ("drawer", "door")),
            leg_h=0.12, legs="turned", leg_mat="chalk_white", handle="knob", handle_mat="glass", top_t=0.03)
    a.add(lathe([(0.04, 0.0), (0.07, 0.06), (0.04, 0.16), (0.05, 0.19)], at=(0.5, 0.05, 0.72), segments=14), "faded_rose")
    for k in range(4):
        a.add(sphere(0.035, (0.5 + math.cos(k * 1.6) * 0.04, 0.05 + math.sin(k * 1.6) * 0.04, 0.94 + 0.02 * (k % 2)), segments=8, rings=5), ("flower_pink", "flower_cream")[k % 2])
    books(a, -0.6, 0.05, 0.72, 4, ("leather_tan", "deco_green", "faded_rose", "cream"), h=0.24, t=0.035)


def bookshelf(a):
    # Barrister bookcase: four stacked glass-front sections in dark oak on a plinth.
    w, d = 0.92, 0.34
    a.box("wood_dark", (w, d, 0.1), (0, 0, 0.05), bevel=0.006)
    z = 0.1
    mats = ("leather_tan", "deco_green", "faded_rose", "charcoal", "cream")
    for i, hh in enumerate((0.36, 0.32, 0.32, 0.28)):
        # Open-fronted case behind a thin glazing frame, so the books show.
        a.box("wood_dark", (w, d, 0.02), (0, 0, z + 0.01))
        a.box("wood_dark", (w, 0.02, hh), (0, d / 2 - 0.01, z + hh / 2))
        for sx in (-1, 1):
            a.box("wood_dark", (0.025, d, hh), (sx * (w / 2 - 0.0125), 0, z + hh / 2), bevel=0.003)
        for zz in (z + 0.03, z + hh - 0.03):
            a.box("wood_dark", (w, 0.03, 0.05), (0, -d / 2 + 0.005, zz), bevel=0.003)
        books(a, -0.38 + 0.04 * i, -d / 2 + 0.1, z + 0.03, 12 - i, mats[i:] + mats[:i], h=hh - 0.1, t=0.03)
        for sx in (-1, 1):
            a.add(sphere(0.014, (sx * 0.18, -d / 2 - 0.022, z + hh - 0.06), segments=8, rings=5), "brass")
        z += hh + 0.008
    a.box("wood_dark", (w + 0.03, d + 0.02, 0.04), (0, 0, z + 0.02), bevel=0.006)
    a.add(lathe([(0.05, 0.0), (0.07, 0.08), (0.04, 0.18), (0.05, 0.2)], at=(0.25, 0.0, z + 0.04), segments=14), "ceramic_white")


def floor_lamp(a):
    # Shabby-chic floor lamp: turned chalk-white column and a pleated faded rose shade.
    a.add(lathe([(0.0, 0.0), (0.18, 0.0), (0.18, 0.03), (0.12, 0.06), (0.05, 0.1)], segments=24), "chalk_white")
    a.add(lathe([(0.03, 0.0), (0.05, 0.1), (0.03, 0.3), (0.045, 0.5), (0.025, 0.9), (0.04, 1.1), (0.02, 1.2)], at=(0, 0, 0.1), segments=14), "chalk_white")
    shade(a, "faded_rose", 0.26, 0.17, 0.32, 1.28, style="pleated", segments=20)
    for k in range(20):
        ang = 2 * math.pi * k / 20
        a.add(sphere(0.012, (math.cos(ang) * 0.265, math.sin(ang) * 0.265, 1.26), segments=6, rings=4), "cream")


def table_lamp(a):
    # Deco chrome lamp: frosted globe on a stepped chrome base with a slim stem.
    _stepped(a, 0.2, 0.14, 0.0, ((0.0, 0.025), (0.025, 0.02), (0.045, 0.02)), "chrome")
    a.add(cylinder(0.012, 0.2, (0, 0, 0.165), segments=10), "chrome")
    a.add(cylinder(0.04, 0.025, (0, 0, 0.27), segments=14), "chrome")
    a.add(sphere(0.12, (0, 0, 0.39), segments=20, rings=12), "lampshade")
    a.add(torus(0.12, 0.006, at=(0, 0, 0.39), segments=24, minor_segments=4), "chrome")


def rug_(a):
    # Cabbage-rose rug: cream field with a faded rose and sage floral centre and border.
    rug(a, 2.4, 1.6, "cream", border="sage")
    for x, y, r in ((0.0, 0.0, 0.16), (-0.32, 0.12, 0.11), (0.32, -0.12, 0.11), (-0.3, -0.2, 0.08), (0.3, 0.2, 0.08)):
        for k in range(3):
            a.add(cylinder(r - 0.04 * k, 0.002, (x, y, 0.0135 + 0.001 * k), segments=20), ("faded_rose", "rose", "faded_rose")[k])
        for k in range(4):
            ang = k * math.pi / 2 + 0.6
            a.add(sphere(r * 0.7, (x + math.cos(ang) * r * 1.2, y + math.sin(ang) * r * 1.2, 0.0135), scale=(1, 0.4, 0.02), segments=8, rings=4, rot=(0, 0, ang)), "sage")
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.07, 0.002, (sx * 0.95, sy * 0.58, 0.0135), segments=16), "faded_rose")


def wall_art(a):
    # Deco travel poster: gold frame, a black sunrise over stepped hills.
    yp = framed(a, 0.56, 0.78, "gold", "cream", frame_w=0.03, z0=0.0)
    cx, cz = 0.0, 0.42
    a.add(prism([(0.0, 0.0)] + [(math.cos(math.pi * k / 16) * 0.16, math.sin(math.pi * k / 16) * 0.16) for k in range(17)],
                0.003, at=(cx, yp, cz), axis="Y"), "mustard")
    for k in range(7):
        ang = math.pi * (k + 0.5) / 7
        a.add(tube([(math.cos(ang) * 0.18, yp - 0.001, cz + math.sin(ang) * 0.18), (math.cos(ang) * 0.25, yp - 0.001, cz + math.sin(ang) * 0.25)], 0.006, 4), "burnt_orange")
    for k, (wid, hh, mat) in enumerate(((0.48, 0.12, "deco_green"), (0.34, 0.2, "teal"), (0.2, 0.26, "charcoal"))):
        a.box(mat, (wid, 0.003, hh), (0.0, yp - 0.002 - 0.001 * k, 0.05 + hh / 2))
    a.box("charcoal", (0.4, 0.003, 0.04), (0, yp - 0.005, 0.7))


def plant(a):
    # Boston fern on a black wrought iron tripod stand.
    a.add(torus(0.17, 0.01, at=(0, 0, 0.6), segments=24, minor_segments=4), "metal_black")
    a.add(torus(0.14, 0.008, at=(0, 0, 0.25), segments=24, minor_segments=4), "metal_black")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.17, s * 0.17, 0.6), (c * 0.15, s * 0.15, 0.3), (c * 0.2, s * 0.2, 0.06), (c * 0.25, s * 0.25, 0.04), (c * 0.26, s * 0.26, 0.0)], 0.01, 5), "metal_black")
        a.add(tube([(c * 0.17, s * 0.17, 0.6), (c * 0.2, s * 0.2, 0.66), (c * 0.17, s * 0.17, 0.7)], 0.006, 4), "metal_black")
    import bmesh
    from mathutils import Vector
    start = len(a.parts)
    plant_in(a, "pothos", "ceramic_white", seed=91, scale=1.0, pot_shape="bowl", pot_r=0.17, pot_h=0.18)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0, 0, 0.6)), verts=bm.verts)


def dining_table(a):
    # Deco walnut oval dining table on a stepped racetrack pedestal.
    w, d, h = 1.7, 0.95, 0.75
    _round_case(a, w, d, 0.04, h - 0.04, "wood_walnut")
    _round_case(a, w + 0.008, d + 0.008, 0.012, h - 0.03, "metal_black")
    _round_case(a, 0.7, 0.24, h - 0.12, 0.08, "wood_walnut")
    _stepped(a, 1.0, 0.46, 0.0, ((0.0, 0.04), (0.06, 0.04)), "metal_black")
    _bands(a, 0.7, 0.24, (0.2, h - 0.1), "chrome", r=0.005)
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.07, 0.02), (0.18, 0.08), (0.17, 0.08), (0.0, 0.02)], at=(0.0, 0.0, h), segments=20), "glass")


def dining_chair(a):
    # Painted French medallion chair: oval back, chalk-white frame and a faded rose seat.
    leg_set(a, "chalk_white", 0.46, 0.46, 0.45, style="turned", inset=0.03, thick=0.04)
    a.add(cushion((0.46, 0.46, 0.08), (0, 0, 0.47), round_=0.03, crown=0.3), "faded_rose")
    a.box("chalk_white", (0.47, 0.47, 0.04), (0, 0, 0.43), bevel=0.008)
    ring = [(math.sin(2 * math.pi * k / 24) * 0.17, 0.22, 0.75 + math.cos(2 * math.pi * k / 24) * 0.24) for k in range(25)]
    a.add(tube(ring, 0.018, 6), "chalk_white")
    a.add(cushion((0.28, 0.05, 0.4), (0, 0.22, 0.75), round_=0.12, crown=0.2), "faded_rose")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.18, 0.22, 0.45), (sx * 0.16, 0.22, 0.6)], 0.018, 6), "chalk_white")
    a.add(sphere(0.025, (0, 0.22, 1.0), segments=8, rings=5), "chalk_white")


def sideboard(a):
    # Painted cream buffet with glazed upper doors, glass knobs and china plates.
    cabinet(a, 1.5, 0.48, 0.88, body="chalk_white", front="chalk_white", columns=(("drawer", "door"), ("drawer", "door"), ("drawer", "door")),
            leg_h=0.1, legs="turned", leg_mat="chalk_white", handle="knob", handle_mat="glass", top_t=0.03)
    a.box("chalk_white", (1.5, 0.04, 0.4), (0, 0.22, 1.08), bevel=0.006)
    a.box("chalk_white", (1.56, 0.12, 0.04), (0, 0.2, 1.3), bevel=0.008)
    a.box("chalk_white", (1.46, 0.08, 0.02), (0, 0.18, 1.0))
    for k in range(4):
        x = -0.54 + 0.36 * k
        a.add(cylinder(0.12, 0.012, (x, 0.18, 1.13), segments=24, axis="Y", rot=(-0.2, 0, 0)), "ceramic_white")
        a.add(torus(0.08, 0.006, at=(x, 0.17, 1.13), segments=20, minor_segments=3, rot=(math.pi / 2 - 0.2, 0, 0)), ("faded_rose", "dusty_blue")[k % 2])


def pendant_lamp(a):
    # Schoolhouse pendant: opal glass globe in a brass fitter.
    ceiling_cord(a, 1.0, 0.5, canopy="brass", cord="brass")
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.07, 0.04), (0.07, 0.07), (0.0, 0.07)], at=(0, 0, 0.44), segments=20), "brass")
    a.add(lathe([(0.07, 0.0)] + [(max(0.01, 0.18 * math.sin(math.pi * k / 12)), -0.02 - 0.3 * (1 - math.cos(math.pi * k / 12)) / 2) for k in range(3, 13)],
                at=(0, 0, 0.44), segments=24), "lampshade")
    a.add(torus(0.075, 0.008, at=(0, 0, 0.44), segments=20, minor_segments=4), "brass")


def bed_double(a):
    # Deco walnut bed: rounded waterfall headboard and footboard with chrome bands.
    w, l = 1.6, 2.1
    a.box("wood_walnut", (w, l - 0.1, 0.24), (0, -0.02, 0.22), bevel=0.012)
    a.box("metal_black", (w - 0.2, l - 0.3, 0.1), (0, 0, 0.05))
    bed_linen(a, w - 0.06, l - 0.12, 0.56, duvet="deco_green", sheet="cream", pillows=("cream", "cream"),
              throw="mustard", extra_pillows=("faded_rose",))
    head = [(-w / 2, 0.0), (w / 2, 0.0), (w / 2, 0.85)] + [(w / 2 * math.cos(math.pi * k / 16), 0.85 + 0.35 * math.sin(math.pi * k / 16)) for k in range(1, 16)] + [(-w / 2, 0.85)]
    a.add(prism(head, 0.08, at=(0, l / 2 - 0.02, 0.0), axis="Y"), "wood_walnut")
    foot = [(-w / 2, 0.0), (w / 2, 0.0), (w / 2, 0.42)] + [(w / 2 * math.cos(math.pi * k / 12), 0.42 + 0.1 * math.sin(math.pi * k / 12)) for k in range(1, 12)] + [(-w / 2, 0.42)]
    a.add(prism(foot, 0.06, at=(0, -l / 2 + 0.01, 0.0), axis="Y"), "wood_walnut")
    for z in (0.55, 0.62):
        a.box("chrome", (w * 0.9, 0.012, 0.012), (0, l / 2 - 0.066, z + 0.4))
        a.box("chrome", (w * 0.9, 0.012, 0.012), (0, -l / 2 - 0.025, z - 0.25))


def nightstand(a):
    # Deco walnut nightstand with a rounded front, chrome bands and a shelf.
    w, d, h = 0.5, 0.38, 0.6
    _stepped(a, w * 0.8, d * 0.7, 0.0, ((0.0, 0.05),), "metal_black")
    _round_case(a, w, d, h - 0.05, 0.05, "wood_walnut")
    _bands(a, w, d, (0.12, h - 0.04), "chrome", r=0.005)
    a.box("wood_walnut", (0.22, 0.01, 0.14), (0, -d / 2 - 0.004, h - 0.14), bevel=0.003)
    a.box("chrome", (0.1, 0.016, 0.012), (0, -d / 2 - 0.014, h - 0.14))
    a.add(cylinder(0.05, 0.012, (0.1, 0.05, h + 0.006), segments=16), "chrome")
    a.add(sphere(0.06, (0.1, 0.05, h + 0.16), segments=14, rings=9), "lampshade")
    a.add(cylinder(0.008, 0.1, (0.1, 0.05, h + 0.06), segments=8), "chrome")


def wardrobe(a):
    # Shabby-chic armoire in chalk white: mirror door, carved crest and glass knobs.
    w, d, h = 1.3, 0.58, 2.0
    leg_set(a, "chalk_white", w, d, 0.12, style="turned", inset=0.04, thick=0.06)
    a.box("chalk_white", (w, d, h - 0.3), (0, 0, 0.12 + (h - 0.3) / 2), bevel=0.008)
    a.box("chalk_white", (w + 0.06, d + 0.04, 0.05), (0, -0.01, h - 0.155), bevel=0.01)
    crest = [(-0.5, 0.0), (0.5, 0.0)] + [(0.5 * math.cos(math.pi * k / 12), 0.04 + 0.12 * math.sin(math.pi * k / 12)) for k in range(13)]
    a.add(prism(crest, 0.04, at=(0, -d / 2 + 0.03, h - 0.13), axis="Y"), "chalk_white")
    for sx in (-1, 1):
        a.box("chalk_white", (w / 2 - 0.04, 0.02, h - 0.46), (sx * (w / 4), -d / 2 - 0.008, 0.2 + (h - 0.46) / 2), bevel=0.005)
        a.add(sphere(0.02, (sx * 0.06, -d / 2 - 0.03, 1.0), segments=10, rings=6), "glass")
    a.box("mirror", (w / 2 - 0.18, 0.006, h - 0.62), (-w / 4, -d / 2 - 0.02, 0.28 + (h - 0.62) / 2))
    a.box("faded_rose", (w / 2 - 0.18, 0.006, h - 0.62), (w / 4, -d / 2 - 0.02, 0.28 + (h - 0.62) / 2))


def dresser(a):
    # Dressing table with a triple mirror, painted chalk white, with a faded rose stool cushion on top.
    w, d, h = 1.1, 0.46, 0.76
    cabinet(a, w, d, h, body="chalk_white", front="chalk_white", columns=(("drawer", "drawer", "drawer"), ("drawer",), ("drawer", "drawer", "drawer")),
            leg_h=0.16, legs="turned", leg_mat="chalk_white", handle="knob", handle_mat="glass", top_t=0.03)
    for x, wid, rot in ((0.0, 0.42, 0.0), (-0.36, 0.28, 0.4), (0.36, 0.28, -0.4)):
        hh = 0.62 if x == 0 else 0.5
        a.box("chalk_white", (wid, 0.03, hh), (x, 0.16 + abs(x) * 0.1, h + hh / 2 + 0.02), rot=(0, 0, rot), bevel=0.006)
        a.box("mirror", (wid - 0.05, 0.006, hh - 0.05), (x, 0.14 + abs(x) * 0.1, h + hh / 2 + 0.02), rot=(0, 0, rot))
    a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.035, 0.05), (0.02, 0.08), (0.008, 0.1), (0.012, 0.12)], at=(0.3, -0.1, h), segments=14), "glass")
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.06, 0.02), (0.0, 0.025)], at=(-0.3, -0.1, h), segments=14), "faded_rose")


def desk(a):
    # Painted lady's writing desk: tapered legs, a small gallery of drawers and an inkwell.
    w, d, h = 1.1, 0.56, 0.76
    leg_set(a, "chalk_white", w, d, h - 0.03, style="tapered", inset=0.03, thick=0.045)
    a.box("chalk_white", (w - 0.04, d - 0.04, 0.1), (0, 0, h - 0.08), bevel=0.004)
    a.box("chalk_white", (w + 0.02, d + 0.02, 0.03), (0, 0, h - 0.015), bevel=0.006)
    a.box("leather_tan", (w * 0.6, d * 0.5, 0.004), (0, -0.05, h + 0.002))
    for sx in (-1, 1):
        a.box("chalk_white", (0.3, 0.012, 0.07), (sx * 0.27, -d / 2 + 0.014, h - 0.08), bevel=0.003)
        a.add(sphere(0.014, (sx * 0.27, -d / 2 - 0.004, h - 0.08), segments=8, rings=5), "glass")
    a.box("chalk_white", (w - 0.1, 0.18, 0.22), (0, d / 2 - 0.1, h + 0.11), bevel=0.005)
    for k in range(4):
        a.box("faded_rose", (0.2, 0.01, 0.08), (-0.36 + 0.24 * k, d / 2 - 0.195, h + 0.06), bevel=0.002)
        a.add(sphere(0.01, (-0.36 + 0.24 * k, d / 2 - 0.205, h + 0.06), segments=6, rings=4), "brass")
    a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.03, 0.04), (0.01, 0.05), (0.0, 0.05)], at=(0.3, -0.05, h), segments=12), "glass")
    a.add(tube([(0.3, -0.05, h + 0.05), (0.34, -0.05, h + 0.2)], 0.004, 4), "cream")


def desk_chair(a):
    # 1930s tubular chrome cantilever chair with a tan leather seat and back.
    for sx in (-1, 1):
        x = sx * 0.22
        a.add(tube([(x, 0.22, 0.0), (x, -0.25, 0.0), (x, -0.28, 0.04), (x, -0.24, 0.44), (x, 0.18, 0.45), (x, 0.22, 0.85)], 0.012, 8), "chrome")
    a.add(cylinder(0.012, 0.44, (0, 0.22, 0.0), segments=8, axis="X"), "chrome")
    a.add(cushion((0.46, 0.44, 0.06), (0, -0.04, 0.47), round_=0.02, crown=0.2), "leather_tan")
    a.add(cushion((0.46, 0.05, 0.3), (0, 0.2, 0.72), round_=0.02, crown=0.2, rot=(-0.12, 0, 0)), "leather_tan")


MORE = {
    "sofa": [(sofa, "Channel-back deco sofa", "Mustard velvet channel-back sofa on a stepped black plinth."),
             (("v1", {"faded_rose": "dusty_blue"}), "Camelback sofa, blue", "The camelback sofa in dusty blue.")],
    "armchair": [(armchair, "Linen wingback", "Cream linen wingback with turned legs and a rose cushion."),
                 (("v1", {"leather_tan": "deco_green"}), "Deco club chair, green", "The club chair in green leather.")],
    "coffee_table": [(coffee_table, "Steamer trunk table", "Tan leather steamer trunk with walnut slats and brass corners."),
                     (("v1", {"wood_walnut": "oak"}), "Racetrack table, limed oak", "The racetrack table in pale limed oak.")],
    "side_table": [(side_table, "Chrome hoop table", "Two round glass shelves on chrome hoops."),
                   (("v1", {"chalk_white": "faded_rose"}), "Lace table, rose", "The lace table painted faded rose.")],
    "tv_unit": [(tv_unit, "Painted low cabinet", "Chalk-white cabinet with glass knobs and a vase of roses."),
                (("v1", {"wood_walnut": "oak"}), "Radiogram, limed oak", "The radiogram in pale limed oak.")],
    "bookshelf": [(bookshelf, "Barrister bookcase", "Stacked glass-front sections in dark oak."),
                  (("v1", {"wood_walnut": "chalk_white"}), "Waterfall bookcase, white", "The waterfall bookcase painted white.")],
    "floor_lamp": [(floor_lamp, "Pleated column lamp", "Turned white column with a pleated rose shade."),
                   (("v1", {"chrome": "brass", "metal_black": "wood_walnut"}), "Torchère, brass", "The torchère in brass on walnut.")],
    "table_lamp": [(table_lamp, "Chrome globe lamp", "Frosted globe on a stepped chrome base."),
                   (("v1", {"deco_green": "dusty_blue", "mustard": "faded_rose"}), "Leaded lamp, blue", "The leaded glass lamp in blue and rose.")],
    "rug": [(rug_, "Cabbage-rose rug", "Cream rug with faded roses and a sage border."),
            (("v1", {"cream": "deco_green", "deco_green": "cream"}), "Deco fan rug, green", "The deco fan rug on deep green.")],
    "wall_art": [(wall_art, "Deco sunrise poster", "Gold-framed poster of a sunrise over stepped hills."),
                 (("v1", {"gold": "chrome"}), "Sunburst mirror, silver", "The sunburst mirror in silver.")],
    "plant": [(plant, "Fern on iron stand", "Trailing fern on a black wrought iron tripod."),
              (("v1", {"chalk_white": "wood_walnut", "deco_green": "faded_rose"}), "Column plant, walnut", "The plant on a walnut column in a rose urn.")],
    "dining_table": [(dining_table, "Deco oval table", "Walnut racetrack table on a stepped pedestal."),
                     (("v1", {"chalk_white": "wood_walnut"}), "Pedestal table, walnut", "The pedestal table in walnut.")],
    "dining_chair": [(dining_chair, "Medallion chair", "Chalk-white medallion chair with a rose seat."),
                     (("v1", {"metal_black": "wood_walnut"}), "Bentwood chair, natural", "The bentwood chair in natural walnut.")],
    "sideboard": [(sideboard, "Painted buffet with plates", "Chalk-white buffet with a plate rack and china."),
                  (("v1", {"wood_walnut": "oak"}), "Deco sideboard, limed oak", "The deco sideboard in pale limed oak.")],
    "pendant_lamp": [(pendant_lamp, "Schoolhouse pendant", "Opal glass globe in a brass fitter."),
                     (("v1", {"chrome": "brass"}), "Tiered pendant, brass", "The tiered glass pendant on brass rods.")],
    "bed_double": [(bed_double, "Deco waterfall bed", "Walnut bed with rounded ends and chrome bands."),
                   (("v1", {"brass": "chalk_white", "faded_rose": "dusty_blue"}), "Iron bedstead, white", "The bedstead painted white with a blue quilt.")],
    "nightstand": [(nightstand, "Deco bedside", "Rounded walnut bedside with chrome bands and a globe lamp."),
                   (("v1", {"chalk_white": "sage"}), "Painted bedside, sage", "The painted bedside in sage.")],
    "wardrobe": [(wardrobe, "Painted mirror armoire", "Chalk-white armoire with a mirror door and a carved crest."),
                 (("v1", {"wood_walnut": "oak"}), "Deco wardrobe, limed oak", "The deco wardrobe in pale limed oak.")],
    "dresser": [(dresser, "Triple-mirror dressing table", "Chalk-white dressing table with a three-part mirror."),
                (("v1", {"wood_walnut": "oak"}), "Waterfall vanity, limed oak", "The waterfall vanity in pale limed oak.")],
    "desk": [(desk, "Lady's writing desk", "Painted writing desk with a gallery of rose drawers."),
             (("v1", {"wood_walnut": "oak", "deco_green": "burgundy"}), "Waterfall desk, oak", "The waterfall desk in oak with a burgundy lamp.")],
    "desk_chair": [(desk_chair, "Tubular cantilever chair", "Chrome cantilever chair with a tan leather seat."),
                   (("v1", {"deco_green": "burgundy"}), "Tank chair, burgundy", "The tank chair in burgundy.")],
}
