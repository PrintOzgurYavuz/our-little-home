# Style libraries, wall finishes and floors: plan

Started 5 December 2026, at the user's request. The game may go on public sale after the birthday, perhaps with in-game purchases, so every item type needs many choices, grouped into styles that the player (or a shop) can offer as sets.

## Before you change anything

- **Backup:** git tag `backup-2026-12-05-pre-showroom` (also pushed to GitHub), and the folder `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-showroom\`. That folder holds a git bundle, a zip of the project and a zip of the save data.
- **Make a new dated backup** before any change to the villa, SaveManager or saved data.
- **In-game testing:** `tools/showroom.tscn` lays out any part of the library on a floor with the game's own environment and lighting, and saves screenshots.
  ```
  godot --path . --scene res://tools/showroom.tscn -- <output folder> [all|category|family|id prefix|style] [per page]
  ```
  The latest pages are in `docs/showroom/`, which is kept out of git.

## How the library is organised

Every asset entry in `assets/models/asset_library.json` now carries three extra fields:

- `type`: what the item is (sofa, dining_chair …). A shop or a decorate menu groups by this.
- `style`: core (the existing 268), minimalist, modern_luxury, vintage, industrial, rustic, scandinavian, bohemian, mid_century, classic, or retro.
- `group`: the room group, as before.

Style families live in their own modules, `assets/blender/scripts/families/style_<style>.py`. Family names are `<type>_<style>` and ids are `<type>_<style>_NN`. This keeps blend files and ids unique.

## One full home per style (21 types)

Every style gets the same type list, so one style can furnish a whole home on its own.

| Room | Types |
|---|---|
| Living | sofa, armchair, coffee_table, side_table, tv_unit, bookshelf, floor_lamp, table_lamp, rug, wall_art, plant |
| Dining and kitchen | dining_table, dining_chair, sideboard, pendant_lamp (new ceiling type) |
| Bedroom | bed_double, nightstand, wardrobe, dresser |
| Study | desk, desk_chair |

That is 21 types × 10 styles = 210 models for the first variant of each. Second variants, and items unique to a style, come after that.

## The styles

| # | Style | Look | Palette and materials | Signature pieces |
|---|---|---|---|---|
| 1 | Minimalist | Few lines, nothing on show, flat fronts | Matte white, pale ash, warm grey, black steel, linen | Low platform bed, handleless wardrobe, slab tables |
| 2 | Scandinavian | Light wood, soft textiles, rounded corners | Birch and oak, off-white, sage, dusty blue, wool | Spindle chairs, wishbone chair, sheepskin, paper lamps |
| 3 | Mid-century modern | Tapered legs, walnut, organic curves | Walnut, teak, mustard, teal, orange, brass | Lounge chair with ottoman, sputnik lamp, credenza |
| 4 | Industrial | Raw metal and old wood | Black steel, rust, reclaimed wood, concrete, leather | Pipe shelving, cage lamps, metal locker wardrobe |
| 5 | Rustic | Farmhouse, chunky timber | Knotty pine, distressed white, stone, linen, iron | Trestle table, ladder shelf, iron bed, wicker |
| 6 | Bohemian | Layers, pattern, plants, rattan | Rattan, terracotta, jewel tones, macramé, kilim | Peacock chair, floor cushions, hanging chair, many plants |
| 7 | Modern luxury | Marble, velvet, gold, big curves | Marble, velvet (emerald, blush, navy), brass, smoked glass | Curved velvet sofa, marble coffee table, globe chandelier |
| 8 | Classic and traditional | Mouldings, turned wood, tufting | Mahogany, cream, burgundy, gold, damask | Chesterfield, wingback, four-poster bed, bureau |
| 9 | Vintage (1900s–1940s) | Art deco and shabby chic | Painted cream, rose, faded gold, glass | Deco cabinet, vanity, wing chair, dome lamp |
| 10 | Retro (1950s–1990s) | One decade per piece: 50s diner, 60s pop, 70s brown and orange, 80s memphis, 90s pastel | Chrome, red vinyl, orange, avocado, memphis colours | Diner booth, egg chair, conversation pit sofa, CRT TV, lava lamp |

Order of work: minimalist, Scandinavian, mid-century, industrial, rustic, bohemian, modern luxury, classic, vintage, retro. The first styles reuse the most existing parts and fill the most shop shelf soonest.

## Wall finishes and floors (the player chooses)

These are **materials**, not models. Each finish gets an id, a name, a style tag and a material recipe: colour, texture, tile size and roughness. The finishes are built from the CC0 textures in `assets/CREDITS.md`, or from Godot shaders drawn in code, so there are no licence problems if the game is sold.

**Walls (first ~40)**
- 20 paints, taken from the style palettes: chalk white, warm greige, sage, dusty blue, terracotta, blush, mustard, navy, forest green, charcoal …
- 10 wallpapers drawn by shader: stripes, pinstripes, small floral, botanical leaves, geometric, damask, gingham, art deco fans, 70s circles, memphis.
- 10 others: wood panelling, wainscoting with paint above, white subway tile, green zellige tile, exposed brick, concrete, limewash, beadboard, cork, marble slab.

**Floors (first ~25)**
- Wood: light oak, mid oak, walnut, whitewashed boards, painted boards, herringbone, chevron, parquet squares.
- Stone and tile: white marble, green marble, terrazzo, polished concrete, black-and-white checker, hexagon tile, encaustic pattern tile, terracotta tile.
- Soft: wall-to-wall carpet in 5 colours, cork, sisal.

**How it would work in the game** (this changes the villa and the save data, so it needs its own backup and tests first):

1. `content/finishes.json` lists every finish, and `HouseMaterials` builds the materials from it. The current wall and floor materials become the defaults.
2. A per-room choice is saved as `room_id → {wall: finish_id, floor: finish_id}`. Old saves without the field keep today's look.
3. A Decorate mode: look at a wall or floor, open a palette of finishes, see the change live, and confirm.
4. Later, if the game is sold: each finish and each model has a `pack` or `price` field. Free items stay free; payments need a store backend and platform rules, so they are designed only when the user decides.

## Progress

| Date | Done |
|---|---|
| 2026-12-05 | Backup made; showroom tool written; all 268 models photographed in Godot; `type` and `style` fields added to the library; this plan written. |
| 2026-12-05 | Style 1, minimalist: all 21 types built (`families/style_minimalist.py`), checked in the showroom. Library 289. |
| 2026-12-05 | Style 2, Scandinavian: 21 types (`families/style_scandinavian.py`, shared helpers in `families/style_common.py`). Library 310. |
| 2026-12-05 | Style 3, mid-century modern: 21 types (`families/style_midcentury.py`). Library 331. |
| 2026-12-05 | Style 4, industrial: 21 types (`families/style_industrial.py`); cognac and reclaimed darkened after the in-game check. Library 352. |
| 2026-12-05 | Style 5, rustic: 21 types (`families/style_rustic.py`); knotty pine darkened after the in-game check. Library 373. |
| 2026-12-05 | Style 6, bohemian: 21 types (`families/style_bohemian.py`): peacock chair, cane fronts, kilim, macramé, mosaic sideboard. Library 394. |
| 2026-12-05 | Style 7, modern luxury: 21 types (`families/style_luxury.py`): curved channel sofa, marble nesting tables, fluted walnut, gold ring chandelier; wardrobe given smoked-glass panels after the in-game check. Library 415. |
| 2026-12-05 | Style 8, classic and traditional: 21 types (`families/style_classic.py`): Chesterfield, wingback, four-poster, partners' desk, gilt chandelier; mahogany, burgundy and damask darkened after the in-game check (bed_double_rustic and rug_luxury rebuilt with them). Library 436. |
| 2026-12-05 | Style 9, vintage 1900s–1940s: 21 types (`families/style_vintage.py`): art deco walnut with rounded ends and chrome bands, radiogram, sunburst mirror, brass bedstead, bentwood chair, painted shabby-chic pieces; faded rose darkened after the in-game check. Library 457. |
| 2026-12-05 | Style 10, retro 1950s–1990s: 21 types (`families/style_retro.py`), one decade per piece: diner table and chairs, pod chair, lava lamp, CRT TV, cube shelves, memphis pieces, 90s computer desk. All ten first-variant sets are done: 210 style models. Library 478. |
| 2026-12-05 | Variants 02 and 03 for all ten styles (`families/style_<name>_more.py`): one new build and one recolour per type. Every style now has three versions of all 21 types: 630 style models. Library 898. |
| 2026-12-05 | Backup `backup-2026-12-05-pre-decorate`. Wall and floor finishes built: 60 walls and 39 floors in `content/finishes.json` (made by `tools/make_finishes.py`); patterns drawn by `shaders/finish_pattern.gdshader`. Checked in `tools/finish_showroom.tscn` and in the real villa with `tools/decor_shot.tscn`. |
| 2026-12-05 | Decorate mode: pause menu → Decorate. Pick a room, walls or floors, and a finish; it shows live; "Keep this look" saves it per room in `user://decor.json` (or the shared home's folder). Close without keeping puts the room back. `tests/decorate_test.tscn` passes. |
| 2026-12-05 | Object material system: 107 materials in 12 categories (`content/materials.json`), per-object slots from each model's own materials, an E-key material panel, `object_materials.json` per home. Tried in `tools/material_sandbox.tscn`; not placed in the villa yet. See `docs/MATERIAL_SYSTEM.md`. |
| 2026-12-05 | Extra decoration (`families/decor_extras.py`): 71 models in 14 families (cushions, throws, book stacks, candle holders, trays, sculptures, baskets, lanterns, clocks, desk pieces, cloches, jars, bookends, wall hangings). New see-through `clear_glass`. Library 969. |
