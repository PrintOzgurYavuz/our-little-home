"""Modern luxury variants 02 and 03. Imported at the end of style_luxury, so its helpers exist."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, table_top, bed_linen, shade, arc_wall
from families.style_common import rug, framed, plant_in, ceiling_cord, books
from families.style_luxury import _channels, _flutes, _veins


def sofa(a):
    # Deep boucle cloud sofa with rounded modules on a hidden plinth.
    a.box("charcoal", (2.2, 0.9, 0.06), (0, 0, 0.03))
    for k in range(3):
        x = -0.78 + k * 0.78
        a.add(cushion((0.8, 1.05, 0.32), (x, 0, 0.22), round_=0.14, crown=0.15), "boucle")
        a.add(cushion((0.78, 0.82, 0.16), (x, -0.08, 0.44), round_=0.08, crown=0.2), "boucle")
    a.add(cushion((2.35, 0.3, 0.5), (0, 0.38, 0.55), round_=0.14, crown=0.1), "boucle")
    for sx in (-1, 1):
        a.add(cushion((0.3, 1.05, 0.48), (sx * 1.2, 0, 0.36), round_=0.14, crown=0.1), "boucle")
    a.add(cushion((0.42, 0.13, 0.42), (-0.5, 0.15, 0.72), round_=0.06, crown=0.35, rot=(-0.3, 0, 0.1)), "velvet_emerald")


def armchair(a):
    # Wide velvet club chair with a gold sled base.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.38, -0.38, 0.0), (sx * 0.38, 0.38, 0.0)], 0.012, 6), "gold")
    a.box("gold", (0.8, 0.02, 0.02), (0, -0.38, 0.01))
    a.box("gold", (0.8, 0.02, 0.02), (0, 0.38, 0.01))
    upholstered_seat(a, 0.9, 0.85, 0.75, seat_h=0.44, arm="track", arm_w=0.2, arm_h=0.62, back="tight", seats=1,
                     fabric="velvet_navy", legs="none", leg_h=0.03, back_d=0.2, back_round=0.08)


def coffee_table(a):
    # Smoked glass racetrack top on a sculpted travertine block.
    a.add(prism(rounded_rect(0.7, 0.36, 0.17, 8), 0.34, at=(0, 0, 0.17), axis="Z"), "travertine")
    table_top(a, "smoked_glass", 1.3, 0.7, 0.38, t=0.015, shape="racetrack")
    a.add(sphere(0.06, (0.3, 0.1, 0.44), segments=12, rings=8), "gold")
    books(a, -0.35, 0.0, 0.38, 2, ("cream", "velvet_blush"), h=0.22, t=0.035)


def side_table(a):
    # Fluted marble pedestal side table.
    a.add(cylinder(0.2, 0.02, (0, 0, 0.01), segments=28), "marble")
    for k in range(16):
        ang = 2 * math.pi * k / 16
        a.add(cylinder(0.022, 0.48, (math.cos(ang) * 0.1, math.sin(ang) * 0.1, 0.26), segments=6), "marble")
    a.add(cylinder(0.25, 0.03, (0, 0, 0.515), segments=32, bevel=0.006), "marble")


def tv_unit(a):
    # Smoked glass and gold low media console with marble top.
    w, d, h = 1.8, 0.45, 0.5
    leg_set(a, "gold", w, d, 0.1, style="metal", inset=0.03)
    cabinet(a, w, d, h, body="velvet_navy", front="smoked_glass", top="marble", columns=(("glass",), ("glass",), ("glass",)),
            leg_h=0.1, legs="none", handle="bar", handle_mat="gold")
    _veins(a, h + 0.001, w, d, seed=3, n=2)


def bookshelf(a):
    # Walnut wall unit with lit niches and gold rims.
    w, h, d = 1.2, 1.95, 0.38
    a.box("wood_walnut", (w, d, h), (0, 0, h / 2), bevel=0.006)
    for i in range(2):
        for j in range(3):
            x = -w / 4 + i * w / 2
            z = 0.75 + j * 0.4
            a.box("cream", (w / 2 - 0.08, 0.02, 0.33), (x, -d / 2 + 0.1, z))
            a.box("gold", (w / 2 - 0.06, 0.01, 0.012), (x, -d / 2 - 0.004, z + 0.17))
            a.box("lamp_glow", (w / 2 - 0.12, 0.004, 0.006), (x, -d / 2 + 0.11, z + 0.15))
    _flutes(a, 0, -d / 2 - 0.006, 0.29, w - 0.04, 0.5)
    a.add(lathe([(0.05, 0.0), (0.09, 0.1), (0.04, 0.24), (0.05, 0.26)], at=(-0.3, -0.1, 0.6), segments=16), "velvet_emerald")
    books(a, 0.1, -0.1, 0.6, 5, ("cream", "velvet_navy", "velvet_blush"), h=0.26)
    a.add(torus(0.08, 0.02, at=(0.3, -0.1, 1.08), segments=20, minor_segments=6, rot=(math.pi / 2, 0, 0)), "gold")
    a.add(sphere(0.08, (-0.3, -0.1, 1.08), segments=14, rings=8), "marble")


def floor_lamp(a):
    # Stacked opal globe floor lamp on a marble base.
    a.add(cylinder(0.14, 0.04, (0, 0, 0.02), segments=28), "marble")
    a.add(cylinder(0.012, 1.4, (0, 0, 0.74), segments=8), "gold")
    for z, r in ((1.0, 0.09), (1.25, 0.11), (1.52, 0.13)):
        a.add(sphere(r, (0, 0, z), segments=16, rings=10), "lamp_glow")
        a.add(torus(0.025, 0.006, at=(0, 0, z - r), segments=10, minor_segments=3), "gold")


def table_lamp(a):
    # Gold mushroom lamp with an opal dome.
    a.add(cylinder(0.08, 0.015, (0, 0, 0.0075), segments=24), "gold")
    a.add(cylinder(0.01, 0.3, (0, 0, 0.16), segments=8), "gold")
    a.add(lathe([(0.0, 0.3), (0.16, 0.3), (0.14, 0.36), (0.07, 0.41), (0.0, 0.42)], segments=28), "lamp_glow")
    a.add(torus(0.16, 0.006, at=(0, 0, 0.3), segments=28, minor_segments=4), "gold")


def rug_(a):
    # Blush rug with a cream marbled swirl.
    rug(a, 2.6, 1.8, "velvet_blush")
    for k in range(4):
        pts = [(-1.1 + 2.2 * t / 20, -0.6 + 0.3 * k + 0.15 * math.sin(t * 0.6 + k), 0.0135) for t in range(21)]
        a.add(tube(pts, 0.03 - 0.005 * k, 3, caps=False), "cream")


def wall_art(a):
    # Arched floor mirror style wall mirror in a gold frame.
    arch = [(0.35, 0.0), (0.35, 0.9)] + [(math.cos(math.pi * t / 16) * 0.35, 0.9 + math.sin(math.pi * t / 16) * 0.35) for t in range(17)] + [(-0.35, 0.9), (-0.35, 0.0)]
    a.add(prism(arch, 0.03, at=(0, 0, 0), axis="Y"), "gold")
    a.add(prism([(x * 0.92, z * 0.96 + 0.02) for x, z in arch], 0.006, at=(0, -0.018, 0), axis="Y"), "mirror")


def plant(a):
    # Bird of paradise in a ribbed black planter with a gold rim.
    plant_in(a, "palm", "charcoal", seed=141, scale=1.2, pot_shape="cylinder", pot_r=0.22, pot_h=0.42)
    a.add(torus(0.22, 0.01, at=(0, 0, 0.42), segments=28, minor_segments=4), "gold")


def dining_table(a):
    # Round travertine table on a fluted drum base.
    a.add(cylinder(0.3, 0.72, (0, 0, 0.36), segments=32), "travertine")
    for k in range(20):
        ang = 2 * math.pi * k / 20
        a.add(cylinder(0.04, 0.72, (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.36), segments=6), "travertine")
    table_top(a, "travertine", 1.3, 1.3, 0.76, t=0.04, shape="round", segments=48)


def dining_chair(a):
    # Boucle barrel dining chair on gold legs.
    leg_set(a, "gold", 0.46, 0.46, 0.4, style="tapered", inset=0.06, thick=0.035)
    a.add(cylinder(0.27, 0.1, (0, 0, 0.45), segments=24, bevel=0.03), "boucle")
    a.add(arc_wall(0.29, 0.21, 0.4, 0.8, -0.1, math.pi + 0.1, segments=18), "boucle")


def sideboard(a):
    # Lacquered blush sideboard with arched gold handles on a marble plinth.
    w, d, h = 1.7, 0.46, 0.78
    a.box("marble", (w - 0.08, d - 0.06, 0.08), (0, 0, 0.04))
    a.box("velvet_blush", (w, d, h - 0.08), (0, 0, 0.08 + (h - 0.08) / 2), bevel=0.01)
    for k in range(4):
        x = -w / 2 + w / 8 + k * w / 4
        a.box("velvet_blush", (w / 4 - 0.015, 0.012, h - 0.16), (x, -d / 2 - 0.006, 0.08 + (h - 0.08) / 2))
        a.add(torus(0.05, 0.007, at=(x + (0.16 if k % 2 == 0 else -0.16), -d / 2 - 0.02, 0.45), segments=16, minor_segments=4, rot=(math.pi / 2, 0, 0)), "gold")
    a.box("gold", (w + 0.01, d + 0.01, 0.015), (0, 0, h + 0.0075))
    a.add(lathe([(0.06, 0.0), (0.11, 0.12), (0.06, 0.32), (0.08, 0.36)], at=(0.5, 0.0, h + 0.015), segments=18), "marble")


def pendant_lamp(a):
    # Linear gold chandelier with a row of opal globes.
    for x in (-0.5, 0.5):
        a.add(cylinder(0.003, 0.5, (x, 0, 0.75), segments=4), "gold")
    a.box("gold", (1.2, 0.05, 0.03), (0, 0, 0.5))
    a.box("gold", (1.2, 0.08, 0.02), (0, 0, 0.99))
    for k in range(7):
        x = -0.54 + k * 0.18
        a.add(cylinder(0.006, 0.08, (x, 0, 0.45), segments=6), "gold")
        a.add(sphere(0.07, (x, 0, 0.35), segments=12, rings=7), "lamp_glow")


def bed_double(a):
    # Navy velvet bed with a curved wingback headboard and gold trim.
    w, l = 1.6, 2.1
    a.box("velvet_navy", (w + 0.14, l, 0.32), (0, 0, 0.2), bevel=0.05)
    a.box("gold", (w + 0.15, l + 0.01, 0.015), (0, 0, 0.05))
    bed_linen(a, w, l, 0.55, duvet="cream", sheet="white_paint", pillows=("velvet_navy", "cream"), throw="velvet_blush")
    a.add(arc_wall(1.3, 1.18, 0.04, 1.3, math.pi / 2 - 0.65, math.pi / 2 + 0.65, segments=20), "velvet_navy")


def nightstand(a):
    # Round marble drum bedside with a gold base ring.
    a.add(cylinder(0.24, 0.5, (0, 0, 0.27), segments=32), "marble")
    a.add(cylinder(0.2, 0.02, (0, 0, 0.01), segments=28), "gold")
    a.add(torus(0.24, 0.008, at=(0, 0, 0.52), segments=32, minor_segments=4), "gold")
    a.add(lathe([(0.04, 0.0), (0.06, 0.06), (0.03, 0.16), (0.04, 0.18)], at=(0.08, 0.04, 0.52), segments=14), "smoked_glass")


def wardrobe(a):
    # Mirrored wardrobe: two mirror doors and a walnut frame with gold pulls.
    w, d, h = 1.4, 0.62, 2.15
    a.box("wood_walnut", (w, d, h - 0.06), (0, 0, 0.06 + (h - 0.06) / 2), bevel=0.006)
    a.box("gold", (w - 0.08, d - 0.08, 0.06), (0, 0, 0.03))
    for sx in (-1, 1):
        a.box("mirror", (w / 2 - 0.06, 0.008, h - 0.2), (sx * w / 4, -d / 2 - 0.004, 0.06 + (h - 0.06) / 2))
        a.add(cylinder(0.01, 0.5, (sx * 0.06, -d / 2 - 0.025, 1.1), segments=8), "gold")


def dresser(a):
    # Curved front walnut dresser with gold knobs and a marble top.
    w, d, h = 1.3, 0.48, 0.8
    leg_set(a, "gold", w, d, 0.12, style="tapered", inset=0.08, thick=0.035)
    a.add(prism(rounded_rect(w, d, 0.2, 6), h - 0.15, at=(0, 0, 0.12 + (h - 0.15) / 2), axis="Z"), "wood_walnut")
    a.add(prism(rounded_rect(w + 0.02, d + 0.02, 0.21, 6), 0.03, at=(0, 0, h - 0.015), axis="Z"), "marble")
    for k in range(3):
        z = 0.22 + k * 0.18
        a.box("wood_walnut", (w - 0.42, 0.006, 0.006), (0, -d / 2 - 0.002, z + 0.09))
        for sx in (-1, 1):
            a.add(sphere(0.018, (sx * 0.2, -d / 2 - 0.012, z), segments=10, rings=6), "gold")


def desk(a):
    # Walnut desk with a leather inset and waterfall gold-edged sides.
    w, d, h = 1.4, 0.65, 0.76
    for sx in (-1, 1):
        a.box("wood_walnut", (0.04, d, h), (sx * (w / 2 - 0.02), 0, h / 2), bevel=0.006)
        a.box("gold", (0.042, 0.012, h), (sx * (w / 2 - 0.02), -d / 2 - 0.004, h / 2))
    a.box("wood_walnut", (w, d, 0.04), (0, 0, h - 0.02), bevel=0.006)
    a.box("leather_dark", (w - 0.2, d - 0.2, 0.004), (0, 0, h + 0.002))
    a.box("wood_walnut", (w - 0.08, 0.02, 0.3), (0, d / 2 - 0.01, h - 0.2))
    a.add(cylinder(0.06, 0.02, (0.5, 0.18, h + 0.01), segments=16), "marble")
    a.add(cylinder(0.008, 0.25, (0.5, 0.18, h + 0.14), segments=6), "gold")
    a.add(sphere(0.07, (0.5, 0.18, h + 0.32), segments=12, rings=7), "lamp_glow")


def desk_chair(a):
    # Blush velvet tufted desk chair on gold castor legs.
    leg_set(a, "gold", 0.5, 0.5, 0.42, style="tapered", inset=0.05, thick=0.035)
    a.add(cushion((0.52, 0.5, 0.1), (0, 0, 0.47), round_=0.04, crown=0.25), "velvet_blush")
    _channels(a, 0.28, 0.22, 0.48, 0.86, 0.1, math.pi - 0.1, 7, "velvet_blush")


MORE = {
    "sofa": [(sofa, "Boucle cloud sofa", "Deep boucle cloud sofa with an emerald pillow."),
             (("v1", {"velvet_emerald": "velvet_navy", "velvet_navy": "velvet_emerald"}), "Curved sofa, navy", "The curved channel sofa in navy velvet.")],
    "armchair": [(armchair, "Velvet club chair", "Navy velvet club chair on a gold sled base."),
                 (("v1", {"velvet_blush": "velvet_emerald"}), "Shell chair, emerald", "The shell chair in emerald velvet.")],
    "coffee_table": [(coffee_table, "Travertine and glass table", "Smoked glass top on a travertine block."),
                     (("v1", {"marble": "travertine", "gold": "brass"}), "Nesting tables, travertine", "The nesting tables in travertine and brass.")],
    "side_table": [(side_table, "Fluted marble table", "Fluted marble pedestal side table."),
                   (("v2", {"marble": "travertine"}), "Fluted travertine table", "Fluted travertine pedestal side table.")],
    "tv_unit": [(tv_unit, "Glass front console", "Navy console with smoked glass doors and a marble top."),
                (("v1", {"wood_walnut": "velvet_navy"}), "Fluted console, navy", "The fluted console lacquered navy.")],
    "bookshelf": [(bookshelf, "Lit niche wall unit", "Walnut wall unit with lit niches and gold rims."),
                  (("v1", {"smoked_glass": "glass"}), "Gold etagere, clear glass", "The étagère with clear glass shelves.")],
    "floor_lamp": [(floor_lamp, "Stacked globe lamp", "Three opal globes on a gold stem with a marble base."),
                   (("v1", {"marble": "charcoal", "gold": "brass"}), "Arc lamp, black base", "The arc lamp with a black base.")],
    "table_lamp": [(table_lamp, "Gold mushroom lamp", "Gold mushroom lamp with an opal dome."),
                   (("v1", {"marble": "charcoal"}), "Globe lamp, black base", "The globe lamp on a black base.")],
    "rug": [(rug_, "Blush marbled rug", "Blush rug with cream swirls."),
            (("v1", {"velvet_navy": "velvet_emerald"}), "Deco rug, emerald", "The deco rug in emerald.")],
    "wall_art": [(wall_art, "Arched gold mirror", "Arched wall mirror in a gold frame."),
                 (("v1", {"velvet_blush": "velvet_navy", "velvet_emerald": "velvet_blush"}), "Gallery canvas, navy", "The canvas with navy and blush shapes.")],
    "plant": [(plant, "Bird of paradise, black", "Bird of paradise in a black planter with a gold rim."),
              (("v1", {"matte_white": "charcoal"}), "Olive, black planter", "The olive tree in a black planter.")],
    "dining_table": [(dining_table, "Fluted travertine table", "Round travertine table on a fluted drum."),
                     (("v1", {"marble": "travertine"}), "Oval table, travertine", "The oval table in travertine.")],
    "dining_chair": [(dining_chair, "Boucle barrel chair", "Boucle barrel chair on gold legs."),
                     (("v1", {"velvet_navy": "velvet_blush"}), "Channel chair, blush", "The channel chair in blush.")],
    "sideboard": [(sideboard, "Blush lacquer sideboard", "Blush sideboard with gold ring handles."),
                  (("v2", {"velvet_blush": "velvet_emerald"}), "Lacquer sideboard, emerald", "Emerald sideboard with gold rings.")],
    "pendant_lamp": [(pendant_lamp, "Linear globe chandelier", "Gold bar chandelier with seven opal globes."),
                     (("v1", {"gold": "brass"}), "Ring chandelier, brass", "The ring chandelier in brass.")],
    "bed_double": [(bed_double, "Wingback velvet bed", "Navy velvet bed with a curved wingback headboard."),
                   (("v1", {"velvet_blush": "velvet_emerald"}), "Channel bed, emerald", "The channel bed in emerald velvet.")],
    "nightstand": [(nightstand, "Marble drum bedside", "Round marble drum with a gold base."),
                   (("v2", {"marble": "travertine"}), "Travertine drum bedside", "Round travertine drum with a gold base.")],
    "wardrobe": [(wardrobe, "Mirrored wardrobe", "Walnut wardrobe with two mirror doors."),
                 (("v1", {"wood_walnut": "velvet_navy"}), "Glass wardrobe, navy", "The glass door wardrobe in navy.")],
    "dresser": [(dresser, "Curved walnut dresser", "Curved front dresser with gold knobs and marble top."),
                (("v1", {"velvet_navy": "velvet_emerald"}), "Lacquer dresser, emerald", "The lacquer dresser in emerald.")],
    "desk": [(desk, "Leather inset desk", "Walnut desk with a leather inset and gold edges."),
             (("v1", {"marble": "travertine"}), "Marble desk, travertine", "The writing desk with a travertine top.")],
    "desk_chair": [(desk_chair, "Tufted velvet desk chair", "Blush channel-tufted chair on gold legs."),
                   (("v1", {"velvet_emerald": "velvet_navy"}), "Swivel chair, navy", "The swivel tub chair in navy.")],
}
