"""Classic and traditional variants 02 and 03. Imported at the end of style_classic."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, turned_leg, table_top, apron, bed_linen, shade, arc_wall
from families.style_common import rug, framed, plant_in, ceiling_cord, books
from families.style_classic import _panel, _crown, _bun_feet, _bail, _buttons, _drawer_case


def sofa(a):
    # Camelback settee in deco green damask on turned legs with a show-wood rail.
    upholstered_seat(a, 1.9, 0.85, 0.8, seat_h=0.45, arm="roll", arm_w=0.16, arm_h=0.68, back="tight", seats=2,
                     fabric="deco_green", legs="turned", leg_mat="mahogany", leg_h=0.16, back_d=0.18)
    hump = [(-0.79, 0.0)] + [(-0.79 + 1.58 * k / 16, 0.1 + 0.16 * math.sin(math.pi * k / 16)) for k in range(17)] + [(0.79, 0.0)]
    a.add(prism(hump, 0.16, at=(0, 0.33, 0.7), axis="Y"), "deco_green")
    a.box("mahogany", (1.9, 0.86, 0.04), (0, 0, 0.18), bevel=0.01)
    for sx in (-1, 1):
        a.add(cushion((0.38, 0.12, 0.36), (sx * 0.45, 0.15, 0.68), round_=0.06, crown=0.35, rot=(-0.3, 0, sx * 0.15)), "damask")


def armchair(a):
    # Buttoned leather club chair with rolled arms on bun feet.
    upholstered_seat(a, 0.9, 0.9, 0.8, seat_h=0.45, arm="roll", arm_w=0.2, arm_h=0.72, back="tight", seats=1,
                     fabric="leather_dark", legs="bun", leg_mat="mahogany", leg_h=0.08, back_d=0.22)
    _buttons(a, -0.2, 0.2, 0.55, 0.74, 0.45 - 0.22 - 0.006, 4, 2, "leather_dark")


def coffee_table(a):
    # Oval tufted leather ottoman table with a silver tray.
    a.add(cylinder(0.5, 0.28, (0, 0, 0.26), segments=32, bevel=0.04), "burgundy")
    import bmesh
    from mathutils import Vector
    bmesh.ops.scale(a.parts[-1][0], vec=Vector((1.0, 0.65, 1.0)), verts=a.parts[-1][0].verts)
    for i in range(5):
        for j in range(3):
            a.add(sphere(0.012, (-0.3 + i * 0.15 + (0.075 if j % 2 else 0), -0.15 + j * 0.15, 0.401), segments=6, rings=4), "burgundy")
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(turned_leg(0.12, 0.03, (sx * 0.36, sy * 0.2, 0.0)), "mahogany")
    a.add(lathe([(0.0, 0.0), (0.2, 0.0), (0.2, 0.025), (0.19, 0.025), (0.0, 0.005)], at=(0.1, 0.0, 0.4), segments=24), "chrome")


def side_table(a):
    # Square drum table: leather-topped mahogany with a drawer and brass castors.
    a.box("mahogany", (0.5, 0.5, 0.48), (0, 0, 0.3), bevel=0.006)
    a.box("deco_green", (0.44, 0.44, 0.004), (0, 0, 0.542))
    a.box("mahogany", (0.4, 0.014, 0.1), (0, -0.257, 0.46))
    _bail(a, 0, -0.264, 0.47)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.025, 0.06, (sx * 0.2, sy * 0.2, 0.03), segments=10), "brass")


def tv_unit(a):
    # Painted cream cabinet with gilt mouldings.
    w, d, h = 1.5, 0.48, 0.75
    _bun_feet(a, w, d, 0.08, "cream")
    a.box("cream", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.006)
    a.box("cream", (w + 0.04, d + 0.03, 0.03), (0, -0.01, h), bevel=0.008)
    for k in range(3):
        x = -w / 3 + k * w / 3
        _panel(a, x, -d / 2, 0.42, w / 3 - 0.05, 0.5, "cream")
        a.box("gold", (w / 3 - 0.12, 0.004, 0.006), (x, -d / 2 - 0.022, 0.62))
        a.box("gold", (w / 3 - 0.12, 0.004, 0.006), (x, -d / 2 - 0.022, 0.22))
        a.add(sphere(0.014, (x + 0.16, -d / 2 - 0.03, 0.42), segments=8, rings=5), "gold")


def bookshelf(a):
    # Glazed mahogany bookcase with astragal doors on a cupboard base.
    w, d, h = 1.1, 0.42, 2.05
    _bun_feet(a, w, d, 0.08)
    a.box("mahogany", (w, d, h - 0.18), (0, 0, 0.08 + (h - 0.18) / 2), bevel=0.004)
    _crown(a, w, d, h - 0.1)
    for sx in (-1, 1):
        _panel(a, sx * w / 4, -d / 2, 0.38, w / 2 - 0.05, 0.5)
        a.box("glass", (w / 2 - 0.06, 0.006, 1.1), (sx * w / 4, -d / 2 - 0.004, 1.3))
        for k in range(1, 4):
            a.box("mahogany", (w / 2 - 0.06, 0.012, 0.015), (sx * w / 4, -d / 2 - 0.01, 0.75 + k * 0.275))
        a.box("mahogany", (0.015, 0.012, 1.1), (sx * w / 4, -d / 2 - 0.01, 1.3))
    for z in (0.78, 1.15, 1.52):
        books(a, -0.46, 0.0, z, 20, ("burgundy", "deco_green", "damask", "leather_dark", "velvet_navy"), h=0.28)
        a.box("mahogany", (w - 0.06, d - 0.04, 0.02), (0, 0, z - 0.01))


def floor_lamp(a):
    # Brass swing-arm reading lamp with a cream shade.
    a.add(lathe([(0.0, 0.0), (0.15, 0.0), (0.15, 0.02), (0.08, 0.05), (0.03, 0.07)], segments=24), "brass")
    a.add(cylinder(0.012, 1.25, (0, 0, 0.69), segments=8), "brass")
    a.add(tube([(0, 0, 1.3), (0.35, 0, 1.3)], 0.01, 6), "brass")
    a.add(sphere(0.02, (0, 0, 1.3), segments=8, rings=5), "brass")
    shade(a, "lampshade", 0.16, 0.1, 0.18, 1.18, style="drum")
    import bmesh
    from mathutils import Vector
    for bm, _ in a.parts[-4:]:
        bmesh.ops.translate(bm, vec=Vector((0.35, 0, 0)), verts=bm.verts)


def table_lamp(a):
    # Brass candlestick table lamp with a burgundy pleated shade.
    a.add(lathe([(0.0, 0.0), (0.09, 0.0), (0.09, 0.015), (0.05, 0.03), (0.02, 0.06), (0.02, 0.22), (0.035, 0.25), (0.02, 0.27), (0.02, 0.32)], segments=20), "brass")
    shade(a, "burgundy", 0.17, 0.11, 0.2, 0.33, style="pleated")


def rug_(a):
    # Aubusson-style cream rug with a rose medallion and green border.
    rug(a, 2.8, 2.0, "damask", border="deco_green")
    for r, mat in ((0.45, "faded_rose"), (0.34, "cream"), (0.22, "faded_rose"), (0.1, "deco_green")):
        a.add(cylinder(r, 0.003, (0, 0, 0.0135 + (0.45 - r) * 0.004), segments=28), mat)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(sphere(0.12, (sx * 0.95, sy * 0.6, 0.012), scale=(1.2, 0.8, 0.03), segments=10, rings=4), "faded_rose")


def wall_art(a):
    # Oval portrait in a gilt frame.
    a.add(cylinder(0.32, 0.05, (0, 0, 0.42), segments=40, axis="Y"), "gold")
    import bmesh
    from mathutils import Vector
    bmesh.ops.scale(a.parts[-1][0], vec=Vector((0.78, 1.0, 1.0)), verts=a.parts[-1][0].verts)
    bm = cylinder(0.27, 0.006, (0, 0, 0), segments=40, axis="Y")
    bmesh.ops.scale(bm, vec=Vector((0.78, 1.0, 1.0)), verts=bm.verts)
    bmesh.ops.translate(bm, vec=Vector((0, -0.027, 0.42)), verts=bm.verts)
    a.add(bm, "wood_dark")
    a.add(sphere(0.07, (0, -0.03, 0.5), scale=(0.8, 0.2, 1.0), segments=10, rings=6), "flower_cream")
    a.add(sphere(0.13, (0, -0.03, 0.27), scale=(1.0, 0.15, 0.6), segments=10, rings=6), "burgundy")


def plant(a):
    # Boxwood topiary ball in an urn.
    a.add(lathe([(0.12, 0.0), (0.14, 0.04), (0.08, 0.08), (0.1, 0.16), (0.2, 0.32), (0.22, 0.36), (0.18, 0.37)], segments=20), "stone")
    a.add(cylinder(0.015, 0.25, (0, 0, 0.48), segments=6), "wood_dark")
    a.add(sphere(0.25, (0, 0, 0.78), segments=16, rings=10), "leaf_dark")
    for k in range(18):
        ang = k * 2.4
        z = 0.78 + 0.22 * math.cos(k * 0.7)
        rr = math.sqrt(max(0.0, 0.25 ** 2 - (z - 0.78) ** 2))
        a.add(sphere(0.06, (math.cos(ang) * rr, math.sin(ang) * rr, z), segments=6, rings=4), "leaf")


def dining_table(a):
    # Round mahogany table on a tripod pedestal with brass paw caps.
    a.add(lathe([(0.06, 0.15), (0.1, 0.2), (0.07, 0.3), (0.11, 0.42), (0.07, 0.6), (0.09, 0.7), (0.08, 0.72)], segments=16), "mahogany")
    for k in range(3):
        ang = 2 * math.pi * k / 3 + math.pi / 2
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.06, s * 0.06, 0.22), (c * 0.3, s * 0.3, 0.12), (c * 0.48, s * 0.48, 0.04)], 0.04, 6), "mahogany")
        a.add(sphere(0.04, (c * 0.5, s * 0.5, 0.04), segments=8, rings=5), "brass")
    table_top(a, "mahogany", 1.3, 1.3, 0.76, t=0.04, shape="round", segments=48)


def dining_chair(a):
    # Upholstered parsons-style dining chair in burgundy with nailhead trim.
    leg_set(a, "mahogany", 0.48, 0.52, 0.44, style="turned", inset=0.04, thick=0.045)
    a.box("burgundy", (0.48, 0.52, 0.1), (0, 0, 0.47), bevel=0.02)
    a.box("burgundy", (0.48, 0.1, 0.55), (0, 0.22, 0.8), bevel=0.03)
    for k in range(12):
        a.add(sphere(0.007, (-0.22 + k * 0.04, -0.263, 0.44), segments=6, rings=4), "brass")


def sideboard(a):
    # Bow-front mahogany sideboard on tapered legs with an urn.
    w, d, h = 1.6, 0.52, 0.9
    leg_set(a, "mahogany", w, d, 0.3, style="tapered", inset=0.05, thick=0.06)
    a.add(prism(rounded_rect(w, d, 0.15, 6), h - 0.3, at=(0, 0, 0.3 + (h - 0.3) / 2), axis="Z"), "mahogany")
    a.add(prism(rounded_rect(w + 0.03, d + 0.03, 0.16, 6), 0.03, at=(0, 0, h), axis="Z"), "mahogany")
    for k in range(3):
        x = -w / 3 + k * w / 3
        a.box("mahogany", (w / 3 - 0.04, 0.012, h - 0.38), (x, -d / 2 - 0.006, 0.3 + (h - 0.3) / 2))
        a.box("damask", (w / 3 - 0.1, 0.006, 0.006), (x, -d / 2 - 0.014, h - 0.12))
        _bail(a, x, -d / 2 - 0.014, h - 0.2)
    a.add(lathe([(0.06, 0.0), (0.04, 0.05), (0.1, 0.14), (0.08, 0.26), (0.05, 0.3), (0.06, 0.34)], at=(0.5, 0.0, h + 0.015), segments=16), "chrome")


def pendant_lamp(a):
    # Brass lantern with glass panels.
    ceiling_cord(a, 1.0, 0.65, canopy="brass", cord="brass")
    a.add(lathe([(0.05, 0.0), (0.18, -0.08), (0.0, -0.1)], at=(0, 0, 0.66), segments=6), "brass")
    a.add(lathe([(0.15, 0.0), (0.15, 0.38)], at=(0, 0, 0.18), segments=6, cap_bottom=False, cap_top=False), "glass")
    for k in range(6):
        ang = 2 * math.pi * k / 6
        a.add(cylinder(0.008, 0.4, (math.cos(ang) * 0.15, math.sin(ang) * 0.15, 0.37), segments=6), "brass")
    a.add(lathe([(0.0, 0.0), (0.17, 0.0), (0.12, 0.06), (0.0, 0.08)], at=(0, 0, 0.1), segments=6), "brass")
    a.add(cylinder(0.012, 0.12, (0, 0, 0.3), segments=8), "cream")
    a.add(sphere(0.015, (0, 0, 0.38), scale=(1, 1, 1.6), segments=6, rings=4), "lamp_glow")


def bed_double(a):
    # Sleigh bed in mahogany with scrolled head and foot boards.
    w, l = 1.6, 2.15
    a.box("mahogany", (w + 0.06, l, 0.3), (0, 0, 0.25), bevel=0.012)
    bed_linen(a, w, l - 0.1, 0.58, duvet="burgundy", sheet="cream", pillows=("cream", "cream"), throw="damask",
              extra_pillows=("damask", "burgundy"))
    head = [(-l / 2 - 0.1, 0.0), (-l / 2, 0.0), (-l / 2 + 0.02, 0.72), (-l / 2 - 0.1, 0.82), (-l / 2 - 0.16, 0.74)]
    for sy, hgt in ((1, 1.15), (-1, 0.75)):
        prof = [(0.0, 0.0), (0.06, 0.0), (0.06, hgt - 0.1), (0.12, hgt - 0.02), (0.06, hgt + 0.04), (-0.02, hgt)]
        a.add(prism([(sy * y, z) for y, z in prof], w + 0.06, at=(0, sy * l / 2, 0), axis="X"), "mahogany")


def nightstand(a):
    # Round mahogany drum table with a gallery rail and a drawer.
    a.add(lathe([(0.04, 0.1), (0.07, 0.14), (0.04, 0.3), (0.05, 0.4)], segments=12), "mahogany")
    for k in range(3):
        ang = 2 * math.pi * k / 3 + math.pi / 2
        a.add(tube([(0, 0, 0.13), (math.cos(ang) * 0.2, math.sin(ang) * 0.2, 0.0)], 0.02, 6), "mahogany")
    a.add(cylinder(0.24, 0.18, (0, 0, 0.49), segments=28, bevel=0.006), "mahogany")
    a.add(cylinder(0.25, 0.02, (0, 0, 0.59), segments=28), "mahogany")
    for k in range(20):
        ang = 2 * math.pi * k / 20
        a.add(cylinder(0.004, 0.04, (math.cos(ang) * 0.24, math.sin(ang) * 0.24, 0.62), segments=4), "brass")
    a.add(torus(0.24, 0.005, at=(0, 0, 0.64), segments=28, minor_segments=3), "brass")
    _bail(a, 0, -0.242, 0.5)


def wardrobe(a):
    # Painted cream armoire with gilt trim and an arched top.
    w, d, h = 1.25, 0.6, 2.05
    _bun_feet(a, w, d, 0.09, "cream")
    a.box("cream", (w, d, h - 0.3), (0, 0, 0.09 + (h - 0.3) / 2), bevel=0.004)
    arch = [(w / 2 + 0.03, 0.0)] + [(math.cos(math.pi * t / 16) * (w / 2 + 0.03), 0.08 + math.sin(math.pi * t / 16) * 0.12) for t in range(17)] + [(-(w / 2 + 0.03), 0.0)]
    a.add(prism(arch, d + 0.03, at=(0, -0.015, h - 0.21), axis="Y"), "cream")
    for sx in (-1, 1):
        _panel(a, sx * w / 4, -d / 2, 1.0, w / 2 - 0.06, 1.4, "cream")
        a.box("gold", (0.006, 0.004, 1.2), (sx * w / 4 - 0.2, -d / 2 - 0.022, 1.0))
        a.box("gold", (0.006, 0.004, 1.2), (sx * w / 4 + 0.2, -d / 2 - 0.022, 1.0))
        a.add(sphere(0.016, (sx * 0.05, -d / 2 - 0.03, 1.0), segments=8, rings=5), "gold")


def dresser(a):
    # Serpentine-front chest in mahogany with brass pulls, on bracket feet.
    _drawer_case(a, 1.0, 0.5, 0.88, rows=(1.0, 1.0, 1.0), knob="brass")
    a.add(lathe([(0.0, 0.0), (0.1, 0.0), (0.1, 0.01), (0.0, 0.01)], at=(0.25, 0.0, 0.88), segments=18), "chrome")
    a.add(lathe([(0.03, 0.0), (0.05, 0.05), (0.02, 0.12), (0.03, 0.14)], at=(-0.3, 0.0, 0.88), segments=12), "glass")


def desk(a):
    # Slant-front bureau with pigeonholes peeking from the open lid.
    w, d, h = 1.0, 0.5, 1.05
    _drawer_case(a, w, d, 0.78, rows=(1.0, 1.0, 1.0))
    prof = [(-d / 2, 0.0), (d / 2, 0.0), (d / 2, 0.27), (0.0, 0.27)]
    a.add(prism([(y, z) for y, z in prof], w, at=(0, 0, 0.78), axis="X"), "mahogany")
    a.box("mahogany", (w - 0.04, 0.4, 0.025), (0, -d / 2 - 0.18, 0.76), bevel=0.004)
    a.box("deco_green", (w - 0.14, 0.32, 0.004), (0, -d / 2 - 0.18, 0.774))
    for k in range(6):
        a.box("wood_dark", (0.012, 0.18, 0.2), (-0.4 + k * 0.16, 0.05, 0.9))


def desk_chair(a):
    # Mahogany desk armchair with a green leather seat and a carved crest rail.
    leg_set(a, "mahogany", 0.52, 0.5, 0.44, style="turned", inset=0.04, thick=0.045)
    a.box("mahogany", (0.52, 0.5, 0.04), (0, 0, 0.45))
    a.add(cushion((0.46, 0.44, 0.06), (0, 0, 0.5), round_=0.02, crown=0.3), "deco_green")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.24, -0.2, 0.47), (sx * 0.25, -0.2, 0.68), (sx * 0.25, 0.2, 0.7)], 0.016, 6), "mahogany")
        a.add(cylinder(0.02, 0.5, (sx * 0.23, 0.22, 0.7), segments=8), "mahogany")
    a.add(prism([(-0.25, 0.0), (0.25, 0.0), (0.22, 0.1), (0.0, 0.16), (-0.22, 0.1)], 0.03, at=(0, 0.23, 0.88), axis="Y"), "mahogany")
    a.box("deco_green", (0.4, 0.04, 0.3), (0, 0.22, 0.72), bevel=0.01)


MORE = {
    "sofa": [(sofa, "Camelback settee", "Deco green camelback settee on turned legs."),
             (("v1", {"burgundy": "deco_green"}), "Chesterfield, green", "The Chesterfield in deep green.")],
    "armchair": [(armchair, "Buttoned club chair", "Buttoned dark leather club chair on bun feet."),
                 (("v1", {"damask": "burgundy", "burgundy": "damask"}), "Wingback, burgundy", "The wingback in burgundy.")],
    "coffee_table": [(coffee_table, "Tufted ottoman table", "Burgundy tufted ottoman with a silver tray."),
                     (("v2", {"burgundy": "leather_dark"}), "Tufted ottoman, leather", "Dark leather tufted ottoman.")],
    "side_table": [(side_table, "Leather drum table", "Mahogany table with a green leather top."),
                   (("v1", {"mahogany": "wood_walnut"}), "Wine table, walnut", "The wine table in walnut.")],
    "tv_unit": [(tv_unit, "Painted gilt cabinet", "Cream cabinet with gilt lines."),
                (("v1", {"mahogany": "wood_walnut"}), "Panelled cabinet, walnut", "The panelled cabinet in walnut.")],
    "bookshelf": [(bookshelf, "Glazed bookcase", "Mahogany bookcase with astragal glass doors."),
                  (("v1", {"mahogany": "wood_walnut"}), "Library bookcase, walnut", "The library bookcase in walnut.")],
    "floor_lamp": [(floor_lamp, "Swing arm lamp", "Brass swing-arm reading lamp."),
                   (("v1", {"lampshade": "burgundy"}), "Candlestick lamp, burgundy", "The candlestick lamp with a burgundy shade.")],
    "table_lamp": [(table_lamp, "Candlestick table lamp", "Brass candlestick lamp with a burgundy shade."),
                   (("v1", {"velvet_navy": "deco_green"}), "Ginger jar lamp, green", "The ginger jar lamp in green.")],
    "rug": [(rug_, "Aubusson rug", "Cream rug with a rose medallion and green border."),
            (("v1", {"burgundy": "velvet_navy", "velvet_navy": "burgundy"}), "Persian rug, navy", "The Persian rug on navy.")],
    "wall_art": [(wall_art, "Oval portrait", "Oval portrait in a gilt frame."),
                 (("v1", {"dusty_blue": "damask"}), "Gilt landscape, sunset", "The landscape with a sunset sky.")],
    "plant": [(plant, "Boxwood topiary", "Boxwood ball topiary in a stone urn."),
              (("v1", {"ceramic_white": "deco_green"}), "Palm on stand, green", "The palm in a green jardinière.")],
    "dining_table": [(dining_table, "Tripod pedestal table", "Round mahogany table on a tripod with brass paws."),
                     (("v1", {"mahogany": "wood_walnut"}), "Dining table, walnut", "The turned-leg table in walnut.")],
    "dining_chair": [(dining_chair, "Parsons chair", "Burgundy upholstered chair with nailheads."),
                     (("v1", {"damask": "burgundy"}), "Queen Anne chair, burgundy", "The Queen Anne chair with a burgundy seat.")],
    "sideboard": [(sideboard, "Bow-front sideboard", "Bow-front mahogany sideboard with an urn."),
                  (("v1", {"mahogany": "wood_walnut"}), "Sideboard, walnut", "The mahogany sideboard in walnut.")],
    "pendant_lamp": [(pendant_lamp, "Brass hall lantern", "Hexagonal brass lantern with glass."),
                     (("v1", {"gold": "brass", "glass": "lamp_glow"}), "Chandelier, brass", "The chandelier in brass.")],
    "bed_double": [(bed_double, "Sleigh bed", "Mahogany sleigh bed with burgundy bedding."),
                   (("v1", {"damask": "cream", "burgundy": "deco_green"}), "Four-poster, green", "The four-poster with green bedding.")],
    "nightstand": [(nightstand, "Gallery drum table", "Round mahogany drum with a brass gallery."),
                   (("v1", {"mahogany": "cream"}), "Bedside, painted cream", "The bedside painted cream.")],
    "wardrobe": [(wardrobe, "Painted arched armoire", "Cream armoire with gilt trim and an arched top."),
                 (("v1", {"mahogany": "wood_walnut"}), "Armoire, walnut", "The armoire in walnut.")],
    "dresser": [(dresser, "Three-drawer chest", "Mahogany chest with brass bail pulls."),
                (("v1", {"mahogany": "cream"}), "Chest with mirror, cream", "The chest with a swing mirror, painted cream.")],
    "desk": [(desk, "Slant-front bureau", "Mahogany bureau with an open lid and pigeonholes."),
             (("v1", {"deco_green": "burgundy"}), "Partners' desk, burgundy", "The partners' desk with a burgundy top.")],
    "desk_chair": [(desk_chair, "Desk armchair", "Mahogany armchair with a green leather seat."),
                   (("v1", {"leather_dark": "burgundy"}), "Captain's chair, burgundy", "The captain's chair in burgundy leather.")],
}
