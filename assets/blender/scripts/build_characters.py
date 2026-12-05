"""Builds the two player characters (woman, man) with a skeleton and
animations, and exports them for Godot.

Run headless:
  blender -b -P assets/blender/scripts/build_characters.py -- <project root>

Output:
  assets/characters/woman.glb, assets/characters/man.glb
  assets/blender/characters/woman.blend, man.blend (to open and adjust by hand)

How the body is made:
  - one smooth body from a Skin modifier on a stick figure, subdivided;
  - a separate head with eyes, brows, nose, mouth, cheeks and ears;
  - hair from a cut sphere plus soft tube strands;
  - clothes are colour regions of the body (top, bottom, shoes); the woman
    gets a separate skirt;
  - an armature with 18 bones; weights come from distance to each bone,
    scaled by how thick the body is there, so joints bend smoothly.

Animations (24 fps, looping): Idle, Walk, Run, HoldIdle, HoldWalk, HoldRun.
Hold* keep both hands in front of the chest, as if holding a photo.
Walk covers 1.4 m per cycle at 1 s; Run covers 3.6 m per cycle at 0.8 s
(4.5 m/s, the player's speed). Godot scales playback by the real speed.

Conventions: metres, Z up, the character faces -Y (Godot +Z), feet at z=0.
"""

import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Quaternion, Vector

ROOT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.getcwd()
FPS = 24

# --- Looks ----------------------------------------------------------------------

LOOKS = {
    "woman": {
        "skin": (0.96, 0.78, 0.66),
        "hair": (0.24, 0.14, 0.09),
        "top": (0.80, 0.50, 0.52),
        "top_dark": (0.70, 0.42, 0.45),
        "bottom": (0.93, 0.87, 0.76),
        "shoes": (0.42, 0.27, 0.20),
        "cheek": (0.96, 0.60, 0.58),
        "lips": (0.80, 0.42, 0.44),
        "eyes": (0.16, 0.11, 0.09),
    },
    "man": {
        "skin": (0.92, 0.74, 0.60),
        "hair": (0.16, 0.11, 0.08),
        "top": (0.42, 0.53, 0.45),
        "top_dark": (0.35, 0.45, 0.38),
        "bottom": (0.80, 0.72, 0.58),
        "shoes": (0.30, 0.21, 0.16),
        "cheek": (0.92, 0.62, 0.56),
        "lips": (0.72, 0.42, 0.40),
        "eyes": (0.14, 0.10, 0.08),
    },
}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def make_material(name, rgb, roughness=0.75):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*[srgb_to_linear(v) for v in rgb], 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.3
    mat.diffuse_color = (*[srgb_to_linear(v) for v in rgb], 1.0)
    return mat


# --- Skeleton (shared by body, weights and bones) ---------------------------------

def body_plan(kind):
    """Stick-figure nodes: name -> (position, (radius_x, radius_y)), and edges."""
    w = kind == "woman"
    s = 1.0 if w else 1.0
    nodes = {
        "pelvis": ((0, 0, 0.93), (0.150 if w else 0.150, 0.105)),
        "waist": ((0, 0, 1.08), (0.118 if w else 0.135, 0.090)),
        "chest": ((0, 0, 1.25), (0.142 if w else 0.165, 0.105)),
        "upper": ((0, 0, 1.38), (0.125 if w else 0.150, 0.092)),
        "neck": ((0, 0, 1.50), (0.048, 0.048)),
    }
    shoulder_x = 0.165 if w else 0.19
    arm = 0.041 if w else 0.048
    for side, sx in (("L", 1), ("R", -1)):
        down = math.radians(35)
        sh = Vector((sx * shoulder_x, 0, 1.40))
        dir_ = Vector((sx * math.sin(down), 0, -math.cos(down)))
        el = sh + dir_ * 0.27
        wr = el + dir_ * 0.25
        hm = wr + dir_ * 0.06
        ht = wr + dir_ * 0.13
        nodes["shoulder." + side] = (tuple(sh), (arm * 1.35, arm * 1.35))
        nodes["elbow." + side] = (tuple(el), (arm, arm))
        nodes["wrist." + side] = (tuple(wr), (arm * 0.78, arm * 0.7))
        nodes["handmid." + side] = (tuple(hm), (arm * 1.0, arm * 0.62))
        nodes["handtip." + side] = (tuple(ht), (arm * 0.72, arm * 0.5))
        hx = sx * (0.085 if w else 0.095)
        nodes["hip." + side] = ((hx, 0, 0.88), ((0.09 if w else 0.1), (0.09 if w else 0.1)))
        nodes["knee." + side] = ((hx * 1.05, 0, 0.49), ((0.06 if w else 0.07), (0.06 if w else 0.07)))
        nodes["ankle." + side] = ((hx * 1.05, 0.0, 0.11), ((0.042 if w else 0.05), (0.042 if w else 0.05)))
        nodes["heel." + side] = ((hx * 1.05, 0.025, 0.05), ((0.050 if w else 0.056), (0.050 if w else 0.056)))
        nodes["toe." + side] = ((hx * 1.05, -0.125, 0.045), ((0.048 if w else 0.054), (0.040 if w else 0.044)))
    edges = [("pelvis", "waist"), ("waist", "chest"), ("chest", "upper"), ("upper", "neck")]
    for side in ("L", "R"):
        edges += [
            ("upper", "shoulder." + side), ("shoulder." + side, "elbow." + side),
            ("elbow." + side, "wrist." + side), ("wrist." + side, "handmid." + side),
            ("handmid." + side, "handtip." + side),
            ("pelvis", "hip." + side), ("hip." + side, "knee." + side), ("knee." + side, "ankle." + side),
            ("ankle." + side, "heel." + side), ("heel." + side, "toe." + side),
        ]
    return nodes, edges


def bone_plan(kind):
    """bone -> (head, tail, parent, thickness)."""
    nodes, _ = body_plan(kind)
    p = lambda n: Vector(nodes[n][0])
    r = lambda n: nodes[n][1][0]
    bones = {
        "Hips": (p("pelvis"), p("waist"), None, r("pelvis")),
        "Spine": (p("waist"), p("chest"), "Hips", r("waist")),
        "Chest": (p("chest"), p("upper") + Vector((0, 0, 0.06)), "Spine", r("chest")),
        "Neck": (Vector((0, 0, 1.45)), Vector((0, 0, 1.54)), "Chest", 0.05),
        "Head": (Vector((0, 0, 1.54)), Vector((0, 0, 1.80)), "Neck", 0.13),
    }
    for side in ("L", "R"):
        bones["Shoulder." + side] = (p("upper") + Vector((0, 0, 0.02)), p("shoulder." + side), "Chest", 0.07)
        bones["UpperArm." + side] = (p("shoulder." + side), p("elbow." + side), "Shoulder." + side, r("shoulder." + side))
        bones["LowerArm." + side] = (p("elbow." + side), p("wrist." + side), "UpperArm." + side, r("elbow." + side))
        bones["Hand." + side] = (p("wrist." + side), p("handtip." + side), "LowerArm." + side, r("handmid." + side))
        bones["UpperLeg." + side] = (p("hip." + side), p("knee." + side), "Hips", r("hip." + side))
        bones["LowerLeg." + side] = (p("knee." + side), p("ankle." + side), "UpperLeg." + side, r("knee." + side))
        bones["Foot." + side] = (p("ankle." + side), p("toe." + side), "LowerLeg." + side, r("heel." + side))
    return bones


# --- Mesh helpers -------------------------------------------------------------------

class Builder:
    """Collects parts into one bmesh with a material index and a fixed bone
    (or None for distance weights) per part."""

    def __init__(self):
        self.bm = bmesh.new()
        self.materials = []
        self.fixed = {}  # vertex index -> {bone: weight}
        self.deform = self.bm.verts.layers.deform.verify()

    def mat_index(self, mat):
        if mat not in self.materials:
            self.materials.append(mat)
        return self.materials.index(mat)

    def add_bmesh(self, part, mat, bone_weights=None):
        index = self.mat_index(mat)
        offset = len(self.bm.verts)
        mapping = {}
        for v in part.verts:
            nv = self.bm.verts.new(v.co)
            mapping[v] = nv
        self.bm.verts.ensure_lookup_table()
        for f in part.faces:
            try:
                nf = self.bm.faces.new([mapping[v] for v in f.verts])
                nf.material_index = index
                nf.smooth = True
            except ValueError:
                pass
        if bone_weights is not None:
            for i, v in enumerate(part.verts):
                weights = bone_weights(v.co) if callable(bone_weights) else bone_weights
                self.fixed[offset + i] = weights
        part.free()


def uv_sphere(center, radius, scale=(1, 1, 1), segments=24, rings=14):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1.0)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ Matrix.Diagonal((*[radius * s for s in scale], 1)), verts=bm.verts)
    return bm


def tube(points, segments=10, cap=True):
    """A soft tube through [(position, radius)], ends rounded."""
    bm = bmesh.new()
    rings = []
    count = len(points)
    for i, (pos, rad) in enumerate(points):
        pos = Vector(pos)
        prev_pos = Vector(points[max(i - 1, 0)][0])
        next_pos = Vector(points[min(i + 1, count - 1)][0])
        tangent = (next_pos - prev_pos).normalized()
        helper = Vector((0, 0, 1)) if abs(tangent.z) < 0.9 else Vector((1, 0, 0))
        side = tangent.cross(helper).normalized()
        up = side.cross(tangent).normalized()
        ring = []
        for k in range(segments):
            a = 2 * math.pi * k / segments
            ring.append(bm.verts.new(pos + (side * math.cos(a) + up * math.sin(a)) * rad))
        rings.append(ring)
    for i in range(count - 1):
        for k in range(segments):
            a, b = rings[i][k], rings[i][(k + 1) % segments]
            c, d = rings[i + 1][(k + 1) % segments], rings[i + 1][k]
            bm.faces.new((a, b, c, d))
    if cap:
        for ring, pos, flip in ((rings[0], points[0][0], True), (rings[-1], points[-1][0], False)):
            centre = bm.verts.new(Vector(pos))
            for k in range(segments):
                a, b = ring[k], ring[(k + 1) % segments]
                bm.faces.new((b, a, centre) if flip else (a, b, centre))
    return bm


def cone(bottom_center, bottom_radius, top_radius, height, scale_y=1.0, segments=24, rings=4):
    bm = bmesh.new()
    verts_by_ring = []
    for r in range(rings + 1):
        t = r / rings
        z = bottom_center[2] + height * t
        rad = bottom_radius + (top_radius - bottom_radius) * t
        ring = []
        for k in range(segments):
            a = 2 * math.pi * k / segments
            ring.append(bm.verts.new((bottom_center[0] + math.cos(a) * rad, bottom_center[1] + math.sin(a) * rad * scale_y, z)))
        verts_by_ring.append(ring)
    for r in range(rings):
        for k in range(segments):
            a, b = verts_by_ring[r][k], verts_by_ring[r][(k + 1) % segments]
            c, d = verts_by_ring[r + 1][(k + 1) % segments], verts_by_ring[r + 1][k]
            bm.faces.new((a, b, c, d))
    return bm, verts_by_ring


def cut_below_plane(bm, point, normal):
    """Keeps the part of bm on the side normal points to."""
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=point, plane_no=normal, clear_inner=True)


# --- Body ----------------------------------------------------------------------------

def skin_body(kind):
    nodes, edges = body_plan(kind)
    names = list(nodes)
    mesh = bpy.data.meshes.new(kind + "_skin_src")
    mesh.from_pydata([nodes[n][0] for n in names], [(names.index(a), names.index(b)) for a, b in edges], [])
    obj = bpy.data.objects.new(kind + "_skin_src", mesh)
    bpy.context.scene.collection.objects.link(obj)
    skin = obj.modifiers.new("Skin", "SKIN")
    skin.use_smooth_shade = True
    skin.branch_smoothing = 0.6
    for i, n in enumerate(names):
        sv = mesh.skin_vertices[0].data[i]
        sv.radius = nodes[n][1]
        sv.use_root = n == "pelvis"
    sub = obj.modifiers.new("Sub", "SUBSURF")
    sub.levels = 2
    sub.render_levels = 2
    depsgraph = bpy.context.evaluated_depsgraph_get()
    evaluated = obj.evaluated_get(depsgraph)
    result = bpy.data.meshes.new_from_object(evaluated)
    bm = bmesh.new()
    bm.from_mesh(result)
    bpy.data.objects.remove(obj)
    bpy.data.meshes.remove(mesh)
    bpy.data.meshes.remove(result)
    return bm


def segment_distance(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
    return (a + ab * t - p).length


def nearest_region(co, kind):
    nodes, edges = body_plan(kind)
    best, best_d = None, 1e9
    for a, b in edges:
        pa, pb = Vector(nodes[a][0]), Vector(nodes[b][0])
        ra = nodes[a][1][0]
        rb = nodes[b][1][0]
        d = segment_distance(co, pa, pb) / max((ra + rb) * 0.5, 0.02)
        if d < best_d:
            best, best_d = (a, b), d
    return best


def body_material(co, kind, mats):
    a, b = nearest_region(co, kind)
    key = a.split(".")[0] + "-" + b.split(".")[0]
    woman = kind == "woman"
    if key in ("ankle-heel", "heel-toe") or co.z < 0.125:
        return mats["shoes"]
    if key in ("wrist-handmid", "handmid-handtip"):
        return mats["skin"]
    if key in ("elbow-wrist",) and segment_distance(co, Vector(body_plan(kind)[0][a][0]), Vector(body_plan(kind)[0][b][0])) >= 0:
        # Sleeves end a little above the wrist, with a darker cuff.
        wrist = Vector(body_plan(kind)[0][b][0])
        if (co - wrist).length < 0.035:
            return mats["skin"]
        if (co - wrist).length < 0.06:
            return mats["top_dark"]
        return mats["top"]
    if key == "upper-neck":
        return mats["skin"] if co.z > 1.43 else mats["top_dark"]
    if key in ("hip-knee", "knee-ankle"):
        if woman:
            return mats["skin"]
        return mats["bottom"]
    if key in ("pelvis-hip", "pelvis-waist") and co.z < 1.0:
        return mats["bottom"]
    return mats["top"]


def build_character(kind):
    look = LOOKS[kind]
    woman = kind == "woman"
    mats = {name: make_material("%s_%s" % (kind, name), rgb, 0.85 if name not in ("eyes", "lips") else 0.4)
            for name, rgb in look.items()}
    mats["white"] = make_material(kind + "_eye_white", (0.98, 0.97, 0.95), 0.3)
    builder = Builder()

    # Body: one smooth piece, coloured by region.
    body = skin_body(kind)
    groups = {}
    for f in body.faces:
        m = body_material(f.calc_center_median(), kind, mats)
        groups.setdefault(m.name, []).append(f)
    # Split per material so each face keeps its colour.
    body_index_map = {}
    offset = len(builder.bm.verts)
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
    for f in body.faces:
        m = body_material(f.calc_center_median(), kind, mats)
        nf = builder.bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = builder.mat_index(m)
        nf.smooth = True
    body.free()

    head_bone = {"Head": 1.0}
    hc = Vector((0, 0, 1.635))
    # Head: slightly wide, rounded chin.
    head = uv_sphere(hc, 0.125, (1.0, 0.96, 1.06), 32, 18)
    for v in head.verts:
        # Narrow the jaw and flatten the back a little.
        rel = v.co - hc
        if rel.z < 0:
            k = 1.0 - min(-rel.z / 0.13, 1.0) * 0.22
            v.co.x = hc.x + rel.x * k
            v.co.y = hc.y + rel.y * (1.0 - min(-rel.z / 0.13, 1.0) * 0.08)
    builder.add_bmesh(head, mats["skin"], head_bone)
    # Ears.
    for sx in (1, -1):
        builder.add_bmesh(uv_sphere(hc + Vector((sx * 0.122, 0.005, -0.005)), 0.03, (0.45, 0.8, 1.15), 12, 8), mats["skin"], head_bone)
    # Eyes: white, iris, highlight; slightly large for a friendly look.
    for sx in (1, -1):
        eye_c = hc + Vector((sx * 0.046, -0.112, 0.004))
        builder.add_bmesh(uv_sphere(eye_c, 0.024, (1.0, 0.45, 1.2), 16, 10), mats["white"], head_bone)
        builder.add_bmesh(uv_sphere(eye_c + Vector((0, -0.007, -0.002)), 0.018, (0.95, 0.4, 1.15), 16, 10), mats["eyes"], head_bone)
        builder.add_bmesh(uv_sphere(eye_c + Vector((sx * -0.005, -0.0145, 0.008)), 0.0055, (1, 0.5, 1), 8, 6), mats["white"], head_bone)
        # Brows.
        brow = tube([
            (eye_c + Vector((sx * -0.022, -0.006, 0.040)), 0.0045),
            (eye_c + Vector((sx * 0.002, -0.008, 0.047)), 0.0055),
            (eye_c + Vector((sx * 0.026, -0.002, 0.042)), 0.004),
        ], 6)
        builder.add_bmesh(brow, mats["hair"], head_bone)
        # Cheeks.
        builder.add_bmesh(uv_sphere(hc + Vector((sx * 0.072, -0.095, -0.034)), 0.022, (1.0, 0.35, 0.6), 12, 8), mats["cheek"], head_bone)
    # Nose and smile.
    builder.add_bmesh(uv_sphere(hc + Vector((0, -0.128, -0.028)), 0.014, (1.0, 0.8, 0.9), 12, 8), mats["skin"], head_bone)
    smile = []
    for i in range(7):
        t = (i / 6.0) * 2 - 1
        smile.append((hc + Vector((t * 0.022, -0.1235 + abs(t) * 0.004, -0.063 + t * t * 0.007)), 0.0035))
    builder.add_bmesh(tube(smile, 6), mats["lips"], head_bone)

    build_hair(builder, kind, hc, mats["hair"])
    if woman:
        build_skirt(builder, mats["bottom"], mats["top_dark"])
    else:
        # Jumper hem: a soft band that hides where the jumper meets the trousers.
        hem, _ = cone((0, 0, 0.975), 0.158, 0.151, 0.05, 0.74, 32, 2)
        builder.add_bmesh(hem, mats["top_dark"], {"Hips": 1.0})
        belt, _ = cone((0, 0, 0.96), 0.153, 0.153, 0.016, 0.73, 32, 1)
        builder.add_bmesh(belt, mats["shoes"], {"Hips": 1.0})

    mesh = bpy.data.meshes.new(kind + "_mesh")
    builder.bm.to_mesh(mesh)
    for m in builder.materials:
        mesh.materials.append(m)
    obj = bpy.data.objects.new(kind.capitalize(), mesh)
    bpy.context.scene.collection.objects.link(obj)
    fixed = builder.fixed
    builder.bm.free()
    return obj, fixed


def build_hair(builder, kind, hc, mat):
    head_bone = {"Head": 1.0}
    woman = kind == "woman"
    # Cap: a sphere a little bigger than the head, cut along the hairline.
    cap = uv_sphere(hc + Vector((0, 0.004, 0.006)), 0.134, (1.03, 1.0, 1.07), 32, 18)
    if woman:
        cut_below_plane(cap, hc + Vector((0, -0.1, 0.055)), Vector((0, 0.42, 1)).normalized())
    else:
        cut_below_plane(cap, hc + Vector((0, -0.1, 0.06)), Vector((0, 0.55, 1)).normalized())
    builder.add_bmesh(cap, mat, head_bone)
    # Back of the head.
    back = uv_sphere(hc + Vector((0, 0.03, 0.0)), 0.128, (1.03, 0.98, 1.03), 24, 14)
    cut_below_plane(back, hc + Vector((0, 0.0, 0.0)), Vector((0, 1, 0.35)).normalized())
    builder.add_bmesh(back, mat, head_bone)
    if woman:
        # Fringe swept to one side.
        for i, (x, z, r) in enumerate(((0.06, 0.075, 0.034), (0.02, 0.085, 0.036), (-0.025, 0.09, 0.034), (-0.07, 0.07, 0.03))):
            strand = tube([
                (hc + Vector((x - 0.02, -0.08, z + 0.045)), r * 0.6),
                (hc + Vector((x, -0.122, z)), r),
                (hc + Vector((x + 0.035, -0.118, z - 0.04)), r * 0.55),
            ], 10)
            builder.add_bmesh(strand, mat, head_bone)
        # Long hair: soft strands from the crown down the back to the shoulder blades.
        strands = 15
        for i in range(strands):
            a = math.radians(-118 + 236 * i / (strands - 1))
            sx, sy = math.sin(a), math.cos(a)
            top = hc + Vector((sx * 0.11, sy * 0.1 + 0.01, 0.06))
            mid = hc + Vector((sx * 0.135, sy * 0.115 + 0.03, -0.09))
            low = hc + Vector((sx * 0.13, sy * 0.1 + 0.06, -0.27 + abs(sx) * 0.03))
            end = hc + Vector((sx * 0.115, sy * 0.08 + 0.07, -0.33 + abs(sx) * 0.05))
            points = [(top, 0.042), ((top + mid) * 0.5 + Vector((sx * 0.01, sy * 0.01, 0)), 0.048), (mid, 0.048), (low, 0.04), (end, 0.016)]
            weights = lambda co, hc=hc: {"Head": 1.0} if co.z > hc.z - 0.12 else {"Head": 0.6, "Neck": 0.4}
            builder.add_bmesh(tube(points, 14), mat, weights)
    else:
        # Short hair: a soft quiff and short sides.
        for i, (x, z, r) in enumerate(((0.055, 0.095, 0.03), (0.015, 0.11, 0.034), (-0.03, 0.105, 0.032), (-0.07, 0.085, 0.026))):
            strand = tube([
                (hc + Vector((x + 0.01, -0.06, z + 0.03)), r * 0.7),
                (hc + Vector((x, -0.108, z + 0.01)), r),
                (hc + Vector((x - 0.03, -0.12, z - 0.02)), r * 0.5),
            ], 10)
            builder.add_bmesh(strand, mat, head_bone)
        for sx in (1, -1):
            side = uv_sphere(hc + Vector((sx * 0.118, 0.02, 0.025)), 0.05, (0.42, 1.25, 0.9), 12, 8)
            builder.add_bmesh(side, mat, head_bone)


def build_skirt(builder, mat, band_mat):
    bm, rings = cone((0, 0, 0.55), 0.255, 0.142, 0.46, 0.78, 28, 6)
    # Let the hem flare a little more and wave softly.
    for ring_index, ring in enumerate(rings):
        for k, v in enumerate(ring):
            if ring_index == 0:
                v.co.z += math.sin(k * 2 * math.pi / len(ring) * 6) * 0.006

    def weights(co):
        t = max(0.0, min(1.0, (1.0 - co.z) / 0.45))
        side = "L" if co.x > 0 else "R"
        lean = min(abs(co.x) / 0.12, 1.0)
        leg = t * 0.55 * lean
        return {"Hips": 1.0 - leg, "UpperLeg." + side: leg}

    builder.add_bmesh(bm, mat, weights)
    band, _ = cone((0, 0, 0.975), 0.15, 0.142, 0.06, 0.76, 28, 2)
    builder.add_bmesh(band, band_mat, {"Hips": 1.0})


# --- Armature and weights -----------------------------------------------------------

def build_armature(kind):
    data = bpy.data.armatures.new(kind + "_rig")
    rig = bpy.data.objects.new(kind.capitalize() + "Rig", data)
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    plan = bone_plan(kind)
    for name, (head, tail, parent, _) in plan.items():
        bone = data.edit_bones.new(name)
        bone.head = head
        bone.tail = tail
        bone.roll = 0.0
    for name, (head, tail, parent, _) in plan.items():
        if parent:
            data.edit_bones[name].parent = data.edit_bones[parent]
            data.edit_bones[name].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig


def assign_weights(obj, rig, kind, fixed):
    plan = bone_plan(kind)
    for name in plan:
        obj.vertex_groups.new(name=name)
    groups = {g.name: g for g in obj.vertex_groups}
    for v in obj.data.vertices:
        if v.index in fixed:
            weights = fixed[v.index]
        else:
            scored = []
            for name, (head, tail, _, thick) in plan.items():
                if name in ("Head", "Neck") and v.co.z < 1.40:
                    continue
                d = segment_distance(v.co, head, tail) / max(thick, 0.03)
                scored.append((d, name))
            scored.sort()
            best = scored[0][0]
            weights = {}
            for d, name in scored[:3]:
                w = math.exp(-7.0 * (d - best))
                if w > 0.08:
                    weights[name] = w
        total = sum(weights.values())
        for name, w in weights.items():
            groups[name].add([v.index], w / total, "REPLACE")
    obj.parent = rig
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = rig


# --- Poses and animations ------------------------------------------------------------

def axis_rot(axis, degrees):
    return Matrix.Rotation(math.radians(degrees), 3, axis)


def set_pose(rig, rotations, hips_offset=Vector((0, 0, 0))):
    """rotations: bone -> 3x3 matrix in the armature's rest axes, applied
    relative to the parent (X = character's left, -Y = forward, Z = up)."""
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
        rest = pb.bone.matrix_local.to_3x3()
        r = rotations.get(pb.name, Matrix.Identity(3))
        pb.rotation_quaternion = (rest.inverted() @ r @ rest).to_quaternion()
        pb.location = (0, 0, 0)
    hips = rig.pose.bones["Hips"]
    hips.location = hips.bone.matrix_local.to_3x3().inverted() @ hips_offset


def key_pose(rig, frame):
    for pb in rig.pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        if pb.name == "Hips":
            pb.keyframe_insert("location", frame=frame)


def arms_down(side_sign, extra_x=0.0, elbow=-8.0):
    """Upper arm from the A-pose down to the side, swung by extra_x (negative = forward)."""
    return {
        "UpperArm": axis_rot("X", extra_x) @ axis_rot("Y", 29 * side_sign),
        "LowerArm": axis_rot("X", elbow),
        "Hand": axis_rot("Y", -6 * side_sign),
    }


def hold_arms(side_sign, sway=0.0):
    # Hands in front of the chest, a photo between them.
    return {
        "Shoulder": axis_rot("Z", -4 * side_sign),
        "UpperArm": axis_rot("Z", -18 * side_sign) @ axis_rot("X", -38 + sway) @ axis_rot("Y", 31 * side_sign),
        "LowerArm": axis_rot("Z", -14 * side_sign) @ axis_rot("X", -78),
        "Hand": axis_rot("Y", -18 * side_sign) @ axis_rot("X", 10),
    }


def merge_side(rotations, side, parts):
    for part, m in parts.items():
        rotations[part + "." + side] = m


def cycle_pose(t, mode, holding):
    """t in [0, 1). mode: idle, walk, run."""
    rot = {}
    hips = Vector((0, 0, 0))
    s = math.sin(2 * math.pi * t)
    c = math.cos(2 * math.pi * t)
    if mode == "idle":
        breath = math.sin(2 * math.pi * t)
        rot["Chest"] = axis_rot("X", -1.2 * breath)
        rot["Spine"] = axis_rot("Y", 0.8 * math.sin(2 * math.pi * t))
        rot["Head"] = axis_rot("Z", 4 * math.sin(2 * math.pi * t)) @ axis_rot("X", 1.5 * breath)
        rot["Neck"] = axis_rot("Y", -1.5 * math.sin(2 * math.pi * t))
        hips = Vector((0.004 * math.sin(2 * math.pi * t), 0, -0.004 + 0.003 * breath))
        for side, sign in (("L", 1), ("R", -1)):
            if holding:
                merge_side(rot, side, hold_arms(sign, 1.5 * breath))
            else:
                merge_side(rot, side, arms_down(sign, 1.5 * breath, -10))
            rot["UpperLeg." + side] = axis_rot("Y", 1.0 * sign)
        return rot, hips
    walk = mode == "walk"
    leg_amp = 24 if walk else 38
    knee_amp = 34 if walk else 72
    arm_amp = 20 if walk else 34
    lean = -2 if walk else -9
    bob = 0.022 if walk else 0.05
    # Left leg forward at t = 0 (negative X rotation = forward).
    for side, sign, phase in (("L", 1, 0.0), ("R", -1, 0.5)):
        u = (t + phase) % 1.0
        swing = math.cos(2 * math.pi * u)  # 1 = fully forward
        thigh = -leg_amp * swing
        # The knee bends while the leg swings forward (second half of the step).
        lift = max(0.0, math.sin(2 * math.pi * (u - 0.5))) if u >= 0.5 else 0.0
        knee = 4 + knee_amp * lift + (6 if walk else 16) * max(0.0, swing) * 0.3
        foot = -8 * swing + (10 if walk else 18) * lift
        rot["UpperLeg." + side] = axis_rot("X", thigh + (0 if walk else -6))
        rot["LowerLeg." + side] = axis_rot("X", knee)
        rot["Foot." + side] = axis_rot("X", -foot * 0.6)
        if holding:
            merge_side(rot, side, hold_arms(sign, (2 if walk else 4) * swing))
        else:
            arm_swing = arm_amp * swing  # opposite arm goes forward
            merge_side(rot, side, arms_down(sign, arm_swing, -12 if walk else -62))
            if not walk:
                rot["UpperArm." + side] = axis_rot("Z", 6 * sign * 0) @ rot["UpperArm." + side]
    rot["Spine"] = axis_rot("Z", (5 if walk else 9) * s) @ axis_rot("X", lean * 0.5)
    rot["Chest"] = axis_rot("Z", (-3 if walk else -5) * s) @ axis_rot("X", lean * 0.5)
    rot["Hips"] = axis_rot("Z", (-6 if walk else -9) * s) @ axis_rot("Y", (2.5 if walk else 3) * s)
    rot["Head"] = axis_rot("Z", (2 if walk else 3) * s) @ axis_rot("X", -lean * 0.6)
    # Two bobs per cycle, lowest when the feet pass.
    hips = Vector((0, 0, -bob * 0.5 + bob * abs(c) - (0.0 if walk else 0.03)))
    return rot, hips


ANIMATIONS = [
    ("Idle", "idle", False, 72),
    ("Walk", "walk", False, 24),
    ("Run", "run", False, 19),
    ("HoldIdle", "idle", True, 72),
    ("HoldWalk", "walk", True, 24),
    ("HoldRun", "run", True, 19),
]


def build_animations(rig):
    rig.animation_data_create()
    actions = []
    for name, mode, holding, frames in ANIMATIONS:
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        step = 2 if frames > 30 else 1
        for frame in list(range(0, frames, step)) + [frames]:
            t = (frame % frames) / frames
            rotations, hips = cycle_pose(t, mode, holding)
            set_pose(rig, rotations, hips)
            key_pose(rig, frame)
        actions.append(action)
        # Store as an NLA track too, so every exporter mode sees it.
        track = rig.animation_data.nla_tracks.new()
        track.name = name
        strip = track.strips.new(name, 0, action)
        track.mute = True
        rig.animation_data.action = None
    return actions


# --- Main --------------------------------------------------------------------------

def clear_scene():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj)
    for block in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.materials):
        for item in list(block):
            block.remove(item)


def export(kind, rig, body, out_dir):
    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    rig.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(out_dir, kind + ".glb")
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True,
        export_apply=False, export_animations=True, export_animation_mode="ACTIONS",
        export_skins=True, export_morph=False, export_materials="EXPORT",
        export_cameras=False, export_lights=False, export_extras=False,
        export_force_sampling=True, export_frame_step=1,
    )
    return path


def main():
    bpy.context.scene.render.fps = FPS
    out_dir = os.path.join(ROOT, "assets", "characters")
    blend_dir = os.path.join(ROOT, "assets", "blender", "characters")
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(blend_dir, exist_ok=True)
    results = []
    # One character per file, so each export carries only its own actions.
    for kind in ("woman", "man"):
        clear_scene()
        body, fixed = build_character(kind)
        rig = build_armature(kind)
        assign_weights(body, rig, kind, fixed)
        build_animations(rig)
        results.append(export(kind, rig, body, out_dir))
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(blend_dir, kind + ".blend"))
    print("CHARACTERS_EXPORTED", results)


main()
