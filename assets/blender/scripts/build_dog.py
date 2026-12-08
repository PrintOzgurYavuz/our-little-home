"""Builds the family dog (a golden, friendly medium-sized dog) with a
skeleton and animations, and exports it for Godot.

Run headless:
  blender -b -P assets/blender/scripts/build_dog.py -- <project root> [preview folder]

Output:
  assets/characters/dog.glb
  assets/blender/characters/dog.blend (to open and adjust by hand)
  With a preview folder: side-view PNGs of a few frames of every animation.

How it is made (same approach as build_characters.py):
  - one smooth body from a Skin modifier on a stick figure, subdivided,
    coloured by region (golden coat, cream belly, chest and paws);
  - a separate head with muzzle, nose, eyes, floppy ears and a tongue;
  - a tail tube, a red collar with a brass tag;
  - an armature with 22 bones; body weights come from distance to each
    bone, head, tail and collar parts are fixed to their bones.

Animations (24 fps, looping): Idle, Walk, Run, Sit, SitIdle (Sit is the
same pose, kept for clarity), Wag (standing, happy, tail wagging fast).
Walk covers WALK_STRIDE m per cycle at WALK_FRAMES; Run covers RUN_STRIDE
m per cycle at RUN_FRAMES (see dog.gd, which scales playback by speed).

Conventions: metres, Z up, the dog faces -Y (Godot +Z), paws at z=0.
"""

import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ROOT = ARGS[0] if ARGS else os.getcwd()
PREVIEW = ARGS[1] if len(ARGS) > 1 else ""
FPS = 24
WALK_FRAMES = 18
RUN_FRAMES = 10

LOOK = {
    "coat": (0.84, 0.60, 0.33),
    "coat_dark": (0.72, 0.48, 0.25),
    "cream": (0.97, 0.88, 0.70),
    "nose": (0.08, 0.06, 0.05),
    "eyes": (0.10, 0.07, 0.05),
    "white": (0.98, 0.97, 0.95),
    "tongue": (0.90, 0.47, 0.52),
    "collar": (0.74, 0.16, 0.19),
    "tag": (0.86, 0.68, 0.30),
}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def make_material(name, rgb, roughness=0.8, metallic=0.0):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*[srgb_to_linear(v) for v in rgb], 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.3
    mat.diffuse_color = (*[srgb_to_linear(v) for v in rgb], 1.0)
    return mat


# --- Skeleton plan --------------------------------------------------------------

def body_plan():
    """Stick-figure nodes: name -> (position, radius), and edges."""
    nodes = {
        "tailbase": ((0, 0.40, 0.49), 0.085),
        "rump": ((0, 0.30, 0.475), 0.135),
        "back": ((0, 0.06, 0.49), 0.145),
        "chest": ((0, -0.16, 0.495), 0.16),
        "neck": ((0, -0.30, 0.63), 0.09),
        "nape": ((0, -0.375, 0.70), 0.075),
    }
    for side, sx in (("L", 1), ("R", -1)):
        nodes["fsh." + side] = ((sx * 0.08, -0.19, 0.40), 0.072)
        nodes["felb." + side] = ((sx * 0.085, -0.19, 0.25), 0.054)
        nodes["fwr." + side] = ((sx * 0.085, -0.20, 0.08), 0.042)
        nodes["fpaw." + side] = ((sx * 0.085, -0.245, 0.038), 0.048)
        nodes["hhip." + side] = ((sx * 0.085, 0.25, 0.40), 0.095)
        nodes["hknee." + side] = ((sx * 0.09, 0.19, 0.26), 0.066)
        nodes["hhock." + side] = ((sx * 0.09, 0.29, 0.13), 0.044)
        nodes["hpaw." + side] = ((sx * 0.09, 0.26, 0.038), 0.048)
    edges = [("tailbase", "rump"), ("rump", "back"), ("back", "chest"), ("chest", "neck"), ("neck", "nape")]
    for side in ("L", "R"):
        edges += [
            ("chest", "fsh." + side), ("fsh." + side, "felb." + side),
            ("felb." + side, "fwr." + side), ("fwr." + side, "fpaw." + side),
            ("rump", "hhip." + side), ("hhip." + side, "hknee." + side),
            ("hknee." + side, "hhock." + side), ("hhock." + side, "hpaw." + side),
        ]
    return nodes, edges


TAIL = [((0, 0.36, 0.50), 0.046), ((0, 0.45, 0.565), 0.04), ((0, 0.52, 0.64), 0.03), ((0, 0.555, 0.715), 0.016)]


def bone_plan():
    """bone -> (head, tail, parent, thickness)."""
    nodes, _ = body_plan()
    p = lambda n: Vector(nodes[n][0])
    r = lambda n: nodes[n][1]
    bones = {
        "Hips": (Vector((0, 0.33, 0.475)), Vector((0, 0.06, 0.49)), None, 0.14),
        "Spine": (Vector((0, 0.06, 0.49)), Vector((0, -0.20, 0.50)), "Hips", 0.16),
        "Neck": (Vector((0, -0.22, 0.54)), Vector((0, -0.35, 0.67)), "Spine", 0.09),
        "Head": (Vector((0, -0.35, 0.67)), Vector((0, -0.60, 0.70)), "Neck", 0.08),
        "Tail1": (Vector(TAIL[0][0]), Vector(TAIL[1][0]), "Hips", 0.035),
        "Tail2": (Vector(TAIL[1][0]), Vector(TAIL[3][0]), "Tail1", 0.025),
    }
    for side in ("L", "R"):
        bones["FrontUpper." + side] = (p("fsh." + side), p("felb." + side), "Spine", r("fsh." + side))
        bones["FrontLower." + side] = (p("felb." + side), p("fwr." + side), "FrontUpper." + side, r("felb." + side))
        bones["FrontPaw." + side] = (p("fwr." + side), p("fpaw." + side), "FrontLower." + side, r("fpaw." + side))
        bones["HindUpper." + side] = (p("hhip." + side), p("hknee." + side), "Hips", r("hhip." + side))
        bones["HindLower." + side] = (p("hknee." + side), p("hhock." + side), "HindUpper." + side, r("hknee." + side))
        bones["HindPaw." + side] = (p("hhock." + side), p("hpaw." + side), "HindLower." + side, r("hpaw." + side))
    return bones


# --- Mesh helpers ------------------------------------------------------------------

class Builder:
    def __init__(self):
        self.bm = bmesh.new()
        self.materials = []
        self.fixed = {}

    def mat_index(self, mat):
        if mat not in self.materials:
            self.materials.append(mat)
        return self.materials.index(mat)

    def add_bmesh(self, part, mat, bone_weights=None):
        index = self.mat_index(mat)
        offset = len(self.bm.verts)
        mapping = {}
        for v in part.verts:
            mapping[v] = self.bm.verts.new(v.co)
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
                self.fixed[offset + i] = bone_weights(v.co) if callable(bone_weights) else bone_weights
        part.free()


def uv_sphere(center, radius, scale=(1, 1, 1), segments=20, rings=12, rotation=None):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1.0)
    m = Matrix.Diagonal((*[radius * s for s in scale], 1))
    if rotation is not None:
        m = rotation.to_4x4() @ m
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(center)) @ m, verts=bm.verts)
    return bm


def tube(points, segments=10, cap=True, closed=False):
    bm = bmesh.new()
    rings = []
    count = len(points)
    for i, (pos, rad) in enumerate(points):
        pos = Vector(pos)
        if closed:
            prev_pos = Vector(points[(i - 1) % count][0])
            next_pos = Vector(points[(i + 1) % count][0])
        else:
            prev_pos = Vector(points[max(i - 1, 0)][0])
            next_pos = Vector(points[min(i + 1, count - 1)][0])
        tangent = (next_pos - prev_pos).normalized()
        helper = Vector((0, 0, 1)) if abs(tangent.z) < 0.9 else Vector((1, 0, 0))
        side = tangent.cross(helper).normalized()
        up = side.cross(tangent).normalized()
        rings.append([bm.verts.new(pos + (side * math.cos(2 * math.pi * k / segments) + up * math.sin(2 * math.pi * k / segments)) * rad) for k in range(segments)])
    last = count if closed else count - 1
    for i in range(last):
        r0, r1 = rings[i], rings[(i + 1) % count]
        for k in range(segments):
            bm.faces.new((r0[k], r0[(k + 1) % segments], r1[(k + 1) % segments], r1[k]))
    if cap and not closed:
        for ring, pos, flip in ((rings[0], points[0][0], True), (rings[-1], points[-1][0], False)):
            centre = bm.verts.new(Vector(pos))
            for k in range(segments):
                a, b = ring[k], ring[(k + 1) % segments]
                bm.faces.new((b, a, centre) if flip else (a, b, centre))
    return bm


def segment_distance(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
    return (a + ab * t - p).length


# --- Body --------------------------------------------------------------------------

def skin_body():
    nodes, edges = body_plan()
    names = list(nodes)
    mesh = bpy.data.meshes.new("dog_skin_src")
    mesh.from_pydata([nodes[n][0] for n in names], [(names.index(a), names.index(b)) for a, b in edges], [])
    obj = bpy.data.objects.new("dog_skin_src", mesh)
    bpy.context.scene.collection.objects.link(obj)
    skin = obj.modifiers.new("Skin", "SKIN")
    skin.use_smooth_shade = True
    skin.branch_smoothing = 0.7
    for i, n in enumerate(names):
        sv = mesh.skin_vertices[0].data[i]
        r = nodes[n][1]
        # The trunk is a little taller than wide.
        sv.radius = (r, r * (1.08 if n in ("rump", "back", "chest") else 1.0))
        sv.use_root = n == "rump"
    sub = obj.modifiers.new("Sub", "SUBSURF")
    sub.levels = 2
    depsgraph = bpy.context.evaluated_depsgraph_get()
    result = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph))
    bm = bmesh.new()
    bm.from_mesh(result)
    bpy.data.objects.remove(obj)
    bpy.data.meshes.remove(mesh)
    bpy.data.meshes.remove(result)
    return bm


def nearest_edge(co):
    nodes, edges = body_plan()
    best, best_d = None, 1e9
    for a, b in edges:
        d = segment_distance(co, Vector(nodes[a][0]), Vector(nodes[b][0])) / ((nodes[a][1] + nodes[b][1]) * 0.5)
        if d < best_d:
            best, best_d = (a, b), d
    return best


def body_material(co, mats):
    if co.z < 0.085:
        return mats["cream"]  # paws
    a, b = nearest_edge(co)
    if (a, b) in (("tailbase", "rump"), ("rump", "back"), ("back", "chest")):
        # Cream belly under the trunk.
        return mats["cream"] if co.z < 0.40 else mats["coat"]
    if (a, b) in (("chest", "neck"), ("neck", "nape")):
        # Cream bib on the front of the chest and throat.
        return mats["cream"] if co.y < -0.26 and co.z < 0.66 and abs(co.x) < 0.075 else mats["coat"]
    return mats["coat"]


def build_dog():
    mats = {name: make_material("dog_" + name, rgb, 0.35 if name in ("eyes", "nose", "tongue") else 0.85,
                                0.6 if name == "tag" else 0.0)
            for name, rgb in LOOK.items()}
    builder = Builder()
    body = skin_body()
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
    for f in body.faces:
        nf = builder.bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = builder.mat_index(body_material(f.calc_center_median(), mats))
        nf.smooth = True
    body.free()

    head = {"Head": 1.0}
    hc = Vector((0, -0.405, 0.725))
    builder.add_bmesh(uv_sphere(hc, 0.105, (1.0, 1.12, 0.94), 24, 14), mats["coat"], head)
    # Cheeks fill the step between skull and muzzle.
    builder.add_bmesh(uv_sphere(hc + Vector((0, -0.065, -0.04)), 0.075, (1.05, 1.0, 0.8)), mats["coat"], head)
    builder.add_bmesh(uv_sphere(Vector((0, -0.52, 0.685)), 0.062, (0.86, 1.3, 0.74)), mats["cream"], head)
    builder.add_bmesh(uv_sphere(Vector((0, -0.598, 0.707)), 0.022, (1.25, 0.9, 0.85), 14, 8), mats["nose"], head)
    builder.add_bmesh(uv_sphere(Vector((0, -0.548, 0.636)), 0.024, (0.85, 1.25, 0.38), 12, 8), mats["tongue"], head)
    for sx in (1, -1):
        eye = Vector((sx * 0.047, -0.49, 0.757))
        builder.add_bmesh(uv_sphere(eye, 0.019, (1.0, 0.7, 1.0), 14, 8), mats["eyes"], head)
        builder.add_bmesh(uv_sphere(eye + Vector((sx * -0.004, -0.012, 0.007)), 0.005, (1, 0.6, 1), 8, 6), mats["white"], head)
        # Soft brow bump.
        builder.add_bmesh(uv_sphere(eye + Vector((0, 0.008, 0.026)), 0.022, (1.1, 0.7, 0.45)), mats["coat"], head)
        # Floppy ears hanging beside the head, tilted out a little.
        tilt = Matrix.Rotation(math.radians(-14 * sx), 3, "Y")
        builder.add_bmesh(uv_sphere(Vector((sx * 0.1, -0.39, 0.695)), 0.052, (0.3, 0.88, 1.38), 16, 10, tilt), mats["coat_dark"], head)

    # Collar around the neck, with a tag in front.
    neck_from = Vector((0, -0.30, 0.63))
    neck_to = Vector((0, -0.375, 0.70))
    axis = (neck_to - neck_from).normalized()
    centre = neck_from.lerp(neck_to, 0.15)
    side = axis.cross(Vector((1, 0, 0))).normalized()
    across = Vector((1, 0, 0))
    ring = []
    for k in range(20):
        a = 2 * math.pi * k / 20
        ring.append((centre + (across * math.cos(a) + side * math.sin(a)) * 0.092, 0.013))
    builder.add_bmesh(tube(ring, 6, False, True), mats["collar"], {"Neck": 1.0})
    tag_at = centre + side * -0.098 + Vector((0, 0, -0.012))
    builder.add_bmesh(uv_sphere(tag_at, 0.018, (1.0, 0.35, 1.0), 12, 8), mats["tag"], {"Neck": 1.0})

    def tail_weight(co):
        t = max(0.0, min(1.0, (co.y - 0.40) / 0.09))
        return {"Tail1": 1.0 - t, "Tail2": t} if t > 0 else {"Tail1": 1.0}
    builder.add_bmesh(tube(TAIL, 10), mats["coat"], tail_weight)
    # A fluffy cream tip.
    builder.add_bmesh(uv_sphere(Vector(TAIL[3][0]) + Vector((0, 0.0, -0.01)), 0.02, (1, 1, 1.4), 10, 6), mats["cream"], {"Tail2": 1.0})

    mesh = bpy.data.meshes.new("dog_mesh")
    builder.bm.to_mesh(mesh)
    for m in builder.materials:
        mesh.materials.append(m)
    obj = bpy.data.objects.new("Dog", mesh)
    bpy.context.scene.collection.objects.link(obj)
    fixed = builder.fixed
    builder.bm.free()
    return obj, fixed


# --- Rig ---------------------------------------------------------------------------

def build_armature():
    data = bpy.data.armatures.new("dog_rig")
    rig = bpy.data.objects.new("DogRig", data)
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    plan = bone_plan()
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


def assign_weights(obj, rig, fixed):
    plan = bone_plan()
    for name in plan:
        obj.vertex_groups.new(name=name)
    groups = {g.name: g for g in obj.vertex_groups}
    for v in obj.data.vertices:
        if v.index in fixed:
            weights = fixed[v.index]
        else:
            scored = []
            for name, (head, tail, _, thick) in plan.items():
                if name in ("Tail1", "Tail2") or name == "Head" and v.co.y > -0.36:
                    continue
                # Legs only take the vertices on their own side.
                if name.endswith(".L") and v.co.x < -0.02 or name.endswith(".R") and v.co.x > 0.02:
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


# --- Poses -------------------------------------------------------------------------

def axis_rot(axis, degrees):
    return Matrix.Rotation(math.radians(degrees), 3, axis)


def set_pose(rig, rotations, hips_offset=Vector((0, 0, 0))):
    """rotations: bone -> 3x3 matrix in armature axes, relative to the parent.
    About X: negative swings a downward bone forward (-Y) and lifts a forward
    bone's tip; about Z: yaw (tail wag, head turn)."""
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


def wag(t, amount, cycles):
    s = math.sin(2 * math.pi * t * cycles)
    return {"Tail1": axis_rot("Z", amount * s) @ axis_rot("X", -8), "Tail2": axis_rot("Z", amount * 0.8 * s)}


def stand_pose(t, happy=False):
    breath = math.sin(2 * math.pi * t)
    rot = {
        "Spine": axis_rot("X", 0.8 * breath),
        "Neck": axis_rot("X", -1.5 * breath),
        "Head": axis_rot("Z", (4 if happy else 9) * math.sin(2 * math.pi * t)) @ axis_rot("Y", (6 if happy else 0) * math.sin(4 * math.pi * t)),
    }
    rot.update(wag(t, 34 if happy else 16, 8 if happy else 2))
    return rot, Vector((0, 0, 0.003 * breath))


def gait_pose(t, run):
    rot = {}
    s = math.sin(2 * math.pi * t)
    c = math.cos(2 * math.pi * t)
    if run:
        # Bound: the front legs reach together, then the hind legs.
        phases = {"FrontL": 0.0, "FrontR": 0.07, "HindL": 0.5, "HindR": 0.57}
        f_amp, h_amp = 42, 38
    else:
        # Trot: diagonal pairs move together.
        phases = {"FrontL": 0.0, "HindR": 0.0, "FrontR": 0.5, "HindL": 0.5}
        f_amp, h_amp = 24, 22
    for side in ("L", "R"):
        for end in ("Front", "Hind"):
            u = (t + phases[end + side]) % 1.0
            swing = math.cos(2 * math.pi * u)  # 1 = fully forward
            lift = max(0.0, math.sin(2 * math.pi * (u - 0.5))) if u >= 0.5 else 0.0
            if end == "Front":
                rot["FrontUpper." + side] = axis_rot("X", -f_amp * swing)
                rot["FrontLower." + side] = axis_rot("X", (60 if run else 48) * lift)
                rot["FrontPaw." + side] = axis_rot("X", (40 if run else 30) * lift - 6 * swing)
            else:
                rot["HindUpper." + side] = axis_rot("X", -h_amp * swing - (4 if run else 2))
                rot["HindLower." + side] = axis_rot("X", -(30 if run else 22) * lift + 6 * swing)
                rot["HindPaw." + side] = axis_rot("X", (34 if run else 26) * lift)
    if run:
        # The back flexes with the bound; head steady, ears follow.
        rot["Hips"] = axis_rot("X", 7 * c)
        rot["Spine"] = axis_rot("X", -10 * c)
        rot["Neck"] = axis_rot("X", 6 * c)
        rot["Head"] = axis_rot("X", -4 * c)
        rot.update(wag(t, 10, 1))
        hips = Vector((0, 0, 0.035 * s - 0.01))
    else:
        rot["Hips"] = axis_rot("Y", 2.5 * s)
        rot["Spine"] = axis_rot("Y", -2.0 * s)
        rot["Head"] = axis_rot("X", 2.5 * math.cos(4 * math.pi * t))
        rot.update(wag(t, 20, 1))
        hips = Vector((0, 0, 0.008 * abs(c)))
    return rot, hips


def sit_pose(t):
    breath = math.sin(2 * math.pi * t)
    rot = {
        "Hips": axis_rot("X", -35),
        "Spine": axis_rot("X", -5 + 0.8 * breath),
        "Neck": axis_rot("X", 20 - 1.5 * breath),
        "Head": axis_rot("X", 16) @ axis_rot("Y", 7 * math.sin(2 * math.pi * t)),
    }
    for side, sx in (("L", 1), ("R", -1)):
        rot["FrontUpper." + side] = axis_rot("X", 40)
        rot["FrontLower." + side] = axis_rot("X", 0)
        rot["FrontPaw." + side] = axis_rot("X", -4)
        # Thigh forward along the ground, hock down, paw flat forward.
        rot["HindUpper." + side] = axis_rot("Y", -12 * sx) @ axis_rot("X", -27)
        rot["HindLower." + side] = axis_rot("X", 89)
        rot["HindPaw." + side] = axis_rot("X", -93)
    tail = math.sin(2 * math.pi * t * 2)
    # Tail lies on the ground and sweeps a little.
    rot["Tail1"] = axis_rot("Z", 18 * tail) @ axis_rot("X", -40)
    rot["Tail2"] = axis_rot("Z", 12 * tail) @ axis_rot("X", -20)
    return rot, Vector((0, 0, -0.33))


ANIMATIONS = [
    ("Idle", "idle", 48),
    ("Wag", "wag", 24),
    ("Walk", "walk", WALK_FRAMES),
    ("Run", "run", RUN_FRAMES),
    ("Sit", "sit", 48),
]


def pose_for(mode, t):
    if mode == "idle":
        return stand_pose(t)
    if mode == "wag":
        return stand_pose(t, True)
    if mode == "walk":
        return gait_pose(t, False)
    if mode == "run":
        return gait_pose(t, True)
    return sit_pose(t)


def build_animations(rig):
    rig.animation_data_create()
    for name, mode, frames in ANIMATIONS:
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        for frame in range(0, frames + 1):
            rotations, hips = pose_for(mode, (frame % frames) / frames)
            set_pose(rig, rotations, hips)
            key_pose(rig, frame)
        track = rig.animation_data.nla_tracks.new()
        track.name = name
        track.strips.new(name, 0, action)
        track.mute = True
        rig.animation_data.action = None


# --- Preview -----------------------------------------------------------------------

def render_previews(rig, folder):
    os.makedirs(folder, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "MATERIAL"
    scene.render.resolution_x = 480
    scene.render.resolution_y = 360
    scene.render.film_transparent = False
    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 1.6
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    views = {"side": ((2.5, 0.0, 0.42), (math.radians(90), 0, math.radians(90))),
             "front": ((0.9, -2.2, 0.75), (math.radians(80), 0, math.radians(22)))}
    for name, mode, frames in ANIMATIONS:
        for k, frame in enumerate((0, frames // 4, frames // 2, 3 * frames // 4)):
            rotations, hips = pose_for(mode, frame / frames)
            set_pose(rig, rotations, hips)
            bpy.context.view_layer.update()
            for view in (("side", "front") if k == 0 else ("side",)):
                cam.location, cam.rotation_euler = views[view]
                scene.render.filepath = os.path.join(folder, "%s_%d_%s.png" % (name, k, view))
                bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)
    set_pose(rig, {})


# --- Main --------------------------------------------------------------------------

def clear_scene():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj)
    for block in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.materials, bpy.data.cameras):
        for item in list(block):
            block.remove(item)


def export(rig, body, out_dir):
    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    rig.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(out_dir, "dog.glb")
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
    clear_scene()
    body, fixed = build_dog()
    rig = build_armature()
    assign_weights(body, rig, fixed)
    build_animations(rig)
    if PREVIEW:
        render_previews(rig, PREVIEW)
    path = export(rig, body, out_dir)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(blend_dir, "dog.blend"))
    print("DOG_EXPORTED", path, len(body.data.vertices))


main()
