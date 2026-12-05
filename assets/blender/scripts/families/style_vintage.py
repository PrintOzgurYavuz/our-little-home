"""Style library 9: vintage, 1900s to 1940s. Art deco walnut with rounded ends,
stepped forms and chrome bands, mixed with painted shabby-chic pieces in chalk
white and faded rose."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, leg_set, turned_leg, table_top, bed_linen, shade, arc_wall
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "vintage", "vintage"


def _round_case(a, w, d, h, z0, mat="wood_walnut"):
    """Deco case with fully rounded ends, centred at x=0."""
    a.add(prism(rounded_rect(w, d, d / 2 - 0.001, 8), h, at=(0, 0, z0 + h / 2), axis="Z"), mat)


def _bands(a, w, d, zs, mat="chrome", r=0.006):
    """Horizontal metal bands wrapping the front and round ends of a deco case."""
    rr = d / 2
    cx = w / 2 - rr
    for z in zs:
        pts = [(-cx + math.cos(ang) * (rr + 0.004), math.sin(ang) * (rr + 0.004), z)
               for ang in (math.pi - math.pi / 2 * k / 8 for k in range(9))]
        pts += [(cx + math.cos(ang) * (rr + 0.004), math.sin(ang) * (rr + 0.004), z)
                for ang in (-math.pi / 2 + math.pi / 2 * k / 8 for k in range(9))]
        a.add(tube(pts, r, 4), mat)


def _stepped(a, w, d, z0, steps, mat):
    """Ziggurat plinth: steps of (inset, height) from the bottom up."""
    z = z0
    for inset, h in steps:
        a.box(mat, (w - 2 * inset, d - 2 * inset, h), (0, 0, z + h / 2), bevel=0.004)
        z += h
    return z


def sofa(a):
    # Shabby-chic camelback sofa in faded rose with rolled arms and a pleated skirt.
    w, d = 2.0, 0.9
    upholstered_seat(a, w, d, 0.62, seat_h=0.45, arm="roll", arm_w=0.18, arm_h=0.66, back="tight", seats=2,
                     fabric="faded_rose", legs="none", leg_h=0.06, back_d=0.2)
    hump = [(-(w / 2 - 0.18), 0.0)] + [(-(w / 2 - 0.18) + (w - 0.36) * k / 16, 0.12 + 0.2 * math.sin(math.pi * k / 16) ** 1.5) for k in range(17)] + [((w / 2 - 0.18), 0.0)]
    a.add(prism(hump, 0.18, at=(0, d / 2 - 0.1, 0.56), axis="Y"), "faded_rose")
    for k in range(22):
        x = -w / 2 + 0.05 + k * (w - 0.1) / 21
        a.box("faded_rose", ((w - 0.1) / 21 + 0.004, 0.02, 0.17), (x, -d / 2 - 0.01 - 0.008 * (k % 2), 0.095), bevel=0.006)
    a.box("faded_rose", (w, d + 0.02, 0.03), (0, 0, 0.2), bevel=0.01)
    for sx in (-1, 1):
        a.add(cushion((0.4, 0.13, 0.38), (sx * 0.5, 0.15, 0.66), round_=0.06, crown=0.35, rot=(-0.3, 0, sx * 0.15)), "chalk_white")


def armchair(a):
    # Art deco leather club chair: rounded barrel arms and a low back.
    a.add(lathe([(0.0, 0.0), (0.4, 0.0), (0.42, 0.03), (0.42, 0.06), (0.0, 0.06)], segments=32), "wood_walnut")
    a.add(arc_wall(0.43, 0.27, 0.06, 0.66, -0.55, math.pi + 0.55, segments=24), "leather_tan")
    for sx in (-1, 1):
        a.add(cylinder(0.09, 0.62, (sx * 0.34, -0.12, 0.6), segments=16, axis="Y", bevel=0.03), "leather_tan")
    a.add(cylinder(0.36, 0.3, (0, -0.04, 0.21), segments=28, bevel=0.03), "leather_tan")
    a.add(cushion((0.52, 0.56, 0.12), (0, -0.08, 0.42), round_=0.05, crown=0.25), "leather_tan")
    for k in range(6):
        ang = -0.2 + (math.pi + 0.4) * k / 5
        a.add(sphere(0.01, (math.cos(ang) * 0.432, math.sin(ang) * 0.432, 0.1), segments=6, rings=4), "brass")


def coffee_table(a):
    # Deco racetrack coffee table: walnut top with a black edge band on a stepped plinth.
    w, d, h = 1.15, 0.6, 0.42
    _round_case(a, w * 0.55, d * 0.45, 0.06, 0.0, "metal_black")
    _round_case(a, w * 0.45, d * 0.35, h - 0.1, 0.06, "wood_walnut")
    _round_case(a, w, d, 0.04, h - 0.04, "wood_walnut")
    _round_case(a, w + 0.01, d + 0.01, 0.012, h - 0.03, "metal_black")
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.06, 0.02), (0.11, 0.06), (0.1, 0.06), (0.0, 0.02)], at=(0.25, 0.05, h), segments=20), "glass")
    books(a, -0.3, 0.0, h, 2, ("deco_green", "faded_rose"), h=0.22, t=0.035)


def side_table(a):
    # Painted shabby-chic side table with turned legs, a scalloped apron and a lace doily.
    leg_set(a, "chalk_white", 0.45, 0.45, 0.56, style="turned", inset=0.04, thick=0.045)
    a.add(cylinder(0.27, 0.03, (0, 0, 0.585), segments=32, bevel=0.008), "chalk_white")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        a.add(sphere(0.05, (math.cos(ang) * 0.2, math.sin(ang) * 0.2, 0.55), scale=(1, 0.2, 0.6), segments=8, rings=5, rot=(0, 0, ang + math.pi / 2)), "chalk_white")
    a.add(cylinder(0.12, 0.003, (0, 0, 0.6015), segments=16), "macrame")
    for k in range(16):
        ang = 2 * math.pi * k / 16
        a.add(cylinder(0.02, 0.003, (math.cos(ang) * 0.125, math.sin(ang) * 0.125, 0.6015), segments=8), "macrame")
    a.add(lathe([(0.03, 0.0), (0.05, 0.04), (0.03, 0.1), (0.04, 0.12)], at=(0, 0, 0.6), segments=14), "glass")
    for k in range(3):
        a.add(sphere(0.03, (math.cos(k * 2) * 0.02, math.sin(k * 2) * 0.02, 0.75 + 0.02 * k), segments=8, rings=5), "flower_pink")


def tv_unit(a):
    # Deco radiogram console: rounded walnut case, chrome bands, a speaker grille and a cathedral radio.
    w, d, h = 1.5, 0.45, 0.62
    _stepped(a, w * 0.8, d * 0.75, 0.0, ((0.0, 0.04), (0.02, 0.04)), "metal_black")
    _round_case(a, w, d, h - 0.08, 0.08, "wood_walnut")
    _bands(a, w, d, (0.16, h - 0.08), "chrome")
    for k in range(9):
        a.box("ash", (0.012, 0.01, 0.26), (-0.12 + k * 0.03, -d / 2 - 0.004, 0.36))
    for sx in (-1, 1):
        a.box("wood_walnut", (0.34, 0.01, 0.3), (sx * 0.38, -d / 2 - 0.004, 0.36), bevel=0.003)
        a.add(sphere(0.018, (sx * 0.24, -d / 2 - 0.015, 0.36), segments=8, rings=5), "chrome")
    x0 = 0.35
    arch = [(0.16, 0.0)] + [(math.cos(math.pi * k / 16) * 0.16, 0.16 + math.sin(math.pi * k / 16) * 0.18) for k in range(17)] + [(-0.16, 0.0)]
    a.add(prism(arch, 0.16, at=(x0, 0.02, h), axis="Y"), "wood_walnut")
    arch2 = [(0.1, 0.0)] + [(math.cos(math.pi * k / 12) * 0.1, 0.1 + math.sin(math.pi * k / 12) * 0.11) for k in range(13)] + [(-0.1, 0.0)]
    a.add(prism(arch2, 0.01, at=(x0, -0.065, h + 0.08), axis="Y"), "linen")
    for k in range(3):
        a.add(cylinder(0.014, 0.012, (x0 - 0.05 + 0.05 * k, -0.065, h + 0.04), segments=10, axis="Y"), "cream")


def bookshelf(a):
    # Deco waterfall bookcase: stepped rounded sides, three shelves of books and a bust.
    w, d, h = 1.0, 0.32, 1.5
    for sx in (-1, 1):
        prof = [(0.0, 0.0), (d, 0.0), (d, h), (d * 0.5, h), (d * 0.5, h - 0.25), (0.0, h - 0.25)]
        a.add(prism([(y - d / 2, z) for y, z in prof], 0.04, at=(sx * (w / 2 - 0.02), 0, 0), axis="X"), "wood_walnut")
    a.box("wood_walnut", (w - 0.08, 0.02, h - 0.3), (0, d / 2 - 0.01, (h - 0.3) / 2 + 0.05))
    for i, z in enumerate((0.05, 0.45, 0.85, 1.22)):
        a.box("wood_walnut", (w - 0.08, d - 0.02, 0.025), (0, -0.01, z))
        if i < 3:
            books(a, -0.42 + 0.05 * i, 0.0, z + 0.0125, 14 - 3 * i, ("deco_green", "faded_rose", "leather_tan", "cream", "charcoal"), h=0.3, t=0.032)
    a.add(lathe([(0.06, 0.0), (0.06, 0.03), (0.03, 0.05), (0.04, 0.12), (0.0, 0.13)], at=(0.25, 0.0, 0.8625), segments=14), "ceramic_white")
    a.add(sphere(0.055, (0.25, 0.0, 1.03), scale=(0.85, 0.95, 1.15), segments=12, rings=8), "ceramic_white")
    a.add(lathe([(0.05, 0.0), (0.07, 0.08), (0.04, 0.18), (0.05, 0.2)], at=(-0.25, 0.0, 1.2325), segments=14), "deco_green")


def floor_lamp(a):
    # Deco torchère uplighter: stepped black base, chrome stem and a frosted glass bowl.
    _stepped(a, 0.36, 0.36, 0.0, ((0.0, 0.03), (0.05, 0.03), (0.1, 0.03)), "metal_black")
    a.add(cylinder(0.014, 1.5, (0, 0, 0.84), segments=10), "chrome")
    for z in (0.4, 0.9, 1.3):
        a.add(cylinder(0.022, 0.02, (0, 0, z), segments=12), "chrome")
    a.add(lathe([(0.02, 0.0), (0.12, 0.05), (0.22, 0.13), (0.23, 0.14), (0.0, 0.14)], at=(0, 0, 1.58), segments=28, cap_top=False), "lampshade")
    a.add(cylinder(0.2, 0.004, (0, 0, 1.71), segments=24), "lamp_glow")
    a.add(torus(0.225, 0.006, at=(0, 0, 1.72), segments=28, minor_segments=4), "chrome")


def table_lamp(a):
    # Leaded-glass dome lamp: segmented dome in green, rose and amber on a bronze base.
    a.add(lathe([(0.0, 0.0), (0.1, 0.0), (0.1, 0.02), (0.06, 0.04), (0.03, 0.08)], segments=20), "wood_dark")
    a.add(lathe([(0.015, 0.0), (0.015, 0.22), (0.03, 0.24), (0.012, 0.26)], at=(0, 0, 0.08), segments=10), "wood_dark")
    rows = (("deco_green", 0.22, 0.0), ("mustard", 0.19, 0.06), ("faded_rose", 0.14, 0.11), ("deco_green", 0.07, 0.15))
    for mat, r, dz in rows:
        r2 = max(0.02, r - 0.05)
        a.add(lathe([(r, 0.0), (r2, 0.06)], at=(0, 0, 0.3 + dz), segments=16, cap_bottom=False, cap_top=False), mat)
        a.add(torus(r, 0.004, at=(0, 0, 0.3 + dz), segments=16, minor_segments=3), "wood_dark")
    for k in range(16):
        ang = 2 * math.pi * k / 16
        a.add(tube([(math.cos(ang) * 0.22, math.sin(ang) * 0.22, 0.3), (math.cos(ang) * 0.02, math.sin(ang) * 0.02, 0.51)], 0.003, 3, caps=False), "wood_dark")
    a.add(cylinder(0.2, 0.003, (0, 0, 0.31), segments=16), "lamp_glow")
    a.add(sphere(0.02, (0, 0, 0.52), segments=8, rings=5), "wood_dark")


def rug_(a):
    # Art deco rug: cream field, black stepped border and gold fan corners.
    rug(a, 2.4, 1.6, "cream", border="charcoal")
    for sx in (-1, 1):
        for sy in (-1, 1):
            for r, mat in ((0.36, "charcoal"), (0.3, "mustard"), (0.22, "charcoal"), (0.14, "deco_green")):
                fan = [(0.0, 0.0)] + [(-sx * math.cos(math.pi / 2 * t / 8) * r, -sy * math.sin(math.pi / 2 * t / 8) * r) for t in range(9)]
                a.add(prism(fan, 0.003, at=(sx * 1.08, sy * 0.68, 0.0135 + (0.36 - r) * 0.004), axis="Z"), mat)
    for k in range(3):
        a.box("charcoal", (0.9 - 0.25 * k, 0.012, 0.003), (0, 0.15 + 0.08 * k, 0.0135))
        a.box("charcoal", (0.9 - 0.25 * k, 0.012, 0.003), (0, -0.15 - 0.08 * k, 0.0135))
    a.add(prism([(0, -0.12), (0.2, 0), (0, 0.12), (-0.2, 0)], 0.003, at=(0, 0, 0.0135), axis="Z"), "mustard")


def wall_art(a):
    # Sunburst mirror: round mirror in a gilt ring with long alternating rays.
    z = 0.45
    a.add(cylinder(0.2, 0.03, (0, 0, z), segments=32, axis="Y"), "gold")
    a.add(cylinder(0.17, 0.006, (0, -0.018, z), segments=32, axis="Y"), "mirror")
    for k in range(24):
        ang = 2 * math.pi * k / 24
        L = 0.45 if k % 2 == 0 else 0.33
        a.add(tube([(math.cos(ang) * 0.2, 0.0, z + math.sin(ang) * 0.2), (math.cos(ang) * L, 0.0, z + math.sin(ang) * L)], 0.008 if k % 2 == 0 else 0.006, 4), "gold")
        if k % 2 == 0:
            a.add(sphere(0.016, (math.cos(ang) * (L + 0.01), 0.0, z + math.sin(ang) * (L + 0.01)), segments=6, rings=4), "gold")


def plant(a):
    # Aspidistra-style plant in a green glazed urn on a fluted column stand.
    a.add(lathe([(0.17, 0.0), (0.17, 0.03), (0.13, 0.05), (0.1, 0.08), (0.1, 0.62), (0.13, 0.65), (0.17, 0.67), (0.17, 0.7)], segments=16), "chalk_white")
    for k in range(12):
        ang = 2 * math.pi * k / 12
        a.add(cylinder(0.012, 0.52, (math.cos(ang) * 0.1, math.sin(ang) * 0.1, 0.35), segments=4), "chalk_white")
    import bmesh
    from mathutils import Vector
    start = len(a.parts)
    plant_in(a, "monstera", "deco_green", seed=51, scale=0.85, pot_shape="footed", pot_r=0.15, pot_h=0.24)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0, 0, 0.7)), verts=bm.verts)


def dining_table(a):
    # Painted chalk-white round pedestal table with a turned column and four scrolled feet.
    a.add(cylinder(0.55, 0.04, (0, 0, 0.74), segments=40, bevel=0.01), "chalk_white")
    a.add(torus(0.5, 0.012, at=(0, 0, 0.71), segments=40, minor_segments=4), "chalk_white")
    a.add(lathe([(0.06, 0.12), (0.1, 0.16), (0.07, 0.24), (0.1, 0.36), (0.06, 0.52), (0.08, 0.66), (0.07, 0.72)], segments=16), "chalk_white")
    for k in range(4):
        ang = 2 * math.pi * k / 4 + math.pi / 4
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.05, s * 0.05, 0.2), (c * 0.2, s * 0.2, 0.1), (c * 0.33, s * 0.33, 0.03), (c * 0.37, s * 0.37, 0.05)], 0.028, 6), "chalk_white")
        a.add(sphere(0.035, (c * 0.37, s * 0.37, 0.035), segments=8, rings=5), "chalk_white")
    a.add(lathe([(0.04, 0.0), (0.07, 0.06), (0.05, 0.14), (0.06, 0.16)], at=(0, 0, 0.76), segments=14), "glass")
    for k in range(5):
        a.add(sphere(0.04, (math.cos(k * 1.26) * 0.04, math.sin(k * 1.26) * 0.04, 0.95), segments=8, rings=5), ("flower_pink", "flower_cream")[k % 2])


def dining_chair(a):
    # Bentwood café chair: black steamed-wood loops and a round cane seat.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.2, -0.2, 0.0), (sx * 0.18, -0.18, 0.44)], 0.014, 8), "metal_black")
        a.add(tube([(sx * 0.17, 0.2, 0.0), (sx * 0.17, 0.17, 0.44), (sx * 0.16, 0.2, 0.7), (sx * 0.12, 0.24, 0.9)], 0.014, 8), "metal_black")
    loop = [(math.cos(math.pi * k / 12) * 0.12, 0.24 + 0.0 * k, 0.9 + math.sin(math.pi * k / 12) * 0.06) for k in range(13)]
    a.add(tube(loop, 0.014, 8), "metal_black")
    inner = [(math.cos(math.pi * k / 12) * 0.1, 0.205, 0.5 + 0.12 + math.sin(math.pi * k / 12) * 0.12) for k in range(13)]
    a.add(tube(inner, 0.011, 6), "metal_black")
    a.add(torus(0.21, 0.016, at=(0, 0, 0.45), segments=28, minor_segments=6), "metal_black")
    a.add(cylinder(0.2, 0.012, (0, 0, 0.455), segments=28), "rattan")
    a.add(torus(0.2, 0.01, at=(0, 0, 0.2), segments=24, minor_segments=5), "metal_black")


def sideboard(a):
    # Deco walnut sideboard with rounded ends, chrome bands and bar handles, on a black plinth.
    w, d, h = 1.6, 0.48, 0.86
    _stepped(a, w * 0.85, d * 0.8, 0.0, ((0.0, 0.05), (0.02, 0.04)), "metal_black")
    _round_case(a, w, d, h - 0.09, 0.09, "wood_walnut")
    _bands(a, w, d, (0.14, h - 0.04), "chrome")
    for sx in (-1, 0, 1):
        a.box("wood_walnut", (0.38, 0.01, 0.56), (sx * 0.4, -d / 2 - 0.004, 0.45), bevel=0.003)
        a.add(cylinder(0.008, 0.24, (sx * 0.4 + (0.15 if sx <= 0 else -0.15), -d / 2 - 0.03, 0.45), segments=8), "chrome")
    for k in range(5):
        a.box("ash", (0.016, 0.006, 0.4), (-0.06 + 0.03 * k, -d / 2 - 0.01, 0.45))
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.07, 0.02), (0.15, 0.08), (0.14, 0.08), (0.0, 0.02)], at=(0.45, 0.0, h), segments=20), "glass")
    a.add(lathe([(0.06, 0.0), (0.1, 0.06), (0.04, 0.2), (0.06, 0.24)], at=(-0.45, 0.0, h), segments=16), "deco_green")


def pendant_lamp(a):
    # Deco tiered frosted-glass pendant with chrome rods.
    ceiling_cord(a, 1.0, 0.62, canopy="chrome", cord="chrome")
    for k, (r, z) in enumerate(((0.3, 0.35), (0.22, 0.45), (0.14, 0.54))):
        a.add(lathe([(r, 0.0), (r - 0.02, 0.03), (r - 0.06, 0.06), (0.0, 0.06)], at=(0, 0, z), segments=28, cap_bottom=False), "lampshade")
        a.add(torus(r, 0.006, at=(0, 0, z), segments=28, minor_segments=4), "chrome")
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 0.62), (math.cos(ang) * 0.29, math.sin(ang) * 0.29, 0.35)], 0.005, 4), "chrome")
    a.add(sphere(0.06, (0, 0, 0.33), segments=12, rings=7), "lamp_glow")
    a.add(sphere(0.02, (0, 0, 0.28), segments=8, rings=5), "chrome")


def bed_double(a):
    # Brass bedstead: tubular head and foot rails with ball finials and a faded rose quilt.
    w, l = 1.5, 2.05
    bed_linen(a, w - 0.04, l - 0.06, 0.58, duvet="faded_rose", sheet="chalk_white", pillows=("chalk_white", "chalk_white"),
              throw="cream", extra_pillows=("faded_rose",))
    a.box("metal_black", (w - 0.04, l - 0.1, 0.06), (0, 0, 0.32))
    for sy, ht in ((1, 1.3), (-1, 0.85)):
        y = sy * l / 2
        for sx in (-1, 1):
            a.add(cylinder(0.025, ht, (sx * w / 2, y, ht / 2), segments=12), "brass")
            a.add(sphere(0.045, (sx * w / 2, y, ht + 0.03), segments=12, rings=8), "brass")
        for z in (0.36, ht - 0.05):
            a.add(cylinder(0.018, w, (0, y, z), segments=10, axis="X"), "brass")
        n = 9
        for k in range(1, n):
            x = -w / 2 + w * k / n
            top = ht - 0.05 - (0.12 * math.sin(math.pi * k / n) if sy > 0 else 0.0)
            a.add(cylinder(0.009, top - 0.36, (x, y, 0.36 + (top - 0.36) / 2), segments=8), "brass")
        if sy > 0:
            arc = [(-w / 2 + w * k / 20, y, ht - 0.05 + 0.18 * math.sin(math.pi * k / 20)) for k in range(21)]
            a.add(tube(arc, 0.016, 8), "brass")


def nightstand(a):
    # Painted shabby-chic bedside: curved apron, one drawer, glass knob and a shelf.
    w, d, h = 0.48, 0.38, 0.66
    leg_set(a, "chalk_white", w, d, h - 0.03, style="turned", inset=0.03, thick=0.04)
    a.box("chalk_white", (w - 0.04, d - 0.04, 0.14), (0, 0, h - 0.1), bevel=0.004)
    a.box("chalk_white", (w + 0.03, d + 0.03, 0.025), (0, 0, h - 0.0125), bevel=0.006)
    a.box("chalk_white", (w - 0.08, 0.014, 0.1), (0, -d / 2 + 0.013, h - 0.1), bevel=0.004)
    a.add(sphere(0.018, (0, -d / 2 - 0.006, h - 0.1), segments=10, rings=6), "glass")
    curve = [(-(w - 0.06) / 2, 0.0), ((w - 0.06) / 2, 0.0), ((w - 0.06) / 2, -0.06)] + [((w - 0.06) / 2 - (w - 0.06) * k / 10, -0.06 + 0.04 * math.sin(math.pi * k / 10)) for k in range(11)]
    a.add(prism(curve, 0.014, at=(0, -d / 2 + 0.02, h - 0.17), axis="Y"), "chalk_white")
    a.box("chalk_white", (w - 0.04, d - 0.04, 0.02), (0, 0, 0.16))
    a.add(lathe([(0.04, 0.0), (0.06, 0.05), (0.03, 0.12), (0.04, 0.14)], at=(0.1, 0.04, h), segments=14), "faded_rose")
    a.add(sphere(0.05, (0.1, 0.04, h + 0.17), segments=10, rings=6), "flower_pink")


def wardrobe(a):
    # Deco walnut wardrobe: rounded ends with open shelves, two flat doors with a round mirror and chrome bars.
    w, d, h = 1.4, 0.58, 1.95
    _stepped(a, w * 0.9, d * 0.8, 0.0, ((0.0, 0.06),), "metal_black")
    _round_case(a, w, d, h - 0.06, 0.06, "wood_walnut")
    _round_case(a, w + 0.02, d + 0.02, 0.03, h - 0.03, "wood_walnut")
    for sx in (-1, 1):
        a.box("wood_walnut", (0.36, 0.01, h - 0.2), (sx * 0.19, -d / 2 - 0.004, h / 2 + 0.02), bevel=0.003)
        a.add(cylinder(0.008, 0.4, (sx * 0.03, -d / 2 - 0.03, 1.0), segments=8), "chrome")
    a.add(cylinder(0.16, 0.012, (-0.19, -d / 2 - 0.012, 1.3), segments=28, axis="Y"), "mirror")
    a.add(torus(0.16, 0.008, at=(-0.19, -d / 2 - 0.014, 1.3), segments=28, minor_segments=4, rot=(math.pi / 2, 0, 0)), "chrome")
    _bands(a, w, d, (0.2, h - 0.12), "chrome")


def dresser(a):
    # Deco waterfall vanity: rounded walnut chest of drawers with a large round mirror.
    w, d, h = 1.1, 0.45, 0.76
    _stepped(a, w * 0.85, d * 0.8, 0.0, ((0.0, 0.06),), "metal_black")
    _round_case(a, w, d, h - 0.06, 0.06, "wood_walnut")
    for sx in (-1, 1):
        for k in range(3):
            z = 0.17 + k * 0.2
            a.box("wood_walnut", (0.28, 0.01, 0.17), (sx * 0.17, -d / 2 - 0.004, z), bevel=0.003)
            a.box("chrome", (0.12, 0.016, 0.012), (sx * 0.17, -d / 2 - 0.014, z))
    a.add(cylinder(0.4, 0.03, (0, 0.12, h + 0.42), segments=40, axis="Y"), "wood_walnut")
    a.add(cylinder(0.36, 0.008, (0, 0.1, h + 0.42), segments=40, axis="Y"), "mirror")
    a.box("wood_walnut", (0.2, 0.06, 0.06), (0, 0.12, h + 0.03))
    a.add(lathe([(0.0, 0.0), (0.03, 0.0), (0.035, 0.05), (0.02, 0.08), (0.008, 0.1), (0.012, 0.12)], at=(0.38, -0.05, h), segments=14), "glass")
    a.add(sphere(0.02, (0.38, -0.05, h + 0.135), segments=8, rings=5), "flower_pink")
    a.add(lathe([(0.0, 0.0), (0.05, 0.0), (0.06, 0.02), (0.0, 0.025)], at=(-0.35, -0.05, h), segments=14), "ceramic_white")


def desk(a):
    # Deco walnut desk with one rounded waterfall end, a drawer pedestal and a green shaded lamp.
    w, d, h = 1.3, 0.62, 0.76
    _round_case(a, w, d, 0.035, h - 0.035, "wood_walnut")
    a.add(prism(rounded_rect(0.42, d - 0.04, (d - 0.04) / 2 - 0.001, 8), h - 0.035, at=(-(w / 2 - 0.25), 0, (h - 0.035) / 2), axis="Z"), "wood_walnut")
    for k in range(3):
        z = 0.12 + k * 0.2
        a.box("chrome", (0.14, 0.016, 0.012), (-(w / 2 - 0.25), -(d - 0.04) / 2 - 0.008, z + 0.08))
    a.box("wood_walnut", (0.05, d - 0.1, h - 0.035), (w / 2 - 0.08, 0, (h - 0.035) / 2), bevel=0.005)
    a.box("metal_black", (0.18, d - 0.06, 0.03), (w / 2 - 0.08, 0, 0.015))
    a.add(cylinder(0.06, 0.015, (0.35, 0.18, h + 0.0075), segments=16), "brass")
    a.add(cylinder(0.008, 0.3, (0.35, 0.18, h + 0.16), segments=8), "brass")
    a.add(prism([(-0.14, 0.0), (0.14, 0.0), (0.12, 0.06), (-0.12, 0.06)], 0.12, at=(0.35, 0.12, h + 0.3), axis="Y"), "deco_green")
    books(a, -0.1, 0.18, h, 3, ("faded_rose", "leather_tan", "deco_green"), h=0.22, t=0.035)


def desk_chair(a):
    # Deco tank chair: solid rounded walnut sides with a green upholstered seat and back.
    for sx in (-1, 1):
        side = [(-0.25, 0.0), (0.25, 0.0), (0.25, 0.7), (0.2, 0.75), (0.0, 0.62), (-0.25, 0.6)]
        a.add(prism(side, 0.06, at=(sx * 0.28, 0, 0), axis="X"), "wood_walnut")
    a.add(cushion((0.5, 0.46, 0.12), (0, -0.02, 0.42), round_=0.04, crown=0.25), "deco_green")
    a.add(cushion((0.5, 0.12, 0.36), (0, 0.2, 0.66), round_=0.05, crown=0.2, rot=(-0.12, 0, 0)), "deco_green")
    a.box("wood_walnut", (0.5, 0.5, 0.3), (0, 0, 0.21), bevel=0.01)


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "Camelback sofa", "Faded rose camelback sofa with rolled arms and a pleated skirt."),
    item("armchair", armchair, "Deco club chair", "Tan leather club chair with barrel arms on a walnut ring."),
    item("coffee_table", coffee_table, "Deco racetrack table", "Rounded walnut coffee table with a black band on a stepped base."),
    item("side_table", side_table, "Painted lace table", "Chalk-white side table with turned legs, a scalloped apron and a doily."),
    item("tv_unit", tv_unit, "Radiogram console", "Rounded walnut console with chrome bands and a cathedral radio."),
    item("bookshelf", bookshelf, "Waterfall bookcase", "Deco bookcase with stepped rounded sides, books and a bust."),
    item("floor_lamp", floor_lamp, "Deco torchère", "Chrome uplighter with a frosted bowl on a stepped base."),
    item("table_lamp", table_lamp, "Leaded glass lamp", "Dome lamp of green, amber and rose glass on a bronze base."),
    item("rug", rug_, "Deco fan rug", "Cream rug with a black border and gold fan corners."),
    item("wall_art", wall_art, "Sunburst mirror", "Round mirror with gilt sunburst rays."),
    item("plant", plant, "Plant on a column", "Leafy plant in a green urn on a fluted column."),
    item("dining_table", dining_table, "Painted pedestal table", "Chalk-white round table on a turned column with scrolled feet."),
    item("dining_chair", dining_chair, "Bentwood café chair", "Black bentwood chair with a round cane seat."),
    item("sideboard", sideboard, "Deco sideboard", "Rounded walnut sideboard with chrome bands and bar handles."),
    item("pendant_lamp", pendant_lamp, "Tiered glass pendant", "Three frosted glass tiers on chrome rods."),
    item("bed_double", bed_double, "Brass bedstead", "Brass bed with ball finials and a faded rose quilt."),
    item("nightstand", nightstand, "Painted bedside", "Chalk-white bedside with a curved apron and a glass knob."),
    item("wardrobe", wardrobe, "Deco wardrobe", "Rounded walnut wardrobe with chrome bars and a round mirror."),
    item("dresser", dresser, "Waterfall vanity", "Rounded walnut vanity with chrome pulls and a large round mirror."),
    item("desk", desk, "Deco waterfall desk", "Walnut desk with a rounded drawer pedestal and a green lamp."),
    item("desk_chair", desk_chair, "Deco tank chair", "Walnut-sided tank chair with green upholstery."),
])

from families.style_common import attach  # noqa: E402
from families.style_vintage_more import MORE  # noqa: E402
attach(FAMILIES, SUFFIX, MORE)
