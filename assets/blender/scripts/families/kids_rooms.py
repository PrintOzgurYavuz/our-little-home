"""Kids' room library: furniture and decor made for the girl's and the boy's
rooms only. Four styles, two per room:
  girl  kids_blossom    pink and lilac, scallops, flowers and butterflies
        kids_meadow     mint, peach and birch, rainbows, clouds and mushrooms
  boy   kids_space      navy and sky blue, rockets, planets and stars
        kids_adventure  green, orange and wood, mountains, tents and maps
Every family holds the two styles of one room (variant 01 and 02); the game
offers these first in that room and never in the rest of the house."""

import math

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import leg_set, shade, bed_linen
from families.style_common import framed

# Style palettes: main colour, accent, frame (wood or paint), soft fabric, trim.
P = {
    "kids_blossom": {"main": "kid_pink", "accent": "kid_lilac", "frame": "matte_white", "soft": "pink_light", "trim": "gold", "deep": "kid_rose", "motif": "flower"},
    "kids_meadow": {"main": "kid_mint", "accent": "kid_peach", "frame": "birch", "soft": "cream", "trim": "kid_yellow", "deep": "sage", "motif": "rainbow"},
    "kids_space": {"main": "kid_navy", "accent": "kid_sky", "frame": "matte_white", "soft": "kid_sky", "trim": "kid_yellow", "deep": "kid_navy", "motif": "rocket"},
    "kids_adventure": {"main": "kid_green", "accent": "kid_orange", "frame": "wood_light", "soft": "cream", "trim": "kid_red", "deep": "wood_mid", "motif": "mountain"},
}
GIRL = ("kids_blossom", "kids_meadow")
BOY = ("kids_space", "kids_adventure")
RAINBOW = ("kid_red", "kid_orange", "kid_yellow", "kid_mint", "kid_sky", "kid_lilac")


# --- Motifs (flat shapes standing on a plane that faces -Y) ----------------------------


def circle_pts(r, n=20, cx=0.0, cz=0.0, sx=1.0):
    return [(cx + math.cos(2 * math.pi * k / n) * r * sx, cz + math.sin(2 * math.pi * k / n) * r) for k in range(n)]


def star_pts(r, cx=0.0, cz=0.0, inner=0.45, n=5):
    pts = []
    for k in range(n * 2):
        ang = math.pi / 2 + math.pi * k / n
        rr = r if k % 2 == 0 else r * inner
        pts.append((cx + math.cos(ang) * rr, cz + math.sin(ang) * rr))
    return pts


def flower(a, x, y, z, r, petal, centre="kid_yellow", n=6, t=0.012):
    """Flat flower facing -Y at (x, y, z)."""
    for k in range(n):
        ang = 2 * math.pi * k / n
        a.add(prism(circle_pts(r * 0.45, 10, math.cos(ang) * r * 0.55, math.sin(ang) * r * 0.55), t, at=(x, y, z)), petal)
    a.add(prism(circle_pts(r * 0.35, 12), t, at=(x, y - 0.004, z)), centre)


def butterfly(a, x, y, z, s, wing, body="charcoal", t=0.01):
    for sx in (-1, 1):
        a.add(prism(circle_pts(0.5 * s, 10, sx * 0.48 * s, 0.25 * s, 0.9), t, at=(x, y, z)), wing)
        a.add(prism(circle_pts(0.34 * s, 10, sx * 0.38 * s, -0.38 * s, 0.9), t, at=(x, y, z)), wing)
    a.box(body, (0.1 * s, t + 0.006, 0.95 * s), (x, y - 0.003, z), bevel=0.003)


def arc_band(r0, r1, n=16):
    """Half ring (rainbow band) polygon, flat side down at z=0."""
    outer = [(math.cos(math.pi * k / n) * r1, math.sin(math.pi * k / n) * r1) for k in range(n + 1)]
    inner = [(math.cos(math.pi * k / n) * r0, math.sin(math.pi * k / n) * r0) for k in range(n, -1, -1)]
    return outer + inner


def rainbow(a, x, y, z, r, bands=RAINBOW[:4], t=0.014):
    step = r * 0.55 / len(bands)
    for i, mat in enumerate(bands):
        r1 = r - i * step
        a.add(prism(arc_band(r1 - step, r1), t + 0.002 * i, at=(x, y - 0.001 * i, z)), mat)


def cloud(a, x, y, z, w, mat, t=0.03):
    h = w * 0.5
    for cx, cz, rr in ((-0.28, 0.0, 0.26), (0.0, 0.12, 0.34), (0.28, 0.02, 0.26), (0.0, -0.05, 0.25)):
        a.add(prism(circle_pts(rr * w, 16, cx * w, cz * w), t, at=(x, y, z)), mat)
    a.box(mat, (w * 0.8, t, h * 0.35), (x, y, z - h * 0.12))


def rocket(a, x, y, z, s, body="matte_white", fin="kid_red", window="kid_sky", t=0.016):
    pts = [(-0.16 * s, 0.0), (0.16 * s, 0.0), (0.16 * s, 0.55 * s), (0.1 * s, 0.78 * s), (0.0, 0.9 * s), (-0.1 * s, 0.78 * s), (-0.16 * s, 0.55 * s)]
    a.add(prism(pts, t, at=(x, y, z)), body)
    for sx in (-1, 1):
        a.add(prism([(sx * 0.16 * s, 0.0), (sx * 0.3 * s, -0.08 * s), (sx * 0.16 * s, 0.25 * s)] if sx < 0 else
                    [(sx * 0.16 * s, 0.0), (sx * 0.16 * s, 0.25 * s), (sx * 0.3 * s, -0.08 * s)], t, at=(x, y, z)), fin)
    a.add(prism(circle_pts(0.08 * s, 14, 0.0, 0.5 * s), t, at=(x, y - 0.004, z)), window)
    a.add(prism([(-0.1 * s, -0.12 * s), (0.1 * s, -0.12 * s), (0.0, -0.02 * s)][::-1], t, at=(x, y, z)), "kid_orange")


def mountains(a, x, y, z, w, mats=("kid_green", "sage", "matte_white"), t=0.014):
    h = w * 0.55
    a.add(prism([(-w * 0.5, 0.0), (w * 0.1, 0.0), (-w * 0.2, h * 0.75)][::-1], t, at=(x, y, z)), mats[1])
    a.add(prism([(-w * 0.25, 0.0), (w * 0.5, 0.0), (w * 0.12, h)][::-1], t, at=(x, y - 0.003, z)), mats[0])
    a.add(prism([(w * 0.02, h * 0.72), (w * 0.22, h * 0.72), (w * 0.12, h)][::-1], t, at=(x, y - 0.006, z)), mats[2])


def motif(a, p, x, y, z, s):
    """The style's own picture at (x, y, z), about `s` metres tall, facing -Y."""
    kind = p["motif"]
    if kind == "flower":
        flower(a, x, y, z, s * 0.5, p["main"], p["trim"] if p["trim"] != "gold" else "kid_yellow")
    elif kind == "rainbow":
        rainbow(a, x, y, z - s * 0.4, s * 0.8)
    elif kind == "rocket":
        rocket(a, x, y, z - s * 0.45, s)
    else:
        mountains(a, x, y, z - s * 0.4, s * 1.4)


# --- Beds (about 1.1 x 2.05 m, head at +Y) -------------------------------------------


def bed(style):
    p = P[style]

    def build(a):
        w, l, mt = 1.05, 2.0, 0.48
        frame = p["frame"]
        if style == "kids_meadow":
            # House bed: birch posts and a gable roof frame with bunting.
            for sx in (-1, 1):
                for sy in (-1, 1):
                    a.box(frame, (0.06, 0.06, 1.45), (sx * (w / 2 + 0.02), sy * (l / 2 - 0.03), 0.725), bevel=0.01)
            for sy in (-1, 1):
                for sx in (-1, 1):
                    a.add(tube([(sx * (w / 2 + 0.02), sy * (l / 2 - 0.03), 1.44), (0.0, sy * (l / 2 - 0.03), 1.86)], 0.03, 6), frame)
            a.add(cylinder(0.03, l - 0.06, (0, 0, 1.86), segments=8, axis="Y"), frame)
            for k in range(7):
                fx = -w / 2 + 0.1 + k * (w - 0.2) / 6
                fz = 1.44 + 0.42 * (1 - abs(fx) / (w / 2 + 0.02)) - 0.06
                a.add(prism([(-0.04, 0.0), (0.04, 0.0), (0.0, -0.09)], 0.004, at=(fx, -(l / 2 - 0.03), fz)), RAINBOW[k % 6])
            a.box(frame, (w + 0.1, 0.04, 0.5), (0, l / 2 - 0.03, 0.55), bevel=0.01)
            rainbow(a, 0.0, l / 2 - 0.06, 0.62, 0.3)
        elif style == "kids_blossom":
            # Upholstered arched headboard with a scalloped crown.
            top = 1.15
            pts = [(-w / 2 - 0.04, 0.15), (w / 2 + 0.04, 0.15)]
            for k in range(13):
                ang = math.pi * k / 12
                pts.append((math.cos(ang) * (w / 2 + 0.04), top - 0.3 + math.sin(ang) * 0.3))
            a.add(prism(pts, 0.08, at=(0, l / 2 - 0.02, 0)), p["main"])
            for k in range(9):
                ang = math.pi * (k + 0.5) / 9
                a.add(sphere(0.06, (math.cos(ang) * (w / 2 + 0.04), l / 2 - 0.02, top - 0.3 + math.sin(ang) * 0.3), segments=10, rings=6), p["accent"])
            for k in range(3):
                for j in range(2):
                    a.add(sphere(0.018, ((k - 1) * 0.3, l / 2 - 0.065, 0.62 + j * 0.2), segments=8, rings=5), p["trim"])
            a.box(p["main"], (w + 0.08, 0.07, 0.45), (0, -l / 2 + 0.02, 0.3), bevel=0.03)
            flower(a, 0.0, -l / 2 - 0.02, 0.34, 0.1, p["accent"])
        elif style == "kids_space":
            # Navy headboard with porthole windows and stars; a low guard rail.
            a.box(p["main"], (w + 0.1, 0.06, 1.05), (0, l / 2 - 0.03, 0.525), bevel=0.03)
            for k, (px, pz) in enumerate(((-0.3, 0.8), (0.3, 0.8))):
                a.add(torus(0.12, 0.022, at=(px, l / 2 - 0.07, pz), segments=20, minor_segments=5, rot=(math.pi / 2, 0, 0)), "silver")
                a.add(prism(circle_pts(0.11, 18), 0.01, at=(px, l / 2 - 0.065, pz)), p["accent"])
            for sx, sz, r in ((0.0, 0.95, 0.05), (-0.45, 0.55, 0.035), (0.42, 0.58, 0.03), (0.1, 0.62, 0.025)):
                a.add(prism(star_pts(r), 0.012, at=(sx, l / 2 - 0.066, sz)), "kid_star")
            a.box(p["main"], (w + 0.1, 0.06, 0.5), (0, -l / 2 + 0.03, 0.25), bevel=0.02)
            a.box(p["frame"], (0.04, 0.9, 0.05), (-(w / 2 + 0.03), 0.4, 0.72), bevel=0.01)
            for k in range(2):
                a.box(p["frame"], (0.04, 0.04, 0.2), (-(w / 2 + 0.03), 0.4 + (k - 0.5) * 0.86, 0.62))
            rocket(a, 0.0, -l / 2 - 0.004, 0.12, 0.32)
        else:
            # Camp bed: a green canvas A-frame tent over the head end.
            a.box(frame, (w + 0.1, 0.06, 0.8), (0, l / 2 - 0.03, 0.4), bevel=0.015)
            a.box(frame, (w + 0.1, 0.06, 0.45), (0, -l / 2 + 0.03, 0.225), bevel=0.015)
            tent_len = 0.95
            half, rise = w / 2 + 0.03, 1.05
            slope = math.hypot(half, rise)
            for sx in (-1, 1):
                a.box(p["main"], (0.02, tent_len, slope), (sx * half / 2, l / 2 - tent_len / 2 - 0.06, 0.5 + rise / 2), rot=(0, sx * -math.atan2(half, rise), 0))
            for sy in (l / 2 - 0.06, l / 2 - tent_len - 0.06):
                for sx in (-1, 1):
                    a.add(tube([(sx * (w / 2 + 0.03), sy, 0.5), (0.0, sy, 1.55)], 0.022, 6), frame)
            a.add(cylinder(0.022, tent_len + 0.06, (0, l / 2 - tent_len / 2 - 0.06, 1.55), segments=6, axis="Y"), frame)
            for k in range(5):
                a.add(prism([(-0.035, 0.0), (0.035, 0.0), (0.0, -0.08)], 0.004, at=(-0.36 + k * 0.18, l / 2 - tent_len - 0.07, 0.86 - abs(-0.36 + k * 0.18) * 0.9 + 0.32)), (p["accent"], p["trim"], "kid_yellow")[k % 3])
            mountains(a, 0.0, -l / 2 - 0.004, 0.06, 0.5)
        # Rails, legs and bedding.
        a.box(frame, (0.05, l - 0.08, 0.18), (-(w / 2 + 0.005), 0.0, 0.3), bevel=0.01)
        a.box(frame, (0.05, l - 0.08, 0.18), ((w / 2 + 0.005), 0.0, 0.3), bevel=0.01)
        leg_set(a, frame, w, l - 0.1, 0.22, style="square", inset=0.03, thick=0.05, splay=0.0)
        duvet = {"kids_blossom": "pink_light", "kids_meadow": "kid_mint", "kids_space": "kid_sky", "kids_adventure": "cream"}[style]
        throw = {"kids_blossom": "kid_lilac", "kids_meadow": "kid_peach", "kids_space": "kid_navy", "kids_adventure": "kid_orange"}[style]
        bed_linen(a, w - 0.03, l - 0.04, mt, duvet=duvet, sheet="matte_white", pillows=("matte_white",), throw=throw, head_clear=0.06)
        # A soft toy on the pillow.
        if style in GIRL:
            a.add(sphere(0.08, (0.25, l / 2 - 0.42, mt + 0.15), segments=10, rings=7), "kid_peach" if style == "kids_blossom" else "kid_lilac")
            a.add(sphere(0.06, (0.25, l / 2 - 0.44, mt + 0.27), segments=10, rings=7), "kid_peach" if style == "kids_blossom" else "kid_lilac")
        else:
            a.add(sphere(0.09, (0.25, l / 2 - 0.42, mt + 0.14), segments=10, rings=7), "wood_mid" if style == "kids_adventure" else "matte_white")
            a.add(sphere(0.065, (0.25, l / 2 - 0.44, mt + 0.27), segments=10, rings=7), "wood_mid" if style == "kids_adventure" else "matte_white")
    return build


# --- Wardrobes (0.88 x 0.56 x 1.9) ---------------------------------------------------


def wardrobe(style):
    p = P[style]

    def build(a):
        w, d, h = 0.88, 0.55, 1.78
        body = p["frame"] if style != "kids_space" else "matte_white"
        leg_set(a, p["frame"] if style != "kids_blossom" else "gold", w, d, 0.1, style="tapered", inset=0.06, thick=0.04, splay=0.0)
        a.box(body, (w, d, h - 0.1), (0, 0, 0.1 + (h - 0.1) / 2), bevel=0.01)
        door_h = h - 0.22
        fy = -d / 2 - 0.008
        for sx in (-1, 1):
            a.box(p["main"] if style != "kids_adventure" else p["main"], (w / 2 - 0.03, 0.02, door_h), (sx * w / 4, fy, 0.16 + door_h / 2), bevel=0.008)
            if style == "kids_blossom":
                a.add(sphere(0.025, (sx * 0.05, fy - 0.025, 1.0), segments=10, rings=6), p["trim"])
                flower(a, sx * w / 4, fy - 0.012, 1.45, 0.09, p["accent"])
            elif style == "kids_meadow":
                a.add(sphere(0.025, (sx * 0.05, fy - 0.025, 1.0), segments=10, rings=6), p["frame"])
            elif style == "kids_space":
                a.add(torus(0.1, 0.018, at=(sx * w / 4, fy - 0.014, 1.35), segments=20, minor_segments=5, rot=(math.pi / 2, 0, 0)), "silver")
                a.add(prism(circle_pts(0.09, 18), 0.008, at=(sx * w / 4, fy - 0.012, 1.35)), p["accent"])
                a.box("silver", (0.02, 0.02, 0.2), (sx * 0.05, fy - 0.02, 0.95), bevel=0.006)
            else:
                a.box("leather_tan", (0.02, 0.014, 0.12), (sx * 0.05, fy - 0.018, 0.95), bevel=0.004)
        if style == "kids_meadow":
            # Gable roof crown and a rainbow on the doors.
            roof = [(-w / 2 - 0.05, 0.0), (w / 2 + 0.05, 0.0), (0.0, 0.28)]
            a.add(prism(roof, d + 0.04, at=(0, 0, h)), p["frame"])
            a.add(prism([(-w / 2 + 0.02, 0.0), (w / 2 - 0.02, 0.0), (0.0, 0.2)], 0.012, at=(0, -d / 2 - 0.022, h + 0.03)), p["accent"])
            rainbow(a, 0.0, fy - 0.012, 1.25, 0.32)
        elif style == "kids_blossom":
            pts = [(-w / 2 - 0.02, 0.0), (w / 2 + 0.02, 0.0)]
            for k in range(13):
                ang = math.pi * k / 12
                pts.append((math.cos(ang) * (w / 2 + 0.02), 0.16 * math.sin(ang)))
            a.add(prism(pts, d + 0.02, at=(0, 0, h)), p["frame"])
            for k in range(7):
                ang = math.pi * (k + 0.5) / 7
                a.add(sphere(0.03, (math.cos(ang) * (w / 2 + 0.02), -d / 2 - 0.01, h + 0.16 * math.sin(ang)), segments=8, rings=5), p["accent"])
        elif style == "kids_space":
            a.box(p["main"], (w + 0.02, d + 0.02, 0.06), (0, 0, h + 0.03), bevel=0.01)
            for sx, sz, r in ((-0.3, 0.45, 0.04), (0.28, 0.6, 0.03), (0.0, 0.3, 0.025)):
                a.add(prism(star_pts(r), 0.008, at=(sx, fy - 0.014, sz)), "kid_star")
        else:
            a.box(p["frame"], (w + 0.04, d + 0.04, 0.05), (0, 0, h + 0.025), bevel=0.01)
            for sx in (-1, 1):
                mountains(a, sx * w / 4, fy - 0.012, 1.15, 0.3, mats=("kid_orange", "kid_yellow", "matte_white"))
            # A rope and a little flag on top.
            a.add(cylinder(0.008, 0.35, (0.3, 0.0, h + 0.2), segments=6), p["frame"])
            a.add(prism([(0.0, 0.0), (0.0, 0.12), (0.16, 0.06)], 0.004, at=(0.3, 0.0, h + 0.24)), p["trim"])
    return build


# --- Desks (1.25 x 0.62) and chairs ------------------------------------------------------


def desk(style):
    p = P[style]

    def build(a):
        w, d, h = 1.2, 0.58, 0.68
        frame = p["frame"]
        a.box(frame, (w, d, 0.03), (0, 0, h - 0.015), bevel=0.008)
        leg_set(a, frame if style != "kids_space" else "matte_white", w, d, h - 0.03, style="tapered", inset=0.04, thick=0.04, splay=0.0)
        # A drawer box on the right.
        a.box(p["main"], (0.36, d - 0.04, 0.16), (w / 2 - 0.22, 0.0, h - 0.11), bevel=0.006)
        a.add(sphere(0.018, (w / 2 - 0.22, -d / 2 + 0.0, h - 0.11), segments=8, rings=5), p["trim"] if p["trim"] != "kid_red" else "leather_tan")
        if style == "kids_blossom":
            # Vanity: a round mirror with a scalloped frame and drawer flowers.
            a.box(frame, (0.05, 0.04, 0.2), (0, d / 2 - 0.08, h + 0.1))
            for k in range(16):
                ang = 2 * math.pi * k / 16
                a.add(sphere(0.035, (math.cos(ang) * 0.27, d / 2 - 0.08, h + 0.48 + math.sin(ang) * 0.27), segments=8, rings=5), p["main"])
            a.add(cylinder(0.25, 0.02, (0, d / 2 - 0.08, h + 0.48), segments=28, axis="Y"), "mirror")
            a.add(lathe([(0.0, 0.0), (0.04, 0.0), (0.05, 0.03), (0.03, 0.09), (0.035, 0.12)], at=(-0.45, 0.05, h), segments=12), "glass")
            for k in range(3):
                a.add(sphere(0.03, (-0.45 + (k - 1) * 0.03, 0.05, h + 0.16 + 0.02 * k), segments=8, rings=5), p["accent"])
        elif style == "kids_meadow":
            # A rainbow upstand with two cubbies and books.
            a.box(frame, (w, 0.22, 0.02), (0, d / 2 - 0.11, h + 0.32))
            for sx in (-1, 0, 1):
                a.box(frame, (0.02, 0.22, 0.32), (sx * (w / 2 - 0.01), d / 2 - 0.11, h + 0.16))
            rainbow(a, 0.25, d / 2 - 0.005, h + 0.34, 0.24)
            for k, mat in enumerate(RAINBOW[:5]):
                a.box(mat, (0.03, 0.16, 0.2 - 0.02 * (k % 2)), (-0.5 + k * 0.035, d / 2 - 0.11, h + 0.1))
            a.add(cylinder(0.04, 0.1, (-0.2, 0.0, h + 0.05), segments=12), p["accent"])
        elif style == "kids_space":
            # Pegboard with planets, a globe and a toy rocket.
            a.box(p["main"], (w, 0.03, 0.5), (0, d / 2 - 0.015, h + 0.25), bevel=0.006)
            for k in range(30):
                a.add(sphere(0.01, (-0.55 + (k % 10) * 0.12, d / 2 - 0.032, h + 0.06 + (k // 10) * 0.16), segments=6, rings=4), "kid_star")
            a.add(sphere(0.07, (-0.3, d / 2 - 0.08, h + 0.32), segments=14, rings=9), p["accent"])
            a.add(torus(0.11, 0.008, at=(-0.3, d / 2 - 0.08, h + 0.32), segments=24, minor_segments=4, rot=(0.4, 0.2, 0)), "kid_yellow")
            a.add(sphere(0.045, (0.1, d / 2 - 0.08, h + 0.36), segments=12, rings=8), "kid_orange")
            a.add(cylinder(0.04, 0.1, (-0.45, -0.05, h + 0.05), segments=10), "metal")
            a.add(sphere(0.09, (-0.45, -0.05, h + 0.19), segments=14, rings=9), "kid_sky")
            a.add(lathe([(0.0, 0.0), (0.04, 0.0), (0.04, 0.16), (0.0, 0.24)], at=(0.25, -0.05, h), segments=12), "matte_white")
        else:
            # A cork map board and a camping lantern.
            a.box("wood_mid", (0.9, 0.03, 0.5), (0, d / 2 - 0.015, h + 0.3), bevel=0.006)
            a.box("cream", (0.8, 0.008, 0.4), (0, d / 2 - 0.034, h + 0.3))
            a.add(prism([(-0.3, 0.0), (-0.1, 0.0), (-0.22, 0.2)][::-1], 0.006, at=(0, d / 2 - 0.042, h + 0.15)), "kid_green")
            a.add(prism([(0.0, 0.0), (0.3, 0.0), (0.15, 0.25)][::-1], 0.006, at=(0, d / 2 - 0.042, h + 0.15)), "sage")
            a.add(tube([(-0.25, d / 2 - 0.044, h + 0.42), (0.0, d / 2 - 0.044, h + 0.38), (0.2, d / 2 - 0.044, h + 0.46)], 0.004, 4), "kid_red")
            a.add(cylinder(0.06, 0.02, (-0.45, 0.0, h + 0.01), segments=12), "metal_black")
            a.add(cylinder(0.05, 0.13, (-0.45, 0.0, h + 0.085), segments=12), "lamp_glow")
            a.add(cylinder(0.06, 0.03, (-0.45, 0.0, h + 0.165), r2=0.03, segments=12), "metal_black")
            a.add(torus(0.035, 0.004, at=(-0.45, 0.0, h + 0.2), segments=12, minor_segments=3, rot=(math.pi / 2, 0, 0)), "metal_black")
    return build


def chair(style):
    p = P[style]

    def build(a):
        sw, sh = 0.38, 0.4
        frame = p["frame"]
        leg_set(a, frame if style != "kids_space" else "matte_white", sw, sw, sh - 0.03, style="tapered", inset=0.03, thick=0.032, splay=0.0)
        a.box(frame, (sw, sw, 0.03), (0, 0, sh - 0.015), bevel=0.008)
        a.add(cushion((sw - 0.04, sw - 0.04, 0.04), (0, -0.01, sh + 0.02), round_=0.018, crown=0.2), p["main"] if style != "kids_space" else p["accent"])
        for sx in (-1, 1):
            a.box(frame, (0.03, 0.03, 0.42), (sx * (sw / 2 - 0.02), sw / 2 - 0.02, sh + 0.21))
        top = sh + 0.42
        if style == "kids_blossom":
            flower(a, 0.0, sw / 2 - 0.02, top - 0.1, 0.18, p["main"], "kid_yellow", t=0.03)
        elif style == "kids_meadow":
            cloud(a, 0.0, sw / 2 - 0.02, top - 0.12, 0.38, p["accent"])
        elif style == "kids_space":
            a.add(prism(star_pts(0.17, 0.0, 0.0, inner=0.5), 0.03, at=(0, sw / 2 - 0.02, top - 0.12)), "kid_yellow")
        else:
            a.box(frame, (sw - 0.02, 0.03, 0.18), (0, sw / 2 - 0.02, top - 0.12), bevel=0.01)
            mountains(a, 0.0, sw / 2 - 0.04, top - 0.2, 0.22, mats=("kid_green", "kid_orange", "matte_white"))
    return build


# --- Nightstands, lamps -------------------------------------------------------------


def nightstand(style):
    p = P[style]

    def build(a):
        w, d, h = 0.42, 0.38, 0.5
        leg_set(a, p["frame"] if style != "kids_blossom" else "gold", w, d, 0.1, style="tapered", inset=0.04, thick=0.03, splay=0.0)
        a.box(p["frame"] if style in ("kids_meadow", "kids_adventure") else "matte_white", (w, d, h - 0.1), (0, 0, 0.1 + (h - 0.1) / 2), bevel=0.012)
        a.box(p["main"], (w - 0.04, 0.02, 0.15), (0, -d / 2 - 0.006, 0.38), bevel=0.006)
        a.box("wood_dark", (w - 0.06, 0.01, 0.15), (0, d / 2 - 0.02, 0.19))
        knob = {"kids_blossom": "kid_yellow", "kids_meadow": p["accent"], "kids_space": "kid_star", "kids_adventure": "kid_red"}[style]
        if style == "kids_space":
            a.add(prism(star_pts(0.035), 0.012, at=(0, -d / 2 - 0.022, 0.38)), knob)
        elif style == "kids_blossom":
            flower(a, 0.0, -d / 2 - 0.02, 0.38, 0.05, p["accent"], knob)
        else:
            a.add(sphere(0.022, (0, -d / 2 - 0.03, 0.38), segments=10, rings=6), knob)
        # Open shelf with a toy.
        if style == "kids_adventure":
            a.box("kid_orange", (0.12, 0.1, 0.1), (0.08, 0.0, 0.22), bevel=0.01)
        elif style == "kids_space":
            a.add(sphere(0.06, (0.08, 0.0, 0.2), segments=12, rings=8), "kid_orange")
        else:
            a.add(sphere(0.05, (0.08, 0.0, 0.2), segments=12, rings=8), p["accent"])
    return build


def table_lamp(style):
    p = P[style]

    def build(a):
        if style == "kids_blossom":
            # Tulip lamp: three petals around a glowing bud on a stem.
            a.add(cylinder(0.08, 0.025, (0, 0, 0.0125), segments=18, bevel=0.006), p["main"])
            a.add(tube([(0, 0, 0.02), (0.01, 0, 0.15), (0, 0, 0.26)], 0.01, 6), "leaf")
            a.add(sphere(0.07, (0, 0, 0.32), scale=(1, 1, 1.2), segments=14, rings=9), "lamp_glow")
            for k in range(3):
                ang = 2 * math.pi * k / 3
                a.add(sphere(0.055, (math.cos(ang) * 0.045, math.sin(ang) * 0.045, 0.32), scale=(0.7, 0.7, 1.5), segments=10, rings=7), p["main"])
            a.add(sphere(0.04, (0.06, 0.0, 0.12), scale=(1.4, 0.5, 0.5), segments=8, rings=5), "leaf")
        elif style == "kids_meadow":
            # Mushroom lamp with a spotted cap.
            a.add(lathe([(0.0, 0.0), (0.07, 0.0), (0.06, 0.04), (0.045, 0.2), (0.0, 0.2)], segments=18), "cream")
            a.add(lathe([(0.0, 0.18), (0.15, 0.18), (0.14, 0.24), (0.1, 0.3), (0.0, 0.33)], segments=24, cap_bottom=False), p["accent"])
            a.add(cylinder(0.14, 0.005, (0, 0, 0.183), segments=24), "lamp_glow")
            for k in range(6):
                ang = 2 * math.pi * k / 6
                a.add(sphere(0.022, (math.cos(ang) * 0.1, math.sin(ang) * 0.1, 0.265), scale=(1, 1, 0.5), segments=8, rings=5), "matte_white")
        elif style == "kids_space":
            # Moon lamp on a little stand.
            a.add(cylinder(0.07, 0.02, (0, 0, 0.01), segments=18), "matte_white")
            a.add(cylinder(0.008, 0.1, (0, 0, 0.07), segments=6), "silver")
            a.add(sphere(0.12, (0, 0, 0.24), segments=20, rings=14), "lamp_glow")
            for cx, cz, r in ((0.05, 0.28, 0.025), (-0.04, 0.2, 0.02), (0.02, 0.17, 0.015)):
                a.add(sphere(r, (cx, -0.105, cz), scale=(1, 0.4, 1), segments=8, rings=5), "flash_white")
        else:
            # Camping lantern.
            a.add(cylinder(0.08, 0.03, (0, 0, 0.015), segments=14), "kid_green")
            for k in range(4):
                ang = math.pi / 4 + k * math.pi / 2
                a.add(cylinder(0.008, 0.2, (math.cos(ang) * 0.07, math.sin(ang) * 0.07, 0.13), segments=6), "metal_black")
            a.add(cylinder(0.06, 0.18, (0, 0, 0.12), segments=14), "lamp_glow")
            a.add(cylinder(0.085, 0.05, (0, 0, 0.255), r2=0.04, segments=14), "kid_green")
            a.add(torus(0.05, 0.006, at=(0, 0, 0.3), segments=14, minor_segments=3, rot=(math.pi / 2, 0, 0)), "metal_black")
    return build


def ceiling_lamp(style):
    p = P[style]

    def build(a):
        top = 0.45
        a.add(cylinder(0.06, 0.025, (0, 0, top - 0.0125), segments=16), "matte_white")
        if style == "kids_blossom":
            # Big flower pendant: petal shades around a glowing centre.
            a.add(cylinder(0.004, 0.2, (0, 0, top - 0.12), segments=6), "charcoal")
            for k in range(8):
                ang = 2 * math.pi * k / 8
                a.add(sphere(0.1, (math.cos(ang) * 0.14, math.sin(ang) * 0.14, top - 0.28), scale=(1.2, 0.8, 0.35), rot=(0, 0, ang), segments=12, rings=6), p["main"] if k % 2 else p["accent"])
            a.add(sphere(0.08, (0, 0, top - 0.3), segments=14, rings=9), "lamp_glow")
        elif style == "kids_meadow":
            # Cloud pendant with raindrops.
            a.add(cylinder(0.004, 0.12, (0, 0, top - 0.08), segments=6), "charcoal")
            for cx, cz, r in ((-0.12, 0.0, 0.1), (0.0, 0.05, 0.13), (0.13, 0.0, 0.1), (0.0, -0.03, 0.1)):
                a.add(sphere(r, (cx, 0, top - 0.26 + cz), scale=(1, 0.8, 1), segments=14, rings=9), "lamp_glow")
            for k, x in enumerate((-0.12, -0.04, 0.05, 0.13)):
                a.add(cylinder(0.002, 0.06 + 0.02 * k, (x, 0, top - 0.37 - 0.01 * k), segments=4), "charcoal")
                a.add(sphere(0.018, (x, 0, top - 0.41 - 0.02 * k), scale=(1, 1, 1.4), segments=8, rings=5), RAINBOW[k + 2])
        elif style == "kids_space":
            # Ringed planet with two little moons.
            a.add(cylinder(0.004, 0.12, (0, 0, top - 0.08), segments=6), "charcoal")
            a.add(sphere(0.13, (0, 0, top - 0.27), segments=20, rings=14), "lamp_glow")
            a.add(torus(0.21, 0.02, at=(0, 0, top - 0.27), segments=32, minor_segments=4, rot=(0.35, 0.1, 0), ), p["accent"])
            a.add(torus(0.21, 0.01, at=(0, 0, top - 0.27), segments=32, minor_segments=4, rot=(0.35, 0.1, 0)), "kid_yellow")
            for x, z in ((0.22, 0.12), (-0.2, 0.36)):
                a.add(cylinder(0.002, z, (x, 0, top - z / 2), segments=4), "charcoal")
                a.add(sphere(0.03, (x, 0, top - z - 0.02), segments=10, rings=6), "silver")
        else:
            # Hot air balloon.
            a.add(cylinder(0.004, 0.06, (0, 0, top - 0.05), segments=6), "charcoal")
            prof = [(0.0, 0.0), (0.05, 0.02), (0.14, 0.1), (0.17, 0.2), (0.14, 0.29), (0.0, 0.33)]
            bm = lathe(prof, at=(0, 0, top - 0.41), segments=16)
            a.add(bm, "lamp_glow")
            for k in range(8):
                ang = 2 * math.pi * k / 8
                a.add(tube([(math.cos(ang) * 0.05, math.sin(ang) * 0.05, top - 0.39), (math.cos(ang) * 0.17, math.sin(ang) * 0.17, top - 0.21), (math.cos(ang) * 0.14, math.sin(ang) * 0.14, top - 0.12)], 0.008, 4), (p["accent"], p["trim"])[k % 2])
            for k in range(4):
                ang = math.pi / 4 + k * math.pi / 2
                a.add(cylinder(0.002, 0.04, (math.cos(ang) * 0.035, math.sin(ang) * 0.035, top - 0.42), segments=4), "charcoal")
            a.box("wicker", (0.07, 0.07, 0.05), (0, 0, top - 0.46), bevel=0.008)
    return build


def floor_lamp(style):
    p = P[style]

    def build(a):
        if style == "kids_blossom":
            a.add(cylinder(0.15, 0.03, (0, 0, 0.015), segments=24, bevel=0.008), "gold")
            a.add(tube([(0, 0, 0.03), (0.03, 0, 0.6), (-0.02, 0, 1.1), (0, 0, 1.3)], 0.012, 6), "leaf")
            for z, sx in ((0.5, 1), (0.85, -1)):
                a.add(sphere(0.06, (sx * 0.07, 0.0, z), scale=(1.5, 0.4, 0.6), segments=8, rings=5), "leaf")
            a.add(sphere(0.1, (0, 0, 1.37), scale=(1, 1, 1.15), segments=16, rings=10), "lamp_glow")
            for k in range(5):
                ang = 2 * math.pi * k / 5
                a.add(sphere(0.07, (math.cos(ang) * 0.07, math.sin(ang) * 0.07, 1.36), scale=(0.75, 0.75, 1.5), segments=10, rings=7), p["main"])
        elif style == "kids_meadow":
            leg_tops = []
            for k in range(3):
                ang = 2 * math.pi * k / 3
                a.add(tube([(math.cos(ang) * 0.16, math.sin(ang) * 0.16, 0.0), (0.0, 0.0, 1.05)], 0.016, 6), p["frame"])
            a.add(cylinder(0.012, 0.25, (0, 0, 1.15), segments=6), p["frame"])
            shade(a, p["accent"], 0.2, 0.14, 0.24, 1.18, style="drum")
            for k in range(10):
                ang = 2 * math.pi * k / 10
                a.add(prism([(-0.025, 0.0), (0.025, 0.0), (0.0, -0.05)], 0.004, at=(math.cos(ang) * 0.205, math.sin(ang) * 0.205, 1.18), rot=(0, 0, ang + math.pi / 2)), RAINBOW[k % 6])
        elif style == "kids_space":
            # Telescope lamp: a white tube on a tripod with a glowing lens.
            for k in range(3):
                ang = 2 * math.pi * k / 3
                a.add(tube([(math.cos(ang) * 0.17, math.sin(ang) * 0.17, 0.0), (0.0, 0.0, 1.0)], 0.014, 6), "silver")
            a.add(cylinder(0.07, 0.6, (0, 0, 1.2), r2=0.09, segments=16, rot=(0.6, 0, 0)), "matte_white")
            a.add(torus(0.075, 0.012, at=(0, 0, 1.2), segments=16, minor_segments=4, rot=(0.6, 0, 0)), p["main"])
            a.add(cylinder(0.085, 0.01, (0, -0.17, 1.46), segments=16, rot=(0.6, 0, 0)), "lamp_glow")
        else:
            # Camp tripod of branches with a hanging lantern.
            for k in range(3):
                ang = 2 * math.pi * k / 3
                a.add(tube([(math.cos(ang) * 0.17, math.sin(ang) * 0.17, 0.0), (math.cos(ang) * -0.03, math.sin(ang) * -0.03, 1.45)], 0.018, 6), "wood_mid")
            a.add(torus(0.03, 0.01, at=(0, 0, 1.36), segments=10, minor_segments=4), "macrame")
            a.add(cylinder(0.004, 0.22, (0, 0, 1.24), segments=4), "metal_black")
            a.add(cylinder(0.06, 0.03, (0, 0, 1.115), r2=0.03, segments=12), p["main"])
            a.add(cylinder(0.05, 0.14, (0, 0, 1.03), segments=12), "lamp_glow")
            a.add(cylinder(0.06, 0.02, (0, 0, 0.95), segments=12), p["main"])
    return build


# --- Armchairs ------------------------------------------------------------------------


def armchair(style):
    p = P[style]

    def build(a):
        w, d, sh = 0.72, 0.68, 0.36
        if style == "kids_blossom":
            # Scalloped shell chair in velvet.
            leg_set(a, "gold", w - 0.1, d - 0.1, 0.12, style="tapered", inset=0.05, thick=0.03, splay=0.02)
            a.add(cushion((w - 0.08, d - 0.08, 0.24), (0, -0.02, 0.24), round_=0.08, crown=0.2), p["main"])
            for k in range(5):
                ang = math.pi * (0.1 + 0.8 * k / 4)
                x = math.cos(ang) * (w / 2 - 0.08)
                y = math.sin(ang) * 0.12 + d / 2 - 0.2
                a.add(cushion((0.2, 0.12, 0.44), (x, y, 0.56), round_=0.05, crown=0.3, rot=(-0.15, 0, ang - math.pi / 2)), p["main"] if k % 2 else p["deep"])
            a.add(cushion((0.3, 0.12, 0.24), (0.0, 0.05, 0.48), round_=0.05, crown=0.4, rot=(-0.4, 0, 0)), p["accent"])
        elif style == "kids_meadow":
            # Cloud chair: puffy rounded back and arms.
            a.add(cushion((w, d, 0.3), (0, 0, 0.15), round_=0.1, crown=0.2), "cream")
            for cx, cz, r in ((-0.22, 0.6, 0.17), (0.0, 0.68, 0.2), (0.22, 0.6, 0.17)):
                a.add(sphere(r, (cx, d / 2 - 0.13, cz), scale=(1, 0.65, 1), segments=14, rings=9), "cream")
            for sx in (-1, 1):
                a.add(sphere(0.13, (sx * (w / 2 - 0.08), -0.02, 0.42), scale=(0.8, 2.2, 0.9), segments=12, rings=8), "cream")
            a.add(cushion((0.28, 0.12, 0.24), (0.0, 0.1, 0.5), round_=0.05, crown=0.4, rot=(-0.4, 0, 0)), p["accent"])
            rainbow(a, 0.0, -d / 2 - 0.004, 0.06, 0.13)
        elif style == "kids_space":
            # Egg pod chair: navy shell, sky-blue cushion, white base.
            a.add(cylinder(0.25, 0.04, (0, 0, 0.02), segments=24), "matte_white")
            a.add(cylinder(0.03, 0.12, (0, 0, 0.1), segments=10), "silver")
            prof = [(0.0, 0.0), (0.2, 0.01), (0.33, 0.1), (0.37, 0.3), (0.35, 0.5), (0.28, 0.68), (0.27, 0.66), (0.33, 0.5), (0.34, 0.3), (0.3, 0.12), (0.0, 0.05)]
            bm = lathe(prof, at=(0, 0, 0.15), segments=28)
            # Cut the front: squash the front half low.
            for v in bm.verts:
                if v.co.y < -0.05 and v.co.z > 0.42:
                    v.co.z = 0.42 + (v.co.z - 0.42) * max(0.0, 1.0 + v.co.y * 4)
            a.add(bm, p["main"])
            a.add(cushion((0.52, 0.5, 0.1), (0, -0.02, 0.32), round_=0.04, crown=0.3), p["accent"])
            a.add(cushion((0.4, 0.1, 0.3), (0, 0.18, 0.55), round_=0.04, crown=0.3, rot=(-0.3, 0, 0)), p["accent"])
            for sx, sz in ((-0.2, 0.7), (0.24, 0.6)):
                a.add(prism(star_pts(0.03), 0.008, at=(sx, 0.32, sz)), "kid_star")
        else:
            # Wooden camp chair with canvas sling seat and back.
            for sx in (-1, 1):
                a.box(p["frame"], (0.045, d, 0.045), (sx * (w / 2 - 0.03), 0.0, 0.5), bevel=0.008)
                a.add(tube([(sx * (w / 2 - 0.03), -d / 2 + 0.05, 0.0), (sx * (w / 2 - 0.03), -d / 2 + 0.05, 0.5)], 0.022, 6), p["frame"])
                a.add(tube([(sx * (w / 2 - 0.03), d / 2 - 0.05, 0.0), (sx * (w / 2 - 0.03), d / 2 - 0.02, 0.85)], 0.022, 6), p["frame"])
            a.add(cushion((w - 0.1, d - 0.12, 0.08), (0, -0.04, sh + 0.04), round_=0.03, crown=0.1), p["main"])
            a.add(cushion((w - 0.1, 0.06, 0.4), (0, d / 2 - 0.06, 0.62), round_=0.02, crown=0.1, rot=(-0.12, 0, 0)), p["main"])
            a.box(p["accent"], (w - 0.12, 0.065, 0.06), (0, d / 2 - 0.065, 0.74), rot=(-0.12, 0, 0))
            a.add(cushion((0.3, 0.12, 0.24), (0.15, 0.12, 0.54), round_=0.05, crown=0.4, rot=(-0.3, 0, 0.2)), "kid_red")
    return build


# --- Rugs -------------------------------------------------------------------------------


def rug(style):
    p = P[style]

    def build(a):
        if style == "kids_blossom":
            # Flower-shaped rug with a round heart.
            pts = []
            for k in range(72):
                ang = 2 * math.pi * k / 72
                r = 1.0 + 0.1 * math.cos(8 * ang)
                pts.append((math.cos(ang) * r, math.sin(ang) * r * 1.25))
            a.add(prism(pts, 0.012, at=(0, 0, 0.006), axis="Z"), p["main"])
            a.add(prism([(x * 0.78, y * 0.78) for x, y in pts], 0.004, at=(0, 0, 0.014), axis="Z"), "pink_light")
            a.add(prism(circle_pts(0.32, 32, sx=1.0), 0.004, at=(0, 0, 0.018), axis="Z"), p["accent"])
        elif style == "kids_meadow":
            a.add(prism(rounded_rect(2.0, 2.6, 0.3, 4), 0.012, at=(0, 0, 0.006), axis="Z"), "cream")
            n = 20
            for i, mat in enumerate(RAINBOW[:5]):
                r1, r0 = 0.95 - i * 0.13, 0.84 - i * 0.13
                pts = [(math.cos(math.pi * k / n) * r1, math.sin(math.pi * k / n) * r1 - 0.4) for k in range(n + 1)]
                pts += [(math.cos(math.pi * k / n) * r0, math.sin(math.pi * k / n) * r0 - 0.4) for k in range(n, -1, -1)]
                a.add(prism(pts, 0.004, at=(0, 0, 0.0135), axis="Z"), mat)
            for cx, cy in ((-0.6, 0.85), (0.55, 0.95)):
                for dx, r in ((-0.12, 0.12), (0.0, 0.16), (0.13, 0.12)):
                    a.add(prism(circle_pts(r, 16, cx + dx, cy), 0.004, at=(0, 0, 0.0135), axis="Z"), "matte_white")
        elif style == "kids_space":
            # Round navy rug: a planet with a ring and stars.
            a.add(cylinder(1.0, 0.012, (0, 0, 0.006), segments=48), p["main"])
            a.add(prism(circle_pts(0.32, 32, -0.15, 0.1), 0.004, at=(0, 0, 0.0135), axis="Z"), "kid_orange")
            ring_out = circle_pts(0.62, 40, -0.15, 0.1)
            ring_in = circle_pts(0.5, 40, -0.15, 0.1)
            for k in range(40):
                j = (k + 1) % 40
                quad = [ring_out[k], ring_out[j], ring_in[j], ring_in[k]]
                quad = [(x, (y - 0.1) * 0.35 + 0.1) for x, y in quad]
                a.add(prism(quad[::-1], 0.003, at=(0, 0, 0.016), axis="Z"), "kid_yellow")
            for sx, sy, r in ((0.6, 0.5, 0.07), (0.5, -0.55, 0.05), (-0.6, -0.5, 0.06), (0.1, 0.75, 0.04), (0.75, -0.05, 0.04), (-0.75, 0.35, 0.035)):
                a.add(prism(star_pts(r, sx, sy), 0.004, at=(0, 0, 0.0135), axis="Z"), "kid_star")
            a.add(torus(0.97, 0.012, at=(0, 0, 0.012), segments=48, minor_segments=3), p["accent"])
        else:
            # Play map: grass with a winding road, a lake and trees.
            a.add(prism(rounded_rect(2.0, 2.6, 0.05, 2), 0.012, at=(0, 0, 0.006), axis="Z"), "kid_green")
            pts = [(-0.85, -1.15), (-0.4, -0.6), (0.3, -0.5), (0.6, 0.1), (0.0, 0.5), (-0.5, 0.75), (-0.2, 1.15)]
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                a.box("charcoal", (math.hypot(x1 - x0, y1 - y0) + 0.17, 0.17, 0.004), ((x0 + x1) / 2, (y0 + y1) / 2, 0.0135), rot=(0, 0, math.atan2(y1 - y0, x1 - x0)))
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                for t in (0.3, 0.7):
                    a.box("matte_white", (0.07, 0.02, 0.004), (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, 0.017), rot=(0, 0, math.atan2(y1 - y0, x1 - x0)))
            a.add(prism(circle_pts(0.3, 24, 0.45, 0.85, 1.4), 0.004, at=(0, 0, 0.0135), axis="Z"), "kid_sky")
            for tx, ty in ((-0.6, 0.0), (0.6, -0.9), (-0.7, 0.3), (0.1, -1.0), (0.75, 0.45)):
                a.add(prism(circle_pts(0.1, 12, tx, ty), 0.004, at=(0, 0, 0.0135), axis="Z"), "leaf_dark")
            a.add(prism(rounded_rect(0.3, 0.22, 0.03, 2), 0.004, at=(-0.1, -0.05, 0.0135), axis="Z"), "kid_red")
    return build


# --- Wall art (0.55 x 0.75 frames) ---------------------------------------------------


def art(style, which):
    p = P[style]

    def build(a):
        w, h = 0.55, 0.72
        mount = {"kids_blossom": "pink_light", "kids_meadow": "cream", "kids_space": "kid_navy", "kids_adventure": "cream"}[style]
        frame = {"kids_blossom": "matte_white", "kids_meadow": "birch", "kids_space": "matte_white", "kids_adventure": "wood_mid"}[style]
        y = framed(a, w, h, frame, mount)
        cz = h / 2
        if style == "kids_blossom":
            if which == 0:
                for k, (fx, fz, r) in enumerate(((-0.1, 0.45, 0.09), (0.1, 0.3, 0.11), (-0.08, 0.18, 0.07))):
                    a.add(tube([(fx, y + 0.002, 0.08), (fx, y + 0.002, fz)], 0.005, 4), "leaf")
                    flower(a, fx, y, fz, r, (p["main"], p["accent"], p["deep"])[k], "kid_yellow", t=0.006)
            else:
                butterfly(a, 0.0, y, cz + 0.05, 0.2, p["accent"])
                butterfly(a, 0.12, y, cz - 0.2, 0.08, p["main"])
        elif style == "kids_meadow":
            if which == 0:
                rainbow(a, 0.0, y, cz - 0.12, 0.22, bands=RAINBOW[:5], t=0.006)
                cloud(a, -0.13, y - 0.006, cz - 0.12, 0.16, "matte_white", t=0.008)
                cloud(a, 0.13, y - 0.006, cz - 0.12, 0.16, "matte_white", t=0.008)
            else:
                a.add(prism(circle_pts(0.12, 24, 0.0, cz + 0.1), 0.006, at=(0, y, 0)), "kid_yellow")
                for k in range(12):
                    ang = 2 * math.pi * k / 12
                    a.add(prism([(-0.015, 0.0), (0.015, 0.0), (0.0, 0.06)], 0.006, at=(math.cos(ang) * 0.15, y, cz + 0.1 + math.sin(ang) * 0.15), rot=(0, -(ang - math.pi / 2), 0)), "kid_orange")
                a.box("kid_mint", (w - 0.08, 0.006, 0.14), (0, y, 0.11))
        elif style == "kids_space":
            if which == 0:
                rocket(a, 0.0, y, 0.16, 0.42, t=0.006)
                for sx, sz in ((-0.17, 0.6), (0.16, 0.5), (-0.14, 0.3), (0.18, 0.18)):
                    a.add(prism(star_pts(0.022), 0.005, at=(sx, y, sz)), "kid_star")
            else:
                for k, (r, mat) in enumerate(((0.06, "kid_orange"), (0.04, "kid_sky"), (0.08, "kid_yellow"), (0.035, "kid_red"))):
                    a.add(prism(circle_pts(r, 18, 0.0, 0.12 + k * 0.15), 0.006, at=(0, y, 0)), mat)
                a.add(prism(arc_band(0.1, 0.12), 0.004, at=(0, y - 0.004, 0.42)), "matte_white")
        else:
            if which == 0:
                mountains(a, 0.0, y, 0.12, 0.42, mats=("kid_green", "sage", "matte_white"), t=0.006)
                a.add(prism(circle_pts(0.05, 16, 0.15, 0.58), 0.006, at=(0, y, 0)), "kid_orange")
            else:
                # Compass rose.
                a.add(prism(circle_pts(0.18, 28, 0.0, cz), 0.006, at=(0, y, 0)), "kid_peach")
                a.add(prism([(0.0, cz + 0.17), (-0.04, cz), (0.0, cz - 0.17), (0.04, cz)], 0.006, at=(0, y - 0.003, 0)), "kid_red")
                a.add(prism([(0.17, cz), (0.0, cz + 0.04), (-0.17, cz), (0.0, cz - 0.04)], 0.006, at=(0, y - 0.004, 0)), "charcoal")
    return build


# --- Shelves and the ball ------------------------------------------------------------


def wall_shelf(style):
    p = P[style]

    def build(a):
        if style == "kids_blossom":
            # Scalloped shelf with three pegs.
            a.box(p["frame"], (0.86, 0.18, 0.025), (0, 0.0, 0.3), bevel=0.006)
            a.box(p["main"], (0.86, 0.025, 0.28), (0, 0.09, 0.16), bevel=0.006)
            for k in range(9):
                a.add(cylinder(0.048, 0.025, ((k - 4) * 0.096, 0.09, 0.02), segments=14, axis="Y"), p["main"])
            for k in range(3):
                a.add(cylinder(0.012, 0.06, ((k - 1) * 0.28, 0.05, 0.1), segments=8, axis="Y"), "gold")
            flower(a, -0.25, -0.0, 0.33 + 0.07, 0.06, p["accent"], t=0.01)
            a.add(sphere(0.05, (0.25, 0.0, 0.36), segments=10, rings=7), "kid_peach")
        else:
            # Rainbow shelf: arched bands with a little ledge.
            rainbow(a, 0.0, 0.08, 0.04, 0.45, bands=RAINBOW[:5], t=0.04)
            a.box(p["frame"], (0.86, 0.18, 0.025), (0, 0.0, 0.03), bevel=0.006)
            for k, mat in enumerate(("kid_peach", "kid_sky", "kid_yellow")):
                a.box(mat, (0.03, 0.12, 0.14 - 0.02 * k), (-0.3 + k * 0.035, -0.0, 0.11 - 0.01 * k))
            cloud(a, 0.28, 0.0, 0.14, 0.2, "matte_white", t=0.05)
    return build


def low_shelf(style):
    p = P[style]

    def build(a):
        w, d, h = 1.3, 0.33, 0.92
        body = "matte_white" if style == "kids_space" else p["frame"]
        a.box(body, (w, d, 0.03), (0, 0, h - 0.015), bevel=0.006)
        a.box(body, (w, d, 0.03), (0, 0, 0.065), bevel=0.006)
        a.box(body, (w, d, 0.025), (0, 0, h / 2), bevel=0.006)
        a.box(body, (w, 0.015, h - 0.06), (0, d / 2 - 0.008, h / 2))
        for sx in (-1, 0, 1):
            a.box(body, (0.03, d, h - 0.05), (sx * (w / 2 - 0.015) if sx else 0.0, 0, (h - 0.05) / 2 + 0.05))
        leg_set(a, body, w, d, 0.05, style="square", inset=0.03, thick=0.04, splay=0.0)
        bins = (p["main"], p["accent"], p["trim"], "kid_yellow") if style == "kids_space" else (p["accent"], "wicker", p["main"], "wicker")
        for k, mat in enumerate(bins):
            bx = (-0.32 if k % 2 == 0 else 0.32)
            bz = 0.08 + 0.17 if k < 2 else h / 2 + 0.17
            a.box(mat, (0.5, d - 0.06, 0.3), (bx, -0.02, bz - 0.02), bevel=0.02)
        if style == "kids_space":
            for k in range(2):
                a.add(prism(star_pts(0.05), 0.01, at=(-0.32 + k * 0.64, -d / 2 + 0.005, 0.23)), "kid_star")
            rocket(a, 0.45, 0.0, h, 0.35, t=0.07)
            a.add(sphere(0.08, (-0.4, 0.0, h + 0.08), segments=14, rings=9), "kid_sky")
            a.add(torus(0.12, 0.008, at=(-0.4, 0.0, h + 0.08), segments=24, minor_segments=4, rot=(0.35, 0, 0)), "kid_yellow")
        else:
            mountains(a, 0.32, -d / 2 + 0.03, 0.1, 0.3, mats=("kid_orange", "kid_yellow", "matte_white"))
            # A toy tent and a truck on top.
            a.add(prism([(-0.15, 0.0), (0.15, 0.0), (0.0, 0.22)], 0.24, at=(-0.4, 0.0, h)), p["accent"])
            a.add(prism([(-0.04, 0.0), (0.04, 0.0), (0.0, 0.14)], 0.25, at=(-0.4, 0.0, h)), "wood_dark")
            a.box("kid_red", (0.24, 0.12, 0.08), (0.35, 0.0, h + 0.07), bevel=0.015)
            a.box("kid_red", (0.1, 0.11, 0.08), (0.42, 0.0, h + 0.14), bevel=0.012)
            for sx in (-1, 1):
                for sy in (-1, 1):
                    a.add(cylinder(0.03, 0.025, (0.35 + sx * 0.08, sy * 0.06, h + 0.03), segments=10, axis="Y"), "charcoal")
    return build


def ball(style):
    def build(a):
        if style == "kids_space":
            a.add(sphere(0.11, (0, 0, 0.11), segments=18, rings=12), "kid_sky")
            a.add(torus(0.111, 0.012, at=(0, 0, 0.11), segments=24, minor_segments=4, rot=(0.4, 0, 0)), "kid_orange")
            a.add(torus(0.111, 0.012, at=(0, 0, 0.11), segments=24, minor_segments=4, rot=(-0.6, 0.3, 0)), "kid_yellow")
        else:
            # Football: white with black patches.
            a.add(sphere(0.11, (0, 0, 0.11), segments=18, rings=12), "matte_white")
            phi = (1 + 5 ** 0.5) / 2
            for v in ((0, 1, phi), (0, -1, phi), (0, 1, -phi), (0, -1, -phi), (1, phi, 0), (-1, phi, 0), (1, -phi, 0), (-1, -phi, 0), (phi, 0, 1), (-phi, 0, 1), (phi, 0, -1), (-phi, 0, -1)):
                n = math.sqrt(v[0] ** 2 + v[1] ** 2 + v[2] ** 2)
                c = (v[0] / n * 0.094, v[1] / n * 0.094, v[2] / n * 0.094 + 0.11)
                a.add(sphere(0.03, c, segments=8, rings=5), "charcoal")
    return build


# --- Families ---------------------------------------------------------------------------

NAMES = {
    "kids_blossom": "Blossom", "kids_meadow": "Rainbow meadow", "kids_space": "Space explorer", "kids_adventure": "Adventure camp",
}

# type, family stem, group, category, collision, budget, builder, piece name, rooms
PIECES = [
    ("bed_single", "bed", "bedroom", "furniture", "box", 9000, bed, "bed"),
    ("wardrobe", "wardrobe", "bedroom", "furniture", "box", 6000, wardrobe, "wardrobe"),
    ("desk", "desk", "study", "furniture", "box", 7000, desk, "desk"),
    ("dining_chair", "chair", "dining", "furniture", "box", 4000, chair, "chair"),
    ("nightstand", "nightstand", "bedroom", "furniture", "box", 3500, nightstand, "nightstand"),
    ("table_lamp", "table_lamp", "lighting", "decor", "cylinder", 4000, table_lamp, "lamp"),
    ("ceiling_lamp", "ceiling_lamp", "lighting", "decor", "none", 5000, ceiling_lamp, "ceiling lamp"),
    ("floor_lamp", "floor_lamp", "lighting", "decor", "cylinder", 4000, floor_lamp, "floor lamp"),
    ("armchair", "armchair", "living", "furniture", "box", 6000, armchair, "armchair"),
    ("rug", "rug", "living", "decor", "none", 6000, rug, "rug"),
]


def _family(type_, stem, gender, group, category, collision, budget, variants, notes=""):
    return {
        "family": "%s_kids_%s" % (stem, gender), "type": type_, "style": variants[0]["style"], "group": "kids",
        "category": category, "room": "%s's room" % gender, "replaces": "(kids' room library)", "priority": 3,
        "target": (None, None, None), "tolerance": 0.15, "tri_budget": budget, "collision": collision, "notes": notes,
        "variants": variants,
    }


def _variants(stem, gender, styles, maker, piece):
    out = []
    for i, style in enumerate(styles):
        out.append({"id": "%s_kids_%s_%02d" % (stem, gender, i + 1), "style": style, "build": maker(style),
                    "name": "%s %s" % (NAMES[style], piece), "desc": "%s %s for the %s's room." % (NAMES[style], piece, gender)})
    return out


FAMILIES = []
for gender, styles in (("girl", GIRL), ("boy", BOY)):
    for type_, stem, group, category, collision, budget, maker, piece in PIECES:
        FAMILIES.append(_family(type_, stem, gender, group, category, collision, budget, _variants(stem, gender, styles, maker, piece)))
    art_variants = []
    for i, style in enumerate(styles):
        for which in (0, 1):
            art_variants.append({"id": "art_kids_%s_%02d" % (gender, len(art_variants) + 1), "style": style, "build": art(style, which),
                                 "name": "%s print %d" % (NAMES[style], which + 1), "desc": "%s framed print for the %s's room." % (NAMES[style], gender)})
    FAMILIES.append(_family("wall_art", "art", gender, "decor", "decor", "none", 4000, art_variants, "Hangs on a wall; back at +Y."))
FAMILIES.append(_family("wall_shelf", "wall_shelf", "girl", "decor", "decor", "none", 4000, _variants("wall_shelf", "girl", GIRL, wall_shelf, "wall shelf"), "Hangs on a wall; back at +Y."))
FAMILIES.append(_family("low_shelf", "low_shelf", "boy", "living", "furniture", "box", 6000, _variants("low_shelf", "boy", BOY, low_shelf, "toy shelf")))
FAMILIES.append(_family("toy_ball", "ball", "boy", "decor", "decor", "cylinder", 2500, _variants("ball", "boy", BOY, ball, "ball")))
