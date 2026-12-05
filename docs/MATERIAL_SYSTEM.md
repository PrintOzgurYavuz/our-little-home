# Object material system

This system lets the player change the materials of individual furniture and decor pieces in the game. It works alongside the Decorate mode, which handles walls and floors per room.

## What was found (audit, 5 December 2026)

- The asset library has **898 Blender-made models** (`assets/models/**/*.glb`), listed in `assets/models/asset_library.json`.
  - Every model is built from **one shared palette of 106 named materials**: `PALETTE` in `assets/blender/scripts/olh_kit.py`.
  - Godot imports the models with their materials embedded, and keeps the Blender names. For example, `sofa_01` has four surfaces: `wood_mid`, `linen`, `pink_fabric` and `ochre`.
  - The materials are plain colours with roughness and metallic values, and no textures.
- **None of these 898 models are in the villa yet.**
  - The villa's furniture is KayKit CC0 models (`assets/models/kaykit_furniture`, placed by `scripts/house/villa_furniture.gd`) plus shapes drawn in code.
  - Each KayKit model uses a single texture atlas (`furniturebits_texture`), so its parts cannot be told apart by material.
- Walls and floors already have their own system: `content/finishes.json`, `villa_decor.gd` and `decor.json`. This new system leaves it alone.
- Saving: `SaveManager` writes each store atomically through `_write_document_store`, which writes to a `.tmp` file and keeps a `.bak` copy.
  - Each home has its own files (`user://` for this device, `user://homes/<id>/` for a shared home).
  - Memories, letters, settings and decor each have their own file. The new store follows the same pattern and touches none of them.

## Architecture

```
content/materials.json            library + slot rules (made by tools/make_materials.py)
scripts/customization/
  material_library.gd             loads the library, builds one shared Material per id,
                                  decides a slot's category, checks compatibility
  asset_catalog.gd                read-only asset_library.json lookup (names, kinds)
  customizable_object.gd          CustomizableObject: a placed model with material slots
  customize_target.gd             CustomizeTarget: the aimable box; interact opens the panel
scripts/ui/material_panel.gd      MaterialPanel: slot list, category filter, swatches,
                                  Keep / Undo / All original / Close
SaveManager                       object_materials.json per home
UIManager                         open/close/is_open, Esc closes it, blocks movement
```

### Material library (`content/materials.json`)

- **12 categories, 107 materials:**

  | Category | Materials |
  |---|---|
  | wood | 14 |
  | painted and lacquer | 16 |
  | fabric | 18 |
  | leather | 7 |
  | metal | 10 |
  | stone | 8 |
  | ceramic | 7 |
  | glass | 5 |
  | plastic and laminate | 7 |
  | concrete | 4 |
  | rattan and fibre | 6 |
  | decorative | 5 |

- Each material is built **once** and shared: two navy velvet sofas use the same `Material` resource.
  - Wood, fabric, leather, stone, concrete and fibre materials borrow a faint relief from the CC0 normal maps already in `assets/textures`. The relief uses object-space triplanar mapping, so it moves with the object.
  - Glass materials are see-through.
- **Slot rules** (`source_materials`) cover all 106 palette names. Each name is one of three things:
  - A category, for example `oak` → wood.
  - `auto`: colour names used both for upholstery and for paint, such as `cream` or `sage`. These become **fabric** on soft furniture (sofa, armchair, bed, rug, chair, …) and **painted** everywhere else.
  - Locked (`null`): light bulbs and screens (they glow), plants, books, mirrors and camera parts.
  - `shade` (lamp shades, added on 5 December 2026): a slot-only category.
    - It accepts fabric, paint and fibre.
    - The shade shows a glowing copy of the chosen material (`MaterialLibrary.get_glow_material`). The copy is as bright as the imported shade, so the lamp keeps glowing in its new colour.
- A material name the rules do not know (a future model) is guessed from how it looks:
  - glowing → locked
  - see-through → glass
  - metallic → metal
  - otherwise fabric or painted
- **Compatibility** (`slot_compatibility`) lists which library categories each slot category accepts:

  | Slot | Accepts |
  |---|---|
  | wood | wood, painted |
  | fabric | fabric, leather |
  | metal | metal, painted |
  | glass | glass |
  | … | see the file |

- To add materials or rules, edit `tools/make_materials.py`, then run it:
  `python tools/make_materials.py content/materials.json`

### CustomizableObject

- **Slots** come from the model itself. Every surface that uses a material belongs to the slot with that material's name, whichever mesh the surface is on.
  - Blender suffixes such as `.001` are removed.
  - The slot's category comes from the rules.
- **Changes are per-instance surface overrides** (`MeshInstance3D.set_surface_override_material`):
  - The imported scene, its meshes and its materials are never edited.
  - Two copies of one model can wear different materials.
  - "Original" puts back whatever override the scene had before (usually none).
- **Preview** shows at once without saving. `keep_changes()` saves, and `discard_preview()` goes back to the saved look.
- **Saved choices are applied when the object enters the tree, and again whenever SaveManager reports a change.**
  - Saved slots that the model no longer has are skipped, and so are materials that no longer exist or fit. They stay in the file.
- `CustomizableObject.from_asset(object_id, asset_id)` builds one from any library asset.
- With `add_interaction` (on by default), the object adds a `CustomizeTarget` box on collision layer 1. The player's interaction ray already looks there.

### Saving (`object_materials.json`)

```json
{"schema_version": 1,
 "objects": {"villa:sofa": {"asset_id": "sofa_01",
                            "slots": {"linen": "fabric_velvet_navy"},
                            "updated_at": "2026-12-05T14:00:00"}}}
```

- **Where it lives:**
  - This device: `user://object_materials.json`.
  - A shared home: `user://homes/<id>/object_materials.json`. Switching homes reloads it and repaints live objects.
- **Writing:** writes are atomic and keep a `.bak` copy. A damaged file is never overwritten:
  - If a backup exists, the game loads it and treats the store as read-only.
  - If not, every object keeps its original look.
- **Ids are checked:**
  - object ids: `^[a-z0-9][a-z0-9_.:-]{0,63}$`
  - slot ids: `^[a-z0-9_]{1,48}$`
  - material ids must exist in the library
  - at most 32 slots per object
- **Unknown material ids** already in the file are kept, so an older game does not lose a newer game's choices.
- **Future sync:** each object is its own record with `updated_at`. A later Supabase sync can merge per object (last writer wins) without changing the format.
- **No other store changes.** Memories, letters, photo placement, settings and decor files are untouched. Only `set_active_home` also reloads this store.

### Interface

- **To open:** aim at a customisable piece and press **E**.
- **Panel contents:**
  - the object's name
  - a slot list (for example "Fabric (linen) · 2 parts")
  - a filter: "All suitable materials" or one suitable category
  - swatches, with "Original" first
- **Buttons:**
  - **Keep this look**
  - **Undo** (back to the kept look)
  - **All original** (previews the original on every slot; press Keep to save it)
  - **Close** (or Esc), which drops anything not kept
- While the panel is open, the mouse is free and the player cannot move or interact.

## Tests

`tests/material_customization_test.tscn` uses its own file under `user://cache/material_test/`. It covers:

- **Library:** it loads; every category exists; every material builds once and is shared; glass is see-through; every imported palette name has a rule.
- **Slot rules:** locked parts stay locked; `auto` names become fabric on a sofa and paint on a sideboard; compatibility is checked.
- **Slots and assignment:**
  - Slots are found correctly on `sofa_01`, `table_lamp_01` and `armchair_industrial_01`.
  - Assignment shows the library material and leaves the imported mesh material untouched.
- **Independence:** an identical second object does not change; two objects with one material share one resource.
- **Refusals:** wrong categories and unknown slots are refused.
- **Saving and loading:**
  - Choices are kept on disk with the asset id and `updated_at`.
  - A new copy of the same object restores them.
  - Saved changes reach live objects.
  - "Original" removes the object from the file.
  - Unknown ids are kept but not shown.
- **Store safety:** bad ids are refused and nothing is written; a damaged file falls back to its `.bak` and becomes read-only; a damaged file with no copy is never overwritten.
- **Panel:** opening, slot switching, the swatch count, refusal, preview, Close undoes, Keep saves, Undo.
- **Regression:** memory paths and room finishes are unchanged after saving.

The test fails when the material-applying line is broken on purpose (checked once: 5 failures).

## Trying it by hand in Godot

1. **Open the sandbox.**
   - Open the project in Godot 4.7.2.
   - Open `tools/material_sandbox.tscn` and press **F6** (Run Current Scene).
   - From a terminal you can also run:
     ```
     godot --path . --scene res://tools/material_sandbox.tscn
     ```
   - The real game starts, and seven library pieces stand on the terrace: two identical sofas, a leather sling chair, a coffee table, an emerald velvet sofa, a table lamp and a sideboard.
   - The player starts on the lawn, facing them.
   - Choices are saved to `user://cache/material_sandbox/object_materials.json`, never to the real save.
2. **Open the panel.** Walk up to a sofa and look down at the seat. The prompt reads "Change the materials of the …". Press **E**.
3. **Try materials.**
   - Pick a slot, then click swatches. The sofa changes at once; the identical sofa next to it does not.
   - Switch the filter to "Leather" on a fabric slot. Leather is allowed there.
4. **Keep, undo, close.**
   - Press **Keep this look**.
   - Try another swatch, then press **Undo**. The kept look returns.
   - Press **Close** or **Esc**.
5. **Check it was saved.** Quit and run the sandbox again. The kept look is still there.
6. **Reset.** Press **All original**, then **Keep**, to clear a piece.
7. **Take screenshots.** To save screenshots and an automatic aim check instead of playing, run:
   ```
   godot --path . --scene res://tools/material_sandbox.tscn -- <output folder>
   ```

## Known limitations

- **Only pieces chosen in Furnish are customisable in the villa.** Since 5 December 2026, Furnish (`docs/FURNITURE_SYSTEM.md`) places library models at the villa's furniture places as `CustomizableObject`s with the id `<place>:<asset>`. Its "Change materials" button opens this panel. The original KayKit pieces stay as they are.
- **The KayKit pieces in the villa cannot be customised per part** (one texture atlas). They could get a single "whole piece" slot, but that would flatten their detail, so it was not done.
- **Bulbs, screens and fire stay locked.** Lamp shades can change since 5 December 2026 and keep glowing.
- **Colours look brighter in direct sun** on the terrace than in the warm indoor light. Judge colours indoors.
- **Hard-to-reach surfaces.** The aim box covers the whole piece, and the eye is about 2.4 m above the terrace floor. Low or far pieces need the player to look well down. The automatic aim check stood 1.6 m from the sofa and looked 50° down.
- **No sync yet.** Object choices stay on this device, like Decorate. They are not synced to the partner's device.

## Next steps

1. Done on 5 December 2026: Furnish places library pieces in the villa (`docs/FURNITURE_SYSTEM.md`).
2. Optional: a "whole piece" tint slot for KayKit models, or retire them.
3. Done: lamp shades change and keep glowing (`shade` slots).
4. Sync `object_materials.json` and `decor.json` with Supabase per record, using `updated_at`.
5. Patterned materials (stripes, check, terrazzo) through the existing `finish_pattern.gdshader`, in object space.
