"""Builds the family dog in several breeds, with a skeleton and animations,
and exports them for Godot.

Run headless:
  blender -b -P assets/blender/scripts/build_dog.py -- <project root> [preview folder] [breed ...]

Output:
  assets/characters/dogs/dog_<breed>.glb
  assets/blender/characters/dog_<breed>.blend (to open and adjust by hand)
  With a preview folder: one contact sheet per breed (<breed>_sheet.png) with
  the dog standing (side and front), walking, running, barking, sitting and
  lying down.

Breeds (BREEDS): golden, husky, dachshund, dalmatian, corgi, beagle. Every
breed is the same base dog reshaped (leg length, body length and width,
head and muzzle size, overall size) with its own ears, tail and coat
pattern, so all share the skeleton and the animations.

How it is made (same approach as build_characters.py):
  - one smooth body from a Skin modifier on a stick figure, subdivided,
    coloured by region (coat, belly, socks, saddle, spots ...);
  - a separate head with muzzle, a lower jaw that opens, nose, eyes, ears
    and a tongue; a tail; a red collar with a brass tag;
  - an armature with 23 bones; body weights come from distance to each
    bone, head, jaw, tail and collar parts are fixed to their bones.

Animations (24 fps, looping): Idle, Wag, Walk, Run, Bark, Sit, Lie, Petted.
Walk covers about 0.8 m per second at speed 1 and Run about 3.8 m (dog.gd
scales playback by speed). Bark is two quick barks with the jaw opening.

Conventions: metres, Z up, the dog faces -Y (Godot +Z), paws at z=0.
"""

import math
import os
import random
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ROOT = ARGS[0] if ARGS else os.getcwd()
PREVIEW = ARGS[1] if len(ARGS) > 1 else ""
ONLY = ARGS[2:]
FPS = 24
WALK_FRAMES = 18
RUN_FRAMES = 10

COMMON_COLOURS = {
    "nose": (0.08, 0.06, 0.05),
    "eyes": (0.10, 0.07, 0.05),
    "white": (0.98, 0.97, 0.95),
    "tongue": (0.90, 0.47, 0.52),
    "mouth": (0.25, 0.10, 0.10),
    "collar": (0.74, 0.16, 0.19),
    "tag": (0.86, 0.68, 0.30),
}

# leg: leg length, length: body length, width: body and leg thickness,
# head: head size, muzzle: muzzle length, size: everything.
BREEDS = {
    "golden": {
        "label": "Golden retriever", "leg": 1.0, "length": 1.0, "width": 1.0, "head": 1.0, "muzzle": 1.0, "size": 1.0,
        "ears": "floppy", "tail": "plume", "pattern": "golden",
        "colours": {"coat": (0.84, 0.60, 0.33), "light": (0.97, 0.88, 0.70), "ear": (0.72, 0.48, 0.25), "dark": (0.72, 0.48, 0.25)},
    },
    "husky": {
        "label": "Husky", "leg": 1.04, "length": 1.0, "width": 0.98, "head": 1.0, "muzzle": 0.95, "size": 1.04,
        "ears": "pointed", "tail": "curl", "pattern": "husky",
        "colours": {"coat": (0.40, 0.42, 0.46), "light": (0.96, 0.96, 0.95), "ear": (0.36, 0.38, 0.42), "dark": (0.22, 0.23, 0.26),
                    "eyes": (0.30, 0.55, 0.82)},
    },
    "dachshund": {
        "label": "Dachshund", "leg": 0.46, "length": 1.32, "width": 0.84, "head": 0.92, "muzzle": 1.25, "size": 0.82,
        "ears": "long", "tail": "thin", "pattern": "solid",
        "colours": {"coat": (0.56, 0.27, 0.12), "light": (0.64, 0.34, 0.17), "ear": (0.44, 0.20, 0.09), "dark": (0.40, 0.18, 0.08)},
    },
    "dalmatian": {
        "label": "Dalmatian", "leg": 1.1, "length": 1.0, "width": 0.86, "head": 0.95, "muzzle": 1.05, "size": 1.04,
        "ears": "floppy", "tail": "thin", "pattern": "spots",
        "colours": {"coat": (0.97, 0.96, 0.93), "light": (0.97, 0.96, 0.93), "ear": (0.10, 0.10, 0.11), "dark": (0.10, 0.10, 0.11)},
    },
    "corgi": {
        "label": "Corgi", "leg": 0.5, "length": 1.1, "width": 1.02, "head": 1.06, "muzzle": 0.88, "size": 0.84,
        "ears": "pointed_big", "tail": "stub", "pattern": "corgi",
        "colours": {"coat": (0.87, 0.53, 0.24), "light": (0.98, 0.95, 0.90), "ear": (0.84, 0.50, 0.22), "dark": (0.70, 0.40, 0.17)},
    },
    "beagle": {
        "label": "Beagle", "leg": 0.82, "length": 0.98, "width": 0.95, "head": 1.02, "muzzle": 0.98, "size": 0.84,
        "ears": "long", "tail": "thin", "pattern": "beagle",
        "colours": {"coat": (0.78, 0.52, 0.28), "light": (0.98, 0.96, 0.92), "ear": (0.70, 0.45, 0.23), "dark": (0.13, 0.11, 0.10)},
    },
}

BREED = BREEDS["golden"]

# Base (golden) landmarks.
HEAD_PIVOT = Vector((0, -0.375, 0.70))
TAIL_ROOT = Vector((0, 0.36, 0.50))
FRONT_ANCHOR_Y = -0.19
HIND_ANCHOR_Y = 0.25
LEG_TOP = 0.40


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


# --- Breed reshaping ------------------------------------------------------------

def drop():
    """How much lower the body sits than the base dog's (shorter legs)."""
    return (1.0 - BREED["leg"]) * LEG_TOP


def T(co, part):
    """Moves a base-dog point to this breed. part: body, fleg, hleg, head,
    muzzle, tail."""
    co = Vector(co)
    s = BREED["size"]
    if part == "body":
        p = Vector((co.x * BREED["width"], co.y * BREED["length"], co.z - drop()))
    elif part in ("fleg", "hleg"):
        anchor = FRONT_ANCHOR_Y if part == "fleg" else HIND_ANCHOR_Y
        p = Vector((co.x * BREED["width"], anchor * BREED["length"] + (co.y - anchor), co.z * BREED["leg"]))
    elif part in ("head", "muzzle"):
        rel = co - HEAD_PIVOT
        if part == "muzzle" and rel.y < -0.085:
            rel.y = -0.085 + (rel.y + 0.085) * BREED["muzzle"]
        p = T(HEAD_PIVOT, "body") / s + rel * BREED["head"]
    elif part == "tail":
        p = T(TAIL_ROOT, "body") / s + (co - TAIL_ROOT)
    else:
        raise ValueError(part)
    return p * s


def R(radius, part):
    s = BREED["size"]
    if part == "body":
        return radius * BREED["width"] * s
    if part in ("fleg", "hleg"):
        return radius * (0.45 + 0.55 * BREED["width"]) * s
    if part in ("head", "muzzle"):
        return radius * BREED["head"] * s
    return radius * s


# --- Skeleton plan --------------------------------------------------------------

BASE_NODES = {
    "tailbase": ((0, 0.40, 0.49), 0.085, "body"),
    "rump": ((0, 0.30, 0.475), 0.135, "body"),
    "back": ((0, 0.06, 0.49), 0.145, "body"),
    "chest": ((0, -0.16, 0.495), 0.16, "body"),
    "neck": ((0, -0.30, 0.63), 0.09, "body"),
    "nape": ((0, -0.375, 0.70), 0.075, "body"),
}
for _side, _sx in (("L", 1), ("R", -1)):
    BASE_NODES["fsh." + _side] = ((_sx * 0.08, -0.19, 0.40), 0.072, "fleg")
    BASE_NODES["felb." + _side] = ((_sx * 0.085, -0.19, 0.25), 0.054, "fleg")
    BASE_NODES["fwr." + _side] = ((_sx * 0.085, -0.20, 0.08), 0.042, "fleg")
    BASE_NODES["fpaw." + _side] = ((_sx * 0.085, -0.245, 0.038), 0.048, "fleg")
    BASE_NODES["hhip." + _side] = ((_sx * 0.085, 0.25, 0.40), 0.095, "hleg")
    BASE_NODES["hknee." + _side] = ((_sx * 0.09, 0.19, 0.26), 0.066, "hleg")
    BASE_NODES["hhock." + _side] = ((_sx * 0.09, 0.29, 0.13), 0.044, "hleg")
    BASE_NODES["hpaw." + _side] = ((_sx * 0.09, 0.26, 0.038), 0.048, "hleg")

TRUNK = ("tailbase", "rump", "back", "chest")


def body_plan():
    """Stick-figure nodes for this breed: name -> (position, radius), and edges."""
    nodes = {n: (tuple(T(p, part)), R(r, part)) for n, (p, r, part) in BASE_NODES.items()}
    edges = [("tailbase", "rump"), ("rump", "back"), ("back", "chest"), ("chest", "neck"), ("neck", "nape")]
    for side in ("L", "R"):
        edges += [
            ("chest", "fsh." + side), ("fsh." + side, "felb." + side),
            ("felb." + side, "fwr." + side), ("fwr." + side, "fpaw." + side),
            ("rump", "hhip." + side), ("hhip." + side, "hknee." + side),
            ("hknee." + side, "hhock." + side), ("hhock." + side, "hpaw." + side),
        ]
    return nodes, edges


def tail_points():
    """[(position, radius)] of the tail, base coordinates relative to its root."""
    kind = BREED["tail"]
    if kind == "plume":
        rel = [((0, 0, 0), 0.046), ((0, 0.09, 0.065), 0.04), ((0, 0.16, 0.14), 0.03), ((0, 0.195, 0.215), 0.016)]
    elif kind == "thin":
        rel = [((0, 0, 0), 0.032), ((0, 0.10, 0.05), 0.026), ((0, 0.19, 0.12), 0.019), ((0, 0.24, 0.20), 0.009)]
    elif kind == "curl":
        rel = [((0, 0, 0), 0.045), ((0, 0.06, 0.09), 0.043), ((0, 0.04, 0.18), 0.04), ((0, -0.04, 0.22), 0.032), ((0, -0.10, 0.19), 0.018)]
    else:  # stub
        rel = [((0, 0, 0), 0.042), ((0, 0.035, 0.03), 0.034), ((0, 0.055, 0.05), 0.014)]
    return [(T(TAIL_ROOT + Vector(p), "tail"), R(r, "tail")) for p, r in rel]


def bone_plan():
    """bone -> (head, tail, parent, thickness)."""
    nodes, _ = body_plan()
    p = lambda n: Vector(nodes[n][0])
    r = lambda n: nodes[n][1]
    tail = tail_points()
    mid = len(tail) // 2
    bones = {
        "Hips": (T((0, 0.33, 0.475), "body"), T((0, 0.06, 0.49), "body"), None, R(0.14, "body")),
        "Spine": (T((0, 0.06, 0.49), "body"), T((0, -0.20, 0.50), "body"), "Hips", R(0.16, "body")),
        "Neck": (T((0, -0.22, 0.54), "body"), T(HEAD_PIVOT, "head"), "Spine", R(0.09, "body")),
        "Head": (T(HEAD_PIVOT, "head"), T((0, -0.60, 0.70), "muzzle"), "Neck", R(0.08, "head")),
        "Jaw": (T((0, -0.43, 0.668), "head"), T((0, -0.56, 0.648), "muzzle"), "Head", R(0.03, "head")),
        "Tail1": (tail[0][0], tail[mid][0], "Hips", tail[0][1]),
        "Tail2": (tail[mid][0], tail[-1][0], "Tail1", tail[mid][1]),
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
    """One bmesh with a material key and a part name per face, and fixed
    bone weights for parts that do not use distance weights."""

    def __init__(self):
        self.bm = bmesh.new()
        self.keys = []
        self.fixed = {}
        self.face_info = []  # (material key, part name) per face, in order

    def add_bmesh(self, part, key, part_name, bone_weights=None):
        offset = len(self.bm.verts)
        mapping = {}
        for v in part.verts:
            mapping[v] = self.bm.verts.new(v.co)
        for f in part.faces:
            try:
                nf = self.bm.faces.new([mapping[v] for v in f.verts])
                nf.smooth = True
                self.face_info.append((key, part_name))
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


def pointed_ear(base, height, radius, tilt_out, tilt_back):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=12, radius1=radius, radius2=radius * 0.08, depth=height)
    # Cone axis is Z, centred: lift its base to z=0, flatten front to back.
    m = Matrix.Translation(Vector(base)) @ (Matrix.Rotation(math.radians(tilt_out), 4, "Y") @ Matrix.Rotation(math.radians(tilt_back), 4, "X")) \
        @ Matrix.Diagonal((1.0, 0.42, 1.0, 1.0)) @ Matrix.Translation(Vector((0, 0, height / 2)))
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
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
        sv.radius = (r, r * (1.08 if n in TRUNK else 1.0))
        sv.use_root = n == "rump"
    sub = obj.modifiers.new("Sub", "SUBSURF")
    # Spots need smaller faces to look round.
    sub.levels = 3 if BREED["pattern"] == "spots" else 2
    depsgraph = bpy.context.evaluated_depsgraph_get()
    result = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph))
    bm = bmesh.new()
    bm.from_mesh(result)
    bpy.data.objects.remove(obj)
    bpy.data.meshes.remove(mesh)
    bpy.data.meshes.remove(result)
    return bm


def nearest_edge(co, nodes, edges):
    best, best_d = None, 1e9
    for a, b in edges:
        d = segment_distance(co, Vector(nodes[a][0]), Vector(nodes[b][0])) / ((nodes[a][1] + nodes[b][1]) * 0.5)
        if d < best_d:
            best, best_d = (a, b), d
    return best


def body_key(co, nodes, edges):
    """Coat region of a body face for this breed's pattern."""
    pattern = BREED["pattern"]
    s = BREED["size"]
    leg_h = BREED["leg"] * s
    a, b = nearest_edge(co, nodes, edges)
    trunk = a in TRUNK and b in TRUNK
    neckish = (a, b) in (("chest", "neck"), ("neck", "nape"))
    back_z = nodes["back"][0][2]
    back_r = nodes["back"][1]
    chest_y = nodes["chest"][0][1]
    is_leg = not trunk and not neckish
    paw = co.z < 0.085 * leg_h
    if pattern == "golden":
        if paw or (trunk and co.z < back_z - 0.09 * s) or (neckish and co.y < chest_y - 0.10 * s and co.z < back_z + 0.17 * s and abs(co.x) < 0.075 * s):
            return "light"
        return "coat"
    if pattern == "husky":
        if is_leg and co.z < 0.30 * leg_h:
            return "light"
        if trunk and co.z < back_z - 0.035 * s:
            return "light"
        if neckish and co.y < chest_y - 0.06 * s and co.z < back_z + 0.2 * s:
            return "light"
        return "coat"
    if pattern == "corgi":
        if is_leg and co.z < 0.6 * LEG_TOP * leg_h:
            return "light"
        if trunk and co.z < back_z - 0.06 * s:
            return "light"
        if neckish and co.y < chest_y - 0.05 * s:
            return "light"
        return "coat"
    if pattern == "beagle":
        if is_leg and co.z < 0.55 * LEG_TOP * leg_h or paw:
            return "light"
        if trunk and co.z < back_z - 0.08 * s:
            return "light"
        if neckish and co.y < chest_y - 0.08 * s and co.z < back_z + 0.15 * s:
            return "light"
        if trunk and co.z > back_z + back_r * 0.25 and nodes["chest"][0][1] + 0.04 * s < co.y < nodes["rump"][0][1] + 0.06 * s:
            return "dark"  # black saddle
        return "coat"
    if pattern == "spots":
        return "coat"
    return "coat"  # solid


HEAD_KEYS = {
    # part -> material key per pattern (missing = "coat")
    "golden": {"muzzle": "light", "jaw": "light", "ear": "ear", "tail_tip": "light"},
    "husky": {"muzzle": "light", "jaw": "light", "cheek": "light", "brow": "light", "ear": "ear", "tail_tip": "light", "mask": "light"},
    "solid": {"ear": "ear", "jaw": "coat", "muzzle": "coat"},
    "spots": {"ear": "ear"},
    "corgi": {"muzzle": "light", "jaw": "light", "cheek": "light", "ear": "ear", "blaze": "light"},
    "beagle": {"muzzle": "light", "jaw": "light", "ear": "ear", "blaze": "light", "tail": "dark", "tail_tip": "light"},
}


def head_key(part):
    return HEAD_KEYS[BREED["pattern"]].get(part, "coat")


def build_dog():
    colours = dict(COMMON_COLOURS)
    colours.update(BREED["colours"])
    builder = Builder()
    nodes, edges = body_plan()
    body = skin_body()
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
    for f in body.faces:
        builder.bm.faces.new([vmap[v] for v in f.verts]).smooth = True
        builder.face_info.append((body_key(f.calc_center_median(), nodes, edges), "body"))
    body.free()

    head = {"Head": 1.0}
    jaw = {"Jaw": 1.0}
    H = lambda co: T(co, "head")
    M = lambda co: T(co, "muzzle")
    hr = lambda r: R(r, "head")
    hc = Vector((0, -0.405, 0.725))
    builder.add_bmesh(uv_sphere(H(hc), hr(0.105), (1.0, 1.12, 0.94), 24, 14), "coat", "skull", head)
    builder.add_bmesh(uv_sphere(H(hc + Vector((0, -0.065, -0.04))), hr(0.075), (1.05, 1.0, 0.8)), head_key("cheek"), "cheek", head)
    # Upper muzzle, dark mouth inside, lower jaw with the tongue (opens with Jaw).
    builder.add_bmesh(uv_sphere(M((0, -0.52, 0.697)), hr(0.06), (0.86, 1.3 * BREED["muzzle"], 0.6)), head_key("muzzle"), "muzzle", head)
    builder.add_bmesh(uv_sphere(M((0, -0.505, 0.668)), hr(0.04), (0.75, 1.3 * BREED["muzzle"], 0.45)), "mouth", "mouth", head)
    builder.add_bmesh(uv_sphere(M((0, -0.503, 0.657)), hr(0.047), (0.78, 1.22 * BREED["muzzle"], 0.42)), head_key("jaw"), "jaw", jaw)
    builder.add_bmesh(uv_sphere(M((0, -0.548, 0.661)), hr(0.022), (0.85, 1.2, 0.36), 12, 8), "tongue", "tongue", jaw)
    builder.add_bmesh(uv_sphere(M((0, -0.598, 0.71)), hr(0.022), (1.25, 0.9, 0.85), 14, 8), "nose", "nose", head)
    if BREED["pattern"] in ("corgi", "beagle"):
        # A white blaze up the forehead.
        builder.add_bmesh(uv_sphere(H((0, -0.475, 0.77)), hr(0.03), (0.55, 0.6, 1.4), 12, 8), head_key("blaze"), "blaze", head)
    if BREED["pattern"] == "husky":
        # White face mask around the eyes.
        for sx in (1, -1):
            builder.add_bmesh(uv_sphere(H((sx * 0.04, -0.487, 0.735)), hr(0.032), (1.0, 0.5, 0.8), 12, 8), head_key("mask"), "mask", head)
    eye_colour_key = "eyes"
    for sx in (1, -1):
        eye = H((sx * 0.047, -0.49, 0.757))
        builder.add_bmesh(uv_sphere(eye, hr(0.019), (1.0, 0.7, 1.0), 14, 8), eye_colour_key, "eye", head)
        builder.add_bmesh(uv_sphere(eye + Vector((sx * -0.004, -0.012, 0.007)) * BREED["size"], hr(0.005), (1, 0.6, 1), 8, 6), "white", "eye", head)
        builder.add_bmesh(uv_sphere(H((sx * 0.047, -0.482, 0.783)), hr(0.022), (1.1, 0.7, 0.45)), head_key("brow"), "brow", head)
        ears = BREED["ears"]
        if ears == "floppy":
            tilt = Matrix.Rotation(math.radians(-14 * sx), 3, "Y")
            builder.add_bmesh(uv_sphere(H((sx * 0.1, -0.39, 0.695)), hr(0.052), (0.3, 0.88, 1.38), 16, 10, tilt), head_key("ear"), "ear", head)
        elif ears == "long":
            tilt = Matrix.Rotation(math.radians(-8 * sx), 3, "Y")
            builder.add_bmesh(uv_sphere(H((sx * 0.105, -0.395, 0.655)), hr(0.06), (0.26, 0.85, 2.0), 16, 10, tilt), head_key("ear"), "ear", head)
        else:
            big = ears == "pointed_big"
            builder.add_bmesh(pointed_ear(H((sx * 0.058, -0.385, 0.795)), hr(0.15 if big else 0.115), hr(0.058 if big else 0.046), 20 * sx, -12),
                              head_key("ear"), "ear", head)

    # Collar around the neck, with a tag in front.
    neck_from = T((0, -0.30, 0.63), "body")
    neck_to = T(HEAD_PIVOT, "body")
    axis = (neck_to - neck_from).normalized()
    centre = neck_from.lerp(neck_to, 0.15)
    side = axis.cross(Vector((1, 0, 0))).normalized()
    ring = []
    neck_r = R(0.092, "body") * 1.0
    for k in range(20):
        a = 2 * math.pi * k / 20
        ring.append((centre + (Vector((1, 0, 0)) * math.cos(a) + side * math.sin(a)) * neck_r, R(0.013, "tail")))
    builder.add_bmesh(tube(ring, 6, False, True), "collar", "collar", {"Neck": 1.0})
    builder.add_bmesh(uv_sphere(centre + side * -(neck_r + R(0.006, "tail")) + Vector((0, 0, -0.012)), R(0.018, "tail"), (1.0, 0.35, 1.0), 12, 8),
                      "tag", "collar", {"Neck": 1.0})

    tail = tail_points()
    plan = bone_plan()

    def tail_weight(co):
        d1 = segment_distance(co, plan["Tail1"][0], plan["Tail1"][1])
        d2 = segment_distance(co, plan["Tail2"][0], plan["Tail2"][1])
        w1, w2 = 1.0 / (d1 + 0.01) ** 2, 1.0 / (d2 + 0.01) ** 2
        return {"Tail1": w1 / (w1 + w2), "Tail2": w2 / (w1 + w2)}
    builder.add_bmesh(tube(tail, 10), head_key("tail"), "tail", tail_weight)
    if BREED["tail"] in ("plume", "curl", "thin"):
        builder.add_bmesh(uv_sphere(tail[-1][0], max(tail[-1][1], R(0.012, "tail")) * 1.3, (1, 1, 1.3), 10, 6), head_key("tail_tip"), "tail_tip", {"Tail2": 1.0})

    keys = colour_spots(builder) if BREED["pattern"] == "spots" else [k for k, _ in builder.face_info]

    mats = {}
    for key in sorted(set(keys)):
        rough = 0.35 if key in ("eyes", "nose", "tongue") else 0.85
        mats[key] = make_material("dog_%s_%s" % (BREED_ID, key), colours[key], rough, 0.6 if key == "tag" else 0.0)
    order = list(mats)
    builder.bm.faces.ensure_lookup_table()
    for f, key in zip(builder.bm.faces, keys):
        f.material_index = order.index(key)
    mesh = bpy.data.meshes.new("dog_mesh")
    builder.bm.to_mesh(mesh)
    for key in order:
        mesh.materials.append(mats[key])
    obj = bpy.data.objects.new("Dog", mesh)
    bpy.context.scene.collection.objects.link(obj)
    fixed = builder.fixed
    builder.bm.free()
    return obj, fixed


def colour_spots(builder):
    """Dalmatian: black round spots on the white coat (fixed seed)."""
    rng = random.Random(7)
    builder.bm.faces.ensure_lookup_table()
    coat_faces = [f for f, (key, part) in zip(builder.bm.faces, builder.face_info) if key == "coat"]
    centres = [f.calc_center_median() for f in coat_faces]
    spots = [(centres[rng.randrange(len(centres))], rng.uniform(0.018, 0.032) * BREED["size"]) for _ in range(110)]
    keys = []
    for f, (key, part) in zip(builder.bm.faces, builder.face_info):
        if key == "coat" and part != "muzzle":
            c = f.calc_center_median()
            if any((c - p).length < r for p, r in spots):
                key = "dark"
        keys.append(key)
    return keys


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
    head_y = T(HEAD_PIVOT, "head").y + 0.015 * BREED["size"]
    for v in obj.data.vertices:
        if v.index in fixed:
            weights = fixed[v.index]
        else:
            scored = []
            for name, (head, tail, _, thick) in plan.items():
                if name in ("Tail1", "Tail2", "Jaw") or name == "Head" and v.co.y > head_y:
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
    lift = -8 if BREED["tail"] != "curl" else 0
    return {"Tail1": axis_rot("Z", amount * s) @ axis_rot("X", lift), "Tail2": axis_rot("Z", amount * 0.8 * s)}


def stand_pose(t, happy=False):
    breath = math.sin(2 * math.pi * t)
    rot = {
        "Spine": axis_rot("X", 0.8 * breath),
        "Neck": axis_rot("X", -1.5 * breath),
        "Head": axis_rot("Z", (4 if happy else 9) * math.sin(2 * math.pi * t)) @ axis_rot("Y", (6 if happy else 0) * math.sin(4 * math.pi * t)),
        # Panting: the mouth a little open.
        "Jaw": axis_rot("X", 6 + (3 if happy else 1.5) * math.sin(2 * math.pi * t * (8 if happy else 4))),
    }
    rot.update(wag(t, 34 if happy else 16, 8 if happy else 2))
    return rot, Vector((0, 0, 0.003 * breath * BREED["size"]))


def gait_pose(t, run):
    rot = {}
    s = math.sin(2 * math.pi * t)
    c = math.cos(2 * math.pi * t)
    short = BREED["leg"] < 0.7
    if run:
        # Bound: the front legs reach together, then the hind legs.
        phases = {"FrontL": 0.0, "FrontR": 0.07, "HindL": 0.5, "HindR": 0.57}
        f_amp, h_amp = (34, 32) if short else (42, 38)
    else:
        # Trot: diagonal pairs move together.
        phases = {"FrontL": 0.0, "HindR": 0.0, "FrontR": 0.5, "HindL": 0.5}
        f_amp, h_amp = (28, 26) if short else (24, 22)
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
        # The back flexes with the bound; head steady, mouth open.
        rot["Hips"] = axis_rot("X", 7 * c)
        rot["Spine"] = axis_rot("X", -10 * c)
        rot["Neck"] = axis_rot("X", 6 * c)
        rot["Head"] = axis_rot("X", -4 * c)
        rot["Jaw"] = axis_rot("X", 10 + 3 * s)
        rot.update(wag(t, 10, 1))
        hips = Vector((0, 0, (0.035 * s - 0.01) * BREED["size"] * max(BREED["leg"], 0.6)))
    else:
        rot["Hips"] = axis_rot("Y", 2.5 * s)
        rot["Spine"] = axis_rot("Y", -2.0 * s)
        rot["Head"] = axis_rot("X", 2.5 * math.cos(4 * math.pi * t))
        rot["Jaw"] = axis_rot("X", 5)
        rot.update(wag(t, 20, 1))
        hips = Vector((0, 0, 0.008 * abs(c) * BREED["size"]))
    return rot, hips


def bark_pose(t):
    """Two quick barks: head up and forward, the jaw snapping open."""
    pulse = math.exp(-((t - 0.16) / 0.07) ** 2) + math.exp(-((t - 0.52) / 0.07) ** 2)
    rot = {
        "Hips": axis_rot("X", 2 * pulse),
        "Spine": axis_rot("X", -2 * pulse),
        "Neck": axis_rot("X", -7 * pulse),
        "Head": axis_rot("X", -9 * pulse),
        "Jaw": axis_rot("X", 3 + 26 * pulse),
    }
    for side in ("L", "R"):
        rot["FrontUpper." + side] = axis_rot("X", -5 * pulse)
        rot["FrontLower." + side] = axis_rot("X", 3 * pulse)
    rot.update(wag(t, 9, 4))
    return rot, Vector((0, 0, -0.012 * pulse * BREED["size"]))


def petted_pose(t):
    """Being petted: the head pushes up into the hand and leans side to
    side, the mouth relaxes open, the tail wags fast and wide."""
    lean = math.sin(2 * math.pi * t)
    rot, hips = stand_pose(t, True)
    rot["Neck"] = axis_rot("X", -10 + 2 * lean)
    rot["Head"] = axis_rot("X", -14) @ axis_rot("Y", 10 * lean) @ axis_rot("Z", 4 * lean)
    rot["Jaw"] = axis_rot("X", 10 + 2 * math.sin(2 * math.pi * t * 6))
    rot["Spine"] = axis_rot("Y", -3 * lean)
    rot["Hips"] = axis_rot("Y", 2 * lean)
    rot.update(wag(t, 40, 10))
    return rot, hips


def _rotate_about(point, pivot, degrees):
    return axis_rot("X", degrees) @ (point - pivot) + pivot


def sit_geometry():
    """(hips tilt, hips drop) so the rump rests on the floor and the front
    paws reach it."""
    plan = bone_plan()
    pivot = plan["Hips"][0]
    nodes, _ = body_plan()
    rump = Vector(nodes["rump"][0])
    rump_r = nodes["rump"][1]
    shoulder = Vector(nodes["fsh.L"][0])
    leg = shoulder.z - nodes["fpaw.L"][0][2] + nodes["fpaw.L"][1] * 0.8
    best = None
    for tilt in range(-8, -61, -1):
        r = _rotate_about(rump, pivot, tilt)
        offset = -(r.z - rump_r - 0.008 * BREED["size"])
        s = _rotate_about(shoulder, pivot, tilt - 5)
        error = abs(s.z + offset - leg)
        if best is None or error < best[0]:
            best = (error, tilt, offset)
    return best[1], best[2]


def sit_pose(t):
    tilt, offset = sit_geometry()
    breath = math.sin(2 * math.pi * t)
    rot = {
        "Hips": axis_rot("X", tilt),
        "Spine": axis_rot("X", -5 + 0.8 * breath),
        "Neck": axis_rot("X", -tilt * 0.55 - 1.5 * breath),
        "Head": axis_rot("X", -tilt * 0.45) @ axis_rot("Y", 7 * math.sin(2 * math.pi * t)),
        "Jaw": axis_rot("X", 6 + 1.5 * math.sin(8 * math.pi * t)),
    }
    for side, sx in (("L", 1), ("R", -1)):
        rot["FrontUpper." + side] = axis_rot("X", -tilt + 5)
        rot["FrontLower." + side] = axis_rot("X", 0)
        rot["FrontPaw." + side] = axis_rot("X", -4)
        # Thigh forward along the ground, hock down, paw flat forward.
        rot["HindUpper." + side] = axis_rot("Y", -12 * sx) @ axis_rot("X", -27 - (tilt + 35))
        rot["HindLower." + side] = axis_rot("X", 89)
        rot["HindPaw." + side] = axis_rot("X", -93)
    tail = math.sin(2 * math.pi * t * 2)
    rot["Tail1"] = axis_rot("Z", 18 * tail) @ axis_rot("X", -40 if BREED["tail"] != "curl" else 0)
    rot["Tail2"] = axis_rot("Z", 12 * tail) @ axis_rot("X", -20 if BREED["tail"] != "curl" else 0)
    return rot, Vector((0, 0, offset))


def lie_pose(t):
    """Lying down, chest on the floor, front legs forward, head up."""
    nodes, _ = body_plan()
    belly = nodes["back"][0][2] - nodes["back"][1] * 1.08
    offset = -(belly - 0.012 * BREED["size"])
    breath = math.sin(2 * math.pi * t)
    rot = {
        "Hips": axis_rot("Y", 6),
        "Spine": axis_rot("X", 1.2 * breath),
        "Neck": axis_rot("X", 12),
        "Head": axis_rot("X", -10) @ axis_rot("Z", 6 * math.sin(2 * math.pi * t)),
        "Jaw": axis_rot("X", 4),
    }
    for side, sx in (("L", 1), ("R", -1)):
        rot["FrontUpper." + side] = axis_rot("X", -84)
        rot["FrontLower." + side] = axis_rot("X", 6)
        rot["FrontPaw." + side] = axis_rot("X", -6)
        rot["HindUpper." + side] = axis_rot("Y", -25 * sx) @ axis_rot("X", -70)
        rot["HindLower." + side] = axis_rot("X", 120)
        rot["HindPaw." + side] = axis_rot("X", -60)
    tail = math.sin(2 * math.pi * t)
    rot["Tail1"] = axis_rot("Z", 10 * tail) @ axis_rot("X", -38 if BREED["tail"] != "curl" else 0)
    rot["Tail2"] = axis_rot("Z", 6 * tail) @ axis_rot("X", -12 if BREED["tail"] != "curl" else 0)
    return rot, Vector((0, 0, offset))


ANIMATIONS = [
    ("Idle", "idle", 48),
    ("Wag", "wag", 24),
    ("Walk", "walk", WALK_FRAMES),
    ("Run", "run", RUN_FRAMES),
    ("Bark", "bark", 24),
    ("Sit", "sit", 48),
    ("Lie", "lie", 72),
    ("Petted", "petted", 48),
]


def pose_for(mode, t):
    return {
        "idle": lambda: stand_pose(t),
        "wag": lambda: stand_pose(t, True),
        "walk": lambda: gait_pose(t, False),
        "run": lambda: gait_pose(t, True),
        "bark": lambda: bark_pose(t),
        "sit": lambda: sit_pose(t),
        "lie": lambda: lie_pose(t),
        "petted": lambda: petted_pose(t),
    }[mode]()


def build_animations(rig):
    rig.animation_data_create()
    for name, mode, frames in ANIMATIONS:
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        step = 2 if frames > 30 else 1
        for frame in list(range(0, frames, step)) + [frames]:
            rotations, hips = pose_for(mode, (frame % frames) / frames)
            set_pose(rig, rotations, hips)
            key_pose(rig, frame)
        track = rig.animation_data.nla_tracks.new()
        track.name = name
        track.strips.new(name, 0, action)
        track.mute = True
        rig.animation_data.action = None


# --- Preview -----------------------------------------------------------------------

SHEET = [
    ("idle", 0.0, "side"), ("idle", 0.0, "front"), ("walk", 0.25, "side"), ("run", 0.0, "side"),
    ("bark", 0.16, "front"), ("sit", 0.0, "side"), ("sit", 0.0, "front"), ("lie", 0.0, "side"),
    ("petted", 0.25, "front"), ("petted", 0.25, "side"),
]


def render_sheet(rig, folder, breed_id):
    os.makedirs(folder, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "MATERIAL"
    w, h = 360, 270
    scene.render.resolution_x = w
    scene.render.resolution_y = h
    scene.render.image_settings.file_format = "PNG"
    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 1.7 * max(BREED["size"] * max(BREED["length"], 1.0), 0.9)
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    centre_z = 0.42 * BREED["size"] * (0.6 + 0.4 * BREED["leg"])
    views = {"side": ((3.0, 0.0, centre_z), (math.radians(90), 0, math.radians(90))),
             "front": ((1.1, -2.6, centre_z + 0.35), (math.radians(80), 0, math.radians(22)))}
    tiles = []
    for index, (mode, t, view) in enumerate(SHEET):
        rotations, hips = pose_for(mode, t)
        set_pose(rig, rotations, hips)
        bpy.context.view_layer.update()
        cam.location, cam.rotation_euler = views[view]
        path = os.path.join(folder, "_tile.png")
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        image = bpy.data.images.load(path)
        tiles.append(np.array(image.pixels[:]).reshape(h, w, 4))
        bpy.data.images.remove(image)
    columns = 4
    rows = (len(tiles) + columns - 1) // columns
    sheet = np.ones((rows * h, columns * w, 4))
    for index, tile in enumerate(tiles):
        row = rows - 1 - index // columns  # Blender images start at the bottom
        col = index % columns
        sheet[row * h:(row + 1) * h, col * w:(col + 1) * w] = tile
    out = bpy.data.images.new("sheet", columns * w, rows * h)
    out.pixels = sheet.ravel()
    out.filepath_raw = os.path.join(folder, breed_id + "_sheet.png")
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)
    os.remove(os.path.join(folder, "_tile.png"))
    bpy.data.objects.remove(cam)
    set_pose(rig, {})


# --- Main --------------------------------------------------------------------------

def clear_scene():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj)
    for block in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.materials, bpy.data.cameras):
        for item in list(block):
            block.remove(item)


def export(rig, body, out_dir, breed_id):
    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    rig.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(out_dir, "dog_%s.glb" % breed_id)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True,
        export_apply=False, export_animations=True, export_animation_mode="ACTIONS",
        export_skins=True, export_morph=False, export_materials="EXPORT",
        export_cameras=False, export_lights=False, export_extras=False,
        export_force_sampling=True, export_frame_step=1,
    )
    return path


BREED_ID = "golden"


def main():
    global BREED, BREED_ID
    bpy.context.scene.render.fps = FPS
    out_dir = os.path.join(ROOT, "assets", "characters", "dogs")
    blend_dir = os.path.join(ROOT, "assets", "blender", "characters")
    os.makedirs(out_dir, exist_ok=True)
    for breed_id, breed in BREEDS.items():
        if ONLY and breed_id not in ONLY:
            continue
        BREED, BREED_ID = breed, breed_id
        clear_scene()
        body, fixed = build_dog()
        rig = build_armature()
        assign_weights(body, rig, fixed)
        build_animations(rig)
        if PREVIEW:
            render_sheet(rig, PREVIEW, breed_id)
        path = export(rig, body, out_dir, breed_id)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(blend_dir, "dog_%s.blend" % breed_id))
        print("DOG_EXPORTED", breed_id, path, len(body.data.vertices))


main()
