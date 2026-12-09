"""The characters' body, designed instead of grown from a stick figure.

Every part is a loft of designed cross sections: the torso from the crotch
to the neck (width, front and back depth and a front/back shift per height,
slightly squared sections, so it reads as ribcage, waist, belly and pelvis
instead of a tube), the neck, each arm (deltoid cap, biceps, a slim elbow,
the forearm's swell, a flat wrist and a thin stub that ends inside the
modelled hand), each leg (full upper thigh, a slimmer knee with its cap, the
calf's swell behind, a slim ankle) and each foot (heel, arch, ball, toes,
flat sole). Soft volumes add the bust or the chest muscles, the glutes and
the shoulder blades.

The parts overlap; a voxel remesh unites them into one closed surface,
Taubin smoothing rounds the joins (armpits, crotch, neck, under the bust)
without shrinking the rest, and a second, coarser voxel pass lays even
quads over it (about 15 000), so the body deforms evenly and shades
smoothly.

The joints stay where build_characters.body_plan puts them (bones,
animations, seats and eye height depend on them); only the flesh around
them is new. make_body(kind) returns a bmesh in the rest pose.
"""

import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector

RING = 40
VOXEL = 0.0045
VOXEL_FINAL = 0.0125


def _smooth_keys(keys, t):
    """Value at t of keyframes [(t, value or tuple)]: a Catmull-Rom curve
    through the keys, so profiles flow through them without steps."""
    if t <= keys[0][0]:
        return keys[0][1]
    if t >= keys[-1][0]:
        return keys[-1][1]
    for i in range(len(keys) - 1):
        t0, v0 = keys[i]
        t1, v1 = keys[i + 1]
        if t <= t1:
            break
    u = (t - t0) / max(t1 - t0, 1e-9)
    prev = keys[i - 1] if i > 0 else (t0 - (t1 - t0), v0)
    nxt = keys[i + 2] if i + 2 < len(keys) else (t1 + (t1 - t0), v1)

    def cr(p0, p1, p2, p3, a0, a1, a2, a3):
        # Non-uniform Catmull-Rom (tangents from the neighbouring keys).
        m1 = (p2 - p0) / max(a2 - a0, 1e-9) * (a2 - a1)
        m2 = (p3 - p1) / max(a3 - a1, 1e-9) * (a2 - a1)
        h00 = 2 * u ** 3 - 3 * u ** 2 + 1
        h10 = u ** 3 - 2 * u ** 2 + u
        h01 = -2 * u ** 3 + 3 * u ** 2
        h11 = u ** 3 - u ** 2
        return h00 * p1 + h10 * m1 + h01 * p2 + h11 * m2

    args = (prev[0], t0, t1, nxt[0])
    if isinstance(v0, tuple):
        return tuple(cr(a, b, c, d, *args) for a, b, c, d in zip(prev[1], v0, v1, nxt[1]))
    return cr(prev[1], v0, v1, nxt[1], *args)


def _ring(bm, centre, u_axis, v_axis, ru, rv_pos, rv_neg, n, count=RING):
    """A superellipse section: half-widths ru along u, rv_pos / rv_neg on the
    two sides of v; n = 2 is an ellipse, larger is squarer."""
    verts = []
    e = 2.0 / n
    for k in range(count):
        a = 2 * math.pi * k / count
        c, s = math.cos(a), math.sin(a)
        x = math.copysign(abs(c) ** e, c) * ru
        rv = rv_pos if s >= 0 else rv_neg
        y = math.copysign(abs(s) ** e, s) * rv
        verts.append(bm.verts.new(centre + u_axis * x + v_axis * y))
    return verts


def _loft(bm, rings, cap=True):
    for r0, r1 in zip(rings, rings[1:]):
        n = len(r0)
        for k in range(n):
            bm.faces.new((r0[k], r0[(k + 1) % n], r1[(k + 1) % n], r1[k]))
    if cap:
        for ring, flip in ((rings[0], True), (rings[-1], False)):
            centre = bm.verts.new(sum((v.co for v in ring), Vector()) / len(ring))
            n = len(ring)
            for k in range(n):
                tri = (ring[k], ring[(k + 1) % n], centre)
                bm.faces.new(tri[::-1] if flip else tri)


def _ellipsoid(bm, centre, radii, segments=24, rings=14):
    part = bmesh.new()
    bmesh.ops.create_uvsphere(part, u_segments=segments, v_segments=rings, radius=1.0)
    for v in part.verts:
        v.co = Vector((v.co.x * radii[0], v.co.y * radii[1], v.co.z * radii[2])) + Vector(centre)
    _merge(bm, part)


def _merge(bm, part):
    vmap = {}
    for v in part.verts:
        vmap[v] = bm.verts.new(v.co)
    for f in part.faces:
        bm.faces.new([vmap[v] for v in f.verts])
    part.free()


# --- Designs -------------------------------------------------------------------------
# Torso keys: z -> (half width, front depth, back depth, front/back shift, squareness)

TORSO = {
    "woman": [
        (0.82, (0.105, 0.070, 0.075, 0.000, 2.2)),
        (0.88, (0.150, 0.088, 0.100, 0.006, 2.3)),
        (0.94, (0.168, 0.092, 0.108, 0.010, 2.4)),
        (1.00, (0.156, 0.090, 0.090, 0.004, 2.4)),
        (1.05, (0.132, 0.080, 0.078, 0.000, 2.3)),
        (1.09, (0.117, 0.074, 0.074, -0.002, 2.3)),
        (1.14, (0.122, 0.076, 0.078, -0.004, 2.4)),
        (1.20, (0.136, 0.082, 0.086, -0.006, 2.5)),
        (1.27, (0.146, 0.092, 0.096, -0.006, 2.6)),
        (1.33, (0.150, 0.088, 0.094, -0.002, 2.6)),
        (1.37, (0.160, 0.080, 0.088, 0.003, 2.4)),
        (1.405, (0.156, 0.068, 0.078, 0.007, 2.25)),
        (1.435, (0.135, 0.060, 0.070, 0.010, 2.15)),
        (1.46, (0.090, 0.054, 0.062, 0.011, 2.2)),
        (1.49, (0.058, 0.050, 0.056, 0.012, 2.0)),
    ],
    "man": [
        (0.82, (0.112, 0.075, 0.078, 0.000, 2.2)),
        (0.88, (0.136, 0.090, 0.090, 0.006, 2.4)),
        (0.94, (0.142, 0.092, 0.092, 0.008, 2.5)),
        (1.00, (0.145, 0.094, 0.090, 0.004, 2.5)),
        (1.06, (0.147, 0.094, 0.088, 0.000, 2.5)),
        (1.12, (0.153, 0.096, 0.090, -0.002, 2.6)),
        (1.19, (0.166, 0.100, 0.098, -0.006, 2.7)),
        (1.26, (0.182, 0.110, 0.106, -0.008, 2.8)),
        (1.32, (0.190, 0.106, 0.104, -0.004, 2.8)),
        (1.37, (0.196, 0.094, 0.098, 0.003, 2.5)),
        (1.405, (0.182, 0.078, 0.086, 0.007, 2.3)),
        (1.435, (0.160, 0.066, 0.076, 0.010, 2.2)),
        (1.46, (0.104, 0.058, 0.066, 0.011, 2.2)),
        (1.49, (0.066, 0.056, 0.060, 0.012, 2.0)),
    ],
}
# Neck: z -> (half width, half depth, shift)
NECK = {
    "woman": [(1.44, (0.058, 0.056, 0.012)), (1.52, (0.050, 0.051, 0.006)), (1.60, (0.050, 0.051, 0.0))],
    "man": [(1.44, (0.068, 0.064, 0.012)), (1.52, (0.060, 0.060, 0.006)), (1.60, (0.058, 0.058, 0.0))],
}
# Arm keys along the arm (0 shoulder, 1 elbow, 2 wrist, 2.35 inside the palm):
# (radius sideways, radius front-back) in units of the frame's arm radius.
ARM = [
    (-0.45, (0.8, 0.95)), (0.0, (1.0, 1.2)), (0.15, (1.12, 1.22)), (0.4, (1.18, 1.22)),
    (0.75, (1.08, 1.12)), (1.0, (0.95, 0.98)), (1.25, (1.08, 1.04)), (1.55, (0.95, 0.88)),
    (1.85, (0.76, 0.66)), (2.0, (0.7, 0.52)), (2.2, (0.44, 0.31)), (2.35, (0.2, 0.15)),
]
# Leg keys along the leg (0 top inside the pelvis, 1 knee, 2 ankle):
# (radius sideways, radius front-back, shift forward(-)/back(+)) in metres for the woman;
# the man's are scaled by LEG_MAN.
LEG = [
    (0.0, (0.066, 0.066, 0.010)), (0.15, (0.088, 0.088, 0.004)), (0.25, (0.090, 0.090, 0.000)), (0.45, (0.078, 0.082, -0.006)),
    (0.8, (0.060, 0.062, -0.004)), (1.0, (0.050, 0.052, 0.0)), (1.18, (0.052, 0.058, 0.010)),
    (1.35, (0.050, 0.056, 0.012)), (1.65, (0.038, 0.040, 0.006)), (1.9, (0.030, 0.032, 0.002)),
    (2.05, (0.029, 0.031, 0.002)),
]
LEG_MAN = 1.02
# Foot keys along y (back to front): (half width, top z, bottom z)
FOOT = [
    (0.058, (0.020, 0.048, 0.016)), (0.040, (0.031, 0.072, 0.003)), (0.005, (0.033, 0.098, 0.0)),
    (-0.04, (0.037, 0.072, 0.0)), (-0.085, (0.044, 0.052, 0.0)), (-0.12, (0.042, 0.040, 0.0)),
    (-0.15, (0.035, 0.031, 0.002)), (-0.168, (0.018, 0.022, 0.009)),
]


def _torso(bm, kind):
    keys = TORSO[kind]
    rings = []
    z = keys[0][0]
    while z <= keys[-1][0] + 1e-6:
        w, front, back, shift, n = _smooth_keys(keys, z)
        # v axis = +y (back): rv_pos is the back, rv_neg the front.
        rings.append(_ring(bm, Vector((0, shift, z)), Vector((1, 0, 0)), Vector((0, 1, 0)), w, back, front, n, 48))
        z += 0.015
    _loft(bm, rings)


def _neck(bm, kind):
    keys = NECK[kind]
    rings = []
    z = keys[0][0]
    while z <= keys[-1][0] + 1e-6:
        w, d, shift = _smooth_keys(keys, z)
        rings.append(_ring(bm, Vector((0, shift, z)), Vector((1, 0, 0)), Vector((0, 1, 0)), w, d, d, 2.0, 32))
        z += 0.02
    _loft(bm, rings)


def _arm(bm, nodes, kind, side):
    sx = 1 if side == "L" else -1
    sh = Vector(nodes["shoulder." + side][0])
    el = Vector(nodes["elbow." + side][0])
    wr = Vector(nodes["wrist." + side][0])
    hm = Vector(nodes["handmid." + side][0])
    radius = 0.041 if kind == "woman" else 0.048
    d_up = (el - sh).normalized()
    front = Vector((0, -1, 0))

    def point(t):
        if t < 0:
            # Into the torso: towards the middle and a little down, so the
            # arm's start is buried under the shoulder.
            k = -t / 0.45
            return sh + Vector((-sx * 0.06 * k, 0.0, -0.025 * k))
        if t <= 1:
            return sh + (el - sh) * t
        if t <= 2:
            return el + (wr - el) * (t - 1)
        return wr + (hm - wr) * ((t - 2) / 1.0) * 1.2

    rings = []
    t = ARM[0][0]
    while t <= ARM[-1][0] + 1e-6:
        ru, rv = _smooth_keys(ARM, t)
        c = point(t)
        side_axis = d_up.cross(front).normalized()
        # The deltoid sits a little to the outside; the forearm's swell
        # a little to the front (thumb side).
        if 0.0 <= t <= 0.5:
            c = c + side_axis * (-0.006 * math.sin(math.pi * t / 0.5))
        rings.append(_ring(bm, c, side_axis, front, ru * radius, rv * radius, rv * radius, 2.15, 28))
        t += 0.05
    _loft(bm, rings)
    # Deltoid cap over the shoulder joint.
    # The shoulder's cap belongs to the torso's yoke (TORSO); only a soft
    # deltoid on the outside of the arm, below it.
    cap = sh + d_up * 0.06
    _ellipsoid(bm, cap, (radius * 0.95, radius * 1.08, radius * 1.1), 20, 12)


def side_axis_at_top(d_up, front):
    """The arm section's sideways axis (outwards and up at the shoulder)."""
    axis = d_up.cross(front).normalized()
    return axis if axis.z > 0 else -axis


def _leg(bm, nodes, kind, side):
    sx = 1 if side == "L" else -1
    hip = Vector(nodes["hip." + side][0])
    knee = Vector(nodes["knee." + side][0])
    ankle = Vector(nodes["ankle." + side][0])
    scale = 1.0 if kind == "woman" else LEG_MAN
    top = hip + Vector((-sx * 0.01, 0.0, 0.05))

    def point(t):
        if t <= 1:
            return top + (knee - top) * t
        return knee + (ankle - knee) * (t - 1)

    rings = []
    t = 0.0
    while t <= LEG[-1][0] + 1e-6:
        ru, rv, shift = _smooth_keys(LEG, t)
        c = point(t) + Vector((0, shift, 0))
        # The thigh is fuller on the outside high up and on the inside
        # lower down, so the leg leans in towards the knee.
        if t < 1.0:
            c = c + Vector((sx * 0.008 * math.sin(math.pi * min(t / 0.6, 1.0)) * (1 - t), 0, 0))
        rings.append(_ring(bm, c, Vector((1, 0, 0)), Vector((0, 1, 0)), ru * scale, rv * scale, rv * scale, 2.1, 32))
        t += 0.04
    rings.reverse()
    _loft(bm, rings)
    # Kneecap.
    _ellipsoid(bm, knee + Vector((0, -0.04 * scale, 0.01)), (0.03 * scale, 0.018 * scale, 0.034 * scale), 14, 10)


def _foot(bm, nodes, kind, side):
    ankle = Vector(nodes["ankle." + side][0])
    scale = 1.06 if kind == "woman" else 1.15
    rings = []
    keys = [(-y, v) for y, v in FOOT]  # increasing parameter = going forward
    t = keys[0][0]
    while t <= keys[-1][0] + 1e-6:
        w, top, bottom = _smooth_keys(keys, t)
        y = -t * scale
        c = Vector((ankle.x, y, (top + bottom) / 2))
        half_h = (top - bottom) / 2
        rings.append(_ring(bm, c, Vector((1, 0, 0)), Vector((0, 0, 1)), w * scale, half_h, half_h, 2.6, 28))
        t += 0.012
    _loft(bm, rings)


def _volumes(bm, kind):
    w = kind == "woman"
    if w:
        for sx in (1, -1):
            _ellipsoid(bm, (sx * 0.064, -0.062, 1.248), (0.066, 0.044, 0.056))
            _ellipsoid(bm, (sx * 0.058, 0.068, 0.925), (0.066, 0.056, 0.076))
            _ellipsoid(bm, (sx * 0.072, 0.07, 1.33), (0.055, 0.022, 0.065))
        _ellipsoid(bm, (0, -0.06, 0.99), (0.095, 0.035, 0.07))
    else:
        for sx in (1, -1):
            _ellipsoid(bm, (sx * 0.062, -0.066, 1.29), (0.088, 0.044, 0.062))
            _ellipsoid(bm, (sx * 0.056, 0.06, 0.93), (0.064, 0.046, 0.066))
            _ellipsoid(bm, (sx * 0.08, 0.075, 1.33), (0.065, 0.026, 0.075))


def _junctions(nodes, kind):
    """Where parts meet and the fillet smoothing works hardest:
    (point, radius)."""
    points = [(Vector((0, 0.005, 1.46)), 0.07), (Vector((0, 0, 0.84)), 0.08)]
    for side, sx in (("L", 1), ("R", -1)):
        sh = Vector(nodes["shoulder." + side][0])
        points.append((sh + Vector((-sx * 0.03, 0, -0.07)), 0.07))   # armpit
        points.append((sh + Vector((-sx * 0.035, 0, 0.025)), 0.075))  # top of the shoulder
        points.append((sh + Vector((-sx * 0.025, -0.04, -0.03)), 0.06))  # front of the shoulder
        points.append((sh + Vector((-sx * 0.025, 0.045, -0.03)), 0.06))  # back of the shoulder
        points.append((Vector((sx * 0.07, -0.07, 1.22)), 0.06))      # under the chest
        hip = Vector(nodes["hip." + side][0])
        points.append((hip + Vector((0, 0, 0.02)), 0.09))
        ankle = Vector(nodes["ankle." + side][0])
        points.append((ankle + Vector((0, 0, -0.02)), 0.05))
    if kind == "woman":
        for sx in (1, -1):
            points.append((Vector((sx * 0.064, -0.06, 1.2)), 0.05))
    return points


def _taubin(mesh, weights, iterations, lam=0.5, mu=-0.53):
    """Smooths vertices by weight (0 keeps a vertex, 1 smooths fully);
    Taubin's two steps keep the volume."""
    count = len(mesh.vertices)
    co = np.empty(count * 3)
    mesh.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    edges = np.empty(len(mesh.edges) * 2, dtype=np.int64)
    mesh.edges.foreach_get("vertices", edges)
    edges = edges.reshape(-1, 2)
    degree = np.bincount(edges.ravel(), minlength=count).astype(np.float64)
    degree[degree == 0] = 1
    w = weights[:, None]
    for _ in range(iterations):
        for factor in (lam, mu):
            total = np.zeros_like(co)
            np.add.at(total, edges[:, 0], co[edges[:, 1]])
            np.add.at(total, edges[:, 1], co[edges[:, 0]])
            co = co + w * factor * (total / degree[:, None] - co)
    mesh.vertices.foreach_set("co", co.ravel())
    mesh.update()


def _crease_weights(mesh, start=12.0, full=35.0, spread=3):
    """Per vertex: how sharply the surface folds there (the largest angle
    between the faces of its edges), spread a few rings out, 0..1."""
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bm.normal_update()
    weights = np.zeros(len(bm.verts))
    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        angle = math.degrees(e.link_faces[0].normal.angle(e.link_faces[1].normal, 0.0))
        w = min(1.0, max(0.0, (angle - start) / (full - start)))
        for v in e.verts:
            weights[v.index] = max(weights[v.index], w)
    edges = np.array([(e.verts[0].index, e.verts[1].index) for e in bm.edges], dtype=np.int64)
    bm.free()
    for _ in range(spread):
        grown = weights.copy()
        np.maximum.at(grown, edges[:, 0], weights[edges[:, 1]] * 0.8)
        np.maximum.at(grown, edges[:, 1], weights[edges[:, 0]] * 0.8)
        weights = grown
    return weights


def _soften_creases(mesh, rounds=6):
    """Finds folds wherever they are (armpits, the top of the shoulder,
    the crotch) and rounds them off, round by round."""
    for _ in range(rounds):
        weights = _crease_weights(mesh)
        if weights.max() < 0.05:
            break
        _taubin(mesh, weights, 6)


def _clean(mesh):
    """Leaves the united surface manifold for the second remesh: merges near
    vertices, drops degenerate and loose bits, keeps the largest shell."""
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-6)
    bad = [e for e in bm.edges if not e.is_manifold]
    bad_verts = {v for e in bad for v in e.verts} | {v for v in bm.verts if not v.is_manifold}
    if bad_verts:
        bmesh.ops.delete(bm, geom=list(bad_verts), context="VERTS")
        bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bad = list(bad_verts)
    # Largest connected shell only.
    seen = set()
    shells = []
    for v in bm.verts:
        if v in seen:
            continue
        stack, shell = [v], []
        seen.add(v)
        while stack:
            cur = stack.pop()
            shell.append(cur)
            for e in cur.link_edges:
                o = e.other_vert(cur)
                if o not in seen:
                    seen.add(o)
                    stack.append(o)
        shells.append(shell)
    shells.sort(key=len, reverse=True)
    for shell in shells[1:]:
        bmesh.ops.delete(bm, geom=shell, context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    print("ANATOMY_CLEAN non-manifold", len(bad), "shells", len(shells))
    bm.to_mesh(mesh)
    bm.free()


def make_body(kind, nodes):
    bm = bmesh.new()
    _torso(bm, kind)
    _neck(bm, kind)
    for side in ("L", "R"):
        _arm(bm, nodes, kind, side)
        _leg(bm, nodes, kind, side)
        _foot(bm, nodes, kind, side)
    _volumes(bm, kind)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(kind + "_anatomy")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(kind + "_anatomy", mesh)
    bpy.context.scene.collection.objects.link(obj)
    remesh = obj.modifiers.new("Remesh", "REMESH")
    remesh.mode = "VOXEL"
    remesh.voxel_size = VOXEL
    depsgraph = bpy.context.evaluated_depsgraph_get()
    united = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph))
    obj.modifiers.clear()
    obj.data = united
    bpy.data.meshes.remove(mesh)
    # Fillets at the joins, a light pass everywhere else.
    co = np.empty(len(united.vertices) * 3)
    united.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    joins = np.zeros(len(co))
    for point, radius in _junctions(nodes, kind):
        d = np.linalg.norm(co - np.array(point), axis=1)
        joins = np.maximum(joins, np.exp(-(d / radius) ** 2))
    _taubin(united, np.maximum(joins, 0.25), 36)
    # The joins need much more: a long pass only there rounds the creases
    # into fillets a few centimetres wide.
    _taubin(united, joins, 40)
    _clean(united)
    # Even quads at the game's density: a second, coarser voxel pass over
    # the smoothed surface, then a light smoothing of the voxel steps.
    coarse = obj.modifiers.new("Coarse", "REMESH")
    coarse.mode = "VOXEL"
    coarse.voxel_size = VOXEL_FINAL
    depsgraph = bpy.context.evaluated_depsgraph_get()
    final = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph))
    out = bmesh.new()
    out.from_mesh(final)
    old_mesh = obj.data
    bpy.data.objects.remove(obj)
    for m in (final, old_mesh):
        if m.users == 0:
            bpy.data.meshes.remove(m)
    for f in out.faces:
        f.smooth = True
    mesh = bpy.data.meshes.new("anatomy_tmp")
    out.to_mesh(mesh)
    out.free()
    _taubin(mesh, np.full(len(mesh.vertices), 0.6), 8)
    _soften_creases(mesh)
    out = bmesh.new()
    out.from_mesh(mesh)
    bpy.data.meshes.remove(mesh)
    for f in out.faces:
        f.smooth = True
    return out
