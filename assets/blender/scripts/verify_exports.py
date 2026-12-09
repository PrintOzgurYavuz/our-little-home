"""Re-imports every GLB listed in assets/models/asset_library.json into an
empty scene and compares it with what the builder recorded.

  blender -b --factory-startup --python assets/blender/scripts/verify_exports.py [-- --unchecked]

--unchecked only re-imports assets whose check is missing or failed (new ones).

Writes validation.blender_reimport into the manifest ("ok" or the problems).
"""

import json
import os

import bpy

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "..", ".."))
MANIFEST = os.path.join(PROJECT, "assets", "models", "asset_library.json")


def check(entry):
    problems = []
    path = os.path.join(PROJECT, entry["glb"])
    if not os.path.exists(path):
        return ["file missing"]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    others = [o for o in bpy.context.scene.objects if o.type not in ("MESH", "EMPTY")]
    if len(meshes) != 1:
        problems.append("%d mesh objects" % len(meshes))
    if others:
        problems.append("extra objects: %s" % [o.type for o in others])
    if not meshes:
        return problems
    obj = meshes[0]
    if obj.name != entry["id"]:
        problems.append("object named %s" % obj.name)
    depsgraph = bpy.context.evaluated_depsgraph_get()
    mesh = obj.evaluated_get(depsgraph).to_mesh()
    world = obj.matrix_world
    pts = [world @ v.co for v in mesh.vertices]
    mins = [min(p[i] for p in pts) for i in range(3)]
    maxs = [max(p[i] for p in pts) for i in range(3)]
    dims = [maxs[i] - mins[i] for i in range(3)]
    for axis in range(3):
        if abs(dims[axis] - entry["size_m"][axis]) > 0.002:
            problems.append("size %s %.3f vs %.3f" % ("XYZ"[axis], dims[axis], entry["size_m"][axis]))
    if abs(mins[2]) > 0.002:
        problems.append("bottom at %.4f" % mins[2])
    if abs((mins[0] + maxs[0]) / 2) > 0.011 or abs((mins[1] + maxs[1]) / 2) > 0.011:
        problems.append("not centred")
    mesh.calc_loop_triangles()
    if len(mesh.loop_triangles) != entry["triangles"]:
        problems.append("triangles %d vs %d" % (len(mesh.loop_triangles), entry["triangles"]))
    names = sorted(m.name for m in obj.data.materials if m)
    if names != sorted(entry["materials"]):
        problems.append("materials %s" % names)
    if any(img.size[0] == 0 for img in bpy.data.images):
        problems.append("missing texture")
    obj.evaluated_get(depsgraph).to_mesh_clear()
    return problems


def main():
    import sys
    only_new = "--unchecked" in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    with open(MANIFEST, encoding="utf-8") as handle:
        data = json.load(handle)
    bad = 0
    for entry in data["assets"]:
        if only_new and (entry.get("validation") or {}).get("blender_reimport") == "ok":
            continue
        problems = check(entry)
        entry.setdefault("validation", {})["blender_reimport"] = "ok" if not problems else "; ".join(problems)
        bad += bool(problems)
        print("[verify] %-24s %s" % (entry["id"], "ok" if not problems else problems))
    with open(MANIFEST, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(data, handle, indent=1)
        handle.write("\n")
    print("[verify] %d assets, %d with problems" % (len(data["assets"]), bad))


main()
