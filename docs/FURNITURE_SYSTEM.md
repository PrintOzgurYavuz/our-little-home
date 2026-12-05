# Furnish: choosing the furniture

Furnish lets the player choose which library model stands at each furniture place in the house and garden. It is opened from the pause menu, next to Decorate. The roadmap is in `docs/YOL_HARITASI.md`.

## How it works

- **Places.** A place is one piece of furniture: the living-room sofa, a dining chair, a pool lounger.
  - Each place has a **kind**, for example sofa, armchair, rug, bed_single or garden_lounger. It only offers models of that kind.
  - Indoor places are the furniture ids of `content/architecture/villa_layout.json` that `content/furniture_places.json` lists (77 places).
  - Outdoor places are made in code with `FurniturePlaces.wrap_place(...)`:
    - in `villa_exterior.gd`: two pool loungers;
    - in `villa_garden_extras.gd`: two lounge sofas, two lounge armchairs and the fire table.
- **More places (5 Dec 2026).** Since the evening of 5 Dec nearly everything is a place (89 places, 54 kinds):
  - indoor: the kitchen run, the island, the fridge (its photo doors stay as `fixture` children), the shower, the WC basin, the kids' shelves and football, the bath mat and the hall and landing runners, every ceiling lamp (`villa_lighting.gd`, the light itself stays), every wall picture, mirror and clock, and the TV screen (`villa_artworks.gd`);
  - outdoor: the pool side table and parasol, the garden trees (`villa_exterior.gd`), the lounge rug, the record cabinet and the speaker (`villa_garden_extras.gd`).
  - Their new models come from the Blender family file `assets/blender/scripts/families/home_fixed.py` (13 families, 51 models).
  - Still fixed: photo strings and string lights, photos, letters and their boards, photo cameras, doors, stairs and the birthday gift.
- **Rule fields of a kind** (in `content/furniture_places.json`):
  - `fit: "face"` scales by width and height (wall things); `"stretch"` spreads rugs;
  - `anchor: bottom | center | top` sets which part of the model meets the place's base (top for ceiling lamps, centre for wall art);
  - `wall: true` puts the model's back flat on the place's back;
  - `only: [asset ids]` limits the kind to exact models (the TV offers two screens).
- **Children of a place** carry `furniture_part`: `base` is hidden when a model is chosen, `decor` follows the decor rule, `fixture` always stays.
- **The original piece is only hidden.** "Original" brings back exactly what the house had before. A home with no choices looks exactly as it did before Furnish existed.
- **Placing a model:**
  - The model is centred on the place's footprint, standing on the floor, with its back to the same side as the original piece.
  - It keeps its real proportions. It shrinks only when it would stand more than 15% wider or deeper than the place.
  - Models that would have to shrink below 72% are not offered (`min_fit`).
  - Rugs (`fit: "stretch"`) are spread over the place and turned to lie along its longer side.
  - When a place runs the other way from the model, for example a desk set along a side wall, the model turns its back to the nearest wall.
- **Dressing on the piece.** Lamps, books, bedding and laptops built on the original piece follow the kind's `decor` rule:
  - `move` lifts them to the new top. If the new piece is more than 15 cm taller or lower (a desk with a hutch), they are hidden instead of floating.
  - `hide` is used where the model has its own dressing: beds, the dressing table, the coat stand, the towel stand and the laundry basket.
  - `keep` leaves them where they are; the toilet roll uses it.
  - Window curtains above the study desk belong to the wall and always stay.
- **The collision box stays the same**, so the player still cannot walk through the piece.
- **Materials.** The chosen model is a `CustomizableObject` with the object id `<place>:<asset>`.
  - Its colours and fabrics are changed in the Home Studio (the Study computer).
  - Material choices are kept per place and model: switching the sofa away and back brings its colours back.

## Files

```
content/furniture_places.json     kinds (families, style types, fit, decor), places, styles, min_fit
scripts/house/furniture_places.gd FurniturePlaces: finds places, offers models, previews, keeps, shows
scripts/ui/design_studio.gd       the Home Studio, where models are chosen (the old Furnish panel
                                  was removed on 5 Dec 2026)
assets/thumbnails/models/*.png    a picture of every offered model (712), made by tools/thumbnails.tscn
SaveManager                       furniture_choices.json per home
villa_furniture.gd                tags each piece: facing, footprint, nearest wall, base/decor parts
```

- To add a kind or place, edit `content/furniture_places.json`.
- **New models.** A new library model of an existing family or style type is offered automatically. To give it a picture, run:
  ```
  godot --path . --scene res://tools/thumbnails.tscn -- missing
  ```
  Run it windowed, because the renderer is needed.

## Saving (`furniture_choices.json`)

```json
{"schema_version": 1,
 "places": {"sofa": {"asset_id": "sofa_boho_01", "updated_at": "2026-12-05T16:00:00"}}}
```

- **Where it lives:**
  - This device: `user://furniture_choices.json`.
  - A shared home: `user://homes/<id>/furniture_choices.json`. Switching homes reloads it and refurnishes the house.
- **Writing:** "Keep this look" saves every previewed place in one write. Writes are atomic and keep a `.bak` copy.
- **A damaged file is never overwritten:**
  - If a backup exists, it loads and the store is read-only.
  - If not, every place shows its original piece.
- **Ids are checked:**
  - place ids: `^[a-z0-9][a-z0-9_.:-]{0,63}$`
  - the model must exist in the catalogue
  - whether the model suits the place is checked by `FurniturePlaces`
- **Unknown or unsuitable models** already in the file are kept but not shown, so an older game does not lose a newer game's choices.
- **Sync:** each place is synced on its own (`home_choices`), so two people changing different places never clash.
- **No other store changes.** Memories, letters, photos, settings, decor and object materials are untouched.

## The panel

- **To open:** pause, then **Furnish**. The panel opens on the room the player stands in.
- **Choosing a piece:**
  - Pick a room and a place. The place menu shows each place with the piece it has now.
  - "All styles" or one style filters the models.
  - Click a model (first tile: "Original") and it appears in the house at once.
- **Whole room:** pick a style and press **Try**.
  - Every place of the room gets its first model of that style; places with no model of that style keep theirs.
  - Pressing **Try** again with the same style moves every place to its next model of the style (variant 2, then 3, then back to 1).
  - "Original pieces" puts the originals back.
- **Buttons:**
  - **Keep this look** saves every previewed place.
  - **Undo** goes back to the kept look.
  - **Change materials** opens the material panel on the kept piece, and Furnish comes back when it closes. It is enabled only once the look is kept.
  - **Close** or Esc drops anything not kept.

## Tests and checks

- `tests/furniture_places_test.tscn` uses its own files under `user://cache/furniture_test/`. It covers:
  - **Rules:** every rule place exists in the layout, every place has a known kind, locked pieces stay out, the kinds offer the right families, and the house collection comes first.
  - **Places:** all are found and in a room, every place offers at least one model, and the kids' beds take single beds only.
  - **Swapping:** the original hides and comes back. The model is centred, on the floor and facing into the room. Wrong kinds, unknown models and unknown places are refused.
  - **Dressing:** desk dressing follows the new top, hides on a tall hutch desk and comes back. The curtains stay, the girl's bedding hides under a library bed, and rugs cover their place.
  - **Saving:** keeping writes both places in one file with `updated_at`, and the choice loads back. Material choices are kept per place and model. A change saved elsewhere updates the house, and an unsuitable saved model shows the original but stays in the file.
  - **Store safety:** bad ids and unknown models are refused. A damaged file falls back to its `.bak` and becomes read-only. A damaged file with no copy is left alone.
  - **Outdoor:** seven garden places, in the garden; a library lounger lies along the deck; the original comes back.
  - **Panel:**
    - It opens on a room and lists every room.
    - The grid shows Original plus every suitable model, and the style filter works.
    - Close drops the preview and Keep saves.
    - Change materials opens the material panel, and Furnish comes back afterwards.
    - The whole-room style changes the room, and Undo restores it.
- `tools/furnish_shot.tscn` renders rooms with whole-room styles in the real game light, plus the panel and the pause menu. It only previews and never saves:
  ```
  godot --path . --scene res://tools/furnish_shot.tscn -- <output folder> [room,style]...
  ```

## Known limitations

- **Things placed by other systems stay where they were.** Photo cameras, letters and memory objects that sit on a piece keep their height. Most library pieces are within a few centimetres of the originals, but a much taller or lower piece could leave such an object floating or sunk. None was seen in the checked rooms.
- **The whole-room style moves all places of the room through the variants together.** To mix variants, choose places one by one.
- **Some places have few models.** A place offers only what fits:
  - the balcony table offers one garden table;
  - the toilets, bathtub and washstand offer two to four models each.
- **Library lamps do not light the room.** The room light stays where the original lamp's light was.
- **Shared homes:** choices, Decorate and object materials sync with the partner's computer through Supabase (`home_choices`; see `docs/sync_design.md`). Furnish choices in a home kept only on this computer stay here.
