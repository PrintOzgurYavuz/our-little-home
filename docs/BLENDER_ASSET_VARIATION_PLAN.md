# Blender asset variation plan

Status:
- This plan was written on 5 Dec 2026, before any model was made. It is
  the reference for `assets/blender/scripts/` and `docs/ASSET_CATALOG.md`.
- Built the same day: 123 models in 38 families, the families exactly as
  in the table below.
- Results: [BLENDER_ASSET_GENERATION_LOG.md](BLENDER_ASSET_GENERATION_LOG.md).

## 1. The project's visual style today

- **How the world is built.** Everything is generated in code at start-up;
  nothing is placed in the editor.
  - Architecture: `villa_ground_floor.gd`, `villa_exterior.gd`.
  - Furniture: `villa_furniture.gd`.
  - Garden: `villa_garden_extras.gd`.
  - Paintings and the TV: `villa_artworks.gd`.
- **Furniture models.**
  - About 45 layout pieces use **KayKit Furniture Bits** (CC0 glTF, in
    `assets/models/kaykit_furniture/`), chosen through
    `VillaFurniture.MODEL_FOR_ID`. These cover the sofa, armchairs, tables,
    chairs, stools, beds, cabinets, rugs, lamps and cacti.
  - Everything else is drawn from boxes, cylinders and spheres: the kitchen
    run, fridge, island, wardrobes, bookshelf, TV unit, console, vanity,
    bath, shower, toilet, coat stand, towel stand, BBQ, loungers, garden
    sofa, pergola dressing and the photo camera.
- **Look.**
  - Low-poly and soft: KayKit shapes have rounded cushions and chunky
    proportions.
  - Mostly flat colours. Wood is tinted ambientCG `Wood098`; plaster and
    tiles use triplanar textures.
  - Warm interior light from orange point lights.
- **Palette** (`scripts/house/house_materials.gd`, about 140 named
  materials). The ones furniture uses:

  | Group | Colours |
  |---|---|
  | Wood | light, dark, trim, oak |
  | Fabric | linen `0.79 0.73 0.64`, sofa sage `0.39 0.48 0.43`, pink fabric `0.93 0.66 0.72`, navy `0.17 0.22 0.33`, velvet `0.55 0.62 0.55`, plush `0.72 0.52 0.38`, fabric rose `0.73 0.56 0.55` |
  | Accents | ochre `0.70 0.49 0.28`, terracotta `0.57 0.32 0.24`, ceramic `0.69 0.47 0.34`, ceramic white, brass `0.78 0.62 0.32` |
  | Metals | charcoal, metal `0.25 0.29 0.27`, stainless, chrome |
  | Plants | leaf `0.31 0.46 0.34`, leaf light, flower pink |
  | Other | wicker `0.70 0.56 0.36`, cream white paint `0.95 0.93 0.90`, lamp glow |

  This matches the brief: warm beige and cream, soft brown wood, muted
  pink, warm orange and desaturated green.

## 2. Discovered inventory

**Source 1: the layout.** `content/architecture/villa_layout.json` has 89
`furniture` entries, in plan metres with x east, y south and z up. Their
footprints and heights are below.

- **Living** (floor 0): rug_living 4.0×3.5; sofa 2.4×0.95 h0.85;
  coffee_table 1.2×0.7 h0.4; armchair_w and armchair_e 0.9×0.9 h0.8;
  sideboard 1.6×0.45 h0.75; plant_l1 and plant_l2 0.5×0.5 h0.9;
  tv_unit 1.8×0.45 h0.5; floorlamp_living 0.35 h1.6.
  - TV: wall art `A01_living_tv`, 1.45×0.83, frame "tv".
- **Kitchen and dining**: counter_east 4.8×0.65 h0.9; fridge 1.26×0.65
  h2.05 (double door, magnet photo doors); island 2.6×1.2 h0.9;
  stool1–3 0.35 seat h0.65; dining_table 2.4×1.0 h0.75; chair_d1–4 0.4
  seat h0.45.
- **Study**: desk 2.6×0.7; desk_chair 0.5; bookshelf 1.5×0.45 h2.0;
  rug_study; floorlamp_study; side_table_study 0.45 h0.5; dresser_study
  0.7×0.45 h0.8; reading_armchair.
- **Hall** (floor 0): shoe_bench 1.0×0.4 h0.45; console_hall0 1.2×0.4
  h0.8; coat_stand 0.4 h1.8; plant_hall; rug_hall_entry and rug_hall_e.
  - Hall mirror: wall art `A09_hall_mirror`, 0.6×0.9.
- **WC**: toilet_wc; sink_wc 0.6×0.42 h0.85.
- **Master** (floor 1): bed_master 2.0×2.2 h0.5; nightstand_l and
  nightstand_r 0.5 h0.5; wardrobe_master 2.6×0.6 h2.1; desk_master
  1.4×0.6; chair_master; dresser_master 1.2×0.5 h0.85; armchair_master;
  floorlamp_master; rug_master and rug_master_corner; bench_master 1.6×0.45
  h0.45; plant_master.
- **Girl's room**: bed_girl 2.0×1.4 h0.75; nightstand_girl; lamp_girl 0.31
  h0.42 (on the nightstand); rug_girl; armchair_girl; floorlamp_girl;
  chair_girl; desk_girl 1.5×0.9; wardrobe_girl 1.0×0.6 h2.1; shelf_girl
  (wall shelf); plant_girl 0.4 h0.55; teddy bear (procedural).
- **Boy's room**: bed_boy 2.0×1.6; nightstand_boy_a and nightstand_boy_b;
  lamp_boy; rug_boy; chair_boy; desk_boy; wardrobe_boy 0.9×0.6;
  shelf_boy 1.4×0.35 h1.0; ball_boy 0.22; plant_boy.
- **Ensuite**: bathtub 1.7×0.8 h0.55; shower_base 1.3×1.3; toilet;
  vanity 2.0×0.65 h0.85; rug_bath; towel_stand 0.55×0.3 h1.0;
  laundry_basket 0.45 h0.55; plant_bath.
- **Upper hall**: rug_uphall; armchair_uphall; side_table_uphall;
  floorlamp_uphall; plant_uphall.
- **Balcony**: balcony_table 0.7 h0.7; balcony_chair1 and balcony_chair2
  0.5 seat h0.45.

**Source 2: code only, not in the layout.**
- `villa_exterior.gd`: two sun loungers (1.95×0.66, slatted wood with a
  cushion), a lounger side table with parasol, the picnic pergola with its
  table and benches, trees and hedges.
- `villa_garden_extras.gd`:
  - pergola dressing: lanterns, festoon lights, fire table, pot plants,
    flower jug, outdoor rug;
  - a lounge corner of garden sofa blocks;
  - the gas BBQ on a cart (1.0×0.55 h0.8 cart, hood to 1.2);
  - the record player corner, dog house, park benches, the garage and its
    interior, and the bike.
- `room_furnishings.gd`: older room builders. They are used by the legacy
  room scenes and are not part of the villa.

**Source 3: special interactive objects.**
- `scenes/interaction/photo_camera.tscn` has 8 instances in `house.tscn`.
  - Body: a 0.32×0.18×0.24 green box with a single lens cylinder (r 0.075),
    lens toward −Z, body centred on the origin, BoxShape 0.36×0.25×0.32.
  - It is a placeholder box. The brief calls the camera identity-defining.
- Other interactive objects: letter mailbox, record player, photo frames,
  letter boards, car and garage doors. They are interaction or
  architecture pieces and out of scope here.

**Source 4: existing Blender work.** None: there were no `.blend` files
and no Blender scripts. Blender 5.3.0 is installed at
`C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`, and the
Blender MCP add-on is connected.

**Source 5: existing models.** Only `assets/models/kaykit_furniture/`
(`.gltf` plus `.bin`). They are loaded by path through `MODEL_DIR` and
fitted into each layout box by `_add_model()`.
- That function measures the model AABB and scales X, Y and Z to the
  layout size. It turns the model so its back faces `_back_direction()`
  (model front = +Z in Godot), and puts its bottom on the floor.
- A replacement model therefore only needs: front +Z, bottom at y = 0,
  footprint centred, and roughly the right proportions. The fitter takes
  care of exact size.

## 3–6. Families, priorities, variants

Priority meaning:
- P1: large, prominent or identity-defining;
- P2: atmosphere-setting medium pieces;
- P3: small decorative variety.

"Replaces" names the layout ids or code objects the family stands in for.

| Family (id prefix) | Category folder | Room | Replaces | Pri | Variants | Target size W×D×H m |
|---|---|---|---|---|---|---|
| camera_* | special | photo cameras | `PhotoCamera` body | P1 | 5 | ≈0.32×0.22×0.20 |
| sofa_* | furniture | living | sofa | P1 | 4 | 2.40×0.95×0.85 |
| armchair_* | furniture | living, study, master, girl, upper hall | armchair_*, reading_armchair | P1 | 4 | 0.90×0.90×0.80 |
| coffee_table_* | furniture | living | coffee_table | P1 | 3 | 1.20×0.70×0.40 |
| tv_unit_* | furniture | living | tv_unit | P1 | 3 | 1.80×0.45×0.50 |
| television_* | appliances | living | A01_living_tv | P1 | 3 | 1.45 wide screen |
| refrigerator_* | appliances | kitchen | fridge | P1 | 3 | 1.26×0.65×2.05 (double) |
| dining_table_* | furniture | kitchen | dining_table | P1 | 3 | 2.40×1.00×0.75 |
| dining_chair_* | furniture | kitchen | chair_d*, balcony_chair*, chair_girl/boy | P1 | 4 | 0.45×0.45, seat 0.45, back ≈0.88 |
| bar_stool_* | furniture | kitchen | stool* | P2 | 3 | 0.38×0.38, seat 0.65 |
| bed_double_* | furniture | master | bed_master | P1 | 4 | 2.00×2.20×1.05 (headboard) |
| bed_single_* | furniture | girl, boy | bed_girl, bed_boy | P1 | 3 | 1.40×2.00×0.95 |
| nightstand_* | furniture | bedrooms | nightstand_*, side_table_* | P2 | 3 | 0.50×0.45×0.52 |
| wardrobe_* | furniture | bedrooms | wardrobe_* | P2 | 3 | 1.00×0.60×2.10 |
| dresser_* | furniture | master, study, living | dresser_*, sideboard | P2 | 3 | 1.20×0.48×0.82 |
| bookshelf_* | furniture | study, boy | bookshelf, shelf_boy | P2 | 3 | 1.00×0.38×1.90 |
| desk_* | furniture | study, bedrooms | desk, desk_* | P2 | 3 | 1.40×0.70×0.75 |
| desk_chair_* | furniture | study, bedrooms | desk_chair, chair_master | P2 | 3 | 0.55×0.55, seat 0.47 |
| floor_lamp_* | decor | everywhere | floorlamp_* | P2 | 4 | 0.40 Ø × 1.60 |
| table_lamp_* | decor | bedside, desks | lamp_* | P3 | 4 | 0.30 Ø × 0.45 |
| rug_* | decor | everywhere | rug_* (except bath) | P2 | 4 | 2.00×3.00 base, fitted |
| plant_* | plants | everywhere | plant_* (cacti today) | P2 | 5 | 0.50 Ø × 0.90 |
| flower_vase_* | plants | tables, consoles | `_vase()` dressing | P3 | 4 | 0.20 Ø × 0.45 |
| vase_* | decor | shelves, consoles | ceramic dressing | P3 | 3 | 0.20 Ø × 0.30 |
| console_table_* | furniture | halls | console_hall0, hall_console | P2 | 3 | 1.20×0.40×0.80 |
| wall_mirror_* | decor | hall, bathrooms | A09_hall_mirror, vanity mirror | P2 | 3 | 0.60×0.90 |
| coat_stand_* | furniture | hall | coat_stand | P3 | 2 | 0.45 Ø × 1.80 |
| vanity_* | furniture | ensuite, WC | vanity, sink_wc | P2 | 3 | 1.20×0.50×0.85 (fitted to 2.0 or 0.6) |
| toy_* | decor | kids' rooms | teddy, ball_boy | P3 | 3 | ≤0.40 |
| bbq_* | outdoor | terrace | `_barbecue()` | P1 | 3 | 1.40×0.60×1.15 |
| garden_sofa_* | outdoor | lounge corner | `_sofa_block()` | P1 | 3 | 2.00×0.85×0.75 |
| garden_armchair_* | outdoor | lounge corner, pergola | (new seat type) | P2 | 2 | 0.80×0.80×0.75 |
| garden_chair_* | outdoor | pergola, balcony | picnic benches, balcony chairs | P2 | 3 | 0.50×0.55, seat 0.45 |
| garden_table_* | outdoor | pergola, balcony | picnic_table, balcony_table | P2 | 3 | 1.60×0.90×0.74 |
| garden_lounger_* | outdoor | pool deck | `_lounger()` | P1 | 3 | 1.95×0.66×0.80 |
| planter_* | outdoor | terrace, pergola | PergolaPot / PotPlant | P2 | 3 | 0.60 Ø × 1.00 |
| parasol_* | outdoor | pool deck | lounger parasol | P3 | 2 | 2.00 Ø × 2.30 |
| garden_lantern_* | outdoor | pergola, paths | lanterns | P3 | 3 | 0.25 Ø × 0.50 |

The plan is about 120 models. That is the upper bound; families are
dropped or trimmed rather than padded.

**Deliberately not varied:**
- the kitchen run and island (built per wall from the layout, not a
  swappable unit);
- bathtub, shower and toilet (plumbing-bound, low visual payoff);
- the pergola, fence, garage, roof and dog house (architecture);
- books, the soundbar and other tiny props;
- the car and the bike (separate systems).

## 7. Compatibility rules (all families)

- Units are metres. glTF is exported **+Y up**.
- **Orientation.** The front faces Blender **−Y**, which is Godot **+Z**.
  This is the KayKit convention `_add_model()` already expects. Width runs
  along X and depth along Y.
- **Origin.** At the **bottom centre of the footprint**: the model stands
  on z = 0, which is Godot y = 0.
- **Size.** Each variant is built at its family's target size within a few
  centimetres. Variants of one family share the same footprint, so the
  fitter's non-uniform scale stays close to 1 and does not distort them.
- **Cameras.** Same rules: lens toward the front (Godot +Z), origin at the
  bottom centre.
  - The current `photo_camera.tscn` has its lens at −Z and its body
    centred. A swap needs `rotation.y = PI` and `position.y = −0.09`
    (documented in the catalog).
  - The collision stays the scene's existing BoxShape.
- **Transforms.** One mesh object per asset, named exactly as the asset
  id, with transforms applied (identity) and several material slots.
- **No collision meshes** inside the GLBs. The villa already adds box
  collision from the layout (`_add_collision`), and decorative objects need
  none. The catalog lists a recommended box per asset for future runtime
  swapping.
- Asset ids are stable and never reused for a different design.

## 8. Blender approach

- Pure Python with **bmesh**, run headless:
  `blender -b --factory-startup --python assets/blender/scripts/build_library.py -- <families>`.
  No operators that need a UI context.
- `olh_kit.py` (the shared kit) has primitives and helpers:
  - rounded box with real bevel segments;
  - tapered cylinder and cone;
  - lathe (spin a profile) for pots, vases, shades, lenses and BBQ kettles;
  - tube along a polyline for metal frames, lamp arms and hooks;
  - pillow-like cushion (bevelled box with a slight crown);
  - leaf and petal blades, ring and torus.
  - Placement helpers: legs at corners, slats, drawers with handles.
  - Finishing: join, smooth by angle (sharp edges kept), origin to the
    bottom centre, size check.
- Family modules in `assets/blender/scripts/families/` (furniture, seating,
  bedroom, storage, lighting, plants, outdoor, cameras, misc). Each
  generator takes parameters (arm style, leg style, back shape, cushion
  count, …) and a `VARIANTS` table holds the per-asset choices.
  Randomness (leaf angles, flower positions) uses `random.Random(seed)`
  with the seed stored in the table.
- `build_library.py` does the work per family:
  1. clear the scene;
  2. build every variant into its own collection;
  3. validate it;
  4. export one GLB per variant;
  5. save one `.blend` per family;
  6. render a contact sheet;
  7. append to the manifest.

## 9. Materials and colour

- `olh_kit.PALETTE` copies the furniture colours from `house_materials.gd`
  (same names: `linen`, `sofa`, `pink_fabric`, `wood_trim`, `brass`, …).
  Lightness is adjusted where the game relies on a wood texture: untinted
  flat wood would look too dark, so flat wood uses the lit look.
- Materials are Principled BSDF with base colour, roughness and metallic;
  `glass`, `screen_on` and `lamp_glow` get emission. They are shared by
  name across all assets, so a re-import gives consistent materials.
- No image textures, so nothing can go missing.
- Variants differ in shape first (silhouette, arms, legs, backs, cushions,
  hardware). Colour comes second.

## 10. Naming and ids

- `<family>_<NN>`, for example `sofa_01` or `garden_lounger_02`. Cameras
  use a style word: `camera_retro_01`, `camera_compact_01`,
  `camera_rangefinder_01`, `camera_instant_01`, `camera_digital_01`.
- The id is used as the file name, the Blender object name and the
  manifest key.

## 11. Directories

- `assets/blender/<category>/<family>.blend`: source, one per family, one
  collection per variant.
- `assets/blender/scripts/`: `olh_kit.py`, `build_library.py`,
  `families/*.py`, `render_sheet.py`.
- `assets/blender/materials/olh_palette.blend`: the shared material
  library.
- `assets/models/<category>/<id>.glb` for the categories furniture,
  appliances, plants, decor, outdoor and special.
- `assets/models/asset_library.json`: the machine-readable manifest (id,
  name, family, category, room, replaces, paths, bbox, triangle count,
  materials, recommended collision).
- `docs/asset_previews/<family>.png`: contact sheets.
- `docs/ASSET_CATALOG.md` (generated from the manifest) and
  `docs/BLENDER_ASSET_GENERATION_LOG.md`.
- The existing `assets/models/kaykit_furniture/` is not touched.

## 12. Godot integration (now and later)

- **Now:** files only. No scene or script in the villa loads them, so the
  game looks exactly as before.
- **Godot import:** the default glTF importer, no custom import script.
  - The `.import` files are committed with the GLBs, as with KayKit.
  - Godot builds `StandardMaterial3D` materials from the glTF materials.
- **Later:** a customization step can map a layout id to an asset id. The
  `_add_model()` fitter already accepts any model path; it is hard-wired
  today to `MODEL_DIR + name + ".gltf"`.

## 13. Validation

Per batch, by script:
- **Inside Blender, after each build:**
  - one mesh object with that id;
  - identity transform;
  - bottom at z = 0 (±1 mm);
  - footprint centred (±1 cm);
  - bbox within 15 % of the family target;
  - triangle count within the family budget;
  - no zero-area faces or loose vertices after merge;
  - every slot has a material;
  - unique id across the library.
- **After export:** re-import each GLB into an empty scene and compare
  bbox and triangle count.
- **In Godot:**
  - run `--import`;
  - then `tests/asset_library_test.tscn` loads every manifest entry,
    instances it, checks it has a mesh and materials, and checks its AABB
    against the manifest (y-up, origin at the bottom). It also checks the
    manifest paths exist and ids are unique.
- Contact sheets are for the owner to look at. Headless checks do not
  prove visual quality, and the log says so.

Triangle budgets:
- small decor ≤ 1.5k;
- chairs and lamps ≤ 3k;
- sofas, beds and cameras ≤ 6k;
- BBQ and plants ≤ 8k.

## 14. Milestones

1. Kit, builder, manifest and Godot test, with the camera family (5).
2. Living room: sofa, armchair, coffee table, TV unit, television (17).
3. Kitchen and dining: fridge, dining table and chair, bar stool (13).
4. Bedrooms and study: beds, nightstand, wardrobe, dresser, bookshelf,
   desk, desk chair (22).
5. Lighting, rugs, plants, vases, mirrors, console, coat stand, vanity,
   toys (34).
6. Outdoor: BBQ, garden sofa, armchair, chair, table, lounger, planter,
   parasol, lantern (25).
7. Catalog, contact sheets, log, Godot import test over everything.

## 15. Limits and open questions

- Visual quality is checked only through contact sheets rendered in
  Blender, not in the game (as the brief asks).
- The fitter scales non-uniformly. A variant whose proportions differ
  strongly from the layout box (a tall-backed chair in a 0.45 box) gets
  squashed. Seat heights are therefore kept equal within a family.
- Which variant is the default per layout id, and how a player picks one,
  belongs to the later customization task.
- `room_furnishings.gd` (legacy rooms) is not targeted.
- Thin parts (lamp stems, chair rods) use 6–8 sided tubes. They can
  shimmer at a distance; this has not been checked in game.
