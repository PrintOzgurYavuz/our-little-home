# Asset catalog

Generated from `assets/models/asset_library.json` by
`assets/blender/scripts/write_catalog.py`; do not edit by hand.

- Assets: **1029** in **328** families (manifest written 2026-12-07 10:05).
- Conventions: metres; Godot +Y up; front faces Godot +Z (Blender −Y); origin at the bottom centre of the footprint; one mesh per GLB, no
  collision inside (see the collision column). Sizes below are W × D × H in
  metres (Godot X × Z × Y).
- Validation columns:
  - *Blender*: `verify_exports.py` re-imported the GLB and compared size,
    triangles, materials and origin.
  - *Godot*: `tests/asset_library_test.tscn` imported, instanced and measured
    every GLB (not run).
- Not one of these is placed in the villa yet; the game looks as before.

Contents:

- [camera](#camera) (5)
- [armchair](#armchair) (6)
- [armchair_boho](#armchair-boho) (3)
- [armchair_classic](#armchair-classic) (3)
- [armchair_industrial](#armchair-industrial) (3)
- [armchair_luxury](#armchair-luxury) (3)
- [armchair_midcentury](#armchair-midcentury) (3)
- [armchair_minimal](#armchair-minimal) (3)
- [armchair_retro](#armchair-retro) (3)
- [armchair_rustic](#armchair-rustic) (3)
- [armchair_scandi](#armchair-scandi) (3)
- [armchair_vintage](#armchair-vintage) (3)
- [bar_cart](#bar-cart) (2)
- [bar_stool](#bar-stool) (4)
- [bathtub](#bathtub) (2)
- [bed_bench](#bed-bench) (3)
- [bed_double](#bed-double) (6)
- [bed_double_boho](#bed-double-boho) (3)
- [bed_double_classic](#bed-double-classic) (3)
- [bed_double_industrial](#bed-double-industrial) (3)
- [bed_double_luxury](#bed-double-luxury) (3)
- [bed_double_midcentury](#bed-double-midcentury) (3)
- [bed_double_minimal](#bed-double-minimal) (3)
- [bed_double_retro](#bed-double-retro) (3)
- [bed_double_rustic](#bed-double-rustic) (3)
- [bed_double_scandi](#bed-double-scandi) (3)
- [bed_double_vintage](#bed-double-vintage) (3)
- [bed_single](#bed-single) (5)
- [bookshelf](#bookshelf) (4)
- [bookshelf_boho](#bookshelf-boho) (3)
- [bookshelf_classic](#bookshelf-classic) (3)
- [bookshelf_industrial](#bookshelf-industrial) (3)
- [bookshelf_luxury](#bookshelf-luxury) (3)
- [bookshelf_midcentury](#bookshelf-midcentury) (3)
- [bookshelf_minimal](#bookshelf-minimal) (3)
- [bookshelf_retro](#bookshelf-retro) (3)
- [bookshelf_rustic](#bookshelf-rustic) (3)
- [bookshelf_scandi](#bookshelf-scandi) (3)
- [bookshelf_vintage](#bookshelf-vintage) (3)
- [clothes_rail](#clothes-rail) (1)
- [coat_stand](#coat-stand) (3)
- [coffee_table](#coffee-table) (5)
- [coffee_table_boho](#coffee-table-boho) (3)
- [coffee_table_classic](#coffee-table-classic) (3)
- [coffee_table_industrial](#coffee-table-industrial) (3)
- [coffee_table_luxury](#coffee-table-luxury) (3)
- [coffee_table_midcentury](#coffee-table-midcentury) (3)
- [coffee_table_minimal](#coffee-table-minimal) (3)
- [coffee_table_retro](#coffee-table-retro) (3)
- [coffee_table_rustic](#coffee-table-rustic) (3)
- [coffee_table_scandi](#coffee-table-scandi) (3)
- [coffee_table_vintage](#coffee-table-vintage) (3)
- [console_table](#console-table) (4)
- [desk](#desk) (4)
- [desk_boho](#desk-boho) (3)
- [desk_chair](#desk-chair) (4)
- [desk_chair_boho](#desk-chair-boho) (3)
- [desk_chair_classic](#desk-chair-classic) (3)
- [desk_chair_industrial](#desk-chair-industrial) (3)
- [desk_chair_luxury](#desk-chair-luxury) (3)
- [desk_chair_midcentury](#desk-chair-midcentury) (3)
- [desk_chair_minimal](#desk-chair-minimal) (3)
- [desk_chair_retro](#desk-chair-retro) (3)
- [desk_chair_rustic](#desk-chair-rustic) (3)
- [desk_chair_scandi](#desk-chair-scandi) (3)
- [desk_chair_vintage](#desk-chair-vintage) (3)
- [desk_classic](#desk-classic) (3)
- [desk_industrial](#desk-industrial) (3)
- [desk_luxury](#desk-luxury) (3)
- [desk_midcentury](#desk-midcentury) (3)
- [desk_minimal](#desk-minimal) (3)
- [desk_retro](#desk-retro) (3)
- [desk_rustic](#desk-rustic) (3)
- [desk_scandi](#desk-scandi) (3)
- [desk_vintage](#desk-vintage) (3)
- [dining_chair](#dining-chair) (6)
- [dining_chair_boho](#dining-chair-boho) (3)
- [dining_chair_classic](#dining-chair-classic) (3)
- [dining_chair_industrial](#dining-chair-industrial) (3)
- [dining_chair_luxury](#dining-chair-luxury) (3)
- [dining_chair_midcentury](#dining-chair-midcentury) (3)
- [dining_chair_minimal](#dining-chair-minimal) (3)
- [dining_chair_retro](#dining-chair-retro) (3)
- [dining_chair_rustic](#dining-chair-rustic) (3)
- [dining_chair_scandi](#dining-chair-scandi) (3)
- [dining_chair_vintage](#dining-chair-vintage) (3)
- [dining_table](#dining-table) (5)
- [dining_table_boho](#dining-table-boho) (3)
- [dining_table_classic](#dining-table-classic) (3)
- [dining_table_industrial](#dining-table-industrial) (3)
- [dining_table_luxury](#dining-table-luxury) (3)
- [dining_table_midcentury](#dining-table-midcentury) (3)
- [dining_table_minimal](#dining-table-minimal) (3)
- [dining_table_retro](#dining-table-retro) (3)
- [dining_table_rustic](#dining-table-rustic) (3)
- [dining_table_scandi](#dining-table-scandi) (3)
- [dining_table_vintage](#dining-table-vintage) (3)
- [dresser](#dresser) (4)
- [dresser_boho](#dresser-boho) (3)
- [dresser_classic](#dresser-classic) (3)
- [dresser_industrial](#dresser-industrial) (3)
- [dresser_luxury](#dresser-luxury) (3)
- [dresser_midcentury](#dresser-midcentury) (3)
- [dresser_minimal](#dresser-minimal) (3)
- [dresser_retro](#dresser-retro) (3)
- [dresser_rustic](#dresser-rustic) (3)
- [dresser_scandi](#dresser-scandi) (3)
- [dresser_vintage](#dresser-vintage) (3)
- [dressing_table](#dressing-table) (2)
- [kids_table](#kids-table) (1)
- [kitchen_island](#kitchen-island) (4)
- [kitchen_run](#kitchen-run) (4)
- [low_shelf](#low-shelf) (3)
- [nightstand](#nightstand) (4)
- [nightstand_boho](#nightstand-boho) (3)
- [nightstand_classic](#nightstand-classic) (3)
- [nightstand_industrial](#nightstand-industrial) (3)
- [nightstand_luxury](#nightstand-luxury) (3)
- [nightstand_midcentury](#nightstand-midcentury) (3)
- [nightstand_minimal](#nightstand-minimal) (3)
- [nightstand_retro](#nightstand-retro) (3)
- [nightstand_rustic](#nightstand-rustic) (3)
- [nightstand_scandi](#nightstand-scandi) (3)
- [nightstand_vintage](#nightstand-vintage) (3)
- [piano](#piano) (2)
- [pouf](#pouf) (3)
- [record_cabinet](#record-cabinet) (3)
- [rocking_chair](#rocking-chair) (1)
- [shoe_bench](#shoe-bench) (2)
- [shower](#shower) (3)
- [side_table](#side-table) (3)
- [side_table_boho](#side-table-boho) (3)
- [side_table_classic](#side-table-classic) (3)
- [side_table_industrial](#side-table-industrial) (3)
- [side_table_luxury](#side-table-luxury) (3)
- [side_table_midcentury](#side-table-midcentury) (3)
- [side_table_minimal](#side-table-minimal) (3)
- [side_table_retro](#side-table-retro) (3)
- [side_table_rustic](#side-table-rustic) (3)
- [side_table_scandi](#side-table-scandi) (3)
- [side_table_vintage](#side-table-vintage) (3)
- [sideboard](#sideboard) (3)
- [sideboard_boho](#sideboard-boho) (3)
- [sideboard_classic](#sideboard-classic) (3)
- [sideboard_industrial](#sideboard-industrial) (3)
- [sideboard_luxury](#sideboard-luxury) (3)
- [sideboard_midcentury](#sideboard-midcentury) (3)
- [sideboard_minimal](#sideboard-minimal) (3)
- [sideboard_retro](#sideboard-retro) (3)
- [sideboard_rustic](#sideboard-rustic) (3)
- [sideboard_scandi](#sideboard-scandi) (3)
- [sideboard_vintage](#sideboard-vintage) (3)
- [sofa](#sofa) (6)
- [sofa_boho](#sofa-boho) (3)
- [sofa_classic](#sofa-classic) (3)
- [sofa_industrial](#sofa-industrial) (3)
- [sofa_luxury](#sofa-luxury) (3)
- [sofa_midcentury](#sofa-midcentury) (3)
- [sofa_minimal](#sofa-minimal) (3)
- [sofa_retro](#sofa-retro) (3)
- [sofa_rustic](#sofa-rustic) (3)
- [sofa_scandi](#sofa-scandi) (3)
- [sofa_vintage](#sofa-vintage) (3)
- [toilet](#toilet) (2)
- [toy_chest](#toy-chest) (1)
- [tv_unit](#tv-unit) (4)
- [tv_unit_boho](#tv-unit-boho) (3)
- [tv_unit_classic](#tv-unit-classic) (3)
- [tv_unit_industrial](#tv-unit-industrial) (3)
- [tv_unit_luxury](#tv-unit-luxury) (3)
- [tv_unit_midcentury](#tv-unit-midcentury) (3)
- [tv_unit_minimal](#tv-unit-minimal) (3)
- [tv_unit_retro](#tv-unit-retro) (3)
- [tv_unit_rustic](#tv-unit-rustic) (3)
- [tv_unit_scandi](#tv-unit-scandi) (3)
- [tv_unit_vintage](#tv-unit-vintage) (3)
- [vanity](#vanity) (4)
- [wardrobe](#wardrobe) (4)
- [wardrobe_boho](#wardrobe-boho) (3)
- [wardrobe_classic](#wardrobe-classic) (3)
- [wardrobe_industrial](#wardrobe-industrial) (3)
- [wardrobe_luxury](#wardrobe-luxury) (3)
- [wardrobe_midcentury](#wardrobe-midcentury) (3)
- [wardrobe_minimal](#wardrobe-minimal) (3)
- [wardrobe_retro](#wardrobe-retro) (3)
- [wardrobe_rustic](#wardrobe-rustic) (3)
- [wardrobe_scandi](#wardrobe-scandi) (3)
- [wardrobe_vintage](#wardrobe-vintage) (3)
- [wc_basin](#wc-basin) (3)
- [coffee_machine](#coffee-machine) (2)
- [kettle](#kettle) (1)
- [refrigerator](#refrigerator) (4)
- [speaker](#speaker) (3)
- [stand_mixer](#stand-mixer) (1)
- [television](#television) (4)
- [toaster](#toaster) (1)
- [balloons](#balloons) (2)
- [bath_mat](#bath-mat) (3)
- [birthday_cake](#birthday-cake) (2)
- [book_stack](#book-stack) (6)
- [bookend](#bookend) (4)
- [bread_board](#bread-board) (1)
- [candle_holder](#candle-holder) (6)
- [candles](#candles) (2)
- [ceiling_lamp](#ceiling-lamp) (5)
- [christmas_wreath](#christmas-wreath) (2)
- [cloche](#cloche) (4)
- [cushion](#cushion) (8)
- [deco_basket](#deco-basket) (5)
- [deco_tray](#deco-tray) (5)
- [desk_decor](#desk-decor) (5)
- [easel](#easel) (1)
- [floor_lamp](#floor-lamp) (6)
- [floor_lamp_boho](#floor-lamp-boho) (3)
- [floor_lamp_classic](#floor-lamp-classic) (3)
- [floor_lamp_industrial](#floor-lamp-industrial) (3)
- [floor_lamp_luxury](#floor-lamp-luxury) (3)
- [floor_lamp_midcentury](#floor-lamp-midcentury) (3)
- [floor_lamp_minimal](#floor-lamp-minimal) (3)
- [floor_lamp_retro](#floor-lamp-retro) (3)
- [floor_lamp_rustic](#floor-lamp-rustic) (3)
- [floor_lamp_scandi](#floor-lamp-scandi) (3)
- [floor_lamp_vintage](#floor-lamp-vintage) (3)
- [floor_mirror](#floor-mirror) (2)
- [framed_art](#framed-art) (8)
- [fruit_bowl](#fruit-bowl) (1)
- [gift_box](#gift-box) (3)
- [lantern](#lantern) (4)
- [laundry_basket](#laundry-basket) (3)
- [magazine_rack](#magazine-rack) (2)
- [party_decor](#party-decor) (2)
- [pendant_lamp_boho](#pendant-lamp-boho) (3)
- [pendant_lamp_classic](#pendant-lamp-classic) (3)
- [pendant_lamp_industrial](#pendant-lamp-industrial) (3)
- [pendant_lamp_luxury](#pendant-lamp-luxury) (3)
- [pendant_lamp_midcentury](#pendant-lamp-midcentury) (3)
- [pendant_lamp_minimal](#pendant-lamp-minimal) (3)
- [pendant_lamp_retro](#pendant-lamp-retro) (3)
- [pendant_lamp_rustic](#pendant-lamp-rustic) (3)
- [pendant_lamp_scandi](#pendant-lamp-scandi) (3)
- [pendant_lamp_vintage](#pendant-lamp-vintage) (3)
- [pet_bed](#pet-bed) (2)
- [photo_frame](#photo-frame) (4)
- [record_player](#record-player) (3)
- [rug](#rug) (6)
- [rug_boho](#rug-boho) (3)
- [rug_classic](#rug-classic) (3)
- [rug_industrial](#rug-industrial) (3)
- [rug_luxury](#rug-luxury) (3)
- [rug_midcentury](#rug-midcentury) (3)
- [rug_minimal](#rug-minimal) (3)
- [rug_retro](#rug-retro) (3)
- [rug_rustic](#rug-rustic) (3)
- [rug_scandi](#rug-scandi) (3)
- [rug_vintage](#rug-vintage) (3)
- [runner](#runner) (4)
- [sculpture](#sculpture) (8)
- [storage_jar](#storage-jar) (4)
- [table_clock](#table-clock) (4)
- [table_lamp](#table-lamp) (6)
- [table_lamp_boho](#table-lamp-boho) (3)
- [table_lamp_classic](#table-lamp-classic) (3)
- [table_lamp_industrial](#table-lamp-industrial) (3)
- [table_lamp_luxury](#table-lamp-luxury) (3)
- [table_lamp_midcentury](#table-lamp-midcentury) (3)
- [table_lamp_minimal](#table-lamp-minimal) (3)
- [table_lamp_retro](#table-lamp-retro) (3)
- [table_lamp_rustic](#table-lamp-rustic) (3)
- [table_lamp_scandi](#table-lamp-scandi) (3)
- [table_lamp_vintage](#table-lamp-vintage) (3)
- [teepee](#teepee) (1)
- [throw_blanket](#throw-blanket) (4)
- [towel_stand](#towel-stand) (2)
- [toy](#toy) (6)
- [toy_ball](#toy-ball) (4)
- [vase](#vase) (5)
- [wall_art_boho](#wall-art-boho) (3)
- [wall_art_classic](#wall-art-classic) (3)
- [wall_art_industrial](#wall-art-industrial) (3)
- [wall_art_luxury](#wall-art-luxury) (3)
- [wall_art_midcentury](#wall-art-midcentury) (3)
- [wall_art_minimal](#wall-art-minimal) (3)
- [wall_art_retro](#wall-art-retro) (3)
- [wall_art_rustic](#wall-art-rustic) (3)
- [wall_art_scandi](#wall-art-scandi) (3)
- [wall_art_vintage](#wall-art-vintage) (3)
- [wall_clock](#wall-clock) (3)
- [wall_hanging](#wall-hanging) (4)
- [wall_mirror](#wall-mirror) (4)
- [wall_shelf](#wall-shelf) (3)
- [christmas_tree](#christmas-tree) (5)
- [flower_vase](#flower-vase) (5)
- [garden_tree](#garden-tree) (4)
- [plant](#plant) (8)
- [plant_boho](#plant-boho) (3)
- [plant_classic](#plant-classic) (3)
- [plant_industrial](#plant-industrial) (3)
- [plant_luxury](#plant-luxury) (3)
- [plant_midcentury](#plant-midcentury) (3)
- [plant_minimal](#plant-minimal) (3)
- [plant_retro](#plant-retro) (3)
- [plant_rustic](#plant-rustic) (3)
- [plant_scandi](#plant-scandi) (3)
- [plant_vintage](#plant-vintage) (3)
- [planter](#planter) (4)
- [bbq](#bbq) (4)
- [bird_bath](#bird-bath) (2)
- [dog_house](#dog-house) (2)
- [fire_table](#fire-table) (2)
- [fountain](#fountain) (1)
- [garden_armchair](#garden-armchair) (2)
- [garden_chair](#garden-chair) (3)
- [garden_gnome](#garden-gnome) (1)
- [garden_lantern](#garden-lantern) (4)
- [garden_lounger](#garden-lounger) (4)
- [garden_sofa](#garden-sofa) (4)
- [garden_swing](#garden-swing) (2)
- [garden_table](#garden-table) (4)
- [hammock](#hammock) (1)
- [mailbox](#mailbox) (1)
- [outdoor_rug](#outdoor-rug) (3)
- [parasol](#parasol) (3)
- [park_bench](#park-bench) (3)
- [potting_bench](#potting-bench) (1)
- [rose_arch](#rose-arch) (1)
- [snowman](#snowman) (3)
- [watering_can](#watering-can) (1)
- [wheelbarrow](#wheelbarrow) (1)

## camera

- Category `special`, priority P1, room: photo cameras (kitchen, study, hall, bedrooms, upper hall, balcony).
- Replaces: PhotoCamera body in scenes/interaction/photo_camera.tscn.
- Blender source: `assets/blender/special/camera.blend`.
- Contact sheet: [camera.jpg](asset_previews/camera.jpg)
- Note: Swap into photo_camera.tscn with rotation.y = PI and position.y = -0.09 (its lens points -Z and its body is centred).

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `camera_compact_01` | Cream point-and-shoot | 0.33 × 0.15 × 0.18 | 1798 | keep the scene's BoxShape3D 0.36 x 0.25 x 0.32 | generated | ok | not run |
| `camera_digital_01` | Sage digital compact | 0.33 × 0.15 × 0.18 | 2458 | keep the scene's BoxShape3D 0.36 x 0.25 x 0.32 | generated | ok | not run |
| `camera_instant_01` | Pink instant camera | 0.31 × 0.27 × 0.22 | 1602 | keep the scene's BoxShape3D 0.36 x 0.25 x 0.32 | generated | ok | not run |
| `camera_rangefinder_01` | Classic rangefinder | 0.33 × 0.15 × 0.16 | 3394 | keep the scene's BoxShape3D 0.36 x 0.25 x 0.32 | generated | ok | not run |
| `camera_retro_01` | Retro film SLR | 0.33 × 0.23 × 0.20 | 3718 | keep the scene's BoxShape3D 0.36 x 0.25 x 0.32 | generated | ok | not run |

- `camera_compact_01` (`assets/models/special/camera_compact_01.glb`): Rounded cream shell, ochre grip, stepped zoom lens, flash window, viewfinder and a terracotta shutter button.
- `camera_digital_01` (`assets/models/special/camera_digital_01.glb`): Slim sage body with a tan grip, zoom lens, pop-up flash, mode dial and a lit rear screen.
- `camera_instant_01` (`assets/models/special/camera_instant_01.glb`): Muted pink wedge body with a terracotta-ochre-sage stripe, big lens, flash bar, viewfinder and print slot.
- `camera_rangefinder_01` (`assets/models/special/camera_rangefinder_01.glb`): Flat-topped black and chrome body, window strip, compact chrome lens with focus tab, shutter dial and shoe.
- `camera_retro_01` (`assets/models/special/camera_retro_01.glb`): Chrome and black leatherette SLR with a prism hump, ridged focus ring, speed dial, advance lever and rewind knob.

## armchair

- Category `furniture`, priority P1, room: living, study, master, girl, upper hall.
- Replaces: armchair_w, armchair_e, reading_armchair, armchair_master, armchair_girl, armchair_uphall.
- Blender source: `assets/blender/furniture/armchair.blend`.
- Contact sheet: [armchair.jpg](asset_previews/armchair.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_01` | Sage wingback | 0.89 × 0.89 × 1.02 | 2252 | box | generated | ok | not run |
| `armchair_02` | Velvet tub chair | 0.90 × 0.87 × 0.80 | 1248 | box | generated | ok | not run |
| `armchair_03` | Walnut lounge chair | 0.83 × 0.84 × 0.91 | 1012 | box | generated | ok | not run |
| `armchair_04` | Oak cane armchair | 0.82 × 0.84 × 0.88 | 1816 | box | generated | ok | not run |
| `armchair_05` | Boucle swivel shell chair | 0.86 × 0.83 × 0.82 | 1276 | box | generated | ok | not run |
| `armchair_06` | Leather sling chair | 0.77 × 0.81 × 0.86 | 1404 | box | generated | ok | not run |

- `armchair_01` (`assets/models/furniture/armchair_01.glb`): Tall back with wings, rolled arms and turned dark legs: the reading chair.
- `armchair_02` (`assets/models/furniture/armchair_02.glb`): Round curved shell, round seat cushion and a cream lumbar pillow on short tapered legs.
- `armchair_03` (`assets/models/furniture/armchair_03.glb`): Open bent walnut frame with ochre loose cushions, reclined back.
- `armchair_04` (`assets/models/furniture/armchair_04.glb`): Straight oak frame with woven cane panels and linen cushions.
- `armchair_05` (`assets/models/furniture/armchair_05.glb`): Soft pink boucle shell and seat on a round brass swivel base.
- `armchair_06` (`assets/models/furniture/armchair_06.glb`): Open oak frame with a tan leather sling seat and a cream lumbar pillow.

## armchair_boho

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_boho.blend`.
- Contact sheet: [armchair_boho.jpg](asset_previews/armchair_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_boho_01` | Peacock chair | 1.39 × 0.79 × 1.39 | 1910 | box | generated | ok | not run |
| `armchair_boho_02` | Hanging egg chair | 0.97 × 0.96 × 1.92 | 1658 | box | generated | ok | not run |
| `armchair_boho_03` | Peacock chair, plum | 1.39 × 0.79 × 1.39 | 1910 | box | generated | ok | not run |

- `armchair_boho_01` (`assets/models/furniture/armchair_boho_01.glb`): Rattan peacock chair with a fan back and mustard and emerald cushions.
- `armchair_boho_02` (`assets/models/furniture/armchair_boho_02.glb`): Rattan hanging chair on a black stand.
- `armchair_boho_03` (`assets/models/furniture/armchair_boho_03.glb`): The peacock chair with plum cushions.

## armchair_classic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_classic.blend`.
- Contact sheet: [armchair_classic.jpg](asset_previews/armchair_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_classic_01` | Damask wingback | 0.89 × 0.91 × 1.15 | 2440 | box | generated | ok | not run |
| `armchair_classic_02` | Buttoned club chair | 0.94 × 0.91 × 0.80 | 2000 | box | generated | ok | not run |
| `armchair_classic_03` | Wingback, burgundy | 0.89 × 0.91 × 1.15 | 2440 | box | generated | ok | not run |

- `armchair_classic_01` (`assets/models/furniture/armchair_classic_01.glb`): Damask wingback chair with rolled arms on turned mahogany legs.
- `armchair_classic_02` (`assets/models/furniture/armchair_classic_02.glb`): Buttoned dark leather club chair on bun feet.
- `armchair_classic_03` (`assets/models/furniture/armchair_classic_03.glb`): The wingback in burgundy.

## armchair_industrial

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_industrial.blend`.
- Contact sheet: [armchair_industrial.jpg](asset_previews/armchair_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_industrial_01` | Leather sling chair | 0.71 × 0.83 × 0.87 | 636 | box | generated | ok | not run |
| `armchair_industrial_02` | Riveted steel chair | 0.81 × 0.79 × 0.81 | 1136 | box | generated | ok | not run |
| `armchair_industrial_03` | Industrial armchair, dark leather | 0.71 × 0.83 × 0.87 | 636 | box | generated | ok | not run |

- `armchair_industrial_01` (`assets/models/furniture/armchair_industrial_01.glb`): Black steel tube chair with a cognac leather sling seat and back.
- `armchair_industrial_02` (`assets/models/furniture/armchair_industrial_02.glb`): Riveted steel shell chair with a cognac seat.
- `armchair_industrial_03` (`assets/models/furniture/armchair_industrial_03.glb`): The club chair in dark leather.

## armchair_luxury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_luxury.blend`.
- Contact sheet: [armchair_luxury.jpg](asset_previews/armchair_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_luxury_01` | Velvet shell chair | 0.80 × 0.76 × 0.86 | 1868 | box | generated | ok | not run |
| `armchair_luxury_02` | Velvet club chair | 0.90 × 0.86 × 0.76 | 924 | box | generated | ok | not run |
| `armchair_luxury_03` | Shell chair, emerald | 0.80 × 0.76 × 0.86 | 1868 | box | generated | ok | not run |

- `armchair_luxury_01` (`assets/models/furniture/armchair_luxury_01.glb`): Blush velvet channel-back shell chair on a gold swivel disc.
- `armchair_luxury_02` (`assets/models/furniture/armchair_luxury_02.glb`): Navy velvet club chair on a gold sled base.
- `armchair_luxury_03` (`assets/models/furniture/armchair_luxury_03.glb`): The shell chair in emerald velvet.

## armchair_midcentury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_midcentury.blend`.
- Contact sheet: [armchair_midcentury.jpg](asset_previews/armchair_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_midcentury_01` | Lounge chair and ottoman | 0.86 × 1.45 × 1.10 | 2024 | box | generated | ok | not run |
| `armchair_midcentury_02` | Walnut easy chair | 0.76 × 0.79 × 0.82 | 1276 | box | generated | ok | not run |
| `armchair_midcentury_03` | Lounge chair, tan leather | 0.86 × 1.45 × 1.10 | 2024 | box | generated | ok | not run |

- `armchair_midcentury_01` (`assets/models/furniture/armchair_midcentury_01.glb`): Walnut-shell lounge chair with dark leather cushions and its ottoman on swivel bases.
- `armchair_midcentury_02` (`assets/models/furniture/armchair_midcentury_02.glb`): Walnut easy chair with wooden arms and a mustard seat.
- `armchair_midcentury_03` (`assets/models/furniture/armchair_midcentury_03.glb`): The lounge chair in tan leather.

## armchair_minimal

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_minimal.blend`.
- Contact sheet: [armchair_minimal.jpg](asset_previews/armchair_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_minimal_01` | Minimal cube armchair | 0.82 × 0.85 × 0.69 | 872 | box | generated | ok | not run |
| `armchair_minimal_02` | Sled lounge chair | 0.74 × 0.78 × 0.83 | 652 | box | generated | ok | not run |
| `armchair_minimal_03` | Minimal cube armchair, boucle | 0.82 × 0.85 × 0.69 | 872 | box | generated | ok | not run |

- `armchair_minimal_01` (`assets/models/furniture/armchair_minimal_01.glb`): Square grey cube armchair on a black recess.
- `armchair_minimal_02` (`assets/models/furniture/armchair_minimal_02.glb`): Linen lounge block on a black steel sled.
- `armchair_minimal_03` (`assets/models/furniture/armchair_minimal_03.glb`): The cube armchair in ivory boucle.

## armchair_retro

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_retro.blend`.
- Contact sheet: [armchair_retro.jpg](asset_previews/armchair_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_retro_01` | 60s pod chair | 1.10 × 1.10 × 1.07 | 1820 | box | generated | ok | not run |
| `armchair_retro_02` | 70s bean bag | 0.90 × 0.90 × 0.83 | 1064 | box | generated | ok | not run |
| `armchair_retro_03` | 60s pod chair, orange | 1.10 × 1.10 × 1.07 | 1820 | box | generated | ok | not run |

- `armchair_retro_01` (`assets/models/furniture/armchair_retro_01.glb`): White shell pod chair with a red lining on a disc foot.
- `armchair_retro_02` (`assets/models/furniture/armchair_retro_02.glb`): Burnt orange vinyl bean bag.
- `armchair_retro_03` (`assets/models/furniture/armchair_retro_03.glb`): The pod chair with an orange lining.

## armchair_rustic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_rustic.blend`.
- Contact sheet: [armchair_rustic.jpg](asset_previews/armchair_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_rustic_01` | Farmhouse wingback | 0.88 × 0.91 × 1.10 | 2456 | box | generated | ok | not run |
| `armchair_rustic_02` | Log cabin chair | 0.76 × 0.76 × 0.90 | 628 | box | generated | ok | not run |
| `armchair_rustic_03` | Rustic armchair, sage | 0.88 × 0.91 × 1.10 | 2456 | box | generated | ok | not run |

- `armchair_rustic_01` (`assets/models/furniture/armchair_rustic_01.glb`): Rust wingback with roll arms on bun feet and a plaid pillow.
- `armchair_rustic_02` (`assets/models/furniture/armchair_rustic_02.glb`): Log-frame cabin chair with cream cushions.
- `armchair_rustic_03` (`assets/models/furniture/armchair_rustic_03.glb`): The armchair in sage.

## armchair_scandi

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_scandi.blend`.
- Contact sheet: [armchair_scandi.jpg](asset_previews/armchair_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_scandi_01` | Scandi birch lounge chair | 0.73 × 0.82 × 0.95 | 1328 | box | generated | ok | not run |
| `armchair_scandi_02` | Oak lounge chair | 0.66 × 0.74 × 0.86 | 1168 | box | generated | ok | not run |
| `armchair_scandi_03` | Scandi armchair, sage | 0.73 × 0.82 × 0.95 | 1328 | box | generated | ok | not run |

- `armchair_scandi_01` (`assets/models/furniture/armchair_scandi_01.glb`): Open birch frame lounge chair with dusty blue cushions and a sheepskin.
- `armchair_scandi_02` (`assets/models/furniture/armchair_scandi_02.glb`): Low oak lounge chair with sage cushions.
- `armchair_scandi_03` (`assets/models/furniture/armchair_scandi_03.glb`): The armchair in sage.

## armchair_vintage

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/armchair_vintage.blend`.
- Contact sheet: [armchair_vintage.jpg](asset_previews/armchair_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `armchair_vintage_01` | Deco club chair | 0.86 × 0.86 × 0.74 | 1700 | box | generated | ok | not run |
| `armchair_vintage_02` | Linen wingback | 0.87 × 0.87 × 1.08 | 2440 | box | generated | ok | not run |
| `armchair_vintage_03` | Deco club chair, green | 0.86 × 0.86 × 0.74 | 1700 | box | generated | ok | not run |

- `armchair_vintage_01` (`assets/models/furniture/armchair_vintage_01.glb`): Tan leather club chair with barrel arms on a walnut ring.
- `armchair_vintage_02` (`assets/models/furniture/armchair_vintage_02.glb`): Cream linen wingback with turned legs and a rose cushion.
- `armchair_vintage_03` (`assets/models/furniture/armchair_vintage_03.glb`): The club chair in green leather.

## bar_cart

- Category `furniture`, priority P3, room: living, dining.
- Replaces: (new).
- Blender source: `assets/blender/furniture/bar_cart.blend`.
- Contact sheet: [bar_cart.jpg](asset_previews/bar_cart.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bar_cart_01` | Brass bar cart | 0.81 × 0.44 × 0.86 | 2996 | box | generated | ok | not run |
| `bar_cart_02` | Oak trolley | 0.91 × 0.53 × 0.84 | 3146 | box | generated | ok | not run |

- `bar_cart_01` (`assets/models/furniture/bar_cart_01.glb`): Brass two-tier cart with mirror trays, bottles below, decanter, glasses and lemons on top.
- `bar_cart_02` (`assets/models/furniture/bar_cart_02.glb`): Oak trolley with a lipped tray, big spoked wheels, bottles and a fruit bowl.

## bar_stool

- Category `furniture`, priority P2, room: kitchen island.
- Replaces: stool1-3.
- Blender source: `assets/blender/furniture/bar_stool.blend`.
- Contact sheet: [bar_stool.jpg](asset_previews/bar_stool.jpg)
- Anchors: seat_height 0.65 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bar_stool_01` | Oak stool with brass ring | 0.38 × 0.38 × 0.65 | 636 | box | generated | ok | not run |
| `bar_stool_02` | Leather counter stool | 0.40 × 0.40 × 0.88 | 520 | box | generated | ok | not run |
| `bar_stool_03` | Rattan drum stool | 0.38 × 0.38 × 0.68 | 1224 | box | generated | ok | not run |
| `bar_stool_04` | Cane-back counter stool | 0.41 × 0.42 × 0.95 | 932 | box | generated | ok | not run |

- `bar_stool_01` (`assets/models/furniture/bar_stool_01.glb`): Round oak seat on four splayed legs with a brass foot ring.
- `bar_stool_02` (`assets/models/furniture/bar_stool_02.glb`): Black metal frame, tan leather seat and a low back pad.
- `bar_stool_03` (`assets/models/furniture/bar_stool_03.glb`): Woven rattan drum body with a sage seat cushion.
- `bar_stool_04` (`assets/models/furniture/bar_stool_04.glb`): Oak stool with a cane back panel, linen seat pad and a brass foot ring.

## bathtub

- Category `furniture`, priority P2, room: ensuite.
- Replaces: bathtub.
- Blender source: `assets/blender/furniture/bathtub.blend`.
- Contact sheet: [bathtub.jpg](asset_previews/bathtub.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bathtub_01` | Freestanding oval tub | 1.71 × 0.81 × 0.96 | 1194 | box | generated | ok | not run |
| `bathtub_02` | Clawfoot roll-top tub | 1.65 × 0.81 × 0.65 | 2298 | box | generated | ok | not run |

- `bathtub_01` (`assets/models/furniture/bathtub_01.glb`): White oval tub with a rolled rim and a floor-standing brass mixer.
- `bathtub_02` (`assets/models/furniture/bathtub_02.glb`): Sage-painted outside, white inside, rolled rim, brass ball-and-claw feet and a brass spout.

## bed_bench

- Category `furniture`, priority P2, room: master.
- Replaces: bench_master.
- Blender source: `assets/blender/furniture/bed_bench.blend`.
- Contact sheet: [bed_bench.jpg](asset_previews/bed_bench.jpg)
- Anchors: seat_height 0.44 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_bench_01` | Tufted linen bench | 1.60 × 0.45 × 0.45 | 824 | box | generated | ok | not run |
| `bed_bench_02` | Oak slat bench | 1.60 × 0.41 × 0.49 | 2068 | box | generated | ok | not run |
| `bed_bench_03` | Velvet storage ottoman | 1.60 × 0.46 × 0.45 | 596 | box | generated | ok | not run |

- `bed_bench_01` (`assets/models/furniture/bed_bench_01.glb`): Padded linen top with button tufting on tapered wooden legs.
- `bed_bench_02` (`assets/models/furniture/bed_bench_02.glb`): Slatted oak bench with a lower shelf and a sage bolster cushion.
- `bed_bench_03` (`assets/models/furniture/bed_bench_03.glb`): Channelled velvet storage box with a padded lid on a slim dark plinth.

## bed_double

- Category `furniture`, priority P1, room: master bedroom.
- Replaces: bed_master.
- Blender source: `assets/blender/furniture/bed_double.blend`.
- Contact sheet: [bed_double.jpg](asset_previews/bed_double.jpg)
- Note: Layout height of bed_master (0.5) is a fitted height; keep these at their own height (uniform scale) when swapping.
- Anchors: mattress_top 0.55 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_01` | Linen channel bed | 1.97 × 2.23 × 0.99 | 3316 | box | generated | ok | not run |
| `bed_double_02` | Oak slatted bed | 2.03 × 2.29 × 1.05 | 3100 | box | generated | ok | not run |
| `bed_double_03` | Arched cane bed | 1.97 × 2.23 × 1.07 | 2244 | box | generated | ok | not run |
| `bed_double_04` | Cream iron bed | 2.03 × 2.28 × 1.21 | 3296 | box | generated | ok | not run |
| `bed_double_05` | Navy wingback bed | 2.02 × 2.27 × 1.20 | 3640 | box | generated | ok | not run |
| `bed_double_06` | Oak four-poster bed | 2.06 × 2.31 × 2.05 | 3712 | box | generated | ok | not run |

- `bed_double_01` (`assets/models/furniture/bed_double_01.glb`): Upholstered frame with a tall channel-tufted linen headboard, cream duvet, sage and pink cushions.
- `bed_double_02` (`assets/models/furniture/bed_double_02.glb`): Solid oak posts, slatted headboard and a low footboard; sage duvet.
- `bed_double_03` (`assets/models/furniture/bed_double_03.glb`): Rattan frame with an arched woven cane headboard; linen bedding with terracotta accents.
- `bed_double_04` (`assets/models/furniture/bed_double_04.glb`): Painted tube head and foot rails with spindles and brass finials; blush duvet.
- `bed_double_05` (`assets/models/furniture/bed_double_05.glb`): Tall rounded navy velvet headboard with side wings and brass studs, on bun feet.
- `bed_double_06` (`assets/models/furniture/bed_double_06.glb`): Turned oak posts and canopy frame with cream drapes tied at each post; blush bedding.

## bed_double_boho

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_boho.blend`.
- Contact sheet: [bed_double_boho.jpg](asset_previews/bed_double_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_boho_01` | Rattan arch bed | 1.80 × 2.13 × 1.20 | 2628 | box | generated | ok | not run |
| `bed_double_boho_02` | Canopy bed | 1.75 × 2.14 × 2.02 | 2252 | box | generated | ok | not run |
| `bed_double_boho_03` | Arch bed, emerald | 1.80 × 2.13 × 1.20 | 2628 | box | generated | ok | not run |

- `bed_double_boho_01` (`assets/models/furniture/bed_double_boho_01.glb`): Low teak bed with an arched rattan headboard, layered mustard and plum.
- `bed_double_boho_02` (`assets/models/furniture/bed_double_boho_02.glb`): Teak canopy bed with draped fabric.
- `bed_double_boho_03` (`assets/models/furniture/bed_double_boho_03.glb`): The arch bed with emerald bedding.

## bed_double_classic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_classic.blend`.
- Contact sheet: [bed_double_classic.jpg](asset_previews/bed_double_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_classic_01` | Four-poster bed | 1.84 × 2.29 × 2.18 | 5360 | box | generated | ok | not run |
| `bed_double_classic_02` | Sleigh bed | 1.67 × 2.39 × 1.19 | 1708 | box | generated | ok | not run |
| `bed_double_classic_03` | Four-poster, green | 1.84 × 2.29 × 2.18 | 5360 | box | generated | ok | not run |

- `bed_double_classic_01` (`assets/models/furniture/bed_double_classic_01.glb`): Mahogany four-poster with a panelled headboard and damask bedding.
- `bed_double_classic_02` (`assets/models/furniture/bed_double_classic_02.glb`): Mahogany sleigh bed with burgundy bedding.
- `bed_double_classic_03` (`assets/models/furniture/bed_double_classic_03.glb`): The four-poster with green bedding.

## bed_double_industrial

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_industrial.blend`.
- Contact sheet: [bed_double_industrial.jpg](asset_previews/bed_double_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_industrial_01` | Pipe bed | 1.73 × 2.15 × 1.18 | 2108 | box | generated | ok | not run |
| `bed_double_industrial_02` | Pipe bed | 1.69 × 2.10 × 1.10 | 1800 | box | generated | ok | not run |
| `bed_double_industrial_03` | Industrial bed, navy | 1.73 × 2.15 × 1.18 | 2108 | box | generated | ok | not run |

- `bed_double_industrial_01` (`assets/models/furniture/bed_double_industrial_01.glb`): Black steel pipe bed with a plank headboard and grey linen.
- `bed_double_industrial_02` (`assets/models/furniture/bed_double_industrial_02.glb`): Black pipe bed with a reclaimed headboard.
- `bed_double_industrial_03` (`assets/models/furniture/bed_double_industrial_03.glb`): The bed with navy bedding.

## bed_double_luxury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_luxury.blend`.
- Contact sheet: [bed_double_luxury.jpg](asset_previews/bed_double_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_luxury_01` | Blush channel bed | 2.02 × 2.23 × 1.22 | 3384 | box | generated | ok | not run |
| `bed_double_luxury_02` | Wingback velvet bed | 1.75 × 2.35 × 1.32 | 1636 | box | generated | ok | not run |
| `bed_double_luxury_03` | Channel bed, emerald | 2.02 × 2.23 × 1.22 | 3384 | box | generated | ok | not run |

- `bed_double_luxury_01` (`assets/models/furniture/bed_double_luxury_01.glb`): Blush velvet bed with a tall channel-tufted headboard.
- `bed_double_luxury_02` (`assets/models/furniture/bed_double_luxury_02.glb`): Navy velvet bed with a curved wingback headboard.
- `bed_double_luxury_03` (`assets/models/furniture/bed_double_luxury_03.glb`): The channel bed in emerald velvet.

## bed_double_midcentury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_midcentury.blend`.
- Contact sheet: [bed_double_midcentury.jpg](asset_previews/bed_double_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_midcentury_01` | Walnut platform bed | 2.70 × 2.10 × 0.90 | 2184 | box | generated | ok | not run |
| `bed_double_midcentury_02` | Teak panel bed | 2.50 × 2.11 × 0.90 | 1760 | box | generated | ok | not run |
| `bed_double_midcentury_03` | Mid-century bed, recoloured | 2.70 × 2.10 × 0.90 | 2184 | box | generated | ok | not run |

- `bed_double_midcentury_01` (`assets/models/furniture/bed_double_midcentury_01.glb`): Low walnut bed with a wide headboard and built-in side shelves, teal duvet.
- `bed_double_midcentury_02` (`assets/models/furniture/bed_double_midcentury_02.glb`): Teak bed with a wide panel headboard and side tables.
- `bed_double_midcentury_03` (`assets/models/furniture/bed_double_midcentury_03.glb`): The bed with other bedding.

## bed_double_minimal

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_minimal.blend`.
- Contact sheet: [bed_double_minimal.jpg](asset_previews/bed_double_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_minimal_01` | Minimal platform bed | 1.90 × 2.21 × 0.97 | 1088 | box | generated | ok | not run |
| `bed_double_minimal_02` | Floating box bed | 1.75 × 2.21 × 0.90 | 1412 | box | generated | ok | not run |
| `bed_double_minimal_03` | Minimal platform bed, dark oak | 1.90 × 2.21 × 0.97 | 1088 | box | generated | ok | not run |

- `bed_double_minimal_01` (`assets/models/furniture/bed_double_minimal_01.glb`): Low ash platform bed with a grey padded headboard and white linen.
- `bed_double_minimal_02` (`assets/models/furniture/bed_double_minimal_02.glb`): White box bed with warm grey linen.
- `bed_double_minimal_03` (`assets/models/furniture/bed_double_minimal_03.glb`): The platform bed in dark oak.

## bed_double_retro

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_retro.blend`.
- Contact sheet: [bed_double_retro.jpg](asset_previews/bed_double_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_retro_01` | 70s platform bed | 2.70 × 2.29 × 1.06 | 3120 | box | generated | ok | not run |
| `bed_double_retro_02` | 80s memphis bed | 1.64 × 2.16 × 1.15 | 1688 | box | generated | ok | not run |
| `bed_double_retro_03` | 70s platform bed, avocado | 2.70 × 2.29 × 1.06 | 3120 | box | generated | ok | not run |

- `bed_double_retro_01` (`assets/models/furniture/bed_double_retro_01.glb`): Walnut platform with a padded headboard, side shelves and lamps.
- `bed_double_retro_02` (`assets/models/furniture/bed_double_retro_02.glb`): Black bed with a colour-block headboard.
- `bed_double_retro_03` (`assets/models/furniture/bed_double_retro_03.glb`): The platform bed with avocado padding.

## bed_double_rustic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_rustic.blend`.
- Contact sheet: [bed_double_rustic.jpg](asset_previews/bed_double_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_rustic_01` | Iron farmhouse bed | 1.73 × 2.16 × 1.30 | 2720 | box | generated | ok | not run |
| `bed_double_rustic_02` | Log bed | 1.82 × 2.17 × 1.10 | 1648 | box | generated | ok | not run |
| `bed_double_rustic_03` | Iron bed, sage bedding | 1.73 × 2.16 × 1.30 | 2720 | box | generated | ok | not run |

- `bed_double_rustic_01` (`assets/models/furniture/bed_double_rustic_01.glb`): Wrought iron bed with brass finials and a patchwork quilt.
- `bed_double_rustic_02` (`assets/models/furniture/bed_double_rustic_02.glb`): Log bed with a patchwork quilt.
- `bed_double_rustic_03` (`assets/models/furniture/bed_double_rustic_03.glb`): The iron bed with sage bedding.

## bed_double_scandi

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_scandi.blend`.
- Contact sheet: [bed_double_scandi.jpg](asset_previews/bed_double_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_scandi_01` | Scandi slatted bed | 1.67 × 2.10 × 1.00 | 3352 | box | generated | ok | not run |
| `bed_double_scandi_02` | Spindle bed | 1.68 × 2.08 × 1.05 | 1876 | box | generated | ok | not run |
| `bed_double_scandi_03` | Spindle bed, sage | 1.68 × 2.08 × 1.05 | 1876 | box | generated | ok | not run |

- `bed_double_scandi_01` (`assets/models/furniture/bed_double_scandi_01.glb`): Birch bed with a slatted headboard, sage and white linen and a sheepskin pillow.
- `bed_double_scandi_02` (`assets/models/furniture/bed_double_scandi_02.glb`): Oak bed with a spindle headboard and blue bedding.
- `bed_double_scandi_03` (`assets/models/furniture/bed_double_scandi_03.glb`): The spindle bed with sage bedding.

## bed_double_vintage

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bed_double_vintage.blend`.
- Contact sheet: [bed_double_vintage.jpg](asset_previews/bed_double_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_double_vintage_01` | Brass bedstead | 1.59 × 2.14 × 1.45 | 3156 | box | generated | ok | not run |
| `bed_double_vintage_02` | Deco waterfall bed | 1.60 × 2.15 × 1.20 | 1668 | box | generated | ok | not run |
| `bed_double_vintage_03` | Iron bedstead, white | 1.59 × 2.14 × 1.45 | 3156 | box | generated | ok | not run |

- `bed_double_vintage_01` (`assets/models/furniture/bed_double_vintage_01.glb`): Brass bed with ball finials and a faded rose quilt.
- `bed_double_vintage_02` (`assets/models/furniture/bed_double_vintage_02.glb`): Walnut bed with rounded ends and chrome bands.
- `bed_double_vintage_03` (`assets/models/furniture/bed_double_vintage_03.glb`): The bedstead painted white with a blue quilt.

## bed_single

- Category `furniture`, priority P1, room: girl's and boy's rooms.
- Replaces: bed_girl, bed_boy.
- Blender source: `assets/blender/furniture/bed_single.blend`.
- Contact sheet: [bed_single.jpg](asset_previews/bed_single.jpg)
- Anchors: mattress_top 0.38 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bed_single_01` | Little house bed | 1.13 × 2.04 × 1.38 | 1780 | box | generated | ok | not run |
| `bed_single_02` | Scalloped sage bed | 1.26 × 2.10 × 0.94 | 2376 | box | generated | ok | not run |
| `bed_single_03` | Captain's bed | 1.21 × 2.11 × 0.95 | 2032 | box | generated | ok | not run |
| `bed_single_04` | Montessori floor bed | 1.15 × 2.15 × 0.65 | 3408 | box | generated | ok | not run |
| `bed_single_05` | Spindle daybed | 1.08 × 2.11 × 0.92 | 3200 | box | generated | ok | not run |

- `bed_single_01` (`assets/models/furniture/bed_single_01.glb`): Low oak bed inside a house-shaped frame with pennants and a plush toy.
- `bed_single_02` (`assets/models/furniture/bed_single_02.glb`): Upholstered sage frame with a scalloped headboard on oak legs. Anchors: {'mattress_top': 0.5}.
- `bed_single_03` (`assets/models/furniture/bed_single_03.glb`): Painted base with two denim drawers, panel headboard and navy bedding. Anchors: {'mattress_top': 0.58}.
- `bed_single_04` (`assets/models/furniture/bed_single_04.glb`): Low oak platform with short guard rails, ball-topped posts and a plush bear. Anchors: {'mattress_top': 0.28}.
- `bed_single_05` (`assets/models/furniture/bed_single_05.glb`): White spindle daybed with ochre bolsters and cushions along the wall side. Anchors: {'mattress_top': 0.47}.

## bookshelf

- Category `furniture`, priority P2, room: study, boy's room, girl's room.
- Replaces: bookshelf, shelf_boy.
- Blender source: `assets/blender/furniture/bookshelf.blend`.
- Contact sheet: [bookshelf.jpg](asset_previews/bookshelf.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_01` | Oak bookcase | 1.02 × 0.38 × 1.90 | 6862 | box | generated | ok | not run |
| `bookshelf_02` | Walnut ladder shelf | 1.00 × 0.48 × 1.91 | 4592 | box | generated | ok | not run |
| `bookshelf_03` | Cube storage | 1.00 × 0.38 × 1.40 | 6060 | box | generated | ok | not run |
| `bookshelf_04` | Arched glass bookcase | 1.00 × 0.44 × 1.98 | 9820 | box | generated | ok | not run |

- `bookshelf_01` (`assets/models/furniture/bookshelf_01.glb`): Four shelves of mixed books and a glazed jar, 1.9 m tall.
- `bookshelf_02` (`assets/models/furniture/bookshelf_02.glb`): Leaning ladder rails with shelves narrowing upward, books on each.
- `bookshelf_03` (`assets/models/furniture/bookshelf_03.glb`): Cream 3x4 cube unit with fabric bins and books, 1.4 m tall (kids' rooms).
- `bookshelf_04` (`assets/models/furniture/bookshelf_04.glb`): Oak bookcase with an arched crown, open glazing-bar doors over full shelves and two drawers below.

## bookshelf_boho

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_boho.blend`.
- Contact sheet: [bookshelf_boho.jpg](asset_previews/bookshelf_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_boho_01` | Bamboo étagère | 0.91 × 0.45 × 1.87 | 6968 | box | generated | ok | not run |
| `bookshelf_boho_02` | Arched bookcase | 0.90 × 0.45 × 1.90 | 2544 | box | generated | ok | not run |
| `bookshelf_boho_03` | Etagere, teak | 0.91 × 0.45 × 1.87 | 6968 | box | generated | ok | not run |

- `bookshelf_boho_01` (`assets/models/furniture/bookshelf_boho_01.glb`): Bamboo shelves with baskets, trailing plants, books and pottery.
- `bookshelf_boho_02` (`assets/models/furniture/bookshelf_boho_02.glb`): Arched teak bookcase with books, a basket and a plant.
- `bookshelf_boho_03` (`assets/models/furniture/bookshelf_boho_03.glb`): The étagère in teak.

## bookshelf_classic

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_classic.blend`.
- Contact sheet: [bookshelf_classic.jpg](asset_previews/bookshelf_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_classic_01` | Library bookcase | 1.19 × 0.45 × 2.00 | 3072 | box | generated | ok | not run |
| `bookshelf_classic_02` | Glazed bookcase | 1.19 × 0.47 × 2.03 | 2852 | box | generated | ok | not run |
| `bookshelf_classic_03` | Library bookcase, walnut | 1.19 × 0.45 × 2.00 | 3072 | box | generated | ok | not run |

- `bookshelf_classic_01` (`assets/models/furniture/bookshelf_classic_01.glb`): Tall mahogany bookcase with a cornice, books and a panelled cupboard.
- `bookshelf_classic_02` (`assets/models/furniture/bookshelf_classic_02.glb`): Mahogany bookcase with astragal glass doors.
- `bookshelf_classic_03` (`assets/models/furniture/bookshelf_classic_03.glb`): The library bookcase in walnut.

## bookshelf_industrial

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_industrial.blend`.
- Contact sheet: [bookshelf_industrial.jpg](asset_previews/bookshelf_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_industrial_01` | Pipe shelving | 1.10 × 0.32 × 2.00 | 2080 | box | generated | ok | not run |
| `bookshelf_industrial_02` | X-braced shelf | 1.15 × 0.39 × 1.90 | 788 | box | generated | ok | not run |
| `bookshelf_industrial_03` | X-braced shelf, raw steel | 1.15 × 0.39 × 1.90 | 788 | box | generated | ok | not run |

- `bookshelf_industrial_01` (`assets/models/furniture/bookshelf_industrial_01.glb`): Black pipe shelving with reclaimed plank shelves, books and a bulb.
- `bookshelf_industrial_02` (`assets/models/furniture/bookshelf_industrial_02.glb`): Black pipe shelf with reclaimed boards and X-bracing.
- `bookshelf_industrial_03` (`assets/models/furniture/bookshelf_industrial_03.glb`): Raw steel shelf with light oak boards.

## bookshelf_luxury

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_luxury.blend`.
- Contact sheet: [bookshelf_luxury.jpg](asset_previews/bookshelf_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_luxury_01` | Gold glass étagère | 1.00 × 0.38 × 1.90 | 1568 | box | generated | ok | not run |
| `bookshelf_luxury_02` | Lit niche wall unit | 1.20 × 0.40 × 1.95 | 1868 | box | generated | ok | not run |
| `bookshelf_luxury_03` | Gold etagere, clear glass | 1.00 × 0.38 × 1.90 | 1568 | box | generated | ok | not run |

- `bookshelf_luxury_01` (`assets/models/furniture/bookshelf_luxury_01.glb`): Gold frame shelves with smoked glass, books, vases and a ring sculpture.
- `bookshelf_luxury_02` (`assets/models/furniture/bookshelf_luxury_02.glb`): Walnut wall unit with lit niches and gold rims.
- `bookshelf_luxury_03` (`assets/models/furniture/bookshelf_luxury_03.glb`): The étagère with clear glass shelves.

## bookshelf_midcentury

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_midcentury.blend`.
- Contact sheet: [bookshelf_midcentury.jpg](asset_previews/bookshelf_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_midcentury_01` | Walnut wall unit | 1.00 × 0.34 × 1.90 | 1336 | box | generated | ok | not run |
| `bookshelf_midcentury_02` | Wall system shelving | 1.20 × 0.36 × 1.95 | 664 | box | generated | ok | not run |
| `bookshelf_midcentury_03` | Wall system, orange | 1.20 × 0.36 × 1.95 | 664 | box | generated | ok | not run |

- `bookshelf_midcentury_01` (`assets/models/furniture/bookshelf_midcentury_01.glb`): Ladder-frame walnut unit with a mustard drop-front, books and ceramics.
- `bookshelf_midcentury_02` (`assets/models/furniture/bookshelf_midcentury_02.glb`): Walnut wall system with a cabinet, shelves and books.
- `bookshelf_midcentury_03` (`assets/models/furniture/bookshelf_midcentury_03.glb`): The wall system with an orange door.

## bookshelf_minimal

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_minimal.blend`.
- Contact sheet: [bookshelf_minimal.jpg](asset_previews/bookshelf_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_minimal_01` | Minimal steel bookshelf | 0.90 × 0.35 × 1.90 | 472 | box | generated | ok | not run |
| `bookshelf_minimal_02` | White grid shelf | 1.02 × 0.33 × 1.80 | 536 | box | generated | ok | not run |
| `bookshelf_minimal_03` | Minimal steel bookshelf, dark oak | 0.90 × 0.35 × 1.90 | 472 | box | generated | ok | not run |

- `bookshelf_minimal_01` (`assets/models/furniture/bookshelf_minimal_01.glb`): Thin black frame with ash shelves, a few books and a vase.
- `bookshelf_minimal_02` (`assets/models/furniture/bookshelf_minimal_02.glb`): White box grid with books, a vase and a sphere.
- `bookshelf_minimal_03` (`assets/models/furniture/bookshelf_minimal_03.glb`): Black frame with dark oak shelves.

## bookshelf_retro

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_retro.blend`.
- Contact sheet: [bookshelf_retro.jpg](asset_previews/bookshelf_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_retro_01` | 70s cube shelves | 1.23 × 0.38 × 1.20 | 1108 | box | generated | ok | not run |
| `bookshelf_retro_02` | 50s ladder shelf | 1.01 × 0.31 × 1.56 | 1372 | box | generated | ok | not run |
| `bookshelf_retro_03` | Cube shelves, teal | 1.23 × 0.38 × 1.20 | 1108 | box | generated | ok | not run |

- `bookshelf_retro_01` (`assets/models/furniture/bookshelf_retro_01.glb`): White and orange cubes with records, a turntable and books.
- `bookshelf_retro_02` (`assets/models/furniture/bookshelf_retro_02.glb`): Black wire ladder shelf with walnut shelves and brass balls.
- `bookshelf_retro_03` (`assets/models/furniture/bookshelf_retro_03.glb`): The cube shelves with teal cubes.

## bookshelf_rustic

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_rustic.blend`.
- Contact sheet: [bookshelf_rustic.jpg](asset_previews/bookshelf_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_rustic_01` | Pine bookcase | 1.08 × 0.40 × 1.90 | 1156 | box | generated | ok | not run |
| `bookshelf_rustic_02` | Pine open shelves | 1.00 × 0.38 × 1.85 | 1484 | box | generated | ok | not run |
| `bookshelf_rustic_03` | Rustic bookshelf, dark | 1.08 × 0.40 × 1.90 | 1156 | box | generated | ok | not run |

- `bookshelf_rustic_01` (`assets/models/furniture/bookshelf_rustic_01.glb`): Knotty pine bookcase with a crown, baskets, jars and books.
- `bookshelf_rustic_02` (`assets/models/furniture/bookshelf_rustic_02.glb`): Pine shelves with baskets, plates and books.
- `bookshelf_rustic_03` (`assets/models/furniture/bookshelf_rustic_03.glb`): The bookshelf in dark wood.

## bookshelf_scandi

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_scandi.blend`.
- Contact sheet: [bookshelf_scandi.jpg](asset_previews/bookshelf_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_scandi_01` | Scandi ladder shelf | 0.84 × 0.55 × 1.81 | 1180 | box | generated | ok | not run |
| `bookshelf_scandi_02` | Birch ladder shelf | 0.74 × 0.50 × 1.81 | 376 | box | generated | ok | not run |
| `bookshelf_scandi_03` | Scandi bookshelf, oak | 0.84 × 0.55 × 1.81 | 1180 | box | generated | ok | not run |

- `bookshelf_scandi_01` (`assets/models/furniture/bookshelf_scandi_01.glb`): Leaning birch ladder shelf with books, a basket and plants.
- `bookshelf_scandi_02` (`assets/models/furniture/bookshelf_scandi_02.glb`): Leaning birch ladder shelf with books and a plant.
- `bookshelf_scandi_03` (`assets/models/furniture/bookshelf_scandi_03.glb`): The bookshelf in oak.

## bookshelf_vintage

- Category `furniture`, priority P3, room: living, study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/bookshelf_vintage.blend`.
- Contact sheet: [bookshelf_vintage.jpg](asset_previews/bookshelf_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookshelf_vintage_01` | Waterfall bookcase | 1.00 × 0.32 × 1.50 | 882 | box | generated | ok | not run |
| `bookshelf_vintage_02` | Barrister bookcase | 0.95 × 0.39 × 1.65 | 3164 | box | generated | ok | not run |
| `bookshelf_vintage_03` | Waterfall bookcase, white | 1.00 × 0.32 × 1.50 | 882 | box | generated | ok | not run |

- `bookshelf_vintage_01` (`assets/models/furniture/bookshelf_vintage_01.glb`): Deco bookcase with stepped rounded sides, books and a bust.
- `bookshelf_vintage_02` (`assets/models/furniture/bookshelf_vintage_02.glb`): Stacked glass-front sections in dark oak.
- `bookshelf_vintage_03` (`assets/models/furniture/bookshelf_vintage_03.glb`): The waterfall bookcase painted white.

## clothes_rail

- Category `furniture`, priority P4, room: bedroom, dressing.
- Replaces: (new).
- Blender source: `assets/blender/furniture/clothes_rail.blend`.
- Contact sheet: [clothes_rail.jpg](asset_previews/clothes_rail.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `clothes_rail_01` | Brass clothes rail | 1.20 × 0.48 × 1.59 | 1472 | box | generated | ok | not run |

- `clothes_rail_01` (`assets/models/furniture/clothes_rail_01.glb`): Brass rail on an oak shelf base with dresses, shirts and coats, folded knits, a basket and shoes.

## coat_stand

- Category `furniture`, priority P3, room: entrance hall.
- Replaces: coat_stand.
- Blender source: `assets/blender/furniture/coat_stand.blend`.
- Contact sheet: [coat_stand.jpg](asset_previews/coat_stand.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coat_stand_01` | Turned coat stand | 0.40 × 0.40 × 1.80 | 810 | cylinder r 0.2 | generated | ok | not run |
| `coat_stand_02` | A-frame coat rack | 0.44 × 0.40 × 1.80 | 532 | cylinder r 0.2 | generated | ok | not run |
| `coat_stand_03` | Bentwood coat tree | 0.38 × 0.38 × 1.80 | 1102 | cylinder r 0.2 | generated | ok | not run |

- `coat_stand_01` (`assets/models/furniture/coat_stand_01.glb`): Turned wooden pole with six brass-tipped hooks and an ochre coat.
- `coat_stand_02` (`assets/models/furniture/coat_stand_02.glb`): Oak A-frame with a hook rail, shoe shelf and a basket.
- `coat_stand_03` (`assets/models/furniture/coat_stand_03.glb`): Dark bentwood tree with curled feet, S-hooks, an umbrella ring and a navy umbrella.

## coffee_table

- Category `furniture`, priority P1, room: living.
- Replaces: coffee_table.
- Blender source: `assets/blender/furniture/coffee_table.blend`.
- Contact sheet: [coffee_table.jpg](asset_previews/coffee_table.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_01` | Oak shelf coffee table | 1.20 × 0.70 × 0.40 | 832 | box | generated | ok | not run |
| `coffee_table_02` | Oval walnut coffee table | 1.20 × 0.70 × 0.40 | 620 | box | generated | ok | not run |
| `coffee_table_03` | Basket trunk table | 1.22 × 0.77 × 0.40 | 688 | box | generated | ok | not run |
| `coffee_table_04` | Travertine pedestal table | 1.20 × 0.70 × 0.40 | 688 | box | generated | ok | not run |
| `coffee_table_05` | Nesting table pair | 1.13 × 0.70 × 0.40 | 1000 | box | generated | ok | not run |

- `coffee_table_01` (`assets/models/furniture/coffee_table_01.glb`): Soft-cornered oak top, square legs, lower shelf with books and a no props on top (room decor adds those).
- `coffee_table_02` (`assets/models/furniture/coffee_table_02.glb`): Oval walnut top on four splayed round legs.
- `coffee_table_03` (`assets/models/furniture/coffee_table_03.glb`): Chunky light-wood trunk with two woven basket drawers.
- `coffee_table_04` (`assets/models/furniture/coffee_table_04.glb`): Rounded travertine top on a solid racetrack pedestal with two fine grooves.
- `coffee_table_05` (`assets/models/furniture/coffee_table_05.glb`): Round oak tripod table with a lower black table tucked under one side.

## coffee_table_boho

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_boho.blend`.
- Contact sheet: [coffee_table_boho.jpg](asset_previews/coffee_table_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_boho_01` | Moroccan tray table | 0.93 × 0.93 × 0.63 | 1596 | box | generated | ok | not run |
| `coffee_table_boho_02` | Inlay coffee table | 1.00 × 1.00 × 0.52 | 812 | box | generated | ok | not run |
| `coffee_table_boho_03` | Tray table, black | 0.93 × 0.93 × 0.63 | 1596 | box | generated | ok | not run |

- `coffee_table_boho_01` (`assets/models/furniture/coffee_table_boho_01.glb`): Engraved brass tray on a folding wood stand with tea glasses and a vase.
- `coffee_table_boho_02` (`assets/models/furniture/coffee_table_boho_02.glb`): Low teak table with a diamond inlay top.
- `coffee_table_boho_03` (`assets/models/furniture/coffee_table_boho_03.glb`): The tray table with a black tray.

## coffee_table_classic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_classic.blend`.
- Contact sheet: [coffee_table_classic.jpg](asset_previews/coffee_table_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_classic_01` | Mahogany coffee table | 1.20 × 0.65 × 0.70 | 1508 | box | generated | ok | not run |
| `coffee_table_classic_02` | Tufted ottoman table | 1.00 × 0.65 × 0.42 | 1768 | box | generated | ok | not run |
| `coffee_table_classic_03` | Tufted ottoman, leather | 1.00 × 0.65 × 0.42 | 1768 | box | generated | ok | not run |

- `coffee_table_classic_01` (`assets/models/furniture/coffee_table_classic_01.glb`): Mahogany table with turned legs, a shelf and a silver tea tray.
- `coffee_table_classic_02` (`assets/models/furniture/coffee_table_classic_02.glb`): Burgundy tufted ottoman with a silver tray.
- `coffee_table_classic_03` (`assets/models/furniture/coffee_table_classic_03.glb`): Dark leather tufted ottoman.

## coffee_table_industrial

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_industrial.blend`.
- Contact sheet: [coffee_table_industrial.jpg](asset_previews/coffee_table_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_industrial_01` | Factory cart table | 1.20 × 0.70 × 0.38 | 1338 | box | generated | ok | not run |
| `coffee_table_industrial_02` | Factory cart table | 1.20 × 0.74 × 0.41 | 384 | box | generated | ok | not run |
| `coffee_table_industrial_03` | Industrial table, concrete | 1.20 × 0.70 × 0.38 | 1338 | box | generated | ok | not run |

- `coffee_table_industrial_01` (`assets/models/furniture/coffee_table_industrial_01.glb`): Reclaimed plank coffee table on a steel frame with cast-iron wheels.
- `coffee_table_industrial_02` (`assets/models/furniture/coffee_table_industrial_02.glb`): Reclaimed cart table with cast wheels.
- `coffee_table_industrial_03` (`assets/models/furniture/coffee_table_industrial_03.glb`): The coffee table with a concrete top.

## coffee_table_luxury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_luxury.blend`.
- Contact sheet: [coffee_table_luxury.jpg](asset_previews/coffee_table_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_luxury_01` | Marble nesting tables | 1.37 × 1.10 × 0.60 | 1892 | box | generated | ok | not run |
| `coffee_table_luxury_02` | Travertine and glass table | 1.30 × 0.70 × 0.60 | 472 | box | generated | ok | not run |
| `coffee_table_luxury_03` | Nesting tables, travertine | 1.37 × 1.10 × 0.60 | 1892 | box | generated | ok | not run |

- `coffee_table_luxury_01` (`assets/models/furniture/coffee_table_luxury_01.glb`): Pair of round marble tables on gold drums with books and a bowl.
- `coffee_table_luxury_02` (`assets/models/furniture/coffee_table_luxury_02.glb`): Smoked glass top on a travertine block.
- `coffee_table_luxury_03` (`assets/models/furniture/coffee_table_luxury_03.glb`): The nesting tables in travertine and brass.

## coffee_table_midcentury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_midcentury.blend`.
- Contact sheet: [coffee_table_midcentury.jpg](asset_previews/coffee_table_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_midcentury_01` | Surfboard coffee table | 1.40 × 0.61 × 0.59 | 592 | box | generated | ok | not run |
| `coffee_table_midcentury_02` | Surfboard table | 1.40 × 0.50 × 0.45 | 404 | box | generated | ok | not run |
| `coffee_table_midcentury_03` | Surfboard table, teak | 1.40 × 0.50 × 0.45 | 404 | box | generated | ok | not run |

- `coffee_table_midcentury_01` (`assets/models/furniture/coffee_table_midcentury_01.glb`): Walnut surfboard table on splayed legs with a vase, a book and a record.
- `coffee_table_midcentury_02` (`assets/models/furniture/coffee_table_midcentury_02.glb`): Long racetrack walnut table on splayed legs.
- `coffee_table_midcentury_03` (`assets/models/furniture/coffee_table_midcentury_03.glb`): The surfboard table in teak.

## coffee_table_minimal

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_minimal.blend`.
- Contact sheet: [coffee_table_minimal.jpg](asset_previews/coffee_table_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_minimal_01` | Minimal slab coffee table | 1.20 × 0.60 × 0.41 | 426 | box | generated | ok | not run |
| `coffee_table_minimal_02` | Travertine drum table | 0.84 × 0.84 × 0.38 | 552 | box | generated | ok | not run |
| `coffee_table_minimal_03` | Concrete drum table | 0.84 × 0.84 × 0.38 | 552 | box | generated | ok | not run |

- `coffee_table_minimal_01` (`assets/models/furniture/coffee_table_minimal_01.glb`): Low white slab table on a recessed black base, one book and a bowl.
- `coffee_table_minimal_02` (`assets/models/furniture/coffee_table_minimal_02.glb`): Round travertine drum coffee table.
- `coffee_table_minimal_03` (`assets/models/furniture/coffee_table_minimal_03.glb`): Round concrete drum coffee table.

## coffee_table_retro

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_retro.blend`.
- Contact sheet: [coffee_table_retro.jpg](asset_previews/coffee_table_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_retro_01` | 80s memphis table | 1.10 × 0.60 × 0.41 | 780 | box | generated | ok | not run |
| `coffee_table_retro_02` | 70s smoked glass table | 1.23 × 0.68 × 0.64 | 400 | box | generated | ok | not run |
| `coffee_table_retro_03` | 80s memphis table, swapped | 1.10 × 0.60 × 0.41 | 780 | box | generated | ok | not run |

- `coffee_table_retro_01` (`assets/models/furniture/coffee_table_retro_01.glb`): White laminate top with squiggles on a pink cylinder and a teal cube.
- `coffee_table_retro_02` (`assets/models/furniture/coffee_table_retro_02.glb`): Chrome frame table with smoked glass shelves.
- `coffee_table_retro_03` (`assets/models/furniture/coffee_table_retro_03.glb`): The memphis table with a teal drum and pink cube.

## coffee_table_rustic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_rustic.blend`.
- Contact sheet: [coffee_table_rustic.jpg](asset_previews/coffee_table_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_rustic_01` | Pine X coffee table | 1.30 × 0.70 × 0.71 | 920 | box | generated | ok | not run |
| `coffee_table_rustic_02` | Stump slab table | 1.00 × 0.77 × 0.40 | 560 | box | generated | ok | not run |
| `coffee_table_rustic_03` | Rustic coffee table, dark | 1.30 × 0.70 × 0.71 | 920 | box | generated | ok | not run |

- `coffee_table_rustic_01` (`assets/models/furniture/coffee_table_rustic_01.glb`): Chunky knotty pine table with an X front, a basket and an iron lantern.
- `coffee_table_rustic_02` (`assets/models/furniture/coffee_table_rustic_02.glb`): Live-edge pine slab on a stump.
- `coffee_table_rustic_03` (`assets/models/furniture/coffee_table_rustic_03.glb`): The coffee table in dark wood.

## coffee_table_scandi

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_scandi.blend`.
- Contact sheet: [coffee_table_scandi.jpg](asset_previews/coffee_table_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_scandi_01` | Scandi round tray table | 0.90 × 0.90 × 0.55 | 1412 | box | generated | ok | not run |
| `coffee_table_scandi_02` | Oval oak table | 1.15 × 0.62 × 0.66 | 1024 | box | generated | ok | not run |
| `coffee_table_scandi_03` | Scandi coffee table, oak | 0.90 × 0.90 × 0.55 | 1412 | box | generated | ok | not run |

- `coffee_table_scandi_01` (`assets/models/furniture/coffee_table_scandi_01.glb`): Round birch tray-top coffee table with a white lower shelf, vase, book and candle.
- `coffee_table_scandi_02` (`assets/models/furniture/coffee_table_scandi_02.glb`): Oval oak table with a white shelf.
- `coffee_table_scandi_03` (`assets/models/furniture/coffee_table_scandi_03.glb`): The coffee table in oak and sage.

## coffee_table_vintage

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/coffee_table_vintage.blend`.
- Contact sheet: [coffee_table_vintage.jpg](asset_previews/coffee_table_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_table_vintage_01` | Deco racetrack table | 1.16 × 0.61 × 0.64 | 744 | box | generated | ok | not run |
| `coffee_table_vintage_02` | Steamer trunk table | 1.02 × 0.58 × 0.64 | 1376 | box | generated | ok | not run |
| `coffee_table_vintage_03` | Racetrack table, limed oak | 1.16 × 0.61 × 0.64 | 744 | box | generated | ok | not run |

- `coffee_table_vintage_01` (`assets/models/furniture/coffee_table_vintage_01.glb`): Rounded walnut coffee table with a black band on a stepped base.
- `coffee_table_vintage_02` (`assets/models/furniture/coffee_table_vintage_02.glb`): Tan leather steamer trunk with walnut slats and brass corners.
- `coffee_table_vintage_03` (`assets/models/furniture/coffee_table_vintage_03.glb`): The racetrack table in pale limed oak.

## console_table

- Category `furniture`, priority P2, room: halls.
- Replaces: console_hall0, hall_console, shoe_bench.
- Blender source: `assets/blender/furniture/console_table.blend`.
- Contact sheet: [console_table.jpg](asset_previews/console_table.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `console_table_01` | Oak and iron console | 1.20 × 0.38 × 0.80 | 480 | box | generated | ok | not run |
| `console_table_02` | Half-moon console | 1.20 × 0.43 × 0.80 | 436 | box | generated | ok | not run |
| `console_table_03` | Walnut slat console | 1.22 × 0.39 × 0.80 | 4296 | box | generated | ok | not run |
| `console_table_04` | Walnut waterfall console | 1.20 × 0.40 × 0.80 | 552 | box | generated | ok | not run |

- `console_table_01` (`assets/models/furniture/console_table_01.glb`): Oak top and shelf on black legs with two baskets.
- `console_table_02` (`assets/models/furniture/console_table_02.glb`): Cream demilune with a drawer and a brass knob.
- `console_table_03` (`assets/models/furniture/console_table_03.glb`): Two drawers over slatted doors on tapered legs.
- `console_table_04` (`assets/models/furniture/console_table_04.glb`): One bent walnut board forms top and sides, with a slim drawer and a lower shelf with books.

## desk

- Category `furniture`, priority P2, room: study, bedrooms.
- Replaces: desk, desk_girl, desk_boy, desk_master.
- Blender source: `assets/blender/furniture/desk.blend`.
- Contact sheet: [desk.jpg](asset_previews/desk.jpg)
- Anchors: top_height 0.75 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_01` | Oak writing desk | 1.40 × 0.70 × 0.75 | 580 | box | generated | ok | not run |
| `desk_02` | Cream hutch desk | 1.40 × 0.68 × 1.09 | 996 | box | generated | ok | not run |
| `desk_03` | Trestle desk | 1.40 × 0.70 × 0.76 | 200 | box | generated | ok | not run |
| `desk_04` | Roll-top writing desk | 1.40 × 0.74 × 1.16 | 1784 | box | generated | ok | not run |

- `desk_01` (`assets/models/furniture/desk_01.glb`): Tapered legs, a drawer box with a brass knob and a modesty board.
- `desk_02` (`assets/models/furniture/desk_02.glb`): Drawer pedestal, walnut top and a low open hutch shelf.
- `desk_03` (`assets/models/furniture/desk_03.glb`): Light soft-cornered top on black metal A-frames.
- `desk_04` (`assets/models/furniture/desk_04.glb`): Twin drawer pedestals, a leather writing pad and a curved slatted hood over pigeonholes.

## desk_boho

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_boho.blend`.
- Contact sheet: [desk_boho.jpg](asset_previews/desk_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_boho_01` | Boho writing desk | 1.27 × 0.68 × 0.96 | 3608 | box | generated | ok | not run |
| `desk_boho_02` | Rattan drum desk | 1.30 × 0.60 × 1.46 | 1832 | box | generated | ok | not run |
| `desk_boho_03` | Boho desk, dark | 1.27 × 0.68 × 0.96 | 3608 | box | generated | ok | not run |

- `desk_boho_01` (`assets/models/furniture/desk_boho_01.glb`): Teak desk on wrapped rattan legs with a cane drawer and a pothos.
- `desk_boho_02` (`assets/models/furniture/desk_boho_02.glb`): Teak top on rattan drum legs with a cactus.
- `desk_boho_03` (`assets/models/furniture/desk_boho_03.glb`): The boho desk in dark wood.

## desk_chair

- Category `furniture`, priority P2, room: study, bedrooms.
- Replaces: desk_chair, chair_master.
- Blender source: `assets/blender/furniture/desk_chair.blend`.
- Contact sheet: [desk_chair.jpg](asset_previews/desk_chair.jpg)
- Anchors: seat_height 0.47 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_01` | Ochre task chair | 0.57 × 0.55 × 0.97 | 1064 | box | generated | ok | not run |
| `desk_chair_02` | Captain's swivel chair | 0.48 × 0.49 × 0.79 | 776 | box | generated | ok | not run |
| `desk_chair_03` | Sage school chair | 0.44 × 0.43 × 0.84 | 556 | box | generated | ok | not run |
| `desk_chair_04` | Cane-back swivel chair | 0.55 × 0.52 × 0.90 | 1524 | box | generated | ok | not run |

- `desk_chair_01` (`assets/models/furniture/desk_chair_01.glb`): Five-star base with castors, upholstered ochre seat and back.
- `desk_chair_02` (`assets/models/furniture/desk_chair_02.glb`): Round wooden seat on a swivel column with a curved spindle back.
- `desk_chair_03` (`assets/models/furniture/desk_chair_03.glb`): Rounded sage seat and curved back on oak legs with a pink pad.
- `desk_chair_04` (`assets/models/furniture/desk_chair_04.glb`): Oak swivel chair on brass castors with a curved cane back and a linen seat.

## desk_chair_boho

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_boho.blend`.
- Contact sheet: [desk_chair_boho.jpg](asset_previews/desk_chair_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_boho_01` | Cane-back chair | 0.44 × 0.48 × 0.88 | 704 | box | generated | ok | not run |
| `desk_chair_boho_02` | Rattan bucket chair | 0.64 × 0.60 × 0.84 | 762 | box | generated | ok | not run |
| `desk_chair_boho_03` | Cane chair, terracotta | 0.44 × 0.48 × 0.88 | 704 | box | generated | ok | not run |

- `desk_chair_boho_01` (`assets/models/furniture/desk_chair_boho_01.glb`): Teak chair with a cane back and an emerald seat pad.
- `desk_chair_boho_02` (`assets/models/furniture/desk_chair_boho_02.glb`): Round rattan bucket chair with a plum seat.
- `desk_chair_boho_03` (`assets/models/furniture/desk_chair_boho_03.glb`): The cane chair with a terracotta pad.

## desk_chair_classic

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_classic.blend`.
- Contact sheet: [desk_chair_classic.jpg](asset_previews/desk_chair_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_classic_01` | Captain's chair | 0.60 × 0.57 × 0.86 | 1692 | box | generated | ok | not run |
| `desk_chair_classic_02` | Desk armchair | 0.53 × 0.50 × 1.04 | 1148 | box | generated | ok | not run |
| `desk_chair_classic_03` | Captain's chair, burgundy | 0.60 × 0.57 × 0.86 | 1692 | box | generated | ok | not run |

- `desk_chair_classic_01` (`assets/models/furniture/desk_chair_classic_01.glb`): Buttoned leather swivel chair on a brass-capped base.
- `desk_chair_classic_02` (`assets/models/furniture/desk_chair_classic_02.glb`): Mahogany armchair with a green leather seat.
- `desk_chair_classic_03` (`assets/models/furniture/desk_chair_classic_03.glb`): The captain's chair in burgundy leather.

## desk_chair_industrial

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_industrial.blend`.
- Contact sheet: [desk_chair_industrial.jpg](asset_previews/desk_chair_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_industrial_01` | Drafting stool | 0.42 × 0.42 × 0.89 | 744 | box | generated | ok | not run |
| `desk_chair_industrial_02` | Machinist chair | 0.51 × 0.51 × 0.88 | 688 | box | generated | ok | not run |
| `desk_chair_industrial_03` | Industrial stool, cognac | 0.42 × 0.42 × 0.89 | 744 | box | generated | ok | not run |

- `desk_chair_industrial_01` (`assets/models/furniture/desk_chair_industrial_01.glb`): Wooden drafting stool on a steel crank column with a foot ring.
- `desk_chair_industrial_02` (`assets/models/furniture/desk_chair_industrial_02.glb`): Adjustable machinist chair with wooden seat and back.
- `desk_chair_industrial_03` (`assets/models/furniture/desk_chair_industrial_03.glb`): The stool with a cognac seat.

## desk_chair_luxury

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_luxury.blend`.
- Contact sheet: [desk_chair_luxury.jpg](asset_previews/desk_chair_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_luxury_01` | Velvet swivel chair | 0.60 × 0.57 × 0.83 | 1372 | box | generated | ok | not run |
| `desk_chair_luxury_02` | Tufted velvet desk chair | 0.56 × 0.53 × 0.89 | 864 | box | generated | ok | not run |
| `desk_chair_luxury_03` | Swivel chair, navy | 0.60 × 0.57 × 0.83 | 1372 | box | generated | ok | not run |

- `desk_chair_luxury_01` (`assets/models/furniture/desk_chair_luxury_01.glb`): Emerald velvet tub chair on a gold pedestal.
- `desk_chair_luxury_02` (`assets/models/furniture/desk_chair_luxury_02.glb`): Blush channel-tufted chair on gold legs.
- `desk_chair_luxury_03` (`assets/models/furniture/desk_chair_luxury_03.glb`): The swivel tub chair in navy.

## desk_chair_midcentury

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_midcentury.blend`.
- Contact sheet: [desk_chair_midcentury.jpg](asset_previews/desk_chair_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_midcentury_01` | Shell swivel chair | 0.61 × 0.58 × 0.82 | 1156 | box | generated | ok | not run |
| `desk_chair_midcentury_02` | Ply shell swivel chair | 0.52 × 0.50 × 0.80 | 984 | box | generated | ok | not run |
| `desk_chair_midcentury_03` | Mid-century task chair, mustard | 0.61 × 0.58 × 0.82 | 1156 | box | generated | ok | not run |

- `desk_chair_midcentury_01` (`assets/models/furniture/desk_chair_midcentury_01.glb`): Teal moulded shell on a five-star swivel base.
- `desk_chair_midcentury_02` (`assets/models/furniture/desk_chair_midcentury_02.glb`): Walnut shell on a four-star base with a tan pad.
- `desk_chair_midcentury_03` (`assets/models/furniture/desk_chair_midcentury_03.glb`): The task chair in mustard.

## desk_chair_minimal

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_minimal.blend`.
- Contact sheet: [desk_chair_minimal.jpg](asset_previews/desk_chair_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_minimal_01` | Minimal felt task chair | 0.48 × 0.47 × 0.72 | 588 | box | generated | ok | not run |
| `desk_chair_minimal_02` | Cantilever chair | 0.47 × 0.52 × 0.87 | 348 | box | generated | ok | not run |
| `desk_chair_minimal_03` | Minimal task chair, linen | 0.48 × 0.47 × 0.72 | 588 | box | generated | ok | not run |

- `desk_chair_minimal_01` (`assets/models/furniture/desk_chair_minimal_01.glb`): Grey felt shell on a black four-star base.
- `desk_chair_minimal_02` (`assets/models/furniture/desk_chair_minimal_02.glb`): Black steel cantilever chair with felt pads.
- `desk_chair_minimal_03` (`assets/models/furniture/desk_chair_minimal_03.glb`): The task chair in linen felt.

## desk_chair_retro

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_retro.blend`.
- Contact sheet: [desk_chair_retro.jpg](asset_previews/desk_chair_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_retro_01` | 80s office chair | 0.60 × 0.66 × 1.00 | 936 | box | generated | ok | not run |
| `desk_chair_retro_02` | 70s swivel chair | 0.64 × 0.54 × 1.09 | 1972 | box | generated | ok | not run |
| `desk_chair_retro_03` | 80s office chair, red | 0.60 × 0.66 × 1.00 | 936 | box | generated | ok | not run |

- `desk_chair_retro_01` (`assets/models/furniture/desk_chair_retro_01.glb`): Teal office chair on a five-star base with arms.
- `desk_chair_retro_02` (`assets/models/furniture/desk_chair_retro_02.glb`): Tan leather swivel chair on a chrome base.
- `desk_chair_retro_03` (`assets/models/furniture/desk_chair_retro_03.glb`): The office chair in red.

## desk_chair_rustic

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_rustic.blend`.
- Contact sheet: [desk_chair_rustic.jpg](asset_previews/desk_chair_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_rustic_01` | Windsor chair | 0.51 × 0.51 × 0.98 | 736 | box | generated | ok | not run |
| `desk_chair_rustic_02` | Windsor chair | 0.51 × 0.48 × 0.92 | 520 | box | generated | ok | not run |
| `desk_chair_rustic_03` | Windsor chair, white | 0.51 × 0.48 × 0.92 | 520 | box | generated | ok | not run |

- `desk_chair_rustic_01` (`assets/models/furniture/desk_chair_rustic_01.glb`): Pine Windsor chair with a bow back and a rust seat pad.
- `desk_chair_rustic_02` (`assets/models/furniture/desk_chair_rustic_02.glb`): Pine Windsor chair with a spindle back.
- `desk_chair_rustic_03` (`assets/models/furniture/desk_chair_rustic_03.glb`): White painted Windsor chair.

## desk_chair_scandi

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_scandi.blend`.
- Contact sheet: [desk_chair_scandi.jpg](asset_previews/desk_chair_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_scandi_01` | Scandi shell chair | 0.50 × 0.50 × 0.75 | 512 | box | generated | ok | not run |
| `desk_chair_scandi_02` | Shell chair on dowels | 0.50 × 0.48 × 0.79 | 632 | box | generated | ok | not run |
| `desk_chair_scandi_03` | Shell chair, blue | 0.50 × 0.48 × 0.79 | 632 | box | generated | ok | not run |

- `desk_chair_scandi_01` (`assets/models/furniture/desk_chair_scandi_01.glb`): White shell chair on birch legs with a sage seat pad.
- `desk_chair_scandi_02` (`assets/models/furniture/desk_chair_scandi_02.glb`): White moulded shell on oak dowel legs.
- `desk_chair_scandi_03` (`assets/models/furniture/desk_chair_scandi_03.glb`): Dusty blue shell on oak legs.

## desk_chair_vintage

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_chair_vintage.blend`.
- Contact sheet: [desk_chair_vintage.jpg](asset_previews/desk_chair_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_chair_vintage_01` | Deco tank chair | 0.62 × 0.53 × 0.85 | 524 | box | generated | ok | not run |
| `desk_chair_vintage_02` | Tubular cantilever chair | 0.46 × 0.53 × 0.89 | 588 | box | generated | ok | not run |
| `desk_chair_vintage_03` | Tank chair, burgundy | 0.62 × 0.53 × 0.85 | 524 | box | generated | ok | not run |

- `desk_chair_vintage_01` (`assets/models/furniture/desk_chair_vintage_01.glb`): Walnut-sided tank chair with green upholstery.
- `desk_chair_vintage_02` (`assets/models/furniture/desk_chair_vintage_02.glb`): Chrome cantilever chair with a tan leather seat.
- `desk_chair_vintage_03` (`assets/models/furniture/desk_chair_vintage_03.glb`): The tank chair in burgundy.

## desk_classic

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_classic.blend`.
- Contact sheet: [desk_classic.jpg](asset_previews/desk_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_classic_01` | Partners' desk | 1.52 × 0.78 × 1.12 | 1864 | box | generated | ok | not run |
| `desk_classic_02` | Slant-front bureau | 1.04 × 0.89 × 1.05 | 1660 | box | generated | ok | not run |
| `desk_classic_03` | Partners' desk, burgundy | 1.52 × 0.78 × 1.12 | 1864 | box | generated | ok | not run |

- `desk_classic_01` (`assets/models/furniture/desk_classic_01.glb`): Pedestal desk with a green leather top and a banker's lamp.
- `desk_classic_02` (`assets/models/furniture/desk_classic_02.glb`): Mahogany bureau with an open lid and pigeonholes.
- `desk_classic_03` (`assets/models/furniture/desk_classic_03.glb`): The partners' desk with a burgundy top.

## desk_industrial

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_industrial.blend`.
- Contact sheet: [desk_industrial.jpg](asset_previews/desk_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_industrial_01` | Pipe desk | 1.40 × 0.65 × 1.07 | 1644 | box | generated | ok | not run |
| `desk_industrial_02` | Pipe shelf desk | 1.30 × 0.61 × 1.40 | 376 | box | generated | ok | not run |
| `desk_industrial_03` | Industrial desk, light oak | 1.40 × 0.65 × 1.07 | 1644 | box | generated | ok | not run |

- `desk_industrial_01` (`assets/models/furniture/desk_industrial_01.glb`): Reclaimed plank desk on pipe legs with a shelf, laptop and bulb lamp.
- `desk_industrial_02` (`assets/models/furniture/desk_industrial_02.glb`): Reclaimed desk with a pipe frame and a shelf above.
- `desk_industrial_03` (`assets/models/furniture/desk_industrial_03.glb`): The desk with a light oak top.

## desk_luxury

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_luxury.blend`.
- Contact sheet: [desk_luxury.jpg](asset_previews/desk_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_luxury_01` | Marble writing desk | 1.40 × 0.65 × 1.20 | 668 | box | generated | ok | not run |
| `desk_luxury_02` | Leather inset desk | 1.40 × 0.66 × 1.15 | 596 | box | generated | ok | not run |
| `desk_luxury_03` | Marble desk, travertine | 1.40 × 0.65 × 1.20 | 668 | box | generated | ok | not run |

- `desk_luxury_01` (`assets/models/furniture/desk_luxury_01.glb`): Marble desk on gold sled legs with a walnut drawer and a lamp.
- `desk_luxury_02` (`assets/models/furniture/desk_luxury_02.glb`): Walnut desk with a leather inset and gold edges.
- `desk_luxury_03` (`assets/models/furniture/desk_luxury_03.glb`): The writing desk with a travertine top.

## desk_midcentury

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_midcentury.blend`.
- Contact sheet: [desk_midcentury.jpg](asset_previews/desk_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_midcentury_01` | Walnut desk | 1.34 × 0.66 × 1.09 | 600 | box | generated | ok | not run |
| `desk_midcentury_02` | Hairpin desk | 1.25 × 0.60 × 1.09 | 426 | box | generated | ok | not run |
| `desk_midcentury_03` | Mid-century desk, recoloured | 1.34 × 0.66 × 1.09 | 600 | box | generated | ok | not run |

- `desk_midcentury_01` (`assets/models/furniture/desk_midcentury_01.glb`): Walnut desk with a floating mustard drawer pod and a brass lamp.
- `desk_midcentury_02` (`assets/models/furniture/desk_midcentury_02.glb`): Walnut desk on hairpin legs with a drawer box and lamp.
- `desk_midcentury_03` (`assets/models/furniture/desk_midcentury_03.glb`): The desk with swapped accents.

## desk_minimal

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_minimal.blend`.
- Contact sheet: [desk_minimal.jpg](asset_previews/desk_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_minimal_01` | Minimal desk | 1.40 × 0.65 × 0.78 | 300 | box | generated | ok | not run |
| `desk_minimal_02` | Trestle desk | 1.40 × 0.65 × 0.77 | 288 | box | generated | ok | not run |
| `desk_minimal_03` | Minimal desk, ash | 1.40 × 0.65 × 0.78 | 300 | box | generated | ok | not run |

- `desk_minimal_01` (`assets/models/furniture/desk_minimal_01.glb`): White desk on black sled frames with a slim drawer and a closed laptop.
- `desk_minimal_02` (`assets/models/furniture/desk_minimal_02.glb`): Ash top on black A-frame trestles.
- `desk_minimal_03` (`assets/models/furniture/desk_minimal_03.glb`): The sled desk with an ash top.

## desk_retro

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_retro.blend`.
- Contact sheet: [desk_retro.jpg](asset_previews/desk_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_retro_01` | 90s computer desk | 1.20 × 0.69 × 1.18 | 1408 | box | generated | ok | not run |
| `desk_retro_02` | 70s typewriter desk | 1.30 × 0.62 × 1.09 | 912 | box | generated | ok | not run |
| `desk_retro_03` | 90s computer desk, swapped | 1.20 × 0.69 × 1.18 | 1408 | box | generated | ok | not run |

- `desk_retro_01` (`assets/models/furniture/desk_retro_01.glb`): Laminate desk with a beige CRT computer, keyboard and mouse.
- `desk_retro_02` (`assets/models/furniture/desk_retro_02.glb`): Walnut desk with a typewriter and a red telephone.
- `desk_retro_03` (`assets/models/furniture/desk_retro_03.glb`): The computer desk with colours swapped.

## desk_rustic

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_rustic.blend`.
- Contact sheet: [desk_rustic.jpg](asset_previews/desk_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_rustic_01` | Farmhouse writing desk | 1.38 × 0.65 × 0.94 | 1094 | box | generated | ok | not run |
| `desk_rustic_02` | Farmhouse writing desk | 1.25 × 0.65 × 0.94 | 1464 | box | generated | ok | not run |
| `desk_rustic_03` | Farmhouse desk, sage | 1.25 × 0.65 × 0.94 | 1464 | box | generated | ok | not run |

- `desk_rustic_01` (`assets/models/furniture/desk_rustic_01.glb`): Pine writing desk on turned legs with books and a lantern.
- `desk_rustic_02` (`assets/models/furniture/desk_rustic_02.glb`): White turned-leg desk with a pine top.
- `desk_rustic_03` (`assets/models/furniture/desk_rustic_03.glb`): Sage writing desk with a pine top.

## desk_scandi

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_scandi.blend`.
- Contact sheet: [desk_scandi.jpg](asset_previews/desk_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_scandi_01` | Scandi writing desk | 1.20 × 0.60 × 1.14 | 436 | box | generated | ok | not run |
| `desk_scandi_02` | Hutch desk | 1.15 × 0.58 × 1.26 | 316 | box | generated | ok | not run |
| `desk_scandi_03` | Scandi desk, sage | 1.20 × 0.60 × 1.14 | 436 | box | generated | ok | not run |

- `desk_scandi_01` (`assets/models/furniture/desk_scandi_01.glb`): Birch desk with a drawer, a shelf upstand, books and a mug.
- `desk_scandi_02` (`assets/models/furniture/desk_scandi_02.glb`): White desk with an oak top and a shelf hutch.
- `desk_scandi_03` (`assets/models/furniture/desk_scandi_03.glb`): The desk with sage details.

## desk_vintage

- Category `furniture`, priority P3, room: study.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/desk_vintage.blend`.
- Contact sheet: [desk_vintage.jpg](asset_previews/desk_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_vintage_01` | Deco waterfall desk | 1.31 × 0.62 × 1.12 | 572 | box | generated | ok | not run |
| `desk_vintage_02` | Lady's writing desk | 1.12 × 0.59 × 0.98 | 1484 | box | generated | ok | not run |
| `desk_vintage_03` | Waterfall desk, oak | 1.31 × 0.62 × 1.12 | 572 | box | generated | ok | not run |

- `desk_vintage_01` (`assets/models/furniture/desk_vintage_01.glb`): Walnut desk with a rounded drawer pedestal and a green lamp.
- `desk_vintage_02` (`assets/models/furniture/desk_vintage_02.glb`): Painted writing desk with a gallery of rose drawers.
- `desk_vintage_03` (`assets/models/furniture/desk_vintage_03.glb`): The waterfall desk in oak with a burgundy lamp.

## dining_chair

- Category `furniture`, priority P1, room: kitchen, balcony, kids' rooms.
- Replaces: chair_d1-4, balcony_chair1-2, chair_girl, chair_boy.
- Blender source: `assets/blender/furniture/dining_chair.blend`.
- Contact sheet: [dining_chair.jpg](asset_previews/dining_chair.jpg)
- Anchors: seat_height 0.46 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_01` | Oak spindle chair | 0.44 × 0.49 × 0.91 | 452 | box | generated | ok | not run |
| `dining_chair_02` | Linen parsons chair | 0.46 × 0.48 × 0.94 | 576 | box | generated | ok | not run |
| `dining_chair_03` | Bentwood cafe chair | 0.43 × 0.43 × 0.89 | 1200 | box | generated | ok | not run |
| `dining_chair_04` | Walnut shell-back chair | 0.45 × 0.45 × 0.87 | 580 | box | generated | ok | not run |
| `dining_chair_05` | Sage ladder-back chair | 0.41 × 0.47 × 0.93 | 1540 | box | generated | ok | not run |
| `dining_chair_06` | Rose wrap-back chair | 0.49 × 0.47 × 0.87 | 632 | box | generated | ok | not run |

- `dining_chair_01` (`assets/models/furniture/dining_chair_01.glb`): Soft-square seat, splayed legs, curved top rail over five spindles.
- `dining_chair_02` (`assets/models/furniture/dining_chair_02.glb`): Fully upholstered linen seat and back on dark tapered legs.
- `dining_chair_03` (`assets/models/furniture/dining_chair_03.glb`): Round cane-topped seat, looped bentwood back and a leg ring.
- `dining_chair_04` (`assets/models/furniture/dining_chair_04.glb`): Curved walnut backrest on two posts, rose seat pad, splayed legs.
- `dining_chair_05` (`assets/models/furniture/dining_chair_05.glb`): Painted sage frame with three curved back slats, ball finials and a woven rush seat.
- `dining_chair_06` (`assets/models/furniture/dining_chair_06.glb`): Upholstered rose seat and curved wrap-around back on walnut legs.

## dining_chair_boho

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_boho.blend`.
- Contact sheet: [dining_chair_boho.jpg](asset_previews/dining_chair_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_boho_01` | Rattan loop chair | 0.51 × 0.47 × 0.84 | 808 | box | generated | ok | not run |
| `dining_chair_boho_02` | Woven seat chair | 0.46 × 0.49 × 0.86 | 1164 | box | generated | ok | not run |
| `dining_chair_boho_03` | Loop chair, mustard | 0.51 × 0.47 × 0.84 | 808 | box | generated | ok | not run |

- `dining_chair_boho_01` (`assets/models/furniture/dining_chair_boho_01.glb`): Rattan loop-back chair with an emerald seat cushion.
- `dining_chair_boho_02` (`assets/models/furniture/dining_chair_boho_02.glb`): Teak chair with a woven seat and an emerald cushion.
- `dining_chair_boho_03` (`assets/models/furniture/dining_chair_boho_03.glb`): The loop chair with a mustard cushion.

## dining_chair_classic

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_classic.blend`.
- Contact sheet: [dining_chair_classic.jpg](asset_previews/dining_chair_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_classic_01` | Queen Anne chair | 0.48 × 0.52 × 1.02 | 1160 | box | generated | ok | not run |
| `dining_chair_classic_02` | Parsons chair | 0.48 × 0.54 × 1.07 | 1352 | box | generated | ok | not run |
| `dining_chair_classic_03` | Queen Anne chair, burgundy | 0.48 × 0.52 × 1.02 | 1160 | box | generated | ok | not run |

- `dining_chair_classic_01` (`assets/models/furniture/dining_chair_classic_01.glb`): Mahogany chair with a vase splat back and a damask seat.
- `dining_chair_classic_02` (`assets/models/furniture/dining_chair_classic_02.glb`): Burgundy upholstered chair with nailheads.
- `dining_chair_classic_03` (`assets/models/furniture/dining_chair_classic_03.glb`): The Queen Anne chair with a burgundy seat.

## dining_chair_industrial

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_industrial.blend`.
- Contact sheet: [dining_chair_industrial.jpg](asset_previews/dining_chair_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_industrial_01` | Metal café chair | 0.46 × 0.50 × 0.83 | 544 | box | generated | ok | not run |
| `dining_chair_industrial_02` | Steel and plank chair | 0.44 × 0.42 × 0.86 | 96 | box | generated | ok | not run |
| `dining_chair_industrial_03` | Industrial chair, rust red | 0.46 × 0.50 × 0.83 | 544 | box | generated | ok | not run |

- `dining_chair_industrial_01` (`assets/models/furniture/dining_chair_industrial_01.glb`): Raw steel café chair with a curved back and cross braces.
- `dining_chair_industrial_02` (`assets/models/furniture/dining_chair_industrial_02.glb`): Steel chair with a reclaimed seat and back.
- `dining_chair_industrial_03` (`assets/models/furniture/dining_chair_industrial_03.glb`): The metal chair in rust red.

## dining_chair_luxury

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_luxury.blend`.
- Contact sheet: [dining_chair_luxury.jpg](asset_previews/dining_chair_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_luxury_01` | Navy channel chair | 0.51 × 0.51 × 0.93 | 788 | box | generated | ok | not run |
| `dining_chair_luxury_02` | Boucle barrel chair | 0.58 × 0.56 × 0.84 | 728 | box | generated | ok | not run |
| `dining_chair_luxury_03` | Channel chair, blush | 0.51 × 0.51 × 0.93 | 788 | box | generated | ok | not run |

- `dining_chair_luxury_01` (`assets/models/furniture/dining_chair_luxury_01.glb`): Navy velvet channel-back dining chair on gold legs.
- `dining_chair_luxury_02` (`assets/models/furniture/dining_chair_luxury_02.glb`): Boucle barrel chair on gold legs.
- `dining_chair_luxury_03` (`assets/models/furniture/dining_chair_luxury_03.glb`): The channel chair in blush.

## dining_chair_midcentury

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_midcentury.blend`.
- Contact sheet: [dining_chair_midcentury.jpg](asset_previews/dining_chair_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_midcentury_01` | Shell dining chair | 0.52 × 0.55 × 0.82 | 848 | box | generated | ok | not run |
| `dining_chair_midcentury_02` | Wire chair | 0.50 × 0.48 × 0.79 | 540 | box | generated | ok | not run |
| `dining_chair_midcentury_03` | Mid-century chair, teal | 0.52 × 0.55 × 0.82 | 848 | box | generated | ok | not run |

- `dining_chair_midcentury_01` (`assets/models/furniture/dining_chair_midcentury_01.glb`): Mustard moulded shell chair on walnut dowel legs with wire braces.
- `dining_chair_midcentury_02` (`assets/models/furniture/dining_chair_midcentury_02.glb`): Black wire shell chair with a teal pad.
- `dining_chair_midcentury_03` (`assets/models/furniture/dining_chair_midcentury_03.glb`): The dining chair with a teal seat.

## dining_chair_minimal

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_minimal.blend`.
- Contact sheet: [dining_chair_minimal.jpg](asset_previews/dining_chair_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_minimal_01` | Minimal dining chair | 0.44 × 0.44 × 0.82 | 288 | box | generated | ok | not run |
| `dining_chair_minimal_02` | Steel and felt chair | 0.44 × 0.45 × 0.85 | 288 | box | generated | ok | not run |
| `dining_chair_minimal_03` | Minimal dining chair, dark oak | 0.44 × 0.44 × 0.82 | 288 | box | generated | ok | not run |

- `dining_chair_minimal_01` (`assets/models/furniture/dining_chair_minimal_01.glb`): Black steel frame chair with an ash seat and back panel.
- `dining_chair_minimal_02` (`assets/models/furniture/dining_chair_minimal_02.glb`): Black steel frame with felt seat and back.
- `dining_chair_minimal_03` (`assets/models/furniture/dining_chair_minimal_03.glb`): The ash chair in dark oak.

## dining_chair_retro

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_retro.blend`.
- Contact sheet: [dining_chair_retro.jpg](asset_previews/dining_chair_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_retro_01` | 50s diner chair | 0.46 × 0.50 × 0.90 | 552 | box | generated | ok | not run |
| `dining_chair_retro_02` | 60s shell chair | 0.48 × 0.51 × 0.89 | 568 | box | generated | ok | not run |
| `dining_chair_retro_03` | 50s diner chair, turquoise | 0.46 × 0.50 × 0.90 | 552 | box | generated | ok | not run |

- `dining_chair_retro_01` (`assets/models/furniture/dining_chair_retro_01.glb`): Chrome tube chair with red vinyl seat and back.
- `dining_chair_retro_02` (`assets/models/furniture/dining_chair_retro_02.glb`): White moulded shell chair on walnut legs.
- `dining_chair_retro_03` (`assets/models/furniture/dining_chair_retro_03.glb`): The diner chair in turquoise vinyl.

## dining_chair_rustic

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_rustic.blend`.
- Contact sheet: [dining_chair_rustic.jpg](asset_previews/dining_chair_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_rustic_01` | Ladder-back chair | 0.45 × 0.42 × 1.01 | 476 | box | generated | ok | not run |
| `dining_chair_rustic_02` | Ladder-back chair | 0.45 × 0.45 × 1.04 | 884 | box | generated | ok | not run |
| `dining_chair_rustic_03` | Rustic chair, sage | 0.45 × 0.42 × 1.01 | 476 | box | generated | ok | not run |

- `dining_chair_rustic_01` (`assets/models/furniture/dining_chair_rustic_01.glb`): Chalk white ladder-back chair with a rush seat.
- `dining_chair_rustic_02` (`assets/models/furniture/dining_chair_rustic_02.glb`): Pine ladder-back chair with a rush seat.
- `dining_chair_rustic_03` (`assets/models/furniture/dining_chair_rustic_03.glb`): The painted chair in sage.

## dining_chair_scandi

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_scandi.blend`.
- Contact sheet: [dining_chair_scandi.jpg](asset_previews/dining_chair_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_scandi_01` | Scandi spindle chair | 0.45 × 0.48 × 0.80 | 536 | box | generated | ok | not run |
| `dining_chair_scandi_02` | Paper cord chair | 0.46 × 0.46 × 0.84 | 332 | box | generated | ok | not run |
| `dining_chair_scandi_03` | Scandi chair, white | 0.45 × 0.48 × 0.80 | 536 | box | generated | ok | not run |

- `dining_chair_scandi_01` (`assets/models/furniture/dining_chair_scandi_01.glb`): Birch spindle-back chair with a woven cord seat.
- `dining_chair_scandi_02` (`assets/models/furniture/dining_chair_scandi_02.glb`): Oak chair with a woven seat and a back rail.
- `dining_chair_scandi_03` (`assets/models/furniture/dining_chair_scandi_03.glb`): The spindle chair painted white.

## dining_chair_vintage

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_chair_vintage.blend`.
- Contact sheet: [dining_chair_vintage.jpg](asset_previews/dining_chair_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_chair_vintage_01` | Bentwood café chair | 0.45 × 0.48 × 0.97 | 1212 | box | generated | ok | not run |
| `dining_chair_vintage_02` | Medallion chair | 0.47 × 0.48 × 1.02 | 1580 | box | generated | ok | not run |
| `dining_chair_vintage_03` | Bentwood chair, natural | 0.45 × 0.48 × 0.97 | 1212 | box | generated | ok | not run |

- `dining_chair_vintage_01` (`assets/models/furniture/dining_chair_vintage_01.glb`): Black bentwood chair with a round cane seat.
- `dining_chair_vintage_02` (`assets/models/furniture/dining_chair_vintage_02.glb`): Chalk-white medallion chair with a rose seat.
- `dining_chair_vintage_03` (`assets/models/furniture/dining_chair_vintage_03.glb`): The bentwood chair in natural walnut.

## dining_table

- Category `furniture`, priority P1, room: kitchen / dining.
- Replaces: dining_table.
- Blender source: `assets/blender/furniture/dining_table.blend`.
- Contact sheet: [dining_table.jpg](asset_previews/dining_table.jpg)
- Anchors: top_height 0.75 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_01` | Farmhouse oak table | 2.40 × 1.00 × 0.75 | 1244 | box | generated | ok | not run |
| `dining_table_02` | Walnut trestle table | 2.40 × 0.98 × 0.75 | 640 | box | generated | ok | not run |
| `dining_table_03` | Cream racetrack table | 2.40 × 1.00 × 0.75 | 848 | box | generated | ok | not run |
| `dining_table_04` | Ash sawhorse table | 2.40 × 0.99 × 0.76 | 960 | box | generated | ok | not run |
| `dining_table_05` | Steel and oak table | 2.40 × 1.00 × 0.75 | 1296 | box | generated | ok | not run |

- `dining_table_01` (`assets/models/furniture/dining_table_01.glb`): Thick oak top, apron and four turned legs.
- `dining_table_02` (`assets/models/furniture/dining_table_02.glb`): Soft-cornered walnut top on two tapered trestles joined by a stretcher.
- `dining_table_03` (`assets/models/furniture/dining_table_03.glb`): Rounded racetrack top with an oak edge on two turned pedestal columns.
- `dining_table_04` (`assets/models/furniture/dining_table_04.glb`): Pale plank top on two X-crossed sawhorse frames with stretchers.
- `dining_table_05` (`assets/models/furniture/dining_table_05.glb`): Chunky oak top with breadboard ends on black steel frame legs.

## dining_table_boho

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_boho.blend`.
- Contact sheet: [dining_table_boho.jpg](asset_previews/dining_table_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_boho_01` | Mango pedestal table | 1.20 × 1.20 × 0.97 | 1368 | box | generated | ok | not run |
| `dining_table_boho_02` | Carved leg table | 1.90 × 0.90 × 0.96 | 596 | box | generated | ok | not run |
| `dining_table_boho_03` | Pedestal table, dark | 1.20 × 1.20 × 0.97 | 1368 | box | generated | ok | not run |

- `dining_table_boho_01` (`assets/models/furniture/dining_table_boho_01.glb`): Round mango wood table on a carved hourglass pedestal with candles.
- `dining_table_boho_02` (`assets/models/furniture/dining_table_boho_02.glb`): Teak table on carved legs with a runner.
- `dining_table_boho_03` (`assets/models/furniture/dining_table_boho_03.glb`): The pedestal table in dark wood.

## dining_table_classic

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_classic.blend`.
- Contact sheet: [dining_table_classic.jpg](asset_previews/dining_table_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_classic_01` | Mahogany dining table | 2.00 × 1.00 × 1.17 | 1762 | box | generated | ok | not run |
| `dining_table_classic_02` | Tripod pedestal table | 1.30 × 1.30 × 0.76 | 1080 | box | generated | ok | not run |
| `dining_table_classic_03` | Dining table, walnut | 2.00 × 1.00 × 1.17 | 1762 | box | generated | ok | not run |

- `dining_table_classic_01` (`assets/models/furniture/dining_table_classic_01.glb`): Turned-leg mahogany table with a brass candelabra.
- `dining_table_classic_02` (`assets/models/furniture/dining_table_classic_02.glb`): Round mahogany table on a tripod with brass paws.
- `dining_table_classic_03` (`assets/models/furniture/dining_table_classic_03.glb`): The turned-leg table in walnut.

## dining_table_industrial

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_industrial.blend`.
- Contact sheet: [dining_table_industrial.jpg](asset_previews/dining_table_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_industrial_01` | Plank trestle table | 2.00 × 0.95 × 0.76 | 608 | box | generated | ok | not run |
| `dining_table_industrial_02` | X-leg plank table | 2.00 × 0.95 × 0.79 | 640 | box | generated | ok | not run |
| `dining_table_industrial_03` | Industrial dining table, light oak | 2.00 × 0.95 × 0.76 | 608 | box | generated | ok | not run |

- `dining_table_industrial_01` (`assets/models/furniture/dining_table_industrial_01.glb`): Thick reclaimed plank table on black steel U-legs.
- `dining_table_industrial_02` (`assets/models/furniture/dining_table_industrial_02.glb`): Reclaimed plank table on black X legs.
- `dining_table_industrial_03` (`assets/models/furniture/dining_table_industrial_03.glb`): The dining table with a light oak top.

## dining_table_luxury

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_luxury.blend`.
- Contact sheet: [dining_table_luxury.jpg](asset_previews/dining_table_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_luxury_01` | Oval marble table | 2.10 × 1.05 × 0.98 | 1840 | box | generated | ok | not run |
| `dining_table_luxury_02` | Fluted travertine table | 1.30 × 1.30 × 0.76 | 1096 | box | generated | ok | not run |
| `dining_table_luxury_03` | Oval table, travertine | 2.10 × 1.05 × 0.98 | 1840 | box | generated | ok | not run |

- `dining_table_luxury_01` (`assets/models/furniture/dining_table_luxury_01.glb`): Oval marble table on twin walnut pedestals with gold collars.
- `dining_table_luxury_02` (`assets/models/furniture/dining_table_luxury_02.glb`): Round travertine table on a fluted drum.
- `dining_table_luxury_03` (`assets/models/furniture/dining_table_luxury_03.glb`): The oval table in travertine.

## dining_table_midcentury

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_midcentury.blend`.
- Contact sheet: [dining_table_midcentury.jpg](asset_previews/dining_table_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_midcentury_01` | Walnut racetrack table | 1.90 × 0.95 × 0.81 | 490 | box | generated | ok | not run |
| `dining_table_midcentury_02` | Round star-base table | 1.15 × 1.15 × 0.76 | 704 | box | generated | ok | not run |
| `dining_table_midcentury_03` | Mid-century dining table, teak | 1.90 × 0.95 × 0.81 | 490 | box | generated | ok | not run |

- `dining_table_midcentury_01` (`assets/models/furniture/dining_table_midcentury_01.glb`): Racetrack walnut dining table on splayed legs with a teal bowl.
- `dining_table_midcentury_02` (`assets/models/furniture/dining_table_midcentury_02.glb`): Round walnut table on a four-star pedestal.
- `dining_table_midcentury_03` (`assets/models/furniture/dining_table_midcentury_03.glb`): The dining table in teak.

## dining_table_minimal

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_minimal.blend`.
- Contact sheet: [dining_table_minimal.jpg](asset_previews/dining_table_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_minimal_01` | Minimal dining table | 1.80 × 0.90 × 0.75 | 180 | box | generated | ok | not run |
| `dining_table_minimal_02` | Round pedestal table | 1.10 × 1.10 × 0.75 | 644 | box | generated | ok | not run |
| `dining_table_minimal_03` | Minimal dining table, white | 1.80 × 0.90 × 0.75 | 180 | box | generated | ok | not run |

- `dining_table_minimal_01` (`assets/models/furniture/dining_table_minimal_01.glb`): Ash slab top on two thin black rectangle frames.
- `dining_table_minimal_02` (`assets/models/furniture/dining_table_minimal_02.glb`): Round white top on a black column.
- `dining_table_minimal_03` (`assets/models/furniture/dining_table_minimal_03.glb`): The slab table with a white top.

## dining_table_retro

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_retro.blend`.
- Contact sheet: [dining_table_retro.jpg](asset_previews/dining_table_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_retro_01` | 50s diner table | 1.22 × 0.81 × 0.90 | 830 | box | generated | ok | not run |
| `dining_table_retro_02` | 60s pedestal table | 1.20 × 1.20 × 0.98 | 1222 | box | generated | ok | not run |
| `dining_table_retro_03` | 50s diner table, turquoise | 1.22 × 0.81 × 0.90 | 830 | box | generated | ok | not run |

- `dining_table_retro_01` (`assets/models/furniture/dining_table_retro_01.glb`): Red laminate table with a chrome edge on a chrome pedestal.
- `dining_table_retro_02` (`assets/models/furniture/dining_table_retro_02.glb`): Round white table on a flared pedestal.
- `dining_table_retro_03` (`assets/models/furniture/dining_table_retro_03.glb`): The diner table in turquoise.

## dining_table_rustic

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_rustic.blend`.
- Contact sheet: [dining_table_rustic.jpg](asset_previews/dining_table_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_rustic_01` | Farmhouse trestle table | 2.00 × 0.95 × 0.84 | 1344 | box | generated | ok | not run |
| `dining_table_rustic_02` | Round pedestal table | 1.20 × 1.20 × 0.75 | 1084 | box | generated | ok | not run |
| `dining_table_rustic_03` | Farmhouse table, dark | 2.00 × 0.95 × 0.84 | 1344 | box | generated | ok | not run |

- `dining_table_rustic_01` (`assets/models/furniture/dining_table_rustic_01.glb`): Thick pine trestle table with a linen runner and a basket.
- `dining_table_rustic_02` (`assets/models/furniture/dining_table_rustic_02.glb`): Round pine table on a white turned pedestal.
- `dining_table_rustic_03` (`assets/models/furniture/dining_table_rustic_03.glb`): The trestle table in dark wood.

## dining_table_scandi

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_scandi.blend`.
- Contact sheet: [dining_table_scandi.jpg](asset_previews/dining_table_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_scandi_01` | Scandi oval table | 1.80 × 0.90 × 0.82 | 928 | box | generated | ok | not run |
| `dining_table_scandi_02` | Round birch table | 1.20 × 1.20 × 0.97 | 840 | box | generated | ok | not run |
| `dining_table_scandi_03` | Scandi dining table, oak | 1.80 × 0.90 × 0.82 | 928 | box | generated | ok | not run |

- `dining_table_scandi_01` (`assets/models/furniture/dining_table_scandi_01.glb`): Oval birch dining table on splayed legs with a fruit bowl.
- `dining_table_scandi_02` (`assets/models/furniture/dining_table_scandi_02.glb`): Round birch table on splayed legs.
- `dining_table_scandi_03` (`assets/models/furniture/dining_table_scandi_03.glb`): The dining table in oak.

## dining_table_vintage

- Category `furniture`, priority P3, room: dining.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dining_table_vintage.blend`.
- Contact sheet: [dining_table_vintage.jpg](asset_previews/dining_table_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dining_table_vintage_01` | Painted pedestal table | 1.10 × 1.10 × 0.99 | 1876 | box | generated | ok | not run |
| `dining_table_vintage_02` | Deco oval table | 1.71 × 0.96 × 0.83 | 1076 | box | generated | ok | not run |
| `dining_table_vintage_03` | Pedestal table, walnut | 1.10 × 1.10 × 0.99 | 1876 | box | generated | ok | not run |

- `dining_table_vintage_01` (`assets/models/furniture/dining_table_vintage_01.glb`): Chalk-white round table on a turned column with scrolled feet.
- `dining_table_vintage_02` (`assets/models/furniture/dining_table_vintage_02.glb`): Walnut racetrack table on a stepped pedestal.
- `dining_table_vintage_03` (`assets/models/furniture/dining_table_vintage_03.glb`): The pedestal table in walnut.

## dresser

- Category `furniture`, priority P2, room: master, study, living.
- Replaces: dresser_master, dresser_study, sideboard, hall_console (low storage).
- Blender source: `assets/blender/furniture/dresser.blend`.
- Contact sheet: [dresser.jpg](asset_previews/dresser.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_01` | Six-drawer chest | 1.22 × 0.53 × 0.82 | 1776 | box | generated | ok | not run |
| `dresser_02` | Sage sideboard | 1.22 × 0.51 × 0.80 | 1076 | box | generated | ok | not run |
| `dresser_03` | Cane and walnut credenza | 1.22 × 0.50 × 0.79 | 1232 | box | generated | ok | not run |
| `dresser_04` | Pink scalloped chest | 1.23 × 0.52 × 0.82 | 1272 | box | generated | ok | not run |

- `dresser_01` (`assets/models/furniture/dresser_01.glb`): Mid-wood chest with six drawers, brass knobs and tapered legs.
- `dresser_02` (`assets/models/furniture/dresser_02.glb`): Cream carcass with sage doors and drawers, oak top and plinth, brass bars.
- `dresser_03` (`assets/models/furniture/dresser_03.glb`): Walnut body, rattan fronts with glass doors, leather pulls, hairpin legs.
- `dresser_04` (`assets/models/furniture/dresser_04.glb`): Blush three-drawer chest with a scalloped apron, brass shell pulls and an oak top.

## dresser_boho

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_boho.blend`.
- Contact sheet: [dresser_boho.jpg](asset_previews/dresser_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_boho_01` | Painted teal dresser | 1.02 × 0.51 × 1.32 | 3504 | box | generated | ok | not run |
| `dresser_boho_02` | Patchwork chest | 1.00 × 0.49 × 0.95 | 1420 | box | generated | ok | not run |
| `dresser_boho_03` | Painted dresser, plum | 1.02 × 0.51 × 1.32 | 3504 | box | generated | ok | not run |

- `dresser_boho_01` (`assets/models/furniture/dresser_boho_01.glb`): Teal chest with brass knobs, stencilled flowers and a plant.
- `dresser_boho_02` (`assets/models/furniture/dresser_boho_02.glb`): Chest with jewel-coloured drawer fronts.
- `dresser_boho_03` (`assets/models/furniture/dresser_boho_03.glb`): The painted dresser in plum.

## dresser_classic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_classic.blend`.
- Contact sheet: [dresser_classic.jpg](asset_previews/dresser_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_classic_01` | Chest with swing mirror | 1.09 × 0.55 × 1.47 | 2860 | box | generated | ok | not run |
| `dresser_classic_02` | Three-drawer chest | 1.04 × 0.55 × 1.02 | 1620 | box | generated | ok | not run |
| `dresser_classic_03` | Chest with mirror, cream | 1.09 × 0.55 × 1.47 | 2860 | box | generated | ok | not run |

- `dresser_classic_01` (`assets/models/furniture/dresser_classic_01.glb`): Graduated mahogany drawers with bail pulls and an oval mirror.
- `dresser_classic_02` (`assets/models/furniture/dresser_classic_02.glb`): Mahogany chest with brass bail pulls.
- `dresser_classic_03` (`assets/models/furniture/dresser_classic_03.glb`): The chest with a swing mirror, painted cream.

## dresser_industrial

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_industrial.blend`.
- Contact sheet: [dresser_industrial.jpg](asset_previews/dresser_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_industrial_01` | Apothecary chest | 1.20 × 0.48 × 1.00 | 2796 | box | generated | ok | not run |
| `dresser_industrial_02` | Plan chest dresser | 1.12 × 0.55 × 0.85 | 1540 | box | generated | ok | not run |
| `dresser_industrial_03` | Industrial dresser, light oak | 1.20 × 0.48 × 1.00 | 2796 | box | generated | ok | not run |

- `dresser_industrial_01` (`assets/models/furniture/dresser_industrial_01.glb`): Reclaimed apothecary chest with twenty small drawers and labels.
- `dresser_industrial_02` (`assets/models/furniture/dresser_industrial_02.glb`): Steel plan chest with eight drawers.
- `dresser_industrial_03` (`assets/models/furniture/dresser_industrial_03.glb`): The dresser in light oak and raw steel.

## dresser_luxury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_luxury.blend`.
- Contact sheet: [dresser_luxury.jpg](asset_previews/dresser_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_luxury_01` | Navy lacquer dresser | 1.32 × 0.53 × 1.62 | 2152 | box | generated | ok | not run |
| `dresser_luxury_02` | Curved walnut dresser | 1.32 × 0.52 × 0.80 | 996 | box | generated | ok | not run |
| `dresser_luxury_03` | Lacquer dresser, emerald | 1.32 × 0.53 × 1.62 | 2152 | box | generated | ok | not run |

- `dresser_luxury_01` (`assets/models/furniture/dresser_luxury_01.glb`): Navy six-drawer dresser with gold bars and a round gold mirror.
- `dresser_luxury_02` (`assets/models/furniture/dresser_luxury_02.glb`): Curved front dresser with gold knobs and marble top.
- `dresser_luxury_03` (`assets/models/furniture/dresser_luxury_03.glb`): The lacquer dresser in emerald.

## dresser_midcentury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_midcentury.blend`.
- Contact sheet: [dresser_midcentury.jpg](asset_previews/dresser_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_midcentury_01` | Walnut lowboy | 1.52 × 0.49 × 1.07 | 1216 | box | generated | ok | not run |
| `dresser_midcentury_02` | Nine-drawer dresser | 1.62 × 0.52 × 1.02 | 1836 | box | generated | ok | not run |
| `dresser_midcentury_03` | Mid-century dresser, orange | 1.52 × 0.49 × 1.07 | 1216 | box | generated | ok | not run |

- `dresser_midcentury_01` (`assets/models/furniture/dresser_midcentury_01.glb`): Six-drawer walnut lowboy with a teal vase and a record.
- `dresser_midcentury_02` (`assets/models/furniture/dresser_midcentury_02.glb`): Long low teak dresser with brass pulls.
- `dresser_midcentury_03` (`assets/models/furniture/dresser_midcentury_03.glb`): The dresser with orange accents.

## dresser_minimal

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_minimal.blend`.
- Contact sheet: [dresser_minimal.jpg](asset_previews/dresser_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_minimal_01` | Minimal ash dresser | 1.20 × 0.47 × 0.80 | 300 | box | generated | ok | not run |
| `dresser_minimal_02` | Low white chest | 1.42 × 0.48 × 0.62 | 972 | box | generated | ok | not run |
| `dresser_minimal_03` | Minimal dresser, white | 1.20 × 0.47 × 0.80 | 300 | box | generated | ok | not run |

- `dresser_minimal_01` (`assets/models/furniture/dresser_minimal_01.glb`): Six flush ash drawers with cut pulls on thin black legs.
- `dresser_minimal_02` (`assets/models/furniture/dresser_minimal_02.glb`): Low white six-drawer chest with an ash top.
- `dresser_minimal_03` (`assets/models/furniture/dresser_minimal_03.glb`): The ash dresser in white.

## dresser_retro

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_retro.blend`.
- Contact sheet: [dresser_retro.jpg](asset_previews/dresser_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_retro_01` | 50s pastel chest | 1.10 × 0.49 × 1.42 | 1580 | box | generated | ok | not run |
| `dresser_retro_02` | 80s lacquer chest | 1.12 × 0.51 × 1.48 | 1668 | box | generated | ok | not run |
| `dresser_retro_03` | 50s chest, pink | 1.10 × 0.49 × 1.42 | 1580 | box | generated | ok | not run |

- `dresser_retro_01` (`assets/models/furniture/dresser_retro_01.glb`): Cream chest with mint drawers, chrome pulls and a boomerang mirror.
- `dresser_retro_02` (`assets/models/furniture/dresser_retro_02.glb`): Black lacquer chest with chrome pulls and a round mirror.
- `dresser_retro_03` (`assets/models/furniture/dresser_retro_03.glb`): The pastel chest with pink drawers.

## dresser_rustic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_rustic.blend`.
- Contact sheet: [dresser_rustic.jpg](asset_previews/dresser_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_rustic_01` | Pine chest | 1.04 × 0.52 × 1.05 | 1808 | box | generated | ok | not run |
| `dresser_rustic_02` | White cup-pull chest | 1.02 × 0.54 × 1.32 | 2028 | box | generated | ok | not run |
| `dresser_rustic_03` | Cup-pull chest, navy | 1.02 × 0.54 × 1.32 | 2028 | box | generated | ok | not run |

- `dresser_rustic_01` (`assets/models/furniture/dresser_rustic_01.glb`): Knotty pine five-drawer chest with iron cup pulls.
- `dresser_rustic_02` (`assets/models/furniture/dresser_rustic_02.glb`): Chalk-white chest with a pine top.
- `dresser_rustic_03` (`assets/models/furniture/dresser_rustic_03.glb`): Navy chest with a pine top.

## dresser_scandi

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_scandi.blend`.
- Contact sheet: [dresser_scandi.jpg](asset_previews/dresser_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_scandi_01` | Scandi chest of drawers | 0.92 × 0.48 × 1.30 | 960 | box | generated | ok | not run |
| `dresser_scandi_02` | Sage chest | 0.92 × 0.51 × 1.08 | 1384 | box | generated | ok | not run |
| `dresser_scandi_03` | Painted chest, blue | 0.92 × 0.51 × 1.08 | 1384 | box | generated | ok | not run |

- `dresser_scandi_01` (`assets/models/furniture/dresser_scandi_01.glb`): White four-drawer chest with a birch top and a framed print.
- `dresser_scandi_02` (`assets/models/furniture/dresser_scandi_02.glb`): Sage painted chest with an oak top.
- `dresser_scandi_03` (`assets/models/furniture/dresser_scandi_03.glb`): Dusty blue chest with an oak top.

## dresser_vintage

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/dresser_vintage.blend`.
- Contact sheet: [dresser_vintage.jpg](asset_previews/dresser_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dresser_vintage_01` | Waterfall vanity | 1.10 × 0.47 × 1.58 | 1550 | box | generated | ok | not run |
| `dresser_vintage_02` | Triple-mirror dressing table | 1.12 × 0.54 × 1.40 | 3126 | box | generated | ok | not run |
| `dresser_vintage_03` | Waterfall vanity, limed oak | 1.10 × 0.47 × 1.58 | 1550 | box | generated | ok | not run |

- `dresser_vintage_01` (`assets/models/furniture/dresser_vintage_01.glb`): Rounded walnut vanity with chrome pulls and a large round mirror.
- `dresser_vintage_02` (`assets/models/furniture/dresser_vintage_02.glb`): Chalk-white dressing table with a three-part mirror.
- `dresser_vintage_03` (`assets/models/furniture/dresser_vintage_03.glb`): The waterfall vanity in pale limed oak.

## dressing_table

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (new).
- Blender source: `assets/blender/furniture/dressing_table.blend`.
- Contact sheet: [dressing_table.jpg](asset_previews/dressing_table.jpg)
- Note: Height includes the mirror; depth includes the stool on dressing_table_02.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dressing_table_01` | Skirted kidney table | 1.14 × 0.41 × 1.44 | 3152 | box | generated | ok | not run |
| `dressing_table_02` | Oak tri-fold table | 1.10 × 0.76 × 1.45 | 1736 | box | generated | ok | not run |

- `dressing_table_01` (`assets/models/furniture/dressing_table_01.glb`): Kidney dressing table in a pleated blush skirt with a round brass mirror, perfumes and flowers.
- `dressing_table_02` (`assets/models/furniture/dressing_table_02.glb`): Oak dressing table with three drawers, a tri-fold mirror and a boucle stool.

## kids_table

- Category `furniture`, priority P4, room: kids room.
- Replaces: (new).
- Blender source: `assets/blender/furniture/kids_table.blend`.
- Contact sheet: [kids_table.jpg](asset_previews/kids_table.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `kids_table_01` | Little table and chairs | 1.20 × 0.60 × 0.60 | 1484 | box | generated | ok | not run |

- `kids_table_01` (`assets/models/furniture/kids_table_01.glb`): Small round white table with a pink and a mint chair, paper and crayons.

## kitchen_island

- Category `furniture`, priority P1, room: kitchen.
- Replaces: island.
- Blender source: `assets/blender/furniture/kitchen_island.blend`.
- Contact sheet: [kitchen_island.jpg](asset_previews/kitchen_island.jpg)
- Anchors: top_height 0.92 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `kitchen_island_01` | Marble waterfall island | 2.60 × 1.22 × 0.92 | 956 | box | generated | ok | not run |
| `kitchen_island_02` | Butcher-block island | 2.60 × 1.22 × 0.92 | 724 | box | generated | ok | not run |
| `kitchen_island_03` | Concrete island on legs | 2.60 × 1.22 × 0.92 | 916 | box | generated | ok | not run |
| `kitchen_island_04` | Navy two-tone island | 2.60 × 1.21 × 0.92 | 612 | box | generated | ok | not run |

- `kitchen_island_01` (`assets/models/furniture/kitchen_island_01.glb`): White marble running down both ends, sage doors.
- `kitchen_island_02` (`assets/models/furniture/kitchen_island_02.glb`): Oak top on a cream body with open end shelves.
- `kitchen_island_03` (`assets/models/furniture/kitchen_island_03.glb`): Concrete slab on a walnut body standing on black legs.
- `kitchen_island_04` (`assets/models/furniture/kitchen_island_04.glb`): Navy body with a white top and steel pulls.

## kitchen_run

- Category `furniture`, priority P1, room: kitchen.
- Replaces: counter_east.
- Blender source: `assets/blender/furniture/kitchen_run.blend`.
- Contact sheet: [kitchen_run.jpg](asset_previews/kitchen_run.jpg)
- Note: Base units, worktop, sink, hob and oven, splashback, hood and wall units in one piece; worktop at 0.90.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `kitchen_run_01` | Sage shaker kitchen | 4.80 × 0.66 × 2.45 | 5388 | box | generated | ok | not run |
| `kitchen_run_02` | White kitchen with open shelves | 4.80 × 0.66 × 2.45 | 4700 | box | generated | ok | not run |
| `kitchen_run_03` | Walnut and concrete kitchen | 4.80 × 0.66 × 2.45 | 4332 | box | generated | ok | not run |
| `kitchen_run_04` | Navy kitchen with glass units | 4.80 × 0.66 × 2.45 | 4304 | box | generated | ok | not run |

- `kitchen_run_01` (`assets/models/furniture/kitchen_run_01.glb`): Sage fronts with brass knobs, an oak worktop and cream wall units.
- `kitchen_run_02` (`assets/models/furniture/kitchen_run_02.glb`): Handleless white fronts, a marble worktop and open oak shelves.
- `kitchen_run_03` (`assets/models/furniture/kitchen_run_03.glb`): Walnut fronts, a concrete worktop, black pulls and a black hood.
- `kitchen_run_04` (`assets/models/furniture/kitchen_run_04.glb`): Navy fronts, white marble, brass bars and glass-fronted wall units.

## low_shelf

- Category `furniture`, priority P2, room: boy, girl.
- Replaces: shelf_boy.
- Blender source: `assets/blender/furniture/low_shelf.blend`.
- Contact sheet: [low_shelf.jpg](asset_previews/low_shelf.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `low_shelf_01` | White cube shelf | 1.40 × 0.35 × 1.00 | 3192 | box | generated | ok | not run |
| `low_shelf_02` | Oak shelf with tubs | 1.40 × 0.35 × 1.01 | 3196 | box | generated | ok | not run |
| `low_shelf_03` | House-shaped bookcase | 1.41 × 0.35 × 1.01 | 4172 | box | generated | ok | not run |

- `low_shelf_01` (`assets/models/furniture/low_shelf_01.glb`): Six cubes with books, baskets and a toy car.
- `low_shelf_02` (`assets/models/furniture/low_shelf_02.glb`): Three oak boards, coloured tubs, books and a plant.
- `low_shelf_03` (`assets/models/furniture/low_shelf_03.glb`): Navy bookcase with a pitched roof and two shelves.

## nightstand

- Category `furniture`, priority P2, room: bedrooms, study, upper hall.
- Replaces: nightstand_l/r, nightstand_girl, nightstand_boy_a/b, side_table_study, side_table_uphall.
- Blender source: `assets/blender/furniture/nightstand.blend`.
- Contact sheet: [nightstand.jpg](asset_previews/nightstand.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_01` | Oak drawer nightstand | 0.52 × 0.45 × 0.52 | 504 | box | generated | ok | not run |
| `nightstand_02` | Painted three-drawer stand | 0.50 × 0.47 × 0.55 | 1596 | box | generated | ok | not run |
| `nightstand_03` | Round walnut side table | 0.48 × 0.48 × 0.55 | 748 | box | generated | ok | not run |
| `nightstand_04` | Rounded cream nightstand | 0.51 × 0.46 × 0.55 | 444 | box | generated | ok | not run |

- `nightstand_01` (`assets/models/furniture/nightstand_01.glb`): Drawer with a cut-out pull over an open shelf on tapered legs.
- `nightstand_02` (`assets/models/furniture/nightstand_02.glb`): Cream chest with ceramic knobs on bun feet.
- `nightstand_03` (`assets/models/furniture/nightstand_03.glb`): Round top and lower shelf on three splayed legs.
- `nightstand_04` (`assets/models/furniture/nightstand_04.glb`): Soft-cornered cream box with one drawer and an open niche on slim brass legs, oak top.

## nightstand_boho

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_boho.blend`.
- Contact sheet: [nightstand_boho.jpg](asset_previews/nightstand_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_boho_01` | Rattan drum bedside | 0.50 × 0.50 × 0.75 | 2000 | box | generated | ok | not run |
| `nightstand_boho_02` | Octagon side table | 0.46 × 0.46 × 0.65 | 516 | box | generated | ok | not run |
| `nightstand_boho_03` | Drum bedside, black lantern | 0.50 × 0.50 × 0.75 | 2000 | box | generated | ok | not run |

- `nightstand_boho_01` (`assets/models/furniture/nightstand_boho_01.glb`): Round woven rattan bedside with a brass lantern.
- `nightstand_boho_02` (`assets/models/furniture/nightstand_boho_02.glb`): Carved octagonal table with a brass tray.
- `nightstand_boho_03` (`assets/models/furniture/nightstand_boho_03.glb`): The drum bedside with a black lantern.

## nightstand_classic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_classic.blend`.
- Contact sheet: [nightstand_classic.jpg](asset_previews/nightstand_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_classic_01` | Mahogany bedside | 0.53 × 0.47 × 1.00 | 2260 | box | generated | ok | not run |
| `nightstand_classic_02` | Gallery drum table | 0.50 × 0.52 × 0.66 | 1072 | box | generated | ok | not run |
| `nightstand_classic_03` | Bedside, painted cream | 0.53 × 0.47 × 1.00 | 2260 | box | generated | ok | not run |

- `nightstand_classic_01` (`assets/models/furniture/nightstand_classic_01.glb`): Drawer over a panelled door with a ginger-jar lamp.
- `nightstand_classic_02` (`assets/models/furniture/nightstand_classic_02.glb`): Round mahogany drum with a brass gallery.
- `nightstand_classic_03` (`assets/models/furniture/nightstand_classic_03.glb`): The bedside painted cream.

## nightstand_industrial

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_industrial.blend`.
- Contact sheet: [nightstand_industrial.jpg](asset_previews/nightstand_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_industrial_01` | Tool cabinet nightstand | 0.46 × 0.39 × 0.77 | 1288 | box | generated | ok | not run |
| `nightstand_industrial_02` | Locker bedside | 0.44 × 0.41 × 0.60 | 204 | box | generated | ok | not run |
| `nightstand_industrial_03` | Locker bedside, red | 0.44 × 0.41 × 0.60 | 204 | box | generated | ok | not run |

- `nightstand_industrial_01` (`assets/models/furniture/nightstand_industrial_01.glb`): Rust-red steel tool cabinet on castors with a pipe lamp.
- `nightstand_industrial_02` (`assets/models/furniture/nightstand_industrial_02.glb`): Navy metal locker bedside with a wood top.
- `nightstand_industrial_03` (`assets/models/furniture/nightstand_industrial_03.glb`): Red metal locker bedside.

## nightstand_luxury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_luxury.blend`.
- Contact sheet: [nightstand_luxury.jpg](asset_previews/nightstand_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_luxury_01` | Marble-top bedside | 0.57 × 0.47 × 0.84 | 1032 | box | generated | ok | not run |
| `nightstand_luxury_02` | Marble drum bedside | 0.50 × 0.50 × 0.70 | 596 | box | generated | ok | not run |
| `nightstand_luxury_03` | Travertine drum bedside | 0.50 × 0.50 × 0.70 | 596 | box | generated | ok | not run |

- `nightstand_luxury_01` (`assets/models/furniture/nightstand_luxury_01.glb`): Walnut bedside with a marble top, gold legs and a globe lamp.
- `nightstand_luxury_02` (`assets/models/furniture/nightstand_luxury_02.glb`): Round marble drum with a gold base.
- `nightstand_luxury_03` (`assets/models/furniture/nightstand_luxury_03.glb`): Round travertine drum with a gold base.

## nightstand_midcentury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_midcentury.blend`.
- Contact sheet: [nightstand_midcentury.jpg](asset_previews/nightstand_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_midcentury_01` | Mid-century nightstand | 0.50 × 0.42 × 0.72 | 750 | box | generated | ok | not run |
| `nightstand_midcentury_02` | Walnut niche bedside | 0.52 × 0.45 × 0.55 | 536 | box | generated | ok | not run |
| `nightstand_midcentury_03` | Niche bedside, teak | 0.52 × 0.45 × 0.55 | 536 | box | generated | ok | not run |

- `nightstand_midcentury_01` (`assets/models/furniture/nightstand_midcentury_01.glb`): Walnut nightstand with an orange drawer, cubby and mushroom lamp.
- `nightstand_midcentury_02` (`assets/models/furniture/nightstand_midcentury_02.glb`): Walnut bedside with a drawer and an open niche.
- `nightstand_midcentury_03` (`assets/models/furniture/nightstand_midcentury_03.glb`): The niche bedside in teak.

## nightstand_minimal

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_minimal.blend`.
- Contact sheet: [nightstand_minimal.jpg](asset_previews/nightstand_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_minimal_01` | Minimal nightstand | 0.45 × 0.40 × 0.56 | 448 | box | generated | ok | not run |
| `nightstand_minimal_02` | Cube bedside | 0.42 × 0.39 × 0.64 | 156 | box | generated | ok | not run |
| `nightstand_minimal_03` | Minimal bedside, ash | 0.45 × 0.40 × 0.56 | 448 | box | generated | ok | not run |

- `nightstand_minimal_01` (`assets/models/furniture/nightstand_minimal_01.glb`): White handleless box with one drawer and a globe light.
- `nightstand_minimal_02` (`assets/models/furniture/nightstand_minimal_02.glb`): Small white cube with one drawer.
- `nightstand_minimal_03` (`assets/models/furniture/nightstand_minimal_03.glb`): The bedside in ash.

## nightstand_retro

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_retro.blend`.
- Contact sheet: [nightstand_retro.jpg](asset_previews/nightstand_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_retro_01` | 60s pop bedside | 0.44 × 0.44 × 0.74 | 560 | box | generated | ok | not run |
| `nightstand_retro_02` | 70s cube bedside | 0.46 × 0.42 × 0.83 | 600 | box | generated | ok | not run |
| `nightstand_retro_03` | 60s pop bedside, teal | 0.44 × 0.44 × 0.74 | 560 | box | generated | ok | not run |

- `nightstand_retro_01` (`assets/models/furniture/nightstand_retro_01.glb`): Rounded white plastic cube with red drawers and a mushroom lamp.
- `nightstand_retro_02` (`assets/models/furniture/nightstand_retro_02.glb`): Walnut cube with an orange drawer and a glass dome lamp.
- `nightstand_retro_03` (`assets/models/furniture/nightstand_retro_03.glb`): The pop bedside with teal drawers.

## nightstand_rustic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_rustic.blend`.
- Contact sheet: [nightstand_rustic.jpg](asset_previews/nightstand_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_rustic_01` | Pine nightstand | 0.54 × 0.44 × 0.78 | 1040 | box | generated | ok | not run |
| `nightstand_rustic_02` | Basket bedside | 0.48 × 0.40 × 0.63 | 612 | box | generated | ok | not run |
| `nightstand_rustic_03` | Rustic bedside, white | 0.54 × 0.44 × 0.78 | 1040 | box | generated | ok | not run |

- `nightstand_rustic_01` (`assets/models/furniture/nightstand_rustic_01.glb`): Pine nightstand on turned legs with a drawer, a basket and a candle jar.
- `nightstand_rustic_02` (`assets/models/furniture/nightstand_rustic_02.glb`): Pine bedside with a drawer and a basket.
- `nightstand_rustic_03` (`assets/models/furniture/nightstand_rustic_03.glb`): The bedside painted white.

## nightstand_scandi

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_scandi.blend`.
- Contact sheet: [nightstand_scandi.jpg](asset_previews/nightstand_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_scandi_01` | Scandi nightstand | 0.47 × 0.43 × 0.82 | 1712 | box | generated | ok | not run |
| `nightstand_scandi_02` | Round bedside | 0.46 × 0.47 × 0.56 | 760 | box | generated | ok | not run |
| `nightstand_scandi_03` | Scandi bedside, blue | 0.47 × 0.43 × 0.82 | 1712 | box | generated | ok | not run |

- `nightstand_scandi_01` (`assets/models/furniture/nightstand_scandi_01.glb`): Birch nightstand with a drawer, an open shelf and a little paper lamp.
- `nightstand_scandi_02` (`assets/models/furniture/nightstand_scandi_02.glb`): Round white bedside on three birch legs.
- `nightstand_scandi_03` (`assets/models/furniture/nightstand_scandi_03.glb`): The bedside in dusty blue.

## nightstand_vintage

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/nightstand_vintage.blend`.
- Contact sheet: [nightstand_vintage.jpg](asset_previews/nightstand_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `nightstand_vintage_01` | Painted bedside | 0.51 × 0.42 × 0.88 | 1396 | box | generated | ok | not run |
| `nightstand_vintage_02` | Deco bedside | 0.52 × 0.41 × 0.82 | 960 | box | generated | ok | not run |
| `nightstand_vintage_03` | Painted bedside, sage | 0.51 × 0.42 × 0.88 | 1396 | box | generated | ok | not run |

- `nightstand_vintage_01` (`assets/models/furniture/nightstand_vintage_01.glb`): Chalk-white bedside with a curved apron and a glass knob.
- `nightstand_vintage_02` (`assets/models/furniture/nightstand_vintage_02.glb`): Rounded walnut bedside with chrome bands and a globe lamp.
- `nightstand_vintage_03` (`assets/models/furniture/nightstand_vintage_03.glb`): The painted bedside in sage.

## piano

- Category `furniture`, priority P3, room: living.
- Replaces: (new).
- Blender source: `assets/blender/furniture/piano.blend`.
- Contact sheet: [piano.jpg](asset_previews/piano.jpg)
- Note: Depth includes the bench in front (piano_01).

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `piano_01` | Walnut upright piano | 1.53 × 1.10 × 1.26 | 3524 | box | generated | ok | not run |
| `piano_02` | Cream upright piano | 1.53 × 0.61 × 1.35 | 3396 | box | generated | ok | not run |

- `piano_01` (`assets/models/furniture/piano_01.glb`): Walnut upright piano with open music, brass pedals and a matching bench.
- `piano_02` (`assets/models/furniture/piano_02.glb`): Painted cream upright with brass candle holders, a runner and a small framed photo.

## pouf

- Category `furniture`, priority P3, room: living, bedroom.
- Replaces: (new).
- Blender source: `assets/blender/furniture/pouf.blend`.
- Contact sheet: [pouf.jpg](asset_previews/pouf.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pouf_01` | Knitted pouf | 0.59 × 0.58 × 0.44 | 1860 | cylinder | generated | ok | not run |
| `pouf_02` | Leather cube ottoman | 0.51 × 0.52 × 0.42 | 808 | cylinder | generated | ok | not run |
| `pouf_03` | Velvet tufted ottoman | 0.55 × 0.55 × 0.42 | 2892 | cylinder | generated | ok | not run |

- `pouf_01` (`assets/models/furniture/pouf_01.glb`): Chunky cream knitted round pouf with raised cable ribs.
- `pouf_02` (`assets/models/furniture/pouf_02.glb`): Tan leather cube ottoman with dark piping and a pull tab.
- `pouf_03` (`assets/models/furniture/pouf_03.glb`): Round velvet ottoman, deep-buttoned top, on brass feet with a brass band.

## record_cabinet

- Category `furniture`, priority P2, room: garden.
- Replaces: RecordCabinet.
- Blender source: `assets/blender/furniture/record_cabinet.blend`.
- Contact sheet: [record_cabinet.jpg](asset_previews/record_cabinet.jpg)
- Note: Top at 0.60 so the record player stays on it.
- Anchors: top_height 0.60 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `record_cabinet_01` | Walnut record cabinet | 0.95 × 0.46 × 0.60 | 620 | box | generated | ok | not run |
| `record_cabinet_02` | Oak and rattan cabinet | 0.95 × 0.49 × 0.60 | 488 | box | generated | ok | not run |
| `record_cabinet_03` | White and brass cabinet | 0.96 × 0.48 × 0.60 | 384 | box | generated | ok | not run |

- `record_cabinet_01` (`assets/models/furniture/record_cabinet_01.glb`): Mid-century walnut on brass-tipped legs, open record shelf.
- `record_cabinet_02` (`assets/models/furniture/record_cabinet_02.glb`): Oak cabinet with rattan doors on a plinth.
- `record_cabinet_03` (`assets/models/furniture/record_cabinet_03.glb`): White cabinet, brass edges and an open record cube.

## rocking_chair

- Category `furniture`, priority P4, room: nursery, living.
- Replaces: (new).
- Blender source: `assets/blender/furniture/rocking_chair.blend`.
- Contact sheet: [rocking_chair.jpg](asset_previews/rocking_chair.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rocking_chair_01` | Oak rocking chair | 0.65 × 0.98 × 1.02 | 1688 | box | generated | ok | not run |

- `rocking_chair_01` (`assets/models/furniture/rocking_chair_01.glb`): Oak spindle-back rocking chair with a cream cushion and a sage throw over the arm.

## shoe_bench

- Category `furniture`, priority P2, room: hall.
- Replaces: shoe_bench.
- Blender source: `assets/blender/furniture/shoe_bench.blend`.
- Contact sheet: [shoe_bench.jpg](asset_previews/shoe_bench.jpg)
- Anchors: seat_height 0.45 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `shoe_bench_01` | Cushioned shoe bench | 1.00 × 0.40 × 0.45 | 5464 | box | generated | ok | not run |
| `shoe_bench_02` | Basket hall bench | 1.00 × 0.40 × 0.45 | 1428 | box | generated | ok | not run |

- `shoe_bench_01` (`assets/models/furniture/shoe_bench_01.glb`): Oak frame with two open shelves of shoes and an ochre seat cushion.
- `shoe_bench_02` (`assets/models/furniture/shoe_bench_02.glb`): Oak bench with three lidded wicker baskets and leather pulls.

## shower

- Category `furniture`, priority P1, room: ensuite.
- Replaces: shower_base.
- Blender source: `assets/blender/furniture/shower.blend`.
- Contact sheet: [shower.jpg](asset_previews/shower.jpg)
- Note: Fittings on the back wall (+Z back in Godot); glass panel on the front, entry open on the right.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `shower_01` | White shower with rain head | 1.31 × 1.30 × 2.06 | 588 | none | generated | ok | not run |
| `shower_02` | Travertine shower in brass | 1.31 × 1.30 × 2.06 | 1560 | none | generated | ok | not run |
| `shower_03` | Black grid-glass shower | 1.31 × 1.30 × 2.05 | 592 | none | generated | ok | not run |

- `shower_01` (`assets/models/furniture/shower_01.glb`): White tray, chrome rain head, clear glass.
- `shower_02` (`assets/models/furniture/shower_02.glb`): Stone tray, brass fittings and a teak duckboard.
- `shower_03` (`assets/models/furniture/shower_03.glb`): Black-framed glass, grey tray and a hand shower.

## side_table

- Category `furniture`, priority P2, room: study, upper hall, living.
- Replaces: side_table_study, side_table_uphall.
- Blender source: `assets/blender/furniture/side_table.blend`.
- Contact sheet: [side_table.jpg](asset_previews/side_table.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_01` | Oak tripod side table | 0.45 × 0.45 × 0.50 | 820 | cylinder | generated | ok | not run |
| `side_table_02` | Rattan drum table | 0.45 × 0.45 × 0.50 | 1328 | cylinder | generated | ok | not run |
| `side_table_03` | C-frame side table | 0.45 × 0.42 × 0.50 | 176 | cylinder | generated | ok | not run |

- `side_table_01` (`assets/models/furniture/side_table_01.glb`): Round oak top on three splayed legs with a lower shelf.
- `side_table_02` (`assets/models/furniture/side_table_02.glb`): Woven rattan barrel with banding and a wooden lid.
- `side_table_03` (`assets/models/furniture/side_table_03.glb`): Black metal C frame with a rounded walnut top that can slide over an arm.

## side_table_boho

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_boho.blend`.
- Contact sheet: [side_table_boho.jpg](asset_previews/side_table_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_boho_01` | Ceramic garden stool | 0.39 × 0.39 × 0.55 | 1066 | box | generated | ok | not run |
| `side_table_boho_02` | Leather pouf | 0.55 × 0.55 × 0.37 | 468 | box | generated | ok | not run |
| `side_table_boho_03` | Pouf, plum | 0.55 × 0.55 × 0.37 | 468 | box | generated | ok | not run |

- `side_table_boho_01` (`assets/models/furniture/side_table_boho_01.glb`): Emerald glazed garden stool with gold studs.
- `side_table_boho_02` (`assets/models/furniture/side_table_boho_02.glb`): Terracotta stitched pouf.
- `side_table_boho_03` (`assets/models/furniture/side_table_boho_03.glb`): Plum stitched pouf.

## side_table_classic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_classic.blend`.
- Contact sheet: [side_table_classic.jpg](asset_previews/side_table_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_classic_01` | Tripod wine table | 0.56 × 0.56 × 0.84 | 1096 | box | generated | ok | not run |
| `side_table_classic_02` | Leather drum table | 0.50 × 0.54 × 0.54 | 348 | box | generated | ok | not run |
| `side_table_classic_03` | Wine table, walnut | 0.56 × 0.56 × 0.84 | 1096 | box | generated | ok | not run |

- `side_table_classic_01` (`assets/models/furniture/side_table_classic_01.glb`): Round tilt-top table on a turned column with three curved feet.
- `side_table_classic_02` (`assets/models/furniture/side_table_classic_02.glb`): Mahogany table with a green leather top.
- `side_table_classic_03` (`assets/models/furniture/side_table_classic_03.glb`): The wine table in walnut.

## side_table_industrial

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_industrial.blend`.
- Contact sheet: [side_table_industrial.jpg](asset_previews/side_table_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_industrial_01` | Oil drum side table | 0.48 × 0.48 × 0.66 | 932 | box | generated | ok | not run |
| `side_table_industrial_02` | Barrel side table | 0.52 × 0.52 × 0.54 | 568 | box | generated | ok | not run |
| `side_table_industrial_03` | Barrel side table, blue | 0.52 × 0.52 × 0.54 | 568 | box | generated | ok | not run |

- `side_table_industrial_01` (`assets/models/furniture/side_table_industrial_01.glb`): Rust-red steel drum with a reclaimed wood lid.
- `side_table_industrial_02` (`assets/models/furniture/side_table_industrial_02.glb`): Rusty steel drum with a reclaimed top.
- `side_table_industrial_03` (`assets/models/furniture/side_table_industrial_03.glb`): Blue steel drum with a reclaimed top.

## side_table_luxury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_luxury.blend`.
- Contact sheet: [side_table_luxury.jpg](asset_previews/side_table_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_luxury_01` | Gold cube side table | 0.45 × 0.45 × 0.72 | 456 | box | generated | ok | not run |
| `side_table_luxury_02` | Fluted marble table | 0.50 × 0.50 × 0.53 | 808 | box | generated | ok | not run |
| `side_table_luxury_03` | Fluted travertine table | 0.50 × 0.50 × 0.53 | 808 | box | generated | ok | not run |

- `side_table_luxury_01` (`assets/models/furniture/side_table_luxury_01.glb`): Gold frame cube with a smoked glass top and a marble shelf.
- `side_table_luxury_02` (`assets/models/furniture/side_table_luxury_02.glb`): Fluted marble pedestal side table.
- `side_table_luxury_03` (`assets/models/furniture/side_table_luxury_03.glb`): Fluted travertine pedestal side table.

## side_table_midcentury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_midcentury.blend`.
- Contact sheet: [side_table_midcentury.jpg](asset_previews/side_table_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_midcentury_01` | Hairpin side table | 0.48 × 0.48 × 0.67 | 664 | box | generated | ok | not run |
| `side_table_midcentury_02` | Two-tier tripod table | 0.48 × 0.48 × 0.57 | 796 | box | generated | ok | not run |
| `side_table_midcentury_03` | Mid-century side table, orange | 0.48 × 0.48 × 0.67 | 664 | box | generated | ok | not run |

- `side_table_midcentury_01` (`assets/models/furniture/side_table_midcentury_01.glb`): Round walnut side table on brass hairpin legs.
- `side_table_midcentury_02` (`assets/models/furniture/side_table_midcentury_02.glb`): Two walnut tiers on a tripod with a brass ring.
- `side_table_midcentury_03` (`assets/models/furniture/side_table_midcentury_03.glb`): The side table with an orange top.

## side_table_minimal

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_minimal.blend`.
- Contact sheet: [side_table_minimal.jpg](asset_previews/side_table_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_minimal_01` | Minimal pedestal side table | 0.44 × 0.44 × 0.54 | 532 | box | generated | ok | not run |
| `side_table_minimal_02` | Concrete cube table | 0.40 × 0.40 × 0.48 | 120 | box | generated | ok | not run |
| `side_table_minimal_03` | Minimal pedestal table, white | 0.44 × 0.44 × 0.54 | 532 | box | generated | ok | not run |

- `side_table_minimal_01` (`assets/models/furniture/side_table_minimal_01.glb`): Round ash top on a single black steel stem.
- `side_table_minimal_02` (`assets/models/furniture/side_table_minimal_02.glb`): Concrete cube side table.
- `side_table_minimal_03` (`assets/models/furniture/side_table_minimal_03.glb`): Round white top on a black stem.

## side_table_retro

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_retro.blend`.
- Contact sheet: [side_table_retro.jpg](asset_previews/side_table_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_retro_01` | 50s kidney table | 0.77 × 0.31 × 0.69 | 632 | box | generated | ok | not run |
| `side_table_retro_02` | 60s pop drum table | 0.44 × 0.45 × 0.67 | 602 | box | generated | ok | not run |
| `side_table_retro_03` | 50s kidney table, pink | 0.77 × 0.31 × 0.69 | 632 | box | generated | ok | not run |

- `side_table_retro_01` (`assets/models/furniture/side_table_retro_01.glb`): Turquoise kidney top on splayed legs with brass ball feet.
- `side_table_retro_02` (`assets/models/furniture/side_table_retro_02.glb`): Glossy red plastic drum table with a grip hole.
- `side_table_retro_03` (`assets/models/furniture/side_table_retro_03.glb`): The kidney table in pink.

## side_table_rustic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_rustic.blend`.
- Contact sheet: [side_table_rustic.jpg](asset_previews/side_table_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_rustic_01` | Tree stump table | 0.40 × 0.39 × 0.68 | 1088 | box | generated | ok | not run |
| `side_table_rustic_02` | Painted stool table | 0.42 × 0.42 × 0.59 | 264 | box | generated | ok | not run |
| `side_table_rustic_03` | Painted stool table, sage | 0.42 × 0.42 × 0.59 | 264 | box | generated | ok | not run |

- `side_table_rustic_01` (`assets/models/furniture/side_table_rustic_01.glb`): Bark-sided stump side table with growth rings and lavender.
- `side_table_rustic_02` (`assets/models/furniture/side_table_rustic_02.glb`): Chalk-white stool table with a pine shelf.
- `side_table_rustic_03` (`assets/models/furniture/side_table_rustic_03.glb`): Sage stool table with a pine shelf.

## side_table_scandi

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_scandi.blend`.
- Contact sheet: [side_table_scandi.jpg](asset_previews/side_table_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_scandi_01` | Scandi stool table | 0.40 × 0.40 × 0.60 | 732 | box | generated | ok | not run |
| `side_table_scandi_02` | Tray stool table | 0.44 × 0.44 × 0.54 | 340 | box | generated | ok | not run |
| `side_table_scandi_03` | Tray stool table, sage | 0.44 × 0.44 × 0.54 | 340 | box | generated | ok | not run |

- `side_table_scandi_01` (`assets/models/furniture/side_table_scandi_01.glb`): Birch three-legged stool table with a paper candle.
- `side_table_scandi_02` (`assets/models/furniture/side_table_scandi_02.glb`): White tray top on three birch legs.
- `side_table_scandi_03` (`assets/models/furniture/side_table_scandi_03.glb`): Sage tray top on three birch legs.

## side_table_vintage

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/side_table_vintage.blend`.
- Contact sheet: [side_table_vintage.jpg](asset_previews/side_table_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `side_table_vintage_01` | Painted lace table | 0.54 × 0.54 × 0.82 | 2660 | box | generated | ok | not run |
| `side_table_vintage_02` | Chrome hoop table | 0.54 × 0.54 × 0.75 | 1168 | box | generated | ok | not run |
| `side_table_vintage_03` | Lace table, rose | 0.54 × 0.54 × 0.82 | 2660 | box | generated | ok | not run |

- `side_table_vintage_01` (`assets/models/furniture/side_table_vintage_01.glb`): Chalk-white side table with turned legs, a scalloped apron and a doily.
- `side_table_vintage_02` (`assets/models/furniture/side_table_vintage_02.glb`): Two round glass shelves on chrome hoops.
- `side_table_vintage_03` (`assets/models/furniture/side_table_vintage_03.glb`): The lace table painted faded rose.

## sideboard

- Category `furniture`, priority P1, room: living.
- Replaces: sideboard.
- Blender source: `assets/blender/furniture/sideboard.blend`.
- Contact sheet: [sideboard.jpg](asset_previews/sideboard.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_01` | Oak slatted sideboard | 1.62 × 0.49 × 0.75 | 5656 | box | generated | ok | not run |
| `sideboard_02` | Walnut credenza | 1.62 × 0.48 × 0.71 | 944 | box | generated | ok | not run |
| `sideboard_03` | Cream glass buffet | 1.62 × 0.50 × 0.78 | 2128 | box | generated | ok | not run |

- `sideboard_01` (`assets/models/furniture/sideboard_01.glb`): Four fluted slat doors on tapered oak legs with slim brass pulls.
- `sideboard_02` (`assets/models/furniture/sideboard_02.glb`): Two doors either side of three drawers with cut-out pulls, on black hairpin legs.
- `sideboard_03` (`assets/models/furniture/sideboard_03.glb`): Painted cream buffet with glass doors over drawers, oak top, turned feet and plates inside.

## sideboard_boho

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_boho.blend`.
- Contact sheet: [sideboard_boho.jpg](asset_previews/sideboard_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_boho_01` | Mosaic sideboard | 1.50 × 0.50 × 1.47 | 2544 | box | generated | ok | not run |
| `sideboard_boho_02` | Inlay sideboard | 1.62 × 0.51 × 0.85 | 2060 | box | generated | ok | not run |
| `sideboard_boho_03` | Mosaic sideboard, plum | 1.50 × 0.50 × 1.47 | 2544 | box | generated | ok | not run |

- `sideboard_boho_01` (`assets/models/furniture/sideboard_boho_01.glb`): Sideboard with jewel mosaic doors, a terracotta vase and pampas.
- `sideboard_boho_02` (`assets/models/furniture/sideboard_boho_02.glb`): Teak sideboard with diamond inlay doors.
- `sideboard_boho_03` (`assets/models/furniture/sideboard_boho_03.glb`): The mosaic sideboard on plum.

## sideboard_classic

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_classic.blend`.
- Contact sheet: [sideboard_classic.jpg](asset_previews/sideboard_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_classic_01` | Mahogany sideboard | 1.74 × 0.55 × 1.37 | 4220 | box | generated | ok | not run |
| `sideboard_classic_02` | Bow-front sideboard | 1.63 × 0.57 × 1.25 | 836 | box | generated | ok | not run |
| `sideboard_classic_03` | Sideboard, walnut | 1.74 × 0.55 × 1.37 | 4220 | box | generated | ok | not run |

- `sideboard_classic_01` (`assets/models/furniture/sideboard_classic_01.glb`): Drawers over panelled doors, a fruit bowl and a candelabra.
- `sideboard_classic_02` (`assets/models/furniture/sideboard_classic_02.glb`): Bow-front mahogany sideboard with an urn.
- `sideboard_classic_03` (`assets/models/furniture/sideboard_classic_03.glb`): The mahogany sideboard in walnut.

## sideboard_industrial

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_industrial.blend`.
- Contact sheet: [sideboard_industrial.jpg](asset_previews/sideboard_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_industrial_01` | Barn-door sideboard | 1.70 × 0.54 × 1.05 | 804 | box | generated | ok | not run |
| `sideboard_industrial_02` | Mesh door sideboard | 1.62 × 0.49 × 1.05 | 604 | box | generated | ok | not run |
| `sideboard_industrial_03` | Industrial sideboard, steel | 1.70 × 0.54 × 1.05 | 804 | box | generated | ok | not run |

- `sideboard_industrial_01` (`assets/models/furniture/sideboard_industrial_01.glb`): Reclaimed wood sideboard with sliding barn doors on a black rail.
- `sideboard_industrial_02` (`assets/models/furniture/sideboard_industrial_02.glb`): Steel sideboard with sliding mesh doors.
- `sideboard_industrial_03` (`assets/models/furniture/sideboard_industrial_03.glb`): The sideboard with steel panels.

## sideboard_luxury

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_luxury.blend`.
- Contact sheet: [sideboard_luxury.jpg](asset_previews/sideboard_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_luxury_01` | Fluted marble sideboard | 1.72 × 0.52 × 1.25 | 2080 | box | generated | ok | not run |
| `sideboard_luxury_02` | Blush lacquer sideboard | 1.71 × 0.49 × 1.16 | 832 | box | generated | ok | not run |
| `sideboard_luxury_03` | Lacquer sideboard, emerald | 1.71 × 0.49 × 1.16 | 832 | box | generated | ok | not run |

- `sideboard_luxury_01` (`assets/models/furniture/sideboard_luxury_01.glb`): Fluted walnut sideboard with a marble top and gold legs.
- `sideboard_luxury_02` (`assets/models/furniture/sideboard_luxury_02.glb`): Blush sideboard with gold ring handles.
- `sideboard_luxury_03` (`assets/models/furniture/sideboard_luxury_03.glb`): Emerald sideboard with gold rings.

## sideboard_midcentury

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_midcentury.blend`.
- Contact sheet: [sideboard_midcentury.jpg](asset_previews/sideboard_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_midcentury_01` | Walnut sideboard | 1.62 × 0.51 × 0.99 | 1488 | box | generated | ok | not run |
| `sideboard_midcentury_02` | Teak credenza | 1.82 × 0.50 × 0.72 | 804 | box | generated | ok | not run |
| `sideboard_midcentury_03` | Teak credenza, teal | 1.82 × 0.50 × 0.72 | 804 | box | generated | ok | not run |

- `sideboard_midcentury_01` (`assets/models/furniture/sideboard_midcentury_01.glb`): Walnut sideboard with orange drawer fronts and brass pulls.
- `sideboard_midcentury_02` (`assets/models/furniture/sideboard_midcentury_02.glb`): Teak credenza with mustard doors and brass pulls.
- `sideboard_midcentury_03` (`assets/models/furniture/sideboard_midcentury_03.glb`): Teak credenza with teal doors.

## sideboard_minimal

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_minimal.blend`.
- Contact sheet: [sideboard_minimal.jpg](asset_previews/sideboard_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_minimal_01` | Minimal sideboard | 1.80 × 0.47 × 1.10 | 500 | box | generated | ok | not run |
| `sideboard_minimal_02` | Low ash sideboard | 1.92 × 0.48 × 0.62 | 804 | box | generated | ok | not run |
| `sideboard_minimal_03` | Minimal sideboard, charcoal | 1.80 × 0.47 × 1.10 | 500 | box | generated | ok | not run |

- `sideboard_minimal_01` (`assets/models/furniture/sideboard_minimal_01.glb`): White handleless four-door sideboard with a vase and a tray.
- `sideboard_minimal_02` (`assets/models/furniture/sideboard_minimal_02.glb`): Long low ash sideboard with cut-out pulls.
- `sideboard_minimal_03` (`assets/models/furniture/sideboard_minimal_03.glb`): The sideboard in charcoal.

## sideboard_retro

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_retro.blend`.
- Contact sheet: [sideboard_retro.jpg](asset_previews/sideboard_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_retro_01` | 80s memphis sideboard | 1.54 × 0.50 × 1.04 | 1772 | box | generated | ok | not run |
| `sideboard_retro_02` | 70s credenza | 1.72 × 0.49 × 0.91 | 1564 | box | generated | ok | not run |
| `sideboard_retro_03` | Memphis sideboard, red | 1.54 × 0.50 × 1.04 | 1772 | box | generated | ok | not run |

- `sideboard_retro_01` (`assets/models/furniture/sideboard_retro_01.glb`): White sideboard with pink, teal and yellow doors on striped legs.
- `sideboard_retro_02` (`assets/models/furniture/sideboard_retro_02.glb`): Walnut credenza with orange doors and a record player.
- `sideboard_retro_03` (`assets/models/furniture/sideboard_retro_03.glb`): The memphis sideboard in red, black and yellow.

## sideboard_rustic

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_rustic.blend`.
- Contact sheet: [sideboard_rustic.jpg](asset_previews/sideboard_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_rustic_01` | Farmhouse buffet | 1.65 × 0.53 × 1.15 | 3100 | box | generated | ok | not run |
| `sideboard_rustic_02` | Chicken-wire hutch | 1.52 × 0.54 × 0.90 | 2520 | box | generated | ok | not run |
| `sideboard_rustic_03` | Rustic sideboard, sage | 1.65 × 0.53 × 1.15 | 3100 | box | generated | ok | not run |

- `sideboard_rustic_01` (`assets/models/furniture/sideboard_rustic_01.glb`): Chalk white buffet with a pine top, plates and a jug of greenery.
- `sideboard_rustic_02` (`assets/models/furniture/sideboard_rustic_02.glb`): Pine hutch with chicken-wire doors.
- `sideboard_rustic_03` (`assets/models/furniture/sideboard_rustic_03.glb`): The sideboard painted sage.

## sideboard_scandi

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_scandi.blend`.
- Contact sheet: [sideboard_scandi.jpg](asset_previews/sideboard_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_scandi_01` | Scandi sideboard | 1.62 × 0.50 × 1.10 | 2704 | box | generated | ok | not run |
| `sideboard_scandi_02` | Oak top sideboard | 1.52 × 0.50 × 0.80 | 1540 | box | generated | ok | not run |
| `sideboard_scandi_03` | Oak top sideboard, sage | 1.52 × 0.50 × 0.80 | 1540 | box | generated | ok | not run |

- `sideboard_scandi_01` (`assets/models/furniture/sideboard_scandi_01.glb`): White sideboard with a birch top, round knobs, a blue vase and a paper lamp.
- `sideboard_scandi_02` (`assets/models/furniture/sideboard_scandi_02.glb`): White sideboard with drawers and oak knobs.
- `sideboard_scandi_03` (`assets/models/furniture/sideboard_scandi_03.glb`): Sage sideboard with oak top and knobs.

## sideboard_vintage

- Category `furniture`, priority P3, room: dining, living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sideboard_vintage.blend`.
- Contact sheet: [sideboard_vintage.jpg](asset_previews/sideboard_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sideboard_vintage_01` | Deco sideboard | 1.62 × 0.53 × 1.10 | 1388 | box | generated | ok | not run |
| `sideboard_vintage_02` | Painted buffet with plates | 1.56 × 0.54 × 1.32 | 3412 | box | generated | ok | not run |
| `sideboard_vintage_03` | Deco sideboard, limed oak | 1.62 × 0.53 × 1.10 | 1388 | box | generated | ok | not run |

- `sideboard_vintage_01` (`assets/models/furniture/sideboard_vintage_01.glb`): Rounded walnut sideboard with chrome bands and bar handles.
- `sideboard_vintage_02` (`assets/models/furniture/sideboard_vintage_02.glb`): Chalk-white buffet with a plate rack and china.
- `sideboard_vintage_03` (`assets/models/furniture/sideboard_vintage_03.glb`): The deco sideboard in pale limed oak.

## sofa

- Category `furniture`, priority P1, room: living.
- Replaces: sofa.
- Blender source: `assets/blender/furniture/sofa.blend`.
- Contact sheet: [sofa.jpg](asset_previews/sofa.jpg)
- Anchors: seat_height 0.44 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_01` | Linen track-arm sofa | 2.40 × 0.96 × 0.88 | 2320 | box | generated | ok | not run |
| `sofa_02` | Sage rolled-arm sofa | 2.44 × 0.96 × 0.88 | 2312 | box | generated | ok | not run |
| `sofa_03` | Rose mid-century sofa | 2.40 × 0.93 × 0.88 | 2028 | box | generated | ok | not run |
| `sofa_04` | Cream cloud sofa | 2.40 × 0.97 × 0.88 | 3684 | box | generated | ok | not run |
| `sofa_05` | Terracotta corduroy sofa | 2.40 × 0.99 × 0.88 | 5272 | box | generated | ok | not run |
| `sofa_06` | Tan chesterfield sofa | 2.44 × 0.96 × 0.78 | 4172 | box | generated | ok | not run |

- `sofa_01` (`assets/models/furniture/sofa_01.glb`): Three seat and three back cushions, square track arms, tapered wooden legs, pink and ochre pillows.
- `sofa_02` (`assets/models/furniture/sofa_02.glb`): Tight rounded back, rolled arms, two long seat cushions on dark bun feet; cream and rose pillows.
- `sofa_03` (`assets/models/furniture/sofa_03.glb`): Open walnut armrests on posts, slim cushions, splayed legs; a lighter, airier silhouette.
- `sofa_04` (`assets/models/furniture/sofa_04.glb`): Low plinth base, deep sloped arms, channel-tufted back and one long bench cushion; three accent pillows.
- `sofa_05` (`assets/models/furniture/sofa_05.glb`): Low track arms with corduroy wales, channel back, three seat cushions on a walnut plinth.
- `sofa_06` (`assets/models/furniture/sofa_06.glb`): Rolled arms level with the back, button-tufted tan leather, turned dark feet.

## sofa_boho

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_boho.blend`.
- Contact sheet: [sofa_boho.jpg](asset_previews/sofa_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_boho_01` | Boho velvet sofa | 2.20 × 0.95 × 0.83 | 2852 | box | generated | ok | not run |
| `sofa_boho_02` | Floor lounge | 2.20 × 1.00 × 0.60 | 1328 | box | generated | ok | not run |
| `sofa_boho_03` | Boho sofa, emerald | 2.20 × 0.95 × 0.83 | 2852 | box | generated | ok | not run |

- `sofa_boho_01` (`assets/models/furniture/sofa_boho_01.glb`): Low terracotta velvet sofa piled with jewel pillows and a tasselled kilim throw.
- `sofa_boho_02` (`assets/models/furniture/sofa_boho_02.glb`): Floor mattress lounge with a bolster and jewel cushions.
- `sofa_boho_03` (`assets/models/furniture/sofa_boho_03.glb`): The velvet sofa in emerald.

## sofa_classic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_classic.blend`.
- Contact sheet: [sofa_classic.jpg](asset_previews/sofa_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_classic_01` | Chesterfield sofa | 2.24 × 0.96 × 0.92 | 3728 | box | generated | ok | not run |
| `sofa_classic_02` | Camelback settee | 1.93 × 0.86 × 0.96 | 2524 | box | generated | ok | not run |
| `sofa_classic_03` | Chesterfield, green | 2.24 × 0.96 × 0.92 | 3728 | box | generated | ok | not run |

- `sofa_classic_01` (`assets/models/furniture/sofa_classic_01.glb`): Burgundy Chesterfield with rolled arms, a buttoned back and damask pillows.
- `sofa_classic_02` (`assets/models/furniture/sofa_classic_02.glb`): Deco green camelback settee on turned legs.
- `sofa_classic_03` (`assets/models/furniture/sofa_classic_03.glb`): The Chesterfield in deep green.

## sofa_industrial

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_industrial.blend`.
- Contact sheet: [sofa_industrial.jpg](asset_previews/sofa_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_industrial_01` | Industrial leather sofa | 2.10 × 0.93 × 0.90 | 3496 | box | generated | ok | not run |
| `sofa_industrial_02` | Sled base sofa | 2.10 × 0.91 × 0.89 | 2108 | box | generated | ok | not run |
| `sofa_industrial_03` | Industrial sofa, inverted | 2.10 × 0.93 × 0.90 | 3496 | box | generated | ok | not run |

- `sofa_industrial_01` (`assets/models/furniture/sofa_industrial_01.glb`): Cognac leather sofa with a channel back on a black steel frame.
- `sofa_industrial_02` (`assets/models/furniture/sofa_industrial_02.glb`): Grey canvas sofa on a black steel sled with a cognac cushion.
- `sofa_industrial_03` (`assets/models/furniture/sofa_industrial_03.glb`): The sofa with a cognac body and charcoal cushions.

## sofa_luxury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_luxury.blend`.
- Contact sheet: [sofa_luxury.jpg](asset_previews/sofa_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_luxury_01` | Curved velvet sofa | 2.26 × 1.04 × 0.91 | 2264 | box | generated | ok | not run |
| `sofa_luxury_02` | Boucle cloud sofa | 2.70 × 1.05 × 0.96 | 1892 | box | generated | ok | not run |
| `sofa_luxury_03` | Curved sofa, navy | 2.26 × 1.04 × 0.91 | 2264 | box | generated | ok | not run |

- `sofa_luxury_01` (`assets/models/furniture/sofa_luxury_01.glb`): Curved emerald velvet sofa with a channel-tufted back on a gold plinth.
- `sofa_luxury_02` (`assets/models/furniture/sofa_luxury_02.glb`): Deep boucle cloud sofa with an emerald pillow.
- `sofa_luxury_03` (`assets/models/furniture/sofa_luxury_03.glb`): The curved channel sofa in navy velvet.

## sofa_midcentury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_midcentury.blend`.
- Contact sheet: [sofa_midcentury.jpg](asset_previews/sofa_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_midcentury_01` | Mid-century sofa | 2.12 × 0.88 × 0.90 | 2044 | box | generated | ok | not run |
| `sofa_midcentury_02` | Channel back sofa | 2.30 × 0.86 × 0.85 | 3720 | box | generated | ok | not run |
| `sofa_midcentury_03` | Mid-century sofa, teal | 2.12 × 0.88 × 0.90 | 2044 | box | generated | ok | not run |

- `sofa_midcentury_01` (`assets/models/furniture/sofa_midcentury_01.glb`): Mustard sofa on a walnut frame with tapered legs, bolster arms and buttoned back.
- `sofa_midcentury_02` (`assets/models/furniture/sofa_midcentury_02.glb`): Long teal sofa with a channel back on splayed walnut legs.
- `sofa_midcentury_03` (`assets/models/furniture/sofa_midcentury_03.glb`): The sofa with teal and mustard swapped.

## sofa_minimal

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_minimal.blend`.
- Contact sheet: [sofa_minimal.jpg](asset_previews/sofa_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_minimal_01` | Minimal low sofa | 2.20 × 0.95 × 0.82 | 1248 | box | generated | ok | not run |
| `sofa_minimal_02` | Boucle track sofa | 2.00 × 0.96 × 0.70 | 1156 | box | generated | ok | not run |
| `sofa_minimal_03` | Minimal low sofa, charcoal | 2.20 × 0.95 × 0.82 | 1248 | box | generated | ok | not run |

- `sofa_minimal_01` (`assets/models/furniture/sofa_minimal_01.glb`): Low deep grey three-seater on a recessed black plinth, two plain cushions.
- `sofa_minimal_02` (`assets/models/furniture/sofa_minimal_02.glb`): Low boucle two-seater with track arms on a black plinth.
- `sofa_minimal_03` (`assets/models/furniture/sofa_minimal_03.glb`): The low sofa in charcoal felt.

## sofa_retro

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_retro.blend`.
- Contact sheet: [sofa_retro.jpg](asset_previews/sofa_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_retro_01` | 70s modular sofa | 2.14 × 0.95 × 0.86 | 2608 | box | generated | ok | not run |
| `sofa_retro_02` | 60s tuxedo sofa | 2.00 × 0.89 × 0.88 | 2320 | box | generated | ok | not run |
| `sofa_retro_03` | 70s modular sofa, mustard | 2.14 × 0.95 × 0.86 | 2608 | box | generated | ok | not run |

- `sofa_retro_01` (`assets/models/furniture/sofa_retro_01.glb`): Three chunky burnt-orange corduroy modules with rounded backs.
- `sofa_retro_02` (`assets/models/furniture/sofa_retro_02.glb`): Avocado tuxedo sofa on tapered walnut legs.
- `sofa_retro_03` (`assets/models/furniture/sofa_retro_03.glb`): The modular sofa in mustard corduroy.

## sofa_rustic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_rustic.blend`.
- Contact sheet: [sofa_rustic.jpg](asset_previews/sofa_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_rustic_01` | Farmhouse roll-arm sofa | 2.19 × 0.96 × 0.92 | 3268 | box | generated | ok | not run |
| `sofa_rustic_02` | Slipcover sofa | 2.14 × 0.96 × 0.84 | 2392 | box | generated | ok | not run |
| `sofa_rustic_03` | Rustic sofa, navy | 2.19 × 0.96 × 0.92 | 3268 | box | generated | ok | not run |

- `sofa_rustic_01` (`assets/models/furniture/sofa_rustic_01.glb`): Slipcovered linen roll-arm sofa on pine bun feet with plaid pillows and a throw.
- `sofa_rustic_02` (`assets/models/furniture/sofa_rustic_02.glb`): Linen slipcover sofa with roll arms and plaid pillows.
- `sofa_rustic_03` (`assets/models/furniture/sofa_rustic_03.glb`): The rustic sofa with navy accents.

## sofa_scandi

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_scandi.blend`.
- Contact sheet: [sofa_scandi.jpg](asset_previews/sofa_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_scandi_01` | Scandi linen sofa | 2.10 × 0.96 × 0.88 | 2428 | box | generated | ok | not run |
| `sofa_scandi_02` | Oak frame sofa | 2.00 × 0.86 × 0.80 | 1948 | box | generated | ok | not run |
| `sofa_scandi_03` | Scandi sofa, blue grey | 2.10 × 0.96 × 0.88 | 2428 | box | generated | ok | not run |

- `sofa_scandi_01` (`assets/models/furniture/sofa_scandi_01.glb`): Light linen three-seater on birch legs with sage and blue pillows and a sheepskin.
- `sofa_scandi_02` (`assets/models/furniture/sofa_scandi_02.glb`): Dusty blue two-seater in an oak frame with a sheepskin.
- `sofa_scandi_03` (`assets/models/furniture/sofa_scandi_03.glb`): The Scandinavian sofa in blue and grey.

## sofa_vintage

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/sofa_vintage.blend`.
- Contact sheet: [sofa_vintage.jpg](asset_previews/sofa_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sofa_vintage_01` | Camelback sofa | 2.04 × 0.94 × 0.87 | 4196 | box | generated | ok | not run |
| `sofa_vintage_02` | Channel-back deco sofa | 1.90 × 0.89 × 0.90 | 3780 | box | generated | ok | not run |
| `sofa_vintage_03` | Camelback sofa, blue | 2.04 × 0.94 × 0.87 | 4196 | box | generated | ok | not run |

- `sofa_vintage_01` (`assets/models/furniture/sofa_vintage_01.glb`): Faded rose camelback sofa with rolled arms and a pleated skirt.
- `sofa_vintage_02` (`assets/models/furniture/sofa_vintage_02.glb`): Mustard velvet channel-back sofa on a stepped black plinth.
- `sofa_vintage_03` (`assets/models/furniture/sofa_vintage_03.glb`): The camelback sofa in dusty blue.

## toilet

- Category `furniture`, priority P3, room: WC, ensuite.
- Replaces: toilet_wc, toilet.
- Blender source: `assets/blender/furniture/toilet.blend`.
- Contact sheet: [toilet.jpg](asset_previews/toilet.jpg)
- Note: Cistern or frame against the wall (+Y in Blender, -Z in Godot).

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `toilet_01` | Close-coupled toilet | 0.40 × 0.64 × 0.83 | 1240 | box | generated | ok | not run |
| `toilet_02` | Wall-hung toilet | 0.54 × 0.68 × 1.19 | 1760 | box | generated | ok | not run |

- `toilet_01` (`assets/models/furniture/toilet_01.glb`): White ceramic pedestal bowl with seat, closed lid and a rounded cistern with a chrome button.
- `toilet_02` (`assets/models/furniture/toilet_02.glb`): Wall-hung bowl on a boxed-in frame with a brass flush plate, travertine ledge and a small plant.

## toy_chest

- Category `furniture`, priority P4, room: kids room.
- Replaces: (new).
- Blender source: `assets/blender/furniture/toy_chest.blend`.
- Contact sheet: [toy_chest.jpg](asset_previews/toy_chest.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `toy_chest_01` | Painted toy chest | 0.83 × 0.56 × 0.92 | 2168 | box | generated | ok | not run |

- `toy_chest_01` (`assets/models/furniture/toy_chest_01.glb`): Sage toy chest with the lid open, a teddy, a beach ball and blocks peeking out.

## tv_unit

- Category `furniture`, priority P1, room: living.
- Replaces: tv_unit.
- Blender source: `assets/blender/furniture/tv_unit.blend`.
- Contact sheet: [tv_unit.jpg](asset_previews/tv_unit.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_01` | Slatted oak media unit | 1.82 × 0.48 × 0.50 | 5868 | box | generated | ok | not run |
| `tv_unit_02` | Painted media unit | 1.82 × 0.50 × 0.50 | 1096 | box | generated | ok | not run |
| `tv_unit_03` | Walnut record bench | 1.82 × 0.45 × 0.45 | 740 | box | generated | ok | not run |
| `tv_unit_04` | Fluted white media unit | 1.80 × 0.48 × 0.50 | 3804 | box | generated | ok | not run |

- `tv_unit_01` (`assets/models/furniture/tv_unit_01.glb`): Three slatted oak doors on tapered legs.
- `tv_unit_02` (`assets/models/furniture/tv_unit_02.glb`): Cream painted doors with brass knobs, oak top and an open middle with books.
- `tv_unit_03` (`assets/models/furniture/tv_unit_03.glb`): Low walnut bench on black hairpin legs with cut-out drawers and a record rack.
- `tv_unit_04` (`assets/models/furniture/tv_unit_04.glb`): White lacquer unit on a recessed plinth with two fluted drawers and an open oak cubby with books and a vase.

## tv_unit_boho

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_boho.blend`.
- Contact sheet: [tv_unit_boho.jpg](asset_previews/tv_unit_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_boho_01` | Cane TV cabinet | 1.64 × 0.47 × 0.78 | 3916 | box | generated | ok | not run |
| `tv_unit_boho_02` | Arched teal cabinet | 1.53 × 0.50 × 0.69 | 1184 | box | generated | ok | not run |
| `tv_unit_boho_03` | Arched cabinet, plum | 1.53 × 0.50 × 0.69 | 1184 | box | generated | ok | not run |

- `tv_unit_boho_01` (`assets/models/furniture/tv_unit_boho_01.glb`): Teak cabinet with cane-webbed doors, a trailing pothos and candles.
- `tv_unit_boho_02` (`assets/models/furniture/tv_unit_boho_02.glb`): Teal cabinet with mustard arch doors.
- `tv_unit_boho_03` (`assets/models/furniture/tv_unit_boho_03.glb`): Plum cabinet with terracotta arches.

## tv_unit_classic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_classic.blend`.
- Contact sheet: [tv_unit_classic.jpg](asset_previews/tv_unit_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_classic_01` | Panelled low cabinet | 1.64 × 0.53 × 1.06 | 4268 | box | generated | ok | not run |
| `tv_unit_classic_02` | Painted gilt cabinet | 1.54 × 0.53 × 0.77 | 2608 | box | generated | ok | not run |
| `tv_unit_classic_03` | Panelled cabinet, walnut | 1.64 × 0.53 × 1.06 | 4268 | box | generated | ok | not run |

- `tv_unit_classic_01` (`assets/models/furniture/tv_unit_classic_01.glb`): Mahogany cabinet with raised-panel doors, drawers and candlesticks.
- `tv_unit_classic_02` (`assets/models/furniture/tv_unit_classic_02.glb`): Cream cabinet with gilt lines.
- `tv_unit_classic_03` (`assets/models/furniture/tv_unit_classic_03.glb`): The panelled cabinet in walnut.

## tv_unit_industrial

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_industrial.blend`.
- Contact sheet: [tv_unit_industrial.jpg](asset_previews/tv_unit_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_industrial_01` | Steel and wood TV console | 1.80 × 0.47 × 0.80 | 1168 | box | generated | ok | not run |
| `tv_unit_industrial_02` | Hairpin crate console | 1.70 × 0.45 × 0.62 | 536 | box | generated | ok | not run |
| `tv_unit_industrial_03` | Industrial TV unit, light oak | 1.80 × 0.47 × 0.80 | 1168 | box | generated | ok | not run |

- `tv_unit_industrial_01` (`assets/models/furniture/tv_unit_industrial_01.glb`): Reclaimed wood console with wire-mesh doors on a black steel frame.
- `tv_unit_industrial_02` (`assets/models/furniture/tv_unit_industrial_02.glb`): Reclaimed console with hairpin legs and crates.
- `tv_unit_industrial_03` (`assets/models/furniture/tv_unit_industrial_03.glb`): The TV unit in light oak.

## tv_unit_luxury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_luxury.blend`.
- Contact sheet: [tv_unit_luxury.jpg](asset_previews/tv_unit_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_luxury_01` | Fluted media console | 1.92 × 0.51 × 0.90 | 2260 | box | generated | ok | not run |
| `tv_unit_luxury_02` | Glass front console | 1.82 × 0.50 × 0.50 | 816 | box | generated | ok | not run |
| `tv_unit_luxury_03` | Fluted console, navy | 1.92 × 0.51 × 0.90 | 2260 | box | generated | ok | not run |

- `tv_unit_luxury_01` (`assets/models/furniture/tv_unit_luxury_01.glb`): Fluted walnut console with a marble top on a gold plinth.
- `tv_unit_luxury_02` (`assets/models/furniture/tv_unit_luxury_02.glb`): Navy console with smoked glass doors and a marble top.
- `tv_unit_luxury_03` (`assets/models/furniture/tv_unit_luxury_03.glb`): The fluted console lacquered navy.

## tv_unit_midcentury

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_midcentury.blend`.
- Contact sheet: [tv_unit_midcentury.jpg](asset_previews/tv_unit_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_midcentury_01` | Walnut credenza | 1.90 × 0.47 × 0.92 | 992 | box | generated | ok | not run |
| `tv_unit_midcentury_02` | Ribbed media unit | 1.82 × 0.48 × 0.55 | 4248 | box | generated | ok | not run |
| `tv_unit_midcentury_03` | Mid-century TV unit, mustard | 1.90 × 0.47 × 0.92 | 992 | box | generated | ok | not run |

- `tv_unit_midcentury_01` (`assets/models/furniture/tv_unit_midcentury_01.glb`): Long walnut credenza with teal sliding doors, a slatted centre and a record player.
- `tv_unit_midcentury_02` (`assets/models/furniture/tv_unit_midcentury_02.glb`): Low walnut unit with ribbed doors.
- `tv_unit_midcentury_03` (`assets/models/furniture/tv_unit_midcentury_03.glb`): The TV unit with mustard doors.

## tv_unit_minimal

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_minimal.blend`.
- Contact sheet: [tv_unit_minimal.jpg](asset_previews/tv_unit_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_minimal_01` | Minimal low TV board | 1.80 × 0.42 × 0.42 | 336 | box | generated | ok | not run |
| `tv_unit_minimal_02` | White open-bay TV board | 2.02 × 0.43 × 0.40 | 564 | box | generated | ok | not run |
| `tv_unit_minimal_03` | Ash open-bay TV board | 2.02 × 0.43 × 0.40 | 564 | box | generated | ok | not run |

- `tv_unit_minimal_01` (`assets/models/furniture/tv_unit_minimal_01.glb`): Long white low board with handleless drawers and an open grey centre.
- `tv_unit_minimal_02` (`assets/models/furniture/tv_unit_minimal_02.glb`): Long white board with an open centre bay.
- `tv_unit_minimal_03` (`assets/models/furniture/tv_unit_minimal_03.glb`): Long ash board with an open centre bay.

## tv_unit_retro

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_retro.blend`.
- Contact sheet: [tv_unit_retro.jpg](asset_previews/tv_unit_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_retro_01` | 70s TV cabinet | 1.40 × 0.67 × 1.29 | 908 | box | generated | ok | not run |
| `tv_unit_retro_02` | 90s TV stand | 1.20 × 0.80 × 1.10 | 1444 | box | generated | ok | not run |
| `tv_unit_retro_03` | 70s TV cabinet, avocado | 1.40 × 0.67 × 1.29 | 908 | box | generated | ok | not run |

- `tv_unit_retro_01` (`assets/models/furniture/tv_unit_retro_01.glb`): Walnut cabinet with orange doors, a CRT set with rabbit ears and a VCR.
- `tv_unit_retro_02` (`assets/models/furniture/tv_unit_retro_02.glb`): Black stand with a wide CRT, a console, a VCR and tapes.
- `tv_unit_retro_03` (`assets/models/furniture/tv_unit_retro_03.glb`): The TV cabinet with avocado doors.

## tv_unit_rustic

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_rustic.blend`.
- Contact sheet: [tv_unit_rustic.jpg](asset_previews/tv_unit_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_rustic_01` | Farmhouse console | 1.74 × 0.54 × 0.94 | 724 | box | generated | ok | not run |
| `tv_unit_rustic_02` | Barn door console | 1.60 × 0.49 × 0.70 | 212 | box | generated | ok | not run |
| `tv_unit_rustic_03` | Barn door console, navy | 1.60 × 0.49 × 0.70 | 212 | box | generated | ok | not run |

- `tv_unit_rustic_01` (`assets/models/furniture/tv_unit_rustic_01.glb`): Chalk white console with X barn doors, baskets and a pine top.
- `tv_unit_rustic_02` (`assets/models/furniture/tv_unit_rustic_02.glb`): Pine console with white barn doors on a rail.
- `tv_unit_rustic_03` (`assets/models/furniture/tv_unit_rustic_03.glb`): Pine console with navy barn doors.

## tv_unit_scandi

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_scandi.blend`.
- Contact sheet: [tv_unit_scandi.jpg](asset_previews/tv_unit_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_scandi_01` | Scandi slatted TV unit | 1.62 × 0.45 × 0.79 | 3808 | box | generated | ok | not run |
| `tv_unit_scandi_02` | Slatted TV unit | 1.62 × 0.43 × 0.55 | 3624 | box | generated | ok | not run |
| `tv_unit_scandi_03` | Slatted TV unit, blue | 1.62 × 0.43 × 0.55 | 3624 | box | generated | ok | not run |

- `tv_unit_scandi_01` (`assets/models/furniture/tv_unit_scandi_01.glb`): Birch TV unit with slatted doors and an open middle shelf.
- `tv_unit_scandi_02` (`assets/models/furniture/tv_unit_scandi_02.glb`): White unit on oak legs with slatted oak doors.
- `tv_unit_scandi_03` (`assets/models/furniture/tv_unit_scandi_03.glb`): Dusty blue unit with slatted oak doors.

## tv_unit_vintage

- Category `furniture`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/tv_unit_vintage.blend`.
- Contact sheet: [tv_unit_vintage.jpg](asset_previews/tv_unit_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `tv_unit_vintage_01` | Radiogram console | 1.52 × 0.49 × 0.96 | 1324 | box | generated | ok | not run |
| `tv_unit_vintage_02` | Painted low cabinet | 1.52 × 0.51 × 0.99 | 2748 | box | generated | ok | not run |
| `tv_unit_vintage_03` | Radiogram, limed oak | 1.52 × 0.49 × 0.96 | 1324 | box | generated | ok | not run |

- `tv_unit_vintage_01` (`assets/models/furniture/tv_unit_vintage_01.glb`): Rounded walnut console with chrome bands and a cathedral radio.
- `tv_unit_vintage_02` (`assets/models/furniture/tv_unit_vintage_02.glb`): Chalk-white cabinet with glass knobs and a vase of roses.
- `tv_unit_vintage_03` (`assets/models/furniture/tv_unit_vintage_03.glb`): The radiogram in pale limed oak.

## vanity

- Category `furniture`, priority P2, room: ensuite, WC.
- Replaces: vanity, sink_wc.
- Blender source: `assets/blender/furniture/vanity.blend`.
- Contact sheet: [vanity.jpg](asset_previews/vanity.jpg)
- Anchors: counter_height 0.85 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `vanity_01` | Oak drawer vanity | 1.22 × 0.55 × 1.12 | 1246 | box | generated | ok | not run |
| `vanity_02` | Sage door vanity | 1.22 × 0.55 × 1.12 | 960 | box | generated | ok | not run |
| `vanity_03` | Walnut washstand | 1.26 × 0.50 × 1.12 | 1294 | box | generated | ok | not run |
| `vanity_04` | Fluted oak vanity | 1.22 × 0.54 × 1.12 | 1586 | box | generated | ok | not run |

- `vanity_01` (`assets/models/furniture/vanity_01.glb`): Four drawers, white top, round vessel basin and chrome tap.
- `vanity_02` (`assets/models/furniture/vanity_02.glb`): Painted sage doors, stone top with a rectangular basin.
- `vanity_03` (`assets/models/furniture/vanity_03.glb`): Open walnut stand with baskets, towel bar and a vessel basin.
- `vanity_04` (`assets/models/furniture/vanity_04.glb`): Fluted oak base with brass bar pulls, travertine top, white vessel basin, a soap jar and a folded towel.

## wardrobe

- Category `furniture`, priority P2, room: bedrooms.
- Replaces: wardrobe_master (as two units), wardrobe_girl, wardrobe_boy.
- Blender source: `assets/blender/furniture/wardrobe.blend`.
- Contact sheet: [wardrobe.jpg](asset_previews/wardrobe.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_01` | Oak wardrobe | 1.02 × 0.64 × 2.10 | 1188 | box | generated | ok | not run |
| `wardrobe_02` | Painted armoire | 1.05 × 0.65 × 2.11 | 1632 | box | generated | ok | not run |
| `wardrobe_03` | Open walnut wardrobe | 1.00 × 0.59 × 2.10 | 1108 | box | generated | ok | not run |
| `wardrobe_04` | Oak rattan wardrobe | 1.04 × 0.66 × 2.10 | 1096 | box | generated | ok | not run |

- `wardrobe_01` (`assets/models/furniture/wardrobe_01.glb`): Two doors over two drawers, leather pulls, recessed plinth.
- `wardrobe_02` (`assets/models/furniture/wardrobe_02.glb`): Cream doors with blush panels, brass knobs, arched cornice and bun feet.
- `wardrobe_03` (`assets/models/furniture/wardrobe_03.glb`): Open front with a brass rail of hanging clothes, top shelf boxes and a drawer base.
- `wardrobe_04` (`assets/models/furniture/wardrobe_04.glb`): Oak wardrobe with woven rattan door panels, a cornice, tapered legs and brass bar pulls.

## wardrobe_boho

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_boho.blend`.
- Contact sheet: [wardrobe_boho.jpg](asset_previews/wardrobe_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_boho_01` | Cane wardrobe | 1.15 × 0.64 × 1.95 | 2992 | box | generated | ok | not run |
| `wardrobe_boho_02` | Mustard arch armoire | 1.25 × 0.64 × 2.04 | 1064 | box | generated | ok | not run |
| `wardrobe_boho_03` | Arch armoire, teal | 1.25 × 0.64 × 2.04 | 1064 | box | generated | ok | not run |

- `wardrobe_boho_01` (`assets/models/furniture/wardrobe_boho_01.glb`): Teak wardrobe with cane-webbed doors on turned legs.
- `wardrobe_boho_02` (`assets/models/furniture/wardrobe_boho_02.glb`): Mustard armoire with teal arch panels.
- `wardrobe_boho_03` (`assets/models/furniture/wardrobe_boho_03.glb`): Teal armoire with mustard arches.

## wardrobe_classic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_classic.blend`.
- Contact sheet: [wardrobe_classic.jpg](asset_previews/wardrobe_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_classic_01` | Mahogany armoire | 1.34 × 0.65 × 2.03 | 3796 | box | generated | ok | not run |
| `wardrobe_classic_02` | Painted arched armoire | 1.31 × 0.65 × 2.04 | 1900 | box | generated | ok | not run |
| `wardrobe_classic_03` | Armoire, walnut | 1.34 × 0.65 × 2.03 | 3796 | box | generated | ok | not run |

- `wardrobe_classic_01` (`assets/models/furniture/wardrobe_classic_01.glb`): Armoire with a cornice, raised-panel doors and drawers on bun feet.
- `wardrobe_classic_02` (`assets/models/furniture/wardrobe_classic_02.glb`): Cream armoire with gilt trim and an arched top.
- `wardrobe_classic_03` (`assets/models/furniture/wardrobe_classic_03.glb`): The armoire in walnut.

## wardrobe_industrial

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_industrial.blend`.
- Contact sheet: [wardrobe_industrial.jpg](asset_previews/wardrobe_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_industrial_01` | Locker wardrobe | 1.10 × 0.53 × 1.90 | 1164 | box | generated | ok | not run |
| `wardrobe_industrial_02` | Open clothes rail | 1.26 × 0.50 × 1.81 | 1356 | box | generated | ok | not run |
| `wardrobe_industrial_03` | Locker wardrobe, navy | 1.10 × 0.53 × 1.90 | 1164 | box | generated | ok | not run |

- `wardrobe_industrial_01` (`assets/models/furniture/wardrobe_industrial_01.glb`): Three-door steel locker wardrobe with vents and number plates.
- `wardrobe_industrial_02` (`assets/models/furniture/wardrobe_industrial_02.glb`): Pipe clothes rail with a reclaimed base and crates.
- `wardrobe_industrial_03` (`assets/models/furniture/wardrobe_industrial_03.glb`): The locker wardrobe in navy.

## wardrobe_luxury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_luxury.blend`.
- Contact sheet: [wardrobe_luxury.jpg](asset_previews/wardrobe_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_luxury_01` | Smoked glass wardrobe | 1.32 × 0.69 × 2.10 | 892 | box | generated | ok | not run |
| `wardrobe_luxury_02` | Mirrored wardrobe | 1.40 × 0.66 × 2.15 | 200 | box | generated | ok | not run |
| `wardrobe_luxury_03` | Glass wardrobe, navy | 1.32 × 0.69 × 2.10 | 892 | box | generated | ok | not run |

- `wardrobe_luxury_01` (`assets/models/furniture/wardrobe_luxury_01.glb`): Walnut wardrobe with gold-framed smoked glass doors.
- `wardrobe_luxury_02` (`assets/models/furniture/wardrobe_luxury_02.glb`): Walnut wardrobe with two mirror doors.
- `wardrobe_luxury_03` (`assets/models/furniture/wardrobe_luxury_03.glb`): The glass door wardrobe in navy.

## wardrobe_midcentury

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_midcentury.blend`.
- Contact sheet: [wardrobe_midcentury.jpg](asset_previews/wardrobe_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_midcentury_01` | Walnut wardrobe | 1.22 × 0.63 × 1.95 | 668 | box | generated | ok | not run |
| `wardrobe_midcentury_02` | Teal door wardrobe | 1.22 × 0.65 × 1.96 | 960 | box | generated | ok | not run |
| `wardrobe_midcentury_03` | Wardrobe, mustard doors | 1.22 × 0.65 × 1.96 | 960 | box | generated | ok | not run |

- `wardrobe_midcentury_01` (`assets/models/furniture/wardrobe_midcentury_01.glb`): Walnut two-door wardrobe with brass bar pulls on tapered legs.
- `wardrobe_midcentury_02` (`assets/models/furniture/wardrobe_midcentury_02.glb`): Walnut wardrobe with teal doors.
- `wardrobe_midcentury_03` (`assets/models/furniture/wardrobe_midcentury_03.glb`): Walnut wardrobe with mustard doors.

## wardrobe_minimal

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_minimal.blend`.
- Contact sheet: [wardrobe_minimal.jpg](asset_previews/wardrobe_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_minimal_01` | Minimal wardrobe | 1.50 × 0.62 × 2.20 | 192 | box | generated | ok | not run |
| `wardrobe_minimal_02` | Ash sliding wardrobe | 1.60 × 0.67 × 2.20 | 156 | box | generated | ok | not run |
| `wardrobe_minimal_03` | Minimal wardrobe, grey | 1.50 × 0.62 × 2.20 | 192 | box | generated | ok | not run |

- `wardrobe_minimal_01` (`assets/models/furniture/wardrobe_minimal_01.glb`): Tall white three-door handleless wardrobe.
- `wardrobe_minimal_02` (`assets/models/furniture/wardrobe_minimal_02.glb`): Two ash sliding doors in a white carcass.
- `wardrobe_minimal_03` (`assets/models/furniture/wardrobe_minimal_03.glb`): The handleless wardrobe in warm grey.

## wardrobe_retro

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_retro.blend`.
- Contact sheet: [wardrobe_retro.jpg](asset_previews/wardrobe_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_retro_01` | 90s pastel wardrobe | 1.20 × 0.62 × 1.95 | 260 | box | generated | ok | not run |
| `wardrobe_retro_02` | 70s panel wardrobe | 1.32 × 0.64 × 1.95 | 708 | box | generated | ok | not run |
| `wardrobe_retro_03` | 90s wardrobe, teal | 1.20 × 0.62 × 1.95 | 260 | box | generated | ok | not run |

- `wardrobe_retro_01` (`assets/models/furniture/wardrobe_retro_01.glb`): White laminate wardrobe with mint and pink doors.
- `wardrobe_retro_02` (`assets/models/furniture/wardrobe_retro_02.glb`): Walnut wardrobe with orange panels and round pulls.
- `wardrobe_retro_03` (`assets/models/furniture/wardrobe_retro_03.glb`): The laminate wardrobe with teal and yellow doors.

## wardrobe_rustic

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_rustic.blend`.
- Contact sheet: [wardrobe_rustic.jpg](asset_previews/wardrobe_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_rustic_01` | Farmhouse armoire | 1.30 × 0.67 × 2.05 | 1016 | box | generated | ok | not run |
| `wardrobe_rustic_02` | Batten armoire | 1.26 × 0.65 × 2.01 | 372 | box | generated | ok | not run |
| `wardrobe_rustic_03` | Rustic wardrobe, sage | 1.30 × 0.67 × 2.05 | 1016 | box | generated | ok | not run |

- `wardrobe_rustic_01` (`assets/models/furniture/wardrobe_rustic_01.glb`): Chalk white armoire with a crown and raised panel doors.
- `wardrobe_rustic_02` (`assets/models/furniture/wardrobe_rustic_02.glb`): Pine armoire with board-and-batten doors.
- `wardrobe_rustic_03` (`assets/models/furniture/wardrobe_rustic_03.glb`): The wardrobe painted sage.

## wardrobe_scandi

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_scandi.blend`.
- Contact sheet: [wardrobe_scandi.jpg](asset_previews/wardrobe_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_scandi_01` | Scandi wardrobe | 1.22 × 0.63 × 2.00 | 832 | box | generated | ok | not run |
| `wardrobe_scandi_02` | Birch knob wardrobe | 1.22 × 0.65 × 2.00 | 1304 | box | generated | ok | not run |
| `wardrobe_scandi_03` | Scandi wardrobe, sage | 1.22 × 0.63 × 2.00 | 832 | box | generated | ok | not run |

- `wardrobe_scandi_01` (`assets/models/furniture/wardrobe_scandi_01.glb`): White two-door wardrobe on birch legs with birch knobs.
- `wardrobe_scandi_02` (`assets/models/furniture/wardrobe_scandi_02.glb`): Birch wardrobe with round pulls and base drawers.
- `wardrobe_scandi_03` (`assets/models/furniture/wardrobe_scandi_03.glb`): The wardrobe with sage fronts.

## wardrobe_vintage

- Category `furniture`, priority P3, room: bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/furniture/wardrobe_vintage.blend`.
- Contact sheet: [wardrobe_vintage.jpg](asset_previews/wardrobe_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wardrobe_vintage_01` | Deco wardrobe | 1.42 × 0.63 × 1.95 | 1272 | box | generated | ok | not run |
| `wardrobe_vintage_02` | Painted mirror armoire | 1.36 × 0.64 × 2.03 | 1416 | box | generated | ok | not run |
| `wardrobe_vintage_03` | Deco wardrobe, limed oak | 1.42 × 0.63 × 1.95 | 1272 | box | generated | ok | not run |

- `wardrobe_vintage_01` (`assets/models/furniture/wardrobe_vintage_01.glb`): Rounded walnut wardrobe with chrome bars and a round mirror.
- `wardrobe_vintage_02` (`assets/models/furniture/wardrobe_vintage_02.glb`): Chalk-white armoire with a mirror door and a carved crest.
- `wardrobe_vintage_03` (`assets/models/furniture/wardrobe_vintage_03.glb`): The deco wardrobe in pale limed oak.

## wc_basin

- Category `furniture`, priority P1, room: wc.
- Replaces: sink_wc.
- Blender source: `assets/blender/furniture/wc_basin.blend`.
- Contact sheet: [wc_basin.jpg](asset_previews/wc_basin.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wc_basin_01` | Pedestal basin | 0.55 × 0.40 × 0.92 | 378 | box | generated | ok | not run |
| `wc_basin_02` | Bowl on an oak shelf | 0.55 × 0.43 × 0.85 | 686 | box | generated | ok | not run |
| `wc_basin_03` | Marble basin stand | 0.55 × 0.42 × 0.88 | 496 | box | generated | ok | not run |

- `wc_basin_01` (`assets/models/furniture/wc_basin_01.glb`): Classic white pedestal basin with a chrome tap.
- `wc_basin_02` (`assets/models/furniture/wc_basin_02.glb`): Glazed bowl on a floating oak shelf with a towel.
- `wc_basin_03` (`assets/models/furniture/wc_basin_03.glb`): Marble top on black legs with a basket below.

## coffee_machine

- Category `appliances`, priority P3, room: kitchen.
- Replaces: (new).
- Blender source: `assets/blender/appliances/coffee_machine.blend`.
- Contact sheet: [coffee_machine.jpg](asset_previews/coffee_machine.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `coffee_machine_01` | Cream espresso machine | 0.30 × 0.35 × 0.35 | 1450 | box | generated | ok | not run |
| `coffee_machine_02` | Pour-over set | 0.47 × 0.22 × 0.20 | 948 | box | generated | ok | not run |

- `coffee_machine_01` (`assets/models/appliances/coffee_machine_01.glb`): Cream espresso machine with chrome tray, gauge, steam wand, portafilter and two cups.
- `coffee_machine_02` (`assets/models/appliances/coffee_machine_02.glb`): Copper gooseneck kettle, glass carafe with a ceramic dripper and a coffee jar on a tray.

## kettle

- Category `appliances`, priority P4, room: kitchen.
- Replaces: (new).
- Blender source: `assets/blender/appliances/kettle.blend`.
- Contact sheet: [kettle.jpg](asset_previews/kettle.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `kettle_01` | Retro mint kettle | 0.31 × 0.23 × 0.26 | 990 | cylinder | generated | ok | not run |

- `kettle_01` (`assets/models/appliances/kettle_01.glb`): Plump mint kettle with a chrome band, curved spout and black handle on its base.

## refrigerator

- Category `appliances`, priority P1, room: kitchen.
- Replaces: fridge.
- Blender source: `assets/blender/appliances/refrigerator.blend`.
- Contact sheet: [refrigerator.jpg](asset_previews/refrigerator.jpg)
- Note: The live fridge carries PhotoPlacementSurface magnet doors (villa.fridge.door.left/right). A swap must keep those surfaces; the doors here sit at the same front plane (y = -0.325).

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `refrigerator_01` | Stainless French-door fridge | 1.26 × 0.70 × 2.05 | 732 | box | generated | ok | not run |
| `refrigerator_02` | Mint retro fridge pair | 1.25 × 0.71 × 2.00 | 1584 | box | generated | ok | not run |
| `refrigerator_03` | Warm white side-by-side | 1.26 × 0.70 × 2.05 | 780 | box | generated | ok | not run |
| `refrigerator_04` | Oak-panel integrated fridge | 1.26 × 0.67 × 2.05 | 1008 | box | generated | ok | not run |

- `refrigerator_01` (`assets/models/appliances/refrigerator_01.glb`): Two upper doors over a wide freezer drawer, chrome bar handles and a small display.
- `refrigerator_02` (`assets/models/appliances/refrigerator_02.glb`): Two rounded mint units with chrome lever handles, trim strips, badges and short legs.
- `refrigerator_03` (`assets/models/appliances/refrigerator_03.glb`): Tall full-height doors, long stainless bars and a water dispenser niche.
- `refrigerator_04` (`assets/models/appliances/refrigerator_04.glb`): Fridge hidden behind oak cabinet doors with leather pulls and a top cupboard, front plane at y = -0.325.

## speaker

- Category `appliances`, priority P3, room: garden.
- Replaces: Speaker.
- Blender source: `assets/blender/appliances/speaker.blend`.
- Contact sheet: [speaker.jpg](asset_previews/speaker.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `speaker_01` | Walnut speaker | 0.30 × 0.29 × 0.64 | 120 | box | generated | ok | not run |
| `speaker_02` | Cream retro speaker | 0.30 × 0.30 × 0.64 | 388 | box | generated | ok | not run |
| `speaker_03` | Black and oak tower | 0.30 × 0.30 × 0.64 | 660 | box | generated | ok | not run |

- `speaker_01` (`assets/models/appliances/speaker_01.glb`): Walnut box with a grey fabric front.
- `speaker_02` (`assets/models/appliances/speaker_02.glb`): Cream speaker with two drivers on short legs.
- `speaker_03` (`assets/models/appliances/speaker_03.glb`): Black tower with oak sides and three drivers.

## stand_mixer

- Category `appliances`, priority P4, room: kitchen.
- Replaces: (new).
- Blender source: `assets/blender/appliances/stand_mixer.blend`.
- Contact sheet: [stand_mixer.jpg](asset_previews/stand_mixer.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `stand_mixer_01` | Mint stand mixer | 0.39 × 0.24 × 0.40 | 1158 | box | generated | ok | not run |

- `stand_mixer_01` (`assets/models/appliances/stand_mixer_01.glb`): Mint tilt-head stand mixer with a stainless bowl and a whisk.

## television

- Category `appliances`, priority P1, room: living.
- Replaces: A01_living_tv (villa_artworks 'tv' frame).
- Blender source: `assets/blender/appliances/television.blend`.
- Contact sheet: [television.jpg](asset_previews/television.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `television_01` | Slim wall TV | 1.45 × 0.07 × 0.84 | 240 | none | generated | ok | not run |
| `television_02` | TV on pedestal | 1.45 × 0.30 × 1.02 | 316 | none | generated | ok | not run |
| `television_03` | Picture-frame TV | 1.50 × 0.07 × 0.89 | 240 | none | generated | ok | not run |
| `television_04` | Walnut retro TV | 1.45 × 0.27 × 1.32 | 396 | none | generated | ok | not run |

- `television_01` (`assets/models/appliances/television_01.glb`): Thin black bezel and a wall bracket at the back.
- `television_02` (`assets/models/appliances/television_02.glb`): Charcoal set on a rounded pedestal foot for standing on a unit.
- `television_03` (`assets/models/appliances/television_03.glb`): Oak frame and cream mat so it reads as a picture when off.
- `television_04` (`assets/models/appliances/television_04.glb`): Flat screen in a rounded walnut case on four tapered legs with brass details.

## toaster

- Category `appliances`, priority P4, room: kitchen.
- Replaces: (new).
- Blender source: `assets/blender/appliances/toaster.blend`.
- Contact sheet: [toaster.jpg](asset_previews/toaster.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `toaster_01` | Retro toaster | 0.31 × 0.18 × 0.27 | 800 | box | generated | ok | not run |

- `toaster_01` (`assets/models/appliances/toaster_01.glb`): Two-slot cream toaster with a chrome band and two slices popped up.

## balloons

- Category `decor`, priority P2, room: living, garden.
- Replaces: (new: the birthday).
- Blender source: `assets/blender/decor/balloons.blend`.
- Contact sheet: [balloons.jpg](asset_previews/balloons.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `balloons_01` | Pastel balloon bundle | 0.69 × 0.64 × 1.79 | 2174 | none | generated | ok | not run |
| `balloons_02` | Heart and gold balloons | 0.74 × 0.60 × 1.75 | 1956 | none | generated | ok | not run |

- `balloons_01` (`assets/models/decor/balloons_01.glb`): Five pastel balloons on strings tied to a brass weight.
- `balloons_02` (`assets/models/decor/balloons_02.glb`): Rose heart balloons and gold round ones tied to a little gift box.

## bath_mat

- Category `decor`, priority P3, room: ensuite.
- Replaces: rug_bath.
- Blender source: `assets/blender/decor/bath_mat.blend`.
- Contact sheet: [bath_mat.jpg](asset_previews/bath_mat.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bath_mat_01` | Soft white bath mat | 0.70 × 1.10 × 0.02 | 100 | none | generated | ok | not run |
| `bath_mat_02` | Teak bath mat | 0.70 × 1.10 × 0.03 | 996 | none | generated | ok | not run |
| `bath_mat_03` | Blush pebble mat | 0.70 × 1.10 × 0.02 | 948 | none | generated | ok | not run |

- `bath_mat_01` (`assets/models/decor/bath_mat_01.glb`): Thick white mat with grey bands.
- `bath_mat_02` (`assets/models/decor/bath_mat_02.glb`): Slatted teak mat.
- `bath_mat_03` (`assets/models/decor/bath_mat_03.glb`): Rounded blush mat with pebble shapes.

## birthday_cake

- Category `decor`, priority P2, room: kitchen, dining table.
- Replaces: (new: the birthday).
- Blender source: `assets/blender/decor/birthday_cake.blend`.
- Contact sheet: [birthday_cake.jpg](asset_previews/birthday_cake.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `birthday_cake_01` | Two-tier drip cake | 0.34 × 0.34 × 0.38 | 3586 | cylinder | generated | ok | not run |
| `birthday_cake_02` | Chocolate heart cake | 0.34 × 0.34 × 0.28 | 1984 | cylinder | generated | ok | not run |

- `birthday_cake_01` (`assets/models/decor/birthday_cake_01.glb`): Cream two-tier cake with pink drips, berries and five lit candles on a brass stand.
- `birthday_cake_02` (`assets/models/decor/birthday_cake_02.glb`): Chocolate cake with cream swirls, sprinkles, a rose heart topper and three lit candles.

## book_stack

- Category `decor`, priority P3, room: coffee tables, shelves, desks.
- Replaces: (new).
- Blender source: `assets/blender/decor/book_stack.blend`.
- Contact sheet: [book_stack.jpg](asset_previews/book_stack.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `book_stack_01` | Books with brass orb | 0.34 × 0.26 × 0.20 | 708 | none | generated | ok | not run |
| `book_stack_02` | Books with fern | 0.33 × 0.28 × 0.22 | 700 | none | generated | ok | not run |
| `book_stack_03` | Books with hurricane | 0.30 × 0.24 × 0.24 | 640 | none | generated | ok | not run |
| `book_stack_04` | Books between bookends | 0.32 × 0.15 × 0.24 | 1260 | none | generated | ok | not run |
| `book_stack_05` | Magazines and glasses | 0.29 × 0.33 × 0.06 | 448 | none | generated | ok | not run |
| `book_stack_06` | Leaning books with bud vase | 0.30 × 0.22 × 0.32 | 634 | none | generated | ok | not run |

- `book_stack_01` (`assets/models/decor/book_stack_01.glb`): Three big books with a brass sphere on top.
- `book_stack_02` (`assets/models/decor/book_stack_02.glb`): Two books and a little potted fern.
- `book_stack_03` (`assets/models/decor/book_stack_03.glb`): Books under a glass hurricane with a pillar candle.
- `book_stack_04` (`assets/models/decor/book_stack_04.glb`): A row of books held by walnut bookends.
- `book_stack_05` (`assets/models/decor/book_stack_05.glb`): Fanned magazines, a book and reading glasses.
- `book_stack_06` (`assets/models/decor/book_stack_06.glb`): Leaning books beside a terracotta bud vase.

## bookend

- Category `decor`, priority P3, room: shelves, desks.
- Replaces: (new).
- Blender source: `assets/blender/decor/bookend.blend`.
- Contact sheet: [bookend.jpg](asset_previews/bookend.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bookend_01` | Marble half-moons | 0.36 × 0.12 × 0.16 | 112 | none | generated | ok | not run |
| `bookend_02` | Brass triangles | 0.36 × 0.12 × 0.16 | 56 | none | generated | ok | not run |
| `bookend_03` | Oak arches with books | 0.34 × 0.14 × 0.21 | 936 | none | generated | ok | not run |
| `bookend_04` | Concrete cubes | 0.36 × 0.10 × 0.19 | 488 | none | generated | ok | not run |

- `bookend_01` (`assets/models/decor/bookend_01.glb`): A pair of white marble half-moon bookends.
- `bookend_02` (`assets/models/decor/bookend_02.glb`): A pair of brass and black triangle bookends.
- `bookend_03` (`assets/models/decor/bookend_03.glb`): Oak arch bookends holding seven books.
- `bookend_04` (`assets/models/decor/bookend_04.glb`): Concrete cube bookends with a little cactus.

## bread_board

- Category `decor`, priority P4, room: kitchen.
- Replaces: (new).
- Blender source: `assets/blender/decor/bread_board.blend`.
- Contact sheet: [bread_board.jpg](asset_previews/bread_board.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bread_board_01` | Bread board | 0.52 × 0.26 × 0.12 | 1100 | box | generated | ok | not run |

- `bread_board_01` (`assets/models/decor/bread_board_01.glb`): Oak board with a scored sourdough loaf, two slices and a bread knife.

## candle_holder

- Category `decor`, priority P3, room: tables, mantels, shelves.
- Replaces: (new).
- Blender source: `assets/blender/decor/candle_holder.blend`.
- Contact sheet: [candle_holder.jpg](asset_previews/candle_holder.jpg)
- Note: Flames use the glowing fire_glow material; add a small OmniLight3D for real light.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `candle_holder_01` | Brass candlestick trio | 0.22 × 0.08 × 0.43 | 1152 | none | generated | ok | not run |
| `candle_holder_02` | Glass hurricane | 0.20 × 0.20 × 0.33 | 728 | none | generated | ok | not run |
| `candle_holder_03` | Ceramic chamberstick | 0.21 × 0.17 × 0.22 | 526 | none | generated | ok | not run |
| `candle_holder_04` | Tealight trio | 0.30 × 0.11 × 0.09 | 612 | none | generated | ok | not run |
| `candle_holder_05` | Iron candelabra | 0.36 × 0.16 × 0.45 | 1160 | none | generated | ok | not run |
| `candle_holder_06` | Oak pillar holders | 0.22 × 0.10 × 0.26 | 944 | none | generated | ok | not run |

- `candle_holder_01` (`assets/models/decor/candle_holder_01.glb`): Three turned brass candlesticks with cream tapers.
- `candle_holder_02` (`assets/models/decor/candle_holder_02.glb`): Glass hurricane on a wooden base with a pillar candle.
- `candle_holder_03` (`assets/models/decor/candle_holder_03.glb`): Glazed chamberstick with a finger loop and a taper.
- `candle_holder_04` (`assets/models/decor/candle_holder_04.glb`): Three smoked tealight glasses on a marble slab.
- `candle_holder_05` (`assets/models/decor/candle_holder_05.glb`): Black iron five-arm candelabra with tapers.
- `candle_holder_06` (`assets/models/decor/candle_holder_06.glb`): A pair of chunky turned oak holders with pillar candles.

## candles

- Category `decor`, priority P3, room: tables, shelves.
- Replaces: (new decor).
- Blender source: `assets/blender/decor/candles.blend`.
- Contact sheet: [candles.jpg](asset_previews/candles.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `candles_01` | Candle tray | 0.34 × 0.32 × 0.26 | 1320 | none | generated | ok | not run |
| `candles_02` | Brass candlesticks | 0.26 × 0.12 × 0.47 | 760 | none | generated | ok | not run |

- `candles_01` (`assets/models/decor/candles_01.glb`): Four lit pillar candles of different heights on an oak tray with pebbles and a leaf.
- `candles_02` (`assets/models/decor/candles_02.glb`): A pair of turned brass candlesticks with cream and blush tapers, both lit.

## ceiling_lamp

- Category `decor`, priority P1, room: every room.
- Replaces: LampShade_*.
- Blender source: `assets/blender/decor/ceiling_lamp.blend`.
- Contact sheet: [ceiling_lamp.jpg](asset_previews/ceiling_lamp.jpg)
- Note: Hangs from the ceiling: the top of the model is the ceiling plate.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `ceiling_lamp_01` | Black dome pendant | 0.48 × 0.48 × 0.75 | 368 | none | generated | ok | not run |
| `ceiling_lamp_02` | Opal globe pendant | 0.36 × 0.36 × 0.75 | 772 | none | generated | ok | not run |
| `ceiling_lamp_03` | Rattan drum pendant | 0.50 × 0.50 × 0.71 | 728 | none | generated | ok | not run |
| `ceiling_lamp_04` | Three brass bells | 0.48 × 0.48 × 0.43 | 722 | none | generated | ok | not run |
| `ceiling_lamp_05` | Pleated linen drum | 0.48 × 0.48 × 0.63 | 528 | none | generated | ok | not run |

- `ceiling_lamp_01` (`assets/models/decor/ceiling_lamp_01.glb`): Matte black metal dome.
- `ceiling_lamp_02` (`assets/models/decor/ceiling_lamp_02.glb`): Glowing glass globe on a brass rod.
- `ceiling_lamp_03` (`assets/models/decor/ceiling_lamp_03.glb`): Woven rattan drum.
- `ceiling_lamp_04` (`assets/models/decor/ceiling_lamp_04.glb`): Three small brass pendants on a round plate.
- `ceiling_lamp_05` (`assets/models/decor/ceiling_lamp_05.glb`): Pleated linen shade on a short cord.

## christmas_wreath

- Category `decor`, priority P3, room: front door.
- Replaces: (new seasonal).
- Blender source: `assets/blender/decor/christmas_wreath.blend`.
- Contact sheet: [christmas_wreath.jpg](asset_previews/christmas_wreath.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `christmas_wreath_01` | Fir wreath with a red bow | 0.61 × 0.15 × 0.72 | 3192 | none | generated | ok | not run |
| `christmas_wreath_02` | Sage and gold wreath | 0.56 × 0.15 × 0.59 | 3432 | none | generated | ok | not run |

- `christmas_wreath_01` (`assets/models/decor/christmas_wreath_01.glb`): Round fir wreath with red berries, pine cones and a red bow at the bottom.
- `christmas_wreath_02` (`assets/models/decor/christmas_wreath_02.glb`): Pale sage wreath with gold baubles, white berries and a cream bow on top.

## cloche

- Category `decor`, priority P3, room: shelves, tables.
- Replaces: (new).
- Blender source: `assets/blender/decor/cloche.blend`.
- Contact sheet: [cloche.jpg](asset_previews/cloche.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `cloche_01` | Succulent cloche | 0.22 × 0.22 × 0.26 | 1818 | none | generated | ok | not run |
| `cloche_02` | Geometric terrarium | 0.23 × 0.20 × 0.26 | 860 | none | generated | ok | not run |
| `cloche_03` | Bottle garden | 0.26 × 0.26 × 0.40 | 1108 | none | generated | ok | not run |
| `cloche_04` | Rose bell jar | 0.15 × 0.15 × 0.28 | 1242 | none | generated | ok | not run |

- `cloche_01` (`assets/models/decor/cloche_01.glb`): Glass dome on oak over a little succulent.
- `cloche_02` (`assets/models/decor/cloche_02.glb`): Brass hexagon terrarium with ferns and moss.
- `cloche_03` (`assets/models/decor/cloche_03.glb`): Round glass bottle garden with a cork stopper.
- `cloche_04` (`assets/models/decor/cloche_04.glb`): Bell jar over a single dried rose.

## cushion

- Category `decor`, priority P3, room: sofas, armchairs, beds.
- Replaces: (new).
- Blender source: `assets/blender/decor/cushion.blend`.
- Contact sheet: [cushion.jpg](asset_previews/cushion.jpg)
- Note: Standing upright; lean against a sofa back or bed headboard.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `cushion_01` | Piped linen cushion | 0.46 × 0.16 × 0.46 | 372 | none | generated | ok | not run |
| `cushion_02` | Buttoned velvet cushion | 0.45 × 0.18 × 0.45 | 388 | none | generated | ok | not run |
| `cushion_03` | Ticking stripe cushion | 0.45 × 0.15 × 0.45 | 272 | none | generated | ok | not run |
| `cushion_04` | Cable knit cushion | 0.45 × 0.17 × 0.45 | 700 | none | generated | ok | not run |
| `cushion_05` | Mustard lumbar cushion | 0.57 × 0.14 × 0.30 | 480 | none | generated | ok | not run |
| `cushion_06` | Round pleated cushion | 0.42 × 0.15 × 0.42 | 612 | none | generated | ok | not run |
| `cushion_07` | Kilim cushion | 0.46 × 0.15 × 0.47 | 628 | none | generated | ok | not run |
| `cushion_08` | Sheepskin cushion | 0.42 × 0.19 × 0.42 | 1844 | none | generated | ok | not run |

- `cushion_01` (`assets/models/decor/cushion_01.glb`): Natural linen square with sage piping.
- `cushion_02` (`assets/models/decor/cushion_02.glb`): Plump emerald velvet with a deep centre button.
- `cushion_03` (`assets/models/decor/cushion_03.glb`): Cream cotton with dusty blue stripes.
- `cushion_04` (`assets/models/decor/cushion_04.glb`): Chunky cream knit with raised cables.
- `cushion_05` (`assets/models/decor/cushion_05.glb`): Long mustard cushion with a terracotta band and tassels.
- `cushion_06` (`assets/models/decor/cushion_06.glb`): Blush velvet round with pleats to a button.
- `cushion_07` (`assets/models/decor/cushion_07.glb`): Terracotta weave with ochre and navy diamonds and corner tassels.
- `cushion_08` (`assets/models/decor/cushion_08.glb`): Fluffy cream sheepskin cushion.

## deco_basket

- Category `decor`, priority P3, room: living, bedrooms, bathroom.
- Replaces: (new).
- Blender source: `assets/blender/decor/deco_basket.blend`.
- Contact sheet: [deco_basket.jpg](asset_previews/deco_basket.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `deco_basket_01` | Seagrass belly basket | 0.41 × 0.41 × 0.31 | 2710 | cylinder | generated | ok | not run |
| `deco_basket_02` | Wire towel basket | 0.39 × 0.29 × 0.23 | 568 | cylinder | generated | ok | not run |
| `deco_basket_03` | Log basket with blanket | 0.40 × 0.40 × 0.52 | 2876 | cylinder | generated | ok | not run |
| `deco_basket_04` | Lidded rattan basket | 0.24 × 0.25 × 0.17 | 2044 | cylinder | generated | ok | not run |
| `deco_basket_05` | Striped rope basket | 0.36 × 0.36 × 0.27 | 2428 | cylinder | generated | ok | not run |

- `deco_basket_01` (`assets/models/decor/deco_basket_01.glb`): Round seagrass basket with rope handles.
- `deco_basket_02` (`assets/models/decor/deco_basket_02.glb`): Black wire basket of rolled towels.
- `deco_basket_03` (`assets/models/decor/deco_basket_03.glb`): Tall woven basket with a rust blanket.
- `deco_basket_04` (`assets/models/decor/deco_basket_04.glb`): Small rattan basket with a lid and leather tab.
- `deco_basket_05` (`assets/models/decor/deco_basket_05.glb`): Cotton rope basket with charcoal bands.

## deco_tray

- Category `decor`, priority P3, room: coffee tables, dressers, kitchen.
- Replaces: (new).
- Blender source: `assets/blender/decor/deco_tray.blend`.
- Contact sheet: [deco_tray.jpg](asset_previews/deco_tray.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `deco_tray_01` | Marble vanity tray | 0.33 × 0.19 × 0.15 | 1006 | none | generated | ok | not run |
| `deco_tray_02` | Rattan tray with mugs | 0.38 × 0.38 × 0.10 | 1228 | none | generated | ok | not run |
| `deco_tray_03` | Walnut tea tray | 0.47 × 0.31 × 0.16 | 922 | none | generated | ok | not run |
| `deco_tray_04` | Brass carafe tray | 0.35 × 0.35 × 0.21 | 770 | none | generated | ok | not run |
| `deco_tray_05` | Lacquer catch-all tray | 0.37 × 0.21 × 0.11 | 818 | none | generated | ok | not run |

- `deco_tray_01` (`assets/models/decor/deco_tray_01.glb`): White marble tray with perfume bottles and a dish.
- `deco_tray_02` (`assets/models/decor/deco_tray_02.glb`): Round rattan tray with two mugs.
- `deco_tray_03` (`assets/models/decor/deco_tray_03.glb`): Walnut serving tray with a blue teapot and cups.
- `deco_tray_04` (`assets/models/decor/deco_tray_04.glb`): Round brass tray with a glass carafe and two glasses.
- `deco_tray_05` (`assets/models/decor/deco_tray_05.glb`): Black tray with a candle, a small bowl and a remote.

## desk_decor

- Category `decor`, priority P3, room: study, desks.
- Replaces: (new).
- Blender source: `assets/blender/decor/desk_decor.blend`.
- Contact sheet: [desk_decor.jpg](asset_previews/desk_decor.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `desk_decor_01` | Desk globe | 0.26 × 0.24 × 0.35 | 1500 | none | generated | ok | not run |
| `desk_decor_02` | Hourglass | 0.10 × 0.10 × 0.20 | 932 | none | generated | ok | not run |
| `desk_decor_03` | Pen cup | 0.10 × 0.09 × 0.21 | 252 | none | generated | ok | not run |
| `desk_decor_04` | Letter rack | 0.22 × 0.12 × 0.14 | 480 | none | generated | ok | not run |
| `desk_decor_05` | Notebook and magnifier | 0.29 × 0.21 × 0.05 | 868 | none | generated | ok | not run |

- `desk_decor_01` (`assets/models/decor/desk_decor_01.glb`): Blue globe on a walnut stand with a brass meridian.
- `desk_decor_02` (`assets/models/decor/desk_decor_02.glb`): Glass hourglass in a walnut frame.
- `desk_decor_03` (`assets/models/decor/desk_decor_03.glb`): Terracotta cup of coloured pencils and a ruler.
- `desk_decor_04` (`assets/models/decor/desk_decor_04.glb`): Oak letter rack with envelopes and a postcard.
- `desk_decor_05` (`assets/models/decor/desk_decor_05.glb`): Leather notebook, brass magnifier and a glass paperweight.

## easel

- Category `decor`, priority P4, room: kids room.
- Replaces: (new).
- Blender source: `assets/blender/decor/easel.blend`.
- Contact sheet: [easel.jpg](asset_previews/easel.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `easel_01` | Drawing easel | 0.63 × 0.47 × 1.17 | 656 | box | generated | ok | not run |

- `easel_01` (`assets/models/decor/easel_01.glb`): Child's A-frame easel with a sun-and-house drawing, a crayon tray and a paper roll.

## floor_lamp

- Category `decor`, priority P2, room: living, study, master, girl, upper hall.
- Replaces: floorlamp_living, floorlamp_study, floorlamp_master, floorlamp_girl, floorlamp_uphall.
- Blender source: `assets/blender/decor/floor_lamp.blend`.
- Contact sheet: [floor_lamp.jpg](asset_previews/floor_lamp.jpg)
- Note: Shade insides use the emissive lamp_glow material; a real light still needs an OmniLight3D.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_01` | Tripod drum lamp | 0.40 × 0.42 × 1.58 | 568 | cylinder r 0.15 | generated | ok | not run |
| `floor_lamp_02` | Brass arc lamp | 0.34 × 0.83 × 1.46 | 866 | cylinder r 0.15 | generated | ok | not run |
| `floor_lamp_03` | Paper lantern lamp | 0.43 × 0.43 × 1.54 | 1380 | cylinder r 0.15 | generated | ok | not run |
| `floor_lamp_04` | Pleated column lamp | 0.48 × 0.48 × 1.54 | 928 | cylinder r 0.15 | generated | ok | not run |
| `floor_lamp_05` | Opal globe lamp | 0.32 × 0.32 × 1.60 | 860 | cylinder r 0.15 | generated | ok | not run |
| `floor_lamp_06` | Mushroom floor lamp | 0.60 × 0.60 × 1.60 | 618 | cylinder r 0.15 | generated | ok | not run |

- `floor_lamp_01` (`assets/models/decor/floor_lamp_01.glb`): Three oak legs and a linen drum shade.
- `floor_lamp_02` (`assets/models/decor/floor_lamp_02.glb`): Stone base, brass arc and a brass dome over a reading spot.
- `floor_lamp_03` (`assets/models/decor/floor_lamp_03.glb`): Round ribbed paper lantern on a slim black stand.
- `floor_lamp_04` (`assets/models/decor/floor_lamp_04.glb`): Turned wooden column and a blush pleated shade.
- `floor_lamp_05` (`assets/models/decor/floor_lamp_05.glb`): Glowing opal globe on a slim brass stem with a travertine base.
- `floor_lamp_06` (`assets/models/decor/floor_lamp_06.glb`): Flared blush column under a big pink dome that glows from below.

## floor_lamp_boho

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_boho.blend`.
- Contact sheet: [floor_lamp_boho.jpg](asset_previews/floor_lamp_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_boho_01` | Rattan ball lamp | 0.53 × 0.53 × 1.61 | 2720 | cylinder | generated | ok | not run |
| `floor_lamp_boho_02` | Tiered lantern lamp | 0.41 × 0.41 × 1.48 | 1948 | cylinder | generated | ok | not run |
| `floor_lamp_boho_03` | Ball lamp, dark wicker | 0.53 × 0.53 × 1.61 | 2720 | cylinder | generated | ok | not run |

- `floor_lamp_boho_01` (`assets/models/decor/floor_lamp_boho_01.glb`): Rattan floor lamp with a woven ball shade.
- `floor_lamp_boho_02` (`assets/models/decor/floor_lamp_boho_02.glb`): Paper and bamboo tiered lantern.
- `floor_lamp_boho_03` (`assets/models/decor/floor_lamp_boho_03.glb`): The ball lamp in dark wicker.

## floor_lamp_classic

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_classic.blend`.
- Contact sheet: [floor_lamp_classic.jpg](asset_previews/floor_lamp_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_classic_01` | Candlestick floor lamp | 0.48 × 0.48 × 1.56 | 906 | cylinder | generated | ok | not run |
| `floor_lamp_classic_02` | Swing arm lamp | 0.66 × 0.33 × 1.36 | 758 | cylinder | generated | ok | not run |
| `floor_lamp_classic_03` | Candlestick lamp, burgundy | 0.48 × 0.48 × 1.56 | 906 | cylinder | generated | ok | not run |

- `floor_lamp_classic_01` (`assets/models/decor/floor_lamp_classic_01.glb`): Brass candlestick floor lamp with a pleated shade.
- `floor_lamp_classic_02` (`assets/models/decor/floor_lamp_classic_02.glb`): Brass swing-arm reading lamp.
- `floor_lamp_classic_03` (`assets/models/decor/floor_lamp_classic_03.glb`): The candlestick lamp with a burgundy shade.

## floor_lamp_industrial

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_industrial.blend`.
- Contact sheet: [floor_lamp_industrial.jpg](asset_previews/floor_lamp_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_industrial_01` | Studio tripod lamp | 0.72 × 0.70 × 1.80 | 464 | cylinder | generated | ok | not run |
| `floor_lamp_industrial_02` | Surveyor tripod lamp | 0.55 × 0.63 × 1.66 | 240 | cylinder | generated | ok | not run |
| `floor_lamp_industrial_03` | Industrial floor lamp, raw steel | 0.72 × 0.70 × 1.80 | 464 | cylinder | generated | ok | not run |

- `floor_lamp_industrial_01` (`assets/models/decor/floor_lamp_industrial_01.glb`): Black tripod lamp with a steel spotlight drum.
- `floor_lamp_industrial_02` (`assets/models/decor/floor_lamp_industrial_02.glb`): Black tripod with a steel spotlight head.
- `floor_lamp_industrial_03` (`assets/models/decor/floor_lamp_industrial_03.glb`): The floor lamp in raw steel.

## floor_lamp_luxury

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_luxury.blend`.
- Contact sheet: [floor_lamp_luxury.jpg](asset_previews/floor_lamp_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_luxury_01` | Marble arc lamp | 0.40 × 1.10 × 1.88 | 604 | cylinder | generated | ok | not run |
| `floor_lamp_luxury_02` | Stacked globe lamp | 0.28 × 0.28 × 1.65 | 1180 | cylinder | generated | ok | not run |
| `floor_lamp_luxury_03` | Arc lamp, black base | 0.40 × 1.10 × 1.88 | 604 | cylinder | generated | ok | not run |

- `floor_lamp_luxury_01` (`assets/models/decor/floor_lamp_luxury_01.glb`): Gold arc lamp on a marble block with a dome shade.
- `floor_lamp_luxury_02` (`assets/models/decor/floor_lamp_luxury_02.glb`): Three opal globes on a gold stem with a marble base.
- `floor_lamp_luxury_03` (`assets/models/decor/floor_lamp_luxury_03.glb`): The arc lamp with a black base.

## floor_lamp_midcentury

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_midcentury.blend`.
- Contact sheet: [floor_lamp_midcentury.jpg](asset_previews/floor_lamp_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_midcentury_01` | Three-cone floor lamp | 0.73 × 0.71 × 1.70 | 568 | cylinder | generated | ok | not run |
| `floor_lamp_midcentury_02` | Three cone floor lamp | 0.69 × 0.62 × 1.51 | 556 | cylinder | generated | ok | not run |
| `floor_lamp_midcentury_03` | Mid-century lamp, recoloured | 0.73 × 0.71 × 1.70 | 568 | cylinder | generated | ok | not run |

- `floor_lamp_midcentury_01` (`assets/models/decor/floor_lamp_midcentury_01.glb`): Brass floor lamp with teal, mustard and orange cone shades on a walnut tripod.
- `floor_lamp_midcentury_02` (`assets/models/decor/floor_lamp_midcentury_02.glb`): Brass floor lamp with three coloured cones.
- `floor_lamp_midcentury_03` (`assets/models/decor/floor_lamp_midcentury_03.glb`): The floor lamp in other colours.

## floor_lamp_minimal

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_minimal.blend`.
- Contact sheet: [floor_lamp_minimal.jpg](asset_previews/floor_lamp_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_minimal_01` | Minimal arc floor lamp | 0.58 × 0.30 × 1.76 | 502 | cylinder | generated | ok | not run |
| `floor_lamp_minimal_02` | Light bar floor lamp | 0.30 × 0.30 × 1.72 | 132 | cylinder | generated | ok | not run |
| `floor_lamp_minimal_03` | Minimal arc lamp, white | 0.58 × 0.30 × 1.76 | 502 | cylinder | generated | ok | not run |

- `floor_lamp_minimal_01` (`assets/models/decor/floor_lamp_minimal_01.glb`): Black tube lamp arcing to a small white dome.
- `floor_lamp_minimal_02` (`assets/models/decor/floor_lamp_minimal_02.glb`): Slim black light bar on a round base.
- `floor_lamp_minimal_03` (`assets/models/decor/floor_lamp_minimal_03.glb`): White tube arc lamp.

## floor_lamp_retro

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_retro.blend`.
- Contact sheet: [floor_lamp_retro.jpg](asset_previews/floor_lamp_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_retro_01` | 50s atomic tripod lamp | 0.63 × 0.59 × 1.69 | 700 | cylinder | generated | ok | not run |
| `floor_lamp_retro_02` | 70s arc lamp | 0.48 × 1.05 × 1.91 | 574 | cylinder | generated | ok | not run |
| `floor_lamp_retro_03` | Atomic tripod lamp, 70s | 0.63 × 0.59 × 1.69 | 700 | cylinder | generated | ok | not run |

- `floor_lamp_retro_01` (`assets/models/decor/floor_lamp_retro_01.glb`): Tripod lamp with red, yellow and teal cone shades.
- `floor_lamp_retro_02` (`assets/models/decor/floor_lamp_retro_02.glb`): Chrome arc lamp on a marble block.
- `floor_lamp_retro_03` (`assets/models/decor/floor_lamp_retro_03.glb`): The tripod lamp in orange, yellow and avocado.

## floor_lamp_rustic

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_rustic.blend`.
- Contact sheet: [floor_lamp_rustic.jpg](asset_previews/floor_lamp_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_rustic_01` | Wrought iron lamp | 0.50 × 0.49 × 1.61 | 984 | cylinder | generated | ok | not run |
| `floor_lamp_rustic_02` | Iron tripod lamp | 0.48 × 0.46 × 1.73 | 544 | cylinder | generated | ok | not run |
| `floor_lamp_rustic_03` | Rustic floor lamp, linen | 0.50 × 0.49 × 1.61 | 984 | cylinder | generated | ok | not run |

- `floor_lamp_rustic_01` (`assets/models/decor/floor_lamp_rustic_01.glb`): Twisted wrought iron floor lamp with a burlap drum shade.
- `floor_lamp_rustic_02` (`assets/models/decor/floor_lamp_rustic_02.glb`): Iron tripod lamp with a linen drum shade.
- `floor_lamp_rustic_03` (`assets/models/decor/floor_lamp_rustic_03.glb`): The floor lamp with a linen shade.

## floor_lamp_scandi

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_scandi.blend`.
- Contact sheet: [floor_lamp_scandi.jpg](asset_previews/floor_lamp_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_scandi_01` | Scandi tripod lamp | 0.55 × 0.54 × 1.64 | 568 | cylinder | generated | ok | not run |
| `floor_lamp_scandi_02` | Tripod drum lamp | 0.56 × 0.55 × 1.51 | 560 | cylinder | generated | ok | not run |
| `floor_lamp_scandi_03` | Scandi floor lamp, white | 0.55 × 0.54 × 1.64 | 568 | cylinder | generated | ok | not run |

- `floor_lamp_scandi_01` (`assets/models/decor/floor_lamp_scandi_01.glb`): Birch tripod floor lamp with a white linen drum shade.
- `floor_lamp_scandi_02` (`assets/models/decor/floor_lamp_scandi_02.glb`): Birch tripod lamp with a linen drum shade.
- `floor_lamp_scandi_03` (`assets/models/decor/floor_lamp_scandi_03.glb`): The floor lamp in white.

## floor_lamp_vintage

- Category `decor`, priority P3, room: living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/floor_lamp_vintage.blend`.
- Contact sheet: [floor_lamp_vintage.jpg](asset_previews/floor_lamp_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_lamp_vintage_01` | Deco torchère | 0.46 × 0.46 × 1.73 | 1030 | cylinder | generated | ok | not run |
| `floor_lamp_vintage_02` | Pleated column lamp | 0.55 × 0.55 × 1.60 | 1522 | cylinder | generated | ok | not run |
| `floor_lamp_vintage_03` | Torchère, brass | 0.46 × 0.46 × 1.73 | 1030 | cylinder | generated | ok | not run |

- `floor_lamp_vintage_01` (`assets/models/decor/floor_lamp_vintage_01.glb`): Chrome uplighter with a frosted bowl on a stepped base.
- `floor_lamp_vintage_02` (`assets/models/decor/floor_lamp_vintage_02.glb`): Turned white column with a pleated rose shade.
- `floor_lamp_vintage_03` (`assets/models/decor/floor_lamp_vintage_03.glb`): The torchère in brass on walnut.

## floor_mirror

- Category `decor`, priority P3, room: bedroom, hall.
- Replaces: (new).
- Blender source: `assets/blender/decor/floor_mirror.blend`.
- Contact sheet: [floor_mirror.jpg](asset_previews/floor_mirror.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `floor_mirror_01` | Arched leaning mirror | 0.60 × 0.23 × 1.69 | 140 | box | generated | ok | not run |
| `floor_mirror_02` | Cheval mirror | 0.63 × 0.40 × 1.58 | 900 | box | generated | ok | not run |

- `floor_mirror_01` (`assets/models/decor/floor_mirror_01.glb`): Tall arched mirror in a slim black frame, leaning against the wall.
- `floor_mirror_02` (`assets/models/decor/floor_mirror_02.glb`): Oval mirror swinging between two oak uprights on splayed feet.

## framed_art

- Category `decor`, priority P1, room: every room.
- Replaces: A01-A20 artworks.
- Blender source: `assets/blender/decor/framed_art.blend`.
- Contact sheet: [framed_art.jpg](asset_previews/framed_art.jpg)
- Note: Wall mounted: the back goes flat against the wall.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `framed_art_01` | Three arches print | 0.60 × 0.04 × 0.80 | 336 | none | generated | ok | not run |
| `framed_art_02` | Sun over hills print | 1.20 × 0.04 × 0.80 | 252 | none | generated | ok | not run |
| `framed_art_03` | Bold stripes print | 0.70 × 0.04 × 0.90 | 180 | none | generated | ok | not run |
| `framed_art_04` | Circles print | 0.80 × 0.04 × 0.80 | 444 | none | generated | ok | not run |
| `framed_art_05` | Big leaf print | 0.60 × 0.04 × 0.90 | 224 | none | generated | ok | not run |
| `framed_art_06` | Mountains at dusk print | 1.00 × 0.04 × 0.70 | 224 | none | generated | ok | not run |
| `framed_art_07` | Checker print | 0.70 × 0.04 × 0.70 | 216 | none | generated | ok | not run |
| `framed_art_08` | Soft shapes print | 0.60 × 0.04 × 0.80 | 348 | none | generated | ok | not run |

- `framed_art_01` (`assets/models/decor/framed_art_01.glb`): Nested arches in terracotta, ochre and blush, oak frame.
- `framed_art_02` (`assets/models/decor/framed_art_02.glb`): Layered green hills under a yellow sun, black frame.
- `framed_art_03` (`assets/models/decor/framed_art_03.glb`): Navy, orange, teal and mustard stripes in a white frame.
- `framed_art_04` (`assets/models/decor/framed_art_04.glb`): Overlapping circles in a gold frame.
- `framed_art_05` (`assets/models/decor/framed_art_05.glb`): One green leaf in a walnut frame.
- `framed_art_06` (`assets/models/decor/framed_art_06.glb`): Navy peaks under a pale moon, black frame.
- `framed_art_07` (`assets/models/decor/framed_art_07.glb`): Sage and terracotta checks in an oak frame.
- `framed_art_08` (`assets/models/decor/framed_art_08.glb`): Plum, blush and mustard shapes in a white frame.

## fruit_bowl

- Category `decor`, priority P4, room: kitchen, dining table.
- Replaces: (new).
- Blender source: `assets/blender/decor/fruit_bowl.blend`.
- Contact sheet: [fruit_bowl.jpg](asset_previews/fruit_bowl.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `fruit_bowl_01` | Fruit bowl | 0.32 × 0.32 × 0.19 | 2134 | cylinder | generated | ok | not run |

- `fruit_bowl_01` (`assets/models/decor/fruit_bowl_01.glb`): Walnut bowl heaped with apples, oranges, a pear, grapes and bananas.

## gift_box

- Category `decor`, priority P3, room: living, by the tree.
- Replaces: (new seasonal).
- Blender source: `assets/blender/decor/gift_box.blend`.
- Contact sheet: [gift_box.jpg](asset_previews/gift_box.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `gift_box_01` | Stack of gifts | 0.62 × 0.33 × 0.45 | 1584 | box | generated | ok | not run |
| `gift_box_02` | Round hat-box gift | 0.52 × 0.52 × 0.41 | 1444 | box | generated | ok | not run |
| `gift_box_03` | Red and green gift pile | 1.10 × 0.52 × 0.40 | 1772 | box | generated | ok | not run |

- `gift_box_01` (`assets/models/decor/gift_box_01.glb`): Three stacked gifts in sage, pink and cream with ribbons and bows, and a navy box beside them.
- `gift_box_02` (`assets/models/decor/gift_box_02.glb`): Blush round box with a cream ribbon, a big bow and a little ochre tag.
- `gift_box_03` (`assets/models/decor/gift_box_03.glb`): Four wrapped gifts in red, green, white and gold with ribbons, and a round red box.

## lantern

- Category `decor`, priority P3, room: floors, terrace, mantels.
- Replaces: (new).
- Blender source: `assets/blender/decor/lantern.blend`.
- Contact sheet: [lantern.jpg](asset_previews/lantern.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `lantern_01` | Black metal lantern | 0.18 × 0.18 × 0.40 | 712 | box | generated | ok | not run |
| `lantern_02` | Moroccan lantern | 0.19 × 0.19 × 0.38 | 414 | box | generated | ok | not run |
| `lantern_03` | Whitewashed lantern | 0.22 × 0.22 × 0.43 | 964 | box | generated | ok | not run |
| `lantern_04` | Paper floor lantern | 0.43 × 0.43 × 0.46 | 1880 | box | generated | ok | not run |

- `lantern_01` (`assets/models/decor/lantern_01.glb`): Black lantern with glass panes and a pillar candle.
- `lantern_02` (`assets/models/decor/lantern_02.glb`): Brass lantern with smoked glass and a pointed dome.
- `lantern_03` (`assets/models/decor/lantern_03.glb`): White wooden lantern with a rope handle and two candles.
- `lantern_04` (`assets/models/decor/lantern_04.glb`): Round ribbed paper lantern on three short legs.

## laundry_basket

- Category `decor`, priority P3, room: ensuite, bedrooms.
- Replaces: laundry_basket.
- Blender source: `assets/blender/decor/laundry_basket.blend`.
- Contact sheet: [laundry_basket.jpg](asset_previews/laundry_basket.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `laundry_basket_01` | Lidded wicker basket | 0.45 × 0.45 × 0.57 | 1382 | cylinder | generated | ok | not run |
| `laundry_basket_02` | Linen X-frame hamper | 0.43 × 0.43 × 0.58 | 710 | cylinder | generated | ok | not run |
| `laundry_basket_03` | Seagrass belly basket | 0.50 × 0.45 × 0.55 | 1986 | cylinder | generated | ok | not run |

- `laundry_basket_01` (`assets/models/decor/laundry_basket_01.glb`): Tapered woven basket with rattan bands, a lid and a wooden knob.
- `laundry_basket_02` (`assets/models/decor/laundry_basket_02.glb`): Linen bag hung in a crossed oak frame with a pink towel on top.
- `laundry_basket_03` (`assets/models/decor/laundry_basket_03.glb`): Round-bellied seagrass basket with rope handles and a folded sage towel.

## magazine_rack

- Category `decor`, priority P4, room: living.
- Replaces: (new).
- Blender source: `assets/blender/decor/magazine_rack.blend`.
- Contact sheet: [magazine_rack.jpg](asset_previews/magazine_rack.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `magazine_rack_01` | Leather sling rack | 0.40 × 0.32 × 0.50 | 284 | box | generated | ok | not run |
| `magazine_rack_02` | Blanket basket | 0.44 × 0.46 × 0.47 | 3052 | box | generated | ok | not run |

- `magazine_rack_01` (`assets/models/decor/magazine_rack_01.glb`): Walnut X-frame with a tan leather sling holding magazines.
- `magazine_rack_02` (`assets/models/decor/magazine_rack_02.glb`): Round woven basket with rope handles and a sage throw over the rim.

## party_decor

- Category `decor`, priority P3, room: garden, living.
- Replaces: (new: the birthday).
- Blender source: `assets/blender/decor/party_decor.blend`.
- Contact sheet: [party_decor.jpg](asset_previews/party_decor.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `party_decor_01` | Bunting garland | 1.96 × 0.16 × 1.46 | 740 | none | generated | ok | not run |
| `party_decor_02` | Champagne bucket | 0.41 × 0.40 × 0.38 | 2070 | none | generated | ok | not run |

- `party_decor_01` (`assets/models/decor/party_decor_01.glb`): Colourful pennant garland strung between two white posts on stone feet.
- `party_decor_02` (`assets/models/decor/party_decor_02.glb`): Brass ice bucket with a bottle on a tray beside two filled coupe glasses.

## pendant_lamp_boho

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_boho.blend`.
- Contact sheet: [pendant_lamp_boho.jpg](asset_previews/pendant_lamp_boho.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_boho_01` | Woven bell pendant | 0.66 × 0.66 × 0.81 | 2266 | none | generated | ok | not run |
| `pendant_lamp_boho_02` | Moroccan lantern pendant | 0.40 × 0.40 × 0.91 | 1294 | none | generated | ok | not run |
| `pendant_lamp_boho_03` | Bell pendant, dark | 0.66 × 0.66 × 0.81 | 2266 | none | generated | ok | not run |

- `pendant_lamp_boho_01` (`assets/models/decor/pendant_lamp_boho_01.glb`): Large woven rattan bell pendant.
- `pendant_lamp_boho_02` (`assets/models/decor/pendant_lamp_boho_02.glb`): Pierced brass lantern pendant.
- `pendant_lamp_boho_03` (`assets/models/decor/pendant_lamp_boho_03.glb`): The woven bell in dark wicker.

## pendant_lamp_classic

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_classic.blend`.
- Contact sheet: [pendant_lamp_classic.jpg](asset_previews/pendant_lamp_classic.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_classic_01` | Gilt chandelier | 0.77 × 0.77 × 0.80 | 1856 | none | generated | ok | not run |
| `pendant_lamp_classic_02` | Brass hall lantern | 0.36 × 0.31 × 0.90 | 322 | none | generated | ok | not run |
| `pendant_lamp_classic_03` | Chandelier, brass | 0.77 × 0.77 × 0.80 | 1856 | none | generated | ok | not run |

- `pendant_lamp_classic_01` (`assets/models/decor/pendant_lamp_classic_01.glb`): Eight-arm gilt candle chandelier with crystal drops.
- `pendant_lamp_classic_02` (`assets/models/decor/pendant_lamp_classic_02.glb`): Hexagonal brass lantern with glass.
- `pendant_lamp_classic_03` (`assets/models/decor/pendant_lamp_classic_03.glb`): The chandelier in brass.

## pendant_lamp_industrial

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_industrial.blend`.
- Contact sheet: [pendant_lamp_industrial.jpg](asset_previews/pendant_lamp_industrial.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_industrial_01` | Factory dome pendant | 0.50 × 0.50 × 0.82 | 724 | none | generated | ok | not run |
| `pendant_lamp_industrial_02` | Enamel warehouse pendant | 0.54 × 0.54 × 0.80 | 530 | none | generated | ok | not run |
| `pendant_lamp_industrial_03` | Enamel pendant, navy | 0.54 × 0.54 × 0.80 | 530 | none | generated | ok | not run |

- `pendant_lamp_industrial_01` (`assets/models/decor/pendant_lamp_industrial_01.glb`): Black enamel factory dome with an Edison bulb.
- `pendant_lamp_industrial_02` (`assets/models/decor/pendant_lamp_industrial_02.glb`): Black enamel dome with a white inside.
- `pendant_lamp_industrial_03` (`assets/models/decor/pendant_lamp_industrial_03.glb`): Navy enamel warehouse pendant.

## pendant_lamp_luxury

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_luxury.blend`.
- Contact sheet: [pendant_lamp_luxury.jpg](asset_previews/pendant_lamp_luxury.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_luxury_01` | Globe ring chandelier | 0.89 × 0.85 × 0.63 | 3288 | none | generated | ok | not run |
| `pendant_lamp_luxury_02` | Linear globe chandelier | 1.22 × 0.14 × 0.72 | 1196 | none | generated | ok | not run |
| `pendant_lamp_luxury_03` | Ring chandelier, brass | 0.89 × 0.85 × 0.63 | 3288 | none | generated | ok | not run |

- `pendant_lamp_luxury_01` (`assets/models/decor/pendant_lamp_luxury_01.glb`): Two-tier gold ring chandelier with opal globes.
- `pendant_lamp_luxury_02` (`assets/models/decor/pendant_lamp_luxury_02.glb`): Gold bar chandelier with seven opal globes.
- `pendant_lamp_luxury_03` (`assets/models/decor/pendant_lamp_luxury_03.glb`): The ring chandelier in brass.

## pendant_lamp_midcentury

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_midcentury.blend`.
- Contact sheet: [pendant_lamp_midcentury.jpg](asset_previews/pendant_lamp_midcentury.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_midcentury_01` | Sputnik chandelier | 0.83 × 0.82 × 0.93 | 1700 | none | generated | ok | not run |
| `pendant_lamp_midcentury_02` | Brass saucer pendant | 0.60 × 0.60 × 0.83 | 558 | none | generated | ok | not run |
| `pendant_lamp_midcentury_03` | Sputnik pendant, black | 0.83 × 0.82 × 0.93 | 1700 | none | generated | ok | not run |

- `pendant_lamp_midcentury_01` (`assets/models/decor/pendant_lamp_midcentury_01.glb`): Brass sputnik chandelier with glowing bulb tips.
- `pendant_lamp_midcentury_02` (`assets/models/decor/pendant_lamp_midcentury_02.glb`): Brass saucer pendant with a white diffuser.
- `pendant_lamp_midcentury_03` (`assets/models/decor/pendant_lamp_midcentury_03.glb`): The sputnik pendant in black.

## pendant_lamp_minimal

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_minimal.blend`.
- Contact sheet: [pendant_lamp_minimal.jpg](asset_previews/pendant_lamp_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_minimal_01` | Minimal cone pendant | 0.40 × 0.40 × 0.86 | 392 | none | generated | ok | not run |
| `pendant_lamp_minimal_02` | Black disc pendant | 0.50 × 0.50 × 0.93 | 712 | none | generated | ok | not run |
| `pendant_lamp_minimal_03` | Minimal pendant, black | 0.40 × 0.40 × 0.86 | 392 | none | generated | ok | not run |

- `pendant_lamp_minimal_01` (`assets/models/decor/pendant_lamp_minimal_01.glb`): Matte white cone pendant on a thin cord. Ceiling lamp: the top of the model touches the ceiling.
- `pendant_lamp_minimal_02` (`assets/models/decor/pendant_lamp_minimal_02.glb`): Flat black disc pendant.
- `pendant_lamp_minimal_03` (`assets/models/decor/pendant_lamp_minimal_03.glb`): The cylinder pendant in black.

## pendant_lamp_retro

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_retro.blend`.
- Contact sheet: [pendant_lamp_retro.jpg](asset_previews/pendant_lamp_retro.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_retro_01` | 70s orange dome pendant | 0.52 × 0.52 × 0.77 | 694 | none | generated | ok | not run |
| `pendant_lamp_retro_02` | 60s globe pendant | 0.47 × 0.47 × 0.82 | 1036 | none | generated | ok | not run |
| `pendant_lamp_retro_03` | 70s dome pendant, avocado | 0.52 × 0.52 × 0.77 | 694 | none | generated | ok | not run |

- `pendant_lamp_retro_01` (`assets/models/decor/pendant_lamp_retro_01.glb`): Glossy orange dome pendant with a white rim.
- `pendant_lamp_retro_02` (`assets/models/decor/pendant_lamp_retro_02.glb`): Opal globe with a chrome band.
- `pendant_lamp_retro_03` (`assets/models/decor/pendant_lamp_retro_03.glb`): The dome pendant in avocado.

## pendant_lamp_rustic

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_rustic.blend`.
- Contact sheet: [pendant_lamp_rustic.jpg](asset_previews/pendant_lamp_rustic.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_rustic_01` | Wagon wheel chandelier | 0.85 × 0.85 × 0.78 | 1548 | none | generated | ok | not run |
| `pendant_lamp_rustic_02` | Wagon wheel chandelier | 0.86 × 0.86 × 0.73 | 1120 | none | generated | ok | not run |
| `pendant_lamp_rustic_03` | Rustic pendant, rust | 0.85 × 0.85 × 0.78 | 1548 | none | generated | ok | not run |

- `pendant_lamp_rustic_01` (`assets/models/decor/pendant_lamp_rustic_01.glb`): Wagon-wheel chandelier with six candle bulbs on iron chains.
- `pendant_lamp_rustic_02` (`assets/models/decor/pendant_lamp_rustic_02.glb`): Wagon wheel chandelier with candle bulbs.
- `pendant_lamp_rustic_03` (`assets/models/decor/pendant_lamp_rustic_03.glb`): The pendant in rust.

## pendant_lamp_scandi

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_scandi.blend`.
- Contact sheet: [pendant_lamp_scandi.jpg](asset_previews/pendant_lamp_scandi.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_scandi_01` | Paper lantern pendant | 0.51 × 0.51 × 0.98 | 1120 | none | generated | ok | not run |
| `pendant_lamp_scandi_02` | Wicker dome pendant | 0.53 × 0.53 × 0.82 | 1046 | none | generated | ok | not run |
| `pendant_lamp_scandi_03` | Scandi pendant, sage | 0.51 × 0.51 × 0.98 | 1120 | none | generated | ok | not run |

- `pendant_lamp_scandi_01` (`assets/models/decor/pendant_lamp_scandi_01.glb`): Round ribbed paper lantern on a white cord.
- `pendant_lamp_scandi_02` (`assets/models/decor/pendant_lamp_scandi_02.glb`): Woven wicker dome pendant.
- `pendant_lamp_scandi_03` (`assets/models/decor/pendant_lamp_scandi_03.glb`): The paper pendant with a sage cap.

## pendant_lamp_vintage

- Category `decor`, priority P3, room: ceiling.
- Replaces: (style library).
- Blender source: `assets/blender/decor/pendant_lamp_vintage.blend`.
- Contact sheet: [pendant_lamp_vintage.jpg](asset_previews/pendant_lamp_vintage.jpg)
- Note: Ceiling lamp: the top of the model touches the ceiling.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pendant_lamp_vintage_01` | Tiered glass pendant | 0.61 × 0.61 × 0.74 | 1416 | none | generated | ok | not run |
| `pendant_lamp_vintage_02` | Schoolhouse pendant | 0.36 × 0.36 × 0.88 | 884 | none | generated | ok | not run |
| `pendant_lamp_vintage_03` | Tiered pendant, brass | 0.61 × 0.61 × 0.74 | 1416 | none | generated | ok | not run |

- `pendant_lamp_vintage_01` (`assets/models/decor/pendant_lamp_vintage_01.glb`): Three frosted glass tiers on chrome rods.
- `pendant_lamp_vintage_02` (`assets/models/decor/pendant_lamp_vintage_02.glb`): Opal glass globe in a brass fitter.
- `pendant_lamp_vintage_03` (`assets/models/decor/pendant_lamp_vintage_03.glb`): The tiered glass pendant on brass rods.

## pet_bed

- Category `decor`, priority P3, room: living, bedrooms.
- Replaces: (new).
- Blender source: `assets/blender/decor/pet_bed.blend`.
- Contact sheet: [pet_bed.jpg](asset_previews/pet_bed.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `pet_bed_01` | Plush donut bed | 0.80 × 0.70 × 0.20 | 1664 | none | generated | ok | not run |
| `pet_bed_02` | Oak frame pet bed | 0.80 × 0.60 × 0.31 | 1136 | none | generated | ok | not run |

- `pet_bed_01` (`assets/models/decor/pet_bed_01.glb`): Round pink plush bed with a raised rim, cream centre and a toy bone.
- `pet_bed_02` (`assets/models/decor/pet_bed_02.glb`): Little oak bed on legs with a navy cushion, an ochre pillow and a cut-out handle.

## photo_frame

- Category `decor`, priority P2, room: shelves, nightstands, desks.
- Replaces: (table photo frames, model only).
- Blender source: `assets/blender/decor/photo_frame.blend`.
- Contact sheet: [photo_frame.jpg](asset_previews/photo_frame.jpg)
- Note: The picture is a painted placeholder; the real photo would be a separate textured quad.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `photo_frame_01` | Oak easel frame | 0.18 × 0.12 × 0.24 | 216 | box | generated | ok | not run |
| `photo_frame_02` | Ornate brass oval | 0.20 × 0.12 × 0.27 | 1340 | box | generated | ok | not run |
| `photo_frame_03` | Hinged double frame | 0.25 × 0.06 × 0.18 | 268 | box | generated | ok | not run |
| `photo_frame_04` | Instant photo clip | 0.11 × 0.06 × 0.23 | 236 | box | generated | ok | not run |

- `photo_frame_01` (`assets/models/decor/photo_frame_01.glb`): Oak frame with a cream mat and an easel stand at the back.
- `photo_frame_02` (`assets/models/decor/photo_frame_02.glb`): Beaded brass oval frame on a little round foot.
- `photo_frame_03` (`assets/models/decor/photo_frame_03.glb`): Two white frames joined by a brass hinge, folded like an open book.
- `photo_frame_04` (`assets/models/decor/photo_frame_04.glb`): Wooden block with a brass wire clip holding a white-bordered instant photo.

## record_player

- Category `decor`, priority P2, room: record corner, living.
- Replaces: record player corner (model only).
- Blender source: `assets/blender/decor/record_player.blend`.
- Contact sheet: [record_player.jpg](asset_previews/record_player.jpg)
- Note: Model only: the interactive record player keeps its own scene and logic.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `record_player_01` | Walnut turntable | 0.45 × 0.42 × 0.28 | 1216 | box | generated | ok | not run |
| `record_player_02` | Suitcase record player | 0.42 × 0.39 × 0.32 | 1468 | box | generated | ok | not run |
| `record_player_03` | Brass horn gramophone | 0.50 × 0.49 × 0.70 | 1384 | box | generated | ok | not run |

- `record_player_01` (`assets/models/decor/record_player_01.glb`): Walnut plinth turntable with a platter, chrome tonearm, two knobs and a smoked lid tilted open.
- `record_player_02` (`assets/models/decor/record_player_02.glb`): Rose suitcase player with its cream-lined lid open, brass latches and a leather handle.
- `record_player_03` (`assets/models/decor/record_player_03.glb`): Wooden gramophone box with a crank and a big brass horn.

## rug

- Category `decor`, priority P2, room: all rooms.
- Replaces: rug_living, rug_study, rug_master, rug_master_corner, rug_girl, rug_boy, rug_hall_*, rug_uphall.
- Blender source: `assets/blender/decor/rug.blend`.
- Contact sheet: [rug.jpg](asset_previews/rug.jpg)
- Note: Built at 2 x 3 m; scale in X/Z to the room's rug rectangle (patterns stretch slightly).

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_01` | Striped flat-weave | 2.00 × 3.14 × 0.02 | 744 | none | generated | ok | not run |
| `rug_02` | Braided oval | 2.00 × 3.00 × 0.02 | 3432 | none | generated | ok | not run |
| `rug_03` | Diamond border rug | 2.00 × 3.00 × 0.02 | 384 | none | generated | ok | not run |
| `rug_04` | Shaggy wool rug | 2.00 × 3.00 × 0.04 | 4332 | none | generated | ok | not run |
| `rug_05` | Scalloped oval rug | 2.02 × 3.00 × 0.02 | 6336 | none | generated | ok | not run |
| `rug_06` | Checkerboard rug | 2.00 × 3.00 × 0.02 | 432 | none | generated | ok | not run |

- `rug_01` (`assets/models/decor/rug_01.glb`): Wool base with terracotta, ochre and sage stripes and fringed ends.
- `rug_02` (`assets/models/decor/rug_02.glb`): Concentric rose, cream, sage and terracotta rings.
- `rug_03` (`assets/models/decor/rug_03.glb`): Rounded cream rug with a denim border and ochre diamonds.
- `rug_04` (`assets/models/decor/rug_04.glb`): Soft tufts over a rounded cream base.
- `rug_05` (`assets/models/decor/rug_05.glb`): Cream oval with a rose scalloped edge and a sage medallion.
- `rug_06` (`assets/models/decor/rug_06.glb`): Sage and cream checks with a narrow cream border.

## rug_boho

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_boho.blend`.
- Contact sheet: [rug_boho.jpg](asset_previews/rug_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_boho_01` | Kilim rug | 2.50 × 1.60 × 0.02 | 1564 | none | generated | ok | not run |
| `rug_boho_02` | Round jute rug | 2.00 × 2.00 × 0.05 | 876 | none | generated | ok | not run |
| `rug_boho_03` | Kilim rug, teal | 2.50 × 1.60 × 0.02 | 1564 | none | generated | ok | not run |

- `rug_boho_01` (`assets/models/decor/rug_boho_01.glb`): Rust kilim with stepped diamonds and tasselled ends.
- `rug_boho_02` (`assets/models/decor/rug_boho_02.glb`): Round jute rug with a jewel border.
- `rug_boho_03` (`assets/models/decor/rug_boho_03.glb`): The kilim in teal.

## rug_classic

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_classic.blend`.
- Contact sheet: [rug_classic.jpg](asset_previews/rug_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_classic_01` | Persian rug | 2.80 × 2.00 × 0.02 | 956 | none | generated | ok | not run |
| `rug_classic_02` | Aubusson rug | 2.80 × 2.00 × 0.02 | 764 | none | generated | ok | not run |
| `rug_classic_03` | Persian rug, navy | 2.80 × 2.00 × 0.02 | 956 | none | generated | ok | not run |

- `rug_classic_01` (`assets/models/decor/rug_classic_01.glb`): Burgundy Persian rug with a navy border and a medallion.
- `rug_classic_02` (`assets/models/decor/rug_classic_02.glb`): Cream rug with a rose medallion and green border.
- `rug_classic_03` (`assets/models/decor/rug_classic_03.glb`): The Persian rug on navy.

## rug_industrial

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_industrial.blend`.
- Contact sheet: [rug_industrial.jpg](asset_previews/rug_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_industrial_01` | Faded vintage rug | 2.50 × 1.70 × 0.02 | 1196 | none | generated | ok | not run |
| `rug_industrial_02` | Faded charcoal rug | 2.50 × 1.70 × 0.01 | 1112 | none | generated | ok | not run |
| `rug_industrial_03` | Industrial rug, navy | 2.50 × 1.70 × 0.02 | 1196 | none | generated | ok | not run |

- `rug_industrial_01` (`assets/models/decor/rug_industrial_01.glb`): Faded grey rug with rust and charcoal bands and diamonds.
- `rug_industrial_02` (`assets/models/decor/rug_industrial_02.glb`): Faded charcoal rug with a rust border.
- `rug_industrial_03` (`assets/models/decor/rug_industrial_03.glb`): The rug with navy accents.

## rug_luxury

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_luxury.blend`.
- Contact sheet: [rug_luxury.jpg](asset_previews/rug_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_luxury_01` | Deco navy rug | 2.60 × 1.80 × 0.02 | 688 | none | generated | ok | not run |
| `rug_luxury_02` | Blush marbled rug | 2.60 × 1.80 × 0.05 | 524 | none | generated | ok | not run |
| `rug_luxury_03` | Deco rug, emerald | 2.60 × 1.80 × 0.02 | 688 | none | generated | ok | not run |

- `rug_luxury_01` (`assets/models/decor/rug_luxury_01.glb`): Navy rug with a fine double border and an art deco fan.
- `rug_luxury_02` (`assets/models/decor/rug_luxury_02.glb`): Blush rug with cream swirls.
- `rug_luxury_03` (`assets/models/decor/rug_luxury_03.glb`): The deco rug in emerald.

## rug_midcentury

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_midcentury.blend`.
- Contact sheet: [rug_midcentury.jpg](asset_previews/rug_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_midcentury_01` | Circles rug | 2.40 × 1.70 × 0.03 | 1352 | none | generated | ok | not run |
| `rug_midcentury_02` | Abstract blob rug | 2.40 × 1.70 × 0.01 | 364 | none | generated | ok | not run |
| `rug_midcentury_03` | Mid-century rug, teal | 2.40 × 1.70 × 0.03 | 1352 | none | generated | ok | not run |

- `rug_midcentury_01` (`assets/models/decor/rug_midcentury_01.glb`): Cream rug with circles in mustard, teal and orange.
- `rug_midcentury_02` (`assets/models/decor/rug_midcentury_02.glb`): Cream rug with mustard, teal and orange shapes.
- `rug_midcentury_03` (`assets/models/decor/rug_midcentury_03.glb`): The geometric rug on teal.

## rug_minimal

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_minimal.blend`.
- Contact sheet: [rug_minimal.jpg](asset_previews/rug_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_minimal_01` | Minimal grey rug | 2.40 × 1.70 × 0.01 | 120 | none | generated | ok | not run |
| `rug_minimal_02` | Ivory line rug | 2.40 × 1.60 × 0.01 | 56 | none | generated | ok | not run |
| `rug_minimal_03` | Minimal rug, sand | 2.40 × 1.70 × 0.01 | 120 | none | generated | ok | not run |

- `rug_minimal_01` (`assets/models/decor/rug_minimal_01.glb`): Plain warm-grey wool rug with a bound edge.
- `rug_minimal_02` (`assets/models/decor/rug_minimal_02.glb`): Ivory rug with one charcoal line.
- `rug_minimal_03` (`assets/models/decor/rug_minimal_03.glb`): The plain rug in sand tones.

## rug_retro

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_retro.blend`.
- Contact sheet: [rug_retro.jpg](asset_previews/rug_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_retro_01` | 70s ring shag rug | 2.20 × 2.20 × 0.11 | 2556 | none | generated | ok | not run |
| `rug_retro_02` | 80s memphis rug | 2.20 × 1.50 × 0.04 | 1208 | none | generated | ok | not run |
| `rug_retro_03` | 70s ring rug, avocado | 2.20 × 2.20 × 0.11 | 2556 | none | generated | ok | not run |

- `rug_retro_01` (`assets/models/decor/rug_retro_01.glb`): Round brown shag rug with orange, mustard and cream rings.
- `rug_retro_02` (`assets/models/decor/rug_retro_02.glb`): White rug with squiggles, dots and triangles.
- `rug_retro_03` (`assets/models/decor/rug_retro_03.glb`): The ring shag rug on avocado.

## rug_rustic

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_rustic.blend`.
- Contact sheet: [rug_rustic.jpg](asset_previews/rug_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_rustic_01` | Braided rug | 2.00 × 1.44 × 0.05 | 2316 | none | generated | ok | not run |
| `rug_rustic_02` | Braided oval rug | 2.46 × 1.82 × 0.04 | 1920 | none | generated | ok | not run |
| `rug_rustic_03` | Braided rug, sage | 2.46 × 1.82 × 0.04 | 1920 | none | generated | ok | not run |

- `rug_rustic_01` (`assets/models/decor/rug_rustic_01.glb`): Oval braided rug in rust, cream, sage and navy.
- `rug_rustic_02` (`assets/models/decor/rug_rustic_02.glb`): Braided oval rug in rust, cream and navy.
- `rug_rustic_03` (`assets/models/decor/rug_rustic_03.glb`): Braided rug in sage, cream and brown.

## rug_scandi

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_scandi.blend`.
- Contact sheet: [rug_scandi.jpg](asset_previews/rug_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_scandi_01` | Scandi wool rug | 2.50 × 1.70 × 0.01 | 1220 | none | generated | ok | not run |
| `rug_scandi_02` | Striped wool rug | 2.50 × 1.70 × 0.01 | 1076 | none | generated | ok | not run |
| `rug_scandi_03` | Scandi rug, sage | 2.50 × 1.70 × 0.01 | 1220 | none | generated | ok | not run |

- `rug_scandi_01` (`assets/models/decor/rug_scandi_01.glb`): Cream wool rug with grey diamonds, a blue stripe and fringes.
- `rug_scandi_02` (`assets/models/decor/rug_scandi_02.glb`): Wool rug with sage and blue stripes and fringes.
- `rug_scandi_03` (`assets/models/decor/rug_scandi_03.glb`): The rug in sage and wool.

## rug_vintage

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/rug_vintage.blend`.
- Contact sheet: [rug_vintage.jpg](asset_previews/rug_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rug_vintage_01` | Deco fan rug | 2.40 × 1.60 × 0.02 | 752 | none | generated | ok | not run |
| `rug_vintage_02` | Cabbage-rose rug | 2.40 × 1.60 × 0.02 | 2280 | none | generated | ok | not run |
| `rug_vintage_03` | Deco fan rug, green | 2.40 × 1.60 × 0.02 | 752 | none | generated | ok | not run |

- `rug_vintage_01` (`assets/models/decor/rug_vintage_01.glb`): Cream rug with a black border and gold fan corners.
- `rug_vintage_02` (`assets/models/decor/rug_vintage_02.glb`): Cream rug with faded roses and a sage border.
- `rug_vintage_03` (`assets/models/decor/rug_vintage_03.glb`): The deco fan rug on deep green.

## runner

- Category `decor`, priority P2, room: hall, upper hall.
- Replaces: rug_hall_entry, rug_hall_e, rug_uphall.
- Blender source: `assets/blender/decor/runner.blend`.
- Contact sheet: [runner.jpg](asset_previews/runner.jpg)
- Note: Stretched over the place like the other rugs.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `runner_01` | Cream runner with terracotta border | 1.00 × 4.00 × 0.01 | 156 | none | generated | ok | not run |
| `runner_02` | Navy diamond runner | 1.00 × 4.09 × 0.01 | 732 | none | generated | ok | not run |
| `runner_03` | Sage striped runner | 1.00 × 4.00 × 0.01 | 192 | none | generated | ok | not run |
| `runner_04` | Jute runner | 1.00 × 4.00 × 0.01 | 156 | none | generated | ok | not run |

- `runner_01` (`assets/models/decor/runner_01.glb`): Wool runner with a terracotta border.
- `runner_02` (`assets/models/decor/runner_02.glb`): Navy with cream diamonds and tassels.
- `runner_03` (`assets/models/decor/runner_03.glb`): Sage with ochre bands.
- `runner_04` (`assets/models/decor/runner_04.glb`): Woven look with a black edge.

## sculpture

- Category `decor`, priority P3, room: shelves, sideboards, desks.
- Replaces: (new).
- Blender source: `assets/blender/decor/sculpture.blend`.
- Contact sheet: [sculpture.jpg](asset_previews/sculpture.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `sculpture_01` | Brass ring sculpture | 0.22 × 0.08 × 0.26 | 684 | none | generated | ok | not run |
| `sculpture_02` | Pebble cairn | 0.16 × 0.14 × 0.25 | 980 | none | generated | ok | not run |
| `sculpture_03` | Faceted orb | 0.14 × 0.14 × 0.20 | 184 | none | generated | ok | not run |
| `sculpture_04` | Wooden bird | 0.24 × 0.08 × 0.15 | 522 | none | generated | ok | not run |
| `sculpture_05` | Knot sculpture | 0.14 × 0.14 × 0.17 | 1512 | none | generated | ok | not run |
| `sculpture_06` | Leaning arches | 0.18 × 0.11 × 0.18 | 200 | none | generated | ok | not run |
| `sculpture_07` | Disc column | 0.12 × 0.12 × 0.23 | 1704 | none | generated | ok | not run |
| `sculpture_08` | Walnut wave | 0.26 × 0.14 × 0.24 | 332 | none | generated | ok | not run |

- `sculpture_01` (`assets/models/decor/sculpture_01.glb`): Brass ring standing on a travertine block.
- `sculpture_02` (`assets/models/decor/sculpture_02.glb`): Five balanced stones in greys.
- `sculpture_03` (`assets/models/decor/sculpture_03.glb`): Faceted white ceramic orb on a walnut plinth.
- `sculpture_04` (`assets/models/decor/sculpture_04.glb`): Carved oak bird on a little stand.
- `sculpture_05` (`assets/models/decor/sculpture_05.glb`): Black trefoil knot on a marble disc.
- `sculpture_06` (`assets/models/decor/sculpture_06.glb`): Two terracotta and cream arches leaning together.
- `sculpture_07` (`assets/models/decor/sculpture_07.glb`): Stacked discs in sage, cream and terracotta.
- `sculpture_08` (`assets/models/decor/sculpture_08.glb`): Twisted walnut ribbon on a travertine base.

## storage_jar

- Category `decor`, priority P3, room: kitchen.
- Replaces: (new).
- Blender source: `assets/blender/decor/storage_jar.blend`.
- Contact sheet: [storage_jar.jpg](asset_previews/storage_jar.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `storage_jar_01` | Pantry jars | 0.29 × 0.09 × 0.24 | 1086 | none | generated | ok | not run |
| `storage_jar_02` | Canister trio | 0.32 × 0.13 × 0.22 | 1338 | none | generated | ok | not run |
| `storage_jar_03` | Oil and vinegar | 0.24 × 0.12 × 0.27 | 524 | none | generated | ok | not run |
| `storage_jar_04` | Spice rack | 0.30 × 0.10 × 0.20 | 1544 | none | generated | ok | not run |

- `storage_jar_01` (`assets/models/decor/storage_jar_01.glb`): Three glass jars with oak lids: pasta, lentils and coffee.
- `storage_jar_02` (`assets/models/decor/storage_jar_02.glb`): Cream, sage and terracotta canisters with brass knobs.
- `storage_jar_03` (`assets/models/decor/storage_jar_03.glb`): Two glass bottles on a slate board.
- `storage_jar_04` (`assets/models/decor/storage_jar_04.glb`): Oak two-tier rack of little spice jars.

## table_clock

- Category `decor`, priority P3, room: nightstands, mantels, desks.
- Replaces: (new).
- Blender source: `assets/blender/decor/table_clock.blend`.
- Contact sheet: [table_clock.jpg](asset_previews/table_clock.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_clock_01` | Twin-bell alarm clock | 0.13 × 0.05 × 0.15 | 920 | none | generated | ok | not run |
| `table_clock_02` | Walnut mantel clock | 0.29 × 0.10 × 0.22 | 720 | none | generated | ok | not run |
| `table_clock_03` | Concrete cube clock | 0.12 × 0.09 × 0.12 | 384 | none | generated | ok | not run |
| `table_clock_04` | Carriage clock | 0.12 × 0.10 × 0.17 | 652 | none | generated | ok | not run |

- `table_clock_01` (`assets/models/decor/table_clock_01.glb`): Mint alarm clock with chrome bells.
- `table_clock_02` (`assets/models/decor/table_clock_02.glb`): Arched walnut mantel clock with a brass bezel.
- `table_clock_03` (`assets/models/decor/table_clock_03.glb`): Minimal concrete cube with black hands.
- `table_clock_04` (`assets/models/decor/table_clock_04.glb`): Brass carriage clock with glass sides.

## table_lamp

- Category `decor`, priority P3, room: nightstands, desks.
- Replaces: lamp_girl, lamp_boy, _table_lamp() dressing.
- Blender source: `assets/blender/decor/table_lamp.blend`.
- Contact sheet: [table_lamp.jpg](asset_previews/table_lamp.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_01` | Glazed gourd lamp | 0.30 × 0.30 × 0.44 | 770 | none | generated | ok | not run |
| `table_lamp_02` | Terracotta mushroom lamp | 0.30 × 0.30 × 0.40 | 664 | none | generated | ok | not run |
| `table_lamp_03` | Brass task lamp | 0.20 × 0.21 × 0.42 | 762 | none | generated | ok | not run |
| `table_lamp_04` | Little house night light | 0.24 × 0.19 × 0.30 | 260 | none | generated | ok | not run |
| `table_lamp_05` | Brass candlestick lamp | 0.27 × 0.27 × 0.46 | 648 | none | generated | ok | not run |
| `table_lamp_06` | Moon lamp | 0.26 × 0.26 × 0.32 | 1312 | none | generated | ok | not run |

- `table_lamp_01` (`assets/models/decor/table_lamp_01.glb`): Sage glazed ceramic gourd with a drum shade.
- `table_lamp_02` (`assets/models/decor/table_lamp_02.glb`): Rounded mushroom cap on a slim stem.
- `table_lamp_03` (`assets/models/decor/table_lamp_03.glb`): Bent brass arm and a small sage dome.
- `table_lamp_04` (`assets/models/decor/table_lamp_04.glb`): Cream house with a pink roof and glowing windows.
- `table_lamp_05` (`assets/models/decor/table_lamp_05.glb`): Turned brass candlestick base with a pleated cream shade.
- `table_lamp_06` (`assets/models/decor/table_lamp_06.glb`): Glowing cratered moon on a little walnut stand: a night light for the children's rooms.

## table_lamp_boho

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_boho.blend`.
- Contact sheet: [table_lamp_boho.jpg](asset_previews/table_lamp_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_boho_01` | Moroccan lantern lamp | 0.21 × 0.21 × 0.42 | 1266 | cylinder | generated | ok | not run |
| `table_lamp_boho_02` | Fringed gourd lamp | 0.33 × 0.33 × 0.49 | 758 | cylinder | generated | ok | not run |
| `table_lamp_boho_03` | Fringed lamp, emerald | 0.33 × 0.33 × 0.49 | 758 | cylinder | generated | ok | not run |

- `table_lamp_boho_01` (`assets/models/decor/table_lamp_boho_01.glb`): Faceted brass lantern lamp with pierced panels.
- `table_lamp_boho_02` (`assets/models/decor/table_lamp_boho_02.glb`): Terracotta gourd lamp with a fringed shade.
- `table_lamp_boho_03` (`assets/models/decor/table_lamp_boho_03.glb`): Emerald fringed lamp on a pale gourd.

## table_lamp_classic

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_classic.blend`.
- Contact sheet: [table_lamp_classic.jpg](asset_previews/table_lamp_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_classic_01` | Ginger jar lamp | 0.34 × 0.34 × 0.62 | 1396 | cylinder | generated | ok | not run |
| `table_lamp_classic_02` | Candlestick table lamp | 0.34 × 0.34 × 0.53 | 822 | cylinder | generated | ok | not run |
| `table_lamp_classic_03` | Ginger jar lamp, green | 0.34 × 0.34 × 0.62 | 1396 | cylinder | generated | ok | not run |

- `table_lamp_classic_01` (`assets/models/decor/table_lamp_classic_01.glb`): Blue and white ginger-jar lamp with a pleated shade.
- `table_lamp_classic_02` (`assets/models/decor/table_lamp_classic_02.glb`): Brass candlestick lamp with a burgundy shade.
- `table_lamp_classic_03` (`assets/models/decor/table_lamp_classic_03.glb`): The ginger jar lamp in green.

## table_lamp_industrial

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_industrial.blend`.
- Contact sheet: [table_lamp_industrial.jpg](asset_previews/table_lamp_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_industrial_01` | Pipe Edison lamp | 0.27 × 0.14 × 0.40 | 548 | cylinder | generated | ok | not run |
| `table_lamp_industrial_02` | Pipe fitting lamp | 0.24 × 0.16 × 0.30 | 368 | cylinder | generated | ok | not run |
| `table_lamp_industrial_03` | Pipe lamp, galvanised | 0.24 × 0.16 × 0.30 | 368 | cylinder | generated | ok | not run |

- `table_lamp_industrial_01` (`assets/models/decor/table_lamp_industrial_01.glb`): Black pipe lamp with a caged Edison bulb on a wood block.
- `table_lamp_industrial_02` (`assets/models/decor/table_lamp_industrial_02.glb`): Pipe-fitting lamp with an Edison bulb.
- `table_lamp_industrial_03` (`assets/models/decor/table_lamp_industrial_03.glb`): Galvanised pipe lamp with an Edison bulb.

## table_lamp_luxury

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_luxury.blend`.
- Contact sheet: [table_lamp_luxury.jpg](asset_previews/table_lamp_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_luxury_01` | Opal globe lamp | 0.24 × 0.24 × 0.53 | 812 | cylinder | generated | ok | not run |
| `table_lamp_luxury_02` | Gold mushroom lamp | 0.33 × 0.33 × 0.42 | 512 | cylinder | generated | ok | not run |
| `table_lamp_luxury_03` | Globe lamp, black base | 0.24 × 0.24 × 0.53 | 812 | cylinder | generated | ok | not run |

- `table_lamp_luxury_01` (`assets/models/decor/table_lamp_luxury_01.glb`): Marble base, gold stem and an opal glass globe.
- `table_lamp_luxury_02` (`assets/models/decor/table_lamp_luxury_02.glb`): Gold mushroom lamp with an opal dome.
- `table_lamp_luxury_03` (`assets/models/decor/table_lamp_luxury_03.glb`): The globe lamp on a black base.

## table_lamp_midcentury

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_midcentury.blend`.
- Contact sheet: [table_lamp_midcentury.jpg](asset_previews/table_lamp_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_midcentury_01` | Mushroom lamp | 0.36 × 0.36 × 0.38 | 490 | cylinder | generated | ok | not run |
| `table_lamp_midcentury_02` | Teak gourd lamp | 0.33 × 0.33 × 0.50 | 714 | cylinder | generated | ok | not run |
| `table_lamp_midcentury_03` | Mid-century table lamp, teal | 0.36 × 0.36 × 0.38 | 490 | cylinder | generated | ok | not run |

- `table_lamp_midcentury_01` (`assets/models/decor/table_lamp_midcentury_01.glb`): Orange dome mushroom lamp on a white ceramic stem.
- `table_lamp_midcentury_02` (`assets/models/decor/table_lamp_midcentury_02.glb`): Teak gourd lamp with a cream shade.
- `table_lamp_midcentury_03` (`assets/models/decor/table_lamp_midcentury_03.glb`): The ceramic lamp in teal.

## table_lamp_minimal

- Category `decor`, priority P3, room: bedroom, living.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_minimal.blend`.
- Contact sheet: [table_lamp_minimal.jpg](asset_previews/table_lamp_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_minimal_01` | Minimal globe lamp | 0.24 × 0.24 × 0.35 | 596 | cylinder | generated | ok | not run |
| `table_lamp_minimal_02` | Concrete drum lamp | 0.30 × 0.30 × 0.42 | 568 | cylinder | generated | ok | not run |
| `table_lamp_minimal_03` | Minimal globe lamp, ash | 0.24 × 0.24 × 0.35 | 596 | cylinder | generated | ok | not run |

- `table_lamp_minimal_01` (`assets/models/decor/table_lamp_minimal_01.glb`): White glass globe on a short black base.
- `table_lamp_minimal_02` (`assets/models/decor/table_lamp_minimal_02.glb`): Concrete base with a white drum shade.
- `table_lamp_minimal_03` (`assets/models/decor/table_lamp_minimal_03.glb`): White globe on an ash base.

## table_lamp_retro

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_retro.blend`.
- Contact sheet: [table_lamp_retro.jpg](asset_previews/table_lamp_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_retro_01` | 60s lava lamp | 0.22 × 0.22 × 0.55 | 808 | cylinder | generated | ok | not run |
| `table_lamp_retro_02` | 60s mushroom lamp | 0.36 × 0.36 × 0.36 | 452 | cylinder | generated | ok | not run |
| `table_lamp_retro_03` | 60s mushroom lamp, yellow | 0.36 × 0.36 × 0.36 | 452 | cylinder | generated | ok | not run |

- `table_lamp_retro_01` (`assets/models/decor/table_lamp_retro_01.glb`): Chrome lava lamp with glowing blobs.
- `table_lamp_retro_02` (`assets/models/decor/table_lamp_retro_02.glb`): Glossy orange mushroom lamp.
- `table_lamp_retro_03` (`assets/models/decor/table_lamp_retro_03.glb`): The mushroom lamp in yellow.

## table_lamp_rustic

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_rustic.blend`.
- Contact sheet: [table_lamp_rustic.jpg](asset_previews/table_lamp_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_rustic_01` | Crock lamp | 0.34 × 0.34 × 0.50 | 800 | cylinder | generated | ok | not run |
| `table_lamp_rustic_02` | Mason jar lamp | 0.30 × 0.30 × 0.46 | 752 | cylinder | generated | ok | not run |
| `table_lamp_rustic_03` | Rustic table lamp, sage | 0.34 × 0.34 × 0.50 | 800 | cylinder | generated | ok | not run |

- `table_lamp_rustic_01` (`assets/models/decor/table_lamp_rustic_01.glb`): Stoneware crock lamp with a blue band and a linen shade.
- `table_lamp_rustic_02` (`assets/models/decor/table_lamp_rustic_02.glb`): Mason jar lamp with a linen shade.
- `table_lamp_rustic_03` (`assets/models/decor/table_lamp_rustic_03.glb`): The crock lamp in sage.

## table_lamp_scandi

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_scandi.blend`.
- Contact sheet: [table_lamp_scandi.jpg](asset_previews/table_lamp_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_scandi_01` | Scandi ceramic lamp | 0.33 × 0.33 × 0.48 | 728 | cylinder | generated | ok | not run |
| `table_lamp_scandi_02` | Ceramic mushroom lamp | 0.34 × 0.34 × 0.38 | 450 | cylinder | generated | ok | not run |
| `table_lamp_scandi_03` | Mushroom lamp, sage | 0.34 × 0.34 × 0.38 | 450 | cylinder | generated | ok | not run |

- `table_lamp_scandi_01` (`assets/models/decor/table_lamp_scandi_01.glb`): Sage ceramic lamp with a pleated shade.
- `table_lamp_scandi_02` (`assets/models/decor/table_lamp_scandi_02.glb`): White ceramic mushroom lamp.
- `table_lamp_scandi_03` (`assets/models/decor/table_lamp_scandi_03.glb`): Sage ceramic mushroom lamp.

## table_lamp_vintage

- Category `decor`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/decor/table_lamp_vintage.blend`.
- Contact sheet: [table_lamp_vintage.jpg](asset_previews/table_lamp_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `table_lamp_vintage_01` | Leaded glass lamp | 0.45 × 0.45 × 0.54 | 966 | cylinder | generated | ok | not run |
| `table_lamp_vintage_02` | Chrome globe lamp | 0.25 × 0.25 × 0.51 | 1044 | cylinder | generated | ok | not run |
| `table_lamp_vintage_03` | Leaded lamp, blue | 0.45 × 0.45 × 0.54 | 966 | cylinder | generated | ok | not run |

- `table_lamp_vintage_01` (`assets/models/decor/table_lamp_vintage_01.glb`): Dome lamp of green, amber and rose glass on a bronze base.
- `table_lamp_vintage_02` (`assets/models/decor/table_lamp_vintage_02.glb`): Frosted globe on a stepped chrome base.
- `table_lamp_vintage_03` (`assets/models/decor/table_lamp_vintage_03.glb`): The leaded glass lamp in blue and rose.

## teepee

- Category `decor`, priority P4, room: kids room.
- Replaces: (new).
- Blender source: `assets/blender/decor/teepee.blend`.
- Contact sheet: [teepee.jpg](asset_previews/teepee.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `teepee_01` | Play teepee | 1.17 × 1.11 × 1.61 | 1240 | cylinder | generated | ok | not run |

- `teepee_01` (`assets/models/decor/teepee_01.glb`): Linen play tent with five poles, tied-back flaps, bunting, a floor cushion and a teddy.

## throw_blanket

- Category `decor`, priority P3, room: sofas, beds, baskets.
- Replaces: (new).
- Blender source: `assets/blender/decor/throw_blanket.blend`.
- Contact sheet: [throw_blanket.jpg](asset_previews/throw_blanket.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `throw_blanket_01` | Fringed linen throw | 0.50 × 0.44 × 0.07 | 972 | none | generated | ok | not run |
| `throw_blanket_02` | Plaid wool throw | 0.50 × 0.40 × 0.07 | 864 | none | generated | ok | not run |
| `throw_blanket_03` | Rolled knit throw | 0.53 × 0.22 × 0.22 | 1176 | none | generated | ok | not run |
| `throw_blanket_04` | Stacked throws | 0.50 × 0.39 × 0.10 | 1244 | none | generated | ok | not run |

- `throw_blanket_01` (`assets/models/decor/throw_blanket_01.glb`): Folded oatmeal throw with fringed ends.
- `throw_blanket_02` (`assets/models/decor/throw_blanket_02.glb`): Folded rust wool with charcoal and cream checks.
- `throw_blanket_03` (`assets/models/decor/throw_blanket_03.glb`): Chunky cream knit rolled up with cable rings.
- `throw_blanket_04` (`assets/models/decor/throw_blanket_04.glb`): Sage linen folded on a dusty blue waffle throw.

## towel_stand

- Category `decor`, priority P2, room: ensuite, WC.
- Replaces: towel_stand.
- Blender source: `assets/blender/decor/towel_stand.blend`.
- Contact sheet: [towel_stand.jpg](asset_previews/towel_stand.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `towel_stand_01` | Oak ladder towel rail | 0.54 × 0.29 × 0.99 | 876 | box | generated | ok | not run |
| `towel_stand_02` | Brass valet stand | 0.52 × 0.18 × 0.99 | 1424 | box | generated | ok | not run |

- `towel_stand_01` (`assets/models/decor/towel_stand_01.glb`): Oak ladder leaning on the wall with a striped cream towel and a pink hand towel.
- `towel_stand_02` (`assets/models/decor/towel_stand_02.glb`): Freestanding brass stand on a flat foot with two staggered bars, a white and an ochre towel.

## toy

- Category `decor`, priority P3, room: girl's and boy's rooms.
- Replaces: _teddy(), ball_boy.
- Blender source: `assets/blender/decor/toy.blend`.
- Contact sheet: [toy.jpg](asset_previews/toy.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `toy_01` | Teddy bear | 0.31 × 0.30 × 0.42 | 1804 | none | generated | ok | not run |
| `toy_02` | Rocking horse | 0.25 × 0.82 × 0.74 | 1640 | none | generated | ok | not run |
| `toy_03` | Toy blocks | 0.39 × 0.16 × 0.24 | 1028 | none | generated | ok | not run |
| `toy_04` | Wooden toy train | 0.49 × 0.12 × 0.18 | 1820 | none | generated | ok | not run |
| `toy_05` | Dollhouse | 0.56 × 0.32 × 0.60 | 1040 | none | generated | ok | not run |
| `toy_06` | Plush bunny | 0.21 × 0.31 × 0.48 | 1724 | none | generated | ok | not run |

- `toy_01` (`assets/models/decor/toy_01.glb`): Sitting plush bear with a pink ribbon.
- `toy_02` (`assets/models/decor/toy_02.glb`): Small cream rocking horse on curved runners.
- `toy_03` (`assets/models/decor/toy_03.glb`): Pyramid of wooden blocks and a striped ball.
- `toy_04` (`assets/models/decor/toy_04.glb`): Rose engine with a chimney pulling two wagons of coloured blocks.
- `toy_05` (`assets/models/decor/toy_05.glb`): Open-front white dollhouse with two floors, a pink roof and tiny furniture.
- `toy_06` (`assets/models/decor/toy_06.glb`): Sitting pink bunny with long ears, a cotton tail and a sage bow.

## toy_ball

- Category `decor`, priority P3, room: boy.
- Replaces: ball_boy.
- Blender source: `assets/blender/decor/toy_ball.blend`.
- Contact sheet: [toy_ball.jpg](asset_previews/toy_ball.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `toy_ball_01` | Football | 0.22 × 0.22 × 0.23 | 908 | none | generated | ok | not run |
| `toy_ball_02` | Basketball | 0.23 × 0.23 × 0.23 | 1068 | none | generated | ok | not run |
| `toy_ball_03` | Beach ball | 0.24 × 0.22 × 0.24 | 1260 | none | generated | ok | not run |
| `toy_ball_04` | Volleyball | 0.24 × 0.24 × 0.24 | 972 | none | generated | ok | not run |

- `toy_ball_01` (`assets/models/decor/toy_ball_01.glb`): Black and white football.
- `toy_ball_02` (`assets/models/decor/toy_ball_02.glb`): Orange basketball with dark seams.
- `toy_ball_03` (`assets/models/decor/toy_ball_03.glb`): White ball with red, yellow and teal stripes.
- `toy_ball_04` (`assets/models/decor/toy_ball_04.glb`): Cream ball with blue and yellow bands.

## vase

- Category `decor`, priority P3, room: shelves, consoles.
- Replaces: ceramic dressing.
- Blender source: `assets/blender/decor/vase.blend`.
- Contact sheet: [vase.jpg](asset_previews/vase.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `vase_01` | Blue amphora vase | 0.22 × 0.22 × 0.30 | 238 | none | generated | ok | not run |
| `vase_02` | Bud vase trio | 0.30 × 0.12 × 0.26 | 486 | none | generated | ok | not run |
| `vase_03` | Ribbed ochre vase | 0.25 × 0.25 × 0.25 | 830 | none | generated | ok | not run |
| `vase_04` | Ribbed amphora | 0.24 × 0.24 × 0.33 | 1206 | none | generated | ok | not run |
| `vase_05` | Lemon bowl | 0.30 × 0.30 × 0.26 | 1482 | none | generated | ok | not run |

- `vase_01` (`assets/models/decor/vase_01.glb`): Glazed blue belly vase.
- `vase_02` (`assets/models/decor/vase_02.glb`): Three small bottles on an oak tray.
- `vase_03` (`assets/models/decor/vase_03.glb`): Round ribbed vase in warm ochre.
- `vase_04` (`assets/models/decor/vase_04.glb`): Terracotta amphora with ribbing and two loop handles.
- `vase_05` (`assets/models/decor/vase_05.glb`): Footed fluted teal bowl piled with lemons and one leaf.

## wall_art_boho

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_boho.blend`.
- Contact sheet: [wall_art_boho.jpg](asset_previews/wall_art_boho.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_boho_01` | Macramé hanging | 0.80 × 0.05 × 0.95 | 1584 | none | generated | ok | not run |
| `wall_art_boho_02` | Wall baskets | 1.06 × 0.06 × 0.74 | 1080 | none | generated | ok | not run |
| `wall_art_boho_03` | Macrame hanging, jewel beads | 0.80 × 0.05 × 0.95 | 1584 | none | generated | ok | not run |

- `wall_art_boho_01` (`assets/models/decor/wall_art_boho_01.glb`): Macramé wall hanging on a driftwood dowel with beads.
- `wall_art_boho_02` (`assets/models/decor/wall_art_boho_02.glb`): Five woven wall plates.
- `wall_art_boho_03` (`assets/models/decor/wall_art_boho_03.glb`): The hanging with other beads.

## wall_art_classic

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_classic.blend`.
- Contact sheet: [wall_art_classic.jpg](asset_previews/wall_art_classic.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_classic_01` | Gilt landscape | 1.00 × 0.10 × 0.80 | 512 | none | generated | ok | not run |
| `wall_art_classic_02` | Oval portrait | 0.50 × 0.07 × 0.64 | 512 | none | generated | ok | not run |
| `wall_art_classic_03` | Gilt landscape, sunset | 1.00 × 0.10 × 0.80 | 512 | none | generated | ok | not run |

- `wall_art_classic_01` (`assets/models/decor/wall_art_classic_01.glb`): Oil landscape in a deep carved gilt frame.
- `wall_art_classic_02` (`assets/models/decor/wall_art_classic_02.glb`): Oval portrait in a gilt frame.
- `wall_art_classic_03` (`assets/models/decor/wall_art_classic_03.glb`): The landscape with a sunset sky.

## wall_art_industrial

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_industrial.blend`.
- Contact sheet: [wall_art_industrial.jpg](asset_previews/wall_art_industrial.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_industrial_01` | House blueprint | 0.90 × 0.03 × 0.70 | 228 | none | generated | ok | not run |
| `wall_art_industrial_02` | Blueprint print | 0.90 × 0.03 × 0.65 | 336 | none | generated | ok | not run |
| `wall_art_industrial_03` | Industrial print, rust | 0.90 × 0.03 × 0.70 | 228 | none | generated | ok | not run |

- `wall_art_industrial_01` (`assets/models/decor/wall_art_industrial_01.glb`): House blueprint print in a black metal frame.
- `wall_art_industrial_02` (`assets/models/decor/wall_art_industrial_02.glb`): Blueprint print in a black metal frame.
- `wall_art_industrial_03` (`assets/models/decor/wall_art_industrial_03.glb`): The print in rust tones.

## wall_art_luxury

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_luxury.blend`.
- Contact sheet: [wall_art_luxury.jpg](asset_previews/wall_art_luxury.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_luxury_01` | Gallery canvas | 0.90 × 0.05 × 1.10 | 336 | none | generated | ok | not run |
| `wall_art_luxury_02` | Arched gold mirror | 0.70 × 0.04 × 1.25 | 144 | none | generated | ok | not run |
| `wall_art_luxury_03` | Gallery canvas, navy | 0.90 × 0.05 × 1.10 | 336 | none | generated | ok | not run |

- `wall_art_luxury_01` (`assets/models/decor/wall_art_luxury_01.glb`): Large canvas with blush and emerald shapes in a slim gold frame.
- `wall_art_luxury_02` (`assets/models/decor/wall_art_luxury_02.glb`): Arched wall mirror in a gold frame.
- `wall_art_luxury_03` (`assets/models/decor/wall_art_luxury_03.glb`): The canvas with navy and blush shapes.

## wall_art_midcentury

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_midcentury.blend`.
- Contact sheet: [wall_art_midcentury.jpg](asset_previews/wall_art_midcentury.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_midcentury_01` | Abstract circles print | 0.70 × 0.03 × 0.90 | 344 | none | generated | ok | not run |
| `wall_art_midcentury_02` | Starburst clock | 0.80 × 0.05 × 0.70 | 1144 | none | generated | ok | not run |
| `wall_art_midcentury_03` | Mid-century print, recoloured | 0.70 × 0.03 × 0.90 | 344 | none | generated | ok | not run |

- `wall_art_midcentury_01` (`assets/models/decor/wall_art_midcentury_01.glb`): Circles and half-moons print in a walnut frame.
- `wall_art_midcentury_02` (`assets/models/decor/wall_art_midcentury_02.glb`): Walnut and brass starburst wall clock.
- `wall_art_midcentury_03` (`assets/models/decor/wall_art_midcentury_03.glb`): The abstract print in other colours.

## wall_art_minimal

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_minimal.blend`.
- Contact sheet: [wall_art_minimal.jpg](asset_previews/wall_art_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_minimal_01` | Minimal ink arc print | 0.80 × 0.04 × 1.00 | 172 | none | generated | ok | not run |
| `wall_art_minimal_02` | Line drawing | 0.60 × 0.03 × 0.80 | 240 | none | generated | ok | not run |
| `wall_art_minimal_03` | Minimal print, ash frame | 0.80 × 0.04 × 1.00 | 172 | none | generated | ok | not run |

- `wall_art_minimal_01` (`assets/models/decor/wall_art_minimal_01.glb`): Large thin black frame with one ink arc on white. Hangs on a wall; origin at the bottom.
- `wall_art_minimal_02` (`assets/models/decor/wall_art_minimal_02.glb`): A single continuous-line drawing.
- `wall_art_minimal_03` (`assets/models/decor/wall_art_minimal_03.glb`): The block print in an ash frame.

## wall_art_retro

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_retro.blend`.
- Contact sheet: [wall_art_retro.jpg](asset_previews/wall_art_retro.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_retro_01` | 80s memphis print | 0.70 × 0.04 × 0.90 | 572 | none | generated | ok | not run |
| `wall_art_retro_02` | 60s starburst clock | 0.76 × 0.05 × 0.76 | 1440 | none | generated | ok | not run |
| `wall_art_retro_03` | Memphis print, swapped | 0.70 × 0.04 × 0.90 | 572 | none | generated | ok | not run |

- `wall_art_retro_01` (`assets/models/decor/wall_art_retro_01.glb`): Framed print with squiggles, circles, triangles and dots.
- `wall_art_retro_02` (`assets/models/decor/wall_art_retro_02.glb`): Brass starburst wall clock with a walnut face.
- `wall_art_retro_03` (`assets/models/decor/wall_art_retro_03.glb`): The memphis print with colours swapped.

## wall_art_rustic

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_rustic.blend`.
- Contact sheet: [wall_art_rustic.jpg](asset_previews/wall_art_rustic.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_rustic_01` | Eucalyptus wreath | 0.70 × 0.07 × 0.82 | 1120 | none | generated | ok | not run |
| `wall_art_rustic_02` | Plank wreath sign | 0.90 × 0.07 × 0.43 | 832 | none | generated | ok | not run |
| `wall_art_rustic_03` | Wreath sign, white | 0.90 × 0.07 × 0.43 | 832 | none | generated | ok | not run |

- `wall_art_rustic_01` (`assets/models/decor/wall_art_rustic_01.glb`): Eucalyptus wreath hanging from a pine plank on a linen ribbon.
- `wall_art_rustic_02` (`assets/models/decor/wall_art_rustic_02.glb`): Pine plank sign with a painted wreath.
- `wall_art_rustic_03` (`assets/models/decor/wall_art_rustic_03.glb`): White plank sign with a wreath.

## wall_art_scandi

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_scandi.blend`.
- Contact sheet: [wall_art_scandi.jpg](asset_previews/wall_art_scandi.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_scandi_01` | Scandi botanical print | 0.50 × 0.03 × 0.70 | 300 | none | generated | ok | not run |
| `wall_art_scandi_02` | Botanical trio | 0.84 × 0.03 × 0.32 | 936 | none | generated | ok | not run |
| `wall_art_scandi_03` | Scandi print, blue | 0.50 × 0.03 × 0.70 | 300 | none | generated | ok | not run |

- `wall_art_scandi_01` (`assets/models/decor/wall_art_scandi_01.glb`): Botanical leaf print in a slim birch frame.
- `wall_art_scandi_02` (`assets/models/decor/wall_art_scandi_02.glb`): Three small birch-framed botanical prints.
- `wall_art_scandi_03` (`assets/models/decor/wall_art_scandi_03.glb`): The print in dusty blue.

## wall_art_vintage

- Category `decor`, priority P3, room: any wall.
- Replaces: (style library).
- Blender source: `assets/blender/decor/wall_art_vintage.blend`.
- Contact sheet: [wall_art_vintage.jpg](asset_previews/wall_art_vintage.jpg)
- Note: Hangs on a wall; origin at the bottom centre, back at +Y.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_art_vintage_01` | Sunburst mirror | 0.95 × 0.04 × 0.95 | 968 | none | generated | ok | not run |
| `wall_art_vintage_02` | Deco sunrise poster | 0.56 × 0.04 × 0.78 | 320 | none | generated | ok | not run |
| `wall_art_vintage_03` | Sunburst mirror, silver | 0.95 × 0.04 × 0.95 | 968 | none | generated | ok | not run |

- `wall_art_vintage_01` (`assets/models/decor/wall_art_vintage_01.glb`): Round mirror with gilt sunburst rays.
- `wall_art_vintage_02` (`assets/models/decor/wall_art_vintage_02.glb`): Gold-framed poster of a sunrise over stepped hills.
- `wall_art_vintage_03` (`assets/models/decor/wall_art_vintage_03.glb`): The sunburst mirror in silver.

## wall_clock

- Category `decor`, priority P3, room: kitchen, living, study.
- Replaces: (new wall decor).
- Blender source: `assets/blender/decor/wall_clock.blend`.
- Contact sheet: [wall_clock.jpg](asset_previews/wall_clock.jpg)
- Note: Wall mounted, face toward the room.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_clock_01` | Oak wall clock | 0.40 × 0.06 × 0.40 | 844 | none | generated | ok | not run |
| `wall_clock_02` | Sunburst clock | 0.42 × 0.04 × 0.42 | 2396 | none | generated | ok | not run |
| `wall_clock_03` | Station clock | 0.38 × 0.07 × 0.38 | 856 | none | generated | ok | not run |

- `wall_clock_01` (`assets/models/decor/wall_clock_01.glb`): Round oak rim, cream face with tick marks and brass hands.
- `wall_clock_02` (`assets/models/decor/wall_clock_02.glb`): Brass sunburst rays tipped with beads around a small white face.
- `wall_clock_03` (`assets/models/decor/wall_clock_03.glb`): Black rim, white face with bold bars and a terracotta second hand.

## wall_hanging

- Category `decor`, priority P3, room: walls.
- Replaces: (new).
- Blender source: `assets/blender/decor/wall_hanging.blend`.
- Contact sheet: [wall_hanging.jpg](asset_previews/wall_hanging.jpg)
- Note: Hangs flat on a wall; the back is at +Y in Blender.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_hanging_01` | Macrame hanging | 0.62 × 0.03 × 0.83 | 2568 | none | generated | ok | not run |
| `wall_hanging_02` | Arch tapestry | 0.60 × 0.03 × 0.76 | 1140 | none | generated | ok | not run |
| `wall_hanging_03` | Plate wall | 0.65 × 0.02 × 0.56 | 1974 | none | generated | ok | not run |
| `wall_hanging_04` | Pennant garland | 1.20 × 0.01 × 0.23 | 188 | none | generated | ok | not run |

- `wall_hanging_01` (`assets/models/decor/wall_hanging_01.glb`): Cotton macrame on a driftwood dowel.
- `wall_hanging_02` (`assets/models/decor/wall_hanging_02.glb`): Cream weave with rust and ochre arches and tassels.
- `wall_hanging_03` (`assets/models/decor/wall_hanging_03.glb`): Three painted plates in blue, terracotta and sage.
- `wall_hanging_04` (`assets/models/decor/wall_hanging_04.glb`): A swag of little fabric flags.

## wall_mirror

- Category `decor`, priority P2, room: hall, bathrooms, bedrooms.
- Replaces: A09_hall_mirror, vanity mirror.
- Blender source: `assets/blender/decor/wall_mirror.blend`.
- Contact sheet: [wall_mirror.jpg](asset_previews/wall_mirror.jpg)
- Note: Hangs on a wall: its back faces +Y (Godot -Z) like every other asset; origin at the bottom centre.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_mirror_01` | Arched oak mirror | 0.60 × 0.04 × 0.90 | 144 | none | generated | ok | not run |
| `wall_mirror_02` | Round brass mirror | 0.64 × 0.04 × 0.86 | 924 | none | generated | ok | not run |
| `wall_mirror_03` | Rattan sunburst | 0.84 × 0.03 × 0.84 | 892 | none | generated | ok | not run |
| `wall_mirror_04` | Scalloped blush mirror | 0.62 × 0.03 × 0.91 | 1248 | none | generated | ok | not run |

- `wall_mirror_01` (`assets/models/decor/wall_mirror_01.glb`): Tall arched mirror in an oak frame.
- `wall_mirror_02` (`assets/models/decor/wall_mirror_02.glb`): Round brass ring mirror on a leather strap.
- `wall_mirror_03` (`assets/models/decor/wall_mirror_03.glb`): Small round mirror inside long and short rattan rays.
- `wall_mirror_04` (`assets/models/decor/wall_mirror_04.glb`): Oval mirror inside a soft blush scalloped frame.

## wall_shelf

- Category `decor`, priority P3, room: girl, boy, study, kitchen.
- Replaces: shelf_girl, wall shelves.
- Blender source: `assets/blender/decor/wall_shelf.blend`.
- Contact sheet: [wall_shelf.jpg](asset_previews/wall_shelf.jpg)
- Note: Wall mounted: the back (+Z in Godot is the front) goes against the wall.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wall_shelf_01` | Floating oak shelf | 1.00 × 0.24 × 0.26 | 1188 | none | generated | ok | not run |
| `wall_shelf_02` | Two-tier kitchen shelf | 1.00 × 0.23 × 0.54 | 1332 | none | generated | ok | not run |
| `wall_shelf_03` | Cloud shelf | 0.96 × 0.20 × 0.40 | 1856 | none | generated | ok | not run |

- `wall_shelf_01` (`assets/models/decor/wall_shelf_01.glb`): Floating oak board with a row of books, a potted plant and a small photo frame.
- `wall_shelf_02` (`assets/models/decor/wall_shelf_02.glb`): White two-tier shelf with a brass rail and hooks, cups and jars.
- `wall_shelf_03` (`assets/models/decor/wall_shelf_03.glb`): White cloud-shaped back with a pink ledge and three soft balls: for the children's rooms.

## christmas_tree

- Category `plants`, priority P3, room: living, hall.
- Replaces: (new seasonal).
- Blender source: `assets/blender/plants/christmas_tree.blend`.
- Contact sheet: [christmas_tree.jpg](asset_previews/christmas_tree.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `christmas_tree_01` | Fir tree in a basket | 1.24 × 1.21 × 2.12 | 3394 | cylinder | generated | ok | not run |
| `christmas_tree_02` | Tabletop fir | 0.48 × 0.47 × 0.64 | 1332 | cylinder | generated | ok | not run |
| `christmas_tree_03` | Snowy white-pot fir | 1.23 × 1.23 × 2.09 | 5268 | cylinder | generated | ok | not run |
| `christmas_tree_04` | Red and gold classic fir | 1.28 × 1.28 × 2.23 | 5362 | cylinder | generated | ok | not run |
| `christmas_tree_05` | Wooden plank tree | 1.22 × 0.64 × 1.87 | 3492 | cylinder | generated | ok | not run |

- `christmas_tree_01` (`assets/models/plants/christmas_tree_01.glb`): Two-metre layered fir with warm lights, terracotta, brass and pink baubles and a brass star, in a woven basket.
- `christmas_tree_02` (`assets/models/plants/christmas_tree_02.glb`): Small fir in a terracotta pot with a rust ribbon, white and red dots and a brass topper.
- `christmas_tree_03` (`assets/models/plants/christmas_tree_03.glb`): Snow-dusted fir in a white ceramic pot with silver and ice-blue baubles, warm lights and a silver star.
- `christmas_tree_04` (`assets/models/plants/christmas_tree_04.glb`): Tall fir on a red skirt in a red bucket, a gold tinsel spiral, red and gold baubles and a gold star.
- `christmas_tree_05` (`assets/models/plants/christmas_tree_05.glb`): Scandinavian tree of stacked oak planks on a pole with fairy lights, a few baubles and a brass star.

## flower_vase

- Category `plants`, priority P3, room: tables, consoles, nightstands.
- Replaces: _vase() dressing (villa_furniture).
- Blender source: `assets/blender/plants/flower_vase.blend`.
- Contact sheet: [flower_vase.jpg](asset_previews/flower_vase.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `flower_vase_01` | Pink and cream posy | 0.23 × 0.16 × 0.45 | 2894 | none | generated | ok | not run |
| `flower_vase_02` | Tulips in a jar | 0.17 × 0.19 × 0.45 | 670 | none | generated | ok | not run |
| `flower_vase_03` | Meadow jug | 0.25 × 0.24 × 0.40 | 3218 | none | generated | ok | not run |
| `flower_vase_04` | Dried grasses bottle | 0.22 × 0.22 × 0.69 | 698 | none | generated | ok | not run |
| `flower_vase_05` | Sunflower pitcher | 0.28 × 0.22 × 0.52 | 2098 | none | generated | ok | not run |

- `flower_vase_01` (`assets/models/plants/flower_vase_01.glb`): Round white vase with pink and cream flowers.
- `flower_vase_02` (`assets/models/plants/flower_vase_02.glb`): Orange and pink tulips with long leaves.
- `flower_vase_03` (`assets/models/plants/flower_vase_03.glb`): Terracotta jug of small yellow, lilac and cream flowers.
- `flower_vase_04` (`assets/models/plants/flower_vase_04.glb`): Tall cream bottle with soft dried plumes.
- `flower_vase_05` (`assets/models/plants/flower_vase_05.glb`): Three sunflowers in a tin pitcher with a handle and spout.

## garden_tree

- Category `plants`, priority P2, room: garden.
- Replaces: Tree_*.
- Blender source: `assets/blender/plants/garden_tree.blend`.
- Contact sheet: [garden_tree.jpg](asset_previews/garden_tree.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_tree_01` | Round broadleaf tree | 3.05 × 2.92 × 4.38 | 396 | box | generated | ok | not run |
| `garden_tree_02` | Conifer | 2.80 × 2.80 × 4.55 | 212 | box | generated | ok | not run |
| `garden_tree_03` | Birch | 2.44 × 2.16 × 4.70 | 612 | box | generated | ok | not run |
| `garden_tree_04` | Orange tree | 2.52 × 2.53 × 3.83 | 1228 | box | generated | ok | not run |

- `garden_tree_01` (`assets/models/plants/garden_tree_01.glb`): Three soft canopy blobs on a dark trunk.
- `garden_tree_02` (`assets/models/plants/garden_tree_02.glb`): Stacked green cones.
- `garden_tree_03` (`assets/models/plants/garden_tree_03.glb`): White trunk with dark marks and a light crown.
- `garden_tree_04` (`assets/models/plants/garden_tree_04.glb`): Round crown with oranges.

## plant

- Category `plants`, priority P2, room: all rooms.
- Replaces: plant_l1, plant_l2, plant_hall, plant_master, plant_uphall, plant_bath, plant_girl, plant_boy (cacti today).
- Blender source: `assets/blender/plants/plant.blend`.
- Contact sheet: [plant.jpg](asset_previews/plant.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_01` | Fiddle-leaf tree | 0.38 × 0.38 × 0.88 | 816 | cylinder r 0.18 | generated | ok | not run |
| `plant_02` | Snake plant | 0.51 × 0.45 × 0.83 | 756 | cylinder r 0.18 | generated | ok | not run |
| `plant_03` | Leafy basket plant | 0.54 × 0.69 × 0.89 | 964 | cylinder r 0.18 | generated | ok | not run |
| `plant_04` | Little olive tree | 0.54 × 0.51 × 0.91 | 2444 | cylinder r 0.18 | generated | ok | not run |
| `plant_05` | Pothos on a stand | 0.55 × 0.54 × 0.78 | 1356 | cylinder r 0.18 | generated | ok | not run |
| `plant_06` | Bird of paradise | 0.65 × 0.59 × 1.08 | 840 | cylinder r 0.18 | generated | ok | not run |
| `plant_07` | Fiddle-leaf fig | 0.35 × 0.36 × 0.94 | 980 | cylinder r 0.18 | generated | ok | not run |
| `plant_08` | Cactus trio | 0.53 × 0.20 × 0.84 | 1232 | cylinder r 0.18 | generated | ok | not run |

- `plant_01` (`assets/models/plants/plant_01.glb`): Broad leaves up a single stem in a terracotta pot.
- `plant_02` (`assets/models/plants/plant_02.glb`): Tall upright two-tone blades in a white cylinder pot.
- `plant_03` (`assets/models/plants/plant_03.glb`): Wide arching leaves in a woven belly basket.
- `plant_04` (`assets/models/plants/plant_04.glb`): Thin trunk and a round crown of small silvery leaves in a stone pot.
- `plant_05` (`assets/models/plants/plant_05.glb`): Trailing vines from a glazed pot on a splayed wooden stand.
- `plant_06` (`assets/models/plants/plant_06.glb`): Tall stems of big paddle leaves and one orange flower in a terracotta pot.
- `plant_07` (`assets/models/plants/plant_07.glb`): Single trunk with broad dark leaves in a white belly pot.
- `plant_08` (`assets/models/plants/plant_08.glb`): Branched column cactus, a barrel cactus and a small one in a concrete trough, two with flowers.

## plant_boho

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_boho.blend`.
- Contact sheet: [plant_boho.jpg](asset_previews/plant_boho.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_boho_01` | Bird of paradise | 0.84 × 0.85 × 1.64 | 3988 | cylinder | generated | ok | not run |
| `plant_boho_02` | Macrame hanger | 0.56 × 0.57 × 1.43 | 3236 | cylinder | generated | ok | not run |
| `plant_boho_03` | Palm, plum wrap | 0.84 × 0.85 × 1.64 | 3988 | cylinder | generated | ok | not run |

- `plant_boho_01` (`assets/models/plants/plant_boho_01.glb`): Tall palm in a terracotta pot wrapped in macramé.
- `plant_boho_02` (`assets/models/plants/plant_boho_02.glb`): Hanging macramé planter with a trailing pothos.
- `plant_boho_03` (`assets/models/plants/plant_boho_03.glb`): The palm with a plum wrap.

## plant_classic

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_classic.blend`.
- Contact sheet: [plant_classic.jpg](asset_previews/plant_classic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_classic_01` | Palm on a stand | 0.64 × 0.64 × 1.71 | 4512 | cylinder | generated | ok | not run |
| `plant_classic_02` | Boxwood topiary | 0.50 × 0.60 × 1.06 | 1232 | cylinder | generated | ok | not run |
| `plant_classic_03` | Palm on stand, green | 0.64 × 0.64 × 1.71 | 4512 | cylinder | generated | ok | not run |

- `plant_classic_01` (`assets/models/plants/plant_classic_01.glb`): Kentia palm in a blue and white jardinière on a turned stand.
- `plant_classic_02` (`assets/models/plants/plant_classic_02.glb`): Boxwood ball topiary in a stone urn.
- `plant_classic_03` (`assets/models/plants/plant_classic_03.glb`): The palm in a green jardinière.

## plant_industrial

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_industrial.blend`.
- Contact sheet: [plant_industrial.jpg](asset_previews/plant_industrial.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_industrial_01` | Fig in concrete | 0.42 × 0.45 × 1.64 | 800 | cylinder | generated | ok | not run |
| `plant_industrial_02` | Monstera in bucket | 0.92 × 0.94 × 1.13 | 824 | cylinder | generated | ok | not run |
| `plant_industrial_03` | Industrial plant, black pot | 0.42 × 0.45 × 1.64 | 800 | cylinder | generated | ok | not run |

- `plant_industrial_01` (`assets/models/plants/plant_industrial_01.glb`): Fig tree in a tall concrete cylinder.
- `plant_industrial_02` (`assets/models/plants/plant_industrial_02.glb`): Monstera in a galvanised bucket.
- `plant_industrial_03` (`assets/models/plants/plant_industrial_03.glb`): The plant in a black pot.

## plant_luxury

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_luxury.blend`.
- Contact sheet: [plant_luxury.jpg](asset_previews/plant_luxury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_luxury_01` | Olive in white planter | 0.76 × 0.78 × 2.07 | 1740 | cylinder | generated | ok | not run |
| `plant_luxury_02` | Bird of paradise, black | 0.80 × 0.81 × 1.60 | 3316 | cylinder | generated | ok | not run |
| `plant_luxury_03` | Olive, black planter | 0.76 × 0.78 × 2.07 | 1740 | cylinder | generated | ok | not run |

- `plant_luxury_01` (`assets/models/plants/plant_luxury_01.glb`): Olive tree in a tall white planter on a gold ring.
- `plant_luxury_02` (`assets/models/plants/plant_luxury_02.glb`): Bird of paradise in a black planter with a gold rim.
- `plant_luxury_03` (`assets/models/plants/plant_luxury_03.glb`): The olive tree in a black planter.

## plant_midcentury

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_midcentury.blend`.
- Contact sheet: [plant_midcentury.jpg](asset_previews/plant_midcentury.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_midcentury_01` | Monstera on a stand | 1.07 × 1.05 × 1.49 | 1044 | cylinder | generated | ok | not run |
| `plant_midcentury_02` | Fiddle fig on legs | 0.45 × 0.39 × 1.70 | 944 | cylinder | generated | ok | not run |
| `plant_midcentury_03` | Fiddle fig, mustard pot | 0.45 × 0.39 × 1.70 | 944 | cylinder | generated | ok | not run |

- `plant_midcentury_01` (`assets/models/plants/plant_midcentury_01.glb`): Monstera in a white pot on a walnut tripod plant stand.
- `plant_midcentury_02` (`assets/models/plants/plant_midcentury_02.glb`): Fiddle leaf fig in a planter on walnut legs.
- `plant_midcentury_03` (`assets/models/plants/plant_midcentury_03.glb`): Fiddle leaf fig in a mustard planter.

## plant_minimal

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_minimal.blend`.
- Contact sheet: [plant_minimal.jpg](asset_previews/plant_minimal.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_minimal_01` | Snake plant | 0.32 × 0.32 × 1.08 | 284 | cylinder | generated | ok | not run |
| `plant_minimal_02` | Snake plant, concrete | 0.35 × 0.38 × 1.43 | 1104 | cylinder | generated | ok | not run |
| `plant_minimal_03` | Snake plant, black | 0.35 × 0.38 × 1.43 | 1104 | cylinder | generated | ok | not run |

- `plant_minimal_01` (`assets/models/plants/plant_minimal_01.glb`): Tall snake plant in a white cylinder pot.
- `plant_minimal_02` (`assets/models/plants/plant_minimal_02.glb`): Snake plant in a tall concrete cylinder.
- `plant_minimal_03` (`assets/models/plants/plant_minimal_03.glb`): Snake plant in a black cylinder.

## plant_retro

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_retro.blend`.
- Contact sheet: [plant_retro.jpg](asset_previews/plant_retro.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_retro_01` | 50s snake plant | 0.35 × 0.36 × 1.62 | 1312 | cylinder | generated | ok | not run |
| `plant_retro_02` | 60s planter on legs | 0.37 × 0.34 × 1.56 | 944 | cylinder | generated | ok | not run |
| `plant_retro_03` | Snake plant, avocado pot | 0.35 × 0.36 × 1.62 | 1312 | cylinder | generated | ok | not run |

- `plant_retro_01` (`assets/models/plants/plant_retro_01.glb`): Snake plant in an orange pot on a three-leg wire stand.
- `plant_retro_02` (`assets/models/plants/plant_retro_02.glb`): Fiddle-leaf fig in a white planter on walnut legs.
- `plant_retro_03` (`assets/models/plants/plant_retro_03.glb`): The snake plant in an avocado pot.

## plant_rustic

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_rustic.blend`.
- Contact sheet: [plant_rustic.jpg](asset_previews/plant_rustic.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_rustic_01` | Olive in a bucket | 0.55 × 0.57 × 1.53 | 1652 | cylinder | generated | ok | not run |
| `plant_rustic_02` | Lavender crate | 0.42 × 0.28 × 0.58 | 1108 | cylinder | generated | ok | not run |
| `plant_rustic_03` | White heather crate | 0.42 × 0.28 × 0.58 | 1108 | cylinder | generated | ok | not run |

- `plant_rustic_01` (`assets/models/plants/plant_rustic_01.glb`): Little olive tree in a galvanised bucket.
- `plant_rustic_02` (`assets/models/plants/plant_rustic_02.glb`): Lavender in a wooden crate.
- `plant_rustic_03` (`assets/models/plants/plant_rustic_03.glb`): White flowering plant in a crate.

## plant_scandi

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_scandi.blend`.
- Contact sheet: [plant_scandi.jpg](asset_previews/plant_scandi.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_scandi_01` | Fiddle leaf fig | 0.47 × 0.47 × 1.62 | 1120 | cylinder | generated | ok | not run |
| `plant_scandi_02` | Olive in white pot | 0.62 × 0.73 × 1.65 | 1704 | cylinder | generated | ok | not run |
| `plant_scandi_03` | Scandi plant, white pot | 0.47 × 0.47 × 1.62 | 1120 | cylinder | generated | ok | not run |

- `plant_scandi_01` (`assets/models/plants/plant_scandi_01.glb`): Fiddle leaf fig in a seagrass basket.
- `plant_scandi_02` (`assets/models/plants/plant_scandi_02.glb`): Olive tree in a white ceramic pot.
- `plant_scandi_03` (`assets/models/plants/plant_scandi_03.glb`): The tall plant in a white pot.

## plant_vintage

- Category `plants`, priority P3, room: living, bedroom.
- Replaces: (style library).
- Blender source: `assets/blender/plants/plant_vintage.blend`.
- Contact sheet: [plant_vintage.jpg](asset_previews/plant_vintage.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `plant_vintage_01` | Plant on a column | 0.79 × 0.77 × 1.68 | 1340 | cylinder | generated | ok | not run |
| `plant_vintage_02` | Fern on iron stand | 0.64 × 0.65 × 0.86 | 2750 | cylinder | generated | ok | not run |
| `plant_vintage_03` | Column plant, walnut | 0.79 × 0.77 × 1.68 | 1340 | cylinder | generated | ok | not run |

- `plant_vintage_01` (`assets/models/plants/plant_vintage_01.glb`): Leafy plant in a green urn on a fluted column.
- `plant_vintage_02` (`assets/models/plants/plant_vintage_02.glb`): Trailing fern on a black wrought iron tripod.
- `plant_vintage_03` (`assets/models/plants/plant_vintage_03.glb`): The plant on a walnut column in a rose urn.

## planter

- Category `plants`, priority P2, room: terrace, pergola, pool deck.
- Replaces: PergolaPot, PotPlant (villa_garden_extras.gd).
- Blender source: `assets/blender/plants/planter.blend`.
- Contact sheet: [planter.jpg](asset_previews/planter.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `planter_01` | Urn with ball shrub | 0.59 × 0.60 × 0.99 | 1640 | cylinder r 0.25 | generated | ok | not run |
| `planter_02` | Lavender trough | 0.91 × 0.37 × 0.83 | 2852 | cylinder r 0.25 | generated | ok | not run |
| `planter_03` | Concrete palm pot | 1.14 × 0.93 × 1.00 | 436 | cylinder r 0.25 | generated | ok | not run |
| `planter_04` | Raised herb bed | 1.00 × 0.51 × 0.95 | 4152 | cylinder r 0.25 | generated | ok | not run |

- `planter_01` (`assets/models/plants/planter_01.glb`): Tall terracotta urn with a clipped round shrub.
- `planter_02` (`assets/models/plants/planter_02.glb`): Teak trough planter full of lavender spikes.
- `planter_03` (`assets/models/plants/planter_03.glb`): Plain concrete cylinder with a small palm.
- `planter_04` (`assets/models/plants/planter_04.glb`): Cedar raised bed on legs with rosemary, basil and flowering chives and a little plant label.

## bbq

- Category `outdoor`, priority P1, room: terrace.
- Replaces: _barbecue() in villa_garden_extras.gd.
- Blender source: `assets/blender/outdoor/bbq.blend`.
- Contact sheet: [bbq.jpg](asset_previews/bbq.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bbq_01` | Gas grill cart | 1.40 × 0.61 × 1.23 | 1232 | box | generated | ok | not run |
| `bbq_02` | Terracotta kettle grill | 0.73 × 0.64 × 1.17 | 1276 | box | generated | ok | not run |
| `bbq_03` | Brick and stone barbecue | 1.46 × 0.69 × 1.90 | 1004 | box | generated | ok | not run |
| `bbq_04` | Kamado grill table | 1.40 × 0.66 × 1.15 | 2064 | box | generated | ok | not run |

- `bbq_01` (`assets/models/outdoor/bbq_01.glb`): Black cart with stainless doors, side shelves, knobs, rounded hood and wheels.
- `bbq_02` (`assets/models/outdoor/bbq_02.glb`): Round kettle and lid on three legs with an ash pan and a wooden handle.
- `bbq_03` (`assets/models/outdoor/bbq_03.glb`): Built-in brick base with a wood store, glowing grill, stone chimney hood and teak shelf.
- `bbq_04` (`assets/models/outdoor/bbq_04.glb`): Sage ceramic egg grill set into a teak table with side boards and a tool jar.

## bird_bath

- Category `outdoor`, priority P3, room: garden.
- Replaces: (new garden decor).
- Blender source: `assets/blender/outdoor/bird_bath.blend`.
- Contact sheet: [bird_bath.jpg](asset_previews/bird_bath.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `bird_bath_01` | Stone bird bath | 0.50 × 0.50 × 0.80 | 1182 | cylinder | generated | ok | not run |
| `bird_bath_02` | Ceramic tripod bird bath | 0.50 × 0.50 × 0.70 | 1216 | cylinder | generated | ok | not run |

- `bird_bath_01` (`assets/models/outdoor/bird_bath_01.glb`): Turned stone plinth, baluster and basin with water and a little robin on the rim.
- `bird_bath_02` (`assets/models/outdoor/bird_bath_02.glb`): Glazed teal bowl with water and pebbles on a black metal tripod.

## dog_house

- Category `outdoor`, priority P3, room: garden.
- Replaces: dog house in villa_garden_extras.gd (model only).
- Blender source: `assets/blender/outdoor/dog_house.blend`.
- Contact sheet: [dog_house.jpg](asset_previews/dog_house.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `dog_house_01` | Sage pitched-roof kennel | 1.04 × 1.28 × 1.07 | 856 | box | generated | ok | not run |
| `dog_house_02` | Modern slatted kennel | 1.15 × 1.30 × 0.82 | 4880 | box | generated | ok | not run |

- `dog_house_01` (`assets/models/outdoor/dog_house_01.glb`): Sage painted clapboard kennel with a terracotta roof, arched door, and a name plate.
- `dog_house_02` (`assets/models/outdoor/dog_house_02.glb`): Oak slat walls on a white base with black legs, flat charcoal roof and an ochre cushion inside.

## fire_table

- Category `outdoor`, priority P2, room: pergola, terrace.
- Replaces: pergola fire table.
- Blender source: `assets/blender/outdoor/fire_table.blend`.
- Contact sheet: [fire_table.jpg](asset_previews/fire_table.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `fire_table_01` | Concrete fire table | 1.04 × 1.04 × 0.65 | 1814 | box | generated | ok | not run |
| `fire_table_02` | Rust fire bowl | 0.96 × 0.96 × 0.64 | 1072 | box | generated | ok | not run |

- `fire_table_01` (`assets/models/outdoor/fire_table_01.glb`): Square concrete table with a black burner tray, lava stones and low flames.
- `fire_table_02` (`assets/models/outdoor/fire_table_02.glb`): Wide rust-coloured bowl on three black legs with crossed logs and flames.

## fountain

- Category `outdoor`, priority P3, room: garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/fountain.blend`.
- Contact sheet: [fountain.jpg](asset_previews/fountain.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `fountain_01` | Tiered stone fountain | 1.52 × 1.52 × 1.36 | 1722 | cylinder | generated | ok | not run |

- `fountain_01` (`assets/models/outdoor/fountain_01.glb`): Two-tier stone fountain with water in the basins, falling streams and ripples.

## garden_armchair

- Category `outdoor`, priority P2, room: lounge corner, pool deck.
- Replaces: (new seat type).
- Blender source: `assets/blender/outdoor/garden_armchair.blend`.
- Contact sheet: [garden_armchair.jpg](asset_previews/garden_armchair.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_armchair_01` | Rattan bowl chair | 0.80 × 0.80 × 0.88 | 1194 | box | generated | ok | not run |
| `garden_armchair_02` | Sage Adirondack chair | 0.83 × 0.82 × 0.97 | 1768 | box | generated | ok | not run |

- `garden_armchair_01` (`assets/models/outdoor/garden_armchair_01.glb`): Rattan bowl on a pedestal with a cream cushion and a striped back pad.
- `garden_armchair_02` (`assets/models/outdoor/garden_armchair_02.glb`): Painted slatted chair with a fan back and wide armrests.

## garden_chair

- Category `outdoor`, priority P2, room: pergola, balcony.
- Replaces: picnic benches, balcony_chair1-2.
- Blender source: `assets/blender/outdoor/garden_chair.blend`.
- Contact sheet: [garden_chair.jpg](asset_previews/garden_chair.jpg)
- Anchors: seat_height 0.45 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_chair_01` | Folding bistro chair | 0.44 × 0.44 × 0.89 | 976 | box | generated | ok | not run |
| `garden_chair_02` | Woven cord chair | 0.47 × 0.50 × 0.83 | 680 | box | generated | ok | not run |
| `garden_chair_03` | Cream cafe chair | 0.51 × 0.50 × 0.77 | 472 | box | generated | ok | not run |

- `garden_chair_01` (`assets/models/outdoor/garden_chair_01.glb`): Black metal X frame with teak seat and back slats.
- `garden_chair_02` (`assets/models/outdoor/garden_chair_02.glb`): Sage tube frame with cream cord seat and back and a terracotta pad.
- `garden_chair_03` (`assets/models/outdoor/garden_chair_03.glb`): Rounded cream seat with a curved low back on tapered legs.

## garden_gnome

- Category `outdoor`, priority P5, room: garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/garden_gnome.blend`.
- Contact sheet: [garden_gnome.jpg](asset_previews/garden_gnome.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_gnome_01` | Garden gnome | 0.21 × 0.20 × 0.43 | 1320 | none | generated | ok | not run |

- `garden_gnome_01` (`assets/models/outdoor/garden_gnome_01.glb`): Little gnome with a red hat, white beard and a lantern.

## garden_lantern

- Category `outdoor`, priority P3, room: pergola, paths, terrace.
- Replaces: Lantern (pergola dressing).
- Blender source: `assets/blender/outdoor/garden_lantern.blend`.
- Contact sheet: [garden_lantern.jpg](asset_previews/garden_lantern.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_lantern_01` | Box candle lantern | 0.24 × 0.24 × 0.55 | 508 | none | generated | ok | not run |
| `garden_lantern_02` | Woven rattan lantern | 0.30 × 0.28 × 0.49 | 1240 | none | generated | ok | not run |
| `garden_lantern_03` | Stone path light | 0.32 × 0.30 × 0.55 | 276 | none | generated | ok | not run |
| `garden_lantern_04` | Paper lantern post | 0.73 × 0.24 × 1.52 | 1844 | none | generated | ok | not run |

- `garden_lantern_01` (`assets/models/outdoor/garden_lantern_01.glb`): Black metal frame, glass sides and a lit candle.
- `garden_lantern_02` (`assets/models/outdoor/garden_lantern_02.glb`): Glowing rounded core inside rattan ribs with a leather loop.
- `garden_lantern_03` (`assets/models/outdoor/garden_lantern_03.glb`): Small stone pagoda light with glowing windows.
- `garden_lantern_04` (`assets/models/outdoor/garden_lantern_04.glb`): Teak post with a curved arm holding three glowing paper lanterns.

## garden_lounger

- Category `outdoor`, priority P1, room: pool deck.
- Replaces: _lounger() in villa_exterior.gd.
- Blender source: `assets/blender/outdoor/garden_lounger.blend`.
- Contact sheet: [garden_lounger.jpg](asset_previews/garden_lounger.jpg)
- Note: Length runs along Y with the head at +Y; the live loungers lie along X with feet toward +X (rotate 90 degrees).

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_lounger_01` | Teak lounger | 0.66 × 1.95 × 0.97 | 2396 | box | generated | ok | not run |
| `garden_lounger_02` | Rattan daybed lounger | 0.70 × 1.95 × 0.78 | 1128 | box | generated | ok | not run |
| `garden_lounger_03` | Sling deck lounger | 0.61 × 1.87 × 0.87 | 458 | box | generated | ok | not run |
| `garden_lounger_04` | Curved resin lounger | 0.68 × 1.94 × 0.94 | 2692 | box | generated | ok | not run |

- `garden_lounger_01` (`assets/models/outdoor/garden_lounger_01.glb`): Slatted teak lounger with raised back, cream pad, striped head pillow and wheels.
- `garden_lounger_02` (`assets/models/outdoor/garden_lounger_02.glb`): Woven rattan base with curved sides and a thick sage mattress.
- `garden_lounger_03` (`assets/models/outdoor/garden_lounger_03.glb`): White metal frame with a striped canvas sling and a head pillow.
- `garden_lounger_04` (`assets/models/outdoor/garden_lounger_04.glb`): White curved lounger body with back wheels and a segmented sage cushion.

## garden_sofa

- Category `outdoor`, priority P1, room: lounge corner, pergola.
- Replaces: _sofa_block() lounge corner.
- Blender source: `assets/blender/outdoor/garden_sofa.blend`.
- Contact sheet: [garden_sofa.jpg](asset_previews/garden_sofa.jpg)
- Anchors: seat_height 0.42 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_sofa_01` | Rattan garden sofa | 2.00 × 0.86 × 0.89 | 3172 | box | generated | ok | not run |
| `garden_sofa_02` | Teak slatted sofa | 2.00 × 0.80 × 0.86 | 2724 | box | generated | ok | not run |
| `garden_sofa_03` | Low lounge sofa | 2.00 × 0.90 × 0.76 | 1064 | box | generated | ok | not run |
| `garden_sofa_04` | Pallet sofa | 2.00 × 0.89 × 0.84 | 4800 | box | generated | ok | not run |

- `garden_sofa_01` (`assets/models/outdoor/garden_sofa_01.glb`): Woven rattan frame with cream seat and back cushions and a striped pillow.
- `garden_sofa_02` (`assets/models/outdoor/garden_sofa_02.glb`): Slatted teak bench-sofa with a striped seat pad and two pillows.
- `garden_sofa_03` (`assets/models/outdoor/garden_sofa_03.glb`): Charcoal tube frame with deep sage cushions and an ochre pillow.
- `garden_sofa_04` (`assets/models/outdoor/garden_sofa_04.glb`): Two stacked light-wood pallets and a pallet back with thick cream, striped and terracotta cushions.

## garden_swing

- Category `outdoor`, priority P2, room: garden lawn, pergola.
- Replaces: (new garden seat).
- Blender source: `assets/blender/outdoor/garden_swing.blend`.
- Contact sheet: [garden_swing.jpg](asset_previews/garden_swing.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_swing_01` | A-frame swing bench | 2.04 × 1.18 × 2.01 | 1632 | box | generated | ok | not run |
| `garden_swing_02` | Rattan egg chair | 0.84 × 0.96 × 1.98 | 1412 | box | generated | ok | not run |

- `garden_swing_01` (`assets/models/outdoor/garden_swing_01.glb`): White A-frame with a hanging bench on chains, linen seat cushion and two pillows.
- `garden_swing_02` (`assets/models/outdoor/garden_swing_02.glb`): Open-fronted rattan egg chair hanging from a curved black stand, cream and striped cushions.

## garden_table

- Category `outdoor`, priority P2, room: pergola, balcony, terrace.
- Replaces: picnic_table, balcony_table, lounger side table.
- Blender source: `assets/blender/outdoor/garden_table.blend`.
- Contact sheet: [garden_table.jpg](asset_previews/garden_table.jpg)
- Anchors: top_height 0.74 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `garden_table_01` | Teak dining table | 1.60 × 0.89 × 0.78 | 1656 | box | generated | ok | not run |
| `garden_table_02` | Mosaic bistro table | 0.90 × 0.90 × 0.76 | 1260 | box | generated | ok | not run |
| `garden_table_03` | Picnic table | 1.80 × 1.55 × 0.76 | 1268 | box | generated | ok | not run |
| `garden_table_04` | White lattice oval table | 1.60 × 0.90 × 0.77 | 2272 | box | generated | ok | not run |

- `garden_table_01` (`assets/models/outdoor/garden_table_01.glb`): 1.6 m slatted teak table with a parasol collar.
- `garden_table_02` (`assets/models/outdoor/garden_table_02.glb`): Round tiled top in terracotta, blue, cream, ochre and sage on a tripod base.
- `garden_table_03` (`assets/models/outdoor/garden_table_03.glb`): Light wood picnic table with attached benches and A-frame legs.
- `garden_table_04` (`assets/models/outdoor/garden_table_04.glb`): White cast-metal oval table with a lattice top, curved legs and a ring stretcher.

## hammock

- Category `outdoor`, priority P3, room: garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/hammock.blend`.
- Contact sheet: [hammock.jpg](asset_previews/hammock.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `hammock_01` | Hammock on a stand | 2.99 × 0.92 × 1.22 | 1720 | box | generated | ok | not run |

- `hammock_01` (`assets/models/outdoor/hammock_01.glb`): Striped fabric hammock with a pillow on a curved teak stand.

## mailbox

- Category `outdoor`, priority P5, room: front garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/mailbox.blend`.
- Contact sheet: [mailbox.jpg](asset_previews/mailbox.jpg)
- Note: Model only; no mail logic.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `mailbox_01` | Post mailbox | 0.22 × 0.46 × 1.42 | 348 | box | generated | ok | not run |

- `mailbox_01` (`assets/models/outdoor/mailbox_01.glb`): Round-topped sage mailbox with a red flag on a white post.

## outdoor_rug

- Category `outdoor`, priority P3, room: pergola, terrace, balcony.
- Replaces: pergola outdoor rug.
- Blender source: `assets/blender/outdoor/outdoor_rug.blend`.
- Contact sheet: [outdoor_rug.jpg](asset_previews/outdoor_rug.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `outdoor_rug_01` | Striped jute rug | 2.00 × 3.14 × 0.01 | 888 | none | generated | ok | not run |
| `outdoor_rug_02` | Round braided rug | 2.02 × 2.02 × 0.02 | 3244 | none | generated | ok | not run |
| `outdoor_rug_03` | Diamond pattern rug | 2.00 × 3.00 × 0.02 | 312 | none | generated | ok | not run |

- `outdoor_rug_01` (`assets/models/outdoor/outdoor_rug_01.glb`): Natural rug with terracotta, cream and sage stripes and fringed ends.
- `outdoor_rug_02` (`assets/models/outdoor/outdoor_rug_02.glb`): Two-metre round rug in sage and cream rings.
- `outdoor_rug_03` (`assets/models/outdoor/outdoor_rug_03.glb`): Cream rug with a terracotta border and alternating ochre and sage diamonds.

## parasol

- Category `outdoor`, priority P3, room: pool deck, terrace.
- Replaces: lounger side table parasol.
- Blender source: `assets/blender/outdoor/parasol.blend`.
- Contact sheet: [parasol.jpg](asset_previews/parasol.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `parasol_01` | Market parasol | 2.00 × 2.00 × 2.29 | 756 | cylinder r 0.25 (base only) | generated | ok | not run |
| `parasol_02` | Cantilever parasol | 1.80 × 2.25 × 2.32 | 368 | cylinder r 0.25 (base only) | generated | ok | not run |
| `parasol_03` | Straw parasol | 2.22 × 1.92 × 2.30 | 516 | cylinder r 0.25 (base only) | generated | ok | not run |

- `parasol_01` (`assets/models/outdoor/parasol_01.glb`): Round cream canopy with a striped fringe on a teak pole.
- `parasol_02` (`assets/models/outdoor/parasol_02.glb`): Square striped canopy offset from a charcoal post on a cross base.
- `parasol_03` (`assets/models/outdoor/parasol_03.glb`): Three tiers of hexagonal thatched straw on a teak pole with a concrete base.

## park_bench

- Category `outdoor`, priority P2, room: garden, park, pergola.
- Replaces: park benches, picnic benches.
- Blender source: `assets/blender/outdoor/park_bench.blend`.
- Contact sheet: [park_bench.jpg](asset_previews/park_bench.jpg)
- Anchors: seat_height 0.45 m.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `park_bench_01` | Cast-iron park bench | 1.60 × 0.62 × 0.85 | 1740 | box | generated | ok | not run |
| `park_bench_02` | Teak garden bench | 1.55 × 0.64 × 0.92 | 3656 | box | generated | ok | not run |
| `park_bench_03` | Stone and plank bench | 1.60 × 0.45 × 0.53 | 548 | box | generated | ok | not run |

- `park_bench_01` (`assets/models/outdoor/park_bench_01.glb`): Black scrolled cast-iron ends with teak slats on the seat and the reclined back.
- `park_bench_02` (`assets/models/outdoor/park_bench_02.glb`): Teak bench with curved arms, a slatted back and a striped seat cushion.
- `park_bench_03` (`assets/models/outdoor/park_bench_03.glb`): Backless bench: a thick teak plank on two stone blocks with an ochre cushion.

## potting_bench

- Category `outdoor`, priority P4, room: garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/potting_bench.blend`.
- Contact sheet: [potting_bench.jpg](asset_previews/potting_bench.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `potting_bench_01` | Potting bench | 1.20 × 0.50 × 1.45 | 5096 | box | generated | ok | not run |

- `potting_bench_01` (`assets/models/outdoor/potting_bench_01.glb`): Potting bench with herb pots on a back shelf, a seed tray, tools and stacked pots.

## rose_arch

- Category `outdoor`, priority P3, room: garden path.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/rose_arch.blend`.
- Contact sheet: [rose_arch.jpg](asset_previews/rose_arch.jpg)
- Note: Walk-through: give it side colliders only if needed.

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `rose_arch_01` | Rose arch | 1.48 × 0.73 × 2.40 | 13256 | none | generated | ok | not run |

- `rose_arch_01` (`assets/models/outdoor/rose_arch_01.glb`): Black iron garden arch smothered in climbing roses in pink and cream.

## snowman

- Category `outdoor`, priority P3, room: front garden.
- Replaces: (new seasonal).
- Blender source: `assets/blender/outdoor/snowman.blend`.
- Contact sheet: [snowman.jpg](asset_previews/snowman.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `snowman_01` | Top-hat snowman | 1.48 × 0.76 × 1.68 | 2180 | cylinder | generated | ok | not run |
| `snowman_02` | Beanie snowman with a broom | 1.48 × 0.79 × 1.26 | 2210 | cylinder | generated | ok | not run |
| `snowman_03` | Earmuff snowman | 1.38 × 0.68 × 1.40 | 2580 | cylinder | generated | ok | not run |

- `snowman_01` (`assets/models/outdoor/snowman_01.glb`): Three snowballs, black top hat with a red band, red scarf, coal eyes and buttons, carrot nose, stick arms.
- `snowman_02` (`assets/models/outdoor/snowman_02.glb`): Two snowballs, green knitted beanie with a pompom, striped scarf, coal smile, holding a broom.
- `snowman_03` (`assets/models/outdoor/snowman_03.glb`): Three snowballs, pink earmuffs, a blue striped scarf, red buttons and blue mittens on raised arms.

## watering_can

- Category `outdoor`, priority P4, room: garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/watering_can.blend`.
- Contact sheet: [watering_can.jpg](asset_previews/watering_can.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `watering_can_01` | Zinc watering can | 0.56 × 0.22 × 0.35 | 782 | box | generated | ok | not run |

- `watering_can_01` (`assets/models/outdoor/watering_can_01.glb`): Galvanised watering can with a long spout and rose head.

## wheelbarrow

- Category `outdoor`, priority P4, room: garden.
- Replaces: (new).
- Blender source: `assets/blender/outdoor/wheelbarrow.blend`.
- Contact sheet: [wheelbarrow.jpg](asset_previews/wheelbarrow.jpg)

| Id | Name | Size W×D×H | Tris | Collision | Status | Blender | Godot |
|---|---|---|---|---|---|---|---|
| `wheelbarrow_01` | Wheelbarrow of flowers | 0.65 × 1.67 × 0.65 | 3696 | box | generated | ok | not run |

- `wheelbarrow_01` (`assets/models/outdoor/wheelbarrow_01.glb`): Wooden wheelbarrow carrying three terracotta pots of flowers.
