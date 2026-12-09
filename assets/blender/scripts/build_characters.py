"""Builds the two player characters (woman, man) with a skeleton and
animations, and exports them for Godot.

Run headless:
  blender -b -P assets/blender/scripts/build_characters.py -- <project root>

Output:
  assets/characters/<id>.glb for every character in CHARACTERS (body and
  skeleton only)
  assets/characters/animations/human_woman.glb, human_man.glb: every
  animation, once per body frame. All characters on a frame (the creator's
  too) share them in Godot (scripts/player/human_animations.gd), so a new
  animation is added here once and every character has it.
  assets/blender/characters/<id>.blend (to open and adjust by hand)
  Pass ids after the root to build only some; "animations" builds the
  shared sets.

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
Jump and HoldJump (24 fps, played once, about one jump long): push off with
the arms swinging up, knees tucked at the top, legs reaching down for the
landing with the arms out for balance.
Sit (on a chair), SitGround, Lie (on the back) and Pet (crouching, the
right hand stroking a dog in front) loop. The neighbours' chores loop too:
Push (walking behind a mower, same stride as Walk), Water, Sweep, Talk,
Wave, Phone and SitRead (on a bench, reading); see chore_pose.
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


# Every character: its body frame ("woman" or "man" proportions), colours,
# hair style, clothes and small face differences. The file is <id>.glb.
# Skin and hair colours cover a range of people; faces stay in the same soft
# style for everyone (no exaggerated features).
CHARACTERS = {
    "woman": {"frame": "woman", "look": LOOKS["woman"], "hair": "long", "outfit": "skirt"},
    "man": {"frame": "man", "look": LOOKS["man"], "hair": "quiff", "outfit": "trousers"},
    "mei": {
        "frame": "woman", "hair": "bob", "outfit": "trousers",
        "look": {"skin": (0.97, 0.84, 0.72), "hair": (0.06, 0.05, 0.05), "top": (0.62, 0.72, 0.86),
                 "top_dark": (0.52, 0.62, 0.76), "bottom": (0.25, 0.27, 0.33), "shoes": (0.93, 0.92, 0.90),
                 "cheek": (0.97, 0.66, 0.64), "lips": (0.82, 0.46, 0.48), "eyes": (0.10, 0.07, 0.06)},
        "eye_height": 0.9,
    },
    "amara": {
        "frame": "woman", "hair": "afro", "outfit": "skirt",
        "look": {"skin": (0.42, 0.27, 0.19), "hair": (0.07, 0.05, 0.04), "top": (0.93, 0.70, 0.25),
                 "top_dark": (0.80, 0.57, 0.18), "bottom": (0.20, 0.42, 0.40), "shoes": (0.88, 0.84, 0.78),
                 "cheek": (0.50, 0.29, 0.22), "lips": (0.36, 0.18, 0.15), "eyes": (0.08, 0.05, 0.04)},
        "nose": (1.25, 0.95), "lips_size": 1.35,
    },
    "kwame": {
        "frame": "man", "hair": "coily", "outfit": "trousers", "beard": "short",
        "look": {"skin": (0.33, 0.21, 0.15), "hair": (0.05, 0.04, 0.035), "top": (0.30, 0.45, 0.70),
                 "top_dark": (0.24, 0.37, 0.60), "bottom": (0.82, 0.76, 0.64), "shoes": (0.25, 0.17, 0.12),
                 "cheek": (0.40, 0.23, 0.17), "lips": (0.30, 0.16, 0.13), "eyes": (0.07, 0.05, 0.04)},
        "nose": (1.3, 0.95), "lips_size": 1.3,
    },
    "priya": {
        "frame": "woman", "hair": "braid", "outfit": "trousers",
        "look": {"skin": (0.72, 0.51, 0.37), "hair": (0.09, 0.06, 0.05), "top": (0.20, 0.56, 0.56),
                 "top_dark": (0.15, 0.46, 0.46), "bottom": (0.93, 0.88, 0.80), "shoes": (0.55, 0.30, 0.22),
                 "cheek": (0.80, 0.50, 0.42), "lips": (0.60, 0.32, 0.30), "eyes": (0.10, 0.07, 0.05)},
        "nose": (1.1, 1.0),
    },
    "mateo": {
        "frame": "man", "hair": "wavy", "outfit": "trousers",
        "look": {"skin": (0.80, 0.60, 0.45), "hair": (0.12, 0.08, 0.06), "top": (0.78, 0.42, 0.30),
                 "top_dark": (0.66, 0.34, 0.24), "bottom": (0.30, 0.36, 0.48), "shoes": (0.32, 0.22, 0.16),
                 "cheek": (0.86, 0.55, 0.46), "lips": (0.64, 0.36, 0.32), "eyes": (0.12, 0.08, 0.06)},
    },
    "omar": {
        "frame": "man", "hair": "short", "outfit": "trousers", "beard": "full",
        "look": {"skin": (0.76, 0.57, 0.43), "hair": (0.08, 0.06, 0.05), "top": (0.86, 0.83, 0.74),
                 "top_dark": (0.74, 0.71, 0.62), "bottom": (0.38, 0.40, 0.30), "shoes": (0.36, 0.25, 0.18),
                 "cheek": (0.82, 0.52, 0.44), "lips": (0.60, 0.34, 0.30), "eyes": (0.10, 0.07, 0.05)},
        "nose": (1.1, 1.1),
    },
    "kenji": {
        "frame": "man", "hair": "side", "outfit": "trousers",
        "look": {"skin": (0.95, 0.80, 0.66), "hair": (0.05, 0.045, 0.045), "top": (0.30, 0.30, 0.32),
                 "top_dark": (0.22, 0.22, 0.24), "bottom": (0.76, 0.70, 0.58), "shoes": (0.90, 0.88, 0.84),
                 "cheek": (0.95, 0.64, 0.58), "lips": (0.74, 0.44, 0.42), "eyes": (0.08, 0.06, 0.05)},
        "eye_height": 0.9,
    },
    # Blonde: golden, light and ash, with blue eyes.
    "freya": {
        "frame": "woman", "hair": "long", "outfit": "skirt",
        "look": {"skin": (0.98, 0.86, 0.78), "hair": (0.86, 0.70, 0.40), "top": (0.55, 0.70, 0.62),
                 "top_dark": (0.45, 0.60, 0.52), "bottom": (0.30, 0.33, 0.45), "shoes": (0.40, 0.28, 0.20),
                 "cheek": (0.98, 0.68, 0.64), "lips": (0.84, 0.50, 0.50), "eyes": (0.22, 0.40, 0.58)},
    },
    "sofie": {
        "frame": "woman", "hair": "braid", "outfit": "trousers",
        "look": {"skin": (0.99, 0.88, 0.81), "hair": (0.93, 0.82, 0.58), "top": (0.88, 0.56, 0.58),
                 "top_dark": (0.76, 0.45, 0.48), "bottom": (0.88, 0.85, 0.78), "shoes": (0.55, 0.40, 0.30),
                 "cheek": (0.99, 0.70, 0.66), "lips": (0.86, 0.52, 0.52), "eyes": (0.30, 0.48, 0.62)},
    },
    "lukas": {
        "frame": "man", "hair": "side", "outfit": "trousers", "beard": "short",
        "look": {"skin": (0.96, 0.83, 0.73), "hair": (0.78, 0.66, 0.44), "top": (0.25, 0.33, 0.45),
                 "top_dark": (0.19, 0.26, 0.37), "bottom": (0.70, 0.64, 0.52), "shoes": (0.30, 0.22, 0.16),
                 "cheek": (0.95, 0.66, 0.60), "lips": (0.78, 0.48, 0.46), "eyes": (0.24, 0.42, 0.56)},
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

_SKIN_CACHE = {}

# Material borders of the painted-on clothes (the jumper's cuffs and neck,
# trouser waist, shorts, shoes): the body is cut along them so every border
# is a clean line instead of a staircase of faces.
CUFF_SKIN = 0.035    # bare wrist below the sleeve, along the forearm
CUFF_BAND = 0.06     # the darker cuff band ends here
NECK_LINE = 1.43
WAIST_LINE = 1.0
SHOE_LINE = 0.125
SHORTS_LINE = 0.6


def _forearm(kind, side):
    nodes, _ = body_plan(kind)
    wrist = Vector(nodes["wrist." + side][0])
    elbow = Vector(nodes["elbow." + side][0])
    return wrist, (elbow - wrist).normalized()


def skin_body(kind):
    """The smooth body (rest pose) as a new bmesh: a Skin modifier on the
    stick figure, subdivided, shaped (bust, glutes, calves, shoulders),
    without hands (build_hand adds modelled ones) and cut along the
    clothes' borders. Built once per frame, copied after that."""
    if kind not in _SKIN_CACHE:
        _SKIN_CACHE[kind] = _make_skin_body(kind)
    return _SKIN_CACHE[kind].copy()


# The designed body (anatomy.py); False goes back to the stick-figure skin.
DESIGNED_BODY = True


def _make_skin_body(kind):
    if DESIGNED_BODY:
        sys.path.append(os.path.dirname(os.path.abspath(__file__)))
        import anatomy
        nodes, _ = body_plan(kind)
        bm = anatomy.make_body(kind, nodes)
        cut_clothes_lines(bm, kind)
        return bm
    nodes, edges = body_plan(kind)
    # The modelled hand (build_hand) replaces the skin's hand: the skin goes
    # on past the wrist only as a thin stub that tapers into the palm, so
    # forearm and palm meet without a seam.
    names = [n for n in nodes if not n.startswith("handtip")]
    for side in ("L", "R"):
        nodes["handmid." + side] = (nodes["handmid." + side][0], (0.011, 0.008))
    edges = [(a, b) for a, b in edges if a in names and b in names]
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
    sculpt_body(bm, kind)
    cut_clothes_lines(bm, kind)
    return bm


def _bump(p, centre, radius):
    return math.exp(-((p - centre).length / radius) ** 2)


def sculpt_body(bm, kind):
    """Soft anatomy on the tube body: bust or chest, glutes, calves, knees,
    shoulder caps and a narrower waist; small, smooth pushes only."""
    w = kind == "woman"
    nodes, _ = body_plan(kind)
    for v in bm.verts:
        co = v.co.copy()
        a, b = nearest_region(co, kind)
        key = a.split(".")[0] + "-" + b.split(".")[0]
        push = Vector((0, 0, 0))
        torso = key in ("pelvis-waist", "waist-chest", "chest-upper", "upper-neck", "pelvis-hip")
        if torso and abs(co.x) < 0.16:
            if co.y < 0:
                # Bust (or chest) in front.
                for sx in (1, -1):
                    if w:
                        k = _bump(Vector((co.x, 0, co.z)), Vector((sx * 0.068, 0, 1.245)), 0.058)
                        push.y -= 0.03 * k
                        push.z -= 0.006 * k
                    else:
                        push.y -= 0.009 * _bump(Vector((co.x, 0, co.z)), Vector((sx * 0.075, 0, 1.29)), 0.07)
                # A little belly roundness below the navel.
                push.y -= 0.006 * _bump(Vector((co.x, 0, co.z)), Vector((0, 0, 0.98)), 0.07)
            else:
                # Glutes and the small of the back.
                for sx in (1, -1):
                    push.y += (0.026 if w else 0.018) * _bump(Vector((co.x, 0, co.z)), Vector((sx * 0.062, 0, 0.86)), 0.075)
                push.y -= 0.008 * _bump(Vector((co.x, 0, co.z)), Vector((0, 0, 1.06)), 0.06)
                # Shoulder blades.
                for sx in (1, -1):
                    push.y += 0.006 * _bump(Vector((co.x, 0, co.z)), Vector((sx * 0.085, 0, 1.33)), 0.06)
            if w and 1.0 < co.z < 1.16:
                # Waist.
                push.x -= co.x * 0.08 * math.sin((co.z - 1.0) / 0.16 * math.pi)
        side = "L" if co.x >= 0 else "R"
        sx = 1 if side == "L" else -1
        if key in ("hip-knee", "knee-ankle"):
            knee = Vector(nodes["knee." + side][0])
            # Calf at the back, below the knee.
            if co.y > 0:
                push.y += (0.016 if w else 0.02) * math.exp(-((co.z - 0.34) / 0.09) ** 2) * min(1.0, co.y / 0.03)
            # Knee cap.
            push.y -= 0.007 * _bump(co, knee + Vector((0, -0.05, 0.0)), 0.045)
            # Thighs a little fuller at the top, outer side.
            if co.z > 0.62:
                push.x += sx * 0.008 * math.exp(-((co.z - 0.78) / 0.12) ** 2) * max(0.0, (co.x * sx - abs(knee.x) + 0.04) / 0.08)
        if key in ("upper-shoulder", "shoulder-elbow"):
            sh = Vector(nodes["shoulder." + side][0])
            outward = Vector((sx, 0, 0.35)).normalized()
            rel = co - sh
            if rel.dot(outward) > 0:
                push += outward * (0.01 if w else 0.014) * _bump(co, sh + outward * 0.02, 0.07)
        v.co = co + push
    bm.normal_update()


def cut_clothes_lines(bm, kind):
    geom = lambda: bm.verts[:] + bm.edges[:] + bm.faces[:]
    for z in (NECK_LINE, WAIST_LINE, SHOE_LINE, SHORTS_LINE):
        bmesh.ops.bisect_plane(bm, geom=geom(), plane_co=Vector((0, 0, z)), plane_no=Vector((0, 0, 1)))
    for side in ("L", "R"):
        wrist, up = _forearm(kind, side)
        for d in (CUFF_SKIN, CUFF_BAND):
            point = wrist + up * d
            # Only the forearm: the plane would cut the torso too.
            near = [f for f in bm.faces if (f.calc_center_median() - point).length < 0.09]
            part = list({e for f in near for e in f.edges}) + list({v for f in near for v in f.verts}) + near
            bmesh.ops.bisect_plane(bm, geom=part, plane_co=point, plane_no=up)
    # The cuts leave five-sided faces; split them cleanly so no renderer
    # folds them into dark creases.
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], quad_method="BEAUTY", ngon_method="BEAUTY")
    bm.normal_update()


# --- Hands ----------------------------------------------------------------------------

def _frame_mesh(bm, origin, x_axis, y_axis, z_axis):
    """Moves a bmesh built around the origin in its own axes into place."""
    m = Matrix((
        (x_axis.x, y_axis.x, z_axis.x, origin.x),
        (x_axis.y, y_axis.y, z_axis.y, origin.y),
        (x_axis.z, y_axis.z, z_axis.z, origin.z),
        (0, 0, 0, 1)))
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    return bm


def hand_axes(kind, side):
    """The hand's frame in the rest pose: wrist point, along (towards the
    finger tips), palm (out of the palm, towards the thigh) and front (the
    thumb's side)."""
    nodes, _ = body_plan(kind)
    wrist = Vector(nodes["wrist." + side][0])
    tip = Vector(nodes["handtip." + side][0])
    along = (tip - wrist).normalized()
    front = Vector((0, -1, 0))
    palm = front.cross(along).normalized()
    sx = 1 if side == "L" else -1
    if palm.x * sx > 0:
        palm = -palm
    return wrist, along, palm, front


def build_hand(kind, side):
    """A modelled hand: a soft palm, four slightly curled fingers with
    knuckles and nails' rounded tips, and a thumb with its pad. Relaxed,
    palm towards the thigh, thumb forward. One bone (Hand) moves it."""
    w = kind == "woman"
    k = 0.9 if w else 1.0
    wrist, along, palm, front = hand_axes(kind, side)
    back = -palm

    parts = []
    # Palm: flattened, a little wider at the knuckles, its heel inside the
    # wrist so a bent wrist shows no gap.
    palm_c = wrist + along * 0.042 * k + palm * 0.002
    parts.append(_frame_mesh(uv_sphere(Vector((0, 0, 0)), 1.0, (0.037 * k, 0.017 * k, 0.056 * k), 18, 14), palm_c, front, palm, along))
    parts.append(_frame_mesh(uv_sphere(Vector((0, 0, 0)), 1.0, (0.036 * k, 0.0148 * k, 0.027 * k), 16, 10), wrist + along * 0.071 * k, front, palm, along))
    # Thumb pad.
    parts.append(_frame_mesh(uv_sphere(Vector((0, 0, 0)), 1.0, (0.017 * k, 0.014 * k, 0.03 * k), 12, 8),
                             wrist + along * 0.035 * k - front * 0.022 * k + palm * 0.009 * k, front, palm, along))
    curl = math.radians(14)
    fingers = (  # offset across (front -), length, radius
        (-0.025, 0.056, 0.0086),
        (-0.0085, 0.063, 0.009),
        (0.008, 0.06, 0.0086),
        (0.0235, 0.047, 0.0076),
    )
    for across, length, radius in fingers:
        length *= k
        radius *= k
        spread = Vector(front * (across * 0.25))
        base = wrist + along * 0.078 * k + front * across * k + back * 0.001
        points = [(base, radius * 1.05)]
        direction = (along + spread).normalized()
        p = base
        for i, share in enumerate((0.42, 0.33, 0.25)):
            bend = curl * (i + 1)
            d = (direction * math.cos(bend) + palm * math.sin(bend)).normalized()
            p = p + d * length * share
            points.append((p, radius * (1.0 - 0.09 * (i + 1))))
        parts.append(tube(points, 8, cap=False))
        # Round tip and knuckle.
        parts.append(uv_sphere(p, radius * 0.88, (1, 1, 1), 10, 8))
        parts.append(uv_sphere(base + back * radius * 0.25, radius * 1.02, (1, 1, 1), 8, 6))
    # Thumb: out from the palm's front edge, forward and across the palm.
    t_base = wrist + along * 0.03 * k - front * 0.03 * k + palm * 0.006 * k
    t_dir = (along * 0.55 - front * 0.5 + palm * 0.45).normalized()
    t_mid = t_base + t_dir * 0.032 * k
    t_dir2 = (along * 0.75 - front * 0.15 + palm * 0.62).normalized()
    t_tip = t_mid + t_dir2 * 0.028 * k
    parts.append(tube([(t_base, 0.0125 * k), (t_mid, 0.0105 * k), (t_tip, 0.0092 * k)], 8, cap=False))
    parts.append(uv_sphere(t_tip, 0.0088 * k, (1, 1, 1), 8, 6))
    return parts


# --- Head and face -----------------------------------------------------------------------

def _tag(builder, tag):
    if hasattr(builder, "tags"):
        builder.tag = tag


def head_shape(hc):
    """The head: an egg a little wider at the cheeks, a soft jaw and chin,
    a flatter back and a slight brow; fine enough to shade smoothly."""
    head = uv_sphere(hc, 0.125, (1.0, 0.96, 1.06), 48, 28)
    for v in head.verts:
        rel = v.co - hc
        if rel.z < 0:
            down = min(-rel.z / 0.13, 1.0)
            k = 1.0 - down * 0.24
            v.co.x = hc.x + rel.x * k
            v.co.y = hc.y + rel.y * (1.0 - down * 0.08)
            # Chin a little forward and rounder at the front.
            if rel.y < 0:
                v.co.y -= 0.006 * math.exp(-((rel.z + 0.1) / 0.035) ** 2) * math.exp(-(rel.x / 0.04) ** 2)
        # Cheek fullness under the eyes.
        for sx in (1, -1):
            c = Vector((sx * 0.065, -0.09, -0.035))
            d = (rel - c).length
            if rel.y < 0:
                v.co += Vector((sx * 0.3, -1.0, 0)).normalized() * 0.006 * math.exp(-(d / 0.04) ** 2)
        # Eye sockets: a soft dip where the eyes sit, a brow above them.
        if rel.y < -0.06:
            for sx in (1, -1):
                d = (Vector((rel.x, 0, rel.z)) - Vector((sx * 0.046, 0, 0.004))).length
                v.co.y += 0.006 * math.exp(-(d / 0.024) ** 2)
                d_brow = (Vector((rel.x, 0, rel.z)) - Vector((sx * 0.045, 0, 0.045))).length
                v.co.y -= 0.004 * math.exp(-(d_brow / 0.03) ** 2)
        # The nose bridge, a soft ridge down to the tip.
        if rel.y < -0.08 and abs(rel.x) < 0.03:
            along_nose = math.exp(-((rel.z + 0.012) / 0.018) ** 2)
            v.co.y -= 0.0075 * along_nose * math.exp(-(rel.x / 0.009) ** 2)
        # Back of the head a little flatter.
        if rel.y > 0.06:
            v.co.y = hc.y + 0.06 + (rel.y - 0.06) * 0.85
    return head


def eye_lid(c, rx, ry, rz, sx, tilt=0.0, columns=14, rows=5):
    """The upper lid in front of an eye (an ellipsoid rx, ry, rz at c): a
    patch of the ellipsoid's front from the lid's edge up to near its top,
    and the lash line along the edge, thicker and lifted at the outer
    corner."""
    def edge_z(u):
        return rz * (0.3 + 0.26 * (1.0 - u * u)) - rz * 0.08 * u * sx * (1.0 + tilt)

    def front(x, z):
        q = max(1e-4, 1.0 - (x / rx) ** 2 - (z / rz) ** 2)
        return c + Vector((x, -ry * math.sqrt(q), z))

    bm = bmesh.new()
    grid = []
    for i in range(columns + 1):
        u = -1.0 + 2.0 * i / columns
        x = u * rx * 0.97
        top = rz * math.sqrt(max(0.0, 1.0 - (x / rx) ** 2)) * 0.97
        z0 = min(edge_z(u), top - 0.001)
        grid.append([bm.verts.new(front(x, z0 + (top - z0) * j / rows)) for j in range(rows + 1)])
    for i in range(columns):
        for j in range(rows):
            f = bm.faces.new((grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]))
            if f.normal.y > 0:
                f.normal_flip()
    lash_points = []
    for i in range(columns + 1):
        u = -1.0 + 2.0 * i / columns
        outer = (u * sx + 1.0) / 2.0
        p = grid[i][0].co + Vector((0, -0.0012, 0))
        p.z += outer ** 3 * 0.0025
        lash_points.append((p, 0.0008 + 0.0016 * outer))
    return bm, tube(lash_points, 6)


BLUSH = (1.0, 0.8, 0.77)


def add_blush(obj, hc, skin_names=("skin",)):
    """Vertex colours: white everywhere, a soft warm blush on the cheeks of
    the skin (multiplied with the skin colour in the game), instead of
    stuck-on cheek discs."""
    mesh = obj.data
    skin_slots = {i for i, m in enumerate(mesh.materials) if m is not None and any(m.name == n or m.name.endswith("_" + n) for n in skin_names)}
    on_skin = set()
    for poly in mesh.polygons:
        if poly.material_index in skin_slots:
            on_skin.update(poly.vertices)
    attribute = mesh.color_attributes.new("Col", "BYTE_COLOR", "POINT")
    centres = [hc + Vector((sx * 0.066, -0.1, -0.036)) for sx in (1, -1)]
    for v in mesh.vertices:
        k = 0.0
        if v.index in on_skin and v.co.z > 1.5 and v.co.y < -0.04:
            for c in centres:
                d = (v.co - c)
                k = max(k, math.exp(-((d.x / 0.03) ** 2 + (d.z / 0.022) ** 2 + (d.y / 0.04) ** 2)))
        colour = [1.0 + (b - 1.0) * k for b in BLUSH]
        attribute.data[v.index].color = (*colour, 1.0)
    mesh.color_attributes.active_color = attribute


def build_face(builder, hc, mats, eye_height=1.0, nose=(1.0, 1.0), lips_size=1.0, eye_tilt=0.0):
    """Ears, eyes (white, iris, pupil, two highlights, upper lid and lash
    line), brows, cheeks, nose and lips. mats: skin, eye_white, eyes, hair,
    cheek, lips, lash. Parts are tagged for the creator's shape keys
    (ear.L/R, eye.L/R, brow.L/R, cheek, nose, mouth)."""
    head_bone = {"Head": 1.0}
    nose_x, nose_z = nose
    for sx in (1, -1):
        side = "L" if sx > 0 else "R"
        _tag(builder, "ear." + side)
        ear_c = hc + Vector((sx * 0.122, 0.005, -0.005))
        builder.add_bmesh(uv_sphere(ear_c, 0.03, (0.42, 0.8, 1.15), 14, 10), mats["skin"], head_bone)
        # The ear's rim, a curl round the back edge.
        rim = [(ear_c + Vector((sx * 0.005, 0.012 * math.sin(a), 0.032 * math.cos(a))), 0.0055)
               for a in [math.radians(x) for x in range(-10, 200, 30)]]
        builder.add_bmesh(tube(rim, 6), mats["skin"], head_bone)
        _tag(builder, "eye." + side)
        eye_c = hc + Vector((sx * 0.046, -0.109, 0.004))
        eh = 1.15 * eye_height
        builder.add_bmesh(uv_sphere(eye_c, 0.022, (1.0, 0.42, eh), 18, 12), mats["eye_white"], head_bone)
        iris_c = eye_c + Vector((sx * -0.001, -0.0074, -0.002))
        builder.add_bmesh(uv_sphere(iris_c, 0.0158, (0.95, 0.34, 1.08 * eye_height), 18, 12), mats["eyes"], head_bone)
        builder.add_bmesh(uv_sphere(iris_c + Vector((0, -0.0036, 0)), 0.0082, (1.0, 0.3, 1.05 * eye_height), 12, 8), mats["lash"], head_bone)
        builder.add_bmesh(uv_sphere(iris_c + Vector((sx * -0.0052, -0.0052, 0.0068 * eye_height)), 0.0042, (1, 0.45, 1), 8, 6), mats["eye_white"], head_bone)
        builder.add_bmesh(uv_sphere(iris_c + Vector((sx * 0.0048, -0.0052, -0.006 * eye_height)), 0.0019, (1, 0.45, 1), 6, 4), mats["eye_white"], head_bone)
        # Upper lid: a skin cap over the top of the eye whose edge arches
        # over the iris (higher in the middle), lined with lashes.
        lid, lash = eye_lid(eye_c, 0.022 * 1.07, 0.022 * 0.42 * 1.12, 0.022 * eh * 1.05, sx, eye_tilt)
        builder.add_bmesh(lid, mats["skin"], head_bone)
        builder.add_bmesh(lash, mats["lash"], head_bone)
        _tag(builder, "brow." + side)
        brow = tube([
            (eye_c + Vector((sx * -0.021, -0.008, 0.036)), 0.0042),
            (eye_c + Vector((sx * -0.008, -0.01, 0.042)), 0.0052),
            (eye_c + Vector((sx * 0.008, -0.009, 0.045)), 0.0048),
            (eye_c + Vector((sx * 0.022, -0.004, 0.041)), 0.0034),
            (eye_c + Vector((sx * 0.03, 0.0, 0.035)), 0.0018),
        ], 8)
        bmesh.ops.scale(brow, vec=(1.0, 0.55, 0.75), space=Matrix.Translation(-(eye_c + Vector((0, -0.008, 0.042)))), verts=brow.verts)
        builder.add_bmesh(brow, mats["hair"], head_bone)
    _tag(builder, "nose")
    nose_c = hc + Vector((0, -0.128, -0.028))
    builder.add_bmesh(uv_sphere(nose_c + Vector((0, 0.001, 0.003)), 0.0112, (0.95 * nose_x, 0.85, 1.15 * nose_z), 16, 12), mats["skin"], head_bone)
    for sx in (1, -1):
        builder.add_bmesh(uv_sphere(nose_c + Vector((sx * 0.0082 * nose_x, 0.0058, -0.0042)), 0.0054, (1.0, 0.8, 0.75), 10, 8), mats["skin"], head_bone)
    _tag(builder, "mouth")
    upper, lower = [], []
    for i in range(9):
        t = (i / 8.0) * 2 - 1
        bow = 0.0012 * math.exp(-((abs(t) - 0.28) / 0.18) ** 2)
        upper.append((hc + Vector((t * 0.0225, -0.1238 + abs(t) * 0.004, -0.0588 + t * t * 0.0065 + bow)), (0.0028 + 0.0012 * (1 - t * t)) * lips_size))
    for i in range(7):
        t = (i / 6.0) * 2 - 1
        lower.append((hc + Vector((t * 0.016, -0.1222 + abs(t) * 0.003, -0.0655 + t * t * 0.0045)), (0.0026 + 0.0024 * (1 - t * t)) * lips_size))
    builder.add_bmesh(tube(upper, 8), mats["lips"], head_bone)
    builder.add_bmesh(tube(lower, 8), mats["lips"], head_bone)
    line = []
    for i in range(9):
        t = (i / 8.0) * 2 - 1
        line.append((hc + Vector((t * 0.0215, -0.1249 + abs(t) * 0.0042, -0.0618 + t * t * 0.0068)), 0.0009))
    builder.add_bmesh(tube(line, 5), mats["lash"], head_bone)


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


def body_material(co, kind, mats, bare_legs=None):
    a, b = nearest_region(co, kind)
    key = a.split(".")[0] + "-" + b.split(".")[0]
    woman = kind == "woman" if bare_legs is None else bare_legs
    if key in ("ankle-heel", "heel-toe") or co.z < SHOE_LINE:
        return mats["shoes"]
    if key in ("wrist-handmid", "handmid-handtip"):
        return mats["skin"]
    if key in ("elbow-wrist",):
        # Sleeves end a little above the wrist, with a darker cuff.
        wrist, up = _forearm(kind, a.split(".")[1] if "." in a else ("L" if co.x >= 0 else "R"))
        along = (co - wrist).dot(up)
        if along < CUFF_SKIN:
            return mats["skin"]
        if along < CUFF_BAND:
            return mats["top_dark"]
        return mats["top"]
    if key == "upper-neck":
        return mats["skin"] if co.z > NECK_LINE else mats["top_dark"]
    if key in ("hip-knee", "knee-ankle"):
        if woman:
            return mats["skin"]
        return mats["bottom"]
    if key in ("pelvis-hip", "pelvis-waist") and co.z < WAIST_LINE:
        return mats["bottom"]
    return mats["top"]


def build_character(char_id):
    info = CHARACTERS[char_id]
    look = info["look"]
    kind = info["frame"]
    skirt = info.get("outfit") == "skirt"
    eye_height = info.get("eye_height", 1.0)
    nose_x, nose_z = info.get("nose", (1.0, 1.0))
    lips_size = info.get("lips_size", 1.0)
    mats = {name: make_material("%s_%s" % (char_id, name), rgb, 0.85 if name not in ("eyes", "lips") else 0.4)
            for name, rgb in look.items()}
    mats["white"] = make_material(char_id + "_eye_white", (0.98, 0.97, 0.95), 0.3)
    mats["lash"] = make_material(char_id + "_lash", (0.07, 0.05, 0.045), 0.6)
    builder = Builder()

    # Body: one smooth piece, coloured by region.
    body = skin_body(kind)
    # Split per material so each face keeps its colour.
    body_index_map = {}
    offset = len(builder.bm.verts)
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
    for f in body.faces:
        m = body_material(f.calc_center_median(), kind, mats, skirt)
        nf = builder.bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = builder.mat_index(m)
        nf.smooth = True
    body.free()

    hc = Vector((0, 0, 1.635))
    builder.add_bmesh(head_shape(hc), mats["skin"], {"Head": 1.0})
    for side in ("L", "R"):
        for part in build_hand(kind, side):
            if isinstance(part, tuple):
                builder.add_bmesh(part[0], mats["skin"], part[1])
            else:
                builder.add_bmesh(part, mats["skin"], {"Hand." + side: 1.0})
    face_mats = dict(mats)
    face_mats["eye_white"] = mats["white"]
    build_face(builder, hc, face_mats, eye_height, (nose_x, nose_z), lips_size)

    build_hair(builder, info["hair"], hc, mats["hair"])
    if info.get("beard"):
        build_beard(builder, info["beard"], hc, mats["hair"])
    if skirt:
        build_skirt(builder, mats["bottom"], mats["top_dark"])
    else:
        # Jumper hem: a soft band that hides where the jumper meets the trousers.
        hem, _ = cone((0, 0, 0.975), 0.158, 0.151, 0.05, 0.74, 32, 2)
        builder.add_bmesh(hem, mats["top_dark"], {"Hips": 1.0})
        belt, _ = cone((0, 0, 0.96), 0.153, 0.153, 0.016, 0.73, 32, 1)
        builder.add_bmesh(belt, mats["shoes"], {"Hips": 1.0})

    mesh = bpy.data.meshes.new(char_id + "_mesh")
    builder.bm.to_mesh(mesh)
    for m in builder.materials:
        mesh.materials.append(m)
    obj = bpy.data.objects.new(char_id.capitalize(), mesh)
    bpy.context.scene.collection.objects.link(obj)
    fixed = builder.fixed
    builder.bm.free()
    return obj, fixed


def build_hair(builder, style, hc, mat):
    if style in ("bob", "afro", "coily", "braid", "wavy", "short", "side"):
        return build_hair_style(builder, style, hc, mat)
    head_bone = {"Head": 1.0}
    woman = style == "long"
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


def hair_cap(builder, hc, mat, tight=False, low_front=False):
    """The cap and the back of the head every style starts from."""
    head_bone = {"Head": 1.0}
    radius = 0.129 if tight else 0.134
    cap = uv_sphere(hc + Vector((0, 0.004, 0.006)), radius, (1.03, 1.0, 1.07), 32, 18)
    if low_front:
        cut_below_plane(cap, hc + Vector((0, -0.1, 0.05)), Vector((0, 0.38, 1)).normalized())
    else:
        cut_below_plane(cap, hc + Vector((0, -0.1, 0.06)), Vector((0, 0.55, 1)).normalized())
    builder.add_bmesh(cap, mat, head_bone)
    back = uv_sphere(hc + Vector((0, 0.03 if not tight else 0.02, 0.0)), 0.128 if not tight else 0.124, (1.03, 0.98, 1.03), 24, 14)
    cut_below_plane(back, hc + Vector((0, 0.0, 0.0)), Vector((0, 1, 0.35)).normalized())
    builder.add_bmesh(back, mat, head_bone)


def curl_bumps(builder, centre, radius, scale, mat, count, bump, keep, weights):
    """Small round bumps spread over an ellipsoid: curly texture."""
    golden = math.pi * (3 - math.sqrt(5))
    for i in range(count):
        z = 1 - 2 * (i + 0.5) / count
        r = math.sqrt(max(0.0, 1 - z * z))
        a = golden * i
        d = Vector((math.cos(a) * r * scale[0], math.sin(a) * r * scale[1], z * scale[2]))
        p = centre + d * radius
        if keep(p):
            builder.add_bmesh(uv_sphere(p, bump, (1, 1, 1), 8, 6), mat, weights)


def build_hair_style(builder, style, hc, mat):
    head_bone = {"Head": 1.0}
    if style == "afro":
        # A full rounded afro framing the face, with curls on its surface.
        hair_cap(builder, hc, mat, low_front=True)
        centre = hc + Vector((0, 0.035, 0.05))
        big = uv_sphere(centre, 0.2, (1.08, 1.0, 0.95), 32, 20)
        face_cut = lambda p: (p.y - hc.y + 0.05) * 1.0 + (p.z - hc.z - 0.05) * 0.55 > 0
        cut_below_plane(big, hc + Vector((0, -0.05, 0.05)), Vector((0, 1, 0.55)).normalized())
        builder.add_bmesh(big, mat, head_bone)
        curl_bumps(builder, centre, 0.2, (1.08, 1.0, 0.95), mat, 140, 0.03, face_cut, head_bone)
    elif style == "coily":
        # Short, close coils.
        hair_cap(builder, hc, mat, tight=True)
        top = hc + Vector((0, 0.01, 0.01))
        keep = lambda p: (p - hc).normalized().dot(Vector((0, 0.55, 1)).normalized()) > 0.12 and p.z > hc.z - 0.02
        curl_bumps(builder, top, 0.132, (1.03, 1.0, 1.07), mat, 160, 0.014, keep, head_bone)
    elif style == "short":
        # Short, neat hair with a soft top.
        hair_cap(builder, hc, mat)
        for sx in (1, -1):
            builder.add_bmesh(uv_sphere(hc + Vector((sx * 0.118, 0.02, 0.025)), 0.048, (0.4, 1.2, 0.85), 12, 8), mat, head_bone)
        builder.add_bmesh(uv_sphere(hc + Vector((0, -0.02, 0.11)), 0.09, (1.15, 1.0, 0.45), 16, 10), mat, head_bone)
    elif style == "side":
        # Straight hair with a fringe swept to one side.
        hair_cap(builder, hc, mat)
        for i in range(6):
            x = 0.08 - i * 0.03
            strand = tube([
                (hc + Vector((x + 0.02, -0.07, 0.115)), 0.022),
                (hc + Vector((x - 0.01, -0.118, 0.075)), 0.026),
                (hc + Vector((x - 0.045, -0.126, 0.035)), 0.012),
            ], 10)
            builder.add_bmesh(strand, mat, head_bone)
        for sx in (1, -1):
            builder.add_bmesh(uv_sphere(hc + Vector((sx * 0.12, 0.015, 0.02)), 0.05, (0.42, 1.25, 0.95), 12, 8), mat, head_bone)
    elif style == "bob":
        # A chin-length bob with a straight fringe.
        hair_cap(builder, hc, mat, low_front=True)
        for i in range(9):
            x = -0.085 + i * 0.0212
            strand = tube([
                (hc + Vector((x, -0.08, 0.12)), 0.02),
                (hc + Vector((x * 1.02, -0.125, 0.075)), 0.022),
                (hc + Vector((x * 1.02, -0.13, 0.042)), 0.016),
            ], 8)
            builder.add_bmesh(strand, mat, head_bone)
        strands = 17
        for i in range(strands):
            a = math.radians(-112 + 224 * i / (strands - 1))
            sx, sy = math.sin(a), math.cos(a)
            top = hc + Vector((sx * 0.11, sy * 0.1 + 0.01, 0.07))
            mid = hc + Vector((sx * 0.14, sy * 0.125 + 0.02, -0.04))
            end = hc + Vector((sx * 0.145, sy * 0.12 + 0.02, -0.105))
            builder.add_bmesh(tube([(top, 0.04), (mid, 0.045), (end, 0.03)], 12), mat, head_bone)
    elif style == "braid":
        # Hair parted in the middle, back in one long braid.
        hair_cap(builder, hc, mat, low_front=True)
        for sx in (1, -1):
            builder.add_bmesh(tube([
                (hc + Vector((sx * 0.02, -0.11, 0.1)), 0.02),
                (hc + Vector((sx * 0.09, -0.1, 0.06)), 0.03),
                (hc + Vector((sx * 0.128, -0.05, 0.0)), 0.03),
                (hc + Vector((sx * 0.11, 0.06, -0.06)), 0.025),
            ], 10), mat, head_bone)
        start = hc + Vector((0, 0.115, -0.07))
        links = 13
        step = 0.045
        for i in range(links):
            t = i / (links - 1)
            p = start + Vector((0.01 * (1 if i % 2 == 0 else -1), 0.02 + 0.03 * t, -step * i))
            r = 0.036 - 0.014 * t
            w = {"Head": 1.0} if p.z > 1.5 else ({"Head": 0.5, "Neck": 0.5} if p.z > 1.4 else {"Chest": 1.0})
            builder.add_bmesh(uv_sphere(p, r, (1.05, 0.8, 1.45), 12, 8), mat, w)
        end = start + Vector((0, 0.05, -step * links + 0.005))
        builder.add_bmesh(tube([(end + Vector((0, 0, 0.03)), 0.014), (end, 0.02), (end + Vector((0, 0, -0.05)), 0.006)], 8), mat, {"Chest": 1.0})
    elif style == "wavy":
        # Medium wavy hair to the neck, with a loose fringe.
        hair_cap(builder, hc, mat)
        for i in range(5):
            x = 0.07 - i * 0.035
            strand = tube([
                (hc + Vector((x, -0.075, 0.12)), 0.024),
                (hc + Vector((x + 0.015, -0.118, 0.09)), 0.028),
                (hc + Vector((x - 0.01, -0.125, 0.055)), 0.014),
            ], 10)
            builder.add_bmesh(strand, mat, head_bone)
        strands = 13
        for i in range(strands):
            a = math.radians(-100 + 200 * i / (strands - 1))
            sx, sy = math.sin(a), math.cos(a)
            points = []
            for k in range(5):
                t = k / 4
                wave = math.sin(t * math.pi * 2 + i) * 0.012
                points.append((hc + Vector((sx * (0.125 + 0.015 * t) + wave * sy, sy * (0.11 + 0.02 * t) + 0.01, 0.06 - 0.17 * t)), 0.036 - 0.014 * t))
            weights = lambda co, hc=hc: {"Head": 1.0} if co.z > hc.z - 0.08 else {"Head": 0.7, "Neck": 0.3}
            builder.add_bmesh(tube(points, 12), mat, weights)


def build_beard(builder, style, hc, mat):
    """A beard along the jaw and a moustache; the mouth stays visible."""
    head_bone = {"Head": 1.0}
    shell = uv_sphere(hc, 0.1305 if style == "full" else 0.128, (1.0, 0.97, 1.07), 32, 18)
    for v in shell.verts:
        rel = v.co - hc
        if rel.z < 0:
            k = 1.0 - min(-rel.z / 0.13, 1.0) * 0.22
            v.co.x = hc.x + rel.x * k
            v.co.y = hc.y + rel.y * (1.0 - min(-rel.z / 0.13, 1.0) * 0.08)
    top = -0.03 if style == "full" else -0.078
    cut_below_plane(shell, hc + Vector((0, 0, top)), Vector((0, 0, -1)))
    cut_below_plane(shell, hc + Vector((0, 0.03, 0)), Vector((0, -1, 0)))
    # Keep the cheeks near the mouth clear.
    if style == "full":
        cut_below_plane(shell, hc + Vector((0, -0.112, -0.074)), Vector((0, 0.35, -1)).normalized())
    builder.add_bmesh(shell, mat, head_bone)
    if style == "full":
        builder.add_bmesh(uv_sphere(hc + Vector((0, -0.12, -0.112)), 0.04, (1.1, 0.5, 0.7), 12, 8), mat, head_bone)
    moustache = tube([
        (hc + Vector((0.032, -0.118, -0.06)), 0.005),
        (hc + Vector((0.012, -0.127, -0.05)), 0.0075),
        (hc + Vector((-0.012, -0.127, -0.05)), 0.0075),
        (hc + Vector((-0.032, -0.118, -0.06)), 0.005),
    ], 8)
    builder.add_bmesh(moustache, mat, head_bone)


def skirt_weights(co):
    """Weights for anything hanging from the waist (skirts, coat tails):
    below the hips it follows the thighs, the left share growing to the
    left side (x > 0) and the right share to the right, so sitting lays it
    over the lap instead of pushing it straight down through the seat.
    Below the knee it follows the shins (a long skirt falls with the legs)."""
    clamp = lambda v: max(0.0, min(1.0, v))
    leg = clamp((0.98 - co.z) / 0.2) * 0.92
    below = clamp((0.5 - co.z) / 0.15)
    left = clamp(0.5 + co.x / 0.24)
    result = {"Hips": 1.0 - leg}
    for side, share in (("L", left), ("R", 1.0 - left)):
        if share * leg > 0.001:
            if 1.0 - below > 0.001:
                result["UpperLeg." + side] = leg * share * (1.0 - below)
            if below > 0.001:
                result["LowerLeg." + side] = leg * share * below
    return result


def build_skirt(builder, mat, band_mat):
    bm, rings = cone((0, 0, 0.55), 0.255, 0.142, 0.46, 0.78, 28, 6)
    # Let the hem flare a little more and wave softly.
    for ring_index, ring in enumerate(rings):
        for k, v in enumerate(ring):
            if ring_index == 0:
                v.co.z += math.sin(k * 2 * math.pi / len(ring) * 6) * 0.006

    builder.add_bmesh(bm, mat, skirt_weights)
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


def _shoulder_blend(co, plan, weights):
    """Across the shoulder joint the flesh turns from the shoulder bone to
    the upper arm gradually: a band about 12 cm wide, measured along the
    arm, instead of a hard switch where the nearest bone changes. Lowering
    the arms then rolls the shoulder's cap round instead of leaving a
    corner or a puff behind."""
    for side in ("L", "R"):
        shoulder, arm = "Shoulder." + side, "UpperArm." + side
        if not (shoulder in weights or arm in weights):
            continue
        joint, elbow, _, _ = plan[arm]
        axis = (elbow - joint).normalized()
        along = (co - joint).dot(axis)
        if along < -0.07 or along > 0.09:
            continue
        radial = ((co - joint) - axis * along).length
        if radial > 0.15:
            continue
        u = min(1.0, max(0.0, (along + 0.05) / 0.12))
        u = u * u * (3 - 2 * u)
        total = sum(weights.values())
        pair = (weights.get(shoulder, 0.0) + weights.get(arm, 0.0)) / total
        blended = {n: w / total for n, w in weights.items() if n not in (shoulder, arm)}
        blended[shoulder] = pair * (1 - u)
        blended[arm] = pair * u
        return {n: w for n, w in blended.items() if w > 1e-4}
    return weights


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
            weights = _shoulder_blend(v.co, plan, weights)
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


def _ease(a, b, k):
    k = k * k * (3.0 - 2.0 * k)
    return a + (b - a) * k


# Jump keys: (t, thigh, knee, foot, arm swing, elbow, arm out, lean, head)
# thigh / arm swing negative = forward, knee positive = bent.
JUMP_KEYS = [
    (0.00, 8.0, 6.0, -22.0, 18.0, -12.0, 12.0, -6.0, -2.0),
    (0.18, -12.0, 32.0, -12.0, -45.0, -38.0, 30.0, -4.0, 2.0),
    (0.45, -48.0, 82.0, 12.0, -28.0, -32.0, 62.0, -8.0, 6.0),
    (0.75, -30.0, 40.0, 4.0, -18.0, -26.0, 50.0, -5.0, 4.0),
    (1.00, -18.0, 22.0, -4.0, -12.0, -20.0, 34.0, -3.0, 0.0),
]


def jump_pose(t, holding):
    """t in [0, 1]: from push-off to just before landing."""
    for i in range(len(JUMP_KEYS) - 1):
        a, b = JUMP_KEYS[i], JUMP_KEYS[i + 1]
        if t <= b[0] or i == len(JUMP_KEYS) - 2:
            k = min(max((t - a[0]) / (b[0] - a[0]), 0.0), 1.0)
            v = [_ease(a[j], b[j], k) for j in range(1, len(a))]
            break
    thigh, knee, foot, swing, elbow, out, lean, head = v
    rot = {}
    for side, sign, offset in (("L", 1, -6.0), ("R", -1, 6.0)):
        # One leg a little ahead of the other, so the body is not a stick.
        rot["UpperLeg." + side] = axis_rot("X", thigh + offset) @ axis_rot("Y", 3.0 * sign)
        rot["LowerLeg." + side] = axis_rot("X", knee - offset * 0.5)
        rot["Foot." + side] = axis_rot("X", foot)
        if holding:
            merge_side(rot, side, hold_arms(sign, 3.0 * math.sin(math.pi * t)))
        else:
            arms = arms_down(sign, swing + offset * 0.5, elbow)
            # Negative Y (times the side) lifts the arm away from the body.
            arms["UpperArm"] = axis_rot("Y", -out * sign) @ arms["UpperArm"]
            merge_side(rot, side, arms)
    rot["Spine"] = axis_rot("X", lean * 0.5)
    rot["Chest"] = axis_rot("X", lean * 0.5)
    rot["Head"] = axis_rot("X", head)
    # The body folds up at the top: hips drop a little inside the frame so
    # the tucked feet rise towards them.
    hips = Vector((0, 0, -0.06 * math.sin(math.pi * min(t / 0.9, 1.0))))
    return rot, hips


RECLINE_SPINE = 31.0
RECLINE_CHEST = 22.0


def rest_pose(t, mode):
    """Sit (on a chair: the thighs' underside 0.37 m over the feet),
    SitGround (on the floor, legs out, leaning back on the hands), Lie (on
    the back) and Recline (lying with the back raised about 40 degrees, on a
    lounger)."""
    breath = math.sin(2 * math.pi * t)
    rot = {}
    if mode == "sit":
        for side, sign in (("L", 1), ("R", -1)):
            rot["UpperLeg." + side] = axis_rot("Y", 3 * sign) @ axis_rot("X", -88)
            rot["LowerLeg." + side] = axis_rot("X", 94)
            rot["Foot." + side] = axis_rot("X", -4)
            # Hands resting on the thighs.
            merge_side(rot, side, arms_down(sign, -14 + 1.2 * breath, -42))
        rot["Spine"] = axis_rot("X", -2 + 0.8 * breath)
        rot["Chest"] = axis_rot("X", -1.2 * breath)
        rot["Head"] = axis_rot("Z", 5 * math.sin(2 * math.pi * t)) @ axis_rot("X", 2)
        return rot, Vector((0, 0.06, -0.45 + 0.002 * breath))
    if mode == "sitground":
        for side, sign in (("L", 1), ("R", -1)):
            rot["UpperLeg." + side] = axis_rot("Y", 6 * sign) @ axis_rot("X", -84)
            rot["LowerLeg." + side] = axis_rot("X", 14)
            rot["Foot." + side] = axis_rot("X", 8)
            arms = arms_down(sign, 38, -4)
            arms["UpperArm"] = axis_rot("Y", -8 * sign) @ arms["UpperArm"]
            merge_side(rot, side, arms)
        rot["Spine"] = axis_rot("X", 10 + 0.8 * breath)
        rot["Chest"] = axis_rot("X", 4 - 1.2 * breath)
        rot["Head"] = axis_rot("X", -10) @ axis_rot("Z", 6 * math.sin(2 * math.pi * t))
        return rot, Vector((0, 0.04, -0.76 + 0.002 * breath))
    # lie: on the back, the body turned about the pelvis to lie along +Y.
    # recline: the same, the back raised against a lounger's backrest.
    rot["Hips"] = axis_rot("X", -90)
    if mode == "recline":
        for side, sign in (("L", 1), ("R", -1)):
            rot["UpperLeg." + side] = axis_rot("Y", 4 * sign) @ axis_rot("X", -6)
            rot["LowerLeg." + side] = axis_rot("X", 8)
            rot["Foot." + side] = axis_rot("X", 30)
            merge_side(rot, side, arms_down(sign, 4 + 1.0 * breath, -30))
        rot["Spine"] = axis_rot("X", RECLINE_SPINE)
        rot["Chest"] = axis_rot("X", RECLINE_CHEST - 1.5 * breath)
        rot["Neck"] = axis_rot("X", 4)
        rot["Head"] = axis_rot("X", 6) @ axis_rot("Z", 4 * math.sin(2 * math.pi * t))
        return rot, Vector((0, 0, -0.80))
    for side, sign in (("L", 1), ("R", -1)):
        rot["UpperLeg." + side] = axis_rot("Y", 4 * sign) @ axis_rot("X", -4)
        rot["LowerLeg." + side] = axis_rot("X", 6)
        rot["Foot." + side] = axis_rot("X", 30)
        merge_side(rot, side, arms_down(sign, 1.0 * breath, -14))
    rot["Chest"] = axis_rot("X", -1.5 * breath)
    rot["Head"] = axis_rot("X", -12) @ axis_rot("Z", 4 * math.sin(2 * math.pi * t))
    return rot, Vector((0, 0, -0.80))


def pet_pose(t):
    """Crouching to pet a dog in front: the right hand strokes its back
    twice per cycle, the left hand rests on the knee."""
    stroke = math.sin(4 * math.pi * t)
    breath = math.sin(2 * math.pi * t)
    rot = {}
    for side, sign in (("L", 1), ("R", -1)):
        rot["UpperLeg." + side] = axis_rot("Y", 10 * sign) @ axis_rot("X", -PET_THIGH)
        rot["LowerLeg." + side] = axis_rot("X", PET_KNEE)
        rot["Foot." + side] = axis_rot("X", PET_THIGH - PET_KNEE)
    rot["Spine"] = axis_rot("X", PET_LEAN + 0.6 * breath)
    rot["Chest"] = axis_rot("X", 10 + 1.5 * stroke)
    rot["Neck"] = axis_rot("X", -6)
    rot["Head"] = axis_rot("X", -10) @ axis_rot("Z", 3 * stroke)
    right = arms_down(-1, -72 + 9 * stroke, -14 - 10 * stroke)
    right["UpperArm"] = axis_rot("Z", PET_IN) @ right["UpperArm"]
    right["Hand"] = axis_rot("X", 18) @ right["Hand"]
    merge_side(rot, "R", right)
    left = arms_down(1, -38, -58)
    left["UpperArm"] = axis_rot("Y", -10) @ left["UpperArm"]
    merge_side(rot, "L", left)
    return rot, Vector((0, PET_BACK, -PET_DROP + 0.004 * breath))


def push_pose(t):
    """Walking behind a lawn mower: the walk's legs, both hands forward on
    the handle at hip height, the body leaning in a little."""
    rot, hips = cycle_pose(t, "walk", False)
    s = math.sin(2 * math.pi * t)
    for side, sign in (("L", 1), ("R", -1)):
        arms = arms_down(sign, -44 + 1.5 * s * sign, -34)
        arms["UpperArm"] = axis_rot("Z", -10 * sign) @ arms["UpperArm"]
        arms["Hand"] = axis_rot("X", -10) @ arms["Hand"]
        merge_side(rot, side, arms)
    rot["Spine"] = axis_rot("Z", 2 * s) @ axis_rot("X", -7)
    rot["Chest"] = axis_rot("X", -2)
    rot["Head"] = axis_rot("X", 6)
    return rot, hips


# The body frame being animated ("woman" or "man"), set by build_animations:
# arm_reach needs its bone lengths.
ANIM_KIND = "woman"


def arm_reach(side, wrist, pole, hand_dir):
    """Rotations that put the wrist of one arm at a point (armature space,
    the body unposed): a two-bone reach with the elbow towards pole, and the
    hand pointing along hand_dir. Small spine and chest motion is ignored."""
    plan = bone_plan(ANIM_KIND)
    s0, elbow0, _, _ = plan["UpperArm." + side]
    _, wrist0, _, _ = plan["LowerArm." + side]
    _, tip0, _, _ = plan["Hand." + side]
    l1 = (elbow0 - s0).length
    l2 = (wrist0 - elbow0).length
    to = wrist - s0
    d = min(max(to.length, abs(l1 - l2) + 0.01), l1 + l2 - 0.005)
    u = to.normalized()
    a = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
    h = math.sqrt(max(l1 * l1 - a * a, 0.0))
    p = (pole - u * pole.dot(u)).normalized()
    elbow = s0 + u * a + p * h
    target = s0 + u * d
    upper = (elbow0 - s0).normalized().rotation_difference((elbow - s0).normalized()).to_matrix()
    lower_want = upper.inverted() @ (target - elbow).normalized()
    lower = (wrist0 - elbow0).normalized().rotation_difference(lower_want).to_matrix()
    hand_want = (upper @ lower).inverted() @ hand_dir.normalized()
    hand = (tip0 - wrist0).normalized().rotation_difference(hand_want).to_matrix()
    return {"UpperArm": upper, "LowerArm": lower, "Hand": hand}


def chore_pose(t, mode):
    """Standing chores and gestures, all looping:
    water - the right hand holds a watering can out in front, tipping it;
    sweep - both hands on a broom at the right, the body turning with it;
    talk - chatting, the right hand gesturing, the head nodding;
    wave - the right arm up, the hand waving side to side;
    phone - the right hand holds a phone to the ear, weight shifting;
    sitread - sitting on a bench, a book held in both hands, head down."""
    rot, hips = cycle_pose(t, "idle", False)
    s = math.sin(2 * math.pi * t)
    c = math.cos(2 * math.pi * t)
    if mode == "water":
        right = arms_down(-1, -52 + 4 * s, -12)
        right["UpperArm"] = axis_rot("Z", 8) @ right["UpperArm"]
        right["Hand"] = axis_rot("X", 8 + 10 * max(0.0, s)) @ right["Hand"]
        merge_side(rot, "R", right)
        merge_side(rot, "L", arms_down(1, -6, -18))
        rot["Head"] = axis_rot("X", -16) @ axis_rot("Z", 4 * s)
        rot["Spine"] = axis_rot("X", -5)
    elif mode == "sweep":
        # Both hands on one broom line: the head on the floor in front to
        # the right, swinging side to side; the top near the chest.
        twist = 8 * s
        floor = Vector((-0.28 + 0.2 * s, -0.62, 0.0))
        top = Vector((0.02, -0.2, 1.22))
        line = top - floor
        low_hand = floor + line * 0.6
        top_hand = floor + line * 0.88
        grip = Vector((0.0, -1.0, 0.0))
        merge_side(rot, "R", arm_reach("R", low_hand, Vector((-1.0, 0.3, -0.6)), grip))
        merge_side(rot, "L", arm_reach("L", top_hand, Vector((1.0, 0.4, -0.5)), grip))
        rot["Spine"] = axis_rot("Z", -twist) @ axis_rot("X", -6)
        rot["Chest"] = axis_rot("Z", -twist * 0.4)
        rot["Head"] = axis_rot("X", -16) @ axis_rot("Z", twist * 0.6)
        for side, sign in (("L", 1), ("R", -1)):
            rot["UpperLeg." + side] = axis_rot("Y", 5 * sign) @ axis_rot("X", -4)
            rot["LowerLeg." + side] = axis_rot("X", 8)
        hips = Vector((0, 0, -0.012))
    elif mode == "talk":
        g = math.sin(4 * math.pi * t)
        right = arms_down(-1, -26 + 10 * g, -64 + 18 * math.sin(6 * math.pi * t))
        right["UpperArm"] = axis_rot("Z", 6) @ right["UpperArm"]
        right["Hand"] = axis_rot("Z", 20 * g) @ axis_rot("X", -10) @ right["Hand"]
        merge_side(rot, "R", right)
        left = arms_down(1, -8 + 4 * c, -30 + 10 * s)
        merge_side(rot, "L", left)
        rot["Head"] = axis_rot("X", 4 * math.sin(6 * math.pi * t)) @ axis_rot("Z", 7 * s)
        rot["Chest"] = axis_rot("Z", 3 * s)
    elif mode == "wave":
        w = math.sin(4 * math.pi * t)
        right = {
            "Shoulder": axis_rot("Y", -8),
            "UpperArm": axis_rot("X", -18) @ axis_rot("Y", -98),
            "LowerArm": axis_rot("Y", 62 + 22 * w),
            "Hand": axis_rot("Y", 10 * w),
        }
        merge_side(rot, "R", right)
        rot["Head"] = axis_rot("Z", -6) @ axis_rot("X", 4)
        rot["Chest"] = axis_rot("Y", 3)
    elif mode == "phone":
        # Elbow up and out at chest height, the forearm folded up so the
        # hand is at the ear.
        head = bone_plan(ANIM_KIND)["Head"][0]
        wrist = head + Vector((-0.135, -0.05, 0.02 + 0.004 * s))
        merge_side(rot, "R", arm_reach("R", wrist, Vector((-0.5, 0.1, -1.0)), Vector((0.15, 0.05, 1.0))))
        left = arms_down(1, -4 + 2 * s, -20)
        merge_side(rot, "L", left)
        rot["Head"] = axis_rot("Y", -8) @ axis_rot("Z", 12 * math.sin(math.pi * t * 2)) @ axis_rot("X", -4)
        rot["Hips"] = axis_rot("Y", 3 * s)
        hips = Vector((0.012 * s, 0, -0.004))
    elif mode == "sitread":
        rot, hips = rest_pose(t, "sit")
        for side, sign in (("L", 1), ("R", -1)):
            arms = hold_arms(sign, 16 + 1.0 * s)
            arms["LowerArm"] = axis_rot("Z", -10 * sign) @ axis_rot("X", -70)
            merge_side(rot, side, arms)
        rot["Head"] = axis_rot("X", -22) @ axis_rot("Z", 3 * math.sin(2 * math.pi * t))
        rot["Neck"] = axis_rot("X", -6)
    return rot, hips


# Crouch for Pet: thigh forward from straight down, knee bend, and where
# the hips go (back and down) so the feet stay flat under the body.
PET_THIGH = 96.0
PET_KNEE = 128.0
PET_BACK = 0.16
PET_DROP = 0.492
PET_LEAN = 22.0
PET_IN = 22.0


ANIMATIONS = [
    ("Idle", "idle", False, 72),
    ("Walk", "walk", False, 24),
    ("Run", "run", False, 19),
    ("HoldIdle", "idle", True, 72),
    ("HoldWalk", "walk", True, 24),
    ("HoldRun", "run", True, 19),
    ("Jump", "jump", False, 22),
    ("HoldJump", "jump", True, 22),
    ("Sit", "sit", False, 96),
    ("SitGround", "sitground", False, 96),
    ("Lie", "lie", False, 96),
    ("Recline", "recline", False, 96),
    ("Pet", "pet", False, 48),
    ("Push", "push", False, 24),
    ("Water", "water", False, 72),
    ("Sweep", "sweep", False, 40),
    ("Talk", "talk", False, 96),
    ("Wave", "wave", False, 24),
    ("Phone", "phone", False, 120),
    ("SitRead", "sitread", False, 96),
]
CHORES = ("water", "sweep", "talk", "wave", "phone", "sitread")


def build_animations(rig):
    global ANIM_KIND
    ANIM_KIND = "man" if rig.name.lower().startswith("man") else "woman"
    rig.animation_data_create()
    actions = []
    for name, mode, holding, frames in ANIMATIONS:
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        step = 2 if frames > 30 else 1
        for frame in list(range(0, frames, step)) + [frames]:
            if mode == "jump":
                rotations, hips = jump_pose(frame / frames, holding)
            elif mode == "pet":
                rotations, hips = pet_pose((frame % frames) / frames)
            elif mode == "push":
                rotations, hips = push_pose((frame % frames) / frames)
            elif mode in CHORES:
                rotations, hips = chore_pose((frame % frames) / frames, mode)
            elif mode in ("sit", "sitground", "lie", "recline"):
                rotations, hips = rest_pose((frame % frames) / frames, mode)
            else:
                rotations, hips = cycle_pose((frame % frames) / frames, mode, holding)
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


def export(kind, rig, body, out_dir, animations=False):
    """The character: body and skeleton only. The animations live once per
    body frame in animations/human_<frame>.glb (export_animation_set)."""
    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    rig.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(out_dir, kind + ".glb")
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True,
        export_apply=False, export_animations=animations, export_animation_mode="ACTIONS",
        export_skins=True, export_morph=False, export_materials="EXPORT", export_vertex_color="ACTIVE",
        export_cameras=False, export_lights=False, export_extras=False,
        export_force_sampling=True, export_frame_step=1,
    )
    return path


def export_animation_set(frame, out_dir):
    """Every animation for one body frame ("woman" or "man"), shared by all
    characters on that frame, the creator's included. A tiny triangle bound
    to the hips keeps the skeleton a skeleton in Godot (bones without a
    skinned mesh would import as plain nodes)."""
    clear_scene()
    rig = build_armature(frame)
    hips = rig.data.bones["Hips"].head_local
    mesh = bpy.data.meshes.new("Anchor")
    mesh.from_pydata([hips + Vector((0, 0, 0)), hips + Vector((0.001, 0, 0)), hips + Vector((0, 0.001, 0))], [], [(0, 1, 2)])
    anchor = bpy.data.objects.new("Anchor", mesh)
    bpy.context.scene.collection.objects.link(anchor)
    group = anchor.vertex_groups.new(name="Hips")
    group.add([0, 1, 2], 1.0, "REPLACE")
    anchor.parent = rig
    anchor.modifiers.new("Armature", "ARMATURE").object = rig
    build_animations(rig)
    os.makedirs(out_dir, exist_ok=True)
    return export("human_" + frame, rig, anchor, out_dir, animations=True)


# What the ready-mades' clothes are made of (fabrics.py); their materials
# are named <id>_<colour>.
READY_MADE_FABRICS = {"top": "knit", "top_dark": "rib", "bottom": "twill", "shoes": "leather",
                      "jacket": "twill", "jacket_dark": "twill", "hat": "knit", "hat_band": "rib", "scarf": "knit"}


def main():
    global fabrics
    sys.path.append(os.path.dirname(os.path.abspath(__file__)))
    import fabrics
    bpy.context.scene.render.fps = FPS
    out_dir = os.path.join(ROOT, "assets", "characters")
    blend_dir = os.path.join(ROOT, "assets", "blender", "characters")
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(blend_dir, exist_ok=True)
    results = []
    # One character per file, so each export carries only its own actions.
    only = [a for a in sys.argv[sys.argv.index("--") + 2:]] if "--" in sys.argv else []
    if not only or "animations" in only:
        for frame in ("woman", "man"):
            results.append(export_animation_set(frame, os.path.join(out_dir, "animations")))
    for char_id in CHARACTERS:
        if only and char_id not in only:
            continue
        clear_scene()
        frame = CHARACTERS[char_id]["frame"]
        body, fixed = build_character(char_id)
        add_blush(body, Vector((0, 0, 1.635)))
        rig = build_armature(frame)
        assign_weights(body, rig, frame, fixed)
        fabrics.dress(body, READY_MADE_FABRICS)
        results.append(export(char_id, rig, body, out_dir))
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(blend_dir, char_id + ".blend"))
    print("CHARACTERS_EXPORTED", results)


if __name__ == "__main__":
    main()
