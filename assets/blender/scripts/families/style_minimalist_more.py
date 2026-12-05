"""Minimalist variants 02 and 03. 02 is a new form, 03 a second finish of 01 or 02."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, table_top, bed_linen, shade
from families.style_common import rug, framed, plant_in, ceiling_cord, books


def sofa(a):
    # Low boucle two-seater with track arms on a thin black plinth.
    upholstered_seat(a, 2.0, 0.95, 0.7, seat_h=0.42, arm="track", arm_w=0.16, arm_h=0.56, back="tight", seats=2,
                     fabric="boucle", legs="plinth", leg_mat="metal_black", leg_h=0.05, back_d=0.22)


def armchair(a):
    # Linen lounge block on a black steel sled frame.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.36, -0.38, 0.0), (sx * 0.36, 0.38, 0.0), (sx * 0.36, 0.38, 0.2), (sx * 0.36, -0.38, 0.2), (sx * 0.36, -0.38, 0.0)], 0.012, 6, caps=False), "metal_black")
    a.box("linen", (0.74, 0.78, 0.22), (0, 0, 0.31), bevel=0.05, segments=3)
    a.add(cushion((0.66, 0.6, 0.12), (0, -0.07, 0.47), round_=0.05, crown=0.15), "linen")
    a.box("linen", (0.74, 0.2, 0.42), (0, 0.29, 0.61), bevel=0.06, segments=3)


def coffee_table(a):
    # Round travertine drum.
    a.add(cylinder(0.42, 0.36, (0, 0, 0.18), segments=40, bevel=0.01), "travertine")
    a.add(cylinder(0.12, 0.02, (0.12, 0.05, 0.37), segments=20), "ceramic_white")


def side_table(a):
    # Concrete cube side table with a single book.
    a.box("concrete", (0.4, 0.4, 0.45), (0, 0, 0.225), bevel=0.01)
    a.box("charcoal", (0.2, 0.26, 0.03), (0.02, 0.0, 0.465))


def tv_unit(a):
    # Long white low board with a centre open bay on a black recessed plinth.
    cabinet(a, 2.0, 0.4, 0.4, body="matte_white", front="matte_white", columns=(("door",), ("open",), ("door",)),
            leg_h=0.05, legs="plinth", leg_mat="metal_black", handle="none")


def bookshelf(a):
    # White box grid with a few books and one vase.
    w, h, d = 1.0, 1.8, 0.33
    for i in range(3):
        a.box("matte_white", (0.025, d, h), (-w / 2 + i * w / 2, 0, h / 2))
    for j in range(5):
        a.box("matte_white", (w + 0.025, d, 0.025), (0, 0, 0.0125 + j * (h - 0.025) / 4))
    books(a, -0.4, 0.0, 0.025, 6, ("warm_grey", "matte_white", "charcoal"), h=0.28)
    books(a, 0.1, 0.0, 0.025 + 2 * (h - 0.025) / 4, 4, ("charcoal", "linen"), h=0.26)
    a.add(lathe([(0.05, 0.0), (0.08, 0.1), (0.04, 0.22), (0.05, 0.24)], at=(-0.25, 0.0, 0.025 + (h - 0.025) / 4), segments=16), "ceramic_white")
    a.add(sphere(0.07, (0.25, 0.0, 0.1 + 3 * (h - 0.025) / 4), segments=14, rings=8), "warm_grey")


def floor_lamp(a):
    # Slim black light bar on a round base.
    a.add(cylinder(0.15, 0.02, (0, 0, 0.01), segments=28), "metal_black")
    a.box("metal_black", (0.04, 0.03, 1.7), (0, 0, 0.87))
    a.box("lamp_glow", (0.025, 0.004, 1.5), (0, -0.017, 0.92))


def table_lamp(a):
    # Concrete cylinder base with a white drum shade.
    a.add(cylinder(0.07, 0.2, (0, 0, 0.1), segments=24), "concrete")
    a.add(cylinder(0.006, 0.08, (0, 0, 0.24), segments=6), "metal_black")
    shade(a, "lampshade", 0.15, 0.15, 0.18, 0.24, style="drum")


def rug_(a):
    # Ivory rug with one offset charcoal line.
    rug(a, 2.4, 1.6, "boucle", stripes=(("charcoal", 0.3, 0.33),))


def wall_art(a):
    # Single continuous-line drawing in a thin black frame.
    y = framed(a, 0.6, 0.8, "metal_black", "matte_white", frame_w=0.012, depth=0.02)
    pts = [(-0.15 + 0.3 * t / 20 + 0.06 * math.sin(t * 0.9), y - 0.002, 0.2 + 0.4 * t / 20 + 0.05 * math.cos(t * 1.3)) for t in range(21)]
    a.add(tube(pts, 0.003, 3, caps=False), "charcoal")


def plant(a):
    # Snake plant in a tall concrete cylinder.
    plant_in(a, "grass", "concrete", seed=71, scale=1.0, pot_shape="cylinder", pot_r=0.14, pot_h=0.38)


def dining_table(a):
    # Round white top on a black column and disc base.
    a.add(cylinder(0.3, 0.02, (0, 0, 0.01), segments=32), "metal_black")
    a.add(cylinder(0.035, 0.7, (0, 0, 0.37), segments=12), "metal_black")
    table_top(a, "matte_white", 1.1, 1.1, 0.75, t=0.03, shape="round", segments=40)


def dining_chair(a):
    # Black steel frame chair with a felt seat and back pad.
    leg_set(a, "metal_black", 0.44, 0.46, 0.44, style="metal", inset=0.02)
    a.box("felt_grey", (0.44, 0.44, 0.04), (0, 0, 0.46), bevel=0.01)
    for sx in (-1, 1):
        a.box("metal_black", (0.022, 0.022, 0.38), (sx * 0.2, 0.21, 0.66))
    a.box("felt_grey", (0.42, 0.03, 0.2), (0, 0.215, 0.74), bevel=0.008)


def sideboard(a):
    # Long low ash sideboard with cut-out pulls on a recessed plinth.
    cabinet(a, 1.9, 0.45, 0.62, body="ash", front="ash", columns=(("door",), ("door",), ("door",), ("door",)),
            leg_h=0.06, legs="plinth", leg_mat="metal_black", handle="cutout")


def pendant_lamp(a):
    # Flat black disc pendant with a glowing underside.
    ceiling_cord(a, 1.0, 0.1, canopy="metal_black", cord="metal_black")
    a.add(cylinder(0.25, 0.03, (0, 0, 0.085), segments=40, bevel=0.006), "metal_black")
    a.add(cylinder(0.23, 0.004, (0, 0, 0.068), segments=40), "lamp_glow")


def bed_double(a):
    # Floating white box bed with warm grey linen.
    a.box("metal_black", (1.4, 1.8, 0.08), (0, 0, 0.04))
    a.box("matte_white", (1.75, 2.15, 0.25), (0, 0, 0.205), bevel=0.01)
    bed_linen(a, 1.6, 2.05, 0.5, duvet="warm_grey", sheet="matte_white", pillows=("matte_white", "matte_white"), throw="charcoal")
    a.box("matte_white", (1.75, 0.06, 0.9), (0, 1.1, 0.45), bevel=0.008)


def nightstand(a):
    # Small white cube with one handleless drawer on a black plinth.
    a.box("metal_black", (0.36, 0.32, 0.04), (0, 0, 0.02))
    a.box("matte_white", (0.42, 0.38, 0.42), (0, 0, 0.25), bevel=0.006)
    a.box("warm_grey", (0.36, 0.006, 0.004), (0, -0.192, 0.36))
    books(a, -0.1, 0.0, 0.46, 2, ("charcoal", "linen"), h=0.18, t=0.04)


def wardrobe(a):
    # Two ash sliding doors in a white carcass.
    w, d, h = 1.6, 0.62, 2.2
    a.box("matte_white", (w, d, h), (0, 0, h / 2), bevel=0.004)
    for sx, dy in ((-1, 0.0), (1, -0.025)):
        a.box("ash", (w / 2 + 0.02, 0.02, h - 0.06), (sx * (w / 4 - 0.01), -d / 2 - 0.012 + dy, h / 2))
        a.box("metal_black", (0.012, 0.006, 0.5), (sx * (w / 2 - 0.06), -d / 2 - 0.025 + dy, 1.05))


def dresser(a):
    # Low white six-drawer chest with an ash top and no handles.
    cabinet(a, 1.4, 0.45, 0.62, body="matte_white", front="matte_white", top="ash",
            columns=(("drawer", "drawer"), ("drawer", "drawer"), ("drawer", "drawer")),
            leg_h=0.05, legs="plinth", leg_mat="metal_black", handle="none")


def desk(a):
    # Ash top on two black A-frame trestles.
    for sx in (-1, 1):
        x = sx * 0.55
        a.add(tube([(x, -0.27, 0.0), (x, 0.0, 0.72), (x, 0.27, 0.0)], 0.014, 6), "metal_black")
        a.add(tube([(x, -0.17, 0.28), (x, 0.17, 0.28)], 0.01, 6), "metal_black")
    a.box("ash", (1.4, 0.65, 0.03), (0, 0, 0.735), bevel=0.004)
    a.add(cylinder(0.07, 0.01, (0.4, 0.15, 0.755), segments=20), "ceramic_white")


def desk_chair(a):
    # Black steel cantilever chair with a felt seat and back.
    frame = [(-0.22, -0.25, 0.0), (0.22, -0.25, 0.0)]
    for sx in (-1, 1):
        a.add(tube([(sx * 0.22, -0.25, 0.0), (sx * 0.22, 0.2, 0.0), (sx * 0.22, -0.15, 0.44), (sx * 0.22, 0.2, 0.46), (sx * 0.22, 0.24, 0.86)], 0.013, 6), "metal_black")
    a.add(tube(frame, 0.013, 6), "metal_black")
    a.box("felt_grey", (0.46, 0.42, 0.04), (0, 0.02, 0.47), bevel=0.01)
    a.box("felt_grey", (0.46, 0.03, 0.26), (0, 0.23, 0.72), bevel=0.008, rot=(-0.1, 0, 0))


MORE = {
    "sofa": [(sofa, "Boucle track sofa", "Low boucle two-seater with track arms on a black plinth."),
             (("v1", {"warm_grey": "charcoal", "linen": "felt_grey"}), "Minimal low sofa, charcoal", "The low sofa in charcoal felt.")],
    "armchair": [(armchair, "Sled lounge chair", "Linen lounge block on a black steel sled."),
                 (("v1", {"warm_grey": "boucle"}), "Minimal cube armchair, boucle", "The cube armchair in ivory boucle.")],
    "coffee_table": [(coffee_table, "Travertine drum table", "Round travertine drum coffee table."),
                     (("v2", {"travertine": "concrete"}), "Concrete drum table", "Round concrete drum coffee table.")],
    "side_table": [(side_table, "Concrete cube table", "Concrete cube side table."),
                   (("v1", {"ash": "matte_white"}), "Minimal pedestal table, white", "Round white top on a black stem.")],
    "tv_unit": [(tv_unit, "White open-bay TV board", "Long white board with an open centre bay."),
                (("v2", {"matte_white": "ash"}), "Ash open-bay TV board", "Long ash board with an open centre bay.")],
    "bookshelf": [(bookshelf, "White grid shelf", "White box grid with books, a vase and a sphere."),
                  (("v1", {"ash": "wood_dark"}), "Minimal steel bookshelf, dark oak", "Black frame with dark oak shelves.")],
    "floor_lamp": [(floor_lamp, "Light bar floor lamp", "Slim black light bar on a round base."),
                   (("v1", {"metal_black": "matte_white"}), "Minimal arc lamp, white", "White tube arc lamp.")],
    "table_lamp": [(table_lamp, "Concrete drum lamp", "Concrete base with a white drum shade."),
                   (("v1", {"metal_black": "ash"}), "Minimal globe lamp, ash", "White globe on an ash base.")],
    "rug": [(rug_, "Ivory line rug", "Ivory rug with one charcoal line."),
            (("v1", {"felt_grey": "linen", "warm_grey": "ash"}), "Minimal rug, sand", "The plain rug in sand tones.")],
    "wall_art": [(wall_art, "Line drawing", "A single continuous-line drawing."),
                 (("v1", {"charcoal": "warm_grey", "metal_black": "ash"}), "Minimal print, ash frame", "The block print in an ash frame.")],
    "plant": [(plant, "Snake plant, concrete", "Snake plant in a tall concrete cylinder."),
              (("v2", {"concrete": "metal_black"}), "Snake plant, black", "Snake plant in a black cylinder.")],
    "dining_table": [(dining_table, "Round pedestal table", "Round white top on a black column."),
                     (("v1", {"ash": "matte_white"}), "Minimal dining table, white", "The slab table with a white top.")],
    "dining_chair": [(dining_chair, "Steel and felt chair", "Black steel frame with felt seat and back."),
                     (("v1", {"ash": "wood_dark"}), "Minimal dining chair, dark oak", "The ash chair in dark oak.")],
    "sideboard": [(sideboard, "Low ash sideboard", "Long low ash sideboard with cut-out pulls."),
                  (("v1", {"matte_white": "charcoal"}), "Minimal sideboard, charcoal", "The sideboard in charcoal.")],
    "pendant_lamp": [(pendant_lamp, "Black disc pendant", "Flat black disc pendant."),
                     (("v1", {"matte_white": "metal_black"}), "Minimal pendant, black", "The cylinder pendant in black.")],
    "bed_double": [(bed_double, "Floating box bed", "White box bed with warm grey linen."),
                   (("v1", {"ash": "wood_dark", "warm_grey": "felt_grey"}), "Minimal platform bed, dark oak", "The platform bed in dark oak.")],
    "nightstand": [(nightstand, "Cube bedside", "Small white cube with one drawer."),
                   (("v1", {"matte_white": "ash"}), "Minimal bedside, ash", "The bedside in ash.")],
    "wardrobe": [(wardrobe, "Ash sliding wardrobe", "Two ash sliding doors in a white carcass."),
                 (("v1", {"matte_white": "warm_grey"}), "Minimal wardrobe, grey", "The handleless wardrobe in warm grey.")],
    "dresser": [(dresser, "Low white chest", "Low white six-drawer chest with an ash top."),
                (("v1", {"ash": "matte_white", "wood_dark": "warm_grey"}), "Minimal dresser, white", "The ash dresser in white.")],
    "desk": [(desk, "Trestle desk", "Ash top on black A-frame trestles."),
             (("v1", {"matte_white": "ash"}), "Minimal desk, ash", "The sled desk with an ash top.")],
    "desk_chair": [(desk_chair, "Cantilever chair", "Black steel cantilever chair with felt pads."),
                   (("v1", {"felt_grey": "linen"}), "Minimal task chair, linen", "The task chair in linen felt.")],
}
