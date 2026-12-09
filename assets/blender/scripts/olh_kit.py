"""Our Little Home asset kit: bmesh primitives, shared palette and finishing.

Everything here works headless (no operators that need a UI context except
the glTF export and file save, which run fine with --background).

Conventions (see docs/BLENDER_ASSET_VARIATION_PLAN.md section 7):
- metres; Blender Z up; the FRONT of every asset faces -Y (Godot +Z);
- width along X, depth along Y;
- origin at the bottom centre of the bounding box footprint.
"""

import math
import random

import bmesh
import bpy
from mathutils import Matrix, Vector

# --- Palette -------------------------------------------------------------------
# Names follow scripts/house/house_materials.gd. Values are the look the game
# shows (wood there is a tinted texture, so flat wood is given its lit colour).
# name: (base colour sRGB, roughness, metallic, emission strength)
PALETTE = {
    "wood_light": ((0.80, 0.63, 0.45), 0.6, 0.0, 0.0),
    "wood_mid": ((0.62, 0.45, 0.31), 0.6, 0.0, 0.0),
    "wood_dark": ((0.42, 0.29, 0.20), 0.6, 0.0, 0.0),
    "wood_walnut": ((0.36, 0.24, 0.17), 0.55, 0.0, 0.0),
    "oak": ((0.80, 0.62, 0.46), 0.6, 0.0, 0.0),
    "linen": ((0.79, 0.73, 0.64), 0.9, 0.0, 0.0),
    "linen_shadow": ((0.66, 0.59, 0.49), 0.9, 0.0, 0.0),
    "cream": ((0.93, 0.89, 0.80), 0.85, 0.0, 0.0),
    "sofa": ((0.39, 0.48, 0.43), 0.9, 0.0, 0.0),
    "sage": ((0.52, 0.60, 0.50), 0.9, 0.0, 0.0),
    "velvet": ((0.55, 0.62, 0.55), 0.8, 0.0, 0.0),
    "pink_fabric": ((0.86, 0.62, 0.64), 0.9, 0.0, 0.0),
    "rose": ((0.73, 0.56, 0.55), 0.9, 0.0, 0.0),
    "pink_light": ((0.96, 0.85, 0.85), 0.85, 0.0, 0.0),
    "ochre": ((0.76, 0.54, 0.30), 0.85, 0.0, 0.0),
    "terracotta": ((0.66, 0.38, 0.27), 0.8, 0.0, 0.0),
    "rust": ((0.55, 0.32, 0.24), 0.85, 0.0, 0.0),
    "plush": ((0.72, 0.52, 0.38), 0.95, 0.0, 0.0),
    "navy": ((0.20, 0.25, 0.36), 0.9, 0.0, 0.0),
    "denim": ((0.37, 0.46, 0.55), 0.9, 0.0, 0.0),
    "leather_tan": ((0.60, 0.40, 0.26), 0.55, 0.0, 0.0),
    "leather_dark": ((0.30, 0.20, 0.15), 0.5, 0.0, 0.0),
    "leatherette": ((0.12, 0.11, 0.11), 0.7, 0.0, 0.0),
    "white_paint": ((0.95, 0.93, 0.90), 0.6, 0.0, 0.0),
    "ceramic_white": ((0.92, 0.90, 0.86), 0.35, 0.0, 0.0),
    "ceramic_glaze": ((0.50, 0.63, 0.60), 0.3, 0.0, 0.0),
    "ceramic_blue": ((0.45, 0.55, 0.64), 0.3, 0.0, 0.0),
    "charcoal": ((0.17, 0.17, 0.18), 0.7, 0.0, 0.0),
    "metal": ((0.30, 0.33, 0.31), 0.5, 0.4, 0.0),
    "metal_black": ((0.12, 0.12, 0.13), 0.45, 0.35, 0.0),
    "chrome": ((0.80, 0.81, 0.83), 0.3, 0.55, 0.0),
    "stainless": ((0.76, 0.77, 0.78), 0.35, 0.45, 0.0),
    "brass": ((0.80, 0.64, 0.34), 0.35, 0.55, 0.0),
    "appliance": ((0.90, 0.88, 0.83), 0.4, 0.0, 0.0),
    "appliance_mint": ((0.66, 0.80, 0.73), 0.4, 0.0, 0.0),
    "appliance_cream": ((0.93, 0.86, 0.70), 0.4, 0.0, 0.0),
    "rubber": ((0.08, 0.08, 0.08), 0.9, 0.0, 0.0),
    "glass": ((0.62, 0.78, 0.80), 0.05, 0.0, 0.0),
    "lens_glass": ((0.10, 0.16, 0.22), 0.05, 0.0, 0.0),
    "screen": ((0.05, 0.06, 0.07), 0.2, 0.0, 0.0),
    "screen_on": ((0.25, 0.45, 0.65), 0.3, 0.0, 0.6),
    "lamp_glow": ((1.0, 0.86, 0.66), 0.8, 0.0, 1.5),
    "lampshade": ((0.95, 0.88, 0.74), 0.9, 0.0, 0.25),
    "flash_white": ((0.95, 0.95, 0.92), 0.2, 0.0, 0.2),
    "leaf": ((0.31, 0.46, 0.34), 0.8, 0.0, 0.0),
    "leaf_light": ((0.48, 0.58, 0.38), 0.8, 0.0, 0.0),
    "leaf_dark": ((0.22, 0.36, 0.27), 0.8, 0.0, 0.0),
    "stem": ((0.36, 0.45, 0.28), 0.8, 0.0, 0.0),
    "soil": ((0.25, 0.18, 0.13), 1.0, 0.0, 0.0),
    "flower_pink": ((0.92, 0.55, 0.62), 0.8, 0.0, 0.0),
    "flower_cream": ((0.97, 0.92, 0.80), 0.8, 0.0, 0.0),
    "flower_orange": ((0.94, 0.62, 0.35), 0.8, 0.0, 0.0),
    "flower_yellow": ((0.95, 0.80, 0.42), 0.8, 0.0, 0.0),
    "flower_lilac": ((0.72, 0.62, 0.80), 0.8, 0.0, 0.0),
    "wicker": ((0.70, 0.56, 0.36), 0.9, 0.0, 0.0),
    "rattan": ((0.78, 0.64, 0.44), 0.9, 0.0, 0.0),
    "teak": ((0.58, 0.40, 0.26), 0.7, 0.0, 0.0),
    "outdoor_fabric": ((0.88, 0.84, 0.75), 0.95, 0.0, 0.0),
    "outdoor_stripe": ((0.55, 0.66, 0.62), 0.95, 0.0, 0.0),
    "stone": ((0.62, 0.57, 0.50), 0.9, 0.0, 0.0),
    "concrete": ((0.70, 0.68, 0.64), 0.9, 0.0, 0.0),
    "fire_glow": ((1.0, 0.5, 0.15), 0.8, 0.0, 2.0),
    "mirror": ((0.80, 0.86, 0.90), 0.05, 0.8, 0.0),
    "book_rust": ((0.52, 0.31, 0.25), 0.8, 0.0, 0.0),
    "book_sage": ((0.39, 0.48, 0.39), 0.8, 0.0, 0.0),
    "book_blue": ((0.37, 0.46, 0.51), 0.8, 0.0, 0.0),
    "book_cream": ((0.74, 0.65, 0.49), 0.8, 0.0, 0.0),
    "rug_wool": ((0.82, 0.76, 0.66), 1.0, 0.0, 0.0),
    "travertine": ((0.86, 0.79, 0.67), 0.75, 0.0, 0.0),
    "boucle": ((0.95, 0.88, 0.86), 1.0, 0.0, 0.0),
    # Style palettes (docs/STYLE_LIBRARIES_PLAN.md).
    "ash": ((0.86, 0.78, 0.65), 0.7, 0.0, 0.0),
    "matte_white": ((0.93, 0.92, 0.89), 0.8, 0.0, 0.0),
    "warm_grey": ((0.60, 0.58, 0.55), 0.85, 0.0, 0.0),
    "felt_grey": ((0.45, 0.45, 0.44), 1.0, 0.0, 0.0),
    "birch": ((0.90, 0.82, 0.67), 0.7, 0.0, 0.0),
    "dusty_blue": ((0.55, 0.64, 0.72), 0.95, 0.0, 0.0),
    "sheepskin": ((0.96, 0.94, 0.89), 1.0, 0.0, 0.0),
    "mustard": ((0.84, 0.62, 0.18), 0.9, 0.0, 0.0),
    "teal": ((0.13, 0.42, 0.45), 0.9, 0.0, 0.0),
    "burnt_orange": ((0.80, 0.38, 0.14), 0.9, 0.0, 0.0),
    "reclaimed": ((0.36, 0.26, 0.18), 0.85, 0.0, 0.0),
    "cognac": ((0.40, 0.19, 0.09), 0.5, 0.0, 0.0),
    "steel_raw": ((0.38, 0.38, 0.37), 0.45, 0.7, 0.0),
    "knotty_pine": ((0.66, 0.46, 0.27), 0.75, 0.0, 0.0),
    "chalk_white": ((0.90, 0.87, 0.80), 0.9, 0.0, 0.0),
    "emerald": ((0.08, 0.38, 0.27), 0.9, 0.0, 0.0),
    "plum": ((0.42, 0.18, 0.32), 0.9, 0.0, 0.0),
    "macrame": ((0.93, 0.88, 0.78), 1.0, 0.0, 0.0),
    "marble": ((0.94, 0.93, 0.91), 0.2, 0.0, 0.0),
    "marble_vein": ((0.55, 0.55, 0.56), 0.2, 0.0, 0.0),
    "velvet_emerald": ((0.06, 0.32, 0.24), 0.95, 0.0, 0.0),
    "velvet_blush": ((0.88, 0.66, 0.64), 0.95, 0.0, 0.0),
    "velvet_navy": ((0.10, 0.14, 0.28), 0.95, 0.0, 0.0),
    "gold": ((0.85, 0.68, 0.32), 0.3, 0.8, 0.0),
    "smoked_glass": ((0.22, 0.20, 0.19), 0.1, 0.2, 0.0),
    "mahogany": ((0.27, 0.11, 0.07), 0.45, 0.0, 0.0),
    "burgundy": ((0.34, 0.06, 0.09), 0.9, 0.0, 0.0),
    "damask": ((0.74, 0.62, 0.44), 0.9, 0.0, 0.0),
    "deco_green": ((0.28, 0.42, 0.36), 0.6, 0.0, 0.0),
    "faded_rose": ((0.68, 0.43, 0.43), 0.9, 0.0, 0.0),
    "red_vinyl": ((0.75, 0.10, 0.12), 0.35, 0.0, 0.0),
    "avocado": ((0.55, 0.58, 0.22), 0.8, 0.0, 0.0),
    "retro_yellow": ((0.96, 0.80, 0.20), 0.6, 0.0, 0.0),
    "memphis_pink": ((0.95, 0.52, 0.66), 0.6, 0.0, 0.0),
    "memphis_teal": ((0.20, 0.70, 0.68), 0.6, 0.0, 0.0),
    "laminate_white": ((0.95, 0.95, 0.93), 0.4, 0.0, 0.0),
    # See-through glass (decor_extras). The older "glass" stays opaque so the
    # models built with it keep their look.
    # Town: neighbour houses, towers and cars.
    "plaster_cream": ((0.93, 0.88, 0.76), 0.9, 0.0, 0.0),
    "plaster_white": ((0.95, 0.94, 0.91), 0.9, 0.0, 0.0),
    "plaster_sand": ((0.86, 0.76, 0.60), 0.9, 0.0, 0.0),
    "plaster_ochre": ((0.88, 0.66, 0.42), 0.9, 0.0, 0.0),
    "plaster_sage": ((0.70, 0.76, 0.66), 0.9, 0.0, 0.0),
    "plaster_blue": ((0.66, 0.76, 0.84), 0.9, 0.0, 0.0),
    "plaster_pink": ((0.90, 0.74, 0.70), 0.9, 0.0, 0.0),
    "siding_white": ((0.92, 0.92, 0.90), 0.8, 0.0, 0.0),
    "siding_grey": ((0.62, 0.65, 0.66), 0.8, 0.0, 0.0),
    "siding_yellow": ((0.94, 0.84, 0.56), 0.8, 0.0, 0.0),
    "cedar": ((0.66, 0.45, 0.30), 0.7, 0.0, 0.0),
    "wood_black": ((0.14, 0.14, 0.15), 0.7, 0.0, 0.0),
    "roof_tile": ((0.62, 0.32, 0.24), 0.8, 0.0, 0.0),
    "roof_slate": ((0.28, 0.30, 0.33), 0.7, 0.0, 0.0),
    "roof_shingle": ((0.40, 0.33, 0.29), 0.9, 0.0, 0.0),
    "roof_metal": ((0.22, 0.25, 0.27), 0.45, 0.5, 0.0),
    "house_glass": ((0.30, 0.38, 0.45), 0.12, 0.2, 0.0),
    "door_red": ((0.62, 0.18, 0.16), 0.6, 0.0, 0.0),
    "door_navy": ((0.16, 0.22, 0.36), 0.6, 0.0, 0.0),
    "door_green": ((0.20, 0.36, 0.28), 0.6, 0.0, 0.0),
    "tower_glass": ((0.42, 0.55, 0.66), 0.1, 0.6, 0.0),
    "tower_glass_warm": ((0.55, 0.52, 0.46), 0.12, 0.6, 0.0),
    "car_paint": ((0.85, 0.85, 0.85), 0.25, 0.35, 0.0),
    "car_glass": ((0.10, 0.13, 0.16), 0.08, 0.3, 0.0),
    "car_light": ((0.98, 0.96, 0.88), 0.2, 0.0, 0.3),
    "car_tail": ((0.80, 0.08, 0.08), 0.3, 0.0, 0.4),
    "car_plate": ((0.95, 0.95, 0.95), 0.5, 0.0, 0.0),
    "taxi_yellow": ((0.96, 0.78, 0.16), 0.3, 0.2, 0.0),
    # Kids' rooms (girl: blossom, meadow; boy: space, adventure).
    "kid_pink": ((0.95, 0.70, 0.76), 0.85, 0.0, 0.0),
    "kid_rose": ((0.86, 0.48, 0.58), 0.85, 0.0, 0.0),
    "kid_lilac": ((0.78, 0.70, 0.90), 0.85, 0.0, 0.0),
    "kid_peach": ((0.98, 0.76, 0.62), 0.85, 0.0, 0.0),
    "kid_mint": ((0.64, 0.85, 0.74), 0.85, 0.0, 0.0),
    "kid_navy": ((0.15, 0.20, 0.38), 0.8, 0.0, 0.0),
    "kid_sky": ((0.55, 0.75, 0.92), 0.85, 0.0, 0.0),
    "kid_red": ((0.84, 0.26, 0.22), 0.7, 0.0, 0.0),
    "kid_orange": ((0.95, 0.55, 0.20), 0.8, 0.0, 0.0),
    "kid_green": ((0.36, 0.58, 0.36), 0.85, 0.0, 0.0),
    "kid_yellow": ((0.98, 0.82, 0.32), 0.8, 0.0, 0.0),
    "kid_star": ((1.0, 0.88, 0.45), 0.6, 0.0, 0.5),
    "clear_glass": ((0.82, 0.90, 0.92), 0.05, 0.0, 0.0),
    # Christmas (families/christmas.py).
    "snow": ((0.95, 0.97, 0.99), 0.85, 0.0, 0.0),
    "christmas_red": ((0.72, 0.07, 0.10), 0.45, 0.0, 0.0),
    "fir_green": ((0.10, 0.36, 0.22), 0.8, 0.0, 0.0),
    "silver": ((0.82, 0.84, 0.88), 0.25, 0.9, 0.0),
    "ice_blue": ((0.55, 0.76, 0.93), 0.35, 0.1, 0.0),
    "carrot": ((0.95, 0.45, 0.10), 0.6, 0.0, 0.0),
    "fairy_light": ((1.0, 0.82, 0.5), 0.8, 0.0, 3.0),
    # Santa figures (families/christmas.py).
    "santa_skin": ((0.96, 0.76, 0.64), 0.6, 0.0, 0.0),
    "brick": ((0.62, 0.30, 0.22), 0.9, 0.0, 0.0),
    "brick_dark": ((0.48, 0.22, 0.17), 0.9, 0.0, 0.0),
    "sack": ((0.62, 0.47, 0.30), 0.95, 0.0, 0.0),
}

## Palette materials that are partly see-through: name -> alpha.
ALPHA = {"clear_glass": 0.28}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def material(name):
    """Shared palette material by name (created once per file)."""
    mat = bpy.data.materials.get(name)
    if mat is not None:
        return mat
    if name not in PALETTE:
        raise KeyError("Unknown palette material: %s" % name)
    colour, rough, metal, emit = PALETTE[name]
    lin = [srgb_to_linear(c) for c in colour]
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (lin[0], lin[1], lin[2], 1.0)
    mat.roughness = rough
    mat.metallic = metal
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (lin[0], lin[1], lin[2], 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if emit > 0.0:
        bsdf.inputs["Emission Color"].default_value = (lin[0], lin[1], lin[2], 1.0)
        bsdf.inputs["Emission Strength"].default_value = emit
    if name in ALPHA:
        # Exported to glTF as alphaMode BLEND; Godot imports it as transparent.
        bsdf.inputs["Alpha"].default_value = ALPHA[name]
        mat.diffuse_color = (lin[0], lin[1], lin[2], ALPHA[name])
        if hasattr(mat, "surface_render_method"):
            mat.surface_render_method = "BLENDED"
        if hasattr(mat, "blend_method"):
            try:
                mat.blend_method = "BLEND"
            except (TypeError, AttributeError):
                pass
    return mat


# --- Part bmesh primitives -------------------------------------------------------
# Every primitive returns a fresh bmesh already placed in asset space.


def _place(bm, at=(0, 0, 0), rot=(0, 0, 0), scale=None):
    if scale is not None:
        bmesh.ops.scale(bm, vec=Vector(scale), verts=bm.verts)
    if any(rot):
        m = (Matrix.Rotation(rot[2], 4, "Z") @ Matrix.Rotation(rot[1], 4, "Y") @ Matrix.Rotation(rot[0], 4, "X"))
        bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    bmesh.ops.translate(bm, vec=Vector(at), verts=bm.verts)
    return bm


def _bevel_all(bm, amount, segments):
    if amount <= 0.0:
        return
    bmesh.ops.bevel(bm, geom=list(bm.edges) + list(bm.verts), offset=amount, offset_type="OFFSET",
                    segments=segments, profile=0.5, affect="EDGES", clamp_overlap=True)


def box(size, at=(0, 0, 0), bevel=0.0, segments=2, rot=(0, 0, 0)):
    """Box of size (x, y, z) centred on `at`, optional rounded edges."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bevel = min(bevel, min(size) * 0.49)
    _bevel_all(bm, bevel, segments)
    return _place(bm, at, rot)


def cushion(size, at=(0, 0, 0), round_=0.05, crown=0.25, rot=(0, 0, 0)):
    """Soft cushion: rounded box whose top and bottom bulge a little."""
    bm = box(size, (0, 0, 0), bevel=round_, segments=3)
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    for v in bm.verts:
        if abs(v.co.z) > hz * 0.6:
            fx = max(0.0, 1.0 - (v.co.x / hx) ** 2)
            fy = max(0.0, 1.0 - (v.co.y / hy) ** 2)
            v.co.z += math.copysign(hz * crown * fx * fy, v.co.z)
    return _place(bm, at, rot)


def cylinder(r1, h, at=(0, 0, 0), r2=None, segments=16, rot=(0, 0, 0), bevel=0.0, axis="Z"):
    """Cylinder/cone of height h centred on `at`. axis X/Y/Z."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments,
                          radius1=r1, radius2=r1 if r2 is None else r2, depth=h)
    if bevel > 0.0:
        rim = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0.0) > 0.9]
        bmesh.ops.bevel(bm, geom=rim, offset=bevel, offset_type="OFFSET", segments=2,
                        profile=0.5, affect="EDGES", clamp_overlap=True)
    if axis == "X":
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / 2, 3, "Y"), verts=bm.verts)
    elif axis == "Y":
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / 2, 3, "X"), verts=bm.verts)
    return _place(bm, at, rot)


def sphere(radius, at=(0, 0, 0), scale=(1, 1, 1), segments=12, rings=8, rot=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=radius)
    bmesh.ops.scale(bm, vec=Vector(scale), verts=bm.verts)
    return _place(bm, at, rot)


def lathe(profile, at=(0, 0, 0), segments=20, rot=(0, 0, 0), axis="Z", cap_bottom=True, cap_top=True):
    """Spin a profile [(radius, height), ...] (bottom to top) around Z."""
    bm = bmesh.new()
    rings = []
    for r, z in profile:
        ring = []
        for i in range(segments):
            a = 2 * math.pi * i / segments
            ring.append(bm.verts.new((r * math.cos(a), r * math.sin(a), z)))
        rings.append(ring)
    for k in range(len(rings) - 1):
        lo, hi = rings[k], rings[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    if cap_bottom and profile[0][0] > 1e-5:
        bm.faces.new(list(reversed(rings[0])))
    if cap_top and profile[-1][0] > 1e-5:
        bm.faces.new(rings[-1])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if axis == "Y":
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Matrix.Rotation(-math.pi / 2, 3, "X"), verts=bm.verts)
    elif axis == "-Y":
        # Profile height runs toward -Y: the front of an asset (lenses, knobs).
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / 2, 3, "X"), verts=bm.verts)
    elif axis == "X":
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / 2, 3, "Y"), verts=bm.verts)
    return _place(bm, at, rot)


def tube(points, radius, segments=8, caps=True):
    """Round tube along a polyline of 3D points (frames, rods, arms)."""
    pts = [Vector(p) for p in points]
    bm = bmesh.new()
    rings = []
    for i, p in enumerate(pts):
        if i == 0:
            t = (pts[1] - pts[0]).normalized()
        elif i == len(pts) - 1:
            t = (pts[-1] - pts[-2]).normalized()
        else:
            t = ((pts[i] - pts[i - 1]).normalized() + (pts[i + 1] - pts[i]).normalized()).normalized()
        ref = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
        n = t.cross(ref).normalized()
        b = t.cross(n).normalized()
        ring = []
        for k in range(segments):
            a = 2 * math.pi * k / segments
            ring.append(bm.verts.new(p + radius * (math.cos(a) * n + math.sin(a) * b)))
        rings.append(ring)
    for k in range(len(rings) - 1):
        lo, hi = rings[k], rings[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    if caps:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def torus(major, minor, at=(0, 0, 0), segments=24, minor_segments=8, rot=(0, 0, 0)):
    """Ring lying in the XY plane."""
    profile = []
    for k in range(minor_segments + 1):
        a = 2 * math.pi * k / minor_segments
        profile.append((major + minor * math.cos(a), minor * math.sin(a)))
    bm = lathe(profile, segments=segments, cap_bottom=False, cap_top=False)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _place(bm, at, rot)


def leaf(length, width, at=(0, 0, 0), yaw=0.0, pitch=0.6, bend=0.25, thickness=0.006, segments=4):
    """Pointed leaf blade starting at `at`, growing along +X then rotated.
    pitch lifts it from horizontal, bend droops the tip."""
    bm = bmesh.new()
    top, bot = [], []
    for i in range(segments + 1):
        t = i / segments
        x = t * length
        w = width * math.sin(math.pi * min(1.0, t * 1.05)) * 0.5
        z = -bend * length * t * t
        top.append((bm.verts.new((x, -w, z + thickness)), bm.verts.new((x, w, z + thickness))))
        bot.append((bm.verts.new((x, -w, z)), bm.verts.new((x, w, z))))
    for i in range(segments):
        bm.faces.new((top[i][0], top[i + 1][0], top[i + 1][1], top[i][1]))
        bm.faces.new((bot[i][1], bot[i + 1][1], bot[i + 1][0], bot[i][0]))
        bm.faces.new((bot[i][0], bot[i + 1][0], top[i + 1][0], top[i][0]))
        bm.faces.new((top[i][1], top[i + 1][1], bot[i + 1][1], bot[i][1]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(-pitch, 4, "Y")
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    bmesh.ops.translate(bm, vec=Vector(at), verts=bm.verts)
    return bm


def prism(polygon, height, at=(0, 0, 0), axis="Y", rot=(0, 0, 0)):
    """Extrude a 2D polygon [(u, v), ...] (counter-clockwise) by `height`.
    axis Y: polygon in XZ, extruded along Y (centred). axis Z: polygon in XY."""
    bm = bmesh.new()
    lo, hi = [], []
    for u, v in polygon:
        if axis == "Y":
            lo.append(bm.verts.new((u, -height / 2, v)))
            hi.append(bm.verts.new((u, height / 2, v)))
        elif axis == "X":
            lo.append(bm.verts.new((-height / 2, u, v)))
            hi.append(bm.verts.new((height / 2, u, v)))
        else:
            lo.append(bm.verts.new((u, v, -height / 2)))
            hi.append(bm.verts.new((u, v, height / 2)))
    n = len(polygon)
    bm.faces.new(lo)
    bm.faces.new(list(reversed(hi)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _place(bm, at, rot)


def rounded_rect(w, h, r, steps=4):
    """2D rounded rectangle polygon centred at origin (counter-clockwise)."""
    r = min(r, w / 2 - 1e-4, h / 2 - 1e-4)
    pts = []
    corners = [(w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)]
    for cx, cy, start in corners:
        for k in range(steps + 1):
            a = math.radians(start + 90 * k / steps)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


# --- Asset builder ---------------------------------------------------------------


class Asset:
    """Collects parts (bmesh + material) and turns them into one object."""

    def __init__(self, asset_id):
        self.id = asset_id
        self.parts = []

    def add(self, bm, mat):
        self.parts.append((bm, mat))
        return bm

    # Convenience wrappers.
    def box(self, mat, size, at=(0, 0, 0), bevel=0.0, segments=2, rot=(0, 0, 0)):
        return self.add(box(size, at, bevel, segments, rot), mat)

    def cyl(self, mat, r, h, at=(0, 0, 0), r2=None, segments=16, rot=(0, 0, 0), bevel=0.0, axis="Z"):
        return self.add(cylinder(r, h, at, r2, segments, rot, bevel, axis), mat)

    def tube(self, mat, points, radius, segments=8):
        return self.add(tube(points, radius, segments), mat)

    def door_leaves(self):
        """Finds the door leaves of a wardrobe among its parts: tall front
        pieces (door slabs or the panels on them) grouped by column, with
        everything else on their face (mouldings, mirrors, handles). Returns
        [(part indices, hinge (x, y, z), swing)]; swing -1 when the leaf
        lies to +X of its hinge (it opens towards the front either way)."""
        boxes = []
        for bm, _ in self.parts:
            if not bm.verts:
                boxes.append(None)
                continue
            lo = [min(v.co[i] for v in bm.verts) for i in range(3)]
            hi = [max(v.co[i] for v in bm.verts) for i in range(3)]
            boxes.append((lo, hi))
        valid = [b for b in boxes if b]
        if not valid:
            return []
        width = max(b[1][0] for b in valid) - min(b[0][0] for b in valid)
        # The carcass: the biggest piece; its front face is where doors sit.
        carcass = max(valid, key=lambda b: (b[1][0] - b[0][0]) * (b[1][1] - b[0][1]) * (b[1][2] - b[0][2]))
        front = carcass[0][1]

        def in_front(b):
            return b[1][1] <= front + 0.035 and (b[1][0] - b[0][0]) < width * 0.8

        columns = []
        for index, b in enumerate(boxes):
            if not b or not in_front(b):
                continue
            w, h = b[1][0] - b[0][0], b[1][2] - b[0][2]
            if h < 0.5 or w < 0.15 or w > 1.0:
                continue
            for col in columns:
                overlap = min(col["hi"][0], b[1][0]) - max(col["lo"][0], b[0][0])
                if overlap > 0.5 * min(w, col["hi"][0] - col["lo"][0]):
                    col["parts"].append(index)
                    col["lo"] = [min(col["lo"][i], b[0][i]) for i in range(3)]
                    col["hi"] = [max(col["hi"][i], b[1][i]) for i in range(3)]
                    break
            else:
                columns.append({"parts": [index], "lo": list(b[0]), "hi": list(b[1])})
        columns = [c for c in columns if c["hi"][2] - c["lo"][2] >= 0.7]
        if len(columns) < 1:
            return []
        taken = set(i for c in columns for i in c["parts"])
        handles = {id(c): [] for c in columns}
        for index, b in enumerate(boxes):
            if not b or index in taken or not in_front(b):
                continue
            cx, cz = (b[0][0] + b[1][0]) / 2, (b[0][2] + b[1][2]) / 2
            for col in columns:
                if col["lo"][0] - 0.005 <= cx <= col["hi"][0] + 0.005 and col["lo"][2] - 0.02 <= cz <= col["hi"][2] + 0.02:
                    col["parts"].append(index)
                    taken.add(index)
                    if b[1][0] - b[0][0] < 0.06:
                        handles[id(col)].append(cx)
                    break
        centre = (min(b[0][0] for b in valid) + max(b[1][0] for b in valid)) / 2
        leaves = []
        for col in columns:
            mid = (col["lo"][0] + col["hi"][0]) / 2
            grips = handles[id(col)]
            handle_right = (sum(grips) / len(grips) > mid) if grips else (mid < centre)
            hinge_x = col["lo"][0] if handle_right else col["hi"][0]
            leaves.append((col["parts"], (hinge_x, front, col["lo"][2]), -1 if handle_right else 1))
        return leaves

    def finish(self, collection, smooth_angle=40.0):
        # Wardrobes also keep their door leaves apart (built into the
        # model too; the game swings these copies when the wardrobe opens).
        self.leaf_meshes = []
        if getattr(self, "split_doors", False):
            for parts, hinge, swing in self.door_leaves():
                leaf = bmesh.new()
                tmp = bpy.data.meshes.new("_leaf")
                leaf_mats = []
                for index in parts:
                    bm, mat = self.parts[index]
                    if mat not in leaf_mats:
                        leaf_mats.append(mat)
                    copy = bm.copy()
                    for f in copy.faces:
                        f.material_index = leaf_mats.index(mat)
                    copy.to_mesh(tmp)
                    leaf.from_mesh(tmp)
                    copy.free()
                bpy.data.meshes.remove(tmp)
                self.leaf_meshes.append((leaf, leaf_mats, Vector(hinge), swing))
        mats = []
        total = bmesh.new()
        tmp = bpy.data.meshes.new("_tmp")
        for bm, mat in self.parts:
            if mat not in mats:
                mats.append(mat)
            index = mats.index(mat)
            for f in bm.faces:
                f.material_index = index
            bm.to_mesh(tmp)
            total.from_mesh(tmp)
            bm.free()
        bpy.data.meshes.remove(tmp)
        # Origin: bottom centre of the footprint.
        xs = [v.co.x for v in total.verts]
        ys = [v.co.y for v in total.verts]
        zs = [v.co.z for v in total.verts]
        offset = Vector((-(min(xs) + max(xs)) / 2, -(min(ys) + max(ys)) / 2, -min(zs)))
        bmesh.ops.translate(total, vec=offset, verts=total.verts)
        # Points the builder marked (a.anchors) move with the model.
        self.anchors = {k: [round(c + o, 3) for c, o in zip(v, offset)] for k, v in getattr(self, "anchors", {}).items()}
        # Door leaves: objects placed at their hinge, the leaf around it.
        self.door_objects = []
        for number, (leaf, leaf_mats, hinge, swing) in enumerate(self.leaf_meshes):
            at = hinge + offset
            bmesh.ops.translate(leaf, vec=offset - at, verts=leaf.verts)
            for f in leaf.faces:
                f.smooth = True
            leaf_mesh = bpy.data.meshes.new("Door%d" % number)
            leaf.to_mesh(leaf_mesh)
            leaf.free()
            for name in leaf_mats:
                leaf_mesh.materials.append(material(name))
            leaf_obj = bpy.data.objects.new("Door%d" % number, leaf_mesh)
            leaf_obj.location = at
            collection.objects.link(leaf_obj)
            self.door_objects.append((leaf_obj, swing))
        # Drop degenerate faces left by bevel clamps.
        bmesh.ops.dissolve_degenerate(total, dist=1e-6, edges=total.edges)
        tiny = [f for f in total.faces if f.calc_area() < 1e-9]
        if tiny:
            bmesh.ops.delete(total, geom=tiny, context="FACES_ONLY")
        loose = [v for v in total.verts if not v.link_faces]
        if loose:
            bmesh.ops.delete(total, geom=loose, context="VERTS")
        # Smooth with sharp edges kept above the angle.
        threshold = math.radians(smooth_angle)
        for f in total.faces:
            f.smooth = True
        for e in total.edges:
            if len(e.link_faces) != 2 or e.calc_face_angle(0.0) > threshold:
                e.smooth = False
        mesh = bpy.data.meshes.new(self.id)
        total.to_mesh(mesh)
        total.free()
        for name in mats:
            mesh.materials.append(material(name))
        obj = bpy.data.objects.new(self.id, mesh)
        collection.objects.link(obj)
        self.parts = []
        return obj


# --- Placement helpers -----------------------------------------------------------


def corner_points(w, d, inset):
    return [(sx * (w / 2 - inset), sy * (d / 2 - inset)) for sx in (-1, 1) for sy in (-1, 1)]


def legs(asset, mat, w, d, h, inset=0.05, style="square", thick=0.045, splay=0.0, top=0.0):
    """Four legs from z=0 to z=h. style: square, round, tapered, hairpin."""
    for x, y in corner_points(w, d, inset):
        if style == "square":
            asset.box(mat, (thick, thick, h), (x, y, h / 2), bevel=0.004)
        elif style in ("round", "tapered"):
            r_top = thick / 2
            r_bot = r_top * (0.6 if style == "tapered" else 1.0)
            dx = math.copysign(splay, x)
            dy = math.copysign(splay, y)
            if splay:
                asset.add(tube([(x + dx, y + dy, 0.0), (x, y, h)], r_top * 0.85, 8), mat)
            else:
                asset.add(cylinder(r_bot, h, (x, y, h / 2), r2=r_top, segments=10), mat)
        elif style == "hairpin":
            asset.add(tube([(x - 0.02, y, h), (x, y, 0.01), (x + 0.02, y, h)], 0.006, 6), mat)


def handle_bar(asset, mat, at, length, axis="X"):
    x, y, z = at
    if axis == "X":
        pts = [(x - length / 2, y + 0.0, z), (x - length / 2, y - 0.025, z), (x + length / 2, y - 0.025, z), (x + length / 2, y, z)]
    else:
        pts = [(x, y, z - length / 2), (x, y - 0.025, z - length / 2), (x, y - 0.025, z + length / 2), (x, y, z + length / 2)]
    asset.add(tube(pts, 0.006, 6), mat)


def knob(asset, mat, at, r=0.016):
    x, y, z = at
    asset.add(sphere(r, (x, y - r * 0.6, z), scale=(1, 0.7, 1), segments=10, rings=6), mat)


def rng(seed):
    return random.Random(seed)
