"""Builds Our Little Home asset families: .blend sources, GLBs, contact sheets
and the manifest.

Run from the project root:
  blender -b --factory-startup --python assets/blender/scripts/build_library.py -- cameras sofas
  blender -b --factory-startup --python assets/blender/scripts/build_library.py -- --all
  (add --no-render to skip the contact sheets)
"""

import importlib
import json
import math
import os
import sys
import time

import bpy
from mathutils import Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SCRIPT_DIR)
PROJECT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "..", ".."))
MANIFEST = os.path.join(PROJECT, "assets", "models", "asset_library.json")
PREVIEW_DIR = os.path.join(PROJECT, "docs", "asset_previews")

import olh_kit  # noqa: E402

FAMILY_MODULES = ["cameras", "living", "kitchen", "bedroom", "decor", "outdoor", "home_extras", "bath_garden", "props", "party_home", "style_minimalist", "style_scandinavian", "style_midcentury", "style_industrial", "style_rustic", "style_bohemian", "style_luxury", "style_classic", "style_vintage", "style_retro", "decor_extras", "home_fixed", "christmas", "kids_rooms", "town", "master_wardrobes"]


def all_families():
    families = []
    for name in FAMILY_MODULES:
        try:
            module = importlib.import_module("families." + name)
        except ModuleNotFoundError as error:
            print("[olh] family module %s not available: %s" % (name, error))
            continue
        families.extend(module.FAMILIES)
    return families


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0  # no .blend1 backups


def validate(obj, family):
    issues = []
    mesh = obj.data
    if obj.matrix_world != obj.matrix_world.Identity(4):
        issues.append("transform is not identity")
    xs = [v.co.x for v in mesh.vertices]
    ys = [v.co.y for v in mesh.vertices]
    zs = [v.co.z for v in mesh.vertices]
    if not xs:
        return {"issues": ["empty mesh"]}
    dims = (max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs))
    if abs(min(zs)) > 0.001:
        issues.append("bottom is not at z=0 (%.4f)" % min(zs))
    if abs((max(xs) + min(xs)) / 2) > 0.01 or abs((max(ys) + min(ys)) / 2) > 0.01:
        issues.append("footprint not centred")
    target = family["target"]
    tol = family.get("tolerance", 0.15)
    for axis, (have, want) in enumerate(zip(dims, target)):
        if want is None:
            continue
        if abs(have - want) > want * tol + 0.005:
            issues.append("size %s %.3f vs target %.3f" % ("XYZ"[axis], have, want))
    mesh.calc_loop_triangles()
    tris = len(mesh.loop_triangles)
    if tris > family["tri_budget"]:
        issues.append("triangles %d over budget %d" % (tris, family["tri_budget"]))
    if not mesh.materials or any(m is None for m in mesh.materials):
        issues.append("missing material")
    zero = sum(1 for p in mesh.polygons if p.area < 1e-9)
    if zero:
        issues.append("%d zero-area faces" % zero)
    return {
        "dims": [round(d, 3) for d in dims],
        "tris": tris,
        "materials": [m.name for m in mesh.materials],
        "issues": issues,
    }


def export_glb(obj, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    for other in bpy.context.view_layer.objects:
        other.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True,
                              export_apply=True, export_yup=True, export_materials="EXPORT",
                              export_cameras=False, export_lights=False, export_extras=False)


def export_objects(objects, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    for other in bpy.context.view_layer.objects:
        other.select_set(False)
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True,
                              export_apply=True, export_yup=True, export_materials="EXPORT",
                              export_cameras=False, export_lights=False, export_extras=False)


def look_at(cam, target):
    direction = Vector(target) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def render_sheet(objs, labels, path):
    scene = bpy.context.scene
    # Lay the variants out in a row with a gap; .blend keeps this layout.
    max_h = max(o.dimensions.z for o in objs)
    max_d = max(o.dimensions.y for o in objs)
    gap = max(0.15, max(o.dimensions.x for o in objs) * 0.25)
    text_size = max(0.05, min(0.16, max_h * 0.12))
    x = 0.0
    centres = []
    for obj, label in zip(objs, labels):
        slot = max(obj.dimensions.x, len(label) * text_size * 0.62)
        obj.location.x = x + slot / 2
        centres.append(x + slot / 2)
        x += slot + gap
    total_w = x - gap
    for obj in objs:
        obj.location.x -= total_w / 2
    label_mat = olh_kit.material("charcoal")
    for obj, label, cx in zip(objs, labels, centres):
        curve = bpy.data.curves.new("label_" + obj.name, "FONT")
        curve.body = label
        curve.size = text_size
        curve.align_x = "CENTER"
        text = bpy.data.objects.new("label_" + obj.name, curve)
        text.location = (cx - total_w / 2, -max_d / 2 - text_size * 1.6, text_size * 0.3)
        text.rotation_euler = (math.radians(90), 0, 0)
        curve.materials.append(label_mat)
        scene.collection.objects.link(text)
    # Ground.
    ground_mesh = bpy.data.meshes.new("ground")
    ground = bpy.data.objects.new("ground", ground_mesh)
    import bmesh
    bm = olh_kit.box((total_w + 4, max_d + 6, 0.01), (0, 0, -0.005))
    bm.to_mesh(ground_mesh)
    bm.free()
    ground_mesh.materials.append(olh_kit.material("cream"))
    scene.collection.objects.link(ground)
    # Camera: orthographic three-quarter view.
    cam_data = bpy.data.cameras.new("sheet_cam")
    cam_data.type = "ORTHO"
    cam = bpy.data.objects.new("sheet_cam", cam_data)
    scene.collection.objects.link(cam)
    target = Vector((0, 0, max_h * 0.4))
    elevation = math.radians(22)
    azimuth = math.radians(-20)
    dist = 30.0
    cam.location = target + dist * Vector((math.sin(-azimuth) * math.cos(elevation) * -1,
                                            -math.cos(azimuth) * math.cos(elevation),
                                            math.sin(elevation)))
    look_at(cam, target)
    aspect = 2.6
    cam_data.ortho_scale = max(total_w * 1.12, (max_h + text_size * 4) * aspect * 1.25)
    cam_data.clip_end = 100.0
    scene.camera = cam
    scene.render.engine = "BLENDER_WORKBENCH"
    shading = scene.display.shading
    shading.light = "STUDIO"
    shading.color_type = "MATERIAL"
    shading.show_shadows = True
    shading.show_cavity = True
    shading.cavity_type = "WORLD"
    scene.display.shadow_focus = 0.6
    scene.render.resolution_x = 1600
    scene.render.resolution_y = int(1600 / aspect)
    scene.render.film_transparent = False
    scene.world = bpy.data.worlds.new("sheet_world")
    scene.world.color = (0.93, 0.89, 0.83)
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.quality = 88
    scene.render.filepath = path
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.render.render(write_still=True)


def build_family(family, render=True):
    reset_scene()
    scene = bpy.context.scene
    objs, labels, entries = [], [], []
    for variant in family["variants"]:
        coll = bpy.data.collections.new(variant["id"])
        scene.collection.children.link(coll)
        asset = olh_kit.Asset(variant["id"])
        asset.split_doors = family.get("type", family["family"]) in ("wardrobe", "wardrobe_wide")
        variant["build"](asset)
        obj = asset.finish(coll, family.get("smooth_angle", 40.0))
        doors = {}
        if asset.door_objects:
            doors_rel = "assets/models/%s/doors/%s_doors.glb" % (family["category"], variant["id"])
            export_objects([o for o, _ in asset.door_objects], os.path.join(PROJECT, doors_rel))
            doors = {"res_path": "res://" + doors_rel, "swing": [s for _, s in asset.door_objects]}
            for leaf_obj, _ in asset.door_objects:
                leaf_obj.hide_render = True
            obj.select_set(False)
        report = validate(obj, family)
        glb_rel = "assets/models/%s/%s.glb" % (family["category"], variant["id"])
        export_glb(obj, os.path.join(PROJECT, glb_rel))
        objs.append(obj)
        labels.append(variant["id"])
        entries.append({
            "id": variant["id"],
            "name": variant["name"],
            "family": family["family"],
            "group": family["group"],
            "type": family.get("type", family["family"]),
            "style": variant.get("style", family.get("style", "core")),
            "category": family["category"],
            "room": family["room"],
            "replaces": family["replaces"],
            "priority": family["priority"],
            "description": variant["desc"],
            "blend": "assets/blender/%s/%s.blend" % (family["category"], family["family"]),
            "glb": glb_rel,
            "res_path": "res://" + glb_rel,
            "size_m": report.get("dims"),
            "target_m": family["target"],
            "triangles": report.get("tris"),
            "materials": report.get("materials"),
            "collision": family.get("collision", "box"),
            "issues": report["issues"],
            "front": "+Z (Godot) / -Y (Blender)",
            "origin": "bottom centre",
            "notes": variant.get("notes", family.get("notes", "")),
            "anchors": asset.anchors or variant.get("anchors", family.get("anchors", {})),
        })
        if doors:
            entries[-1]["doors"] = doors
        status = "OK" if not report["issues"] else "ISSUES " + "; ".join(report["issues"])
        print("[olh] %-26s %s tris=%s dims=%s" % (variant["id"], status, report.get("tris"), report.get("dims")))
    preview_rel = "docs/asset_previews/%s.jpg" % family["family"]
    if render:
        try:
            render_sheet(objs, labels, os.path.join(PROJECT, preview_rel))
        except Exception as error:  # keep going: the sheet is only for people
            print("[olh] render failed for %s: %s" % (family["family"], error))
            preview_rel = None
    for entry in entries:
        entry["preview"] = preview_rel
    blend_path = os.path.join(PROJECT, entries[0]["blend"])
    os.makedirs(os.path.dirname(blend_path), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=blend_path, compress=True)
    return entries


def update_manifest(new_entries, families_built):
    data = {"version": 1, "assets": []}
    if os.path.exists(MANIFEST):
        with open(MANIFEST, encoding="utf-8") as handle:
            data = json.load(handle)
    keep = [a for a in data["assets"] if a["family"] not in families_built]
    assets = keep + new_entries
    assets.sort(key=lambda a: (a["category"], a["family"], a["id"]))
    ids = [a["id"] for a in assets]
    duplicates = {i for i in ids if ids.count(i) > 1}
    if duplicates:
        raise RuntimeError("Duplicate asset ids: %s" % sorted(duplicates))
    data["assets"] = assets
    data["generated"] = time.strftime("%Y-%m-%d %H:%M")
    data["conventions"] = {
        "units": "metres",
        "up": "+Y (glTF/Godot)",
        "front": "+Z in Godot (-Y in Blender), the KayKit convention VillaFurniture._add_model expects",
        "origin": "bottom centre of the footprint",
    }
    os.makedirs(os.path.dirname(MANIFEST), exist_ok=True)
    with open(MANIFEST, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(data, handle, indent=1)
        handle.write("\n")


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    render = "--no-render" not in argv
    wanted = [a for a in argv if not a.startswith("--")]
    families = all_families()
    if "--all" not in argv:
        families = [f for f in families if f["family"] in wanted or f["group"] in wanted]
    if not families:
        print("[olh] no families selected")
        return
    built, entries, failed = [], [], []
    for family in families:
        try:
            entries.extend(build_family(family, render))
            built.append(family["family"])
        except Exception as error:
            import traceback
            traceback.print_exc()
            failed.append(family["family"])
            print("[olh] FAILED family %s: %s" % (family["family"], error))
    update_manifest(entries, built)
    print("[olh] built %d families, %d assets; failed: %s" % (len(built), len(entries), failed or "none"))


main()
