"""Hair and facial hair made of clumps (build_creator.py uses it).

A clump is a flat, tapering ribbon of hair with some thickness, grown from a
root on the scalp: it starts along a comb direction, bends under gravity, and
is pushed out of the head (and behind the shoulders) so it lies on it. Styles
place roots along a hairline and a parting and choose lengths, waves and
curls. Every clump carries a lighter streak ("hair_light") on its outer side
so the hair reads as strands, not a helmet.

Head frame: hc is the head centre; the face looks to -Y; Z is up.
"""

import math
import random

import bmesh
from mathutils import Vector

import build_characters as bc

HEAD_R = 0.131
HEAD_SCALE = Vector((1.03, 1.0, 1.07))


def _out_of_head(p, hc, layer):
    """Pushes p out of the head ellipsoid grown by `layer`."""
    rel = p - hc
    scaled = Vector((rel.x / HEAD_SCALE.x, rel.y / HEAD_SCALE.y, rel.z / HEAD_SCALE.z))
    need = HEAD_R + layer
    if scaled.length < need and scaled.length > 1e-6:
        scaled *= need / scaled.length
        rel = Vector((scaled.x * HEAD_SCALE.x, scaled.y * HEAD_SCALE.y, scaled.z * HEAD_SCALE.z))
    return hc + rel


def _off_body(p, hc, front_ok):
    """Below the chin hair falls behind the shoulders (or over them in front)."""
    if p.z < hc.z - 0.13:
        if front_ok and p.y < -0.02 and abs(p.x) > 0.11:
            # A front strand over the collarbone, clear of the chest.
            p.y = max(min(p.y, -0.04), -0.07)
            p.x = math.copysign(max(abs(p.x), 0.15), p.x)
        else:
            depth = 0.075 + max(0.0, (hc.z - 0.2 - p.z)) * 0.25
            p.y = max(p.y, depth)
    # Keep clear of the face: a strand at the cheek moves to the side.
    if p.y < hc.y - 0.07 and hc.z - 0.13 < p.z < hc.z + 0.04 and abs(p.x) < 0.105:
        p.x = math.copysign(0.105, p.x if abs(p.x) > 1e-4 else 1.0)
    return p


def strand_path(root, comb, length, hc, layer=0.006, gravity=0.35, step=0.012, wave=0.0, curl=0.0,
                seed=0, front_ok=False, lift=0.0):
    """Points of one clump from its root."""
    rnd = random.Random(seed)
    phase = rnd.uniform(0, math.tau)
    p = _out_of_head(Vector(root), hc, layer)
    d = Vector(comb).normalized()
    pts = [p.copy()]
    travelled = 0.0
    while travelled < length:
        t = travelled / max(length, 1e-6)
        # Gravity bends the clump a little more each step; the head and the
        # shoulders turn it so it lies along them.
        d = (d + Vector((0, 0, -1)) * gravity).normalized()
        q = p + d * step
        if lift > 0.0 and t < 0.4:
            q += (q - hc).normalized() * lift * step
        q = _out_of_head(q, hc, layer + t * 0.004)
        q = _off_body(q, hc, front_ok)
        moved = q - p
        travelled += moved.length if moved.length > 1e-5 else step
        if moved.length > 1e-5:
            d = moved.normalized()
        p = q
        pts.append(p.copy())
    if wave or curl:
        out = []
        for i, p in enumerate(pts):
            t = i / max(1, len(pts) - 1)
            if i + 1 < len(pts):
                tangent = (pts[i + 1] - p).normalized()
            else:
                tangent = (p - pts[i - 1]).normalized()
            normal = (p - hc).normalized()
            side = tangent.cross(normal).normalized()
            off = Vector()
            if wave:
                off += side * math.sin(t * math.tau * 2.0 + phase) * wave * t
            if curl:
                ang = t * math.tau * 3.5 + phase
                off += (side * math.cos(ang) + normal * math.sin(ang)) * curl * min(1.0, t * 3.0)
            out.append(p + off)
        pts = out
    return pts


def surface_path(root, target, hc, layer=0.005, step=0.012, puff=0.004):
    """Points from root to target that keep on the head (combed tight)."""
    root, target = Vector(root), Vector(target)
    n = max(2, int((target - root).length / step) + 1)
    pts = []
    for i in range(n + 1):
        t = i / n
        pts.append(_out_of_head(root.lerp(target, t), hc, layer + puff * math.sin(t * math.pi)))
    return pts


def ribbon(points, width, thick, hc, segments=8, taper=0.75, tip=0.15):
    """A flat clump through points: wide across the scalp, thin outward."""
    bm = bmesh.new()
    rings = []
    n = len(points)
    for i, p in enumerate(points):
        t = i / max(1, n - 1)
        if i + 1 < n:
            tangent = (points[i + 1] - p)
        else:
            tangent = (p - points[i - 1])
        tangent = tangent.normalized() if tangent.length > 1e-7 else Vector((0, 0, -1))
        normal = (p - hc)
        normal = (normal - tangent * normal.dot(tangent)).normalized()
        side = tangent.cross(normal).normalized()
        w = width * (1.0 - taper * t ** 1.4) * (0.6 + 0.4 * min(1.0, t * 6.0 + 0.4))
        w = max(w, width * tip)
        th = thick * (1.0 - 0.6 * t)
        ring = []
        for k in range(segments):
            a = math.tau * k / segments
            ring.append(bm.verts.new(p + side * math.cos(a) * w + normal * math.sin(a) * th))
        rings.append(ring)
    for i in range(n - 1):
        for k in range(segments):
            a, b = rings[i][k], rings[i][(k + 1) % segments]
            c, d = rings[i + 1][(k + 1) % segments], rings[i + 1][k]
            bm.faces.new((a, b, c, d))
    end = bm.verts.new(points[-1] + (points[-1] - points[-2]).normalized() * 0.004)
    for k in range(segments):
        bm.faces.new((rings[-1][k], rings[-1][(k + 1) % segments], end))
    bm.faces.new(list(reversed(rings[0])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def hair_weights(hc):
    def weights(co):
        if co.z > hc.z - 0.1:
            return {"Head": 1.0}
        if co.z > hc.z - 0.2:
            return {"Head": 0.6, "Neck": 0.4}
        if co.z > hc.z - 0.27:
            return {"Neck": 0.5, "Chest": 0.5}
        return {"Chest": 1.0}
    return weights


def scalp_point(hc, theta, phi, r=HEAD_R + 0.004):
    """theta from the crown (0) down, phi around from the face (0) to the left (+X)."""
    d = Vector((math.sin(theta) * math.sin(phi), -math.sin(theta) * math.cos(phi), math.cos(theta)))
    return hc + Vector((d.x * HEAD_SCALE.x, d.y * HEAD_SCALE.y, d.z * HEAD_SCALE.z)) * r


def hairline_theta(phi, front=0.95, side=1.35, back=1.75):
    """How far down from the crown the hair grows at an angle round the head."""
    c = math.cos(phi)
    if c > 0:
        return side + (front - side) * c
    return side + (back - side) * (-c)


def scalp_roots(hc, rows, per_row, front=0.95, side=1.35, back=1.75, skip_front=False, jitter=0.0, seed=1, top=0.12):
    rnd = random.Random(seed)
    roots = []
    for r in range(rows):
        f = (r + 0.5) / rows
        for k in range(per_row):
            phi = math.tau * (k + 0.5 * (r % 2)) / per_row + rnd.uniform(-jitter, jitter)
            limit = hairline_theta(phi, front, side, back)
            theta = top + (limit - top) * f
            if skip_front and math.cos(phi) > 0.5 and f < 0.999:
                continue
            roots.append((scalp_point(hc, theta, phi), theta, phi))
    return roots


def add_clump(builder, pts, width, thick, hc, mat, light, weights, streak=True):
    builder.add_bmesh(ribbon(pts, width, thick, hc), mat, weights)
    if streak and light is not None and len(pts) > 3:
        # A lighter streak along the outside of the clump.
        outer = [p + (p - hc).normalized() * thick * 0.75 for p in pts[1:-1]]
        if len(outer) >= 2:
            builder.add_bmesh(ribbon(outer, width * 0.35, thick * 0.4, hc, segments=6), light, weights)


def comb_away(root, hc, part_x=0.0, down=0.6):
    """Comb direction: away from a parting at x = part_x, then down."""
    rel = root - hc
    sx = 1.0 if rel.x >= part_x else -1.0
    d = Vector((sx * 0.9, rel.y * 2.5, -down))
    return d


# --- Styles -------------------------------------------------------------------------------


def _cap(builder, hc, mat, tight=True, low_front=False):
    bc.hair_cap(builder, hc, mat, tight=tight, low_front=low_front)


def long_layers(builder, hc, mat, light):
    """Long straight hair in layers to the shoulder blades, curtain bangs from a middle part."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=False, low_front=True)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 3, 18, skip_front=False, seed=3, jitter=0.08)):
        length = 0.3 + 0.12 * (i % 3) / 2 + (0.06 if math.cos(phi) < 0 else 0.0)
        front = math.cos(phi) > 0.55
        if front:
            length = 0.16 + 0.05 * (i % 2)
        pts = strand_path(root, comb_away(root, hc, 0.0, 0.5), length, hc, layer=0.008 + 0.004 * (i % 3),
                          gravity=0.16, seed=i, front_ok=abs(math.sin(phi)) > 0.7 and math.cos(phi) > -0.2)
        add_clump(builder, pts, 0.036, 0.009, hc, mat, light, w)


def lob(builder, hc, mat, light):
    """Long bob to the collarbone with a deep side part."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=False, low_front=True)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 3, 17, seed=5, jitter=0.06)):
        length = 0.19 + 0.02 * (i % 2)
        pts = strand_path(root, comb_away(root, hc, 0.045, 0.45), length, hc, layer=0.009 + 0.003 * (i % 3),
                          gravity=0.2, seed=i, front_ok=True)
        add_clump(builder, pts, 0.038, 0.01, hc, mat, light, w)


def pixie(builder, hc, mat, light):
    """Short pixie: soft textured top swept forward to one side, tapered nape."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=True)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 3, 16, front=0.9, side=1.3, back=1.6, seed=7, jitter=0.1)):
        rel = root - hc
        comb = Vector((0.5, -1.0, -0.3)) if rel.z > 0.05 else Vector((rel.x * 3, rel.y * 2, -1.0))
        length = 0.085 if rel.z > 0.05 else 0.05
        pts = strand_path(root, comb, length, hc, layer=0.005 + 0.003 * (i % 2), gravity=0.1, seed=i)
        add_clump(builder, pts, 0.036, 0.008, hc, mat, light, w)


def curly_long(builder, hc, mat, light):
    """Long curly hair with springy spiral clumps and volume."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=False, low_front=True)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 3, 17, seed=9, jitter=0.1)):
        length = 0.26 + 0.05 * ((i * 7) % 3) / 2
        if math.cos(phi) > 0.6:
            length = 0.14
        pts = strand_path(root, comb_away(root, hc, 0.0, 0.4), length, hc, layer=0.018 + 0.006 * (i % 3),
                          gravity=0.13, seed=i, curl=0.014, front_ok=True)
        add_clump(builder, pts, 0.03, 0.01, hc, mat, light, w)


def ponytail(builder, hc, mat, light):
    """Hair combed back to a high ponytail with a tie."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=True, low_front=True)
    tie = hc + Vector((0, 0.125, 0.06))
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 2, 18, seed=11)):
        pts = surface_path(root, tie, hc)
        add_clump(builder, pts, 0.034, 0.006, hc, mat, light, w, streak=(i % 2 == 0))
    builder.add_bmesh(bc.uv_sphere(tie, 0.026, (1.0, 0.8, 1.0), 12, 8), mat, w)
    for i in range(14):
        a = math.tau * i / 14
        root = tie + Vector((math.cos(a) * 0.016, 0.01 + math.sin(a) * 0.01, math.sin(a) * 0.012))
        pts = strand_path(root, Vector((math.cos(a) * 0.3, 1.0, -0.2)), 0.3 + 0.03 * (i % 3), hc,
                          layer=0.03, gravity=0.22, seed=40 + i, wave=0.01)
        add_clump(builder, pts, 0.03, 0.01, hc, mat, light, w)


def bun(builder, hc, mat, light):
    """Hair swept up into a round top bun."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=True, low_front=True)
    knot = hc + Vector((0, 0.05, 0.15))
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 2, 18, seed=13)):
        pts = surface_path(root, knot, hc)
        add_clump(builder, pts, 0.034, 0.006, hc, mat, light, w, streak=(i % 2 == 0))
    centre = hc + Vector((0, 0.05, 0.2))
    builder.add_bmesh(bc.uv_sphere(centre, 0.058, (1.05, 1.0, 0.8), 16, 10), mat, w)
    for k in range(7):
        a = math.tau * k / 7
        loop = [centre + Vector((math.cos(a + t) * 0.058, math.sin(a + t) * 0.058, 0.03 * math.cos(t * 2))) for t in [j * 0.35 for j in range(7)]]
        builder.add_bmesh(ribbon(loop, 0.016, 0.01, centre, segments=6), light if k % 2 else mat, w)


def buzz(builder, hc, mat, light):
    """A close buzz cut that shows the hairline."""
    head_bone = {"Head": 1.0}
    cap = bc.uv_sphere(hc + Vector((0, 0.004, 0.006)), 0.1295, (1.03, 1.0, 1.07), 32, 18)
    bc.cut_below_plane(cap, hc + Vector((0, -0.1, 0.06)), Vector((0, 0.55, 1)).normalized())
    builder.add_bmesh(cap, mat, head_bone)
    back = bc.uv_sphere(hc + Vector((0, 0.02, 0.0)), 0.1255, (1.03, 0.98, 1.03), 24, 14)
    bc.cut_below_plane(back, hc + Vector((0, 0.0, -0.01)), Vector((0, 1, 0.3)).normalized())
    builder.add_bmesh(back, mat, head_bone)


def crew(builder, hc, mat, light):
    """Crew cut: short sides, a little longer textured top brushed forward."""
    w = hair_weights(hc)
    buzz(builder, hc, mat, light)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 2, 14, front=0.85, side=0.9, back=0.95, seed=17, jitter=0.15, top=0.05)):
        end = scalp_point(hc, theta + 0.28, phi * 0.85)
        pts = surface_path(root, end, hc, layer=0.006, puff=0.008)
        add_clump(builder, pts, 0.034, 0.008, hc, mat, light, w)


def undercut(builder, hc, mat, light):
    """Undercut: buzzed sides and a long top swept back over the crown with volume."""
    w = hair_weights(hc)
    buzz(builder, hc, mat, light)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 3, 14, front=0.9, side=0.8, back=0.9, seed=19, jitter=0.08, top=0.05)):
        if math.cos(phi) < -0.3:
            continue
        end = scalp_point(hc, 0.55 + 0.1 * (i % 3), math.pi + phi * 0.5)
        pts = surface_path(root, end, hc, layer=0.01, puff=0.022 * max(0.3, math.cos(phi)))
        add_clump(builder, pts, 0.036, 0.01, hc, mat, light, w)


def slick_back(builder, hc, mat, light):
    """Slicked-back hair combed from the forehead over the crown to the nape."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=True)
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 2, 18, front=0.95, side=1.3, back=1.4, seed=21, jitter=0.05)):
        if math.cos(phi) < -0.2:
            continue
        end = scalp_point(hc, 1.05 + 0.1 * (i % 2), math.pi + phi * 0.6)
        pts = surface_path(root, end, hc, layer=0.004 + 0.002 * (i % 2), puff=0.008)
        add_clump(builder, pts, 0.036, 0.007, hc, mat, light, w)


def man_bun(builder, hc, mat, light):
    """Hair pulled back into a small bun at the back of the head."""
    w = hair_weights(hc)
    _cap(builder, hc, mat, tight=True)
    knot = hc + Vector((0, 0.12, 0.07))
    for i, (root, theta, phi) in enumerate(scalp_roots(hc, 2, 16, seed=23)):
        pts = surface_path(root, knot, hc)
        add_clump(builder, pts, 0.03, 0.006, hc, mat, light, w, streak=(i % 2 == 0))
    centre = knot + Vector((0, 0.03, 0.01))
    builder.add_bmesh(bc.uv_sphere(centre, 0.038, (1.0, 0.9, 0.9), 14, 9), mat, w)
    for k in range(5):
        a = math.tau * k / 5
        loop = [centre + Vector((math.cos(a + t) * 0.037, 0.01 * math.sin(t * 2), math.sin(a + t) * 0.037)) for t in [j * 0.4 for j in range(6)]]
        builder.add_bmesh(ribbon(loop, 0.013, 0.008, centre, segments=6), light if k % 2 else mat, w)


def curly_top(builder, hc, mat, light):
    """Faded sides with a full curly top."""
    w = {"Head": 1.0}
    buzz(builder, hc, mat, light)
    top = hc + Vector((0, -0.01, 0.03))
    keep = lambda p: (p - hc).normalized().dot(Vector((0, -0.2, 1)).normalized()) > 0.45
    bc.curl_bumps(builder, top, 0.135, (1.03, 1.0, 1.07), mat, 230, 0.02, keep, w)
    bc.curl_bumps(builder, top, 0.15, (1.03, 1.0, 1.07), light, 90, 0.016, keep, w)


STYLES = {
    "long_layers": long_layers, "lob": lob, "pixie": pixie, "curly_long": curly_long, "ponytail": ponytail, "bun": bun,
    "buzz": buzz, "crew": crew, "undercut": undercut, "slick_back": slick_back, "man_bun": man_bun, "curly_top": curly_top,
}


# --- Facial hair -----------------------------------------------------------------------------


def _jaw_shell(hc, radius, top, mouth_clear=True):
    shell = bc.uv_sphere(hc, radius, (1.0, 0.97, 1.07), 32, 18)
    for v in shell.verts:
        rel = v.co - hc
        if rel.z < 0:
            k = 1.0 - min(-rel.z / 0.13, 1.0) * 0.22
            v.co.x = hc.x + rel.x * k
            v.co.y = hc.y + rel.y * (1.0 - min(-rel.z / 0.13, 1.0) * 0.08)
    bc.cut_below_plane(shell, hc + Vector((0, 0, top)), Vector((0, 0, -1)))
    bc.cut_below_plane(shell, hc + Vector((0, 0.03, 0)), Vector((0, -1, 0)))
    if mouth_clear:
        bc.cut_below_plane(shell, hc + Vector((0, -0.112, -0.074)), Vector((0, 0.35, -1)).normalized())
    return shell


def _moustache(builder, hc, mat, thick=1.0, droop=0.0):
    builder.add_bmesh(bc.tube([
        (hc + Vector((0.036, -0.116, -0.062 - droop)), 0.005 * thick),
        (hc + Vector((0.014, -0.127, -0.05)), 0.0085 * thick),
        (hc + Vector((-0.014, -0.127, -0.05)), 0.0085 * thick),
        (hc + Vector((-0.036, -0.116, -0.062 - droop)), 0.005 * thick),
    ], 8), mat, {"Head": 1.0})


def build_facial(builder, style, hc, mat, stubble_mat):
    head_bone = {"Head": 1.0}
    if style == "stubble":
        # A shadow of hair over jaw, chin and upper lip.
        builder.add_bmesh(_jaw_shell(hc, 0.1286, -0.03), stubble_mat, head_bone)
        _moustache(builder, hc, stubble_mat, thick=0.8)
    elif style == "boxed":
        builder.add_bmesh(_jaw_shell(hc, 0.1292, -0.035), mat, head_bone)
        builder.add_bmesh(bc.uv_sphere(hc + Vector((0, -0.118, -0.108)), 0.034, (1.1, 0.5, 0.6), 12, 8), mat, head_bone)
        _moustache(builder, hc, mat)
    elif style == "goatee":
        builder.add_bmesh(bc.uv_sphere(hc + Vector((0, -0.116, -0.104)), 0.03, (1.0, 0.55, 1.0), 12, 8), mat, head_bone)
        for sx in (1, -1):
            builder.add_bmesh(bc.tube([
                (hc + Vector((sx * 0.03, -0.117, -0.058)), 0.005),
                (hc + Vector((sx * 0.031, -0.114, -0.08)), 0.0055),
                (hc + Vector((sx * 0.018, -0.118, -0.1)), 0.006),
            ], 8), mat, head_bone)
        _moustache(builder, hc, mat)
    elif style == "moustache":
        _moustache(builder, hc, mat, thick=1.45, droop=0.006)
    elif style == "sideburns":
        for sx in (1, -1):
            patch = bc.uv_sphere(hc + Vector((sx * 0.121, -0.048, -0.01)), 0.026, (0.32, 0.6, 1.7), 12, 8)
            builder.add_bmesh(patch, mat, head_bone)


FACIAL = ("stubble", "boxed", "goatee", "moustache", "sideburns")
