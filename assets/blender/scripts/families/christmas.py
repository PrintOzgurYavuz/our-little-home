"""Christmas: more trees for the living room (the first two are in props.py),
snowmen for the front garden, wreaths for the front door and a third pile of
gifts. Front faces Blender -Y (Godot +Z), bottom centre at the origin."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cylinder, lathe, prism, sphere, torus, tube, rng
from families.props import _fir, _gift


def _star(a, z, mat="gold", size=0.09):
    points = []
    for k in range(10):
        ang = math.pi / 2 + math.pi * k / 5
        rr = size if k % 2 == 0 else size * 0.45
        points.append((math.cos(ang) * rr, math.sin(ang) * rr))
    a.add(prism(points, 0.025, at=(0, 0, z), axis="Y"), mat)


def _baubles(a, r, count, base_z, height, radius, mats, lights=0.0):
    """Baubles (and warm bulbs, a share `lights` of them) over a cone."""
    for k in range(count):
        f = r.uniform(0.05, 0.9)
        z = base_z + height * f
        rad = (radius * (1 - f) + 0.05) * 0.88
        ang = r.uniform(0, 2 * math.pi)
        light = r.random() < lights
        mat = "fairy_light" if light else mats[k % len(mats)]
        size = 0.016 if light else r.uniform(0.03, 0.045)
        a.add(sphere(size, (math.cos(ang) * rad, math.sin(ang) * rad, z), segments=8, rings=5), mat)


# --- Trees -----------------------------------------------------------------------


def christmas_tree_03(a):
    # Snow-dusted fir in a white ceramic pot, silver and ice-blue baubles.
    a.add(lathe([(0.17, 0.0), (0.22, 0.32), (0.235, 0.34)], segments=22, cap_top=False), "ceramic_white")
    a.add(cylinder(0.215, 0.01, (0, 0, 0.31), segments=22), "snow")
    a.add(cylinder(0.04, 0.3, (0, 0, 0.4), segments=10), "wood_dark")
    tiers = 6
    base_z, height, radius = 0.45, 1.45, 0.58
    r = _fir(a, 11, base_z, height, radius, tiers, mats=("leaf_dark", "leaf_dark"))
    # Snow lying on the tips of each tier.
    for t in range(tiers):
        f = t / tiers
        z0 = base_z + height * f * 0.92
        rad = radius * (1 - f) * 0.95 + 0.05
        for k in range(9):
            ang = 2 * math.pi * k / 9 + t * 0.4
            a.add(sphere(0.06 + 0.05 * (1 - f), (math.cos(ang) * rad * 0.8, math.sin(ang) * rad * 0.8, z0 + 0.04),
                         scale=(1.3, 1.3, 0.45), segments=8, rings=4, rot=(0, 0, ang)), "snow")
    _baubles(a, r, 30, base_z + 0.05, height * 0.95, radius, ("silver", "ice_blue", "silver", "snow"), lights=0.3)
    _star(a, base_z + height + 0.1, "silver")


def christmas_tree_04(a):
    # Classic tall fir: red bucket and skirt, gold tinsel spiral, red and gold baubles.
    a.add(cylinder(0.62, 0.02, (0, 0, 0.01), segments=28), "christmas_red")
    a.add(torus(0.62, 0.02, at=(0, 0, 0.02), segments=28, minor_segments=5), "snow")
    a.add(lathe([(0.2, 0.02), (0.24, 0.34), (0.25, 0.36)], segments=22, cap_top=False), "christmas_red")
    for z in (0.08, 0.3):
        a.add(torus(0.21 + z * 0.11, 0.008, at=(0, 0, z), segments=22, minor_segments=4), "gold")
    a.add(cylinder(0.04, 0.3, (0, 0, 0.42), segments=10), "wood_dark")
    base_z, height, radius = 0.45, 1.55, 0.62
    r = _fir(a, 21, base_z, height, radius, 7, mats=("leaf_dark", "leaf"))
    # Tinsel: a gold spiral round the cone, from the bottom to the top.
    points = []
    turns = 4.2
    for k in range(120):
        f = k / 119
        z = base_z + 0.08 + height * 0.86 * f
        rad = (radius * (1 - f * 0.93) + 0.04) * 0.92
        ang = f * turns * 2 * math.pi
        points.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
    a.add(tube(points, 0.014, segments=6), "gold")
    _baubles(a, r, 38, base_z + 0.05, height * 0.93, radius, ("christmas_red", "gold", "christmas_red", "snow"), lights=0.35)
    _star(a, base_z + height + 0.12, "gold", 0.11)


def christmas_tree_05(a):
    # Scandinavian wooden tree: stacked oak planks on a pole, fairy lights.
    for ang in (0.0, math.pi / 2):
        a.box("oak", (0.6, 0.06, 0.04), (0, 0, 0.02), rot=(0, 0, ang), bevel=0.006)
    a.add(cylinder(0.025, 1.7, (0, 0, 0.89), segments=10), "wood_dark")
    planks = 11
    r = rng(31)
    for k in range(planks):
        f = k / (planks - 1)
        z = 0.22 + 1.35 * f
        length = 1.15 * (1 - f) + 0.16
        yaw = (0.35 if k % 2 else -0.35) + r.uniform(-0.1, 0.1)
        a.box("oak", (length, 0.09, 0.035), (0, 0, z), rot=(0, 0, yaw), bevel=0.008)
        for side in (-1, 1):
            x, y = math.cos(yaw) * side * length / 2, math.sin(yaw) * side * length / 2
            a.add(sphere(0.018, (x, y, z + 0.035), segments=8, rings=5), "fairy_light")
            if k % 3 == 0:
                a.add(sphere(0.03, (x * 0.8, y * 0.8, z - 0.05), segments=8, rings=5), ("christmas_red", "snow")[side > 0])
                a.add(cylinder(0.002, 0.04, (x * 0.8, y * 0.8, z - 0.01), segments=4), "metal")
    _star(a, 1.78, "brass")


# --- Snowmen ----------------------------------------------------------------------


def _snow_body(a, sizes):
    """Stacked snowballs, each a little sunk into the one below; returns the
    centres (bottom to top)."""
    centres = []
    z = 0.0
    for k, radius in enumerate(sizes):
        squash = 0.9 if k == 0 else 1.0
        z += radius * squash * (0.92 if k else 1.0)
        a.add(sphere(radius, (0, 0, z), scale=(1, 1, squash), segments=18, rings=10), "snow")
        centres.append((z, radius))
        z += radius * squash * 0.8
    return centres


def _face(a, head_z, head_r, mouth="smile"):
    front = -head_r
    for sx in (-1, 1):
        a.add(sphere(0.022, (sx * head_r * 0.36, front * 0.9, head_z + head_r * 0.25), segments=8, rings=5), "charcoal")
    # Carrot nose pointing to the front.
    a.add(cylinder(0.03, head_r * 0.85, (0, front - head_r * 0.3, head_z), r2=0.003, segments=10, axis="Y"), "carrot")
    if mouth == "smile":
        for k in range(5):
            ang = math.pi * (0.25 + 0.5 * k / 4)
            a.add(sphere(0.014, (math.cos(ang) * head_r * 0.45, front * 0.93, head_z - math.sin(ang) * head_r * 0.42),
                         segments=6, rings=4), "charcoal")


def _scarf(a, neck_z, neck_r, mat, stripe=None):
    a.add(torus(neck_r * 0.82, 0.045, at=(0, 0, neck_z), segments=20, minor_segments=6), mat)
    tail = a.box(mat, (0.09, 0.03, 0.32), (neck_r * 0.45, -neck_r * 0.78, neck_z - 0.16), rot=(0.15, 0, 0.2), bevel=0.01)
    if stripe:
        for k in range(3):
            a.box(stripe, (0.095, 0.034, 0.025), (neck_r * 0.45 + 0.025 * 0.2 * k, -neck_r * 0.78 - 0.003 * k, neck_z - 0.05 - 0.09 * k),
                  rot=(0.15, 0, 0.2))
    return tail


def _stick_arm(a, at, side, lift=0.35, length=0.5):
    x, y, z = at
    end = (x + side * length, y, z + lift * length)
    a.add(tube([(x, y, z), ((x + end[0]) / 2, y, (z + end[2]) / 2 + 0.03), end], 0.014, segments=6), "wood_dark")
    a.add(tube([((x + end[0]) / 2 + side * 0.08, y, (z + end[2]) / 2 + 0.05),
                ((x + end[0]) / 2 + side * 0.16, y, (z + end[2]) / 2 + 0.16)], 0.008, segments=5), "wood_dark")
    return end


def snowman_01(a):
    # Classic three-ball snowman: top hat, red scarf, coal buttons, stick arms.
    (z0, r0), (z1, r1), (z2, r2) = _snow_body(a, (0.38, 0.28, 0.2))
    _face(a, z2, r2)
    for k in range(3):
        a.add(sphere(0.025, (0, -r1 * 0.97, z1 + r1 * (0.45 - 0.4 * k)), segments=8, rings=5), "charcoal")
    _scarf(a, z2 - r2 * 0.85, r2 + 0.02, "christmas_red")
    a.add(cylinder(0.2, 0.02, (0, 0, z2 + r2 * 0.82), segments=20), "charcoal")
    a.add(cylinder(0.13, 0.22, (0, 0, z2 + r2 * 0.82 + 0.12), segments=20), "charcoal")
    a.add(cylinder(0.132, 0.035, (0, 0, z2 + r2 * 0.82 + 0.04), segments=20), "christmas_red")
    for side in (-1, 1):
        _stick_arm(a, (side * r1 * 0.85, 0, z1 + 0.05), side)


def snowman_02(a):
    # Two-ball snowman in a knitted green beanie and striped scarf, holding a broom.
    (z0, r0), (z1, r1) = _snow_body(a, (0.36, 0.25))
    head_z, head_r = z1, r1
    _face(a, head_z, head_r)
    a.add(lathe([(head_r * 0.98, 0.0), (head_r * 0.92, 0.1), (head_r * 0.6, 0.2), (0.0, 0.25)], segments=20,
                at=(0, 0, head_z + head_r * 0.45)), "fir_green")
    a.add(torus(head_r * 0.98, 0.03, at=(0, 0, head_z + head_r * 0.47), segments=20, minor_segments=5), "snow")
    a.add(sphere(0.06, (0, 0, head_z + head_r * 0.45 + 0.27), segments=10, rings=6), "snow")
    _scarf(a, head_z - head_r * 0.95, head_r + 0.04, "christmas_red", stripe="snow")
    for k in range(2):
        a.add(sphere(0.026, (0, -r0 * 0.97, z0 + r0 * (0.35 - 0.35 * k)), segments=8, rings=5), "charcoal")
    _stick_arm(a, (-r0 * 0.75, 0, z0 + r0 * 0.6), -1, lift=0.5)
    end = _stick_arm(a, (r0 * 0.75, 0, z0 + r0 * 0.6), 1, lift=0.2, length=0.32)
    # Broom held upright in the right hand.
    bx, by = end[0] + 0.01, 0.0
    a.add(cylinder(0.016, 1.2, (bx, by, 0.6), segments=8), "wood_mid")
    a.add(lathe([(0.03, 0.0), (0.09, 0.18), (0.11, 0.26)], at=(bx, by, -0.0), segments=12, cap_bottom=True), "wicker")
    a.add(torus(0.05, 0.012, at=(bx, by, 0.2), segments=12, minor_segments=4), "christmas_red")


def snowman_03(a):
    # Three-ball snowman with pink earmuffs, a blue scarf and mittens.
    (z0, r0), (z1, r1), (z2, r2) = _snow_body(a, (0.34, 0.26, 0.19))
    _face(a, z2, r2)
    for side in (-1, 1):
        a.add(sphere(0.07, (side * r2 * 0.98, 0, z2 + 0.03), scale=(0.6, 1, 1), segments=12, rings=8), "memphis_pink")
    a.add(tube([(-r2 * 0.95, 0, z2 + 0.05), (-r2 * 0.6, 0, z2 + r2 * 0.95), (0, 0, z2 + r2 * 1.12),
                (r2 * 0.6, 0, z2 + r2 * 0.95), (r2 * 0.95, 0, z2 + 0.05)], 0.014, segments=6), "metal")
    _scarf(a, z2 - r2 * 0.85, r2 + 0.02, "ice_blue", stripe="snow")
    for k in range(3):
        a.add(sphere(0.022, (0, -r1 * 0.97, z1 + r1 * (0.45 - 0.4 * k)), segments=8, rings=5), "christmas_red")
    for side in (-1, 1):
        end = _stick_arm(a, (side * r1 * 0.85, 0, z1 + 0.05), side, lift=0.6, length=0.42)
        a.add(sphere(0.05, end, scale=(1, 0.7, 1.2), segments=10, rings=6), "ice_blue")


# --- Santa ------------------------------------------------------------------------


def _santa_head(a, z):
    """Head centred at height z: face, white beard and moustache, rosy
    cheeks and nose, and a floppy red hat leaning to his left (+X)."""
    r = 0.14
    a.add(sphere(r, (0, 0, z), scale=(1.0, 0.95, 1.05), segments=18, rings=12), "santa_skin")
    # White hair round the back and sides.
    a.add(sphere(0.146, (0, 0.035, z - 0.01), scale=(1.03, 1.0, 0.85), segments=16, rings=10), "snow")
    for sx in (-1, 1):
        a.add(sphere(0.016, (sx * 0.05, -r * 0.92, z + 0.035), segments=8, rings=5), "charcoal")
        a.box("snow", (0.055, 0.02, 0.016), (sx * 0.052, -r * 0.93, z + 0.07), rot=(0, sx * -0.25, 0), bevel=0.006)
        a.add(sphere(0.034, (sx * 0.075, -r * 0.84, z - 0.015), scale=(1.0, 0.5, 0.8), segments=8, rings=5), "rose")
    a.add(sphere(0.03, (0, -r * 0.99, z + 0.0), segments=10, rings=6), "rose")
    # Beard: a big soft round below the mouth, a little pointed at the bottom.
    a.add(sphere(0.165, (0, -0.06, z - 0.12), scale=(0.95, 0.62, 1.1), segments=16, rings=10), "snow")
    a.add(cylinder(0.11, 0.14, (0, -0.1, z - 0.27), r2=0.0, segments=12, rot=(math.pi, 0, 0)), "snow")
    for sx in (-1, 1):
        a.add(sphere(0.046, (sx * 0.048, -r * 1.0, z - 0.04), scale=(1.4, 0.6, 0.6), segments=10, rings=6,
                     rot=(0, sx * 0.35, 0)), "snow")
    # Hat: fur band, a red cone leaning to one side, a pompom at the tip.
    a.add(torus(0.138, 0.036, at=(0, 0, z + 0.085), segments=22, minor_segments=7), "snow")
    lean = 0.75
    a.add(lathe([(0.14, 0.0), (0.11, 0.12), (0.06, 0.25), (0.0, 0.34)], at=(0, 0, z + 0.085), segments=18,
                rot=(0, lean, 0)), "christmas_red")
    a.add(sphere(0.048, (0.34 * math.sin(lean) + 0.02, 0, z + 0.085 + 0.34 * math.cos(lean) - 0.03), segments=12, rings=8), "snow")


def _santa_coat(a, base_z, profile, belt_h):
    """Red coat as a lathe from base_z; fur stripe down the front, a black
    belt with a gold buckle at belt_h above base_z. Returns the top height."""
    a.add(lathe(profile, at=(0, 0, base_z), segments=24), "christmas_red")

    def radius_at(h):
        for (r0, h0), (r1, h1) in zip(profile, profile[1:]):
            if h0 <= h <= h1:
                return r0 + (r1 - r0) * (h - h0) / max(h1 - h0, 1e-6)
        return profile[-1][0]

    stripe = [(0, -(radius_at(h) + 0.004), base_z + h) for r, h in profile if r > 0.12]
    a.add(tube(stripe, 0.03, segments=6), "snow")
    belt_r = radius_at(belt_h)
    a.add(torus(belt_r + 0.004, 0.032, at=(0, 0, base_z + belt_h), segments=26, minor_segments=5), "charcoal")
    a.box("gold", (0.11, 0.02, 0.085), (0, -belt_r - 0.03, base_z + belt_h), bevel=0.008)
    a.box("charcoal", (0.065, 0.024, 0.045), (0, -belt_r - 0.033, base_z + belt_h))
    top = base_z + profile[-1][1]
    a.add(torus(0.1, 0.045, at=(0, 0, top - 0.03), segments=18, minor_segments=6), "snow")
    return top


def _santa_arm(a, points):
    """A red sleeve along `points` with a fur cuff and a black mitten."""
    a.add(tube(points, 0.068, segments=10), "christmas_red")
    end = points[-1]
    before = points[-2]
    d = [end[k] - before[k] for k in range(3)]
    n = math.sqrt(sum(c * c for c in d)) or 1.0
    d = [c / n for c in d]
    a.add(sphere(0.078, end, scale=(1, 1, 1), segments=12, rings=6), "snow")
    hand = tuple(end[k] + d[k] * 0.075 for k in range(3))
    a.add(sphere(0.06, hand, scale=(0.9, 0.8, 1.15), segments=10, rings=7), "charcoal")
    thumb = (hand[0] + 0.03, hand[1] - 0.04, hand[2])
    a.add(sphere(0.026, thumb, segments=8, rings=5), "charcoal")
    return hand


def santa_01(a):
    # Standing Santa waving with his right hand, the left holding a full sack.
    for sx in (-1, 1):
        a.add(sphere(0.085, (sx * 0.1, -0.05, 0.065), scale=(0.85, 1.45, 0.72), segments=12, rings=8), "charcoal")
        a.add(cylinder(0.078, 0.2, (sx * 0.1, 0, 0.17), segments=14), "charcoal")
        a.add(torus(0.08, 0.018, at=(sx * 0.1, 0, 0.27), segments=14, minor_segments=4), "snow")
        a.add(cylinder(0.085, 0.3, (sx * 0.1, 0, 0.42), segments=14), "christmas_red")
    base = 0.5
    profile = [(0.0, 0.0), (0.245, 0.0), (0.285, 0.1), (0.315, 0.25), (0.315, 0.38), (0.26, 0.52),
               (0.17, 0.62), (0.08, 0.665), (0.0, 0.67)]
    top = _santa_coat(a, base, profile, 0.3)
    a.add(torus(0.248, 0.035, at=(0, 0, base + 0.01), segments=24, minor_segments=6), "snow")
    _santa_head(a, top + 0.12)
    # Right arm waving, left arm down to the sack's neck.
    _santa_arm(a, [(0.24, 0, top - 0.12), (0.4, -0.02, top - 0.06), (0.46, -0.05, top + 0.14)])
    hand = _santa_arm(a, [(-0.24, 0, top - 0.12), (-0.34, -0.02, top - 0.32), (-0.37, -0.06, top - 0.46)])
    sx, sy = hand[0] - 0.1, hand[1] + 0.02
    a.add(lathe([(0.0, 0.0), (0.16, 0.0), (0.25, 0.12), (0.27, 0.3), (0.2, 0.47), (0.07, hand[2] - 0.08),
                 (0.05, hand[2] - 0.04), (0.09, hand[2] + 0.04), (0.0, hand[2] + 0.06)],
                at=(sx, sy, 0), segments=18), "sack")
    a.add(torus(0.058, 0.016, at=(sx, sy, hand[2] - 0.05), segments=14, minor_segments=4), "christmas_red")
    _gift(a, 0.12, 0.1, 0.1, (sx + 0.04, sy, hand[2] + 0.02), "fir_green", "gold", rot=0.3)


def santa_03(a):
    # Santa holding a big wrapped gift in front of his belly with both hands.
    for sx in (-1, 1):
        a.add(sphere(0.085, (sx * 0.1, -0.05, 0.065), scale=(0.85, 1.45, 0.72), segments=12, rings=8), "charcoal")
        a.add(cylinder(0.078, 0.2, (sx * 0.1, 0, 0.17), segments=14), "charcoal")
        a.add(torus(0.08, 0.018, at=(sx * 0.1, 0, 0.27), segments=14, minor_segments=4), "snow")
        a.add(cylinder(0.085, 0.3, (sx * 0.1, 0, 0.42), segments=14), "christmas_red")
    base = 0.5
    profile = [(0.0, 0.0), (0.245, 0.0), (0.285, 0.1), (0.315, 0.25), (0.315, 0.38), (0.26, 0.52),
               (0.17, 0.62), (0.08, 0.665), (0.0, 0.67)]
    top = _santa_coat(a, base, profile, 0.3)
    a.add(torus(0.248, 0.035, at=(0, 0, base + 0.01), segments=24, minor_segments=6), "snow")
    _santa_head(a, top + 0.12)
    gift_z = base + 0.32
    _gift(a, 0.34, 0.22, 0.26, (0, -0.42, gift_z - 0.13), "fir_green", "christmas_red", rot=0.0)
    for sx in (-1, 1):
        _santa_arm(a, [(sx * 0.24, 0, top - 0.12), (sx * 0.3, -0.12, top - 0.3), (sx * 0.2, -0.36, gift_z)])


def _brick_wall(a, width, height, centre, normal_axis, sign):
    """Staggered bricks over one face of the chimney (the face whose normal
    is `sign` along X or Y)."""
    rows = int(height / 0.1)
    brick_h, brick_l = 0.085, 0.21
    for row in range(rows):
        z = 0.05 + row * 0.1
        shift = 0.0 if row % 2 == 0 else brick_l / 2 + 0.008
        u = -width / 2 + shift - brick_l / 2
        k = 0
        while u < width / 2:
            u0, u1 = max(u, -width / 2), min(u + brick_l, width / 2)
            if u1 - u0 > 0.03:
                mat = "brick" if (row * 3 + k) % 4 else "brick_dark"
                length = u1 - u0
                mid = (u0 + u1) / 2
                if normal_axis == "Y":
                    at, size = (centre[0] + mid, centre[1] + sign * 0.012, z), (length - 0.016, 0.024, brick_h)
                else:
                    at, size = (centre[0] + sign * 0.012, centre[1] + mid, z), (0.024, length - 0.016, brick_h)
                a.box(mat, size, at)
            u += brick_l + 0.016
            k += 1


def santa_02(a):
    # Brick chimney with Santa stuck in it up to his belly, one hand waving,
    # the other leaning on the snowy top. The bottom goes into the roof.
    w, d, h = 0.74, 0.64, 1.5
    a.box("brick_dark", (w, d, h), (0, 0, h / 2))
    _brick_wall(a, w, h, (0, -d / 2, 0), "Y", -1)
    _brick_wall(a, w, h, (0, d / 2, 0), "Y", 1)
    _brick_wall(a, d, h, (-w / 2, 0, 0), "X", -1)
    _brick_wall(a, d, h, (w / 2, 0, 0), "X", 1)
    a.box("concrete", (w + 0.12, d + 0.12, 0.08), (0, 0, h + 0.04), bevel=0.01)
    a.box("snow", (w + 0.1, d + 0.1, 0.05), (0, 0, h + 0.1), bevel=0.02)
    r = rng(57)
    for k in range(7):
        ang = 2 * math.pi * k / 7
        a.add(sphere(0.07 + r.uniform(0, 0.03), (math.cos(ang) * 0.3, math.sin(ang) * 0.27, h + 0.12),
                     scale=(1.2, 1.0, 0.55), segments=8, rings=5), "snow")
    base = h + 0.05
    profile = [(0.0, 0.0), (0.27, 0.0), (0.3, 0.12), (0.29, 0.24), (0.2, 0.38), (0.09, 0.44), (0.0, 0.45)]
    top = _santa_coat(a, base, profile, 0.12)
    _santa_head(a, top + 0.12)
    _santa_arm(a, [(0.24, 0, top - 0.1), (0.4, -0.03, top - 0.02), (0.47, -0.06, top + 0.18)])
    _santa_arm(a, [(-0.24, 0, top - 0.1), (-0.33, -0.12, top - 0.2), (-0.28, -0.27, h + 0.2)])


# --- Wreaths (for the front door) -------------------------------------------------


def _wreath_ring(a, seed, radius, mats):
    r = rng(seed)
    a.add(torus(radius, 0.05, at=(0, 0, 0), rot=(math.pi / 2, 0, 0), segments=26, minor_segments=6), mats[0])
    for k in range(44):
        ang = 2 * math.pi * k / 44 + r.uniform(-0.05, 0.05)
        rr = radius + r.uniform(-0.04, 0.04)
        a.add(sphere(0.045, (math.cos(ang) * rr, r.uniform(-0.03, -0.0), math.sin(ang) * rr),
                     scale=(1.3, 0.6, 0.8), segments=7, rings=4, rot=(0, ang, 0)), mats[k % len(mats)])
    return r


def _bow(a, x, z, mat, tails=True):
    for side in (-1, 1):
        a.add(sphere(0.06, (x + side * 0.06, -0.07, z), scale=(1.2, 0.5, 0.7), segments=10, rings=6, rot=(0, side * 0.3, 0)), mat)
        if tails:
            a.box(mat, (0.04, 0.012, 0.16), (x + side * 0.04, -0.06, z - 0.1), rot=(0, side * 0.35, 0))
    a.add(sphere(0.03, (x, -0.08, z), segments=8, rings=5), mat)


def christmas_wreath_01(a):
    # Fir wreath with red berries, pine cones and a red velvet bow.
    radius = 0.22
    r = _wreath_ring(a, 41, radius, ("leaf_dark", "fir_green", "leaf"))
    for k in range(14):
        ang = r.uniform(0, 2 * math.pi)
        a.add(sphere(0.018, (math.cos(ang) * radius, -0.06, math.sin(ang) * radius), segments=6, rings=4), "christmas_red")
    for ang in (2.3, 3.4, 4.0):
        a.add(sphere(0.035, (math.cos(ang) * radius, -0.055, math.sin(ang) * radius), scale=(0.8, 0.8, 1.2), segments=8, rings=6), "wood_mid")
    _bow(a, 0.0, -radius - 0.01, "christmas_red")


def christmas_wreath_02(a):
    # Pale sage wreath with gold baubles, white berries and a cream ribbon.
    radius = 0.21
    r = _wreath_ring(a, 43, radius, ("sage", "leaf_light", "sage"))
    for k in range(9):
        ang = 2 * math.pi * k / 9 + 0.2
        a.add(sphere(0.03, (math.cos(ang) * radius, -0.065, math.sin(ang) * radius), segments=8, rings=5), "gold")
    for k in range(12):
        ang = r.uniform(0, 2 * math.pi)
        a.add(sphere(0.014, (math.cos(ang) * (radius + 0.03), -0.06, math.sin(ang) * (radius + 0.03)), segments=6, rings=4), "snow")
    _bow(a, 0.0, radius + 0.02, "cream", tails=False)


def gift_box_03(a):
    # A wide pile of gifts in red, green, white and gold under the tree.
    _gift(a, 0.42, 0.32, 0.22, (-0.25, 0.05, 0), "christmas_red", "gold", rot=0.2)
    _gift(a, 0.3, 0.3, 0.16, (0.22, -0.02, 0), "fir_green", "snow", rot=-0.35)
    _gift(a, 0.22, 0.18, 0.14, (-0.22, 0.04, 0.22), "snow", "christmas_red", rot=-0.1)
    _gift(a, 0.18, 0.14, 0.2, (0.5, 0.1, 0), "gold", "christmas_red", rot=0.6)
    a.add(cylinder(0.08, 0.2, (0.05, 0.22, 0.1), segments=16), "christmas_red")
    a.add(torus(0.08, 0.01, at=(0.05, 0.22, 0.1), segments=16, minor_segments=4), "gold")


# The new trees and gifts join the families in props.py (one .blend and one
# contact sheet per family); build them with: -- seasonal
from families import props as _props  # noqa: E402

_MORE = {
    "christmas_tree": [
        {"id": "christmas_tree_03", "name": "Snowy white-pot fir", "build": christmas_tree_03,
         "desc": "Snow-dusted fir in a white ceramic pot with silver and ice-blue baubles, warm lights and a silver star."},
        {"id": "christmas_tree_04", "name": "Red and gold classic fir", "build": christmas_tree_04,
         "desc": "Tall fir on a red skirt in a red bucket, a gold tinsel spiral, red and gold baubles and a gold star."},
        {"id": "christmas_tree_05", "name": "Wooden plank tree", "build": christmas_tree_05,
         "desc": "Scandinavian tree of stacked oak planks on a pole with fairy lights, a few baubles and a brass star."},
    ],
    "gift_box": [
        {"id": "gift_box_03", "name": "Red and green gift pile", "build": gift_box_03,
         "desc": "Four wrapped gifts in red, green, white and gold with ribbons, and a round red box."},
    ],
}
for _family in _props.FAMILIES:
    _known = {v["id"] for v in _family["variants"]}
    for _variant in _MORE.get(_family["family"], []):
        if _variant["id"] not in _known:
            _family["variants"].append(_variant)

FAMILIES = [
    {"family": "snowman", "group": "seasonal", "category": "outdoor", "room": "front garden",
     "replaces": "(new seasonal)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 6000, "collision": "cylinder",
     "variants": [
         {"id": "snowman_01", "name": "Top-hat snowman", "build": snowman_01,
          "desc": "Three snowballs, black top hat with a red band, red scarf, coal eyes and buttons, carrot nose, stick arms."},
         {"id": "snowman_02", "name": "Beanie snowman with a broom", "build": snowman_02,
          "desc": "Two snowballs, green knitted beanie with a pompom, striped scarf, coal smile, holding a broom."},
         {"id": "snowman_03", "name": "Earmuff snowman", "build": snowman_03,
          "desc": "Three snowballs, pink earmuffs, a blue striped scarf, red buttons and blue mittens on raised arms."},
     ]},
    {"family": "christmas_wreath", "group": "seasonal", "category": "decor", "room": "front door",
     "replaces": "(new seasonal)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 5000, "collision": "none",
     "variants": [
         {"id": "christmas_wreath_01", "name": "Fir wreath with a red bow", "build": christmas_wreath_01,
          "desc": "Round fir wreath with red berries, pine cones and a red bow at the bottom."},
         {"id": "christmas_wreath_02", "name": "Sage and gold wreath", "build": christmas_wreath_02,
          "desc": "Pale sage wreath with gold baubles, white berries and a cream bow on top."},
     ]},
    {"family": "santa", "group": "seasonal", "category": "outdoor", "room": "front garden",
     "replaces": "(new seasonal)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 9000, "collision": "cylinder",
     "variants": [
         {"id": "santa_01", "name": "Waving Santa with a sack", "build": santa_01,
          "desc": "Santa in a red coat with white fur, black belt and boots, waving, a full sack with a gift at his side."},
         {"id": "santa_03", "name": "Santa with a gift", "build": santa_03,
          "desc": "Santa in a red coat with white fur, holding a big green gift with a red ribbon in both hands."},
     ]},
    {"family": "roof_santa", "group": "seasonal", "category": "outdoor", "room": "roof",
     "replaces": "(new seasonal)", "priority": 3,
     "target": (None, None, None), "tolerance": 0.15, "tri_budget": 14000, "collision": "none",
     "variants": [
         {"id": "santa_02", "name": "Santa stuck in the chimney", "build": santa_02,
          "desc": "A brick chimney with a snowy top and Santa stuck in it up to his belly, waving."},
     ]},
]
