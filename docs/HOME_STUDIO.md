# Home Studio: changing the home at the Study computer

Since 5 December 2026 the home is changed at a desktop computer on the Study desk, not through the pause menu. The computer opens the **Home Studio**: every room as a card, then the real room in 3D, where each piece can be pointed at, clicked and changed. Everything runs inside the game.

## How it feels

1. **The computer.** Walk to the Study desk, aim at the monitor and press **E** ("Use the computer to change the home"). The player stays where they are; only the camera changes.
2. **Room cards.** One card for every room with something to change: the eleven indoor rooms, the balcony, and the garden and pool. Each card shows:
   - a picture of the room as it looks now, taken live with a second camera;
   - its name;
   - what it offers, for example "10 pieces · walls and floor".
3. **The room in 3D.** A click on a card shows the real room from a three-quarter angle above. The ceiling, the floor above, the rooms around it and the walls on the camera's side are cut away, so the whole room is visible. Outdoors, roofs and the upper floor are cut away instead.
   - **Left click** chooses a piece.
   - **Right drag** turns around the room.
   - **Wheel** zooms in and out.
   - **Middle drag** moves the view.
   - **Esc** goes back: panel, then room, then cards, then the house.
   - The camera stays above the floor, keeps a sensible distance, and its centre stays inside the room.
4. **Hover.** A piece under the mouse glows blue, and a label shows its name and "Click to change it". When only browsing, it says "Click to look at the options".
5. **The piece's panel** (right side). It shows only what that piece supports:
   - **Models:** library models of the same kind that fit the place, with pictures and a style filter. "Original" brings back the house's own piece.
   - **Materials:** each surface of the shown model (Fabric, Wood, Metal and so on) with its colour swatches.
     - The house's original pieces have surfaces too (since 5 Dec 2026): 81 of the 84 pieces can change colour without choosing a library model. The towel stand, the laundry basket and the coat stand cannot yet.
   - **Walls** and **Floor** (click a wall or the floor): the Decorate finishes, in groups (Paint, Wallpaper, Panelling; Wood, Stone and tile, Soft).
6. **The whole room at once.** "Style the whole room" in the top bar opens style cards (Minimalist, Scandinavian, Industrial and so on, each with small pictures of its pieces, plus "Original pieces").
   - One click gives every piece of the room a model of that style.
   - Clicking the same style again moves every piece on to its next model of that style (variant 2, 3, then back to 1).
   - Pieces with no model of the style keep theirs. Each piece can still be changed on its own afterwards.
7. **Before and after.** While "Hold to see before" is held, the room shows its saved look; letting go brings every waiting change back (models, colours, walls and floors).
8. **Preview, Apply, Discard.**
   - Every click shows the change in the real house at once, nothing is saved yet, and the top bar counts the changes waiting.
   - **Apply** keeps them all. **Discard** puts the saved look back.
   - **Undo changes to this piece** affects only the selected piece.
   - Leaving with changes waiting asks: Apply and leave, Discard and leave, or Keep editing.

## Who may edit: the design lock

Only one person at a time can change the home. Everyone else can open the computer and browse, but every option is greyed out, with this message:

> Home customization is currently being used by another player. You can browse the rooms, but editing is temporarily unavailable.

- **The lock is a lease, not a flag.**
  - The editor renews it every 12 seconds. It lasts 45 seconds.
  - A game that crashes or loses its connection stops renewing, and the lock frees itself within 45 seconds.
- **An expired lease never applies anything again.**
  - Renewing refuses it, and Apply says the editing time ran out.
  - The player has to take the lock again, which works only if nobody else took it meanwhile.
- **Apply renews the lease first,** so ownership is checked when saving, not only when opening.
- **Someone browsing gets the lock on their own** as soon as it is free (checked every 12 seconds).
- **Leaving gives the lock back.** In a shared home, applied changes are sent to the partner first.

### Shared homes (two accounts)

- The lock lives in Supabase: table `home_design_locks` and the functions `acquire_home_design_lock`, `renew_home_design_lock`, `release_home_design_lock` and `get_home_design_lock`. They are in `supabase/migrations/20261208000000_home_design_lock.sql`.
  - Taking the lock is one atomic statement under the home's row lock.
- **The server enforces it too.** `put_home_choices` refuses a write while someone else holds a live lock. Another game, an old panel or a direct API call cannot get around it.
- **No connection, no editing.** Without a connection, a shared home can be browsed but not changed: nobody could tell whether the partner is editing.
- **Version check in sync.**
  - Before: if both people changed the same choice, the last to sync won.
  - Now: the change already confirmed on the server wins. The other one is kept as a conflict copy in `user://homes/<id>/conflicts/`.
  - A confirmed change is never overwritten.

### Homes kept only on this computer

- The lock is a folder, `design_lock.d`, in the home's save folder, holding the lease. Creating a folder either works or fails as a whole, so two copies of the game on one computer cannot both take it.
- When nobody is editing, tools and tests may still change a home kept on this computer. They are refused only while another copy of the game holds its lease.

### Every write asks the lock

`SaveManager.design_write_guard` (set to `DesignLock.write_guard`) is checked by `set_furniture_choices`, `set_room_finish` and `set_object_materials`.

- In a shared home, nothing changes the look without holding the lock.
- Changes that arrive from the partner through sync (`apply_remote_choices`) are not blocked.

## How it is built

| File | What it does |
|---|---|
| `scripts/interaction/design_computer.gd` | `DesignComputer`: the computer (monitor, keyboard, mouse, tower) made in code. `game.gd` puts it on the Study desk, using the `desk` furniture place. |
| `scripts/design/design_studio.gd` | `DesignStudio`: the screens, the panel, preview, Apply and Discard, and the lock banners. Registered with `UIManager` (`open_design_studio`, `is_design_studio_open`; Esc goes through `close_topmost_overlay`). |
| `scripts/design/design_rooms.gd` | `DesignRooms`: finds the rooms from the house (the villa layout, `VillaDecor`, `FurniturePlaces`). No room list in the studio itself. |
| `scripts/design/design_room_view.gd` | `DesignRoomView`: the cutaway, picking and highlight. |
| `scripts/design/design_camera.gd` | `DesignCamera`: orbit, zoom and pan with limits. |
| `scripts/design/design_lock.gd` | `DesignLock`: the lease, both on the server and on this computer. |
| `shaders/design_highlight.gdshader` | The hover and selection glow. |

### How the room is shown

The studio camera looks at the real house; nothing is copied.

- **Cutaway.** Meshes are moved to render layer 20, which the studio camera does not draw.
  - Visibility is not touched, so Furnish, which hides original pieces, never fights with it.
  - The meshes still cast shadows, so the room keeps its real light.
  - On leaving, every mesh gets its own layers back. The test checks that none stays hidden.
- **Room pictures.** A small viewport with a second camera takes them, one room after another. The pictures are kept until something in that room changes.

### How picking works

- When a room is entered, each furniture place, the room's wall paint and its floor get invisible colliders made from their own meshes, on physics layer 20.
- A ray from the mouse finds the nearest one.
- Colliders of walls that are cut away are switched off.
- When a model changes, its colliders are rebuilt.
- Pieces are known by their furniture place metadata (`FurniturePlaces`) and by the `room_id` on wall paint and floors, not by node names.

### Models and materials

These are the existing systems, unchanged:

- **Model:** `FurniturePlaces.preview` / `keep_changes` / `discard_preview`.
  - The original piece is only hidden.
  - The library models come from `assets/models/asset_library.json`.
  - Their pictures are in `assets/thumbnails/models/`.
- **Material:** `CustomizableObject.preview_material` / `keep_changes`.
  - These are per-instance overrides; the imported models and their materials are never edited.
  - Choices are kept per place and model.
- **Walls and floors:** `VillaDecor.apply_room` and `SaveManager.set_room_finish`.
- Adding a model or a material to the libraries adds it to the studio automatically.

### Saving

Nothing new is stored.

- Applied choices go to the same files as before: `furniture_choices.json`, `object_materials.json` and `decor.json`.
  - They are per home, written atomically, with a `.bak` copy.
- So they survive leaving the studio, a reload and a restart.
- In shared homes they sync through `home_choices`.

## The old panels

- The pause menu no longer has Decorate and Furnish. It says the changes are made at the Study computer.
- `DecoratePanel` and `FurnishPanel` were removed from the code on 5 Dec 2026 (with `tools/furnish_shot`). `MaterialPanel` stays: the house still uses it for photo frames and other single objects.
- Aiming at a library piece in the house and pressing E opens the studio on that piece.

## Tests

- **`tests/design_studio_test.tscn`** uses its own save files. It checks:
  - **Rooms:** the rooms are found, and every room has a card.
  - **Room view:**
    - the camera switches;
    - the ceiling and the neighbouring room are cut away while the sofa stays;
    - the sofa, the walls and the floor are pickable;
    - pointing at the sofa through the real camera and physics finds it;
    - hover highlights it, and a click opens its panel;
    - a sofa offers models and materials, and walls offer only finishes.
  - **Preview, Discard, Apply:**
    - a model preview is not saved, and Discard brings back the original;
    - a model, a material and a wall finish are applied together and saved;
    - leaving restores every mesh and the player's camera and releases the lock.
  - **Lock, the seven required steps,** with the local lease and with a fake server that behaves like the SQL functions:
    1. A gets the lock.
    2. B is read-only.
    3. B's direct saves are refused.
    4. A leaves.
    5. B gets the lock.
    6. A's lease expires.
    7. The expired lease cannot renew or save; B takes it, and A comes back read-only. Without a connection, editing is off.
- **`tools/live_lock_probe.tscn`** runs the same seven steps against the real Supabase project with the two test accounts. Each account uses its own token, as two computers would. It includes the server refusing B's direct `put_home_choices`.
  - Run on 5 Dec 2026 after the migration was applied: 17 of 17 checks passed.
  - The lease expiry was tested with a 15 s lease.
  - `tools/live_sync_probe.tscn` still passes, so choice sync works with the new `put_home_choices`.
  - Not tested yet: two real computers running the full game at the same time. The probe uses two accounts in one process, each with its own token.
- **`tools/design_studio_shot.tscn`** takes screenshots in the real game and saves nothing.

## Known limits

- **What stays fixed on purpose.** Photo strings and string lights, the photos and letters with their boards, the photo cameras, doors, stairs and the birthday gift. Everything else in the house and garden is a furniture place (see `docs/FURNITURE_SYSTEM.md`) and can change model and materials. Fixed things standing inside a room block the mouse, so nothing is picked through them; things hung on walls or touching them do not block.
- **Long meshes are clipped on the CPU.** A wall, floor or skirting that runs past the room is drawn by a clipped copy (`DesignRoomView.clipped_copy`, four vertical planes at the room rectangle plus 0.3 m). Meshes with more than 20 000 triangles are left whole. The copies follow the original's material previews and are freed on leaving.
- **Ceiling lamps hang above the room centre.** In the studio they can be picked from above; a thing standing right under a lamp may need a turn of the camera to pick.
- **Far views can lose small things.** In the garden, small objects far from the camera can disappear, because of the draw distances in `RenderBudget`.
- **Rooms that change in another way** (for example a photo hung by the partner) appear in the studio, but the room picture is renewed only when the studio changes that room.
