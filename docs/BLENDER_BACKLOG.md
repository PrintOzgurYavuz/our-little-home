# Blender model backlog

What can still be modelled for the villa and the garden, product by
product, in the order it will be built. This is the work queue: the
builder takes the first unticked line, models it, validates it, and ticks
it here.

- Rules for every model: the same as the library. See
  [BLENDER_ASSET_VARIATION_PLAN.md](BLENDER_ASSET_VARIATION_PLAN.md) §7:
  - front faces −Y in Blender (+Z in Godot);
  - origin at the bottom centre;
  - one mesh;
  - shared palette materials;
  - size within the family tolerance.
- Nothing here is placed in the villa. Only files are added: a `.blend`,
  GLBs, a contact sheet and manifest entries.
- How to build a family:
  ```
  blender -b --factory-startup --python assets/blender/scripts/build_library.py -- <family>
  ```
  Then run `verify_exports.py`, Godot `--import`, the
  `asset_library_test` and `write_catalog.py`, and look at the contact
  sheet.
- Status marks:
  - `[ ]` to do;
  - `[x]` built and validated;
  - `[-]` dropped (the reason is written next to it).

Priority, from the top:
1. Pieces that are in the villa but have **no model of their own yet**
   (procedural boxes or KayKit stand-ins).
2. **More variants of the big P1 pieces** the player sees all the time.
3. Bathrooms and the garden.
4. Special props.
5. P2 and P3 variants.
6. Seasonal extras.

---

## Batch 7 — living and bedroom pieces with no model yet

### sideboard (living `sideboard`, 1.60×0.45×0.75) — new family
- [x] `sideboard_01` Oak sideboard: four slatted doors on tapered legs, brass pulls.
- [x] `sideboard_02` Walnut credenza: two doors and three drawers, hairpin legs, low and long.
- [x] `sideboard_03` Cream painted buffet: two glass doors over drawers, turned feet.

### side_table (`side_table_study`, `side_table_uphall`, 0.45×0.45×0.50) — new family
- [x] `side_table_01` Round oak side table: tripod legs and a lower shelf.
- [x] `side_table_02` Drum table: rattan barrel with a wooden lid.
- [x] `side_table_03` C-shaped metal side table with a walnut top.

### bed_bench (`bench_master`, 1.60×0.45×0.45) — new family
- [x] `bed_bench_01` Upholstered linen bench with button tufting, wooden legs.
- [x] `bed_bench_02` Oak slat bench with a rolled cushion.
- [x] `bed_bench_03` Storage ottoman bench: velvet lid, plinth base.

## Batch 8 — hall and wall pieces

### shoe_bench (`shoe_bench`, 1.00×0.40×0.45) — new family
- [x] `shoe_bench_01` Bench with a cushion top and two open shoe shelves.
- [x] `shoe_bench_02` Oak bench with three wicker baskets.

### wall_shelf (`shelf_girl`, wall shelves, 1.00×0.25×0.30) — new family
- [x] `wall_shelf_01` Floating oak shelf with books and a small plant.
- [x] `wall_shelf_02` Two-tier white shelf with a rail and hooks.
- [x] `wall_shelf_03` Cloud shelf for a child's room: soft wave outline.

### wall_clock (new, 0.40 Ø × 0.05) — new family
- [x] `wall_clock_01` Round oak clock with a cream face and brass hands.
- [x] `wall_clock_02` Sunburst brass clock.
- [x] `wall_clock_03` Minimal black station clock.

## Batch 9 — living room P1 variants

- [x] `sofa_05` Terracotta corduroy sofa: three channel cushions, low arms, wooden plinth.
- [x] `sofa_06` Leather chesterfield-style sofa: tufted rolled arms and back, turned feet.
- [x] `armchair_05` Pink bouclé shell chair on a swivel disc base.
- [x] `armchair_06` Leather sling chair: wooden frame and leather seat.
- [x] `coffee_table_04` Round travertine (stone) table: a drum pedestal.
- [x] `coffee_table_05` Nesting pair: an oak round table and a smaller black one.

## Batch 10 — bedroom P1 variants

- [x] `bed_double_05` Navy velvet wingback bed with brass studs (changed: a cane headboard already exists as `bed_double_03`).
- [x] `bed_double_06` Four-poster bed with a light wood canopy frame.
- [x] `bed_single_04` Montessori floor bed with low rails (changed: the house-frame bed already exists as `bed_single_01`).
- [x] `bed_single_05` Spindle daybed with a back and side rails, bolster pillows.
- [x] `nightstand_04` Floating-look nightstand: one drawer, rounded corners, brass legs.

## Batch 11 — kitchen and dining P1 variants

- [x] `dining_table_04` Ash sawhorse table with X-crossed frames (changed: a 2.4 m table cannot stand on one tulip base, and two pedestals already exist as `dining_table_03`).
- [x] `dining_table_05` Steel-frame table with a chunky oak top (changed: a trestle table already exists as `dining_table_02`).
- [x] `dining_chair_05` Sage ladder-back chair with a rush seat (changed: a spindle chair already exists as `dining_chair_01`).
- [x] `dining_chair_06` Upholstered dining chair with a curved wrap-around back.
- [x] `bar_stool_04` Oak counter stool with a cane back and a brass footrest ring.

## Batch 12 — bathrooms

### towel_stand (`towel_stand`, 0.55×0.30×1.00) — new family
- [x] `towel_stand_01` Oak ladder towel rail with draped towels.
- [x] `towel_stand_02` Brass valet stand with two bars.

### laundry_basket (`laundry_basket`, 0.45 Ø × 0.55) — new family
- [x] `laundry_basket_01` Woven wicker basket with a lid.
- [x] `laundry_basket_02` Linen hamper on a wooden frame.
- [x] `laundry_basket_03` Seagrass belly basket with rope handles.

### toilet (`toilet_wc`, `toilet`, 0.40×0.65×0.80) — new family
- [x] `toilet_01` Close-coupled ceramic toilet with a cistern.
- [x] `toilet_02` Wall-hung style toilet with a flush plate.

### bathtub (`bathtub`, 1.70×0.80×0.55) — new family
- [x] `bathtub_01` Freestanding oval tub.
- [x] `bathtub_02` Clawfoot roll-top tub with brass feet.

## Batch 13 — garden

### park_bench (park benches, 1.60×0.60×0.85) — new family
- [x] `park_bench_01` Cast-iron frame bench with wooden slats.
- [x] `park_bench_02` Teak garden bench with curved arms.
- [x] `park_bench_03` Backless stone-and-wood bench.

### garden_swing (new, 2.00×1.20×2.00) — new family
- [x] `garden_swing_01` A-frame wooden swing bench with cushions.
- [x] `garden_swing_02` Hanging rattan egg chair on a stand.

### bird_bath (new, 0.50 Ø × 0.75) — new family
- [x] `bird_bath_01` Stone bird bath on a pedestal.
- [x] `bird_bath_02` Ceramic bowl bird bath on a metal tripod.

### fire_table (the pergola fire table, 1.00×1.00×0.45) — new family
- [x] `fire_table_01` Square concrete fire table with a burner tray, lava stones and flames (a glass guard rendered as an opaque box, so it was left out).
- [x] `fire_table_02` Round metal fire bowl on legs.

## Batch 14 — outdoor variants and outdoor rugs

- [x] `garden_lounger_04` Curved white resin lounger with back wheels (changed: a rattan daybed already exists as `garden_lounger_02`).
- [x] `garden_sofa_04` Pallet sofa with thick cushions (changed: a teak sofa already exists as `garden_sofa_02`).
- [x] `bbq_04` Kamado egg grill set into a teak table (changed: a kettle grill already exists as `bbq_02`).
- [x] `garden_table_04` White lattice oval table (changed: a mosaic bistro table already exists as `garden_table_02`).

### outdoor_rug (pergola rug, 2.00×3.00) — new family
- [x] `outdoor_rug_01` Striped jute-look rug.
- [x] `outdoor_rug_02` Round woven rug.
- [x] `outdoor_rug_03` Geometric diamond rug.

## Batch 15 — special props (models only, no interaction change)

### record_player (record player corner, 0.45×0.35×0.15) — new family
- [x] `record_player_01` Wooden case turntable with a dust lid.
- [x] `record_player_02` Suitcase record player.
- [x] `record_player_03` Gramophone with a brass horn.

### photo_frame (table frames, 0.20×0.10×0.25) — new family
- [x] `photo_frame_01` Oak frame with a stand.
- [x] `photo_frame_02` Brass ornate frame.
- [x] `photo_frame_03` Double hinged frame.
- [x] `photo_frame_04` Polaroid-style clip stand.

### dog_house and pet_bed (the garden dog house, 1.00×1.20×1.00) — new families
- [x] `dog_house_01` Painted wooden dog house with a pitched roof.
- [x] `dog_house_02` Modern flat-roof dog house.
- [x] `pet_bed_01` Round plush pet bed.
- [x] `pet_bed_02` Wooden-frame pet bed with a cushion.

## Batch 16 — P2 variants

- [x] `wardrobe_04` Oak wardrobe with rattan door panels.
- [x] `dresser_04` Pink three-drawer chest with a scalloped apron and shell pulls (changed: a six-drawer chest already exists as `dresser_01`).
- [x] `bookshelf_04` Arched oak bookcase with glazing-bar doors and drawers (changed: a ladder shelf already exists as `bookshelf_02`).
- [x] `desk_04` Roll-top writing desk.
- [x] `desk_chair_04` Cane-back oak swivel chair on castors.
- [x] `tv_unit_04` White fluted media unit with an open oak cubby (changed: slatted oak doors already exist as `tv_unit_01`).
- [x] `refrigerator_04` Oak-panel integrated fridge (changed: a rounded retro fridge already exists as `refrigerator_02`).
- [x] `television_04` Walnut-cased flat TV on legs (changed: a tube TV cannot be 1.45 m wide, the family width).
- [x] `console_table_04` Walnut waterfall console (changed: a half-moon console already exists as `console_table_02`).
- [x] `vanity_04` Travertine-top vanity on a fluted oak base.

## Batch 17 — P3 decor variants

- [x] `floor_lamp_05` Opal globe lamp on a brass stem (changed: a tripod drum lamp already exists as `floor_lamp_01`).
- [x] `floor_lamp_06` Mushroom floor lamp (changed: a paper lantern lamp already exists as `floor_lamp_03`).
- [x] `table_lamp_05` Brass candlestick lamp with a pleated shade (changed: a mushroom lamp already exists as `table_lamp_02`).
- [x] `table_lamp_06` Moon night light (changed: a gourd lamp already exists as `table_lamp_01`).
- [x] `rug_05` Oval rug with a scalloped edge (oval, because the rug family is fitted to 2×3 m).
- [x] `rug_06` Checkerboard rug (changed: a 0.8 m runner does not fit the 2×3 m rug family).
- [x] `plant_06` Bird of paradise.
- [x] `plant_07` Fiddle-leaf fig (changed: trailing vines on a stand already exist as `plant_05`).
- [x] `plant_08` Cactus trio in a concrete trough (changed: a snake plant already exists as `plant_02`).
- [x] `flower_vase_05` Sunflowers in a tin pitcher (changed: a jug of small flowers already exists as `flower_vase_03`).
- [x] `vase_04` Ribbed amphora vase.
- [x] `vase_05` Footed bowl of lemons (changed: three small bottles already exist as `vase_02`).
- [x] `wall_mirror_04` Scalloped blush mirror (changed: a rayed mirror already exists as `wall_mirror_03`).
- [x] `toy_04` Wooden toy train (changed: a rocking horse already exists as `toy_02`).
- [x] `toy_05` Dollhouse (changed: a block stack already exists as `toy_03`).
- [x] `toy_06` Plush bunny.
- [x] `planter_04` Raised wooden herb bed.
- [x] `parasol_03` Thatched straw parasol (changed: a square offset parasol already exists as `parasol_02`).
- [x] `garden_lantern_04` Paper lantern post.
- [x] `coat_stand_03` Bentwood coat tree (changed: the coat-stand family is 1.8 m tall, so a wall rack does not fit).

## Batch 18 — seasonal (the gift date is 16 December)

### christmas_tree (new, 1.20 Ø × 2.00) — new family
- [x] `christmas_tree_01` Fir tree with warm lights and baubles in a basket.
- [x] `christmas_tree_02` Small tabletop tree.

### gift_box (new, set ≈0.60×0.40×0.35) — new family
- [x] `gift_box_01` Stack of three wrapped gifts with ribbons.
- [x] `gift_box_02` One big gift box with a bow.

### candles (new, ≈0.30×0.20×0.25) — new family
- [x] `candles_01` Candle cluster on a tray.
- [x] `candles_02` Brass candlestick pair.


## Batch 19 — the birthday (added after the first 18 batches were done)

### birthday_cake (new, ≈0.35 Ø × 0.35) — new family
- [x] `birthday_cake_01` Two-tier cream cake with pink drips, berries and lit candles on a stand.
- [x] `birthday_cake_02` Round chocolate cake with a "heart" topper and sprinkles.

### balloons (new, ≈0.6×0.6×1.8) — new family
- [x] `balloons_01` Bundle of five balloons on strings tied to a weight.
- [x] `balloons_02` Heart and round balloons in rose and gold.

### party_decor (new) — new family
- [x] `party_decor_01` Bunting garland on two little posts.
- [x] `party_decor_02` Champagne bucket with a bottle and two glasses.

## Batch 20 — living room extras

### pouf (new, 0.55 Ø × 0.42) — new family
- [x] `pouf_01` Knitted round pouf.
- [x] `pouf_02` Leather ottoman cube with piping.
- [x] `pouf_03` Velvet tufted round ottoman on brass feet.

### bar_cart (new, 0.80×0.45×0.85) — new family
- [x] `bar_cart_01` Brass two-tier bar cart with glasses and bottles.
- [x] `bar_cart_02` Oak trolley with a tray top and big wheels.

### piano (new, 1.50×0.60×1.25) — new family
- [x] `piano_01` Upright piano in walnut with a bench.
- [x] `piano_02` Painted cream upright piano with candle holders (a small framed photo instead of a vase: the vase broke the height).

### magazine_rack (new, 0.40×0.30×0.50) — new family
- [x] `magazine_rack_01` Leather sling magazine rack.
- [x] `magazine_rack_02` Blanket basket with a folded throw.

## Batch 21 — bedroom and dressing

### dressing_table (new, 1.10×0.45×0.78 plus mirror) — new family
- [x] `dressing_table_01` Kidney dressing table with a skirt and a round mirror.
- [x] `dressing_table_02` Oak dressing table with a tri-fold mirror and a stool.

### floor_mirror (new, 0.60×0.40×1.70) — new family
- [x] `floor_mirror_01` Arched floor mirror leaning on a wall.
- [x] `floor_mirror_02` Cheval mirror on an oak stand.

### clothes_rail (new, 1.20×0.45×1.60) — new family
- [x] `clothes_rail_01` Brass rail with hanging clothes and a shoe shelf.

## Batch 22 — children's rooms

- [x] `teepee_01` Linen play tent with poles, bunting and a floor cushion.
- [x] `toy_chest_01` Painted toy chest with a lid and toys peeking out.
- [x] `kids_table_01` Little table with two chairs.
- [x] `rocking_chair_01` Oak rocking chair with a cushion.
- [x] `easel_01` Children's drawing easel with paper and crayons.

## Batch 23 — kitchen counter

- [x] `coffee_machine_01` Espresso machine in cream.
- [x] `coffee_machine_02` Pour-over set: kettle, dripper and jar.
- [x] `kettle_01` Retro kettle on a base.
- [x] `toaster_01` Two-slot retro toaster.
- [x] `stand_mixer_01` Stand mixer in mint.
- [x] `fruit_bowl_01` Wooden bowl of mixed fruit.
- [x] `bread_board_01` Board with a loaf and a knife.

## Batch 24 — garden extras

- [x] `hammock_01` Rope hammock on a wooden stand.
- [x] `rose_arch_01` Garden arch covered with climbing roses.
- [x] `fountain_01` Tiered stone fountain with water.
- [x] `wheelbarrow_01` Wooden wheelbarrow with flower pots.
- [x] `watering_can_01` Zinc watering can.
- [x] `potting_bench_01` Potting bench with pots and tools.
- [x] `mailbox_01` Post-mounted mailbox (model only).
- [x] `garden_gnome_01` Small garden gnome.

---

## Progress log

| Date and time | Built | Notes |
|---|---|---|
| 2026-12-05 02:05 | sideboard ×3, side_table ×3, bed_bench ×3 | Batch 7. Drum bands refitted to the profile; C-table base rounded. |
| 2026-12-05 02:30 | shoe_bench ×2, wall_shelf ×3, wall_clock ×3 | Batch 8. Shoes rebuilt with soles and heel collars; mugs hang from the shelf rail. |
| 2026-12-05 03:00 | sofa_05–06, armchair_05–06, coffee_table_04–05 | Batch 9. New palette colours `travertine` and `boucle`. |
| 2026-12-05 03:20 | bed_double_05–06, bed_single_04–05, nightstand_04 | Batch 10. Two ideas changed to avoid repeating existing beds. Four-poster is 2.05 m tall. |
| 2026-12-05 03:40 | dining_table_04–05, dining_chair_05–06, bar_stool_04 | Batch 11. Three ideas changed so they don't repeat existing designs. |
| 2026-12-05 04:10 | towel_stand ×2, laundry_basket ×3, toilet ×2, bathtub ×2 | Batch 12, new module `families/bath_garden.py`. |
| 2026-12-05 04:35 | park_bench ×3, garden_swing ×2, bird_bath ×2, fire_table ×2, outdoor_rug ×3 | Batch 13 and the rugs of batch 14. |
| 2026-12-05 05:00 | bbq_04, garden_sofa_04, garden_table_04, garden_lounger_04 | Batch 14. All four ideas changed: the planned ones already existed. |
| 2026-12-05 05:30 | record_player ×3, photo_frame ×4, dog_house ×2, pet_bed ×2 | Batch 15, new module `families/props.py`. Dog-house roof slope fixed; donut bed centre rebuilt. |
| 2026-12-05 06:15 | wardrobe_04, dresser_04, bookshelf_04, desk_04, desk_chair_04, tv_unit_04, refrigerator_04, television_04, console_table_04, vanity_04 | Batch 16. Glass panes render opaque, so the bookcase uses open glazing bars; roll-top hood rebuilt; open cubby cut into the TV unit. |
| 2026-12-05 07:10 | 20 decor variants (lamps, rugs, plants, vases, mirror, toys, planter, parasol, lantern, coat stand) | Batch 17. Thirteen ideas changed: they already existed or did not fit the family size. |
| 2026-12-05 07:35 | christmas_tree ×2, gift_box ×2, candles ×2 | Batch 18. All 18 planned batches done; batches 19-24 added. |
| 2026-12-05 08:00 | birthday_cake ×2, balloons ×2, party_decor ×2 | Batch 19, new module `families/party_home.py`. Heart balloons rebuilt as stacked heart prisms so they read as hearts. |
| 2026-12-05 08:35 | pouf ×3, bar_cart ×2, piano ×2, magazine_rack ×2 | Batch 20. Vase on piano_02 swapped for a framed photo to stay under the height. |
| 2026-12-05 09:00 | dressing_table ×2, floor_mirror ×2, clothes_rail_01 | Batch 21. |
| 2026-12-05 09:25 | teepee_01, toy_chest_01, kids_table_01, rocking_chair_01, easel_01 | Batch 22. |
| 2026-12-05 09:50 | coffee_machine ×2, kettle_01, toaster_01, stand_mixer_01, fruit_bowl_01, bread_board_01 | Batch 23. |
| 2026-12-05 10:20 | hammock, rose_arch, fountain, wheelbarrow, watering_can, potting_bench, mailbox, garden_gnome | Batch 24. Rose arch foliage rebuilt denser with bigger roses (budget 16000). All 24 batches done. |
