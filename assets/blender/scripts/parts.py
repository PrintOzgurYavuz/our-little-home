"""Reusable furniture builders on top of olh_kit (front = -Y, back = +Y).

Every function takes an olh_kit.Asset and adds parts; parameters choose the
design. Family modules combine these with their own one-off details.
"""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng


# --- Legs and bases -----------------------------------------------------------------


def leg_set(a, mat, w, d, h, style="tapered", inset=0.06, thick=0.045, splay=0.03):
    """Four legs under a w x d footprint, tops at z = h."""
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - inset), sy * (d / 2 - inset)
            if style == "square":
                a.box(mat, (thick, thick, h), (x, y, h / 2), bevel=0.004)
            elif style == "tapered":
                a.add(cylinder(thick * 0.32, h, (x, y, h / 2), r2=thick / 2, segments=10), mat)
            elif style == "splayed":
                a.add(tube([(x + sx * splay, y + sy * splay, 0.0), (x, y, h)], thick * 0.42, 10), mat)
            elif style == "bun":
                a.add(sphere(h * 0.62, (x, y, h * 0.5), scale=(1, 1, 0.8), segments=12, rings=8), mat)
            elif style == "metal":
                a.box(mat, (0.022, 0.022, h), (x, y, h / 2))
            elif style == "turned":
                a.add(turned_leg(h, thick / 2, (x, y, 0.0)), mat)
            elif style == "hairpin":
                a.add(tube([(x - sx * 0.03, y, h), (x, y, 0.012), (x + sx * 0.0, y + sy * 0.03, h)], 0.006, 6), mat)


def turned_leg(h, r, at):
    """Lathe-turned leg (farmhouse tables, spindle beds)."""
    prof = [(r * 0.55, 0.0), (r * 0.7, h * 0.04), (r * 0.6, h * 0.1), (r * 0.75, h * 0.35), (r * 0.62, h * 0.55),
            (r * 0.95, h * 0.62), (r * 0.7, h * 0.66), (r, h * 0.72), (r, h)]
    return lathe(prof, at=at, segments=10)


def plinth(a, mat, w, d, h, inset=0.04):
    a.box(mat, (w - 2 * inset, d - 2 * inset, h), (0, 0, h / 2), bevel=0.005)


# --- Sofas and armchairs ------------------------------------------------------------


def upholstered_seat(a, w, d, h, seat_h=0.44, arm="track", arm_w=0.16, arm_h=0.62, back="cushions",
                     seats=3, backs=3, fabric="linen", trim="linen_shadow", legs="tapered", leg_mat="wood_mid",
                     leg_h=0.12, back_d=0.2, pillows=(), wings=False, back_round=0.04):
    """Sofa or armchair. Front -Y. pillows: [(material, x_centre, tilt)]."""
    base_top = seat_h - 0.12
    inner_w = w - 2 * arm_w if arm not in ("none", "wood") else w - (0.1 if arm == "wood" else 0.0)
    seat_d = d - back_d
    # Legs / base.
    if legs == "plinth":
        plinth(a, leg_mat, w * 0.96, d * 0.94, leg_h)
    elif legs != "none":
        leg_set(a, leg_mat, w, d, leg_h, style=legs, inset=0.07, thick=0.05)
    # Base box under the seat cushions.
    a.box(fabric, (w if arm != "wood" else inner_w, d, base_top - leg_h), (0, 0, (leg_h + base_top) / 2), bevel=0.03, segments=2)
    # Back frame.
    back_top = h
    a.box(fabric, (inner_w if arm in ("track", "roll", "slope") else w, back_d, back_top - base_top),
          (0, d / 2 - back_d / 2, (back_top + base_top) / 2), bevel=back_round, segments=3)
    # Seat cushions.
    cw = inner_w / seats
    for i in range(seats):
        x = -inner_w / 2 + cw * (i + 0.5)
        a.add(cushion((cw - 0.008, seat_d + 0.02, 0.13), at=(x, -back_d / 2 + 0.0, base_top + 0.06), round_=0.045, crown=0.18), fabric)
    # Back cushions / styles.
    if back == "cushions":
        bw = inner_w / backs
        for i in range(backs):
            x = -inner_w / 2 + bw * (i + 0.5)
            a.add(cushion((bw - 0.01, 0.17, h - seat_h - 0.03), at=(x, d / 2 - back_d - 0.07, (h + seat_h) / 2 - 0.0),
                          round_=0.06, crown=0.2, rot=(-0.16, 0, 0)), fabric)
    elif back == "channel":
        n = max(4, int(inner_w / 0.16))
        cw2 = inner_w / n
        for i in range(n):
            x = -inner_w / 2 + cw2 * (i + 0.5)
            a.add(cushion((cw2 * 1.02, 0.12, h - seat_h + 0.02), at=(x, d / 2 - back_d - 0.04, (h + seat_h) / 2), round_=cw2 * 0.45,
                          crown=0.05, rot=(-0.12, 0, 0)), fabric)
    elif back == "bolster":
        a.add(cylinder(0.11, inner_w - 0.02, (0, d / 2 - back_d - 0.09, seat_h + 0.13), segments=16, axis="X", bevel=0.03), fabric)
    # "tight" back: the frame itself is the back.
    # Arms.
    for side in (-1, 1):
        x = side * (w / 2 - arm_w / 2)
        if arm == "track":
            a.box(fabric, (arm_w, d, arm_h - leg_h), (x, 0, (arm_h + leg_h) / 2), bevel=0.035, segments=3)
        elif arm == "roll":
            a.box(fabric, (arm_w * 0.8, d - 0.02, arm_h - leg_h - 0.06), (x - side * arm_w * 0.1, 0, (arm_h + leg_h - 0.06) / 2), bevel=0.02)
            a.add(cylinder(arm_w * 0.55, d, (x + side * arm_w * 0.05, 0, arm_h - arm_w * 0.45), segments=16, axis="Y", bevel=0.02), fabric)
        elif arm == "slope":
            pts = [(-d / 2, leg_h), (d / 2, leg_h), (d / 2, arm_h + 0.04), (-d / 2 + 0.12, arm_h - 0.06), (-d / 2, arm_h - 0.14)]
            bm = prism(pts, arm_w, at=(x, 0, 0), axis="X")
            bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.025, segments=2, profile=0.5, affect="EDGES", clamp_overlap=True)
            a.add(bm, fabric)
        elif arm == "wood":
            ax = side * (w / 2 - 0.03)
            a.box(leg_mat, (0.06, d * 0.92, 0.035), (ax, -0.02, arm_h), bevel=0.01)
            for py in (-d / 2 + 0.1, d / 2 - 0.12):
                a.box(leg_mat, (0.04, 0.04, arm_h - leg_h), (ax, py, (arm_h + leg_h) / 2), bevel=0.006)
    if wings:
        for side in (-1, 1):
            x = side * (inner_w / 2 + 0.02)
            pts = [(d / 2 - back_d, arm_h - 0.02), (d / 2, arm_h - 0.02), (d / 2, h - 0.02), (d / 2 - back_d - 0.12, h - 0.1), (d / 2 - back_d - 0.2, arm_h + 0.08)]
            bm = prism(pts, 0.09, at=(x, 0, 0), axis="X")
            bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.03, segments=3, profile=0.5, affect="EDGES", clamp_overlap=True)
            a.add(bm, fabric)
    for mat, x, tilt in pillows:
        a.add(cushion((0.42, 0.13, 0.42), at=(x, d / 2 - back_d - 0.2, seat_h + 0.2), round_=0.06, crown=0.35,
                      rot=(-0.3, 0, tilt)), mat)


def arc_wall(r_out, r_in, z0, z1, a0, a1, segments=20, top_round=True):
    """Curved shell segment (tub chairs, round backs) around the Z axis."""
    bm = bmesh.new()
    profile = [(r_in, z0), (r_out, z0), (r_out, z1)]
    if top_round:
        rr = (r_out - r_in) / 2
        for k in range(1, 5):
            ang = math.pi * k / 5
            profile.append((r_in + rr + rr * math.cos(ang), z1 + rr * math.sin(ang)))
    profile.append((r_in, z1))
    rings = []
    for i in range(segments + 1):
        ang = a0 + (a1 - a0) * i / segments
        c, s = math.cos(ang), math.sin(ang)
        rings.append([bm.verts.new((r * c, r * s, z)) for r, z in profile])
    n = len(profile)
    for i in range(segments):
        for k in range(n):
            k2 = (k + 1) % n
            bm.faces.new((rings[i][k], rings[i + 1][k], rings[i + 1][k2], rings[i][k2]))
    bm.faces.new(rings[0])
    bm.faces.new(list(reversed(rings[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


# --- Tables -------------------------------------------------------------------------


def table_top(a, mat, w, d, h, t=0.035, shape="rect", bevel=0.008, segments=32):
    z = h - t / 2
    if shape == "rect":
        a.box(mat, (w, d, t), (0, 0, z), bevel=bevel, segments=2)
    elif shape == "round":
        a.add(cylinder(w / 2, t, (0, 0, z), segments=segments, bevel=bevel), mat)
    elif shape == "oval":
        bm = cylinder(w / 2, t, (0, 0, 0), segments=segments, bevel=bevel)
        bmesh.ops.scale(bm, vec=Vector((1, d / w, 1)), verts=bm.verts)
        bmesh.ops.translate(bm, vec=Vector((0, 0, z)), verts=bm.verts)
        a.add(bm, mat)
    elif shape == "racetrack":
        a.add(prism(rounded_rect(w, d, d / 2 - 0.001, 8), t, at=(0, 0, z), axis="Z"), mat)
    elif shape == "soft":
        a.add(prism(rounded_rect(w, d, 0.08, 4), t, at=(0, 0, z), axis="Z"), mat)


def apron(a, mat, w, d, z, inset=0.06, hgt=0.08, t=0.022):
    a.box(mat, (w - 2 * inset, t, hgt), (0, -(d / 2 - inset), z), bevel=0.003)
    a.box(mat, (w - 2 * inset, t, hgt), (0, d / 2 - inset, z), bevel=0.003)
    a.box(mat, (t, d - 2 * inset, hgt), (-(w / 2 - inset), 0, z), bevel=0.003)
    a.box(mat, (t, d - 2 * inset, hgt), (w / 2 - inset, 0, z), bevel=0.003)


# --- Cabinets -----------------------------------------------------------------------


def cabinet(a, w, d, h, body="wood_light", front="wood_light", top=None, columns=(("drawer", "drawer"),),
            leg_h=0.1, legs="tapered", leg_mat="wood_mid", handle="bar", handle_mat="brass", overhang=0.01,
            gap=0.006, plinth_mat=None, top_t=0.025):
    """Box carcass with a grid of fronts. columns: tuple of columns, each a
    tuple of rows from top to bottom: drawer, door, open, slats, basket, glass."""
    top = top or body
    if legs == "plinth":
        plinth(a, plinth_mat or leg_mat, w, d, leg_h, inset=0.03)
    elif legs != "none":
        leg_set(a, leg_mat, w, d, leg_h, style=legs, inset=0.05, thick=0.045)
    body_h = h - leg_h - top_t
    zc = leg_h + body_h / 2
    a.box(body, (w, d, body_h), (0, 0, zc), bevel=0.006)
    a.box(top, (w + 2 * overhang, d + 2 * overhang, top_t), (0, 0, h - top_t / 2), bevel=0.006)
    col_w = (w - 0.03) / len(columns)
    fy = -d / 2
    for ci, rows in enumerate(columns):
        cx = -w / 2 + 0.015 + col_w * (ci + 0.5)
        row_h = (body_h - 0.03) / len(rows)
        for ri, kind in enumerate(rows):
            cz = leg_h + body_h - 0.015 - row_h * (ri + 0.5)
            fw, fh = col_w - gap, row_h - gap
            if kind == "open":
                a.box("wood_dark", (fw - 0.02, 0.01, fh - 0.02), (cx, d / 2 - 0.02, cz))
                a.box(body, (fw, d - 0.03, 0.018), (cx, 0.0, cz - fh / 2 + 0.009))
                continue
            if kind == "basket":
                a.box("wood_dark", (fw - 0.02, 0.01, fh - 0.02), (cx, d / 2 - 0.02, cz))
                a.box("wicker", (fw * 0.84, d * 0.8, fh * 0.78), (cx, -0.01, cz - fh * 0.08), bevel=0.02)
                continue
            if kind == "glass":
                a.box(front, (fw, 0.02, fh), (cx, fy - 0.006, cz), bevel=0.004)
                a.box("glass", (fw - 0.07, 0.006, fh - 0.07), (cx, fy - 0.017, cz))
            elif kind == "slats":
                a.box(front, (fw, 0.016, fh), (cx, fy - 0.004, cz), bevel=0.003)
                n = max(4, int(fw / 0.035))
                for k in range(n):
                    sx = cx - fw / 2 + fw * (k + 0.5) / n
                    a.box(front, (fw / n * 0.6, 0.014, fh - 0.01), (sx, fy - 0.016, cz), bevel=0.003)
            else:
                a.box(front, (fw, 0.02, fh), (cx, fy - 0.006, cz), bevel=0.005)
            hz = cz + (fh / 2 - 0.05 if kind == "door" else 0.0)
            hx = cx + (fw / 2 - 0.05 if kind in ("door", "glass") and ci % 2 == 0 else (-(fw / 2 - 0.05) if kind in ("door", "glass") else 0.0))
            if handle == "bar":
                ln = min(0.16, fw * 0.4) if kind == "drawer" else 0.12
                if kind == "drawer":
                    a.add(tube([(hx - ln / 2, fy - 0.016, hz), (hx - ln / 2, fy - 0.04, hz), (hx + ln / 2, fy - 0.04, hz), (hx + ln / 2, fy - 0.016, hz)], 0.006, 6), handle_mat)
                else:
                    a.add(tube([(hx, fy - 0.016, hz - ln / 2), (hx, fy - 0.04, hz - ln / 2), (hx, fy - 0.04, hz + ln / 2), (hx, fy - 0.016, hz + ln / 2)], 0.006, 6), handle_mat)
            elif handle == "knob":
                a.add(sphere(0.016, (hx, fy - 0.03, hz), scale=(1, 0.8, 1), segments=10, rings=6), handle_mat)
                a.add(cylinder(0.006, 0.02, (hx, fy - 0.02, hz), segments=8, axis="Y"), handle_mat)
            elif handle == "cutout":
                a.box("wood_dark", (min(0.12, fw * 0.4), 0.006, 0.022), (hx, fy - 0.017, cz + fh / 2 - 0.03))
            elif handle == "leather":
                a.box("leather_tan", (0.02, 0.012, 0.09), (hx, fy - 0.022, hz), bevel=0.004)


# --- Beds ---------------------------------------------------------------------------


def bed_linen(a, w, l, mattress_top, duvet="cream", sheet="white_paint", pillows=("white_paint", "white_paint"),
              throw="ochre", extra_pillows=(), head_clear=0.08):
    """Mattress, duvet, pillows and a throw on a bed whose head is at +Y."""
    mt = mattress_top
    a.add(cushion((w - 0.06, l - head_clear - 0.04, 0.2), at=(0, -head_clear / 2, mt - 0.1), round_=0.05, crown=0.05), sheet)
    a.add(cushion((w - 0.02, (l - head_clear) * 0.72, 0.07), at=(0, -(l - head_clear) * 0.14 - head_clear / 2, mt + 0.02), round_=0.04, crown=0.4), duvet)
    a.box(duvet, (w + 0.01, (l - head_clear) * 0.72 - 0.06, 0.2), (0, -(l - head_clear) * 0.14 - head_clear / 2, mt - 0.08), bevel=0.04)
    n = len(pillows)
    pw = (w - 0.16) / n
    for i, mat in enumerate(pillows):
        x = -(w - 0.16) / 2 + pw * (i + 0.5)
        a.add(cushion((pw - 0.04, 0.38, 0.14), at=(x, l / 2 - head_clear - 0.24, mt + 0.07), round_=0.06, crown=0.45, rot=(0.25, 0, 0)), mat)
    for i, mat in enumerate(extra_pillows):
        x = (i - (len(extra_pillows) - 1) / 2) * 0.42
        a.add(cushion((0.4, 0.12, 0.34), at=(x, l / 2 - head_clear - 0.47, mt + 0.19), round_=0.05, crown=0.35, rot=(-0.4, 0, 0)), mat)
    if throw:
        a.box(throw, (w + 0.04, 0.5, 0.03), (0, -l / 2 + 0.38, mt + 0.055), bevel=0.012)
        a.box(throw, (0.025, 0.5, 0.22), (-(w / 2 + 0.02), -l / 2 + 0.38, mt - 0.06), bevel=0.01)
        a.box(throw, (0.025, 0.5, 0.22), ((w / 2 + 0.02), -l / 2 + 0.38, mt - 0.06), bevel=0.01)


def bed_frame(a, w, l, mattress_top, frame_mat="oak", rail_h=0.18, leg_h=0.12, legs="tapered", leg_mat=None):
    leg_mat = leg_mat or frame_mat
    under = mattress_top - 0.2
    if legs != "none":
        leg_set(a, leg_mat, w, l, leg_h, style=legs, inset=0.06, thick=0.06)
    a.box(frame_mat, (w + 0.04, l, rail_h), (0, 0, under - rail_h / 2 + 0.04), bevel=0.012)


# --- Lamps --------------------------------------------------------------------------


def shade(a, mat, r_bottom, r_top, h, z_bottom, style="drum", segments=24):
    if style == "dome":
        prof = [(r_bottom, 0.0)]
        for k in range(1, 7):
            ang = math.pi / 2 * k / 6
            prof.append((r_bottom * math.cos(ang) + 0.004, h * math.sin(ang)))
        prof = [(r_bottom, 0.0)] + [(max(0.008, r), z) for r, z in prof[1:]]
        a.add(lathe(prof, at=(0, 0, z_bottom), segments=segments, cap_bottom=False), mat)
        a.add(lathe([(r_bottom - 0.004, 0.002), (0.0, 0.002)], at=(0, 0, z_bottom), segments=segments, cap_bottom=False), "lamp_glow")
        return
    if style == "pleated":
        bm = lathe([(r_bottom, 0.0), (r_top, h)], segments=segments * 2, cap_bottom=False, cap_top=False)
        for v in bm.verts:
            ang = math.atan2(v.co.y, v.co.x)
            k = round(ang / (2 * math.pi / (segments * 2)))
            if k % 2:
                s = 0.93
                v.co.x *= s
                v.co.y *= s
        bmesh.ops.translate(bm, vec=Vector((0, 0, z_bottom)), verts=bm.verts)
        a.add(bm, mat)
    else:
        a.add(lathe([(r_bottom, 0.0), (r_top, h)], at=(0, 0, z_bottom), segments=segments, cap_bottom=False, cap_top=False), mat)
    a.add(lathe([(r_bottom * 0.98, 0.003), (0.0, 0.003)], at=(0, 0, z_bottom), segments=segments, cap_bottom=False), "lamp_glow")
    a.add(torus(r_top * 0.99, 0.004, at=(0, 0, z_bottom + h), segments=segments, minor_segments=4), mat)
    a.add(torus(r_bottom * 0.99, 0.004, at=(0, 0, z_bottom), segments=segments, minor_segments=4), mat)


# --- Plants -------------------------------------------------------------------------


def pot(a, mat, r_top, h, shape="taper", rim=True, soil=True, segments=20, foot=0.0):
    if shape == "taper":
        prof = [(r_top * 0.72, 0.0), (r_top, h)]
    elif shape == "belly":
        prof = [(r_top * 0.6, 0.0), (r_top * 1.08, h * 0.45), (r_top * 0.96, h * 0.85), (r_top, h)]
    elif shape == "cylinder":
        prof = [(r_top * 0.97, 0.0), (r_top, h)]
    elif shape == "bowl":
        prof = [(r_top * 0.45, 0.0), (r_top * 0.85, h * 0.4), (r_top, h)]
    elif shape == "footed":
        prof = [(r_top * 0.5, 0.0), (r_top * 0.5, h * 0.08), (r_top * 0.38, h * 0.14), (r_top * 0.9, h * 0.55), (r_top, h)]
    else:
        prof = [(r_top, 0.0), (r_top, h)]
    if foot:
        prof = [(p[0], p[1] + foot) for p in prof]
        a.add(cylinder(r_top * 0.5, foot, (0, 0, foot / 2), segments=segments), mat)
    a.add(lathe(prof, segments=segments), mat)
    top = h + foot
    if rim:
        a.add(torus(r_top, 0.012, at=(0, 0, top), segments=segments, minor_segments=6), mat)
    if soil:
        a.add(cylinder(r_top * 0.96, 0.01, (0, 0, top - 0.02), segments=segments), "soil")
    return top


def leaf_crown(a, seed, base, count, length, width, mats=("leaf", "leaf_light"), pitch=(0.3, 1.1), bend=(0.1, 0.4),
               yaw_offset=0.0, length_jitter=0.25, height_jitter=0.0):
    r = rng(seed)
    golden = math.radians(137.5)
    for i in range(count):
        yaw = yaw_offset + i * golden + r.uniform(-0.2, 0.2)
        ln = length * (1 + r.uniform(-length_jitter, length_jitter))
        p = r.uniform(*pitch)
        b = r.uniform(*bend)
        z = base[2] + r.uniform(0, height_jitter)
        a.add(leaf(ln, width * (ln / length), at=(base[0], base[1], z), yaw=yaw, pitch=p, bend=b), mats[i % len(mats)])


def stem(a, points, r=0.006, mat="stem"):
    a.add(tube(points, r, 6), mat)


def flower(a, at, r, mat, centre="flower_yellow", petals=6, facing=(0, 0, 1)):
    x, y, z = at
    for k in range(petals):
        ang = 2 * math.pi * k / petals
        a.add(sphere(r * 0.55, (x + math.cos(ang) * r * 0.6, y + math.sin(ang) * r * 0.6, z), scale=(1, 1, 0.35), segments=8, rings=4), mat)
    a.add(sphere(r * 0.35, (x, y, z + r * 0.1), scale=(1, 1, 0.6), segments=8, rings=4), centre)
