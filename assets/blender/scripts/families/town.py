"""Town library: the neighbours' houses, a few towers for the skyline and
the cars that drive and park on the streets.

Houses face -Y (the street) like every asset. Each house marks its front door
(a.anchors["door"], the outside middle of the door at ground level) so the
game can put the neighbour, the path and the gate there. Car bodies use the
"car_paint" material, which the game recolours per car."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube

WALL_T = 0.25


# --- House parts ------------------------------------------------------------------------


def block(a, mat, x, y, z, w, d, h):
    a.box(mat, (w, d, h), (x, y, z + h / 2))


def window(a, x, y, z, ww, wh, face="front", frame="white_paint", shutters=None, arched=False, panes=True, sill=True):
    """A window on a wall plane. face: front (-Y), back (+Y), left (-X), right (+X).
    (x, y) is the point on the wall surface, z the bottom of the opening."""
    out = {"front": (0, -1), "back": (0, 1), "left": (-1, 0), "right": (1, 0)}[face]
    along_x = face in ("front", "back")

    def put(mat, size_along, size_out, size_up, along, outward, up):
        if along_x:
            a.box(mat, (size_along, size_out, size_up), (x + along, y + out[1] * outward, z + up))
        else:
            a.box(mat, (size_out, size_along, size_up), (x + out[0] * outward, y + along, z + up))

    put(frame, ww + 0.14, 0.06, wh + 0.14, 0, 0.02, wh / 2)
    put("house_glass", ww, 0.07, wh, 0, 0.03, wh / 2)
    if arched:
        r = ww / 2
        if along_x:
            a.add(prism([(math.cos(math.pi * k / 10) * (r + 0.07), math.sin(math.pi * k / 10) * (r + 0.07)) for k in range(11)], 0.06, at=(x, y + out[1] * 0.02, z + wh)), frame)
            a.add(prism([(math.cos(math.pi * k / 10) * r, math.sin(math.pi * k / 10) * r) for k in range(11)], 0.07, at=(x, y + out[1] * 0.03, z + wh)), "house_glass")
    if panes:
        put(frame, 0.04, 0.1, wh, 0, 0.04, wh / 2)
        put(frame, ww, 0.1, 0.04, 0, 0.04, wh * 0.55)
    if sill:
        put(frame, ww + 0.24, 0.14, 0.05, 0, 0.07, -0.03)
    if shutters:
        for s in (-1, 1):
            put(shutters, ww * 0.48, 0.05, wh + 0.04, s * (ww / 2 + ww * 0.26 + 0.07), 0.025, wh / 2)


def door(a, x, y, w=1.0, h=2.15, mat="door_red", frame="white_paint", glass=True, double=False):
    a.box(frame, (w + 0.2, 0.08, h + 0.12), (x, y - 0.03, h / 2 + 0.03))
    a.box(mat, (w, 0.1, h), (x, y - 0.045, h / 2))
    if double:
        a.box(frame, (0.03, 0.11, h), (x, y - 0.05, h / 2))
    if glass:
        a.box("house_glass", (w * 0.5, 0.11, h * 0.3), (x, y - 0.05, h * 0.68))
    a.add(sphere(0.035, (x + w * 0.35, y - 0.12, h * 0.48), segments=8, rings=5), "brass")
    a.anchors = getattr(a, "anchors", {})
    a.anchors["door"] = (x, y - 0.3, 0.0)


def steps(a, x, y, w, n=2, mat="concrete"):
    for k in range(n):
        a.box(mat, (w, 0.35 * (n - k), 0.16), (x, y - 0.35 * (n - k) / 2, 0.08 + 0.16 * k))


def gable_roof(a, mat, x, y, z, w, d, rise, over=0.4, ridge="x", gable_mat=None, t=0.16):
    """Two pitched slabs over a w x d box whose walls end at z. ridge x: the
    ridge runs along X (gables at the sides); ridge y: gables front and back."""
    if ridge == "x":
        half, run = d / 2 + over, w + 2 * over
    else:
        half, run = w / 2 + over, d + 2 * over
    slope = math.atan2(rise, d / 2 if ridge == "x" else w / 2)
    length = half / math.cos(slope) + 0.05
    for s in (-1, 1):
        cx = s * half / 2 * 0.98
        cz = z + rise / 2 - over * math.tan(slope) / 2 + t / 2
        if ridge == "x":
            a.box(mat, (run, length, t), (x, y + cx, cz), rot=(-s * slope, 0, 0))
        else:
            a.box(mat, (length, run, t), (x + cx, y, cz), rot=(0, s * slope, 0))
    # The gable triangles in the wall colour.
    if gable_mat:
        if ridge == "x":
            a.add(prism([(-d / 2, 0.0), (d / 2, 0.0), (0.0, rise)], w - 0.02, at=(x, y, z), axis="X"), gable_mat)
        else:
            a.add(prism([(-w / 2, 0.0), (w / 2, 0.0), (0.0, rise)][::-1], d - 0.02, at=(x, y, z)), gable_mat)


def hip_roof(a, mat, x, y, z, w, d, rise, over=0.45):
    """Hip roof: four slopes up to a short ridge along the longer side."""
    bm = bmesh.new()
    W, D = w / 2 + over, d / 2 + over
    zz = z - over * rise / max(0.1, min(w, d) / 2)
    b = [bm.verts.new((x - W, y - D, zz)), bm.verts.new((x + W, y - D, zz)), bm.verts.new((x + W, y + D, zz)), bm.verts.new((x - W, y + D, zz))]
    if w >= d:
        r = [bm.verts.new((x - (W - D), y, z + rise)), bm.verts.new((x + (W - D), y, z + rise))]
        bm.faces.new((b[0], b[1], r[1], r[0]))
        bm.faces.new((b[1], b[2], r[1]))
        bm.faces.new((b[2], b[3], r[0], r[1]))
        bm.faces.new((b[3], b[0], r[0]))
    else:
        r = [bm.verts.new((x, y - (D - W), z + rise)), bm.verts.new((x, y + (D - W), z + rise))]
        bm.faces.new((b[0], b[1], r[0]))
        bm.faces.new((b[1], b[2], r[1], r[0]))
        bm.faces.new((b[2], b[3], r[1]))
        bm.faces.new((b[3], b[0], r[0], r[1]))
    bm.faces.new((b[3], b[2], b[1], b[0]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    a.add(bm, mat)


def flat_roof(a, x, y, z, w, d, mat="concrete", parapet=0.35, edge="white_paint"):
    a.box(mat, (w + 0.1, d + 0.1, 0.2), (x, y, z + 0.1))
    for s in (-1, 1):
        a.box(edge, (w + 0.2, 0.15, parapet), (x, y + s * (d / 2 + 0.03), z + parapet / 2))
        a.box(edge, (0.15, d + 0.2, parapet), (x + s * (w / 2 + 0.03), y, z + parapet / 2))


def chimney(a, x, y, z0, h, mat="brick"):
    a.box(mat, (0.6, 0.6, h), (x, y, z0 + h / 2))
    a.box("concrete", (0.75, 0.75, 0.1), (x, y, z0 + h + 0.05))


def plinth(a, w, d, h=0.35, mat="stone"):
    a.box(mat, (w + 0.1, d + 0.1, h), (0, 0, h / 2))


def porch(a, x, y, w, d, h, columns=2, col_mat="white_paint", roof_mat="roof_shingle", floor="wood_mid", tapered=False):
    """A porch in front of the wall at y (the porch reaches -Y)."""
    a.box(floor, (w, d, 0.3), (x, y - d / 2, 0.15))
    xs = [x - w / 2 + 0.15 + (w - 0.3) * k / max(1, columns - 1) for k in range(columns)]
    for cx in xs:
        if tapered:
            a.box("stone", (0.35, 0.35, 0.9), (cx, y - d + 0.18, 0.75))
            a.add(cylinder(0.11, h - 1.2, (cx, y - d + 0.18, 1.2 + (h - 1.2) / 2), r2=0.08, segments=8), col_mat)
        else:
            a.add(cylinder(0.1, h - 0.3, (cx, y - d + 0.15, 0.3 + (h - 0.3) / 2), segments=10), col_mat)
    a.box(roof_mat, (w + 0.3, d + 0.3, 0.14), (x, y - d / 2, h + 0.07), rot=(0.12, 0, 0))
    a.box(col_mat, (w + 0.1, 0.12, 0.2), (x, y - d + 0.15, h - 0.05))


def row_windows(a, xs, y, z, ww, wh, face="front", **kw):
    for x in xs:
        window(a, x, y, z, ww, wh, face=face, **kw)


def side_windows(a, w, d, levels, ww=0.9, wh=1.2, **kw):
    for z in levels:
        for s, face in ((-1, "left"), (1, "right")):
            window(a, s * w / 2, 0.0, z, ww, wh, face=face, **kw)


def back_windows(a, xs, d, levels, ww=1.0, wh=1.3, **kw):
    for z in levels:
        row_windows(a, xs, d / 2, z, ww, wh, face="back", **kw)


# --- Houses --------------------------------------------------------------------------------


def cottage(a):
    # Storybook cottage: cream plaster, steep tile roof with two dormers, green shutters, porch hood, chimney.
    w, d, h = 9.0, 7.5, 3.3
    plinth(a, w, d)
    block(a, "plaster_cream", 0, 0, 0.35, w, d, h)
    gable_roof(a, "roof_tile", 0, 0, 0.35 + h, w, d, 3.6, over=0.5, ridge="x", gable_mat="plaster_cream")
    for x in (-2.2, 2.2):
        block(a, "plaster_cream", x, -d / 2 + 0.6, 0.35 + h + 0.2, 1.6, 1.4, 1.5)
        gable_roof(a, "roof_tile", x, -d / 2 + 0.6, 0.35 + h + 1.7, 1.6, 1.4, 0.8, over=0.2, ridge="y", gable_mat="plaster_cream")
        window(a, x, -d / 2 - 0.1, 0.35 + h + 0.45, 0.8, 0.9, frame="white_paint")
    row_windows(a, (-2.8, 2.8), -d / 2, 1.2, 1.2, 1.3, shutters="door_green")
    door(a, 0.0, -d / 2, mat="door_green")
    a.box("roof_tile", (1.9, 1.0, 0.12), (0, -d / 2 - 0.45, 2.75), rot=(0.25, 0, 0))
    for s in (-1, 1):
        a.add(tube([(s * 0.8, -d / 2, 2.4), (s * 0.8, -d / 2 - 0.8, 2.6)], 0.04, 6), "wood_dark")
    steps(a, 0.0, -d / 2 - 0.05, 1.6)
    side_windows(a, w, d, (1.3,), shutters="door_green")
    back_windows(a, (-2.5, 2.5), d, (1.2,))
    chimney(a, 3.0, 1.2, 0.35 + h + 1.5, 3.0)


def colonial(a):
    # Two-storey colonial: white siding with board lines, black shutters, slate roof, columned portico.
    w, d, f = 11.5, 8.0, 3.0
    plinth(a, w, d, 0.4, "brick")
    block(a, "siding_white", 0, 0, 0.4, w, d, 2 * f)
    for k in range(int(2 * f / 0.3)):
        a.box("siding_grey", (w + 0.02, d + 0.02, 0.02), (0, 0, 0.5 + k * 0.3))
    gable_roof(a, "roof_slate", 0, 0, 0.4 + 2 * f, w, d, 2.6, over=0.35, ridge="x", gable_mat="siding_white")
    for z in (1.2, 1.2 + f):
        row_windows(a, (-4.2, -2.2, 2.2, 4.2), -d / 2, z, 1.0, 1.5, shutters="wood_black")
    window(a, 0.0, -d / 2, 1.2 + f, 1.0, 1.4, shutters="wood_black")
    door(a, 0.0, -d / 2, mat="wood_black", w=1.1)
    for s in (-1, 1):
        a.add(cylinder(0.13, 2.9, (s * 1.0, -d / 2 - 1.3, 0.4 + 1.45), segments=12), "white_paint")
    a.box("white_paint", (2.6, 1.6, 0.25), (0, -d / 2 - 0.75, 3.4))
    a.add(prism([(-1.4, 0.0), (1.4, 0.0), (0.0, 0.8)][::-1], 1.7, at=(0, -d / 2 - 0.75, 3.52)), "white_paint")
    steps(a, 0.0, -d / 2 - 0.1, 2.4, 3, "brick")
    a.box("brick", (2.4, 1.6, 0.4), (0, -d / 2 - 0.8, 0.2))
    side_windows(a, w, d, (1.2, 1.2 + f), shutters="wood_black")
    back_windows(a, (-3.5, 0.0, 3.5), d, (1.2, 1.2 + f))
    chimney(a, -w / 2 + 0.6, 0.0, 0.4 + 2 * f, 3.4)


def modern(a):
    # Modern two-cube house: white render and cedar cladding, flat roofs, tall glazing, cantilevered upper box.
    plinth(a, 12.0, 8.0, 0.2, "concrete")
    block(a, "plaster_white", -1.5, 0.0, 0.2, 8.0, 8.0, 3.2)
    block(a, "cedar", 1.5, 0.4, 3.4, 9.0, 7.2, 3.1)
    for k in range(30):
        a.box("wood_dark", (0.03, 7.24, 3.1), (-2.9 + k * 0.3, 0.4, 4.95))
    flat_roof(a, -1.5, 0.0, 3.4, 8.0, 8.0, edge="plaster_white", parapet=0.1)
    flat_roof(a, 1.5, 0.4, 6.5, 9.0, 7.2, edge="wood_black", parapet=0.25)
    a.box("house_glass", (4.5, 0.1, 2.6), (-3.0, -4.03, 1.55))
    for k in range(4):
        a.box("wood_black", (0.06, 0.12, 2.6), (-5.25 + k * 1.5, -4.05, 1.55))
    a.box("house_glass", (6.0, 0.1, 1.6), (1.8, -3.25, 4.6))
    a.box("wood_black", (6.1, 0.14, 0.08), (1.8, -3.27, 5.4))
    door(a, 1.4, -4.0, w=1.1, h=2.4, mat="wood_black", frame="wood_black", glass=False)
    a.box("concrete", (3.0, 1.6, 0.08), (1.4, -4.8, 3.3))
    a.box("concrete", (2.2, 1.6, 0.15), (1.4, -4.8, 0.075))
    for s in (-1, 1):
        a.box("house_glass", (0.1, 3.0, 1.4), (1.5 + s * 4.53, 0.4, 4.7))
    a.box("house_glass", (6.0, 0.1, 1.5), (1.5, 4.03, 4.6))
    a.box("house_glass", (4.0, 0.1, 2.3), (-2.0, 4.03, 1.4))
    # A planter box in front.
    a.box("concrete", (3.0, 0.6, 0.6), (-4.0, -4.8, 0.3))
    for k in range(5):
        a.add(sphere(0.3, (-5.2 + k * 0.6, -4.8, 0.75), segments=8, rings=5), "leaf")


def mediterranean(a):
    # Mediterranean villa: warm ochre stucco, terracotta hip roof, arched windows, wrought-iron balcony.
    w, d, f = 11.0, 9.0, 3.1
    plinth(a, w, d, 0.3, "stone")
    block(a, "plaster_ochre", 0, 0, 0.3, w, d, 2 * f)
    hip_roof(a, "roof_tile", 0, 0, 0.3 + 2 * f, w, d, 2.2, over=0.6)
    for x in (-3.6, 3.6):
        window(a, x, -d / 2, 1.0, 1.2, 1.6, arched=True, frame="plaster_cream", sill=False)
    door(a, 0.0, -d / 2, w=1.6, h=2.4, mat="wood_dark", frame="plaster_cream", double=True, glass=False)
    a.add(prism([(math.cos(math.pi * k / 10) * 0.9, math.sin(math.pi * k / 10) * 0.9) for k in range(11)], 0.1, at=(0, -d / 2 - 0.04, 2.45)), "plaster_cream")
    for x in (-3.6, 0.0, 3.6):
        window(a, x, -d / 2, 1.0 + f, 1.1, 1.8, frame="plaster_cream", shutters="door_green", panes=True)
    a.box("stone", (4.6, 1.1, 0.14), (0, -d / 2 - 0.55, f + 0.35))
    for k in range(19):
        a.add(cylinder(0.015, 0.9, (-2.25 + k * 0.25, -d / 2 - 1.05, f + 0.87), segments=5), "metal_black")
    a.box("metal_black", (4.6, 0.05, 0.05), (0, -d / 2 - 1.05, f + 1.32))
    for s in (-1, 1):
        a.box("stone", (0.06, 1.1, 0.05), (s * 2.27, -d / 2 - 0.55, f + 1.32))
    side_windows(a, w, d, (1.0, 1.0 + f), frame="plaster_cream", shutters="door_green")
    back_windows(a, (-3.0, 3.0), d, (1.0, 1.0 + f), frame="plaster_cream")
    for s in (-1, 1):
        a.add(lathe([(0.25, 0.0), (0.35, 0.3), (0.3, 0.6), (0.33, 0.65)], at=(s * 1.6, -d / 2 - 0.6, 0.0), segments=12), "terracotta")
        a.add(sphere(0.45, (s * 1.6, -d / 2 - 0.6, 0.95), segments=10, rings=6), "leaf_dark")
    chimney(a, 2.5, 1.5, 0.3 + 2 * f + 1.0, 1.9, "plaster_ochre")


def tudor(a):
    # Tudor: brick ground floor, cream upper floor with dark half-timbering, steep cross gable.
    w, d, f = 10.0, 8.0, 3.0
    plinth(a, w, d, 0.3, "brick_dark")
    block(a, "brick", 0, 0, 0.3, w, d, f)
    block(a, "plaster_cream", 0, 0, 0.3 + f, w + 0.15, d + 0.15, f)
    z0 = 0.3 + f
    for x in [-w / 2 + k * w / 8 for k in range(9)]:
        a.box("wood_walnut", (0.16, d + 0.2, f), (x, 0, z0 + f / 2))
    for y in (-d / 2 - 0.08, d / 2 + 0.08):
        a.box("wood_walnut", (w + 0.2, 0.16, 0.16), (0, y, z0 + 0.08))
        a.box("wood_walnut", (w + 0.2, 0.16, 0.16), (0, y, z0 + f - 0.08))
        for k in range(4):
            cx = -w / 2 + w / 8 + k * w / 4
            a.box("wood_walnut", (0.12, 0.17, f * 1.05), (cx, y, z0 + f / 2), rot=(0, 0.55 * (1 if k % 2 else -1), 0))
    gable_roof(a, "roof_slate", 0, 0, 0.3 + 2 * f, w, d, 3.6, over=0.4, ridge="x", gable_mat="plaster_cream")
    # Front cross gable over the door bay.
    block(a, "plaster_cream", -2.0, -d / 2 - 0.6, 0.3 + f, 3.2, 1.2, f)
    gable_roof(a, "roof_slate", -2.0, -d / 2 - 0.2, 0.3 + 2 * f, 3.2, 2.0, 2.6, over=0.3, ridge="y", gable_mat="plaster_cream")
    for k in range(3):
        beam = 2.2 if k == 1 else 1.0
        a.box("wood_walnut", (0.12, 0.08, beam), (-2.0 + (k - 1) * 0.9, -d / 2 - 1.25, 0.3 + 2 * f + beam / 2), rot=(0, 0, 0))
    door(a, -2.0, -d / 2, mat="wood_dark", frame="wood_walnut", glass=False)
    a.add(prism([(math.cos(math.pi * k / 8) * 0.6, math.sin(math.pi * k / 8) * 0.35) for k in range(9)], 0.08, at=(-2.0, -d / 2 - 0.05, 2.18)), "wood_dark")
    row_windows(a, (1.0, 3.2), -d / 2, 1.1, 1.4, 1.3, frame="white_paint")
    window(a, -2.0, -d / 2 - 1.2, 1.1 + f, 1.4, 1.2, frame="wood_walnut")
    row_windows(a, (1.5, 3.5), -d / 2 - 0.08, 1.1 + f, 1.0, 1.1, frame="wood_walnut")
    side_windows(a, w, d, (1.1,), frame="white_paint")
    back_windows(a, (-2.5, 2.5), d, (1.1, 1.1 + f))
    chimney(a, 3.6, 1.0, 0.3 + 2 * f + 1.6, 3.0, "brick_dark")


def bungalow(a):
    # Craftsman bungalow: sage siding, low wide gable, deep porch with tapered columns on stone piers.
    w, d, h = 12.0, 9.0, 3.2
    plinth(a, w, d, 0.5, "stone")
    block(a, "plaster_sage", 0, 0, 0.5, w, d, h)
    for k in range(int(h / 0.25)):
        a.box("sage", (w + 0.02, d + 0.02, 0.02), (0, 0, 0.6 + k * 0.25))
    gable_roof(a, "roof_shingle", 0, 0, 0.5 + h, w, d, 2.2, over=0.9, ridge="x", gable_mat="plaster_sage")
    porch(a, -1.5, -d / 2, 7.0, 2.6, 3.4, columns=3, col_mat="white_paint", roof_mat="roof_shingle", floor="wood_mid", tapered=True)
    door(a, -1.5, -d / 2, mat="door_red", w=1.0)
    row_windows(a, (-4.2, 1.5, 4.3), -d / 2, 1.3, 1.5, 1.4, frame="white_paint", panes=True)
    side_windows(a, w, d, (1.3,), frame="white_paint")
    back_windows(a, (-3.5, 0.0, 3.5), d, (1.3,))
    block(a, "plaster_sage", 3.6, -d / 2 + 1.0, 0.5 + h, 2.4, 1.6, 1.0)
    gable_roof(a, "roof_shingle", 3.6, -d / 2 + 1.0, 0.5 + h + 1.0, 2.4, 1.6, 0.5, over=0.2, ridge="x", gable_mat="plaster_sage")
    window(a, 3.6, -d / 2 + 0.8, 0.5 + h + 0.2, 1.6, 0.6, frame="white_paint")
    chimney(a, -w / 2 + 0.5, 1.5, 0.5 + h + 0.5, 2.6, "stone")


def farmhouse(a):
    # Modern farmhouse: white board-and-batten, black metal roof and windows, long porch, front gable.
    w, d, f = 12.0, 8.5, 3.0
    plinth(a, w, d, 0.3, "concrete")
    block(a, "siding_white", 0, 0, 0.3, w, d, 2 * f)
    for k in range(int(w / 0.4) + 1):
        a.box("white_paint", (0.05, d + 0.04, 2 * f), (-w / 2 + k * 0.4, 0, 0.3 + f))
    for k in range(int(d / 0.4) + 1):
        a.box("white_paint", (w + 0.04, 0.05, 2 * f), (0, -d / 2 + k * 0.4, 0.3 + f))
    gable_roof(a, "roof_metal", 0, 0, 0.3 + 2 * f, w, d, 3.2, over=0.3, ridge="x", gable_mat="siding_white")
    block(a, "siding_white", 2.5, -d / 2 - 0.3, 0.3, 4.0, 0.6, 2 * f)
    gable_roof(a, "roof_metal", 2.5, -d / 2 + 0.8, 0.3 + 2 * f, 4.0, 2.8, 2.0, over=0.3, ridge="y", gable_mat="siding_white")
    porch(a, -2.5, -d / 2, 6.5, 2.2, 3.0, columns=4, col_mat="wood_black", roof_mat="roof_metal", floor="wood_mid")
    door(a, -2.5, -d / 2, mat="wood_black", frame="wood_black", w=1.1)
    for x in (-4.6, -0.6):
        window(a, x, -d / 2, 1.1, 1.1, 1.6, frame="wood_black", panes=False)
    window(a, 2.5, -d / 2 - 0.6, 1.1, 2.4, 1.8, frame="wood_black", panes=False)
    window(a, 2.5, -d / 2 - 0.6, 1.1 + f, 1.4, 1.6, frame="wood_black", panes=False)
    for x in (-4.6, -2.5, -0.6):
        window(a, x, -d / 2, 1.1 + f, 1.0, 1.3, frame="wood_black", panes=False)
    side_windows(a, w, d, (1.1, 1.1 + f), frame="wood_black", panes=False)
    back_windows(a, (-3.5, 0.0, 3.5), d, (1.1, 1.1 + f), frame="wood_black", panes=False)


def townhouse(a):
    # Pair of brick townhouses: three storeys, bay windows, stone cornice, flat roof, stoops.
    w, d, f = 11.0, 9.0, 3.0
    plinth(a, w, d, 0.6, "stone")
    block(a, "brick", 0, 0, 0.6, w, d, 3 * f)
    a.box("stone", (w + 0.3, d + 0.3, 0.4), (0, 0, 0.6 + 3 * f + 0.2))
    a.box("stone", (w + 0.1, d + 0.1, 0.15), (0, 0, 0.6 + f))
    flat_roof(a, 0, 0, 0.6 + 3 * f + 0.4, w, d, edge="stone", parapet=0.5)
    a.box("brick_dark", (0.3, d + 0.05, 3 * f + 0.4), (0, 0, 0.6 + 1.5 * f + 0.2))
    first = True
    for s, col in ((-1, "door_navy"), (1, "door_red")):
        cx = s * w / 4
        # Bay window over two floors.
        a.box("white_paint", (2.4, 0.7, 2 * f - 0.4), (cx + s * 0.6, -d / 2 - 0.35, 0.6 + 0.5 + f - 0.2))
        for z in (1.2, 1.2 + f):
            a.box("house_glass", (2.0, 0.75, 1.5), (cx + s * 0.6, -d / 2 - 0.36, 0.6 + z - 0.4 + 0.75))
        a.box("roof_slate", (2.6, 0.9, 0.12), (cx + s * 0.6, -d / 2 - 0.4, 0.6 + 2 * f + 0.1))
        if first:
            door(a, cx - s * 1.3, -d / 2, mat=col, w=1.0, h=2.3)
            first = False
        else:
            a.box("white_paint", (1.2, 0.08, 2.42), (cx - s * 1.3, -d / 2 - 0.03, 0.6 + 1.21))
            a.box(col, (1.0, 0.1, 2.3), (cx - s * 1.3, -d / 2 - 0.045, 0.6 + 1.15))
        for k in range(3):
            a.box("stone", (1.4, 0.35 * (3 - k), 0.2), (cx - s * 1.3, -d / 2 - 0.35 * (3 - k) / 2, 0.1 + 0.2 * k))
        row_windows(a, (cx - 1.3, cx + 0.9), -d / 2, 0.6 + 1.2 + 2 * f, 1.0, 1.5, frame="white_paint")
    door_anchor = a.anchors["door"]
    a.anchors["door"] = (door_anchor[0], door_anchor[1] - 0.8, 0.0)
    side_windows(a, w, d, (0.6 + 1.2, 0.6 + 1.2 + f, 0.6 + 1.2 + 2 * f), frame="white_paint")
    back_windows(a, (-3.5, -1.5, 1.5, 3.5), d, (0.6 + 1.2, 0.6 + 1.2 + f))


def a_frame(a):
    # A-frame cabin: steep black roof to the ground, glazed timber gable front, a deck.
    w, d, h = 8.0, 10.0, 7.5
    a.box("concrete", (w + 0.4, d + 0.4, 0.3), (0, 0, 0.15))
    half = w / 2 + 0.4
    slope = math.atan2(h, half)
    length = math.hypot(half, h) + 0.1
    for s in (-1, 1):
        a.box("wood_black", (0.25, d + 0.6, length), (s * half / 2, 0, 0.3 + h / 2), rot=(0, -s * (math.pi / 2 - slope), 0))
    a.add(prism([(-half + 0.2, 0.0), (half - 0.2, 0.0), (0.0, h - 0.2)][::-1], d - 0.2, at=(0, 0, 0.3)), "cedar")
    a.add(prism([(-half + 0.8, 0.0), (half - 0.8, 0.0), (0.0, h - 1.4)][::-1], 0.1, at=(0, -d / 2 + 0.02, 0.4)), "house_glass")
    for x in (-1.5, 0.0, 1.5):
        a.box("wood_black", (0.08, 0.14, h - 1.4 - abs(x) * 1.6), (x, -d / 2 - 0.02, 0.4 + (h - 1.4 - abs(x) * 1.6) / 2))
    a.box("wood_black", (w - 1.4, 0.14, 0.1), (0, -d / 2 - 0.02, 3.0))
    door(a, 0.0, -d / 2 - 0.05, mat="cedar", frame="wood_black", w=1.2, h=2.3, glass=True)
    a.box("wood_mid", (w + 1.0, 2.2, 0.2), (0, -d / 2 - 1.1, 0.4))
    for x in (-w / 2, w / 2):
        a.box("wood_mid", (0.1, 2.2, 1.0), (x, -d / 2 - 1.1, 0.9))
    chimney(a, 1.2, 2.0, h - 1.5, 2.2, "metal_black")


def victorian(a):
    # Victorian: pastel blue siding, a round corner turret with a cone roof, bay, white gingerbread trim.
    w, d, f = 10.0, 9.0, 3.1
    plinth(a, w, d, 0.6, "brick")
    block(a, "plaster_blue", 0, 0, 0.6, w, d, 2 * f)
    for k in range(int(2 * f / 0.25)):
        a.box("siding_white", (w + 0.02, d + 0.02, 0.015), (0, 0, 0.7 + k * 0.25))
    gable_roof(a, "roof_slate", 0.8, 0, 0.6 + 2 * f, w - 1.6, d, 3.4, over=0.35, ridge="y", gable_mat="plaster_blue")
    gable_roof(a, "roof_slate", -2.5, 0, 0.6 + 2 * f, 5.0, d, 2.0, over=0.0, ridge="x", gable_mat="plaster_blue")
    # Turret.
    tx, ty = -w / 2 + 0.6, -d / 2 + 0.6
    a.add(cylinder(1.5, 2 * f + 1.0, (tx, ty, 0.6 + f + 0.5), segments=16), "plaster_pink")
    a.add(cylinder(1.7, 3.2, (tx, ty, 0.6 + 2 * f + 1.0 + 1.6), r2=0.05, segments=16), "roof_slate")
    a.add(cylinder(0.04, 0.8, (tx, ty, 0.6 + 2 * f + 1.0 + 3.5), segments=6), "metal_black")
    for k in range(5):
        ang = -math.pi / 2 + (k - 2) * 0.55
        cx, cy = tx + math.cos(ang) * 1.5, ty + math.sin(ang) * 1.5
        for z in (1.2, 1.2 + f):
            a.box("white_paint", (0.62, 0.62, 1.5), (cx, cy, 0.6 + z + 0.75), rot=(0, 0, ang + math.pi / 2))
            a.box("house_glass", (0.5, 0.66, 1.3), (cx, cy, 0.6 + z + 0.75), rot=(0, 0, ang + math.pi / 2))
    porch(a, 2.2, -d / 2, 5.0, 2.0, 3.2, columns=4, col_mat="white_paint", roof_mat="roof_slate", floor="wood_mid")
    for k in range(16):
        a.add(cylinder(0.03, 0.6, (-0.2 + k * 0.32, -d / 2 - 1.85, 0.6), segments=5), "white_paint")
    door(a, 2.2, -d / 2, mat="door_navy", w=1.1, h=2.3)
    row_windows(a, (4.0,), -d / 2, 1.3, 1.0, 1.7, frame="white_paint")
    row_windows(a, (1.2, 3.8), -d / 2, 1.3 + f, 1.0, 1.6, frame="white_paint")
    window(a, 0.8, -d / 2 - 0.05, 0.6 + 2 * f + 0.5, 0.9, 1.3, frame="white_paint", arched=True)
    side_windows(a, w, d, (1.3, 1.3 + f), frame="white_paint")
    back_windows(a, (-2.5, 2.5), d, (1.3, 1.3 + f))
    chimney(a, 3.0, 2.0, 0.6 + 2 * f + 1.6, 2.6, "brick")


def scandi(a):
    # Nordic house: black vertical boards, steep roof without eaves, one huge gable window, white frames.
    w, d, f = 8.0, 11.0, 3.0
    plinth(a, w, d, 0.25, "concrete")
    block(a, "wood_black", 0, 0, 0.25, w, d, f + 0.6)
    for k in range(int(w / 0.25)):
        a.box("charcoal", (0.04, d + 0.04, f + 0.6), (-w / 2 + k * 0.25, 0, 0.25 + (f + 0.6) / 2))
    gable_roof(a, "roof_metal", 0, 0, 0.25 + f + 0.6, w, d, 3.8, over=0.12, ridge="y", gable_mat="wood_black")
    a.add(prism([(-2.6, 0.0), (2.6, 0.0), (0.0, 2.9)][::-1], 0.1, at=(0, -d / 2 - 0.02, f + 0.9)), "house_glass")
    a.box("white_paint", (5.4, 0.12, 0.1), (0, -d / 2 - 0.03, f + 0.9))
    window(a, -1.8, -d / 2, 0.9, 2.4, 2.0, frame="white_paint", panes=False)
    door(a, 2.2, -d / 2, mat="cedar", frame="white_paint", w=1.0, h=2.3, glass=False)
    a.box("cedar", (3.0, 1.4, 0.15), (2.0, -d / 2 - 0.7, 0.33))
    for s, face in ((-1, "left"), (1, "right")):
        for y in (-2.5, 1.0, 3.5):
            window(a, s * w / 2, y, 1.1, 0.9, 1.3, face=face, frame="white_paint", panes=False)
    back_windows(a, (-2.0, 2.0), d, (1.1,), frame="white_paint", panes=False)
    chimney(a, -1.5, 2.5, 0.25 + f + 0.6 + 2.6, 1.8, "metal_black")


def split_level(a):
    # Split-level: low brick wing with a garage, taller yellow-sided wing, offset roofs.
    plinth(a, 13.0, 8.5, 0.3, "concrete")
    block(a, "brick", -3.0, 0.0, 0.3, 7.0, 8.5, 3.0)
    gable_roof(a, "roof_shingle", -3.0, 0.0, 3.3, 7.0, 8.5, 1.8, over=0.5, ridge="x", gable_mat="brick")
    block(a, "siding_yellow", 3.5, 0.5, 0.3, 6.0, 7.5, 5.6)
    for k in range(int(5.6 / 0.25)):
        a.box("ochre", (6.02, 7.52, 0.02), (3.5, 0.5, 0.4 + k * 0.25))
    gable_roof(a, "roof_shingle", 3.5, 0.5, 5.9, 6.0, 7.5, 2.0, over=0.5, ridge="y", gable_mat="siding_yellow")
    a.box("white_paint", (4.4, 0.08, 2.4), (-4.0, -4.27, 1.5))
    for k in range(6):
        a.box("siding_white", (4.2, 0.1, 0.36), (-4.0, -4.3, 0.5 + k * 0.38), bevel=0.02)
    window(a, -0.6, -4.25, 1.2, 1.4, 1.3, frame="white_paint")
    row_windows(a, (2.3, 4.7), -3.25, 3.3, 1.2, 1.4, frame="white_paint")
    door(a, 3.5, -3.25, mat="door_navy", w=1.0, h=2.2)
    steps(a, 3.5, -3.3, 1.6, 2)
    window(a, 5.3, -3.25, 1.0, 0.8, 1.2, frame="white_paint")
    side_windows(a, 13.0, 8.0, (1.2,), frame="white_paint")
    back_windows(a, (-4.0, -1.5, 2.3, 4.7), 8.5, (1.2,))


def stone_house(a):
    # Old stone house: grey fieldstone, red tile roof, wooden shutters, a pergola with a vine.
    w, d, f = 10.0, 8.0, 3.0
    block(a, "stone", 0, 0, 0.0, w, d, 2 * f)
    for k in range(60):
        x = -w / 2 + (k * 1.37) % w
        z = 0.3 + (k * 0.71) % (2 * f - 0.4)
        a.box("concrete", (0.5, d + 0.05, 0.18), (x, 0, z), bevel=0.04)
    gable_roof(a, "roof_tile", 0, 0, 2 * f, w, d, 2.2, over=0.4, ridge="x", gable_mat="stone")
    row_windows(a, (-3.0, 3.0), -d / 2, 1.0, 0.9, 1.3, frame="wood_mid", shutters="wood_mid")
    row_windows(a, (-3.0, 0.0, 3.0), -d / 2, 1.0 + f, 0.9, 1.2, frame="wood_mid", shutters="wood_mid")
    door(a, 0.0, -d / 2, mat="wood_mid", frame="stone", w=1.2, h=2.3, glass=False)
    for x in (-1.6, 1.6):
        for y in (-d / 2 - 2.2,):
            a.box("wood_mid", (0.16, 0.16, 2.6), (x, y, 1.3))
    for k in range(6):
        a.box("wood_mid", (0.1, 2.5, 0.14), (-1.6 + k * 0.64, -d / 2 - 1.1, 2.65))
    a.box("wood_mid", (3.5, 0.14, 0.18), (0, -d / 2 - 2.2, 2.55))
    for k in range(9):
        a.add(sphere(0.35, (-1.6 + k * 0.4, -d / 2 - 1.1 + (k % 3 - 1) * 0.6, 2.85), segments=8, rings=5), "leaf")
    side_windows(a, w, d, (1.0, 1.0 + f), frame="wood_mid", shutters="wood_mid")
    back_windows(a, (-2.5, 2.5), d, (1.0, 1.0 + f), frame="wood_mid")
    chimney(a, -3.5, 1.0, 2 * f + 1.0, 2.0, "stone")


# --- Towers ----------------------------------------------------------------------------------


def tower_glass(a):
    # Glass office tower: blue curtain wall with mullions, setback crown and roof plant.
    w, d, h = 22.0, 18.0, 64.0
    a.box("concrete", (w + 2, d + 2, 4.0), (0, 0, 2.0))
    a.box("tower_glass", (w, d, h), (0, 0, 4 + h / 2))
    for z in range(0, int(h), 4):
        a.box("silver", (w + 0.15, d + 0.15, 0.3), (0, 0, 4 + z))
    for k in range(12):
        x = -w / 2 + k * w / 11
        a.box("silver", (0.2, d + 0.2, h), (x, 0, 4 + h / 2))
    for k in range(10):
        y = -d / 2 + k * d / 9
        a.box("silver", (w + 0.2, 0.2, h), (0, y, 4 + h / 2))
    a.box("tower_glass", (w - 6, d - 6, 6.0), (0, 0, 4 + h + 3))
    a.box("concrete", (6, 5, 3), (3, 2, 4 + h + 7.5))
    a.add(cylinder(0.25, 8.0, (-5, -3, 4 + h + 10), segments=8), "silver")


def tower_residential(a):
    # Residential tower: white with alternating balconies and glass railings.
    w, d, h = 20.0, 16.0, 52.0
    a.box("concrete", (w + 1, d + 1, 3.6), (0, 0, 1.8))
    a.box("plaster_white", (w, d, h), (0, 0, 3.6 + h / 2))
    for i, z in enumerate(range(0, int(h) - 2, 3)):
        a.box("house_glass", (w + 0.05, d + 0.05, 1.7), (0, 0, 3.6 + z + 1.4))
        off = 2.5 if i % 2 else -2.5
        for s in (-1, 1):
            a.box("concrete", (6.0, 1.6, 0.2), (off + s * 5.0, -d / 2 - 0.8, 3.6 + z + 0.3))
            a.box("glass", (6.0, 0.05, 1.0), (off + s * 5.0, -d / 2 - 1.58, 3.6 + z + 0.9))
            a.box("concrete", (6.0, 1.6, 0.2), (-off + s * 5.0, d / 2 + 0.8, 3.6 + z + 0.3))
    a.box("concrete", (w + 0.6, d + 0.6, 1.0), (0, 0, 3.6 + h + 0.5))


def tower_deco(a):
    # Stepped art-deco tower: warm stone with vertical piers, three setbacks and a spire.
    a.box("stone", (24, 20, 6), (0, 0, 3))
    z = 6.0
    for w, d, h in ((22, 18, 26), (17, 14, 16), (12, 10, 12), (7, 6, 8)):
        a.box("plaster_sand", (w, d, h), (0, 0, z + h / 2))
        for k in range(int(w / 1.6)):
            x = -w / 2 + 0.8 + k * 1.6
            a.box("tower_glass_warm", (0.8, d + 0.1, h - 1.0), (x, 0, z + h / 2))
        for k in range(int(d / 1.6)):
            y = -d / 2 + 0.8 + k * 1.6
            a.box("tower_glass_warm", (w + 0.1, 0.8, h - 1.0), (0, y, z + h / 2))
        a.box("stone", (w + 0.4, d + 0.4, 0.6), (0, 0, z + h))
        z += h + 0.6
    a.add(cylinder(1.2, 10.0, (0, 0, z + 5), r2=0.05, segments=12), "silver")


def apartment_block(a):
    # Mid-rise brick apartments: eight floors, punched windows, ground-floor shops with awnings.
    w, d, h = 26.0, 14.0, 26.0
    a.box("brick", (w, d, h), (0, 0, h / 2))
    a.box("concrete", (w + 0.4, d + 0.4, 0.8), (0, 0, h + 0.4))
    a.box("concrete", (w + 0.1, d + 0.1, 4.0), (0, 0, 2.0))
    for k in range(5):
        x = -w / 2 + 2.6 + k * 5.2
        a.box("house_glass", (4.2, 0.1, 2.6), (x, -d / 2 - 0.02, 1.6))
        a.box(("door_red", "door_green", "door_navy", "kid_orange", "roof_slate")[k], (4.6, 1.2, 0.1), (x, -d / 2 - 0.6, 3.2), rot=(0.35, 0, 0))
    for fl in range(7):
        zz = 4.8 + fl * 3.0
        for k in range(10):
            x = -w / 2 + 1.3 + k * 2.6
            window(a, x, -d / 2, zz, 1.2, 1.6, frame="plaster_white", sill=True, panes=False)
            window(a, x, d / 2, zz, 1.2, 1.6, face="back", frame="plaster_white", sill=False, panes=False)
        for k in range(5):
            y = -d / 2 + 1.4 + k * 2.8
            for s, face in ((-1, "left"), (1, "right")):
                window(a, s * w / 2, y, zz, 1.2, 1.6, face=face, frame="plaster_white", sill=False, panes=False)


# --- Cars (front at -Y) --------------------------------------------------------------------


def _bevelled(bm, amount):
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=amount, offset_type="OFFSET", segments=2, profile=0.5, affect="EDGES", clamp_overlap=True)
    return bm


def car_body(a, length, width, profile, cabin, wheel_r=0.33, wheelbase=None, paint="car_paint", bumper="metal_black",
             lights=(0.62, 0.7), extra=None):
    """profile: side outline of the lower body [(y, z)] from front bottom round;
    cabin: side outline of the glasshouse [(y, z)]. Both are extruded across X."""
    body = prism([(y, z) for y, z in profile], width, axis="X")
    a.add(_bevelled(body, 0.06), paint)
    glass = prism([(y, z) for y, z in cabin], width - 0.16, axis="X")
    a.add(_bevelled(glass, 0.05), "car_glass")
    # Roof skin over the glasshouse, a little narrower than the glass top.
    top = [p for p in cabin if p[1] >= max(z for _, z in cabin) - 0.02]
    if len(top) >= 2:
        y0, y1 = min(p[0] for p in top), max(p[0] for p in top)
        zt = max(z for _, z in cabin)
        a.box(paint, (width - 0.2, y1 - y0 + 0.1, 0.06), (0, (y0 + y1) / 2, zt + 0.01), bevel=0.025)
    # Pillars between the windows.
    ys = sorted(p[0] for p in cabin)
    mid = (ys[0] + ys[-1]) / 2
    zb = min(z for _, z in cabin)
    zt = max(z for _, z in cabin)
    for s in (-1, 1):
        a.box(paint, (0.04, 0.1, zt - zb), (s * (width / 2 - 0.08), mid, (zb + zt) / 2 + 0.02))
    wb = wheelbase or length * 0.6
    for y in (-wb / 2, wb / 2):
        for s in (-1, 1):
            a.add(cylinder(wheel_r, 0.22, (s * (width / 2 - 0.1), y, wheel_r), segments=16, axis="X"), "rubber")
            a.add(cylinder(wheel_r * 0.6, 0.24, (s * (width / 2 - 0.1), y, wheel_r), segments=12, axis="X"), "silver")
            a.add(torus(wheel_r + 0.04, 0.05, at=(s * (width / 2 - 0.02), y, wheel_r + 0.02), segments=16, minor_segments=4, rot=(0, math.pi / 2, 0)), "metal_black")
    front = min(y for y, _ in profile)
    back = max(y for y, _ in profile)
    lz, tz = lights
    for s in (-1, 1):
        a.box("car_light", (0.36, 0.08, 0.12), (s * (width / 2 - 0.27), front - 0.005, lz), bevel=0.02)
        a.box("car_tail", (0.3, 0.08, 0.12), (s * (width / 2 - 0.24), back + 0.005, tz), bevel=0.02)
        a.box(paint, (0.06, 0.12, 0.05), (s * (width / 2 + 0.03), front + (back - front) * 0.3, zb + 0.08))
    a.box(bumper, (width + 0.02, 0.14, 0.2), (0, front + 0.04, 0.38), bevel=0.04)
    a.box(bumper, (width + 0.02, 0.14, 0.2), (0, back - 0.04, 0.4), bevel=0.04)
    a.box("metal_black", (width * 0.45, 0.05, 0.14), (0, front + 0.01, 0.58))
    a.box("car_plate", (0.52, 0.03, 0.11), (0, front - 0.03, 0.4))
    a.box("car_plate", (0.52, 0.03, 0.11), (0, back + 0.03, 0.56))
    if extra:
        extra(a)


def sedan(a):
    # Four-door saloon: long bonnet and boot, six-light glasshouse.
    L, W = 4.6, 1.8
    car_body(a, L, W, [(-2.3, 0.3), (2.3, 0.3), (2.3, 0.75), (1.7, 0.92), (-1.5, 0.92), (-2.3, 0.8)],
             [(-1.05, 0.9), (1.4, 0.9), (0.95, 1.4), (-0.4, 1.42)], wheelbase=2.75, lights=(0.72, 0.82))


def hatchback(a):
    # Compact five-door hatchback: short nose, upright tailgate.
    L, W = 4.0, 1.76
    car_body(a, L, W, [(-2.0, 0.3), (2.0, 0.3), (2.0, 0.95), (-1.4, 0.92), (-2.0, 0.78)],
             [(-0.95, 0.9), (1.95, 0.92), (1.85, 1.45), (-0.25, 1.48)], wheelbase=2.55, lights=(0.72, 1.0))


def suv(a):
    # Tall SUV: high body, roof rails, chunky wheel arches.
    L, W = 4.6, 1.9

    def rails(a):
        for s in (-1, 1):
            a.box("metal_black", (0.05, 2.2, 0.05), (s * 0.75, 0.3, 1.78))
    car_body(a, L, W, [(-2.3, 0.4), (2.3, 0.4), (2.3, 1.05), (-1.7, 1.05), (-2.3, 0.92)],
             [(-1.15, 1.03), (2.25, 1.05), (2.15, 1.72), (-0.45, 1.74)], wheel_r=0.38, wheelbase=2.8, lights=(0.88, 1.15), extra=rails)


def van(a):
    # Delivery van: tall box body with a short nose.
    L, W = 5.2, 1.95

    def stripe(a):
        a.box("kid_sky", (W + 0.01, 3.0, 0.18), (0, 0.8, 1.3))
    car_body(a, L, W, [(-2.6, 0.38), (2.6, 0.38), (2.6, 2.15), (-1.4, 2.15), (-2.1, 1.4), (-2.6, 1.0)],
             [(-1.95, 1.35), (-1.3, 1.35), (-1.3, 1.95), (-1.62, 1.95)], wheel_r=0.36, wheelbase=3.2, lights=(0.85, 1.6), extra=stripe)


def pickup(a):
    # Pickup truck: cab and an open load bed.
    L, W = 5.3, 1.95

    def bed(a):
        a.box("metal_black", (W - 0.2, 2.0, 0.05), (0, 1.55, 1.02))
    car_body(a, L, W, [(-2.65, 0.45), (2.65, 0.45), (2.65, 1.1), (0.55, 1.1), (0.55, 1.15), (-1.9, 1.12), (-2.65, 1.0)],
             [(-1.3, 1.1), (0.5, 1.1), (0.45, 1.8), (-0.75, 1.82)], wheel_r=0.4, wheelbase=3.2, lights=(0.95, 1.0), extra=bed)


def coupe(a):
    # Low sports coupe with a fastback.
    L, W = 4.4, 1.85
    car_body(a, L, W, [(-2.2, 0.28), (2.2, 0.28), (2.2, 0.7), (-1.4, 0.75), (-2.2, 0.62)],
             [(-0.85, 0.72), (1.9, 0.72), (0.4, 1.22), (-0.3, 1.24)], wheel_r=0.34, wheelbase=2.6, lights=(0.6, 0.66))


def city_car(a):
    # Tiny round city car with a tall roof.
    L, W = 3.5, 1.62
    car_body(a, L, W, [(-1.75, 0.3), (1.75, 0.3), (1.75, 0.95), (-1.25, 0.9), (-1.75, 0.75)],
             [(-0.95, 0.9), (1.7, 0.93), (1.6, 1.5), (-0.2, 1.52)], wheel_r=0.3, wheelbase=2.3, lights=(0.75, 0.95))


def taxi(a):
    # Taxi saloon with a roof sign (paint stays the game's car colour; the sign is yellow).
    def sign(a):
        a.box("taxi_yellow", (0.6, 0.25, 0.15), (0, 0.2, 1.53), bevel=0.03)
    car_body(a, 4.6, 1.8, [(-2.3, 0.3), (2.3, 0.3), (2.3, 0.75), (1.7, 0.92), (-1.5, 0.92), (-2.3, 0.8)],
             [(-1.05, 0.9), (1.4, 0.9), (0.95, 1.4), (-0.4, 1.42)], wheelbase=2.75, lights=(0.72, 0.82), extra=sign)


def _fam(name, category, variants, budget, notes=""):
    return {"family": name, "type": name, "style": "core", "group": "town", "category": category, "room": "town",
            "replaces": "(town)", "priority": 2, "target": (None, None, None), "tolerance": 0.15, "tri_budget": budget,
            "collision": "box", "notes": notes, "smooth_angle": 35.0,
            "variants": [{"id": vid, "name": nm, "build": fn, "desc": (fn.__doc__ or nm)} for vid, nm, fn in variants]}


FAMILIES = [
    _fam("town_house", "town", [
        ("town_house_01", "Storybook cottage", cottage), ("town_house_02", "Colonial house", colonial),
        ("town_house_03", "Modern two-cube house", modern), ("town_house_04", "Mediterranean villa", mediterranean),
        ("town_house_05", "Tudor house", tudor), ("town_house_06", "Craftsman bungalow", bungalow),
        ("town_house_07", "Modern farmhouse", farmhouse), ("town_house_08", "Brick townhouses", townhouse),
        ("town_house_09", "A-frame cabin", a_frame), ("town_house_10", "Victorian house", victorian),
        ("town_house_11", "Nordic house", scandi), ("town_house_12", "Split-level house", split_level),
        ("town_house_13", "Old stone house", stone_house),
    ], 12000, "Neighbour house; anchors.door is the outside of the front door (Blender axes)."),
    _fam("town_tower", "town", [
        ("town_tower_01", "Glass office tower", tower_glass), ("town_tower_02", "Residential tower", tower_residential),
        ("town_tower_03", "Art-deco tower", tower_deco), ("town_tower_04", "Brick apartment block", apartment_block),
    ], 20000, "Skyline building."),
    _fam("town_car", "town", [
        ("town_car_01", "Saloon", sedan), ("town_car_02", "Hatchback", hatchback), ("town_car_03", "SUV", suv),
        ("town_car_04", "Van", van), ("town_car_05", "Pickup", pickup), ("town_car_06", "Coupe", coupe),
        ("town_car_07", "City car", city_car), ("town_car_08", "Taxi", taxi),
    ], 5000, "Street car; the car_paint material is recoloured in the game."),
]
