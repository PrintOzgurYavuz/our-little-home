# Blender asset generation log

## Setup (5 Dec 2026)

- **Tools.** Blender 5.3.0 (`C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`),
  run headless with `-b --factory-startup`, and Godot 4.7.2.
- **Plan.** [BLENDER_ASSET_VARIATION_PLAN.md](BLENDER_ASSET_VARIATION_PLAN.md)
  was written before any modelling.
- **Pipeline** (all under `assets/blender/scripts/`):

  | File | Role |
  |---|---|
  | `olh_kit.py` | bmesh primitives, shared palette, finishing |
  | `parts.py` | reusable seats, tables, cabinets, beds, lamps, plants |
  | `families/*.py` | the designs: cameras, living, kitchen, bedroom, decor, outdoor |
  | `build_library.py` | builds, validates, exports GLB, saves `.blend`, renders the sheet, writes the manifest |
  | `verify_exports.py` | re-imports every GLB and compares it with the manifest |
  | `write_catalog.py` | writes `docs/ASSET_CATALOG.md` from the manifest |

- **Rebuild everything:**
  `blender -b --factory-startup --python assets/blender/scripts/build_library.py -- --all`,
  then `verify_exports.py`, then Godot `--import`,
  `tests/asset_library_test.tscn` and `write_catalog.py --godot "passed <date>"`.
  A full build takes under a minute.

## Batches

| # | Batch | Families (variants) | Result |
|---|---|---|---|
| 1 | Cameras | camera (5) | built and validated |
| 2 | Living | sofa (4), armchair (4), coffee_table (3), tv_unit (3), television (3) | built and validated |
| 3 | Kitchen and dining | refrigerator (3), dining_table (3), dining_chair (4), bar_stool (3) | built and validated |
| 4 | Bedrooms and study | bed_double (4), bed_single (3), nightstand (3), wardrobe (3), dresser (3), bookshelf (3), desk (3), desk_chair (3) | built and validated |
| 5 | Decor, lighting, bath, hall | floor_lamp (4), table_lamp (4), rug (4), plant (5), flower_vase (4), vase (3), console_table (3), wall_mirror (3), coat_stand (2), vanity (3), toy (3) | built and validated |
| 6 | Outdoor | bbq (3), garden_sofa (3), garden_armchair (2), garden_chair (3), garden_table (3), garden_lounger (3), planter (3), parasol (2), garden_lantern (3) | built and validated |

**Total:** 123 models in 38 families. No family failed.

## Problems found and what was done

- **Metal too dark.** Chrome, stainless, brass and black metal were fully
  metallic and rendered nearly black without an environment to reflect.
  Metallic is now 0.35–0.55 so they read in plain light (Godot rooms have
  no reflection probes either).
- **Props on furniture.** A plant, soundbar, vase and dish on top of a few
  pieces pushed their heights over the family size. The villa's
  `_add_room_decor()` already adds such props, so furniture is now shipped
  bare.
- **Individual designs fixed after the first contact sheets:**
  - `dining_chair_03`: the bentwood back looked broken; it is now two
    clean arches.
  - `bookshelf_03`: the cube unit was closed in front; it is now open
    cubbies built from boards.
  - `plant_03`: lower and wider than a floor plant; it now has stems and
    upright leaves.
  - `plant_04`: the olive crown read as a hollow ring; it is now a filled
    crown with branches.
  - `floor_lamp_02`: the arc barely curved; it is now a true arc.
- **Zero-area faces** from bevel clamping in one cabinet. The finisher now
  deletes faces under 1e-9 m².
- **Godot import stopped** on the `.blend` sources: "Blender path is
  invalid … headless", and no GLB was imported. Fixed with
  `assets/blender/.gdignore`, so Godot only sees the GLBs.
- **File size.**
  - Contact sheets were 1.4 MB PNGs (52 MB in all); they are now JPEG,
    1600 px.
  - Blender wrote `.blend1` backups on re-save. These were deleted, and the
    builder turns that off.
- **Godot imported the contact sheets** as game textures (and errored on
  them); `docs/asset_previews/.gdignore` keeps them out.
- **`asset_library_test` crashed on quit** about half the time (exit 139,
  "Thread object is being destroyed"). The cause was outside the asset
  library: the game restores the saved sign-in on start with a background
  unlock thread, and this short test quit before that thread was done. The
  test now turns `SessionManager.session_restore_enabled` off, since it
  only reads files; it ran clean 4 times out of 4.
- **Label letters** with descenders sank into the ground plane on the
  sheets; labels are now lifted.

## Validation (final run)

- **Builder checks** for every asset:
  - one object per id;
  - identity transform;
  - bottom at z = 0;
  - centred footprint;
  - size within the family tolerance;
  - triangle budget;
  - materials on every slot;
  - no zero-area faces.

  Result: 123 / 123 clean.
- **`verify_exports.py`**, after re-importing each GLB: one mesh named as
  the id, same size (±2 mm), bottom at 0, centred, same triangle count,
  same material names, no missing textures. Result: 123 / 123 ok.
- **Godot 4.7.2.** `--import` brought in all 123 GLBs, with no errors after
  the `.gdignore`. `tests/asset_library_test.tscn` loads, instances and
  measures every asset against the manifest (Blender X/Y/Z = Godot X/Z/Y):
  passed, 123 assets.
- **Not proven by these checks:** how the models look in the game. Visual
  quality was judged only from the Blender contact sheets in
  `docs/asset_previews/`. That uses Workbench rendering, which differs from
  Godot's lighting.
