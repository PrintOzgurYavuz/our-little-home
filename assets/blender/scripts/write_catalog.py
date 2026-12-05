"""Writes docs/ASSET_CATALOG.md from assets/models/asset_library.json.

  python assets/blender/scripts/write_catalog.py [--godot "passed 2026-12-05"]
"""

import json
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "..", ".."))
MANIFEST = os.path.join(PROJECT, "assets", "models", "asset_library.json")
CATALOG = os.path.join(PROJECT, "docs", "ASSET_CATALOG.md")

ORDER = ["special", "furniture", "appliances", "decor", "plants", "outdoor"]


def size_text(size):
    if not size:
        return "?"
    return "%.2f × %.2f × %.2f" % (size[0], size[1], size[2])


def main():
    godot = "not run"
    if "--godot" in sys.argv:
        godot = sys.argv[sys.argv.index("--godot") + 1]
    with open(MANIFEST, encoding="utf-8") as handle:
        data = json.load(handle)
    assets = data["assets"]
    families = {}
    for entry in assets:
        families.setdefault(entry["family"], []).append(entry)
    lines = [
        "# Asset catalog",
        "",
        "Generated from `assets/models/asset_library.json` by",
        "`assets/blender/scripts/write_catalog.py`; do not edit by hand.",
        "",
        "- Assets: **%d** in **%d** families (manifest written %s)." % (len(assets), len(families), data.get("generated", "?")),
        "- Conventions: metres; Godot +Y up; front faces Godot +Z (Blender −Y);"
        " origin at the bottom centre of the footprint; one mesh per GLB, no",
        "  collision inside (see the collision column). Sizes below are W × D × H in",
        "  metres (Godot X × Z × Y).",
        "- Validation columns:",
        "  - *Blender*: `verify_exports.py` re-imported the GLB and compared size,",
        "    triangles, materials and origin.",
        "  - *Godot*: `tests/asset_library_test.tscn` imported, instanced and measured",
        "    every GLB (%s)." % godot,
        "- Not one of these is placed in the villa yet; the game looks as before.",
        "",
        "Contents:",
        "",
    ]
    ordered = sorted(families.items(), key=lambda item: (ORDER.index(item[1][0]["category"]), item[0]))
    for family, entries in ordered:
        lines.append("- [%s](#%s) (%d)" % (family, family.replace("_", "-"), len(entries)))
    lines.append("")
    for family, entries in ordered:
        first = entries[0]
        lines += [
            "## %s" % family,
            "",
            "- Category `%s`, priority P%d, room: %s." % (first["category"], first["priority"], first["room"]),
            "- Replaces: %s." % first["replaces"],
            "- Blender source: `%s`." % first["blend"],
        ]
        if first.get("preview"):
            lines.append("- Contact sheet: [%s](%s)" % (os.path.basename(first["preview"]), os.path.relpath(os.path.join(PROJECT, first["preview"]), os.path.dirname(CATALOG)).replace("\\", "/")))
        if first.get("notes"):
            lines.append("- Note: %s" % first["notes"])
        anchors = first.get("anchors") or {}
        if anchors:
            lines.append("- Anchors: %s." % ", ".join("%s %.2f m" % (k, v) for k, v in anchors.items()))
        lines += [
            "",
            "| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |",
            "|---|---|---|---|---|---|---|---|",
        ]
        for entry in entries:
            status = "generated" if not entry.get("issues") else "issues: " + "; ".join(entry["issues"])
            blender = (entry.get("validation") or {}).get("blender_reimport", "not run")
            godot_cell = "ok" if godot.startswith("passed") else godot
            lines.append("| `%s` | %s | %s | %d | %s | %s | %s | %s |" % (
                entry["id"], entry["name"], size_text(entry.get("size_m")), entry.get("triangles", 0),
                entry.get("collision", ""), status, blender, godot_cell))
        lines.append("")
        for entry in entries:
            extra = entry.get("anchors") if entry.get("anchors") and entry.get("anchors") != anchors else None
            lines.append("- `%s` (`%s`): %s%s" % (entry["id"], entry["glb"], entry["description"],
                                                 (" Anchors: %s." % extra) if extra else ""))
        lines.append("")
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines))
    print("wrote", CATALOG, len(assets), "assets")


main()
