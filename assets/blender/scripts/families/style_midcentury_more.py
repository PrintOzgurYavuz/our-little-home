"""Mid-century modern variants 02 and 03."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, table_top, bed_linen, bed_frame, shade, arc_wall
from families.style_common import rug, framed, plant_in, ceiling_cord, books


def sofa(a):
    # Long low tufted sofa on splayed walnut legs, slope arms, olive-teal wool.
    upholstered_seat(a, 2.3, 0.85, 0.78, seat_h=0.42, arm="slope", arm_w=0.12, arm_h=0.6, back="channel", seats=3,
                     fabric="teal", legs="splayed", leg_mat="wood_walnut", leg_h=0.18, back_d=0.16)
    a.add(cushion((0.42, 0.13, 0.4), (0.7, 0.12, 0.62), round_=0.06, crown=0.35, rot=(-0.3, 0, -0.1)), "mustard")


def armchair(a):
    # Walnut-framed easy chair with wooden arms and a mustard seat.
    upholstered_seat(a, 0.76, 0.78, 0.82, seat_h=0.42, arm="wood", arm_h=0.6, back="tight", seats=1,
                     fabric="mustard", legs="splayed", leg_mat="wood_walnut", leg_h=0.2, back_d=0.12)


def coffee_table(a):
    # Surfboard coffee table: long racetrack walnut top on splayed legs.
    leg_set(a, "wood_walnut", 1.1, 0.4, 0.38, style="splayed", inset=0.08, thick=0.04, splay=0.05)
    table_top(a, "wood_walnut", 1.4, 0.5, 0.4, t=0.03, shape="racetrack")
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.12, 0.05), (0.11, 0.05), (0.0, 0.01)], at=(0.3, 0.0, 0.4), segments=20), "burnt_orange")


def side_table(a):
    # Two-tier walnut tripod table with a brass ring.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(math.cos(ang) * 0.13, math.sin(ang) * 0.13, 0.55), (math.cos(ang) * 0.2, math.sin(ang) * 0.2, 0.0)], 0.014, 8), "wood_walnut")
    a.add(cylinder(0.24, 0.025, (0, 0, 0.56), segments=32, bevel=0.005), "wood_walnut")
    a.add(cylinder(0.18, 0.02, (0, 0, 0.25), segments=28), "wood_walnut")
    a.add(torus(0.17, 0.006, at=(0, 0, 0.25), segments=28, minor_segments=4), "brass")


def tv_unit(a):
    # Low walnut media unit with tambour-style ribbed doors and brass feet caps.
    cabinet(a, 1.8, 0.45, 0.55, body="wood_walnut", front="wood_walnut", columns=(("slats",), ("drawer", "drawer"), ("slats",)),
            leg_h=0.2, legs="splayed", leg_mat="wood_walnut", handle="none")


def bookshelf(a):
    # Wall-system shelving: walnut uprights, three shelves and a drop-front cabinet.
    w, h, d = 1.2, 1.9, 0.35
    for sx in (-1, 0, 1):
        a.box("charcoal", (0.03, 0.03, h), (sx * (w / 2 - 0.015), d / 2 - 0.015, h / 2))
    a.box("wood_walnut", (w, d, 0.4), (0, 0, 0.6), bevel=0.004)
    a.box("teal", (w / 2 - 0.02, 0.01, 0.36), (-w / 4, -d / 2 - 0.005, 0.6))
    a.box("wood_walnut", (w / 2 - 0.02, 0.01, 0.36), (w / 4, -d / 2 - 0.005, 0.6))
    for z in (1.0, 1.35, 1.7):
        a.box("wood_walnut", (w, d - 0.05, 0.025), (0, 0.025, z))
    books(a, -0.5, 0.02, 1.0125, 9, ("mustard", "teal", "burnt_orange", "cream"), h=0.26)
    a.add(lathe([(0.05, 0.0), (0.09, 0.08), (0.03, 0.22), (0.045, 0.24)], at=(0.3, 0.02, 1.3625), segments=16), "burnt_orange")
    a.add(sphere(0.07, (-0.25, 0.02, 1.43), segments=12, rings=8), "brass")
    books(a, 0.1, 0.02, 1.7125, 5, ("teal", "cream"), h=0.24)


def floor_lamp(a):
    # Three-arm brass floor lamp with cone shades.
    a.add(cylinder(0.16, 0.02, (0, 0, 0.01), segments=28), "metal_black")
    a.add(cylinder(0.012, 1.4, (0, 0, 0.72), segments=8), "brass")
    for k, (mat, ang, z) in enumerate((("mustard", 0.5, 1.2), ("teal", 2.6, 1.32), ("burnt_orange", 4.6, 1.42))):
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(0, 0, z), (c * 0.25, s * 0.25, z + 0.05)], 0.007, 6), "brass")
        a.add(lathe([(0.1, 0.0), (0.03, 0.16), (0.0, 0.17)], at=(c * 0.28, s * 0.28, z - 0.08), segments=20, cap_bottom=False), mat)
        a.add(cylinder(0.09, 0.004, (c * 0.28, s * 0.28, z - 0.075), segments=16), "lamp_glow")


def table_lamp(a):
    # Teak gourd lamp with a cream cone shade.
    a.add(lathe([(0.0, 0.0), (0.07, 0.0), (0.1, 0.08), (0.06, 0.16), (0.08, 0.22), (0.02, 0.3)], segments=24), "teak")
    a.add(cylinder(0.006, 0.06, (0, 0, 0.33), segments=6), "brass")
    shade(a, "lampshade", 0.16, 0.08, 0.18, 0.32, style="drum")


def rug_(a):
    # Abstract mustard and teal blob rug on cream.
    rug(a, 2.4, 1.7, "cream", border="wood_walnut")
    for x, y, r, mat in ((-0.5, 0.2, 0.35, "mustard"), (0.3, -0.25, 0.3, "teal"), (0.6, 0.35, 0.18, "burnt_orange"), (-0.1, -0.35, 0.15, "wood_walnut")):
        pts = [(math.cos(2 * math.pi * k / 18) * r * (1 + 0.15 * math.sin(3 * k)), math.sin(2 * math.pi * k / 18) * r * 0.8) for k in range(18)]
        a.add(prism(pts, 0.003, at=(x, y, 0.0135), axis="Z"), mat)


def wall_art(a):
    # Starburst wall clock in walnut and brass.
    z = 0.4
    a.add(cylinder(0.1, 0.03, (0, 0, z), segments=28, axis="Y"), "wood_walnut")
    a.add(cylinder(0.085, 0.004, (0, -0.017, z), segments=28, axis="Y"), "cream")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        L = 0.38 if k % 2 == 0 else 0.28
        a.add(tube([(math.cos(ang) * 0.1, 0.0, z + math.sin(ang) * 0.1), (math.cos(ang) * L, 0.0, z + math.sin(ang) * L)], 0.006, 4), "brass")
        a.add(sphere(0.022 if k % 2 == 0 else 0.016, (math.cos(ang) * L, 0.0, z + math.sin(ang) * L), segments=8, rings=5), "wood_walnut")
    a.add(tube([(0, -0.022, z), (0.0, -0.022, z + 0.06)], 0.003, 3), "charcoal")
    a.add(tube([(0, -0.022, z), (0.045, -0.022, z - 0.02)], 0.003, 3), "charcoal")


def plant(a):
    # Fiddle leaf fig in a walnut-legged planter.
    leg_set(a, "wood_walnut", 0.3, 0.3, 0.25, style="splayed", inset=0.05, thick=0.03, splay=0.03)
    import bmesh
    from mathutils import Vector
    start = len(a.parts)
    plant_in(a, "fiddle", "ceramic_white", seed=91, scale=0.95, pot_shape="cylinder", pot_r=0.16, pot_h=0.26)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0, 0, 0.24)), verts=bm.verts)


def dining_table(a):
    # Round walnut pedestal table with a star base.
    for k in range(4):
        ang = 2 * math.pi * k / 4 + math.pi / 4
        a.add(tube([(0, 0, 0.08), (math.cos(ang) * 0.4, math.sin(ang) * 0.4, 0.02)], 0.03, 6), "wood_walnut")
    a.add(cylinder(0.06, 0.68, (0, 0, 0.4), segments=14), "wood_walnut")
    table_top(a, "wood_walnut", 1.15, 1.15, 0.75, t=0.03, shape="round", segments=48)


def dining_chair(a):
    # Wire-frame chair with a teal seat pad on hairpin-like legs.
    leg_set(a, "metal_black", 0.46, 0.46, 0.44, style="hairpin", inset=0.05)
    a.add(arc_wall(0.25, 0.23, 0.44, 0.8, -0.1, math.pi + 0.1, segments=16, top_round=False), "metal_black")
    a.add(cylinder(0.24, 0.02, (0, 0.02, 0.45), segments=24), "metal_black")
    a.add(cushion((0.4, 0.38, 0.05), (0, 0.0, 0.48), round_=0.02, crown=0.2), "teal")


def sideboard(a):
    # Teak credenza with mustard sliding doors and brass pulls.
    cabinet(a, 1.8, 0.45, 0.72, body="teak", front="mustard", top="teak", columns=(("door",), ("door",), ("door",)),
            leg_h=0.22, legs="splayed", leg_mat="teak", handle="bar", handle_mat="brass")


def pendant_lamp(a):
    # Brass saucer pendant with a white diffuser.
    ceiling_cord(a, 1.0, 0.32, canopy="brass", cord="charcoal")
    a.add(lathe([(0.02, 0.0), (0.2, -0.04), (0.3, -0.1), (0.3, -0.12), (0.0, -0.06)], at=(0, 0, 0.33), segments=32), "brass")
    a.add(sphere(0.12, (0, 0, 0.22), scale=(1, 1, 0.4), segments=16, rings=8), "lamp_glow")


def bed_double(a):
    # Teak bed with a cane-free panel headboard and built-in side tables.
    w, l = 1.6, 2.05
    bed_frame(a, w, l, 0.5, frame_mat="teak", rail_h=0.2, leg_h=0.16, legs="splayed")
    bed_linen(a, w, l, 0.5, duvet="burnt_orange", sheet="cream", pillows=("cream", "cream"), throw="teal")
    a.box("teak", (w + 0.9, 0.06, 0.55), (0, l / 2 + 0.03, 0.62), bevel=0.01)
    for sx in (-1, 1):
        a.box("teak", (0.42, 0.38, 0.12), (sx * (w / 2 + 0.24), l / 2 - 0.19, 0.42), bevel=0.006)


def nightstand(a):
    # Walnut bedside with an open niche and a drawer on splayed legs.
    cabinet(a, 0.5, 0.4, 0.55, body="wood_walnut", front="wood_walnut", columns=(("drawer", "open"),),
            leg_h=0.2, legs="splayed", leg_mat="wood_walnut", handle="bar", handle_mat="brass")


def wardrobe(a):
    # Walnut wardrobe with teal panel doors and brass bar pulls.
    cabinet(a, 1.2, 0.6, 1.95, body="wood_walnut", front="teal", columns=(("door", "drawer"), ("door", "drawer")),
            leg_h=0.16, legs="splayed", leg_mat="wood_walnut", handle="bar", handle_mat="brass")


def dresser(a):
    # Long low nine-drawer teak dresser with brass pulls.
    cabinet(a, 1.6, 0.47, 0.78, body="teak", front="teak", columns=(("drawer", "drawer", "drawer"),) * 3,
            leg_h=0.18, legs="splayed", leg_mat="teak", handle="bar", handle_mat="brass")
    a.add(lathe([(0.05, 0.0), (0.08, 0.1), (0.03, 0.22), (0.04, 0.24)], at=(-0.5, 0.0, 0.78), segments=14), "teal")


def desk(a):
    # Walnut writing desk with a floating drawer box and hairpin legs.
    leg_set(a, "metal_black", 1.2, 0.6, 0.72, style="hairpin", inset=0.06)
    table_top(a, "wood_walnut", 1.25, 0.6, 0.75, t=0.03, shape="soft")
    a.box("wood_walnut", (0.5, 0.45, 0.1), (0.3, 0.0, 0.67), bevel=0.006)
    a.box("brass", (0.12, 0.01, 0.012), (0.3, -0.23, 0.67))
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.03, 0.02), (0.01, 0.3)], at=(-0.45, 0.15, 0.75), segments=12), "brass")
    a.add(lathe([(0.0, 0.0), (0.12, -0.08), (0.0, -0.02)], at=(-0.45, 0.15, 1.1), segments=16), "mustard")


def desk_chair(a):
    # Walnut ply shell swivel chair on a four-star aluminium base.
    for k in range(4):
        ang = 2 * math.pi * k / 4 + math.pi / 4
        a.add(tube([(0, 0, 0.1), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.04)], 0.016, 6), "chrome")
    a.add(cylinder(0.025, 0.3, (0, 0, 0.25), segments=10), "chrome")
    a.add(cylinder(0.24, 0.03, (0, 0, 0.43), segments=24, bevel=0.01), "wood_walnut")
    a.add(cylinder(0.22, 0.04, (0, 0, 0.465), segments=24, bevel=0.015), "leather_tan")
    a.add(arc_wall(0.26, 0.24, 0.45, 0.82, -0.2, math.pi + 0.2, segments=18), "wood_walnut")


MORE = {
    "sofa": [(sofa, "Channel back sofa", "Long teal sofa with a channel back on splayed walnut legs."),
             (("v1", {"mustard": "teal", "teal": "mustard"}), "Mid-century sofa, teal", "The sofa with teal and mustard swapped.")],
    "armchair": [(armchair, "Walnut easy chair", "Walnut easy chair with wooden arms and a mustard seat."),
                 (("v1", {"leather_dark": "leather_tan"}), "Lounge chair, tan leather", "The lounge chair in tan leather.")],
    "coffee_table": [(coffee_table, "Surfboard table", "Long racetrack walnut table on splayed legs."),
                     (("v2", {"wood_walnut": "teak"}), "Surfboard table, teak", "The surfboard table in teak.")],
    "side_table": [(side_table, "Two-tier tripod table", "Two walnut tiers on a tripod with a brass ring."),
                   (("v1", {"teal": "burnt_orange"}), "Mid-century side table, orange", "The side table with an orange top.")],
    "tv_unit": [(tv_unit, "Ribbed media unit", "Low walnut unit with ribbed doors."),
                (("v1", {"teal": "mustard"}), "Mid-century TV unit, mustard", "The TV unit with mustard doors.")],
    "bookshelf": [(bookshelf, "Wall system shelving", "Walnut wall system with a cabinet, shelves and books."),
                  (("v2", {"teal": "burnt_orange"}), "Wall system, orange", "The wall system with an orange door.")],
    "floor_lamp": [(floor_lamp, "Three cone floor lamp", "Brass floor lamp with three coloured cones."),
                   (("v1", {"teal": "mustard", "burnt_orange": "teal"}), "Mid-century lamp, recoloured", "The floor lamp in other colours.")],
    "table_lamp": [(table_lamp, "Teak gourd lamp", "Teak gourd lamp with a cream shade."),
                   (("v1", {"burnt_orange": "teal"}), "Mid-century table lamp, teal", "The ceramic lamp in teal.")],
    "rug": [(rug_, "Abstract blob rug", "Cream rug with mustard, teal and orange shapes."),
            (("v1", {"cream": "teal", "teal": "cream"}), "Mid-century rug, teal", "The geometric rug on teal.")],
    "wall_art": [(wall_art, "Starburst clock", "Walnut and brass starburst wall clock."),
                 (("v1", {"mustard": "teal", "teal": "burnt_orange"}), "Mid-century print, recoloured", "The abstract print in other colours.")],
    "plant": [(plant, "Fiddle fig on legs", "Fiddle leaf fig in a planter on walnut legs."),
              (("v2", {"ceramic_white": "mustard"}), "Fiddle fig, mustard pot", "Fiddle leaf fig in a mustard planter.")],
    "dining_table": [(dining_table, "Round star-base table", "Round walnut table on a four-star pedestal."),
                     (("v1", {"teal": "mustard", "wood_walnut": "teak"}), "Mid-century dining table, teak", "The dining table in teak.")],
    "dining_chair": [(dining_chair, "Wire chair", "Black wire shell chair with a teal pad."),
                     (("v1", {"mustard": "teal"}), "Mid-century chair, teal", "The dining chair with a teal seat.")],
    "sideboard": [(sideboard, "Teak credenza", "Teak credenza with mustard doors and brass pulls."),
                  (("v2", {"mustard": "teal"}), "Teak credenza, teal", "Teak credenza with teal doors.")],
    "pendant_lamp": [(pendant_lamp, "Brass saucer pendant", "Brass saucer pendant with a white diffuser."),
                     (("v1", {"brass": "metal_black"}), "Sputnik pendant, black", "The sputnik pendant in black.")],
    "bed_double": [(bed_double, "Teak panel bed", "Teak bed with a wide panel headboard and side tables."),
                   (("v1", {"teal": "mustard", "burnt_orange": "teal"}), "Mid-century bed, recoloured", "The bed with other bedding.")],
    "nightstand": [(nightstand, "Walnut niche bedside", "Walnut bedside with a drawer and an open niche."),
                   (("v2", {"wood_walnut": "teak"}), "Niche bedside, teak", "The niche bedside in teak.")],
    "wardrobe": [(wardrobe, "Teal door wardrobe", "Walnut wardrobe with teal doors."),
                 (("v2", {"teal": "mustard"}), "Wardrobe, mustard doors", "Walnut wardrobe with mustard doors.")],
    "dresser": [(dresser, "Nine-drawer dresser", "Long low teak dresser with brass pulls."),
                (("v1", {"teal": "burnt_orange"}), "Mid-century dresser, orange", "The dresser with orange accents.")],
    "desk": [(desk, "Hairpin desk", "Walnut desk on hairpin legs with a drawer box and lamp."),
             (("v1", {"mustard": "teal", "teal": "mustard"}), "Mid-century desk, recoloured", "The desk with swapped accents.")],
    "desk_chair": [(desk_chair, "Ply shell swivel chair", "Walnut shell on a four-star base with a tan pad."),
                   (("v1", {"teal": "mustard"}), "Mid-century task chair, mustard", "The task chair in mustard.")],
}
