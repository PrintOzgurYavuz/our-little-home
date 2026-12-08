"""Builds the two base bodies of the character creator (feminine and
masculine frames), with every hair style, beard, skirt and glasses as
separate meshes and shape keys for the face and body sliders, and exports
them for Godot.

Run headless:
  blender -b -P assets/blender/scripts/build_creator.py -- <project root> [preview folder]

Output:
  assets/characters/creator/creator_woman.glb, creator_man.glb
  assets/blender/characters/creator_woman.blend, creator_man.blend

Each file has the same skeleton as the ready-made characters
(build_characters.py); the animations come from the shared
assets/characters/animations/human_<frame>.glb. Meshes:
  Body            body, head and face; the legs have their own material
                  ("legs") so they can be skin (skirt) or trousers
  TrousersHem     jumper hem and belt, shown with trousers
  Skirt           skirt and its band, shown with a skirt
  Hair_<style>    one per style in HAIR_STYLES
  Beard_short, Beard_full, Glasses
  Jacket          an open jacket over the jumper
  Hat_beanie, Hat_cap, Scarf
  Stripes, Festive          prints on the jumper
  Turtleneck, Sweatshirt, Collar, Tie
  Coat, Vest                outer layers (the jacket is one too)
  SkirtPleated, SkirtLong   pleated skirt; long skirt and long dress
  Hat_santa, Hat_beret, Hat_sunhat, Hat_earmuffs
  Boots, Mittens
Garments that hug the torso sit at fixed offsets from the body (prints
3-9 mm, collar/tie 11 mm, jacket 16 mm, coat 20 mm, vest 24 mm) so no two
layers fight over the same surface.
Materials are named by what they colour: skin, legs (thighs), shins,
hair, eyes, eye_white, lips, cheek, top, top_dark, bottom, shoes,
glasses, lens, jacket, jacket_dark, hat, hat_band, scarf, scarf_stripe, accent, trim, gloves. The
game recolours them (scripts/player/character_look.gd).

Shape keys, two per slider (<name>_up, <name>_down), on every mesh they
touch: head_size, face_width, jaw, eye_size, eye_spacing, eye_height,
brow_tilt, nose_width, nose_size, lips, smile, ears, build. Hair meshes
also have hat_up: the hair pressed inside a hat, set while one is worn.
"""

import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ROOT = ARGS[0] if ARGS else os.getcwd()
PREVIEW = ARGS[1] if len(ARGS) > 1 else ""
sys.path.append(os.path.join(ROOT, "assets", "blender", "scripts"))
import build_characters as bc  # noqa: E402

HAIR_STYLES = ["long", "quiff", "bob", "braid", "wavy", "afro", "coily", "short", "side"]
HC = Vector((0, 0, 1.635))
GREY = {
    "skin": (0.92, 0.76, 0.64), "legs": (0.92, 0.76, 0.64), "hair": (0.25, 0.17, 0.12), "eyes": (0.14, 0.10, 0.08),
    "eye_white": (0.98, 0.97, 0.95), "lips": (0.78, 0.44, 0.44), "cheek": (0.94, 0.62, 0.58), "top": (0.55, 0.62, 0.70),
    "top_dark": (0.46, 0.53, 0.61), "bottom": (0.30, 0.32, 0.38), "shoes": (0.35, 0.25, 0.18), "glasses": (0.12, 0.10, 0.09),
    "lens": (0.80, 0.88, 0.95), "shins": (0.92, 0.76, 0.64), "jacket": (0.36, 0.42, 0.30),
    "jacket_dark": (0.20, 0.22, 0.18), "hat": (0.75, 0.25, 0.25), "hat_band": (0.92, 0.90, 0.86),
    "scarf": (0.80, 0.30, 0.28), "scarf_stripe": (0.95, 0.93, 0.88),
    "accent": (0.85, 0.85, 0.82), "trim": (0.95, 0.94, 0.90), "gloves": (0.55, 0.20, 0.22),
}
# Thigh above this height ("legs"), knee and shin below ("shins"): shorts
# colour only the thighs.
SHORTS_END = 0.6


class TagBuilder(bc.Builder):
    """A Builder that remembers a tag (which face part) per vertex."""

    def __init__(self):
        super().__init__()
        self.tag = "body"
        self.tags = []

    def add_bmesh(self, part, mat, bone_weights=None):
        count = len(part.verts)
        super().add_bmesh(part, mat, bone_weights)
        self.tags.extend([self.tag] * count)


def mats():
    return {name: bc.make_material(name, rgb, 0.4 if name in ("eyes", "lips", "lens") else 0.85) for name, rgb in GREY.items()}


def creator_body_material(co, kind, m):
    """Like bc.body_material, but legs get their own material."""
    a, b = bc.nearest_region(co, kind)
    key = a.split(".")[0] + "-" + b.split(".")[0]
    if key in ("hip-knee", "knee-ankle") and not (key in ("ankle-heel", "heel-toe") or co.z < 0.125):
        return m["legs"] if co.z > SHORTS_END else m["shins"]
    result = bc.body_material(co, kind, m, False)
    return result


def build_body(kind, m):
    """Body, head and face (no hair) in one mesh; tags per part."""
    builder = TagBuilder()
    body = bc.skin_body(kind)
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
        builder.tags.append("body")
    for f in body.faces:
        nf = builder.bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = builder.mat_index(creator_body_material(f.calc_center_median(), kind, m))
        nf.smooth = True
    body.free()
    head_bone = {"Head": 1.0}
    hc = HC
    builder.tag = "head"
    head = bc.uv_sphere(hc, 0.125, (1.0, 0.96, 1.06), 32, 18)
    for v in head.verts:
        rel = v.co - hc
        if rel.z < 0:
            k = 1.0 - min(-rel.z / 0.13, 1.0) * 0.22
            v.co.x = hc.x + rel.x * k
            v.co.y = hc.y + rel.y * (1.0 - min(-rel.z / 0.13, 1.0) * 0.08)
    builder.add_bmesh(head, m["skin"], head_bone)
    for sx in (1, -1):
        side = "L" if sx > 0 else "R"
        builder.tag = "ear." + side
        builder.add_bmesh(bc.uv_sphere(hc + Vector((sx * 0.122, 0.005, -0.005)), 0.03, (0.45, 0.8, 1.15), 12, 8), m["skin"], head_bone)
        eye_c = hc + Vector((sx * 0.046, -0.112, 0.004))
        builder.tag = "eye." + side
        builder.add_bmesh(bc.uv_sphere(eye_c, 0.024, (1.0, 0.45, 1.2), 16, 10), m["eye_white"], head_bone)
        builder.add_bmesh(bc.uv_sphere(eye_c + Vector((0, -0.007, -0.002)), 0.018, (0.95, 0.4, 1.15), 16, 10), m["eyes"], head_bone)
        builder.add_bmesh(bc.uv_sphere(eye_c + Vector((sx * -0.005, -0.0145, 0.008)), 0.0055, (1, 0.5, 1), 8, 6), m["eye_white"], head_bone)
        builder.tag = "brow." + side
        brow = bc.tube([
            (eye_c + Vector((sx * -0.022, -0.006, 0.040)), 0.0045),
            (eye_c + Vector((sx * 0.002, -0.008, 0.047)), 0.0055),
            (eye_c + Vector((sx * 0.026, -0.002, 0.042)), 0.004),
        ], 6)
        builder.add_bmesh(brow, m["hair"], head_bone)
        builder.tag = "cheek"
        builder.add_bmesh(bc.uv_sphere(hc + Vector((sx * 0.072, -0.095, -0.034)), 0.022, (1.0, 0.35, 0.6), 12, 8), m["cheek"], head_bone)
    builder.tag = "nose"
    builder.add_bmesh(bc.uv_sphere(hc + Vector((0, -0.128, -0.028)), 0.014, (1.0, 0.8, 0.9), 12, 8), m["skin"], head_bone)
    builder.tag = "mouth"
    smile = []
    for i in range(7):
        t = (i / 6.0) * 2 - 1
        smile.append((hc + Vector((t * 0.022, -0.1235 + abs(t) * 0.004, -0.063 + t * t * 0.007)), 0.0035))
    builder.add_bmesh(bc.tube(smile, 6), m["lips"], head_bone)
    return builder


def jacket(kind, m):
    """A zipped jacket: the body's jumper area grown outwards a little,
    a little longer at the hem, with a darker zip line and cuffs."""
    builder = TagBuilder()
    builder.tag = "jacket"
    body = bc.skin_body(kind)
    keep = set()
    for f in body.faces:
        c = f.calc_center_median()
        mat = creator_body_material(c, kind, m)
        if mat in (m["top"], m["top_dark"]) and c.z < 1.445:
            keep.add(f)
    bmesh.ops.delete(body, geom=[f for f in body.faces if f not in keep], context="FACES_ONLY")
    bmesh.ops.delete(body, geom=[v for v in body.verts if not v.link_faces], context="VERTS")
    body.normal_update()
    for v in body.verts:
        v.co += v.normal * 0.016
    for f in body.faces:
        c = f.calc_center_median()
        dark = abs(c.x) < 0.012 and c.y < 0 and c.z < 1.38
        f.material_index = builder.mat_index(m["jacket_dark"] if dark else m["jacket"])
        f.smooth = True
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
        builder.tags.append("jacket")
    for f in body.faces:
        nf = builder.bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = f.material_index
        nf.smooth = True
    body.free()
    # A turned-down collar.
    collar = []
    for k in range(17):
        a = 2 * math.pi * k / 16
        collar.append((Vector((math.sin(a) * 0.082, math.cos(a) * 0.07 + 0.005, 1.395 - 0.012 * math.cos(a))), 0.016))
    builder.add_bmesh(_ring(collar[:-1]), m["jacket"], {"Chest": 0.7, "Neck": 0.3})
    return builder


def beanie(m):
    """A knitted hat over the hair, a folded band and a pompom."""
    head_bone = {"Head": 1.0}
    builder = TagBuilder()
    builder.tag = "hat"
    cap = bc.uv_sphere(HC + Vector((0, 0.008, 0.02)), 0.15, (1.06, 1.06, 1.08), 32, 18)
    bc.cut_below_plane(cap, HC + Vector((0, -0.1, 0.05)), Vector((0, 0.42, 1)).normalized())
    builder.add_bmesh(cap, m["hat"], head_bone)
    band = []
    for k in range(32):
        a = 2 * math.pi * k / 32
        # Along the cut edge of the cap (the plane above), as wide as the
        # cap is at that height.
        y = math.cos(a) * 0.15 + 0.008
        z = 0.05 - 0.42 * (y + 0.1) + 0.01
        k = math.sqrt(max(0.0, 1.0 - ((z - 0.02) / (0.15 * 1.08)) ** 2))
        band.append((HC + Vector((math.sin(a) * 0.159 * k + math.sin(a) * 0.006, math.cos(a) * 0.159 * k + 0.008, z)), 0.02))
    builder.add_bmesh(_ring(band), m["hat_band"], head_bone)
    builder.add_bmesh(bc.uv_sphere(HC + Vector((0, 0.02, 0.192)), 0.04, (1, 1, 0.9), 14, 10), m["hat_band"], head_bone)
    return builder


def cap(m):
    """A baseball cap: a low dome and a brim at the front."""
    head_bone = {"Head": 1.0}
    builder = TagBuilder()
    builder.tag = "hat"
    # Big enough to sit over every hair style's cap.
    dome = bc.uv_sphere(HC + Vector((0, 0.008, 0.022)), 0.158, (1.06, 1.1, 1.0), 32, 18)
    bc.cut_below_plane(dome, HC + Vector((0, 0, 0.05)), Vector((0, 0.12, 1)).normalized())
    builder.add_bmesh(dome, m["hat"], head_bone)
    brim = bc.uv_sphere(HC + Vector((0, -0.17, 0.058)), 1.0, (0.125, 0.105, 0.012), 20, 8)
    builder.add_bmesh(brim, m["hat"], head_bone)
    builder.add_bmesh(bc.uv_sphere(HC + Vector((0, 0.01, 0.18)), 0.014, (1, 1, 0.6), 8, 6), m["hat_band"], head_bone)
    return builder


def scarf(m):
    """A thick scarf round the neck with one end hanging at the front."""
    builder = TagBuilder()
    builder.tag = "scarf"
    neck = {"Neck": 0.5, "Chest": 0.5}
    for level, (z, r) in enumerate(((1.405, 0.088), (1.44, 0.08))):
        ring = []
        for k in range(24):
            a = 2 * math.pi * k / 24
            ring.append((Vector((math.sin(a) * r, math.cos(a) * r * 0.92 + 0.01, z - 0.012 * math.cos(a))), 0.028))
        builder.add_bmesh(_ring(ring), m["scarf"], neck)
    end = bc.tube([(Vector((0.045, -0.085, 1.40)), 0.03), (Vector((0.06, -0.13, 1.30)), 0.029),
                   (Vector((0.066, -0.142, 1.18)), 0.028), (Vector((0.068, -0.145, 1.10)), 0.027)], 8)
    for v in end.verts:
        v.co.y = -0.13 + (v.co.y + 0.13) * 0.45 if v.co.z < 1.36 else v.co.y
    builder.add_bmesh(end, m["scarf"], {"Chest": 1.0})
    for z in (1.16, 1.13):
        builder.add_bmesh(bc.tube([(Vector((0.038, -0.142, z)), 0.006), (Vector((0.098, -0.142, z)), 0.006)], 6), m["scarf_stripe"], {"Chest": 1.0})
    return builder



# --- Wardrobe garments ----------------------------------------------------------------
# Everything worn over the body sits a little further out than what it can be
# worn over, so two layers never share a surface (no flicker, no poking
# through): body 0, prints and pockets +0.005..0.009, tie and collar +0.01,
# jacket 0.016, coat 0.02, vest 0.024.

FRONT = 0.0


class Torso:
    """Rays from the body's middle line to its surface (rest pose)."""

    def __init__(self, kind):
        self.bm = bc.skin_body(kind)
        self.bm.normal_update()
        self.tree = BVHTree.FromBMesh(self.bm)

    def hit(self, z, angle, y=0.0):
        """Surface point and outward normal at height z, angle 0 = front (-Y),
        positive towards +X."""
        direction = Vector((math.sin(angle), -math.cos(angle), 0.0))
        location, normal, _, _ = self.tree.ray_cast(Vector((0.0, y, z)), direction)
        if location is None:
            return Vector((0.0, y, z)) + direction * 0.1, direction
        if normal.dot(direction) < 0:
            normal = -normal
        return location, normal

    def free(self):
        self.bm.free()


def surface_band(torso, z0, z1, offset, a0=-math.pi, a1=math.pi, segments=40, rows=2):
    """A strip lying on the torso between heights z0 and z1, from angle a0
    to a1 (a full ring when the span is 2 pi), `offset` out from the skin."""
    bm = bmesh.new()
    closed = abs((a1 - a0) - 2 * math.pi) < 1e-6
    count = segments if closed else segments + 1
    grid = []
    for r in range(rows + 1):
        z = z0 + (z1 - z0) * r / rows
        row = []
        for k in range(count):
            a = a0 + (a1 - a0) * k / segments
            p, n = torso.hit(z, a)
            row.append(bm.verts.new(p + n * offset))
        grid.append(row)
    for r in range(rows):
        for k in range(segments):
            k1 = (k + 1) % count if closed else k + 1
            bm.faces.new((grid[r][k], grid[r][k1], grid[r + 1][k1], grid[r + 1][k]))
    # Edges facing out: the strip is seen from outside.
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        c = f.calc_center_median()
        if f.normal.dot(Vector((c.x, c.y, 0.0))) < 0:
            f.normal_flip()
    return bm


def overlay(kind, m, offset, keep, material):
    """The body's faces that `keep(centre, region_key)` accepts, pushed out
    along their normals: jackets, coats, vests."""
    builder = TagBuilder()
    builder.tag = "jacket"
    body = bc.skin_body(kind)
    chosen = set()
    for f in body.faces:
        c = f.calc_center_median()
        a, b = bc.nearest_region(c, kind)
        if keep(c, a.split(".")[0] + "-" + b.split(".")[0], creator_body_material(c, kind, m)):
            chosen.add(f)
    bmesh.ops.delete(body, geom=[f for f in body.faces if f not in chosen], context="FACES_ONLY")
    bmesh.ops.delete(body, geom=[v for v in body.verts if not v.link_faces], context="VERTS")
    body.normal_update()
    for v in body.verts:
        v.co += v.normal * offset
    vmap = {}
    for v in body.verts:
        vmap[v] = builder.bm.verts.new(v.co)
        builder.tags.append("jacket")
    for f in body.faces:
        nf = builder.bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = builder.mat_index(material(f.calc_center_median()))
        nf.smooth = True
    body.free()
    return builder


ARMS = ("shoulder-elbow", "elbow-wrist", "wrist-handmid", "handmid-handtip")


def _knobs(builder, torso, points, offset, radius, mat):
    for z, a in points:
        p, n = torso.hit(z, a)
        builder.add_bmesh(bc.uv_sphere(p + n * offset, radius, (1, 1, 1), 8, 6), mat)


def stripes(kind, m):
    """Knitted stripes round the jumper's body."""
    builder = TagBuilder()
    builder.tag = "jacket"
    torso = Torso(kind)
    for z in (1.04, 1.12, 1.20, 1.28):
        builder.add_bmesh(surface_band(torso, z - 0.017, z + 0.017, 0.005), m["accent"])
    torso.free()
    return builder


def festive(kind, m):
    """A Christmas jumper: a wide coloured band across the chest with a row
    of white snow dots and thin white lines above and below."""
    builder = TagBuilder()
    builder.tag = "jacket"
    torso = Torso(kind)
    builder.add_bmesh(surface_band(torso, 1.165, 1.285, 0.005, rows=3), m["accent"])
    for z in (1.15, 1.30):
        builder.add_bmesh(surface_band(torso, z - 0.006, z + 0.006, 0.0062, rows=1), m["trim"])
    # Small enough to stay under a jacket (0.016 out).
    _knobs(builder, torso, [(1.225, 2 * math.pi * k / 18) for k in range(18)], 0.006, 0.008, m["trim"])
    _knobs(builder, torso, [(1.09, 2 * math.pi * (k + 0.5) / 12) for k in range(12)], 0.003, 0.008, m["accent"])
    torso.free()
    return builder


def turtleneck(m):
    """A rolled collar up the neck."""
    builder = TagBuilder()
    builder.tag = "scarf"
    neck = {"Neck": 0.6, "Chest": 0.4}
    for z, r, t in ((1.415, 0.07, 0.024), (1.448, 0.064, 0.022), (1.478, 0.06, 0.02)):
        ring = []
        for k in range(24):
            a = 2 * math.pi * k / 24
            ring.append((Vector((math.sin(a) * r, math.cos(a) * r * 0.95 + 0.004, z - 0.006 * math.cos(a))), t))
        builder.add_bmesh(_ring(ring), m["top"], neck)
    return builder


def sweatshirt(kind, m):
    """A sweatshirt's front pocket, ribbed hem, round neck and drawstrings."""
    builder = TagBuilder()
    builder.tag = "jacket"
    torso = Torso(kind)
    builder.add_bmesh(surface_band(torso, 1.02, 1.13, 0.008, -0.62, 0.62, 16, 2), m["top_dark"])
    builder.add_bmesh(surface_band(torso, 0.985, 1.02, 0.006), m["top_dark"])
    ring = []
    for k in range(20):
        a = 2 * math.pi * k / 20
        ring.append((Vector((math.sin(a) * 0.075, math.cos(a) * 0.066 + 0.004, 1.415 - 0.01 * math.cos(a))), 0.013))
    builder.add_bmesh(_ring(ring), m["top_dark"], {"Neck": 0.3, "Chest": 0.7})
    for sx in (-1, 1):
        top, n = torso.hit(1.385, sx * 0.25)
        bottom, n2 = torso.hit(1.27, sx * 0.22)
        builder.add_bmesh(bc.tube([(top + n * 0.012, 0.0045), (bottom + n2 * 0.012, 0.0045)], 6), m["trim"], {"Chest": 1.0})
    torso.free()
    return builder


def shirt_collar(kind, m):
    """A shirt's pointed collar and a row of small buttons."""
    builder = TagBuilder()
    builder.tag = "scarf"
    torso = Torso(kind)
    neck = {"Neck": 0.4, "Chest": 0.6}
    ring = []
    for k in range(20):
        a = 2 * math.pi * k / 20
        ring.append((Vector((math.sin(a) * 0.066, math.cos(a) * 0.06 + 0.006, 1.432 - 0.012 * math.cos(a))), 0.011))
    builder.add_bmesh(_ring(ring), m["top"], neck)
    for sx in (-1, 1):
        flap = bc.uv_sphere(Vector((sx * 0.034, -0.072, 1.402)), 1.0, (0.034, 0.01, 0.026), 10, 6)
        bmesh.ops.rotate(flap, cent=Vector((sx * 0.034, -0.072, 1.402)),
                         matrix=Matrix.Rotation(math.radians(-sx * 30), 3, "Y") @ Matrix.Rotation(math.radians(-18), 3, "X"), verts=flap.verts)
        builder.add_bmesh(flap, m["top"], neck)
    _knobs(builder, torso, [(z, 0.0) for z in (1.33, 1.25, 1.17, 1.09)], 0.006, 0.007, m["trim"])
    torso.free()
    return builder


def tie(kind, m):
    """A tie down the front, from a knot under the collar."""
    builder = TagBuilder()
    builder.tag = "jacket"
    torso = Torso(kind)
    bm = bmesh.new()
    rows = []
    steps = 10
    for i in range(steps + 1):
        z = 1.385 - (1.385 - 1.04) * i / steps
        width = 0.03 + 0.04 * i / steps
        p, n = torso.hit(z, 0.0)
        side = Vector((1, 0, 0))
        tip = 0.02 if i == steps else 0.0
        rows.append([bm.verts.new(p + n * 0.011 - side * width / 2), bm.verts.new(p + n * 0.011 + Vector((0, 0, -tip))),
                     bm.verts.new(p + n * 0.011 + side * width / 2)])
    for i in range(steps):
        for k in range(2):
            bm.faces.new((rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]))
    for f in bm.faces:
        if f.normal.y > 0:
            f.normal_flip()
    builder.add_bmesh(bm, m["accent"], {"Chest": 1.0})
    knot_p, knot_n = torso.hit(1.392, 0.0)
    builder.add_bmesh(bc.uv_sphere(knot_p + knot_n * 0.016, 0.018, (1.0, 0.7, 1.0), 10, 6), m["accent"], {"Chest": 1.0})
    torso.free()
    return builder


def coat(kind, m):
    """A long buttoned coat: the jumper area grown out, closed skirt to the
    knee, a belt and big buttons."""
    builder = overlay(kind, m, 0.02,
                      lambda c, key, mat: mat in (m["top"], m["top_dark"]) and c.z < 1.445,
                      lambda c: m["jacket"])
    lower, rings = bc.cone((0, 0, 0.47), 0.29, 0.168, 0.56, 0.8, 32, 6)

    def weights(co):
        t = max(0.0, min(1.0, (1.0 - co.z) / 0.5))
        side = "L" if co.x > 0 else "R"
        leg = t * 0.55 * min(abs(co.x) / 0.12, 1.0)
        return {"Hips": 1.0 - leg, "UpperLeg." + side: leg}
    builder.tag = "skirt"
    builder.add_bmesh(lower, m["jacket"], weights)
    builder.tag = "jacket"
    torso = Torso(kind)
    builder.add_bmesh(surface_band(torso, 1.045, 1.075, 0.028), m["jacket_dark"])
    _knobs(builder, torso, [(z, 0.0) for z in (1.32, 1.22, 1.13)], 0.028, 0.011, m["jacket_dark"])
    for z in (0.92, 0.8):
        r = 0.168 + (0.29 - 0.168) * (1.03 - z) / 0.56
        builder.add_bmesh(bc.uv_sphere(Vector((0, -r * 0.8 - 0.006, z)), 0.011, (1, 1, 1), 8, 6), m["jacket_dark"], {"Hips": 1.0})
    collar = []
    for k in range(17):
        a = 2 * math.pi * k / 16
        collar.append((Vector((math.sin(a) * 0.086, math.cos(a) * 0.074 + 0.005, 1.4 - 0.012 * math.cos(a))), 0.018))
    builder.add_bmesh(_ring(collar[:-1]), m["jacket"], {"Chest": 0.7, "Neck": 0.3})
    torso.free()
    return builder


def vest(kind, m):
    """A padded sleeveless vest with quilted lines, open down the front."""
    shoulder = 0.12 if kind == "woman" else 0.14

    def keep(c, key, mat):
        if mat not in (m["top"], m["top_dark"]) or c.z > 1.43 or key in ARMS:
            return False
        if abs(c.x) > shoulder and c.z > 1.3:
            return False
        return not (abs(c.x) < 0.035 and c.y < 0)
    builder = overlay(kind, m, 0.024, keep, lambda c: m["jacket"])
    torso = Torso(kind)
    for z in (1.1, 1.2, 1.3):
        # Back and sides only, the front stays open.
        builder.add_bmesh(surface_band(torso, z - 0.005, z + 0.005, 0.03, 0.42, 2 * math.pi - 0.42, 30, 1), m["jacket_dark"])
    torso.free()
    return builder


def pleated_skirt(builder, m):
    bm, rings = bc.cone((0, 0, 0.55), 0.262, 0.142, 0.46, 0.78, 32, 6)
    for ring_index, ring in enumerate(rings[:-1]):
        for k, v in enumerate(ring):
            if k % 2:
                f = 1.0 + 0.05 * (1.0 - ring_index / 6)
                v.co.x *= f
                v.co.y *= f
    builder.add_bmesh(bm, m["bottom"], _skirt_weights(0.45))
    band, _ = bc.cone((0, 0, 0.975), 0.15, 0.142, 0.06, 0.76, 28, 2)
    builder.add_bmesh(band, m["top_dark"], {"Hips": 1.0})


def long_skirt(builder, m):
    bm, rings = bc.cone((0, 0, 0.13), 0.29, 0.142, 0.87, 0.78, 32, 10)
    for k, v in enumerate(rings[0]):
        v.co.z += math.sin(k * 2 * math.pi / len(rings[0]) * 6) * 0.008
    builder.add_bmesh(bm, m["bottom"], _skirt_weights(0.87))
    band, _ = bc.cone((0, 0, 0.975), 0.15, 0.142, 0.06, 0.76, 28, 2)
    builder.add_bmesh(band, m["top_dark"], {"Hips": 1.0})


def _skirt_weights(length):
    def weights(co):
        t = max(0.0, min(1.0, (1.0 - co.z) / length))
        side = "L" if co.x > 0 else "R"
        leg = t * 0.55 * min(abs(co.x) / 0.12, 1.0)
        return {"Hips": 1.0 - leg, "UpperLeg." + side: leg}
    return weights


def santa_hat(m):
    """A red Santa hat: the beanie's cap, a cone flopping to one side, a fur
    band and a pompom."""
    head_bone = {"Head": 1.0}
    builder = TagBuilder()
    builder.tag = "hat"
    cap = bc.uv_sphere(HC + Vector((0, 0.008, 0.02)), 0.15, (1.06, 1.06, 1.08), 32, 18)
    bc.cut_below_plane(cap, HC + Vector((0, -0.1, 0.05)), Vector((0, 0.42, 1)).normalized())
    builder.add_bmesh(cap, m["hat"], head_bone)
    builder.add_bmesh(bc.tube([(HC + Vector((0, 0.02, 0.12)), 0.115), (HC + Vector((0.04, 0.04, 0.21)), 0.08),
                               (HC + Vector((0.11, 0.07, 0.26)), 0.045), (HC + Vector((0.19, 0.09, 0.22)), 0.018)], 14),
                      m["hat"], head_bone)
    builder.add_bmesh(_beanie_band(0.026), m["hat_band"], head_bone)
    builder.add_bmesh(bc.uv_sphere(HC + Vector((0.205, 0.095, 0.2)), 0.035, (1, 1, 1), 12, 8), m["hat_band"], head_bone)
    return builder


def _beanie_band(thickness):
    band = []
    for k in range(32):
        a = 2 * math.pi * k / 32
        y = math.cos(a) * 0.15 + 0.008
        z = 0.05 - 0.42 * (y + 0.1) + 0.01
        f = math.sqrt(max(0.0, 1.0 - ((z - 0.02) / (0.15 * 1.08)) ** 2))
        band.append((HC + Vector((math.sin(a) * 0.159 * f + math.sin(a) * 0.006, math.cos(a) * 0.159 * f + 0.008, z)), thickness))
    return _ring(band)


def beret(m):
    """A soft beret tilted to one side, with a little stalk."""
    head_bone = {"Head": 1.0}
    builder = TagBuilder()
    builder.tag = "hat"
    centre = HC + Vector((0.022, 0.012, 0.105))
    top = bc.uv_sphere(centre, 0.17, (1.05, 1.0, 0.45), 32, 14)
    bmesh.ops.rotate(top, cent=centre, matrix=Matrix.Rotation(math.radians(-9), 3, "Y"), verts=top.verts)
    builder.add_bmesh(top, m["hat"], head_bone)
    builder.add_bmesh(bc.tube([(centre + Vector((-0.012, 0, 0.07)), 0.007), (centre + Vector((-0.012, 0, 0.095)), 0.005)], 6),
                      m["hat"], head_bone)
    return builder


def annulus(centre, r_in, r_out, thickness, segments=40):
    bm = bmesh.new()
    rings = []
    for r, dz in ((r_in, thickness / 2), (r_out, thickness / 2), (r_out, -thickness / 2), (r_in, -thickness / 2)):
        rings.append([bm.verts.new(centre + Vector((math.cos(2 * math.pi * k / segments) * r,
                                                    math.sin(2 * math.pi * k / segments) * r, dz)))
                      for k in range(segments)])
    for i in range(4):
        r0, r1 = rings[i], rings[(i + 1) % 4]
        for k in range(segments):
            bm.faces.new((r0[k], r0[(k + 1) % segments], r1[(k + 1) % segments], r1[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def sun_hat(m):
    """A straw-coloured sun hat: round crown, wide soft brim, ribbon."""
    head_bone = {"Head": 1.0}
    builder = TagBuilder()
    builder.tag = "hat"
    crown = bc.uv_sphere(HC + Vector((0, 0.008, 0.03)), 0.16, (1.04, 1.06, 0.95), 32, 18)
    bc.cut_below_plane(crown, HC + Vector((0, 0, 0.026)), Vector((0, 0, 1)))
    builder.add_bmesh(crown, m["hat"], head_bone)
    # The brim starts inside the crown, so no gap shows between them.
    brim = annulus(HC + Vector((0, 0.008, 0.032)), 0.14, 0.29, 0.008)
    for v in brim.verts:
        r = math.hypot(v.co.x, v.co.y - 0.008)
        v.co.z -= max(0.0, r - 0.2) * 0.25
    builder.add_bmesh(brim, m["hat"], head_bone)
    ribbon = []
    for k in range(32):
        a = 2 * math.pi * k / 32
        ribbon.append((HC + Vector((math.sin(a) * 0.164, math.cos(a) * 0.168 + 0.008, 0.052)), 0.013))
    builder.add_bmesh(_ring(ribbon), m["hat_band"], head_bone)
    return builder


def earmuffs(m):
    """Fluffy earmuffs on a band over the head."""
    head_bone = {"Head": 1.0}
    builder = TagBuilder()
    builder.tag = "hat"
    arc = []
    for k in range(17):
        a = math.pi * k / 16
        arc.append((HAT_CENTRE + Vector((math.cos(a) * 0.158, 0.0, math.sin(a) * 0.158 - 0.01)), 0.011))
    builder.add_bmesh(bc.tube(arc, 8), m["hat_band"], head_bone)
    for sx in (1, -1):
        builder.add_bmesh(bc.uv_sphere(HC + Vector((sx * 0.158, 0.008, -0.005)), 0.05, (0.6, 1.0, 1.05), 14, 10), m["hat"], head_bone)
    return builder


def boots(kind, m):
    """Boot shafts up the shins, with a turned-down cuff."""
    builder = TagBuilder()
    builder.tag = "jacket"
    nodes, _ = bc.body_plan(kind)
    for side in ("L", "R"):
        ankle, ra = Vector(nodes["ankle." + side][0]), nodes["ankle." + side][1][0]
        knee, rk = Vector(nodes["knee." + side][0]), nodes["knee." + side][1][0]

        def at(z):
            t = (z - ankle.z) / (knee.z - ankle.z)
            return ankle.lerp(knee, t), ra + (rk - ra) * t
        points = []
        for z in (0.07, 0.12, 0.2, 0.28, 0.33):
            c, r = at(z)
            points.append((Vector((c.x, c.y + 0.004, z)), r + 0.016))
        builder.add_bmesh(bc.tube(points, 16), m["shoes"])
        c, r = at(0.335)
        builder.add_bmesh(bc.tube([(Vector((c.x, c.y + 0.004, 0.315)), r + 0.024), (Vector((c.x, c.y + 0.004, 0.355)), r + 0.024)], 16),
                          m["trim"])
    return builder


def mittens(kind, m):
    """Knitted mittens over the hands, with cuffs."""
    builder = TagBuilder()
    builder.tag = "jacket"
    nodes, _ = bc.body_plan(kind)
    for side in ("L", "R"):
        wrist = Vector(nodes["wrist." + side][0])
        mid = Vector(nodes["handmid." + side][0])
        tip = Vector(nodes["handtip." + side][0])
        r = nodes["handmid." + side][1][0]
        builder.add_bmesh(bc.tube([(wrist.lerp(mid, -0.3), r * 0.95), (mid, r * 1.3), (tip, r * 1.05)], 12),
                          m["gloves"], {"Hand." + side: 1.0})
        builder.add_bmesh(bc.tube([(wrist.lerp(mid, -0.55), r * 1.15), (wrist.lerp(mid, -0.2), r * 1.15)], 12),
                          m["trim"], {"Hand." + side: 0.5, "LowerArm." + side: 0.5})
    return builder


def build_part(fn, tag):
    builder = TagBuilder()
    builder.tag = tag
    fn(builder)
    return builder


def glasses(builder, m):
    head_bone = {"Head": 1.0}
    hc = HC
    for sx in (1, -1):
        centre = hc + Vector((sx * 0.047, -0.131, 0.006))
        ring = []
        for k in range(16):
            a = 2 * math.pi * k / 16
            ring.append((centre + Vector((math.cos(a) * 0.033, 0, math.sin(a) * 0.027)), 0.0035))
        builder.add_bmesh(_ring(ring), m["glasses"], head_bone)
        lens = bc.uv_sphere(centre + Vector((0, 0.002, 0)), 0.03, (1.0, 0.08, 0.85), 16, 6)
        builder.add_bmesh(lens, m["lens"], head_bone)
        # Arm back to the ear.
        builder.add_bmesh(bc.tube([(centre + Vector((sx * 0.032, 0.002, 0.004)), 0.003),
                                   (hc + Vector((sx * 0.124, -0.04, 0.012)), 0.003),
                                   (hc + Vector((sx * 0.126, 0.012, -0.004)), 0.003)], 6), m["glasses"], head_bone)
    builder.add_bmesh(bc.tube([(hc + Vector((0.016, -0.133, 0.012)), 0.003), (hc + Vector((0, -0.136, 0.016)), 0.003),
                               (hc + Vector((-0.016, -0.133, 0.012)), 0.003)], 6), m["glasses"], head_bone)


def _ring(points):
    """A closed tube through points (bc.tube is open)."""
    bm = bmesh.new()
    segments = 6
    count = len(points)
    rings = []
    for i, (pos, rad) in enumerate(points):
        prev_pos = Vector(points[(i - 1) % count][0])
        next_pos = Vector(points[(i + 1) % count][0])
        tangent = (next_pos - prev_pos).normalized()
        helper = Vector((0, 0, 1)) if abs(tangent.z) < 0.9 else Vector((1, 0, 0))
        side = tangent.cross(helper).normalized()
        up = side.cross(tangent).normalized()
        rings.append([bm.verts.new(Vector(pos) + (side * math.cos(2 * math.pi * k / segments) + up * math.sin(2 * math.pi * k / segments)) * rad)
                      for k in range(segments)])
    for i in range(count):
        r0, r1 = rings[i], rings[(i + 1) % count]
        for k in range(segments):
            bm.faces.new((r0[k], r0[(k + 1) % segments], r1[(k + 1) % segments], r1[k]))
    return bm


# --- Shape keys -------------------------------------------------------------------

HEADISH = ("head", "ear.L", "ear.R", "eye.L", "eye.R", "brow.L", "brow.R", "cheek", "nose", "mouth", "hair", "beard", "glasses", "hat")
# Hair under a hat: everything above the hat's rim is pressed inside it.
HAT_CENTRE = HC + Vector((0, 0.008, 0.02))
HAT_INSIDE = 0.142
EYE_C = {"L": HC + Vector((0.046, -0.112, 0.004)), "R": HC + Vector((-0.046, -0.112, 0.004))}
EAR_C = {"L": HC + Vector((0.122, 0.005, -0.005)), "R": HC + Vector((-0.122, 0.005, -0.005))}
NOSE_C = HC + Vector((0, -0.128, -0.028))
MOUTH_C = HC + Vector((0, -0.122, -0.06))


def head_weight(co, tag):
    """1 on the head, fading out down long hair and the neck."""
    if tag not in HEADISH:
        return 0.0
    return max(0.0, min(1.0, (co.z - 1.43) / 0.08))


def morph(name, sign, co, tag, bones):
    """Where a vertex goes at full weight of <name>_up (sign 1) or _down (-1)."""
    co = Vector(co)
    if name == "hat":
        if tag != "hair" or sign < 0:
            return co
        rel = co - HAT_CENTRE
        rim = -0.03 - 0.42 * (rel.y + 0.1) * 0.5
        if rel.z <= rim or rel.length <= HAT_INSIDE:
            return co
        # Fade in over a couple of centimetres above the rim.
        fade = min(1.0, (rel.z - rim) / 0.03)
        target = HAT_CENTRE + rel * (HAT_INSIDE / rel.length)
        return co.lerp(target, fade)
    side = tag[-1] if tag[-2:] in (".L", ".R") else ("L" if co.x >= 0 else "R")
    sx = 1 if side == "L" else -1
    if name == "head_size":
        w = head_weight(co, tag)
        k = 1.0 + (0.08 if sign > 0 else -0.07) * w
        pivot = Vector((0, 0, 1.52))
        return pivot + (co - pivot) * k
    if name == "face_width":
        w = head_weight(co, tag)
        return Vector((co.x * (1.0 + (0.1 if sign > 0 else -0.09) * w), co.y, co.z))
    if name == "jaw":
        if tag in ("head", "beard", "cheek", "mouth") and co.z < HC.z and head_weight(co, tag) > 0:
            k = min((HC.z - co.z) / 0.13, 1.0)
            return Vector((co.x * (1.0 + (0.16 if sign > 0 else -0.14) * k), co.y, co.z))
        return co
    if tag.startswith("eye."):
        c = EYE_C[side]
        if name == "eye_size":
            return c + (co - c) * (1.28 if sign > 0 else 0.78)
        if name == "eye_spacing":
            return co + Vector((sx * 0.009 * sign, 0, 0))
        if name == "eye_height":
            return co + Vector((0, 0, 0.011 * sign))
    if tag.startswith("brow."):
        if name == "eye_spacing":
            return co + Vector((sx * 0.009 * sign, 0, 0))
        if name == "eye_height":
            return co + Vector((0, 0, 0.011 * sign))
        if name == "brow_tilt":
            c = EYE_C[side] + Vector((sx * 0.002, -0.008, 0.045))
            # Up: inner ends lower (a determined look); down: inner ends higher (soft).
            return c + Matrix.Rotation(math.radians(14 * sign * sx), 3, "Y") @ (co - c)
        if name == "eye_size":
            return co + Vector((0, 0, 0.006 * sign))
    if tag == "nose":
        if name == "nose_width":
            return Vector((NOSE_C.x + (co.x - NOSE_C.x) * (1.45 if sign > 0 else 0.7), co.y, co.z))
        if name == "nose_size":
            return NOSE_C + (co - NOSE_C) * (1.4 if sign > 0 else 0.72)
    if tag == "mouth":
        if name == "lips":
            rel = co - MOUTH_C
            k = 1.35 if sign > 0 else 0.72
            return MOUTH_C + Vector((rel.x * (1 + (k - 1) * 0.7), rel.y, rel.z * k))
        if name == "smile":
            t = max(-1.0, min(1.0, co.x / 0.022))
            return co + Vector((0, 0, sign * (t * t * 0.007 - 0.002)))
    if tag.startswith("ear.") and name == "ears":
        c = EAR_C[side]
        return c + (co - c) * (1.35 if sign > 0 else 0.75)
    if name == "build" and tag in ("body", "skirt", "hem", "jacket", "scarf"):
        if head_weight(co, "head") > 0.5 and tag == "body" and co.z > 1.45:
            return co
        k = 1.16 if sign > 0 else 0.88
        if tag in ("skirt", "hem", "scarf"):
            return Vector((co.x * k, co.y * (1 + (k - 1) * 0.9), co.z))
        best, best_d = None, 1e9
        for bone, (head, tail, _, _) in bones.items():
            if bone in ("Head", "Neck"):
                continue
            ab = tail - head
            t = max(0.0, min(1.0, (co - head).dot(ab) / max(ab.length_squared, 1e-9)))
            p = head + ab * t
            d = (co - p).length
            if d < best_d:
                best, best_d = p, d
        # Hands and feet stay about the same.
        limb_end = 1.0
        if co.z < 0.13:
            limb_end = 0.4
        return best + (co - best) * (1 + (k - 1) * limb_end)
    return co


MORPHS = ["head_size", "face_width", "jaw", "eye_size", "eye_spacing", "eye_height", "brow_tilt",
          "nose_width", "nose_size", "lips", "smile", "ears", "build", "hat"]


def make_object(name, builder, rig, kind):
    mesh = bpy.data.meshes.new(name + "_mesh")
    builder.bm.to_mesh(mesh)
    for mat in builder.materials:
        mesh.materials.append(mat)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    fixed = builder.fixed
    tags = list(builder.tags)
    builder.bm.free()
    bones = bc.bone_plan(kind)
    obj.shape_key_add(name="Basis", from_mix=False)
    for morph_name in MORPHS:
        for sign, suffix in ((1, "_up"), (-1, "_down")):
            moved = [morph(morph_name, sign, v.co, tags[v.index], bones) for v in mesh.vertices]
            if all((moved[i] - mesh.vertices[i].co).length < 1e-7 for i in range(len(moved))):
                continue
            key = obj.shape_key_add(name=morph_name + suffix, from_mix=False)
            for i, p in enumerate(moved):
                key.data[i].co = p
    bc.assign_weights(obj, rig, kind, fixed)
    return obj


def build_set(kind):
    bc.clear_scene()
    m = mats()
    rig = bc.build_armature(kind)
    objects = [make_object("Body", build_body(kind, m), rig, kind)]

    def hem(builder):
        hem_bm, _ = bc.cone((0, 0, 0.975), 0.158, 0.151, 0.05, 0.74, 32, 2)
        builder.add_bmesh(hem_bm, m["top_dark"], {"Hips": 1.0})
        belt, _ = bc.cone((0, 0, 0.96), 0.153, 0.153, 0.016, 0.73, 32, 1)
        builder.add_bmesh(belt, m["shoes"], {"Hips": 1.0})
    objects.append(make_object("TrousersHem", build_part(hem, "hem"), rig, kind))
    objects.append(make_object("Skirt", build_part(lambda b: bc.build_skirt(b, m["bottom"], m["top_dark"]), "skirt"), rig, kind))
    for style in HAIR_STYLES:
        objects.append(make_object("Hair_" + style, build_part(lambda b, s=style: bc.build_hair(b, s, HC, m["hair"]), "hair"), rig, kind))
    for style in ("short", "full"):
        objects.append(make_object("Beard_" + style, build_part(lambda b, s=style: bc.build_beard(b, s, HC, m["hair"]), "beard"), rig, kind))
    objects.append(make_object("Glasses", build_part(lambda b: glasses(b, m), "glasses"), rig, kind))
    objects.append(make_object("Jacket", jacket(kind, m), rig, kind))
    objects.append(make_object("Hat_beanie", beanie(m), rig, kind))
    objects.append(make_object("Hat_cap", cap(m), rig, kind))
    objects.append(make_object("Scarf", scarf(m), rig, kind))
    # Wardrobe garments (scripts/player/character_look.gd shows them).
    objects.append(make_object("Stripes", stripes(kind, m), rig, kind))
    objects.append(make_object("Festive", festive(kind, m), rig, kind))
    objects.append(make_object("Turtleneck", turtleneck(m), rig, kind))
    objects.append(make_object("Sweatshirt", sweatshirt(kind, m), rig, kind))
    objects.append(make_object("Collar", shirt_collar(kind, m), rig, kind))
    objects.append(make_object("Tie", tie(kind, m), rig, kind))
    objects.append(make_object("Coat", coat(kind, m), rig, kind))
    objects.append(make_object("Vest", vest(kind, m), rig, kind))
    objects.append(make_object("SkirtPleated", build_part(lambda b: pleated_skirt(b, m), "skirt"), rig, kind))
    objects.append(make_object("SkirtLong", build_part(lambda b: long_skirt(b, m), "skirt"), rig, kind))
    objects.append(make_object("Hat_santa", santa_hat(m), rig, kind))
    objects.append(make_object("Hat_beret", beret(m), rig, kind))
    objects.append(make_object("Hat_sunhat", sun_hat(m), rig, kind))
    objects.append(make_object("Hat_earmuffs", earmuffs(m), rig, kind))
    objects.append(make_object("Boots", boots(kind, m), rig, kind))
    objects.append(make_object("Mittens", mittens(kind, m), rig, kind))
    return rig, objects


def export(kind, rig, objects, out_dir):
    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    rig.select_set(True)
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(out_dir, "creator_%s.glb" % kind)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True,
        export_apply=False, export_animations=False, export_animation_mode="ACTIONS",
        export_skins=True, export_morph=True, export_morph_normal=True, export_materials="EXPORT",
        export_cameras=False, export_lights=False, export_extras=False,
        export_force_sampling=True, export_frame_step=1,
    )
    return path


def preview(kind, rig, objects, folder):
    """Front views: default, every slider up, every slider down."""
    import numpy as np
    rig.data.pose_position = "REST"
    os.makedirs(folder, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.color_type = "MATERIAL"
    w, h = 300, 300
    scene.render.resolution_x, scene.render.resolution_y = w, h
    cam_data = bpy.data.cameras.new("C")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 0.42
    cam = bpy.data.objects.new("C", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = (0.0, -2.0, 1.63)
    cam.rotation_euler = (math.radians(90), 0, 0)
    shown = {"Hair_short", "Body"}
    for obj in objects:
        obj.hide_render = obj.name not in shown
    tiles = []
    settings = [None] + [(n, "_up") for n in MORPHS[:-1]] + [(n, "_down") for n in MORPHS[:-1]]
    for setting in settings:
        for obj in objects:
            if obj.data.shape_keys:
                for kb in obj.data.shape_keys.key_blocks[1:]:
                    kb.value = 1.0 if setting and kb.name == setting[0] + setting[1] else 0.0
        bpy.context.view_layer.update()
        path = os.path.join(folder, "_t.png")
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(path)
        tiles.append(np.array(img.pixels[:]).reshape(h, w, 4))
        bpy.data.images.remove(img)
    cols = 9
    rows = (len(tiles) + cols - 1) // cols
    sheet = np.ones((rows * h, cols * w, 4))
    for i, t in enumerate(tiles):
        r = rows - 1 - i // cols
        sheet[r * h:(r + 1) * h, (i % cols) * w:(i % cols + 1) * w] = t
    out = bpy.data.images.new("s", cols * w, rows * h)
    out.pixels = sheet.ravel()
    out.filepath_raw = os.path.join(folder, "creator_%s_face.png" % kind)
    out.file_format = "PNG"
    out.save()
    for obj in objects:
        obj.hide_render = False
        if obj.data.shape_keys:
            for kb in obj.data.shape_keys.key_blocks[1:]:
                kb.value = 0.0
    bpy.data.objects.remove(cam)
    rig.data.pose_position = "POSE"


def main():
    bpy.context.scene.render.fps = bc.FPS
    out_dir = os.path.join(ROOT, "assets", "characters", "creator")
    blend_dir = os.path.join(ROOT, "assets", "blender", "characters")
    os.makedirs(out_dir, exist_ok=True)
    for kind in ("woman", "man"):
        rig, objects = build_set(kind)
        if PREVIEW:
            preview(kind, rig, objects, PREVIEW)
        path = export(kind, rig, objects, out_dir)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(blend_dir, "creator_%s.blend" % kind))
        print("CREATOR_EXPORTED", path, sum(len(o.data.vertices) for o in objects))


main()
