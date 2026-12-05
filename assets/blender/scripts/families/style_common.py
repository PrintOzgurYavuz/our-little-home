"""Shared helpers for the style libraries (docs/STYLE_LIBRARIES_PLAN.md).
Every style module lists its pieces with item(); fams() turns them into families
named <type>_<suffix> with ids <type>_<suffix>_NN."""

import math

import bmesh
from mathutils import Vector

from olh_kit import box, cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube, leaf, rng
from parts import leaf_crown, pot, stem

# type -> (group, category, room, collision, tri budget)
TYPES = {
    "sofa": ("living", "furniture", "living", "box", 6000),
    "armchair": ("living", "furniture", "living", "box", 5000),
    "coffee_table": ("living", "furniture", "living", "box", 4000),
    "side_table": ("living", "furniture", "living", "box", 3000),
    "tv_unit": ("living", "furniture", "living", "box", 4000),
    "bookshelf": ("living", "furniture", "living, study", "box", 7000),
    "floor_lamp": ("lighting", "decor", "living", "cylinder", 3000),
    "table_lamp": ("lighting", "decor", "living, bedroom", "cylinder", 2500),
    "rug": ("living", "decor", "living, bedroom", "none", 3000),
    "wall_art": ("decor", "decor", "any wall", "none", 2500),
    "plant": ("plants", "plants", "living, bedroom", "cylinder", 5000),
    "dining_table": ("dining", "furniture", "dining", "box", 4000),
    "dining_chair": ("dining", "furniture", "dining", "box", 3500),
    "sideboard": ("dining", "furniture", "dining, living", "box", 5000),
    "pendant_lamp": ("lighting", "decor", "ceiling", "none", 4000),
    "bed_double": ("bedroom", "furniture", "bedroom", "box", 7000),
    "nightstand": ("bedroom", "furniture", "bedroom", "box", 3000),
    "wardrobe": ("bedroom", "furniture", "bedroom", "box", 4000),
    "dresser": ("bedroom", "furniture", "bedroom", "box", 4000),
    "desk": ("study", "furniture", "study", "box", 4000),
    "desk_chair": ("study", "furniture", "study", "box", 4000),
}

NOTES = {
    "pendant_lamp": "Ceiling lamp: the top of the model touches the ceiling.",
    "wall_art": "Hangs on a wall; origin at the bottom centre, back at +Y.",
}


def item(type_, build, name, desc, target=(None, None, None), budget=None, notes=""):
    return (type_, build, name, desc, target, budget, notes)


def fams(style, suffix, items):
    out = []
    for type_, build, name, desc, target, budget, notes in items:
        group, category, room, collision, tri = TYPES[type_]
        out.append({
            "family": "%s_%s" % (type_, suffix), "type": type_, "style": style, "group": group,
            "category": category, "room": room, "replaces": "(style library)", "priority": 3,
            "target": target, "tolerance": 0.15, "tri_budget": budget or tri, "collision": collision,
            "notes": notes or NOTES.get(type_, ""),
            "variants": [{"id": "%s_%s_01" % (type_, suffix), "name": name, "build": build, "desc": desc}],
        })
    return out


# --- Shared builders -------------------------------------------------------------------


def rug(a, w, d, base, border=None, stripes=(), round_=False, fringe=None):
    """Flat rug. stripes: [(material, u0, u1)] bands across the width (u from -0.5 to 0.5 of the depth)."""
    if round_:
        a.add(cylinder(w / 2, 0.012, (0, 0, 0.006), segments=40), base)
        if border:
            a.add(torus(w / 2 - 0.05, 0.012, at=(0, 0, 0.012), segments=40, minor_segments=3), border)
        for mat, r0, r1 in stripes:
            a.add(torus((r0 + r1) / 2 * w / 2, (r1 - r0) / 2 * w / 2, at=(0, 0, 0.011), segments=40, minor_segments=3), mat)
        return
    a.add(prism(rounded_rect(w, d, 0.02, 2), 0.012, at=(0, 0, 0.006), axis="Z"), base)
    if border:
        for sy in (-1, 1):
            a.box(border, (w - 0.1, 0.05, 0.003), (0, sy * (d / 2 - 0.08), 0.0135))
        for sx in (-1, 1):
            a.box(border, (0.05, d - 0.1, 0.003), (sx * (w / 2 - 0.08), 0, 0.0135))
    for mat, u0, u1 in stripes:
        a.box(mat, (w - 0.24, (u1 - u0) * d, 0.003), (0, (u0 + u1) / 2 * d, 0.0135))
    if fringe:
        for sx in (-1, 1):
            for k in range(int(d / 0.04)):
                a.box(fringe, (0.05, 0.008, 0.003), (sx * (w / 2 + 0.025), -d / 2 + 0.02 + k * 0.04, 0.003))


def framed(a, w, h, frame, mount, frame_w=0.03, depth=0.025, z0=0.0):
    """Picture frame standing at the wall (back at +Y). Returns the picture-plane y."""
    a.box(frame, (w, depth, h), (0, 0, z0 + h / 2), bevel=0.003)
    a.box(mount, (w - 2 * frame_w, 0.004, h - 2 * frame_w), (0, -depth / 2 - 0.001, z0 + h / 2))
    return -depth / 2 - 0.004


def plant_in(a, kind, pot_mat, seed=1, scale=1.0, pot_shape="taper", pot_r=0.16, pot_h=0.3, foot=0.0):
    """Potted plant: fiddle, monstera, olive, palm, cactus, pothos, grass."""
    top = pot(a, pot_mat, pot_r, pot_h, shape=pot_shape, rim=pot_shape not in ("cylinder",), foot=foot)
    rr = rng(seed)
    s = scale
    if kind == "fiddle":
        stem(a, [(0, 0, top), (0.02, 0, top + 0.6 * s), (0.0, 0.02, top + 1.1 * s)], r=0.012)
        for k in range(22):
            z = top + (0.35 + 0.8 * k / 22) * s
            a.add(leaf(0.26 * s, 0.17 * s, at=(0.01, 0.0, z), yaw=k * 2.4, pitch=rr.uniform(0.6, 1.1), bend=0.2, thickness=0.008), ("leaf", "leaf_dark")[k % 2])
    elif kind == "monstera":
        for k in range(9):
            yaw = k * 2.4
            ln = rr.uniform(0.35, 0.5) * s
            tip = (math.cos(yaw) * ln * 0.6, math.sin(yaw) * ln * 0.6, top + rr.uniform(0.3, 0.6) * s)
            stem(a, [(0, 0, top), tip], r=0.006)
            a.add(leaf(0.32 * s, 0.3 * s, at=tip, yaw=yaw, pitch=rr.uniform(0.9, 1.3), bend=0.3, thickness=0.008), ("leaf_dark", "leaf")[k % 2])
    elif kind == "olive":
        a.add(tube([(0, 0, top), (0.03, 0, top + 0.5 * s), (-0.02, 0.02, top + 0.9 * s)], 0.02, 6), "wood_dark")
        for k in range(10):
            ang = k * 2.4
            r = rr.uniform(0.12, 0.25) * s
            a.add(sphere(rr.uniform(0.12, 0.17) * s, (math.cos(ang) * r, math.sin(ang) * r, top + (0.85 + rr.uniform(0, 0.4)) * s),
                         scale=(1, 1, 0.75), segments=10, rings=7), ("leaf_light", "sage")[k % 2])
    elif kind == "palm":
        for k in range(8):
            yaw = k * 2.4
            tip = (math.cos(yaw) * 0.3 * s, math.sin(yaw) * 0.3 * s, top + rr.uniform(0.6, 0.95) * s)
            stem(a, [(0, 0, top), (tip[0] * 0.5, tip[1] * 0.5, tip[2] - 0.1), tip], r=0.006)
            for j in range(6):
                f = 0.4 + j * 0.1
                p = (tip[0] * f, tip[1] * f, top + (tip[2] - top) * (0.6 + 0.4 * f))
                a.add(leaf(0.18 * s, 0.04 * s, at=p, yaw=yaw + 1.2, pitch=1.2, bend=0.4), "leaf")
                a.add(leaf(0.18 * s, 0.04 * s, at=p, yaw=yaw - 1.2, pitch=1.2, bend=0.4), "leaf_dark")
    elif kind == "cactus":
        a.add(lathe([(0.0, 0.0), (0.08, 0.05), (0.09, 0.45), (0.06, 0.6), (0.0, 0.63)], at=(0, 0, top - 0.02), segments=12), "leaf")
        for sx in (-1, 1):
            a.add(tube([(0, 0, top + 0.25 + 0.05 * sx), (sx * 0.13, 0, top + 0.28), (sx * 0.14, 0, top + 0.45)], 0.04, 8), "leaf")
    elif kind == "pothos":
        for k in range(7):
            ang = k * 0.9
            pts = [(math.cos(ang) * pot_r * 0.8, math.sin(ang) * pot_r * 0.8, top)]
            for j in range(1, 6):
                pts.append((math.cos(ang) * (pot_r + 0.03 * j), math.sin(ang) * (pot_r + 0.03 * j), top - 0.08 * j * s))
            stem(a, pts, r=0.004)
            for j, p in enumerate(pts[1:]):
                a.add(leaf(0.07, 0.05, at=p, yaw=ang + j, pitch=1.0, bend=0.2), ("leaf_light", "leaf")[j % 2])
        leaf_crown(a, seed, (0, 0, top), 10, 0.1, 0.07, pitch=(0.4, 1.0))
    elif kind == "grass":
        for k in range(14):
            ang = k * 2.4
            r = rr.uniform(0.0, 0.05)
            h = rr.uniform(0.6, 0.9) * s
            stem(a, [(math.cos(ang) * r, math.sin(ang) * r, top), (math.cos(ang) * (r + 0.12), math.sin(ang) * (r + 0.12), top + h)], r=0.003, mat="stem")
            a.add(sphere(0.045, (math.cos(ang) * (r + 0.13), math.sin(ang) * (r + 0.13), top + h + 0.06), scale=(0.5, 0.5, 2.0), segments=6, rings=5), "macrame")


def paper_lantern(a, r, z, mat="lampshade"):
    a.add(sphere(r, (0, 0, z), segments=20, rings=12), mat)
    for k in range(1, 6):
        zz = z - r + 2 * r * k / 6
        rr = math.sqrt(max(0.0, r * r - (zz - z) ** 2))
        a.add(torus(rr + 0.002, 0.003, at=(0, 0, zz), segments=20, minor_segments=3), "linen_shadow")


def ceiling_cord(a, z_top, z_bottom, canopy="matte_white", cord="charcoal"):
    a.add(cylinder(0.06, 0.025, (0, 0, z_top - 0.0125), segments=16), canopy)
    a.add(cylinder(0.003, z_top - z_bottom, (0, 0, (z_top + z_bottom) / 2), segments=6), cord)


def books(a, x0, y, z, n, mats, h=0.22, t=0.03, lean=0.0):
    for k in range(n):
        hh = h - 0.02 * (k % 3)
        a.box(mats[k % len(mats)], (t, 0.18, hh), (x0 + k * (t + 0.002), y, z + hh / 2), rot=(0, lean if k == n - 1 else 0.0, 0))


# --- Extra variants (_02, _03 ...) --------------------------------------------------


def recolor(build, mapping, tweak=None):
    """A builder that runs `build` and swaps materials by `mapping`; `tweak(a)` may add parts."""
    def run(a):
        start = len(a.parts)
        build(a)
        a.parts[start:] = [(bm, mapping.get(mat, mat)) for bm, mat in a.parts[start:]]
        if tweak:
            tweak(a)
    return run


def attach(families, suffix, more, budget_scale=1.6):
    """Append variants to the style families. `more` maps type -> list of
    (build | ("v1"|"v2", mapping), name, desc). Ids continue as _02, _03 ...
    The size target is relaxed because variants differ in shape."""
    by_name = {f["family"]: f for f in families}
    for type_, entries in more.items():
        fam = by_name["%s_%s" % (type_, suffix)]
        fam["target"] = (None, None, None)
        fam["tri_budget"] = max(int(fam["tri_budget"] * budget_scale), TYPES[type_][4])
        for build, name, desc in entries:
            if isinstance(build, tuple):
                src, mapping = build[0], build[1]
                tweak = build[2] if len(build) > 2 else None
                base = fam["variants"][{"v1": 0, "v2": 1}[src]]["build"]
                build = recolor(base, mapping, tweak)
            n = len(fam["variants"]) + 1
            fam["variants"].append({"id": "%s_%s_%02d" % (type_, suffix, n), "name": name, "build": build, "desc": desc})
    return families
