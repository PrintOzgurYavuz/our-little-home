"""Scandinavian variants 02 and 03."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, table_top, bed_linen, bed_frame, shade, turned_leg
from families.style_common import rug, framed, plant_in, paper_lantern, ceiling_cord, books


def sofa(a):
    # Oak-framed daybed sofa with loose cushions and a sheepskin.
    upholstered_seat(a, 2.0, 0.85, 0.8, seat_h=0.42, arm="wood", arm_h=0.6, back="cushions", seats=2, backs=2,
                     fabric="dusty_blue", legs="tapered", leg_mat="oak", leg_h=0.16, back_d=0.14)
    a.box("sheepskin", (0.5, 0.45, 0.04), (0.55, -0.12, 0.53), bevel=0.02, rot=(0, 0, 0.2))


def armchair(a):
    # Low oak lounge chair with a sage seat and back cushion, slatted back.
    leg_set(a, "oak", 0.66, 0.7, 0.36, style="splayed", inset=0.06, thick=0.04, splay=0.03)
    a.box("oak", (0.66, 0.7, 0.04), (0, 0, 0.36), bevel=0.008)
    for k in range(5):
        a.box("oak", (0.06, 0.03, 0.42), (-0.24 + k * 0.12, 0.34, 0.6), rot=(-0.2, 0, 0), bevel=0.006)
    a.add(cushion((0.6, 0.6, 0.12), (0, -0.03, 0.44), round_=0.05, crown=0.2), "sage")
    a.add(cushion((0.56, 0.12, 0.38), (0, 0.26, 0.66), round_=0.05, crown=0.2, rot=(-0.2, 0, 0)), "sage")


def coffee_table(a):
    # Oval oak table with a lower white shelf.
    leg_set(a, "oak", 1.0, 0.5, 0.42, style="tapered", inset=0.08, thick=0.045)
    table_top(a, "oak", 1.15, 0.62, 0.44, t=0.03, shape="oval", segments=40)
    table_top(a, "matte_white", 0.95, 0.45, 0.16, t=0.02, shape="oval", segments=32)
    books(a, -0.2, 0.0, 0.44, 2, ("dusty_blue", "sage"), h=0.22, t=0.035)


def side_table(a):
    # Tray-top stool table: white round tray on three birch legs.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(math.cos(ang) * 0.14, math.sin(ang) * 0.14, 0.5), (math.cos(ang) * 0.18, math.sin(ang) * 0.18, 0.0)], 0.018, 8), "birch")
    a.add(lathe([(0.0, 0.0), (0.22, 0.0), (0.22, 0.04), (0.205, 0.04), (0.205, 0.012), (0.0, 0.012)], at=(0, 0, 0.5), segments=32), "matte_white")


def tv_unit(a):
    # Wall-hung style white unit on oak legs with slatted doors.
    cabinet(a, 1.6, 0.4, 0.55, body="matte_white", front="oak", columns=(("slats",), ("open",), ("slats",)),
            leg_h=0.2, legs="tapered", leg_mat="oak", handle="none")


def bookshelf(a):
    # Leaning ladder shelf in birch with books and plants.
    w, h = 0.7, 1.8
    for sx in (-1, 1):
        a.add(tube([(sx * w / 2, -0.25, 0.0), (sx * w / 2, 0.18, h)], 0.022, 8), "birch")
    for k in range(5):
        z = 0.15 + k * 0.38
        y = -0.25 + 0.43 * z / h
        depth = 0.42 - 0.07 * k
        a.box("birch", (w, depth, 0.02), (0, y + depth / 2 - 0.06, z))
    books(a, -0.25, -0.02, 0.16, 5, ("dusty_blue", "sage", "linen"), h=0.26)
    a.add(lathe([(0.05, 0.0), (0.07, 0.1), (0.06, 0.12)], at=(0.15, 0.1, 0.92), segments=14), "ceramic_white")
    a.add(sphere(0.09, (0.15, 0.1, 1.09), segments=10, rings=7), "leaf")


def floor_lamp(a):
    # Tripod birch floor lamp with a big linen drum shade.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 1.15), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.0)], 0.016, 8), "birch")
    a.add(cylinder(0.008, 0.2, (0, 0, 1.25), segments=6), "brass")
    shade(a, "lampshade", 0.24, 0.24, 0.3, 1.2, style="drum")


def table_lamp(a):
    # White ceramic mushroom lamp.
    a.add(lathe([(0.0, 0.0), (0.09, 0.0), (0.06, 0.03), (0.035, 0.05), (0.03, 0.25)], segments=24), "ceramic_white")
    a.add(lathe([(0.0, 0.25), (0.17, 0.26), (0.16, 0.3), (0.1, 0.36), (0.0, 0.38)], segments=28), "ceramic_white")
    a.add(cylinder(0.15, 0.004, (0, 0, 0.255), segments=24), "lamp_glow")


def rug_(a):
    # Off-white wool rug with sage and dusty blue stripes near one end.
    rug(a, 2.4, 1.7, "rug_wool", stripes=(("sage", 0.28, 0.32), ("dusty_blue", 0.35, 0.38)), fringe="rug_wool")


def wall_art(a):
    # Three small birch-framed botanical prints in a row.
    for k in range(3):
        x = -0.3 + k * 0.3
        a.box("birch", (0.24, 0.025, 0.32), (x, 0, 0.16), bevel=0.003)
        a.box("matte_white", (0.2, 0.004, 0.28), (x, -0.014, 0.16))
        for j in range(5):
            a.add(sphere(0.02, (x + 0.03 * math.sin(j * 1.3), -0.018, 0.08 + j * 0.035), scale=(1.4, 0.2, 0.7), segments=6, rings=4), ("sage", "leaf_dark")[j % 2])
        a.add(cylinder(0.002, 0.18, (x, -0.017, 0.16), segments=4), "leaf_dark")


def plant(a):
    # Olive tree in a white ceramic pot.
    plant_in(a, "olive", "ceramic_white", seed=81, scale=1.0, pot_shape="belly", pot_r=0.18, pot_h=0.3)


def dining_table(a):
    # Round birch table on four splayed legs.
    leg_set(a, "birch", 0.75, 0.75, 0.72, style="splayed", inset=0.08, thick=0.05, splay=0.05)
    table_top(a, "birch", 1.2, 1.2, 0.75, t=0.03, shape="round", segments=48)
    a.add(lathe([(0.04, 0.0), (0.06, 0.08), (0.03, 0.2), (0.04, 0.22)], at=(0, 0, 0.75), segments=16), "ceramic_white")


def dining_chair(a):
    # Oak chair with a curved back rail and a woven paper cord seat.
    leg_set(a, "oak", 0.46, 0.46, 0.44, style="tapered", inset=0.03, thick=0.04)
    a.box("oak", (0.46, 0.46, 0.03), (0, 0, 0.445))
    a.box("wicker", (0.4, 0.4, 0.012), (0, 0, 0.462))
    for sx in (-1, 1):
        a.add(cylinder(0.016, 0.38, (sx * 0.2, 0.2, 0.65), segments=8), "oak")
    a.box("oak", (0.46, 0.04, 0.09), (0, 0.21, 0.8), bevel=0.012)


def sideboard(a):
    # White sideboard with oak drawers and round wooden knobs.
    cabinet(a, 1.5, 0.45, 0.8, body="matte_white", front="matte_white", top="oak",
            columns=(("door",), ("drawer", "drawer", "drawer"), ("door",)),
            leg_h=0.18, legs="tapered", leg_mat="oak", handle="knob", handle_mat="oak")


def pendant_lamp(a):
    # Woven wicker dome pendant.
    ceiling_cord(a, 1.0, 0.42, canopy="matte_white", cord="linen")
    shade(a, "wicker", 0.26, 0.0, 0.24, 0.18, style="dome", segments=28)
    for k in range(4):
        a.add(torus(0.26 * math.cos(math.pi / 2 * (k + 0.5) / 4) + 0.004, 0.005, at=(0, 0, 0.18 + 0.24 * math.sin(math.pi / 2 * (k + 0.5) / 4)), segments=24, minor_segments=3), "wood_mid")


def bed_double(a):
    # Oak bed with a spindle headboard and dusty blue bedding.
    w, l = 1.6, 2.05
    bed_frame(a, w, l, 0.5, frame_mat="oak", rail_h=0.2, leg_h=0.15, legs="tapered")
    bed_linen(a, w, l, 0.5, duvet="dusty_blue", sheet="matte_white", pillows=("matte_white", "sage"), throw="sheepskin")
    for sx in (-1, 1):
        a.add(cylinder(0.03, 1.05, (sx * (w / 2 + 0.01), l / 2, 0.525), segments=10), "oak")
    a.box("oak", (w + 0.08, 0.05, 0.06), (0, l / 2, 1.02), bevel=0.01)
    for k in range(13):
        a.add(cylinder(0.011, 0.5, (-w / 2 + 0.1 + k * (w - 0.2) / 12, l / 2, 0.74), segments=6), "oak")


def nightstand(a):
    # Round birch bedside on three legs with a small drawer.
    for k in range(3):
        ang = 2 * math.pi * k / 3 + math.pi / 2
        a.add(tube([(math.cos(ang) * 0.15, math.sin(ang) * 0.15, 0.35), (math.cos(ang) * 0.18, math.sin(ang) * 0.18, 0.0)], 0.016, 8), "birch")
    a.add(cylinder(0.22, 0.18, (0, 0, 0.44), segments=28, bevel=0.01), "matte_white")
    a.add(cylinder(0.23, 0.025, (0, 0, 0.5425), segments=28, bevel=0.006), "birch")
    a.box("birch", (0.08, 0.02, 0.02), (0, -0.225, 0.44))


def wardrobe(a):
    # Birch wardrobe with rounded wooden pulls and a white base drawer.
    cabinet(a, 1.2, 0.6, 2.0, body="birch", front="birch", columns=(("door", "drawer"), ("door", "drawer")),
            leg_h=0.12, legs="tapered", leg_mat="birch", handle="knob", handle_mat="wood_mid")


def dresser(a):
    # Sage painted chest with oak top and round knobs.
    cabinet(a, 0.9, 0.46, 0.9, body="sage", front="sage", top="oak", columns=(("drawer", "drawer", "drawer", "drawer"),),
            leg_h=0.12, legs="tapered", leg_mat="oak", handle="knob", handle_mat="oak")
    a.add(lathe([(0.05, 0.0), (0.07, 0.1), (0.04, 0.18)], at=(0.25, 0.0, 0.9), segments=14), "ceramic_white")


def desk(a):
    # White desk with an oak top and a small shelf hutch.
    leg_set(a, "oak", 1.1, 0.55, 0.72, style="tapered", inset=0.05, thick=0.04)
    a.box("matte_white", (1.0, 0.5, 0.1), (0, 0, 0.67))
    table_top(a, "oak", 1.15, 0.58, 0.75, t=0.03, shape="soft")
    a.box("oak", (1.15, 0.2, 0.02), (0, 0.19, 1.05))
    for sx in (-1, 1):
        a.box("oak", (0.02, 0.2, 0.3), (sx * 0.565, 0.19, 0.9))
    books(a, -0.4, 0.19, 1.06, 4, ("dusty_blue", "sage", "linen"), h=0.2, t=0.03)


def desk_chair(a):
    # Moulded white shell chair on oak dowel legs.
    from parts import arc_wall
    leg_set(a, "oak", 0.46, 0.46, 0.42, style="splayed", inset=0.05, thick=0.035, splay=0.04)
    a.add(cushion((0.46, 0.44, 0.05), (0, 0, 0.45), round_=0.02, crown=0.15), "matte_white")
    a.add(arc_wall(0.25, 0.23, 0.46, 0.78, -0.2, math.pi + 0.2, segments=18), "matte_white")


MORE = {
    "sofa": [(sofa, "Oak frame sofa", "Dusty blue two-seater in an oak frame with a sheepskin."),
             (("v1", {"sage": "dusty_blue", "linen": "felt_grey"}), "Scandi sofa, blue grey", "The Scandinavian sofa in blue and grey.")],
    "armchair": [(armchair, "Oak lounge chair", "Low oak lounge chair with sage cushions."),
                 (("v1", {"dusty_blue": "sage"}), "Scandi armchair, sage", "The armchair in sage.")],
    "coffee_table": [(coffee_table, "Oval oak table", "Oval oak table with a white shelf."),
                     (("v1", {"birch": "oak", "matte_white": "sage"}), "Scandi coffee table, oak", "The coffee table in oak and sage.")],
    "side_table": [(side_table, "Tray stool table", "White tray top on three birch legs."),
                   (("v2", {"matte_white": "sage"}), "Tray stool table, sage", "Sage tray top on three birch legs.")],
    "tv_unit": [(tv_unit, "Slatted TV unit", "White unit on oak legs with slatted oak doors."),
                (("v2", {"matte_white": "dusty_blue"}), "Slatted TV unit, blue", "Dusty blue unit with slatted oak doors.")],
    "bookshelf": [(bookshelf, "Birch ladder shelf", "Leaning birch ladder shelf with books and a plant."),
                  (("v1", {"birch": "oak", "dusty_blue": "sage"}), "Scandi bookshelf, oak", "The bookshelf in oak.")],
    "floor_lamp": [(floor_lamp, "Tripod drum lamp", "Birch tripod lamp with a linen drum shade."),
                   (("v1", {"birch": "matte_white"}), "Scandi floor lamp, white", "The floor lamp in white.")],
    "table_lamp": [(table_lamp, "Ceramic mushroom lamp", "White ceramic mushroom lamp."),
                   (("v2", {"ceramic_white": "sage"}), "Mushroom lamp, sage", "Sage ceramic mushroom lamp.")],
    "rug": [(rug_, "Striped wool rug", "Wool rug with sage and blue stripes and fringes."),
            (("v1", {"dusty_blue": "sage", "sheepskin": "rug_wool"}), "Scandi rug, sage", "The rug in sage and wool.")],
    "wall_art": [(wall_art, "Botanical trio", "Three small birch-framed botanical prints."),
                 (("v1", {"sage": "dusty_blue"}), "Scandi print, blue", "The print in dusty blue.")],
    "plant": [(plant, "Olive in white pot", "Olive tree in a white ceramic pot."),
              (("v1", {"wicker": "ceramic_white"}), "Scandi plant, white pot", "The tall plant in a white pot.")],
    "dining_table": [(dining_table, "Round birch table", "Round birch table on splayed legs."),
                     (("v1", {"birch": "oak"}), "Scandi dining table, oak", "The dining table in oak.")],
    "dining_chair": [(dining_chair, "Paper cord chair", "Oak chair with a woven seat and a back rail."),
                     (("v1", {"birch": "matte_white"}), "Scandi chair, white", "The spindle chair painted white.")],
    "sideboard": [(sideboard, "Oak top sideboard", "White sideboard with drawers and oak knobs."),
                  (("v2", {"matte_white": "sage"}), "Oak top sideboard, sage", "Sage sideboard with oak top and knobs.")],
    "pendant_lamp": [(pendant_lamp, "Wicker dome pendant", "Woven wicker dome pendant."),
                     (("v1", {"matte_white": "sage", "lampshade": "lampshade"}), "Scandi pendant, sage", "The paper pendant with a sage cap.")],
    "bed_double": [(bed_double, "Spindle bed", "Oak bed with a spindle headboard and blue bedding."),
                   (("v2", {"dusty_blue": "sage", "sage": "dusty_blue"}), "Spindle bed, sage", "The spindle bed with sage bedding.")],
    "nightstand": [(nightstand, "Round bedside", "Round white bedside on three birch legs."),
                   (("v1", {"matte_white": "dusty_blue"}), "Scandi bedside, blue", "The bedside in dusty blue.")],
    "wardrobe": [(wardrobe, "Birch knob wardrobe", "Birch wardrobe with round pulls and base drawers."),
                 (("v1", {"matte_white": "sage"}), "Scandi wardrobe, sage", "The wardrobe with sage fronts.")],
    "dresser": [(dresser, "Sage chest", "Sage painted chest with an oak top."),
                (("v2", {"sage": "dusty_blue"}), "Painted chest, blue", "Dusty blue chest with an oak top.")],
    "desk": [(desk, "Hutch desk", "White desk with an oak top and a shelf hutch."),
             (("v1", {"dusty_blue": "sage"}), "Scandi desk, sage", "The desk with sage details.")],
    "desk_chair": [(desk_chair, "Shell chair on dowels", "White moulded shell on oak dowel legs."),
                   (("v2", {"matte_white": "dusty_blue"}), "Shell chair, blue", "Dusty blue shell on oak legs.")],
}
