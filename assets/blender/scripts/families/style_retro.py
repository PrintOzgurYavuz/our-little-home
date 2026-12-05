"""Style library 10: retro, 1950s to 1990s. Each piece leans on one decade:
50s diner chrome and pastels, 60s pop plastics, 70s brown and orange, 80s
memphis colour blocks, 90s pastel laminate and beige computers."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import leg_set, table_top, bed_linen, shade, arc_wall
from families.style_common import item, fams, rug, framed, plant_in, ceiling_cord, books

STYLE, SUFFIX = "retro", "retro"


def _ribs(a, x, y, z, w, h, n, mat, axis="Z"):
    """Corduroy-style ribs on a front facing -Y."""
    for k in range(n):
        xx = x - w / 2 + (k + 0.5) * w / n
        a.add(cylinder(w / n * 0.45, h, (xx, y, z), segments=6), mat)


def _crt(a, x, y, z, s=1.0, body="charcoal", screen="screen_on"):
    """Boxy CRT television standing at (x, y, z), front -Y, scaled by s."""
    a.box(body, (0.56 * s, 0.45 * s, 0.44 * s), (x, y + 0.02 * s, z + 0.22 * s), bevel=0.03 * s)
    a.box(body, (0.4 * s, 0.25 * s, 0.32 * s), (x, y + 0.3 * s, z + 0.2 * s), bevel=0.04 * s)
    a.add(prism(rounded_rect(0.4 * s, 0.31 * s, 0.04 * s, 3), 0.01, at=(x - 0.06 * s, y - 0.205 * s, z + 0.23 * s), axis="Y"), screen)
    for k in range(2):
        a.add(cylinder(0.018 * s, 0.02, (x + 0.2 * s, y - 0.205 * s, z + (0.3 - 0.1 * k) * s), segments=10, axis="Y"), "chrome")


def sofa(a):
    # 1970s modular sofa: three chunky burnt-orange corduroy modules with rounded backs.
    for k in range(3):
        x = -0.72 + k * 0.72
        a.box("burnt_orange", (0.7, 0.92, 0.3), (x, 0, 0.15), bevel=0.06, segments=3)
        a.add(cushion((0.66, 0.68, 0.16), (x, -0.1, 0.36), round_=0.07, crown=0.2), "burnt_orange")
        a.add(cushion((0.66, 0.24, 0.42), (x, 0.33, 0.55), round_=0.09, crown=0.15), "burnt_orange")
        _ribs(a, x, -0.462, 0.15, 0.6, 0.24, 9, "rust")
    a.add(cushion((0.42, 0.13, 0.42), (-0.4, 0.16, 0.62), round_=0.06, crown=0.35, rot=(-0.3, 0, 0.1)), "mustard")
    a.add(cushion((0.42, 0.13, 0.42), (0.5, 0.16, 0.62), round_=0.06, crown=0.35, rot=(-0.3, 0, -0.1)), "wood_walnut")


def armchair(a):
    # 1960s pop pod chair: white sphere shell open to the front, red lining, on a disc foot.
    a.add(cylinder(0.3, 0.03, (0, 0, 0.015), segments=32, bevel=0.008), "laminate_white")
    a.add(cylinder(0.05, 0.12, (0, 0, 0.09), segments=16), "laminate_white")
    r = 0.55
    a.add(arc_wall(r, r - 0.05, 0.15, 1.05, -0.75, math.pi + 0.75, segments=28), "laminate_white")
    a.add(arc_wall(r - 0.05, r - 0.08, 0.2, 1.0, -0.7, math.pi + 0.7, segments=28, top_round=False), "red_vinyl")
    a.add(cylinder(r, 0.05, (0, 0, 0.175), segments=32), "laminate_white")
    a.add(cylinder(r - 0.06, 0.12, (0, -0.02, 0.26), segments=32, bevel=0.04), "red_vinyl")
    a.add(cushion((0.5, 0.14, 0.4), (0, 0.32, 0.55), round_=0.07, crown=0.3, rot=(-0.25, 0, 0)), "red_vinyl")


def coffee_table(a):
    # 1980s memphis coffee table: white laminate top with squiggles, one cylinder and one cube leg.
    w, d, h = 1.1, 0.6, 0.4
    a.add(cylinder(0.12, h - 0.03, (-0.32, 0, (h - 0.03) / 2), segments=20), "memphis_pink")
    a.box("memphis_teal", (0.22, 0.22, h - 0.03), (0.34, 0, (h - 0.03) / 2))
    a.add(sphere(0.06, (0.0, 0.0, 0.06), segments=12, rings=8), "retro_yellow")
    a.box("laminate_white", (w, d, 0.03), (0, 0, h - 0.015), bevel=0.004)
    sq = [(-0.4 + 0.05 * k, -0.18 + 0.03 * math.sin(k * 1.4), h + 0.001) for k in range(17)]
    a.add(tube(sq, 0.008, 4, caps=False), "charcoal")
    for k in range(10):
        a.add(cylinder(0.012, 0.002, (0.1 + 0.08 * (k % 5), 0.08 + 0.08 * (k // 5), h + 0.001), segments=8), "charcoal")
    a.add(prism([(0, 0), (0.12, 0), (0.06, 0.1)], 0.003, at=(-0.3, 0.14, h + 0.0015), axis="Z"), "retro_yellow")


def side_table(a):
    # 1950s atomic kidney side table: turquoise top on splayed legs with brass ball feet.
    kid = []
    for k in range(32):
        t = 2 * math.pi * k / 32
        r = 1.0 + 0.25 * math.cos(2 * t) - 0.15 * math.sin(t)
        kid.append((math.cos(t) * 0.3 * r, math.sin(t) * 0.18 * r))
    a.add(prism(kid, 0.025, at=(0, 0, 0.5), axis="Z"), "memphis_teal")
    a.add(prism([(x * 1.02, y * 1.02) for x, y in kid], 0.01, at=(0, 0, 0.485), axis="Z"), "charcoal")
    for k in range(3):
        ang = 2 * math.pi * k / 3 + 0.3
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(c * 0.12, s * 0.07, 0.485), (c * 0.24, s * 0.16, 0.03)], 0.011, 8), "charcoal")
        a.add(sphere(0.022, (c * 0.24, s * 0.16, 0.022), segments=8, rings=5), "brass")
    a.add(lathe([(0.03, 0.0), (0.05, 0.08), (0.02, 0.16), (0.03, 0.18)], at=(0.12, 0.0, 0.5125), segments=14), "retro_yellow")


def tv_unit(a):
    # 1970s walnut TV cabinet with sliding doors, a CRT set with rabbit ears and a VCR.
    w, d, h = 1.4, 0.45, 0.5
    leg_set(a, "chrome", w, d, 0.1, style="metal", inset=0.04)
    a.box("wood_walnut", (w, d, h - 0.1), (0, 0, 0.1 + (h - 0.1) / 2), bevel=0.006)
    for sx in (-1, 1):
        a.box("burnt_orange", (w / 2 - 0.04, 0.012, h - 0.18), (sx * w / 4, -d / 2 - 0.006 - 0.006 * (sx > 0), 0.3))
        a.add(cylinder(0.025, 0.006, (sx * 0.08, -d / 2 - 0.016, 0.3), segments=12, axis="Y"), "charcoal")
    _crt(a, -0.15, 0.0, h, s=1.0, body="wood_walnut")
    for sx in (-1, 1):
        a.add(tube([(-0.15, 0.3, h + 0.36), (-0.15 + sx * 0.22, 0.32, h + 0.78)], 0.004, 4), "chrome")
        a.add(sphere(0.008, (-0.15 + sx * 0.22, 0.32, h + 0.78), segments=6, rings=4), "chrome")
    a.add(sphere(0.03, (-0.15, 0.3, h + 0.35), segments=8, rings=5), "charcoal")
    a.box("charcoal", (0.36, 0.28, 0.08), (0.45, 0.0, h + 0.04), bevel=0.006)
    a.box("screen_on", (0.08, 0.004, 0.02), (0.52, -0.142, h + 0.05))
    a.box("rubber", (0.16, 0.004, 0.012), (0.38, -0.142, h + 0.05))


def bookshelf(a):
    # 1970s cube shelving in white and orange with records, a turntable and books.
    w, h, d = 1.2, 1.2, 0.38
    n = 3
    c = w / n
    for i in range(n + 1):
        a.box("laminate_white", (0.025, d, h), (-w / 2 + i * c, 0, h / 2))
        a.box("laminate_white", (w + 0.025, d, 0.025), (0, 0, i * (h - 0.025) / n + 0.0125))
    backs = (("burnt_orange", "mustard", "burnt_orange"), ("mustard", "burnt_orange", "mustard"), ("burnt_orange", "mustard", "burnt_orange"))
    for r in range(n):
        for col in range(n):
            a.box(backs[r][col], (c - 0.03, 0.01, (h - 0.025) / n - 0.03), (-w / 2 + (col + 0.5) * c, d / 2 - 0.005, (r + 0.5) * (h - 0.025) / n + 0.0125))
    z0 = 0.025
    for k in range(18):
        a.box(("charcoal", "red_vinyl", "memphis_teal", "retro_yellow", "cream")[k % 5], (0.008, 0.31, 0.31), (-w / 2 + 0.03 + k * 0.018, 0.0, z0 + 0.155), rot=(0, 0.04 * (k % 3), 0))
    books(a, -0.05, 0.0, z0, 6, ("mustard", "wood_walnut", "avocado", "cream"), h=0.26)
    zm = (h - 0.025) / n + 0.0125 + 0.0125
    a.box("wood_walnut", (0.34, 0.3, 0.09), (0.0, 0.0, zm + 0.045), bevel=0.006)
    a.add(cylinder(0.13, 0.01, (-0.03, 0.0, zm + 0.095), segments=28), "charcoal")
    a.add(cylinder(0.03, 0.012, (-0.03, 0.0, zm + 0.1), segments=12), "red_vinyl")
    a.add(tube([(0.13, 0.1, zm + 0.1), (0.13, -0.02, zm + 0.11), (0.06, -0.06, zm + 0.11)], 0.004, 4), "chrome")
    a.add(sphere(0.09, (0.4, 0.0, zm + 0.1), segments=12, rings=8), "avocado")
    a.add(lathe([(0.05, 0.0), (0.08, 0.1), (0.04, 0.22), (0.05, 0.24)], at=(-0.4, 0.0, zm), segments=14), "memphis_teal")
    books(a, 0.28, 0.0, 2 * (h - 0.025) / n + 0.025, 5, ("avocado", "burnt_orange", "cream"), h=0.26)


def floor_lamp(a):
    # 1950s atomic tripod floor lamp with three coloured cone shades on angled arms.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(0, 0, 0.5), (math.cos(ang) * 0.25, math.sin(ang) * 0.25, 0.0)], 0.01, 6), "charcoal")
        a.add(sphere(0.018, (math.cos(ang) * 0.25, math.sin(ang) * 0.25, 0.015), segments=8, rings=5), "brass")
    a.add(cylinder(0.012, 0.95, (0, 0, 0.98), segments=8), "charcoal")
    for k, (mat, ang, z) in enumerate((("red_vinyl", 0.4, 1.25), ("retro_yellow", 2.5, 1.4), ("memphis_teal", 4.4, 1.55))):
        c, s = math.cos(ang), math.sin(ang)
        a.add(tube([(0, 0, z - 0.05), (c * 0.18, s * 0.18, z + 0.02)], 0.007, 6), "charcoal")
        a.add(lathe([(0.11, 0.0), (0.02, 0.18), (0.0, 0.19)], at=(c * 0.24, s * 0.24, z - 0.05), segments=20, cap_bottom=False), mat)
        a.add(cylinder(0.1, 0.004, (c * 0.24, s * 0.24, z - 0.045), segments=16), "lamp_glow")


def table_lamp(a):
    # 1960s lava lamp: chrome cone base, glowing glass bottle with blobs, chrome cap.
    a.add(lathe([(0.0, 0.0), (0.11, 0.0), (0.06, 0.15), (0.065, 0.16)], segments=24), "chrome")
    a.add(lathe([(0.065, 0.0), (0.09, 0.12), (0.055, 0.26), (0.035, 0.3)], at=(0, 0, 0.16), segments=24), "fire_glow")
    for x, y, z, r in ((0.0, -0.05, 0.22, 0.035), (0.03, -0.06, 0.3, 0.025), (-0.02, -0.045, 0.37, 0.018), (0.02, 0.04, 0.26, 0.03)):
        a.add(sphere(r, (x, y, z), scale=(1, 1, 1.3), segments=10, rings=6), "red_vinyl")
    a.add(lathe([(0.035, 0.0), (0.03, 0.08), (0.0, 0.09)], at=(0, 0, 0.46), segments=20), "chrome")


def rug_(a):
    # 1970s shag rug: brown field with orange, mustard and cream concentric rings.
    rug(a, 2.2, 2.2, "wood_dark", round_=True, stripes=(("burnt_orange", 0.8, 0.92), ("mustard", 0.6, 0.72), ("cream", 0.42, 0.52), ("burnt_orange", 0.2, 0.32)))
    for k in range(60):
        ang = 2 * math.pi * k / 60
        for r in (0.98, 0.7):
            a.add(cylinder(0.012, 0.03, (math.cos(ang + r) * r * 1.1, math.sin(ang + r) * r * 1.1, 0.02), segments=4), "wood_dark")


def wall_art(a):
    # 1980s memphis print: squiggles, a pink circle, a yellow triangle and black grid dots.
    w, h = 0.7, 0.9
    y = framed(a, w, h, "charcoal", "laminate_white", frame_w=0.015, depth=0.025)
    a.add(cylinder(0.14, 0.004, (0.1, y, 0.6), segments=28, axis="Y"), "memphis_pink")
    a.add(prism([(-0.12, 0.0), (0.12, 0.0), (0.0, 0.2)], 0.004, at=(-0.12, y - 0.001, 0.2), axis="Y"), "retro_yellow")
    a.add(tube([(-0.26 + 0.04 * k, y - 0.003, 0.48 + 0.03 * math.sin(k * 1.6)) for k in range(11)], 0.006, 4), "memphis_teal")
    for i in range(4):
        for j in range(3):
            a.add(cylinder(0.008, 0.003, (0.08 + i * 0.05, y - 0.002, 0.15 + j * 0.05), segments=6, axis="Y"), "charcoal")
    a.box("memphis_teal", (0.12, 0.004, 0.12), (-0.2, y - 0.0015, 0.75), rot=(0, 0.4, 0))


def plant(a):
    # 1950s snake plant in an orange glazed pot on a wire stand with three legs.
    for k in range(3):
        ang = 2 * math.pi * k / 3
        a.add(tube([(math.cos(ang) * 0.12, math.sin(ang) * 0.12, 0.28), (math.cos(ang) * 0.17, math.sin(ang) * 0.17, 0.0)], 0.006, 5), "charcoal")
    a.add(torus(0.13, 0.006, at=(0, 0, 0.28), segments=20, minor_segments=4), "charcoal")
    import bmesh
    from mathutils import Vector
    start = len(a.parts)
    plant_in(a, "grass", "burnt_orange", seed=61, scale=1.1, pot_shape="cylinder", pot_r=0.13, pot_h=0.22)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0, 0, 0.27)), verts=bm.verts)


def dining_table(a):
    # 1950s diner table: red laminate top with a ribbed chrome edge on a chrome pedestal.
    a.add(lathe([(0.0, 0.0), (0.3, 0.0), (0.3, 0.02), (0.06, 0.05), (0.04, 0.08)], segments=28), "chrome")
    a.add(cylinder(0.04, 0.62, (0, 0, 0.39), segments=14), "chrome")
    table_top(a, "red_vinyl", 1.2, 0.8, 0.76, t=0.035, shape="racetrack")
    a.add(prism(rounded_rect(1.215, 0.815, 0.4065, 8), 0.04, at=(0, 0, 0.74), axis="Z"), "chrome")
    a.add(prism(rounded_rect(1.12, 0.72, 0.359, 8), 0.002, at=(0, 0, 0.7605), axis="Z"), "red_vinyl")
    a.add(lathe([(0.03, 0.0), (0.035, 0.12), (0.02, 0.14)], at=(0.1, 0.05, 0.76), segments=12), "glass")
    a.add(lathe([(0.025, 0.0), (0.03, 0.1), (0.015, 0.13)], at=(0.18, 0.05, 0.76), segments=12), "retro_yellow")


def dining_chair(a):
    # 1950s diner chair: chrome tube frame, red vinyl seat and a rounded padded back.
    for sx in (-1, 1):
        a.add(tube([(sx * 0.2, -0.2, 0.0), (sx * 0.2, -0.2, 0.42), (sx * 0.2, 0.2, 0.42), (sx * 0.2, 0.2, 0.0)], 0.011, 8), "chrome")
        a.add(tube([(sx * 0.19, 0.18, 0.42), (sx * 0.19, 0.24, 0.9)], 0.011, 8), "chrome")
    a.add(cushion((0.46, 0.44, 0.08), (0, 0, 0.47), round_=0.035, crown=0.3), "red_vinyl")
    a.add(cushion((0.42, 0.08, 0.2), (0, 0.235, 0.78), round_=0.035, crown=0.3, rot=(-0.12, 0, 0)), "red_vinyl")


def sideboard(a):
    # 1980s memphis sideboard: white laminate body with pink, teal and yellow doors on striped legs.
    w, d, h = 1.5, 0.45, 0.8
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.035, 0.18, (sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), 0.09), segments=12), "charcoal")
            for k in range(3):
                a.add(torus(0.036, 0.008, at=(sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), 0.04 + k * 0.05), segments=12, minor_segments=3), "laminate_white")
    a.box("laminate_white", (w, d, h - 0.18), (0, 0, 0.18 + (h - 0.18) / 2), bevel=0.004)
    for k, mat in enumerate(("memphis_pink", "memphis_teal", "retro_yellow")):
        x = -w / 3 + k * w / 3
        a.box(mat, (w / 3 - 0.02, 0.012, h - 0.24), (x, -d / 2 - 0.006, 0.18 + (h - 0.18) / 2))
        a.add(cylinder(0.025, 0.02, (x + (0.18 if k < 2 else -0.18), -d / 2 - 0.02, 0.5), segments=12, axis="Y"), "charcoal")
    a.box("charcoal", (w + 0.04, d + 0.04, 0.025), (0, 0, h + 0.0125))
    for k in range(12):
        a.add(cylinder(0.008, 0.002, (-0.6 + k * 0.1, -d / 2 - 0.016, 0.22), segments=6, axis="Y"), "charcoal")
    a.add(prism([(0, 0), (0.18, 0), (0.09, 0.22)], 0.08, at=(0.45, 0.0, h + 0.025), axis="Y"), "retro_yellow")
    a.add(sphere(0.08, (-0.45, 0.0, h + 0.105), segments=14, rings=8), "memphis_teal")


def pendant_lamp(a):
    # 1970s glossy orange space-age dome pendant.
    ceiling_cord(a, 1.0, 0.5, canopy="burnt_orange", cord="charcoal")
    shade(a, "burnt_orange", 0.25, 0.0, 0.26, 0.24, style="dome", segments=28)
    a.add(torus(0.25, 0.008, at=(0, 0, 0.24), segments=28, minor_segments=4), "laminate_white")


def bed_double(a):
    # 1970s platform bed: brown padded headboard with built-in side shelves and a striped duvet.
    w, l = 1.6, 2.05
    a.box("wood_walnut", (w + 0.1, l, 0.3), (0, 0, 0.15), bevel=0.02)
    bed_linen(a, w, l - 0.05, 0.52, duvet="mustard", sheet="cream", pillows=("burnt_orange", "burnt_orange"), throw="wood_dark")
    for k in range(4):
        a.box(("burnt_orange", "wood_dark", "burnt_orange", "wood_dark")[k], (w + 0.02, 0.07, 0.006), (0, -0.25 + k * 0.14, 0.596), bevel=0.002)
    a.box("wood_walnut", (w + 1.1, 0.25, 1.0), (0, l / 2 + 0.12, 0.5), bevel=0.01)
    for k in range(4):
        a.add(cushion((w / 4 - 0.02, 0.12, 0.5), (-w / 2 + (k + 0.5) * w / 4, l / 2 - 0.02, 0.78), round_=0.06, crown=0.2), "leather_tan")
    for sx in (-1, 1):
        a.box("wood_walnut", (0.5, 0.42, 0.05), (sx * (w / 2 + 0.3), l / 2 - 0.12, 0.5), bevel=0.006)
        a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.06, 0.02), (0.02, 0.05), (0.02, 0.22), (0.1, 0.32), (0.0, 0.33)], at=(sx * (w / 2 + 0.3), l / 2 - 0.12, 0.525), segments=16), "burnt_orange")


def nightstand(a):
    # 1960s pop bedside: rounded white plastic cube with a red drawer and a round finger hole.
    a.add(prism(rounded_rect(0.44, 0.42, 0.08, 4), 0.52, at=(0, 0, 0.26), axis="Z"), "laminate_white")
    a.add(prism(rounded_rect(0.36, 0.16, 0.04, 3), 0.012, at=(0, -0.216, 0.38), axis="Y"), "red_vinyl")
    a.add(cylinder(0.025, 0.004, (0, -0.224, 0.38), segments=12, axis="Y"), "charcoal")
    a.add(prism(rounded_rect(0.36, 0.18, 0.04, 3), 0.012, at=(0, -0.216, 0.14), axis="Y"), "red_vinyl")
    a.add(lathe([(0.0, 0.0), (0.06, 0.0), (0.02, 0.03), (0.015, 0.12), (0.0, 0.12)], at=(0.08, 0.04, 0.52), segments=16), "laminate_white")
    a.add(sphere(0.08, (0.08, 0.04, 0.68), scale=(1, 1, 0.8), segments=16, rings=8), "lamp_glow")


def wardrobe(a):
    # 1990s pastel laminate wardrobe: white carcass, mint and pink doors, round chrome pulls.
    w, d, h = 1.2, 0.58, 1.95
    a.box("laminate_white", (w, d, h - 0.05), (0, 0, 0.05 + (h - 0.05) / 2), bevel=0.004)
    a.box("charcoal", (w - 0.06, d - 0.06, 0.05), (0, 0, 0.025))
    for sx, mat in ((-1, "ceramic_glaze"), (1, "memphis_pink")):
        a.box(mat, (w / 2 - 0.02, 0.016, h - 0.12), (sx * w / 4, -d / 2 - 0.008, 0.05 + (h - 0.05) / 2))
        a.add(cylinder(0.025, 0.02, (sx * 0.06, -d / 2 - 0.026, 1.05), segments=14, axis="Y"), "chrome")
    a.box("laminate_white", (w - 0.04, 0.02, 0.012), (0, -d / 2 - 0.018, 1.5))


def dresser(a):
    # 1950s pastel chest: mint drawers in a cream case on tapered legs with chrome pulls and a boomerang mirror.
    w, d, h = 1.1, 0.46, 0.82
    leg_set(a, "wood_walnut", w, d, 0.18, style="splayed", inset=0.08, thick=0.04, splay=0.04)
    a.box("appliance_cream", (w, d, h - 0.18), (0, 0, 0.18 + (h - 0.18) / 2), bevel=0.01)
    for k in range(3):
        z = 0.26 + k * 0.19
        for sx in (-1, 1):
            a.box("ceramic_glaze", (w / 2 - 0.04, 0.012, 0.16), (sx * w / 4, -d / 2 - 0.006, z), bevel=0.004)
            a.box("chrome", (0.16, 0.024, 0.014), (sx * w / 4, -d / 2 - 0.02, z), bevel=0.004)
    boom = [(-0.45, 0.0), (0.0, 0.18), (0.45, 0.0), (0.4, 0.12), (0.0, 0.34), (-0.4, 0.12)]
    a.add(prism(boom, 0.02, at=(0, d / 2 - 0.02, h + 0.25), axis="Y"), "mirror")
    a.box("chrome", (0.02, 0.02, 0.3), (0, d / 2 - 0.02, h + 0.15))


def desk(a):
    # 1990s computer desk: light grey laminate with a beige CRT computer, keyboard and mouse.
    w, d, h = 1.2, 0.65, 0.74
    for sx in (-1, 1):
        a.box("laminate_white", (0.03, d - 0.04, h - 0.03), (sx * (w / 2 - 0.02), 0, (h - 0.03) / 2))
    a.box("laminate_white", (w, d, 0.03), (0, 0, h - 0.015), bevel=0.004)
    a.box("memphis_teal", (w, 0.012, 0.03), (0, -d / 2 - 0.006, h - 0.015))
    a.box("laminate_white", (w - 0.06, 0.4, 0.02), (0, -0.05, h - 0.12))
    a.box("appliance_cream", (0.42, 0.38, 0.12), (-0.1, 0.12, h + 0.06), bevel=0.01)
    _crt(a, -0.1, 0.05, h + 0.12, s=0.72, body="appliance_cream", screen="screen_on")
    a.box("appliance_cream", (0.44, 0.15, 0.025), (-0.1, -0.2, h + 0.0125), bevel=0.006)
    for i in range(12):
        for j in range(4):
            a.box("appliance", (0.026, 0.026, 0.008), (-0.29 + i * 0.034, -0.25 + j * 0.032, h + 0.029))
    a.add(sphere(0.03, (0.25, -0.2, h + 0.012), scale=(0.7, 1.1, 0.5), segments=10, rings=6), "appliance_cream")
    a.box("memphis_pink", (0.22, 0.18, 0.004), (0.25, -0.2, h + 0.002))


def desk_chair(a):
    # 1980s office chair: teal fabric seat and back on a five-star base with castors.
    for k in range(5):
        ang = 2 * math.pi * k / 5
        a.add(tube([(0, 0, 0.1), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.07)], 0.018, 6), "charcoal")
        a.add(sphere(0.03, (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.03), segments=8, rings=5), "rubber")
    a.add(cylinder(0.025, 0.32, (0, 0, 0.26), segments=12), "chrome")
    a.add(cushion((0.48, 0.46, 0.09), (0, 0, 0.46), round_=0.04, crown=0.3), "memphis_teal")
    a.add(tube([(0, 0.0, 0.42), (0, 0.24, 0.44), (0, 0.27, 0.6)], 0.02, 6), "charcoal")
    a.add(cushion((0.44, 0.08, 0.4), (0, 0.29, 0.78), round_=0.05, crown=0.35, rot=(-0.1, 0, 0)), "memphis_teal")
    for sx in (-1, 1):
        a.add(tube([(sx * 0.22, 0.0, 0.46), (sx * 0.25, -0.02, 0.64), (sx * 0.25, -0.2, 0.64)], 0.014, 6), "charcoal")


FAMILIES = fams(STYLE, SUFFIX, [
    item("sofa", sofa, "70s modular sofa", "Three chunky burnt-orange corduroy modules with rounded backs."),
    item("armchair", armchair, "60s pod chair", "White shell pod chair with a red lining on a disc foot."),
    item("coffee_table", coffee_table, "80s memphis table", "White laminate top with squiggles on a pink cylinder and a teal cube."),
    item("side_table", side_table, "50s kidney table", "Turquoise kidney top on splayed legs with brass ball feet."),
    item("tv_unit", tv_unit, "70s TV cabinet", "Walnut cabinet with orange doors, a CRT set with rabbit ears and a VCR."),
    item("bookshelf", bookshelf, "70s cube shelves", "White and orange cubes with records, a turntable and books."),
    item("floor_lamp", floor_lamp, "50s atomic tripod lamp", "Tripod lamp with red, yellow and teal cone shades."),
    item("table_lamp", table_lamp, "60s lava lamp", "Chrome lava lamp with glowing blobs."),
    item("rug", rug_, "70s ring shag rug", "Round brown shag rug with orange, mustard and cream rings."),
    item("wall_art", wall_art, "80s memphis print", "Framed print with squiggles, circles, triangles and dots."),
    item("plant", plant, "50s snake plant", "Snake plant in an orange pot on a three-leg wire stand."),
    item("dining_table", dining_table, "50s diner table", "Red laminate table with a chrome edge on a chrome pedestal."),
    item("dining_chair", dining_chair, "50s diner chair", "Chrome tube chair with red vinyl seat and back."),
    item("sideboard", sideboard, "80s memphis sideboard", "White sideboard with pink, teal and yellow doors on striped legs."),
    item("pendant_lamp", pendant_lamp, "70s orange dome pendant", "Glossy orange dome pendant with a white rim."),
    item("bed_double", bed_double, "70s platform bed", "Walnut platform with a padded headboard, side shelves and lamps."),
    item("nightstand", nightstand, "60s pop bedside", "Rounded white plastic cube with red drawers and a mushroom lamp."),
    item("wardrobe", wardrobe, "90s pastel wardrobe", "White laminate wardrobe with mint and pink doors."),
    item("dresser", dresser, "50s pastel chest", "Cream chest with mint drawers, chrome pulls and a boomerang mirror."),
    item("desk", desk, "90s computer desk", "Laminate desk with a beige CRT computer, keyboard and mouse."),
    item("desk_chair", desk_chair, "80s office chair", "Teal office chair on a five-star base with arms."),
])

from families.style_common import attach  # noqa: E402
from families.style_retro_more import MORE  # noqa: E402
attach(FAMILIES, SUFFIX, MORE)
