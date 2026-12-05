"""Style library 2: Scandinavian. Birch and oak, off-white, sage and dusty blue,
wool and sheepskin, rounded corners, tapered legs, paper lamps."""

import math

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, rng
from parts import cabinet, leg_set, shade, upholstered_seat, bed_linen
from families.style_common import item, fams, rug, framed, plant_in, paper_lantern, ceiling_cord, books

STYLE, SUFFIX = "scandinavian", "scandi"


def _sheepskin(a, x, y, z, w=0.5, d=0.7, rot=0.0):
    pts = []
    for k in range(18):
        t = 2 * math.pi * k / 18
        r = 1.0 + 0.12 * math.sin(5 * t)
        pts.append((math.cos(t) * w / 2 * r, math.sin(t) * d / 2 * r))
    a.add(prism(pts, 0.03, at=(x, y, z), axis="Z", rot=(0, 0, rot)), "sheepskin")


def sofa(a):
    # Light linen three-seater with rounded track arms on birch tapered legs, sage and blue pillows, a sheepskin.
    upholstered_seat(a, 2.1, 0.92, 0.8, seat_h=0.44, arm="track", arm_w=0.14, arm_h=0.6, back="cushions", seats=3, backs=3,
                     fabric="linen", legs="tapered", leg_mat="birch", leg_h=0.16, back_round=0.06,
                     pillows=[("sage", -0.62, 0.15), ("dusty_blue", 0.62, -0.12)])
    a.box("sheepskin", (0.5, 0.45, 0.025), (0.45, 0.25, 0.81), rot=(0.2, 0, 0.1), bevel=0.01)


def armchair(a):
    # Birch lounge chair: open frame with flat arms, a reclined back and a sheepskin over the cushions.
    for sx in (-1, 1):
        x = sx * 0.33
        a.add(tube([(x, -0.36, 0.0), (x, -0.32, 0.56)], 0.022, 8), "birch")
        a.add(tube([(x, 0.34, 0.0), (x, 0.28, 0.56)], 0.022, 8), "birch")
        a.box("birch", (0.07, 0.72, 0.03), (x, -0.02, 0.575), bevel=0.012)
        a.box("birch", (0.035, 0.6, 0.05), (x, 0.0, 0.3), bevel=0.01)
    a.box("birch", (0.62, 0.05, 0.04), (0, -0.3, 0.3), bevel=0.01)
    a.box("birch", (0.62, 0.05, 0.04), (0, 0.27, 0.3), bevel=0.01)
    a.add(cushion((0.6, 0.6, 0.12), (0, -0.02, 0.38), round_=0.05, crown=0.2), "dusty_blue")
    a.add(cushion((0.58, 0.12, 0.5), (0, 0.27, 0.66), round_=0.05, crown=0.2, rot=(-0.3, 0, 0)), "dusty_blue")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.3, 0.3, 0.32), (sx * 0.3, 0.42, 0.88)], 0.018, 8), "birch")
    a.add(cylinder(0.018, 0.62, (0, 0.42, 0.88), segments=8, axis="X"), "birch")
    a.box("sheepskin", (0.5, 0.04, 0.55), (0, 0.22, 0.68), rot=(-0.3, 0, 0), bevel=0.015)


def coffee_table(a):
    # Round birch tray-top table with a lower shelf, on four splayed tapered legs.
    a.add(cylinder(0.45, 0.025, (0, 0, 0.4), segments=40, bevel=0.006), "birch")
    a.add(torus(0.44, 0.012, at=(0, 0, 0.415), segments=40, minor_segments=5), "birch")
    a.add(cylinder(0.33, 0.018, (0, 0, 0.15), segments=36), "matte_white")
    for k in range(4):
        ang = math.pi / 4 + k * math.pi / 2
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.38, s * 0.38, 0.0), (c * 0.3, s * 0.3, 0.39)], 0.02, 8), "birch")
    a.add(lathe([(0.04, 0.0), (0.06, 0.06), (0.04, 0.12), (0.045, 0.13)], at=(0.15, 0.05, 0.4125), segments=16), "sage")
    a.box("dusty_blue", (0.24, 0.18, 0.03), (-0.12, -0.08, 0.428), rot=(0, 0, 0.3), bevel=0.003)
    a.add(cylinder(0.03, 0.06, (-0.05, 0.18, 0.443), segments=14), "matte_white")


def side_table(a):
    # Little birch stool table: round top on three straight legs with a ring.
    a.add(cylinder(0.2, 0.03, (0, 0, 0.465), segments=32, bevel=0.008), "birch")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(cylinder(0.018, 0.45, (math.cos(ang) * 0.14, math.sin(ang) * 0.14, 0.225), segments=10), "birch")
    a.add(torus(0.14, 0.008, at=(0, 0, 0.16), segments=24, minor_segments=4), "birch")
    a.add(cylinder(0.055, 0.12, (0.05, 0.0, 0.54), segments=14), "lampshade")


def tv_unit(a):
    # Birch low unit with two slatted doors and an open middle shelf, on tapered legs.
    cabinet(a, 1.6, 0.42, 0.55, body="birch", front="birch", columns=(("slats",), ("open",), ("slats",)),
            leg_h=0.16, legs="tapered", leg_mat="birch", handle="none")
    a.add(lathe([(0.05, 0.0), (0.08, 0.1), (0.05, 0.2), (0.03, 0.24)], at=(0.55, 0.05, 0.55), segments=16), "ceramic_white")
    books(a, -0.25, 0.0, 0.33, 5, ("dusty_blue", "sage", "matte_white"), h=0.16)


def bookshelf(a):
    # Leaning birch ladder shelf: five shelves narrowing towards the top, books, a plant and a basket.
    h = 1.8
    for sx in (-1, 1):
        a.add(tube([(sx * 0.4, -0.2, 0.0), (sx * 0.4, 0.15, h)], 0.02, 8), "birch")
    for k in range(5):
        z = 0.15 + k * 0.38
        dep = 0.36 - k * 0.055
        yc = -0.2 + 0.35 * (z / h) + 0.01 - dep / 2 + 0.02
        a.box("birch", (0.8, dep, 0.022), (0, yc + dep / 2 - 0.02, z), bevel=0.004)
    books(a, -0.35, -0.04, 0.161, 6, ("dusty_blue", "matte_white", "sage", "birch"), h=0.24)
    a.add(lathe([(0.0, 0.0), (0.12, 0.0), (0.13, 0.15), (0.12, 0.15), (0.11, 0.01), (0.0, 0.01)], at=(0.2, -0.05, 0.161), segments=18), "wicker")
    books(a, 0.0, 0.03, 0.541, 4, ("linen", "dusty_blue"), h=0.2)
    a.add(lathe([(0.04, 0.0), (0.05, 0.1), (0.055, 0.11)], at=(-0.2, 0.05, 0.921), segments=14), "matte_white")
    a.add(sphere(0.07, (-0.2, 0.05, 1.06), segments=10, rings=7), "leaf")
    a.add(sphere(0.05, (0.15, 0.1, 1.33), scale=(1, 1, 1.4), segments=10, rings=7), "sage")


def floor_lamp(a):
    # Birch tripod floor lamp with a white linen drum shade.
    for k in range(3):
        ang = 2 * math.pi * k / 3 + math.pi / 2
        a.add(tube([(math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.0), (0, 0, 1.2)], 0.016, 8), "birch")
    a.add(cylinder(0.012, 0.3, (0, 0, 1.33), segments=8), "brass")
    shade(a, "lampshade", 0.22, 0.2, 0.3, 1.33)


def table_lamp(a):
    # Round sage ceramic lamp with a pleated white shade.
    a.add(lathe([(0.06, 0.0), (0.1, 0.06), (0.11, 0.12), (0.07, 0.22), (0.02, 0.26)], segments=20), "sage")
    a.add(cylinder(0.008, 0.06, (0, 0, 0.29), segments=8), "brass")
    shade(a, "lampshade", 0.16, 0.1, 0.18, 0.3, style="pleated")


def rug_(a):
    # Cream wool rug with grey diamond stripes and short fringes.
    rug(a, 2.4, 1.7, "sheepskin", border="felt_grey", stripes=[("felt_grey", -0.3, -0.28), ("dusty_blue", -0.02, 0.02), ("felt_grey", 0.28, 0.3)], fringe="sheepskin")
    for k in range(7):
        x = -0.9 + k * 0.3
        a.add(prism([(0.0, -0.08), (0.09, 0.0), (0.0, 0.08), (-0.09, 0.0)], 0.003, at=(x, 0, 0.0135), axis="Z"), "felt_grey")


def wall_art(a):
    # Botanical leaf print in a slim birch frame.
    y = framed(a, 0.5, 0.7, "birch", "matte_white", frame_w=0.025)
    for k in range(7):
        z = 0.15 + k * 0.065
        for sx in (-1, 1):
            a.add(prism([(0.0, 0.0), (sx * 0.08, 0.02), (sx * 0.1, 0.05), (sx * 0.03, 0.035)], 0.004, at=(0, y, z), axis="Y"), "sage")
    a.box("leaf_dark", (0.006, 0.004, 0.48), (0, y, 0.37))


def plant(a):
    # Fiddle leaf fig in a seagrass basket.
    plant_in(a, "fiddle", "wicker", seed=52, scale=1.0, pot_shape="belly", pot_r=0.2, pot_h=0.35)


def dining_table(a):
    # Oval birch table on four splayed round legs.
    a.add(cylinder(0.9, 0.03, (0, 0, 0.735), segments=40, bevel=0.008), "birch")
    a.parts[-1][0].verts.ensure_lookup_table()
    for v in a.parts[-1][0].verts:
        v.co.y *= 0.5
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(tube([(sx * 0.62, sy * 0.3, 0.0), (sx * 0.52, sy * 0.24, 0.72)], 0.024, 10), "birch")
    a.add(cylinder(0.07, 0.025, (0.0, 0.0, 0.7625), segments=18), "ceramic_white")
    for k in range(3):
        a.add(sphere(0.03, (0.02 * k - 0.02, 0.01 * k, 0.79), segments=8, rings=6), ("rust", "flower_yellow", "leaf_light")[k])


def dining_chair(a):
    # Birch spindle chair with a curved top rail and a woven paper-cord seat.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.21, -0.22, 0.0), (sx * 0.2, -0.19, 0.45)], 0.016, 8), "birch")
        a.add(tube([(sx * 0.2, 0.22, 0.0), (sx * 0.19, 0.18, 0.45), (sx * 0.19, 0.22, 0.78)], 0.016, 8), "birch")
    a.add(prism(rounded_rect(0.44, 0.42, 0.06, 3), 0.03, at=(0, 0, 0.46), axis="Z"), "birch")
    a.add(prism(rounded_rect(0.38, 0.36, 0.04, 3), 0.02, at=(0, 0, 0.47), axis="Z"), "wicker")
    arc = [(math.sin(t) * 0.22, 0.22 + 0.04 * math.cos(t) - 0.04, 0.78) for t in [-1.2 + 2.4 * k / 10 for k in range(11)]]
    a.add(tube(arc, 0.02, 8), "birch")
    for k in range(5):
        x = -0.12 + k * 0.06
        a.add(cylinder(0.007, 0.3, (x, 0.2, 0.63), segments=6), "birch")


def sideboard(a):
    # White sideboard with a birch top and legs, four doors with round birch knobs.
    cabinet(a, 1.6, 0.45, 0.8, body="matte_white", front="matte_white", top="birch",
            columns=(("door",), ("door",), ("drawer", "drawer"), ("door",)), leg_h=0.18, legs="tapered", leg_mat="birch",
            handle="knob", handle_mat="birch")
    a.add(lathe([(0.05, 0.0), (0.08, 0.1), (0.06, 0.25), (0.03, 0.3)], at=(-0.5, 0.05, 0.8), segments=16), "dusty_blue")
    paper_lantern(a, 0.09, 0.9)
    for p in a.parts[-6:]:
        for v in p[0].verts:
            v.co.x += 0.45


def pendant_lamp(a):
    # Round paper lantern pendant on a white cord.
    ceiling_cord(a, 1.0, 0.5, canopy="matte_white", cord="matte_white")
    paper_lantern(a, 0.25, 0.27)


def bed_double(a):
    # Birch bed with a slatted headboard, crumpled linen in sage and white, a knitted throw.
    w, l = 1.6, 2.05
    leg_set(a, "birch", w, l, 0.2, style="tapered", inset=0.06, thick=0.06)
    a.box("birch", (w + 0.06, l, 0.16), (0, 0, 0.26), bevel=0.015)
    bed_linen(a, w, l, 0.54, duvet="sage", sheet="matte_white", pillows=("matte_white", "matte_white"), throw="dusty_blue", extra_pillows=("sheepskin",))
    for sx in (-1, 1):
        a.box("birch", (0.06, 0.06, 1.0), (sx * (w / 2 + 0.0), l / 2 + 0.02, 0.5), bevel=0.012)
    a.box("birch", (w, 0.05, 0.06), (0, l / 2 + 0.02, 0.97), bevel=0.012)
    for k in range(13):
        x = -w / 2 + 0.08 + k * (w - 0.16) / 12
        a.box("birch", (0.04, 0.02, 0.5), (x, l / 2 + 0.02, 0.68), bevel=0.006)


def nightstand(a):
    # Birch nightstand: a drawer over an open shelf on splayed tapered legs.
    cabinet(a, 0.45, 0.38, 0.55, body="birch", front="matte_white", columns=(("drawer", "open"),), leg_h=0.18, legs="tapered",
            leg_mat="birch", handle="knob", handle_mat="birch")
    a.add(cylinder(0.05, 0.14, (0.1, 0.0, 0.62), segments=14), "sage")
    paper_lantern(a, 0.07, 0.75)
    for p in a.parts[-6:]:
        for v in p[0].verts:
            v.co.x += 0.1


def wardrobe(a):
    # White two-door wardrobe on a birch base with round birch knobs and a birch cornice.
    cabinet(a, 1.2, 0.58, 2.0, body="matte_white", front="matte_white", top="birch", columns=(("door",), ("door",)),
            leg_h=0.14, legs="tapered", leg_mat="birch", handle="knob", handle_mat="birch")


def dresser(a):
    # White chest of four drawers with a birch top and round cut-out pulls.
    cabinet(a, 0.9, 0.45, 0.9, body="matte_white", front="matte_white", top="birch",
            columns=(("drawer", "drawer", "drawer", "drawer"),), leg_h=0.14, legs="tapered", leg_mat="birch", handle="cutout")
    a.box("birch", (0.3, 0.02, 0.4), (0.0, 0.2, 1.1), rot=(-0.1, 0, 0), bevel=0.004)
    a.box("sage", (0.24, 0.006, 0.32), (0.0, 0.185, 1.1), rot=(-0.1, 0, 0))


def desk(a):
    # Birch writing desk with a drawer and a small shelf upstand, white lamp and a mug.
    a.box("birch", (1.2, 0.6, 0.028), (0, 0, 0.736), bevel=0.006)
    leg_set(a, "birch", 1.2, 0.6, 0.722, style="tapered", inset=0.05, thick=0.05)
    a.box("matte_white", (0.5, 0.45, 0.08), (0.2, 0.0, 0.68))
    a.add(cylinder(0.012, 0.006, (0.2, -0.23, 0.68), segments=10, axis="Y"), "birch")
    a.box("birch", (1.2, 0.18, 0.02), (0, 0.21, 0.95))
    for sx in (-1, 1):
        a.box("birch", (0.02, 0.18, 0.21), (sx * 0.59, 0.21, 0.855))
    books(a, -0.5, 0.21, 0.96, 4, ("dusty_blue", "sage", "matte_white"), h=0.18)
    a.add(cylinder(0.035, 0.08, (-0.3, -0.1, 0.79), segments=14), "ceramic_white")


def desk_chair(a):
    # Bentwood-look desk chair: white shell seat on birch legs, with a seat pad.
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(tube([(sx * 0.22, sy * 0.22, 0.0), (sx * 0.17, sy * 0.17, 0.44)], 0.016, 8), "birch")
    shell = lathe([(0.0, 0.0), (0.24, 0.0), (0.25, 0.04), (0.24, 0.045), (0.0, 0.01)], segments=24)
    a.add(shell, "matte_white")
    for v in a.parts[-1][0].verts:
        v.co.z += 0.44
    back = [(0.24 * math.cos(t), 0.0 + 0.2 * math.sin(t)) for t in [math.pi * k / 14 for k in range(15)]]
    a.add(prism([(u, v + 0.55) for u, v in back] + [(-0.24, 0.55)], 0.02, at=(0, 0.21, 0.0), axis="Y", rot=(0.15, 0, 0)), "matte_white")
    a.box("matte_white", (0.4, 0.02, 0.12), (0, 0.21, 0.52), rot=(0.15, 0, 0))
    a.add(cushion((0.38, 0.36, 0.04), (0, 0, 0.48), round_=0.02, crown=0.2), "sage")


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Scandi linen sofa", "Light linen three-seater on birch legs with sage and blue pillows and a sheepskin."),
    item("armchair", armchair, "Scandi birch lounge chair", "Open birch frame lounge chair with dusty blue cushions and a sheepskin."),
    item("coffee_table", coffee_table, "Scandi round tray table", "Round birch tray-top coffee table with a white lower shelf, vase, book and candle."),
    item("side_table", side_table, "Scandi stool table", "Birch three-legged stool table with a paper candle."),
    item("tv_unit", tv_unit, "Scandi slatted TV unit", "Birch TV unit with slatted doors and an open middle shelf."),
    item("bookshelf", bookshelf, "Scandi ladder shelf", "Leaning birch ladder shelf with books, a basket and plants."),
    item("floor_lamp", floor_lamp, "Scandi tripod lamp", "Birch tripod floor lamp with a white linen drum shade."),
    item("table_lamp", table_lamp, "Scandi ceramic lamp", "Sage ceramic lamp with a pleated shade."),
    item("rug", rug_, "Scandi wool rug", "Cream wool rug with grey diamonds, a blue stripe and fringes."),
    item("wall_art", wall_art, "Scandi botanical print", "Botanical leaf print in a slim birch frame."),
    item("plant", plant, "Fiddle leaf fig", "Fiddle leaf fig in a seagrass basket."),
    item("dining_table", dining_table, "Scandi oval table", "Oval birch dining table on splayed legs with a fruit bowl."),
    item("dining_chair", dining_chair, "Scandi spindle chair", "Birch spindle-back chair with a woven cord seat."),
    item("sideboard", sideboard, "Scandi sideboard", "White sideboard with a birch top, round knobs, a blue vase and a paper lamp."),
    item("pendant_lamp", pendant_lamp, "Paper lantern pendant", "Round ribbed paper lantern on a white cord."),
    item("bed_double", bed_double, "Scandi slatted bed", "Birch bed with a slatted headboard, sage and white linen and a sheepskin pillow."),
    item("nightstand", nightstand, "Scandi nightstand", "Birch nightstand with a drawer, an open shelf and a little paper lamp."),
    item("wardrobe", wardrobe, "Scandi wardrobe", "White two-door wardrobe on birch legs with birch knobs."),
    item("dresser", dresser, "Scandi chest of drawers", "White four-drawer chest with a birch top and a framed print."),
    item("desk", desk, "Scandi writing desk", "Birch desk with a drawer, a shelf upstand, books and a mug."),
    item("desk_chair", desk_chair, "Scandi shell chair", "White shell chair on birch legs with a sage seat pad."),
])

from families.style_common import attach  # noqa: E402
from families.style_scandinavian_more import MORE  # noqa: E402

attach(FAMILIES, SUFFIX, MORE)
