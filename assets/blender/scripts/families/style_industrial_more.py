"""Industrial variants 02 and 03."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, table_top, bed_linen, bed_frame, shade
from families.style_common import rug, framed, plant_in, ceiling_cord, books


def _pipe_frame(a, w, d, h, r=0.016, mat="metal_black"):
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(r, h, (sx * w / 2, sy * d / 2, h / 2), segments=8), mat)
            a.add(cylinder(r * 1.8, 0.02, (sx * w / 2, sy * d / 2, 0.01), segments=8), mat)


def sofa(a):
    # Grey canvas sofa on a black steel sled base with a cognac leather cushion.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.95, -0.4, 0.0), (sx * 0.95, 0.4, 0.0)], 0.02, 6), "metal_black")
        a.add(tube([(sx * 0.95, -0.4, 0.0), (sx * 0.95, -0.4, 0.16)], 0.02, 6), "metal_black")
        a.add(tube([(sx * 0.95, 0.4, 0.0), (sx * 0.95, 0.4, 0.16)], 0.02, 6), "metal_black")
    upholstered_seat(a, 2.1, 0.9, 0.8, seat_h=0.44, arm="track", arm_w=0.18, arm_h=0.62, back="cushions", seats=3, backs=3,
                     fabric="warm_grey", legs="none", leg_h=0.16, back_d=0.2, pillows=(("cognac", -0.6, 0.1),))


def armchair(a):
    # Riveted aviator-style chair: steel shell with a cognac seat.
    from parts import arc_wall
    a.add(arc_wall(0.4, 0.37, 0.12, 0.8, -0.3, math.pi + 0.3, segments=20), "steel_raw")
    a.add(cylinder(0.38, 0.3, (0, 0, 0.27), segments=24), "steel_raw")
    for k in range(12):
        ang = -0.25 + (math.pi + 0.5) * k / 11
        a.add(sphere(0.008, (math.cos(ang) * 0.402, math.sin(ang) * 0.402, 0.7), segments=6, rings=4), "metal_black")
    a.add(cushion((0.64, 0.6, 0.1), (0, -0.03, 0.47), round_=0.04, crown=0.25), "cognac")
    a.add(cylinder(0.3, 0.12, (0, 0, 0.06), segments=24), "metal_black")


def coffee_table(a):
    # Factory cart table: reclaimed top on a steel frame with cast wheels.
    w, d = 1.2, 0.7
    a.box("metal_black", (w, d, 0.05), (0, 0, 0.33))
    a.box("reclaimed", (w - 0.04, d - 0.04, 0.05), (0, 0, 0.38))
    for k in range(6):
        a.box("wood_dark", (w - 0.04, 0.006, 0.004), (0, -d / 2 + 0.06 + k * 0.11, 0.407))
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.box("metal_black", (0.04, 0.04, 0.2), (sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), 0.21))
            a.add(cylinder(0.1, 0.04, (sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), 0.1), segments=16, axis="X"), "metal_black")


def side_table(a):
    # Steel drum barrel side table with a reclaimed top.
    a.add(cylinder(0.24, 0.5, (0, 0, 0.25), segments=24), "rust")
    for z in (0.1, 0.4):
        a.add(torus(0.245, 0.012, at=(0, 0, z), segments=24, minor_segments=4), "metal_black")
    a.add(cylinder(0.26, 0.04, (0, 0, 0.52), segments=24), "reclaimed")


def tv_unit(a):
    # Reclaimed console on hairpin steel legs with an open shelf and crates.
    leg_set(a, "metal_black", 1.6, 0.42, 0.25, style="hairpin", inset=0.06)
    a.box("reclaimed", (1.7, 0.45, 0.05), (0, 0, 0.275))
    a.box("reclaimed", (1.7, 0.45, 0.05), (0, 0, 0.6))
    for sx in (-1, 1):
        a.box("metal_black", (0.03, 0.42, 0.3), (sx * 0.82, 0, 0.45))
    for x in (-0.5, 0.0, 0.5):
        a.box("wood_mid", (0.38, 0.35, 0.24), (x, 0, 0.42), bevel=0.004)
        a.box("wood_dark", (0.3, 0.004, 0.04), (x, -0.177, 0.5))


def bookshelf(a):
    # Black steel grid shelf with reclaimed boards and X-bracing at the back.
    w, h, d = 1.1, 1.9, 0.38
    _pipe_frame(a, w, d - 0.04, h, r=0.014)
    for z in (0.1, 0.55, 1.0, 1.45, 1.86):
        a.box("reclaimed", (w + 0.04, d, 0.04), (0, 0, z))
    for z0, z1 in ((0.1, 1.0), (1.0, 1.86)):
        a.add(tube([(-w / 2, d / 2 - 0.02, z0), (w / 2, d / 2 - 0.02, z1)], 0.006, 4), "metal_black")
        a.add(tube([(w / 2, d / 2 - 0.02, z0), (-w / 2, d / 2 - 0.02, z1)], 0.006, 4), "metal_black")
    books(a, -0.45, 0.0, 0.12, 8, ("cognac", "charcoal", "cream", "rust"), h=0.28)
    books(a, 0.1, 0.0, 1.02, 6, ("charcoal", "cream", "cognac"), h=0.26)
    a.add(cylinder(0.08, 0.2, (0.3, 0.0, 0.67), segments=16), "concrete")
    a.add(sphere(0.12, (0.3, 0.0, 0.85), segments=10, rings=7), "leaf")
    a.box("steel_raw", (0.25, 0.2, 0.18), (-0.25, 0.0, 1.56), bevel=0.01)


def floor_lamp(a):
    # Tripod surveyor lamp: black legs, steel spot head.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 1.2), (math.cos(ang) * 0.35, math.sin(ang) * 0.35, 0.0)], 0.014, 6), "metal_black")
    a.add(cylinder(0.02, 0.2, (0, 0, 1.3), segments=8), "brass")
    a.add(cylinder(0.12, 0.25, (0, -0.06, 1.5), segments=20, axis="Y", rot=(0.4, 0, 0)), "steel_raw")
    a.add(cylinder(0.105, 0.01, (0, -0.19, 1.45), segments=20, axis="Y", rot=(0.4, 0, 0)), "lamp_glow")


def table_lamp(a):
    # Pipe-fitting lamp with a bare Edison bulb.
    a.add(cylinder(0.08, 0.02, (0, 0, 0.01), segments=12), "metal_black")
    a.add(cylinder(0.014, 0.25, (0, 0, 0.145), segments=8), "metal_black")
    a.add(sphere(0.025, (0, 0, 0.28), segments=8, rings=5), "brass")
    a.add(tube([(0, 0, 0.28), (0.12, 0, 0.28)], 0.014, 8), "metal_black")
    a.add(cylinder(0.02, 0.04, (0.12, 0, 0.27), segments=10), "brass")
    a.add(sphere(0.04, (0.12, 0, 0.21), scale=(1, 1, 1.4), segments=12, rings=8), "lamp_glow")


def rug_(a):
    # Faded vintage rug in charcoal and rust.
    rug(a, 2.4, 1.7, "charcoal", border="rust", stripes=(("warm_grey", -0.1, 0.1),), fringe="cream")


def wall_art(a):
    # Blueprint print in a black metal frame.
    y = framed(a, 0.9, 0.65, "metal_black", "navy", frame_w=0.02, depth=0.025)
    for k in range(5):
        a.box("white_paint", (0.7, 0.003, 0.004), (0, y - 0.001, 0.12 + k * 0.1))
    a.add(torus(0.12, 0.004, at=(0.15, y - 0.002, 0.33), segments=24, minor_segments=3, rot=(math.pi / 2, 0, 0)), "white_paint")
    a.box("white_paint", (0.004, 0.003, 0.4), (-0.15, y - 0.002, 0.33))


def plant(a):
    # Monstera in a galvanised bucket.
    plant_in(a, "monstera", "steel_raw", seed=101, scale=1.0, pot_shape="taper", pot_r=0.2, pot_h=0.32)


def dining_table(a):
    # Plank table on black steel X legs.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.8, -0.38, 0.0), (sx * 0.8, 0.38, 0.72)], 0.025, 6), "metal_black")
        a.add(tube([(sx * 0.8, 0.38, 0.0), (sx * 0.8, -0.38, 0.72)], 0.025, 6), "metal_black")
    a.add(tube([(-0.8, 0, 0.36), (0.8, 0, 0.36)], 0.02, 6), "metal_black")
    for k in range(5):
        a.box("reclaimed", (2.0, 0.19, 0.05), (0, -0.38 + k * 0.19, 0.745), bevel=0.004)


def dining_chair(a):
    # Steel frame chair with a reclaimed wood seat and backrest.
    leg_set(a, "metal_black", 0.44, 0.44, 0.44, style="metal", inset=0.03)
    a.box("reclaimed", (0.44, 0.42, 0.035), (0, 0, 0.455))
    for sx in (-1, 1):
        a.box("metal_black", (0.022, 0.022, 0.4), (sx * 0.19, 0.19, 0.66))
    a.box("reclaimed", (0.42, 0.025, 0.14), (0, 0.2, 0.78))


def sideboard(a):
    # Steel-framed sideboard with sliding mesh doors and reclaimed shelves.
    w, d, h = 1.6, 0.45, 0.85
    _pipe_frame(a, w - 0.04, d - 0.04, h)
    for z in (0.08, h):
        a.box("reclaimed", (w, d, 0.04), (0, 0, z - 0.02))
    a.box("reclaimed", (w - 0.04, d - 0.04, 0.03), (0, 0, 0.45))
    for sx in (-1, 1):
        a.box("metal_black", (w / 2, 0.012, h - 0.14), (sx * w / 4, -d / 2 - 0.01 - 0.012 * (sx > 0), 0.46))
        for k in range(10):
            a.box("steel_raw", (w / 2 - 0.06, 0.006, 0.006), (sx * w / 4, -d / 2 - 0.02 - 0.012 * (sx > 0), 0.12 + k * 0.07))
    a.add(lathe([(0.05, 0.0), (0.07, 0.15), (0.04, 0.2)], at=(0.5, 0.0, h), segments=14), "concrete")


def pendant_lamp(a):
    # Enamel warehouse dome pendant in dark green style black with a white inside.
    ceiling_cord(a, 1.0, 0.4, canopy="metal_black", cord="metal_black")
    a.add(lathe([(0.03, 0.0), (0.05, -0.06), (0.25, -0.2), (0.27, -0.22), (0.26, -0.22), (0.0, -0.08)], at=(0, 0, 0.42), segments=32), "metal_black")
    a.add(lathe([(0.248, -0.215), (0.0, -0.075)], at=(0, 0, 0.42), segments=32, cap_bottom=False, cap_top=False), "white_paint")
    a.add(sphere(0.05, (0, 0, 0.27), segments=10, rings=6), "lamp_glow")


def bed_double(a):
    # Black pipe bed with a reclaimed headboard panel and charcoal linen.
    w, l = 1.6, 2.05
    for sx in (-1, 1):
        for sy, hh in ((1, 1.1), (-1, 0.55)):
            a.add(cylinder(0.025, hh, (sx * (w / 2 + 0.02), sy * l / 2, hh / 2), segments=10), "metal_black")
    a.box("metal_black", (w + 0.04, l, 0.08), (0, 0, 0.3))
    bed_linen(a, w, l - 0.02, 0.54, duvet="charcoal", sheet="cream", pillows=("warm_grey", "cream"), throw="rust")
    for k in range(4):
        a.box("reclaimed", (w + 0.02, 0.04, 0.14), (0, l / 2, 0.55 + k * 0.145), bevel=0.004)
    a.add(cylinder(0.02, w + 0.06, (0, -l / 2, 0.52), segments=8, axis="X"), "metal_black")


def nightstand(a):
    # Metal locker bedside with a vented door and a reclaimed top.
    a.box("navy", (0.42, 0.38, 0.55), (0, 0, 0.3), bevel=0.006)
    a.box("metal_black", (0.4, 0.36, 0.03), (0, 0, 0.015))
    for k in range(5):
        a.box("charcoal", (0.2, 0.006, 0.012), (0, -0.193, 0.42 + k * 0.022))
    a.box("steel_raw", (0.02, 0.02, 0.08), (0.14, -0.2, 0.3))
    a.box("reclaimed", (0.44, 0.4, 0.03), (0, 0, 0.59))


def wardrobe(a):
    # Open clothes rail wardrobe: steel pipe frame, reclaimed base and hanging clothes.
    w, d, h = 1.2, 0.5, 1.8
    _pipe_frame(a, w, d - 0.1, h, r=0.016)
    a.add(cylinder(0.016, w, (0, 0, h - 0.05), segments=8, axis="X"), "metal_black")
    a.box("reclaimed", (w + 0.05, d, 0.04), (0, 0, 0.12))
    a.box("reclaimed", (w + 0.05, d, 0.03), (0, 0, h))
    for k in range(7):
        x = -0.45 + k * 0.15
        a.box(("charcoal", "cream", "navy", "rust", "warm_grey", "cognac", "cream")[k], (0.05, 0.42, 0.8 - 0.06 * (k % 3)), (x, 0, h - 0.5 - 0.03 * (k % 3)), bevel=0.02)
    for k in range(3):
        a.box("wood_mid", (0.32, 0.3, 0.2), (-0.35 + k * 0.35, 0, 0.24), bevel=0.004)


def dresser(a):
    # Steel plan-chest style dresser with label holders.
    cabinet(a, 1.1, 0.5, 0.85, body="steel_raw", front="steel_raw", top="reclaimed",
            columns=(("drawer", "drawer", "drawer", "drawer"), ("drawer", "drawer", "drawer", "drawer")),
            leg_h=0.08, legs="plinth", leg_mat="metal_black", handle="bar", handle_mat="metal_black")


def desk(a):
    # Reclaimed desk with a black steel frame and pipe shelf above.
    w, d = 1.3, 0.6
    _pipe_frame(a, w - 0.06, d - 0.06, 0.73)
    a.box("reclaimed", (w, d, 0.04), (0, 0, 0.75))
    for sx in (-1, 1):
        a.add(cylinder(0.014, 0.4, (sx * 0.55, 0.25, 0.97), segments=8), "metal_black")
    a.box("reclaimed", (1.2, 0.18, 0.03), (0, 0.22, 1.16))
    books(a, -0.5, 0.22, 1.175, 5, ("cognac", "charcoal", "cream"), h=0.22)
    a.box("charcoal", (0.34, 0.24, 0.015), (0.0, -0.05, 0.775))


def desk_chair(a):
    # Adjustable machinist stool chair with a wooden seat and back.
    for k in range(4):
        ang = 2 * math.pi * k / 4
        a.add(tube([(0, 0, 0.12), (math.cos(ang) * 0.25, math.sin(ang) * 0.25, 0.0)], 0.016, 6), "metal_black")
    a.add(torus(0.18, 0.01, at=(0, 0, 0.18), segments=20, minor_segments=4), "metal_black")
    a.add(cylinder(0.025, 0.36, (0, 0, 0.3), segments=10), "steel_raw")
    a.add(cylinder(0.22, 0.04, (0, 0, 0.5), segments=24, bevel=0.008), "reclaimed")
    a.add(tube([(0, 0.18, 0.5), (0, 0.22, 0.75)], 0.014, 6), "metal_black")
    a.box("reclaimed", (0.34, 0.03, 0.14), (0, 0.23, 0.8), bevel=0.006)


MORE = {
    "sofa": [(sofa, "Sled base sofa", "Grey canvas sofa on a black steel sled with a cognac cushion."),
             (("v1", {"cognac": "charcoal", "warm_grey": "cognac"}), "Industrial sofa, inverted", "The sofa with a cognac body and charcoal cushions.")],
    "armchair": [(armchair, "Riveted steel chair", "Riveted steel shell chair with a cognac seat."),
                 (("v1", {"cognac": "leather_dark"}), "Industrial armchair, dark leather", "The club chair in dark leather.")],
    "coffee_table": [(coffee_table, "Factory cart table", "Reclaimed cart table with cast wheels."),
                     (("v1", {"reclaimed": "concrete"}), "Industrial table, concrete", "The coffee table with a concrete top.")],
    "side_table": [(side_table, "Barrel side table", "Rusty steel drum with a reclaimed top."),
                   (("v2", {"rust": "navy"}), "Barrel side table, blue", "Blue steel drum with a reclaimed top.")],
    "tv_unit": [(tv_unit, "Hairpin crate console", "Reclaimed console with hairpin legs and crates."),
                (("v1", {"reclaimed": "oak"}), "Industrial TV unit, light oak", "The TV unit in light oak.")],
    "bookshelf": [(bookshelf, "X-braced shelf", "Black pipe shelf with reclaimed boards and X-bracing."),
                  (("v2", {"reclaimed": "oak", "metal_black": "steel_raw"}), "X-braced shelf, raw steel", "Raw steel shelf with light oak boards.")],
    "floor_lamp": [(floor_lamp, "Surveyor tripod lamp", "Black tripod with a steel spotlight head."),
                   (("v1", {"metal_black": "steel_raw"}), "Industrial floor lamp, raw steel", "The floor lamp in raw steel.")],
    "table_lamp": [(table_lamp, "Pipe fitting lamp", "Pipe-fitting lamp with an Edison bulb."),
                   (("v2", {"metal_black": "steel_raw"}), "Pipe lamp, galvanised", "Galvanised pipe lamp with an Edison bulb.")],
    "rug": [(rug_, "Faded charcoal rug", "Faded charcoal rug with a rust border."),
            (("v1", {"rust": "navy", "warm_grey": "charcoal"}), "Industrial rug, navy", "The rug with navy accents.")],
    "wall_art": [(wall_art, "Blueprint print", "Blueprint print in a black metal frame."),
                 (("v1", {"navy": "rust"}), "Industrial print, rust", "The print in rust tones.")],
    "plant": [(plant, "Monstera in bucket", "Monstera in a galvanised bucket."),
              (("v1", {"concrete": "metal_black"}), "Industrial plant, black pot", "The plant in a black pot.")],
    "dining_table": [(dining_table, "X-leg plank table", "Reclaimed plank table on black X legs."),
                     (("v1", {"reclaimed": "oak"}), "Industrial dining table, light oak", "The dining table with a light oak top.")],
    "dining_chair": [(dining_chair, "Steel and plank chair", "Steel chair with a reclaimed seat and back."),
                     (("v1", {"steel_raw": "rust"}), "Industrial chair, rust red", "The metal chair in rust red.")],
    "sideboard": [(sideboard, "Mesh door sideboard", "Steel sideboard with sliding mesh doors."),
                  (("v1", {"concrete": "steel_raw"}), "Industrial sideboard, steel", "The sideboard with steel panels.")],
    "pendant_lamp": [(pendant_lamp, "Enamel warehouse pendant", "Black enamel dome with a white inside."),
                     (("v2", {"metal_black": "navy"}), "Enamel pendant, navy", "Navy enamel warehouse pendant.")],
    "bed_double": [(bed_double, "Pipe bed", "Black pipe bed with a reclaimed headboard."),
                   (("v1", {"charcoal": "navy", "rust": "cognac"}), "Industrial bed, navy", "The bed with navy bedding.")],
    "nightstand": [(nightstand, "Locker bedside", "Navy metal locker bedside with a wood top."),
                   (("v2", {"navy": "rust"}), "Locker bedside, red", "Red metal locker bedside.")],
    "wardrobe": [(wardrobe, "Open clothes rail", "Pipe clothes rail with a reclaimed base and crates."),
                 (("v1", {"steel_raw": "navy"}), "Locker wardrobe, navy", "The locker wardrobe in navy.")],
    "dresser": [(dresser, "Plan chest dresser", "Steel plan chest with eight drawers."),
                (("v1", {"reclaimed": "oak", "metal_black": "steel_raw"}), "Industrial dresser, light oak", "The dresser in light oak and raw steel.")],
    "desk": [(desk, "Pipe shelf desk", "Reclaimed desk with a pipe frame and a shelf above."),
             (("v1", {"reclaimed": "oak"}), "Industrial desk, light oak", "The desk with a light oak top.")],
    "desk_chair": [(desk_chair, "Machinist chair", "Adjustable machinist chair with wooden seat and back."),
                   (("v1", {"reclaimed": "cognac"}), "Industrial stool, cognac", "The stool with a cognac seat.")],
}
