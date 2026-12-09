# Our Little Home --- Project Continuity & Development Master Plan

**Last updated:** 4 December 2026\
**Engine:** Godot 4.7.2\
**Language:** GDScript\
**Target platforms:** Windows and macOS\
**Project type:** Cozy, low-poly, first-person 3D memory-exploration
game\
**Primary purpose:** A personal digital birthday gift for Naz (16
December 2026), with the possibility of a later itch.io release.

------------------------------------------------------------------------

## 1. Purpose of this document

This document is the continuity record for *Our Little Home*. It
consolidates:

-   The original game vision and design decisions.
-   The architecture and technical decisions already made.
-   Features implemented or attempted so far.
-   Current known bugs and verification gaps.
-   The remaining development tasks and their intended order.
-   Constraints for using GitHub Copilot efficiently.
-   A practical handover procedure for continuing in a future
    conversation.

It is deliberately explicit about uncertainty. A feature reported as
implemented by Copilot is not automatically considered visually verified
or fully proven. The next development session should use this document
as context, then confirm the current repository state before making
changes.

## 2. Product vision

Build a warm, intimate, lived-in low-poly villa that the player can
explore in first person. The home should feel like a shared place filled
with memories rather than a conventional game level.

The central interaction is physical memory placement:

1.  The player finds or uses an in-world camera.
2.  The player imports a personal image.
3.  The image becomes a physical Polaroid held in the player's hand.
4.  The player places it on a wall or gallery surface.
5.  The player can pick it up and move it elsewhere.
6.  The placement and image persist after the game is closed and
    reopened.

The intended emotional and visual direction is cozy, nostalgic, calm and
personal. The house should gradually become a place that tells the
couple's story.

### Visual direction

-   Low-poly, but not crude or empty.
-   Warm beige and cream.
-   Soft brown wood.
-   Muted pink.
-   Warm orange.
-   Desaturated green.
-   Warm sunset-like lighting.
-   Comfortable, lived-in furniture and small environmental details.
-   Physical Polaroids, paper objects and personal photographs.
-   A subtle nostalgic/analog feeling. Use the reference as broad
    inspiration, not as a direct copy of any protected work.

A visual reference discussed during planning was the Behance project
**"Polaroid 3D Motion -- Tribute to Life is Strange" by Vladislav
Tiurin**. The desired qualities are physical photos on walls, warm
light, nostalgic atmosphere and a sense of personal history. Do not copy
its characters, assets, compositions or other protected expression.

## 3. Scope and release priorities

The birthday deadline is 16 December 2026. The priority is a stable,
emotionally effective playable gift---not maximum feature count.

### Priority order

1.  Preserve a working playable build.
2.  Finish the villa's architectural shell and navigation.
3.  Add recognizable furniture and a coherent atmosphere.
4.  Make the physical photo system reliable throughout the villa.
5.  Add personal memory content and the letter experience.
6.  Polish the main menu and overall flow.
7.  Consider online shared-memory functionality only if time and
    stability allow.

Do not let ambitious future architecture or online infrastructure
destabilize the local birthday build.

### Explicitly deferred

-   Supabase integration and online synchronization.
-   Multiplayer or simultaneous co-op.
-   A general-purpose furniture editor.
-   Unnecessary UI redesign.
-   Paid assets or paid dependencies.
-   Features unrelated to the core shared-home/memory experience.

## 4. Technical baseline and project conventions

-   Godot **4.7.2**.
-   GDScript.
-   First-person 3D.
-   Windows and macOS are target platforms.
-   `villa_layout.json` is the source of truth for the villa's spatial
    data.
-   The current project already has scene, script, test and content
    directories. Reuse the established conventions instead of replacing
    the architecture.
-   Keep data-driven content data-driven. Do not hardcode a second,
    conflicting floor plan or furniture arrangement.
-   Avoid broad refactors. Change only what is needed for the current
    task.
-   Preserve stable IDs and saved user data.

### Important data integrity rule

A photo/memory record is the identity of the memory and its image
metadata. A physical Polaroid is a world representation of that record.
Do not create a second memory record just because a photo is moved,
picked up or placed on another surface.

Never delete a memory or image because a world placement cannot be
restored. If a placement becomes invalid, preserve the memory and image
and recover it as unplaced, using the existing safe recovery behavior.

## 5. Villa layout source of truth

The project contains:

`content/architecture/villa_layout.json`

This JSON is the authoritative source for the villa plan and its
site/furniture/gallery data.

### Coordinate conventions established in Task 09.17

-   Units: meters.
-   Plan X axis: east.
-   Plan Y axis: south.
-   Godot world X = plan X.
-   Godot world Z = plan Y.
-   Godot world Y = vertical.
-   Floor-to-floor height: 3.0 m.
-   Wall height: 2.7 m.
-   Exterior wall thickness: 0.25 m.
-   Interior wall thickness: 0.15 m.

Do not casually change these conventions. Every generated room, wall,
opening, furniture item, gallery surface and exterior feature must use
the same coordinate conversion.

### Ground floor (floor 0)

The planned ground-floor areas are:

-   Living room.
-   Kitchen and dining area.
-   Study.
-   Entrance hall.
-   WC.
-   Staircase.

### Upper floor (floor 1)

The planned upper-floor areas are:

-   Master bedroom.
-   Girl's bedroom.
-   Boy's bedroom.
-   Ensuite bathroom.
-   Upper hallway.
-   Stairwell void.
-   Balcony.

### Architectural openings

The layout specifies openings that must be real geometric gaps, not
transparent or painted rectangles:

-   Door: 0--2.1 m.
-   Window: 0.9--2.1 m.
-   Glass opening: 0--2.4 m.

The generator should create the wall sections around the opening and
appropriate collision geometry. Do not create a full solid wall behind a
visually transparent opening.

------------------------------------------------------------------------

## 6. Implemented systems and historical task record

The following is based on the development reports and decisions recorded
so far. Where no desktop playthrough or visual inspection occurred, that
is stated.

### 6.1 Main playable foundation

The project has an initial playable first-person foundation:

-   Main menu.
-   Enter the house.
-   WASD movement.
-   Mouse look.
-   Space to jump.
-   E interaction placeholder / interaction system.
-   Esc pause.
-   Return to menu.

The user previously confirmed the basic project could launch and the
house could load. The current state may have evolved since then; confirm
against the project before relying on old assumptions.

### 6.2 Memory storage and import foundation

The existing memory architecture includes:

-   `MemoryRecord` as the identity and image metadata for a memory.
-   `SaveManager` as the authority for importing images, managing
    placement metadata and persisting changes.
-   Imported images copied into `user://memories/media/`.
-   Image references stored in the memory data (previously observed as
    `local://...`).
-   Memory records persisted in JSON.
-   Existing Memory Shelf / FileDialog workflow.

Do not bypass `SaveManager` for importing, assigning, unassigning or
saving memory data.

### 6.3 Task 09.10 --- SaveManager placement operations

Reported implementation:

-   `assign_memory_to_frame`
-   `unassign_memory_from_frame`
-   `move_memory_to_frame`

Expected safeguards:

-   Validate memory IDs and frame IDs.
-   Reject unknown or non-unique frame IDs.
-   Reject occupied destinations.
-   Save safely and roll back in-memory state if saving fails.
-   Preserve unrelated record fields, image references and metadata.
-   Emit the appropriate change signal.
-   Legacy duplicate frame assignments should not be silently resolved
    by selecting an arbitrary record.

Automated tests were reported as passing at the time.

### 6.4 Task 09.11 --- Physical Polaroid carrying

Reported implementation:

-   `photo_carry_controller.gd`
-   `polaroid_photo.gd`
-   `polaroid_photo.tscn`
-   Player hierarchy changes.

The player can hold a physical 3D representation of a photo. The
controller stores the memory ID rather than duplicating the memory data.
The visual uses the image stored by the existing memory system and fits
the source image's aspect ratio.

No reliable desktop visual inspection was recorded at implementation
time.

### 6.5 Task 09.12 --- Camera import workflow

Reported implementation:

-   `photo_camera.gd`
-   `photo_camera.tscn`
-   Camera placed on the living-room coffee table.
-   Interacting with the camera opens the existing file picker.
-   A valid image is imported through `SaveManager.create_memory`.
-   The new memory starts unplaced and is carried by the player.
-   Canceling the picker makes no import/copy.
-   Invalid import is not carried.
-   Import is blocked while already carrying a photo.
-   Picker interaction gates movement/interactions and Esc closes it.

The camera workflow was reported as passing automated checks. Mouse
recapture was not verified through a desktop playthrough.

### 6.6 Task 09.13 --- Prepared wall frames: placement and pickup

Reported behavior:

-   Carrying a photo + targeting an empty prepared frame + E assigns it.
-   Carry is cleared only after successful save.
-   Carrying a photo + targeting an occupied frame does not overwrite
    the existing photo.
-   Not carrying + targeting an occupied frame opens the viewer and
    allows pickup.
-   Pickup unassigns the old placement and carries the same memory ID.
-   If carrying fails after unassignment, the code attempts to restore
    the previous assignment.

No memory duplication should occur during these operations.

### 6.7 Task 09.15 --- Free physical photo placement

The architecture was extended beyond fixed prepared slots.

Reported implementation includes:

-   Optional placement metadata on `MemoryRecord`.
-   `SaveManager` support for surface-relative placement.
-   `photo_placement_surface.gd`
-   `free_placed_photo.gd`
-   `free_placed_photo.tscn`
-   Updates to `room_blockout.gd`, `interaction_controller.gd`,
    `game.gd`, `photo_carry_controller.gd`, `polaroid_photo.gd`,
    `memory_ui.gd` and `ui_manager.gd`.
-   A placement preview while carrying.
-   Valid/invalid placement state.
-   Placement on supported wall surfaces.
-   Pickup and repositioning.
-   Stable surface IDs derived from room/wall/segment data.
-   Persistence of placement data.
-   Recovery behavior for missing/invalid saved surfaces: preserve the
    memory/image and clear only the invalid placement.

The intended data rule is one placement form per memory:

-   Existing `frame_id` for prepared placement slots, or
-   Optional free `placement` data for a surface-relative placement, or
-   Neither when unplaced/carried.

Do not store both placement forms for the same record.

Tests reported as passing at the time included placement, pickup,
reposition, reload persistence, invalid/overlap handling, missing
surface recovery, rollback and preservation of metadata/image
references. Some unrelated/headless checks failed and are recorded
below.

### 6.8 Task 09.16 --- Placement UX and Polaroid visual improvements

The user identified four issues:

1.  Not all walls accepted photos; the preview was not visible.
2.  No crosshair, making the target unclear.
3.  The photo looked like it was mounted on an oversized blank white A4
    sheet.
4.  The preview needed slow left/right rotation using Q/R.

Copilot reported implementing:

-   Explicitly registered wall-panel surfaces and selected solid wall
    features such as window sills and wall headers.
-   Openings and arbitrary unsupported geometry remain ineligible.
-   Placement preview shown along the camera-centered interaction ray.
-   Green/red validity indication.
-   Crosshair using the same validity state, hidden while gameplay UI is
    open.
-   Polaroid backing dimensions adapted to source image aspect ratio,
    with balanced margins and a wider lower margin.
-   Minimum dimensions for extreme aspect ratios.
-   Hold R to rotate clockwise and Q counterclockwise.
-   Rotation around the target wall's local normal.
-   Rotation persisted in placement metadata and retained on pickup.
-   Legacy placement data without rotation defaults to zero.

Copilot reported editor/import scan, game headless launch, photo
placement test, camera import test, interaction system test and memory
store test as passing. However:

-   `house_environment_test` failed on an existing `PhotoCamera`
    collider-without-visible-geometry assertion.
-   `memory_ui_flow_test` failed on mouse-recapture assertions in
    headless mode.
-   No desktop playthrough or visual inspection was performed.
-   The validation harness had issues with temporary copies and Godot
    GUI-subsystem execution. Treat the automated report cautiously
    rather than assuming every check was fully reliable.

### 6.9 Known photo placement edge case --- frame behind a wall

The user reported that a pre-existing photo frame behind a wall prevents
new placement on both the front and back sides of that wall.

Potential causes discussed:

-   The existing frame's collision shape may be blocking the placement
    overlap/raycast check.
-   The placement system may be treating the frame as an obstacle rather
    than ignoring the target wall's own photo-frame child.
-   The surface target or normal may be incorrectly resolved around the
    frame.

This has not yet been diagnosed or fixed. It is explicitly carried
forward as a known issue.

Do not redesign the placement system to fix it. When addressed, inspect
the exact collision/query filtering and target surface logic. The
intended behavior is that an existing mounted photo should not make both
sides of an otherwise valid wall unusable. At the same time, do not
allow placement through solid walls or unrelated obstacles.

### 6.10 Task 09.17 --- Ground-floor architecture

The user launched Task 09.17 with this objective:

-   Use `villa_layout.json` as the source of truth.
-   Generate ground-floor rooms and walls from JSON.
-   Generate floor surfaces and wall segments.
-   Implement real door/window/glass openings.
-   Generate collision geometry.
-   Preserve existing living-room functionality and player navigation.
-   Preserve photo placement architecture, stable IDs, saved memories
    and image files.
-   Do not implement upper floor, furniture, exterior, letters, Supabase
    or UI redesign.

Copilot inspected:

-   `content/architecture/villa_layout.json`
-   `scripts/house/villa_ground_floor.gd`
-   `scenes/house/villa_ground_floor.tscn`
-   `scenes/house/house.tscn`
-   `tests/house_environment_test.gd`
-   `README.md`
-   `scripts/house/house_materials.gd`
-   `scenes/main/game.tscn`
-   `scripts/player/player_controller.gd`
-   related test and layout sections.

It also read a Copilot checkpoint:

`009-building-villa-ground-floor.md`

The transcript shows edits to the generator and scenes and a
static/editor check reporting no problems. However, the available output
does not contain a clean, complete final summary for Task 09.17.
Therefore, consider the ground-floor implementation **reported as
attempted/implemented, but not independently confirmed in this
continuity record**. Confirm the current files and test results before
extending the generator.

### 6.11 Task 09.18 --- Upper floor, staircase and balcony

The user then launched Task 09.18. Its objective:

-   Generate all upper-floor rooms from the JSON.
-   Respect the 3.0 m floor-to-floor height.
-   Generate openings.
-   Keep the stairwell void genuinely open.
-   Add a walkable staircase about 1.2 m wide, rising about 3.0 m,
    following the JSON notes.
-   Add visible individual steps and appropriate collision.
-   Connect both floors without gaps.
-   Generate the balcony and connection.
-   Add guardrails and balcony railings where needed.
-   Preserve player controller, interaction system, photo IDs and saved
    data.
-   Avoid duplicate geometry and unrelated refactors.

Copilot explicitly read the layout note and stated that it defined a
straight 1.2 m-wide flight from plan X=14 to X=8.8, rising 3 m westward.

The planned implementation approach stated in the transcript was:

-   Extend the existing generator to emit floor 1.
-   Preserve floor-0 surface IDs.
-   Exclude the declared upper stairwell void from floor geometry.
-   Add visible stair treads on a continuous walkable collision ramp.
-   Add guardrails and balcony rails.

The transcript then shows several edits and checks. It created a
temporary validation copy and attempted editor/import and
`house_environment_test` validation. The first run did not produce a
readable expected log; a retry and log inspection followed. The pasted
transcript ends before a complete final report.

**Task 09.18 status, confirmed 3 December 2026 evening:** the upper
floor, stairwell void, staircase, and balcony rails are present in
`villa_ground_floor.gd`. `house_environment_test` initially failed its
walk probe: the upper-hall floor covered the lower part of the flight,
so a standing body hit the slab and could not climb. The generator now
omits upper-floor slabs along the stair where headroom is under 2.05 m.
The JSON void itself is unchanged. After that cut, the same headless
probe walks up to about (8.74, 3.00) and back down to about (13.57, 0.30).
`house_environment_test` then exited 0.

### 6.12 Current project status summary

  -----------------------------------------------------------------------
  Area                                Status in this record
  ----------------------------------- -----------------------------------
  First-person playable foundation    Previously working; current build
                                      should be confirmed

  Memory import/storage               Implemented

  Physical Polaroid carrying          Implemented; visual quality should
                                      be checked by user during normal
                                      play

  Camera import                       Implemented

  Prepared frame placement/pickup     Implemented

  Free wall placement                 Implemented/reported

  Preview, crosshair, Q/R rotation    Implemented/reported; desktop
                                      visual check intentionally not
                                      requested

  Photo persistence                   Implemented/reported; test report
                                      exists but should be treated
                                      cautiously

  Frame-behind-wall bug               Fixed 4 Dec (regression test)

  Ground-floor villa generation       Task 09.17 attempted; final
                                      validation report unavailable

  Upper floor/staircase/balcony       Present; house_environment_test
                                      walk probe passes (4 Dec)

  Furniture                           Implemented; house_environment_test
                                      checks every JSON id once at its
                                      JSON position (4 Dec)

  Gallery wall JSON integration       Implemented 4 Dec: 19 surfaces,
                                      automated tests pass

  Exterior, lighting, atmosphere      Implemented 4 Dec (09.21); tests +
                                      Claude screenshots, user not yet

  Letter system                       Local letters implemented;
                                      mailbox + envelope re-placed in the
                                      villa study (4 Dec)

  Online shared memory                Deferred

  Birthday ending                     Implemented; lantern re-placed on
                                      the master-bedroom balcony (4 Dec)
  -----------------------------------------------------------------------

------------------------------------------------------------------------

## 7. Remaining planned tasks

The following task specifications were prepared by the user. Preserve
their intent and order unless a repository inspection reveals
dependencies or conflicts.

### Task 09.19 --- Implement Villa Furniture and Interior Objects

**Objective:** Implement all furniture entries defined in the
`furniture` array of `villa_layout.json`.

Do not replace the JSON furniture list with an independently invented
arrangement.

#### Requirements

Every furniture item must:

-   Use its existing stable ID.
-   Use its specified floor and X/Y coordinates.
-   Respect dimensions and height.
-   Be recognizable as a low-poly object.
-   Use suitable materials and colors.
-   Avoid blocking doors, stairs and essential walking paths.

Required categories include:

-   Sofa, armchairs, rugs and coffee table.
-   Sideboard and plants.
-   Kitchen counter, refrigerator and island.
-   Kitchen stools, dining table and chairs.
-   Study desk, chair and bookshelf.
-   Entrance shoe bench.
-   Master bed, bedside tables and wardrobe.
-   Other bedroom beds, desks and wardrobes.
-   Balcony table and chairs.
-   Bathtub, shower base, toilet and vanity.

Do not represent every item as a plain rectangular box. Use reusable
generation functions/scenes and primitive/procedural geometry with
details such as legs, cushions, handles, shelves, tabletop thickness and
fabric-like color variation.

#### Visual direction

-   Warm beige and cream.
-   Soft brown wood.
-   Muted pink.
-   Warm orange.
-   Desaturated green.
-   Lived-in and comfortable rather than identical placeholder blocks.

#### Technical constraints

-   Data-driven furniture definitions.
-   Collision only where appropriate.
-   Do not obstruct movement unexpectedly.
-   Preserve photo placement, camera interaction and memory systems.
-   Avoid duplicate furniture on scene reload.
-   Do not modify the source JSON unless a genuine schema problem
    requires it.
-   No letters, online functionality, new menus or unrelated gameplay
    systems.
-   No general-purpose furniture editor.

#### Validation/reporting

Run relevant automated headless checks and editor/import checks. Do not
launch desktop visual tests or capture screenshots.

Report:

-   Number of furniture entries implemented.
-   Reusable components created.
-   Files changed.
-   Automated check results.
-   Remaining simplified geometry.

**Dependency:** Confirm Task 09.17 and 09.18 geometry/navigation first.
Furniture should not be placed into a floor that is missing or
incorrectly generated.

### Task 09.20 --- Integrate the 19 Villa Gallery Walls with the Photo Placement System

**Objective:** Integrate all 19 gallery wall definitions in
`villa_layout.json` with the existing photo placement architecture.

The existing system already supports:

-   Image import.
-   Physical Polaroid carrying.
-   Free wall placement.
-   Placement preview and crosshair.
-   Q/R rotation.
-   Pickup and repositioning.
-   Save/restore of placements.

Do not rebuild this system.

#### Requirements

-   Load all gallery wall definitions from JSON.
-   Register each as a valid `PhotoPlacementSurface`.
-   Preserve exact stable IDs from JSON.
-   Respect floor index, axis, fixed coordinate, from/to coordinates and
    surface normal.
-   Use the existing plan-to-Godot coordinate conversion.
-   Respect usable vertical range of approximately 0.4--2.2 m above each
    room floor.
-   Ensure normals face the correct room side.
-   Support preview, rotation, pickup and repositioning.
-   Reject placement outside the gallery wall span.
-   Keep existing free-placement surfaces working.

#### Compatibility

-   Do not rename placement IDs.
-   Do not silently invalidate saved placements.
-   Do not duplicate photo records.
-   Do not change image references or metadata.
-   Preserve rotation values.
-   If an old surface no longer exists, preserve the memory and image
    and use safe recovery behavior.

#### Collision and known issue

-   Gallery surfaces must not be blocked by their own wall colliders.
-   Do not allow placement through solid walls or unrelated obstacles.
-   Keep the known frame-behind-wall issue documented.
-   Do not expand this task into an unrelated redesign of the placement
    system.

Do not redesign the Polaroid, memory UI, camera import workflow or save
format unless strictly necessary.

#### Validation/reporting

Run photo-placement and persistence tests. Do not perform desktop visual
testing, screenshots or a separate visual audit.

Report:

-   Number of gallery walls registered.
-   Their stable IDs.
-   Compatibility behavior.
-   Automated test results.
-   Remaining limitations.

**Dependency:** Task 09.17 and 09.18 must establish the correct
floor/wall geometry. Task 09.20 should register the gallery surfaces
against that final geometry without changing their JSON identity.

### Task 09.21 --- Implement Villa Exterior, Lighting and Atmosphere

**Objective:** Complete the exterior and establish a coherent cozy
visual atmosphere, using existing site data in `villa_layout.json`.

#### Exterior elements

-   Plot boundaries: 30 × 34 m.
-   House position on plot.
-   Terrace.
-   Pool deck.
-   Swimming pool.
-   Driveway.
-   Picnic pergola.
-   Picnic table.
-   Trees.
-   Connecting outdoor path.

Respect JSON positions and dimensions. Create a coherent outdoor
environment rather than an empty plane with a few cubes.

#### Requirements

-   Outdoor ground/terrain surface.
-   Terrace and pool deck with suitable materials.
-   Recognizable low-poly swimming pool and water.
-   Driveway and connecting path.
-   Pergola and picnic area.
-   Recognizable low-poly trees and outdoor plants.
-   Appropriate collision and boundaries.
-   Walkable connections between house, terrace and accessible outdoor
    areas.
-   Do not block doors, windows or important paths.

#### Lighting and atmosphere

Implement:

-   Coherent directional sunlight.
-   Warm sunset-like lighting.
-   Soft ambient illumination.
-   Balanced indoor/outdoor light.
-   Warm point lights in important rooms.
-   Functional warm lamps where appropriate.
-   Subtle shadows.
-   Consistent material palette.

Use warm beige, cream, soft brown, muted pink, warm orange and
desaturated green. Avoid excessive bloom, oversaturation, harsh lighting
and unnecessary effects.

#### Technical constraints

-   Reusable lighting/environment components.
-   Avoid hundreds of unnecessary light sources.
-   Keep performance reasonable on Windows and macOS.
-   Preserve interactions and saved data.
-   Do not alter photo placement architecture.
-   Modular, maintainable exterior geometry.
-   No birthday ending, letter system, Supabase, multiplayer or new UI.
-   No paid assets/dependencies.

#### Validation/reporting

Run relevant automated headless checks and editor/import checks. Do not
launch desktop visual tests or capture screenshots.

Report:

-   Exterior elements implemented.
-   Lighting/environment changes.
-   Files changed.
-   Automated check results.
-   Remaining limitations.

------------------------------------------------------------------------

## 8. Features planned beyond Tasks 09.19--09.21

These are part of the broader game vision but are not part of the three
immediate architecture tasks.

### 8.1 Immersive letter system

**Status 4 Dec 2026: first version implemented** (see change log). Still
open: handwritten font, paper texture, a date-locked "open on" condition.

Letters should be physical objects in the house, not merely a generic
menu.

Intended interaction:

-   Papers or stationery placed on a desk.
-   Interact to write or edit a letter.
-   Choose where it should physically appear: fridge, corkboard or
    another special place.
-   A visible title/label on the outside or header when pinned.
-   Folded-paper presentation and an opening animation.
-   Read the full contents.
-   Preserve/edit letters as appropriate.

"Open When" letter categories discussed:

-   Open when you miss me.
-   Open when you are sad.
-   Open when you need a hug.
-   Open when you cannot sleep.

Do not implement this until the house and core photo loop are stable.

### 8.2 Main menu and home flow

**Status 4 Dec 2026: "My Homes" screen implemented** (see change log).
Shared homes only open the local house; syncing is not built.

Intended future flow:

-   Main menu.
-   "My Homes" or equivalent.
-   Create a home.
-   Join an existing home using an invitation code.
-   Local/offline use must not require login.

Do not make login a prerequisite for the birthday build.

### 8.3 Online shared-memory architecture (future)

Longer-term idea:

-   Two separate accounts, one for each partner.
-   Both users can add and edit memories/photos/letters.
-   Supabase Auth.
-   PostgreSQL.
-   Supabase Storage.
-   REST/API integration.
-   Row Level Security (RLS).

This is explicitly postponed. Do not add a cloud dependency to the
local/offline birthday version. Never expose a Supabase `service_role`
key in a client build.

------------------------------------------------------------------------

## 9. GitHub Copilot quota and working rules

This is a critical project constraint.

The user has GitHub Copilot Pro, with a limited monthly allowance. At
the beginning of December 2026, the user had already consumed a
substantial portion of the monthly quota. The quota ran out during Task
09.18. The exact remaining balance and reset date should be checked in
the user's account rather than assumed.

### Non-negotiable rules

1.  **Never ask Copilot to perform desktop visual tests.**
2.  Never ask Copilot to capture screenshots.
3.  Never spend Copilot quota on a separate visual audit.
4.  Do not use Copilot for routine verification that can be performed by
    the user opening the game normally or by reviewing existing output.
5.  Do not ask Copilot to repeat a task merely because its final report
    was interrupted.
6.  Do not issue broad refactors or speculative fixes.
7.  First diagnose the issue from available evidence.
8.  Use Copilot only when actual code changes are required.
9.  When a code change is necessary, prepare one focused, complete
    prompt with explicit scope, compatibility constraints and automated
    checks.
10. Do not automatically suggest another Copilot task after every
    response.

### Preferred division of work

**Assistant:**

-   Maintain the project plan and continuity record.
-   Analyze Copilot transcripts, errors, diffs and code the user shares.
-   Identify the likely root cause before proposing code changes.
-   Review architecture and data compatibility.
-   Prepare efficient, narrowly scoped implementation prompts only when
    needed.
-   Help interpret automated test results.

**User:**

-   Run the game normally in Godot when a real play check is useful.
-   Share screenshots or describe visible behavior when they choose to.
-   Run a supplied command only when necessary and when it does not
    consume Copilot quota.
-   Decide when to spend remaining Copilot allowance.

**Copilot:**

-   Implement actual code changes.
-   Run relevant automated headless tests and editor/import checks when
    practical.
-   Report files changed, behavior implemented, tests and limitations.
-   Never perform desktop visual testing or screenshot capture.

### Testing honesty

Distinguish these states clearly:

-   **Implemented:** code was changed.
-   **Static/editor checked:** scripts/resources were checked for
    parse/import issues.
-   **Automated test passed:** a named automated test completed
    successfully.
-   **Headless launch passed:** the game or scene launched in headless
    mode.
-   **Desktop visually checked:** only if the user actually opened and
    inspected it.

Do not claim a visual result based on a headless test. Do not call a
test passed if the process did not complete reliably or the exit
status/log is missing.

------------------------------------------------------------------------

## 10. Immediate next steps

The next session should not blindly start Task 09.19. Task 09.18 was
interrupted, and its completion state is unknown.

Recommended sequence:

### Step 1 --- Establish the actual repository state

Without spending Copilot quota:

-   Open the project in Godot and confirm it imports.
-   Check whether the project launches.
-   Check whether the current house contains the expected upper-floor
    scene/geometry.
-   Review the current Git diff or changed files if available.
-   Inspect the final portion of `scripts/house/villa_ground_floor.gd`
    and the relevant house scene wiring.
-   Inspect the current `house_environment_test` result/log if one
    exists.

Do not request a screenshot or desktop audit from Copilot. If the user
independently chooses to share a screenshot, analyze it.

### Step 2 --- Finish or repair Task 09.18 only if needed

If the upper floor, stairwell void, staircase and balcony are not fully
implemented, identify the exact missing pieces. Do not rerun the entire
task if only a small section remains.

If the implementation exists but validation is incomplete, use existing
headless checks or a minimal direct command rather than another Copilot
implementation task.

### Step 3 --- Confirm architecture and navigation

Before furniture:

-   Confirm both floors exist.
-   Confirm the stairwell void is open.
-   Confirm the staircase connects the two floors.
-   Confirm doors/openings are traversable.
-   Confirm player collision does not trap the player.
-   Confirm the existing living-room interaction systems still load.

### Step 4 --- Task 09.19: furniture

Only proceed after the floor geometry is stable. Furniture should use
JSON IDs and coordinates and must not obstruct navigation.

### Step 5 --- Task 09.20: gallery walls

Register all 19 JSON gallery walls (G09 was removed in the revised layout) and preserve stable IDs and memory
placement compatibility. This is also the right stage to revisit the
known frame-behind-wall placement edge case if evidence shows the same
collision filtering is involved. Keep the fix narrow.

### Step 6 --- Task 09.21: exterior and atmosphere

Complete the outdoor environment and lighting after the interior
architecture/furniture are stable.

### Step 7 --- Letters and birthday-specific content

Only after the core house and photo loop are stable. Keep the scope
realistic for the deadline.

------------------------------------------------------------------------

## 11. Known risks and things not to break

### Photo and save-data risks

-   Existing saved memory records and image files must remain intact.
-   `frame_id` and optional free `placement` must not conflict.
-   Surface IDs must remain stable or have an explicit compatibility
    migration.
-   Layout changes can invalidate surface-relative placement IDs.
-   Missing placement surfaces must not delete memories or image files.
-   Rotation values must survive load/save and pickup/reposition.
-   Existing photos must not block both sides of a wall from accepting
    new photos.

### Architecture risks

-   Do not generate duplicate walls or floors when extending the villa.
-   Do not accidentally fill the upper stairwell void.
-   Do not leave gaps between staircase and floor landings.
-   Do not create a staircase that looks walkable but has unusable
    collision, or vice versa.
-   Do not allow furniture to block doorways, stairs or key paths.
-   Do not create collision for decorative objects unless needed.
-   Do not let gallery wall collision interfere with photo placement.

### Performance risks

-   Avoid excessive light sources.
-   Avoid unnecessarily dense procedural geometry.
-   Keep material and mesh generation reusable.
-   Test Windows/macOS compatibility where feasible.

### Scope risks

-   Do not begin Supabase or multiplayer before the offline experience
    works.
-   Do not spend scarce Copilot quota on visual audits.
-   Do not polish secondary systems while core navigation or photo
    placement is broken.

------------------------------------------------------------------------

## 12. Useful project paths

Paths observed in the development transcript:

``` text
content/
  architecture/
    villa_layout.json

scripts/
  house/
    villa_ground_floor.gd
    house_materials.gd
  player/
    player_controller.gd

scenes/
  house/
    villa_ground_floor.tscn
    house.tscn
  main/
    game.tscn
  player/
    player.tscn

tests/
  house_environment_test.gd
  house_environment_test.tscn
  interaction_system_test.gd
```

Photo-related paths observed in prior tasks include:

``` text
scripts/
  ... memory / save manager ...
  ... photo_camera.gd ...
  ... photo_carry_controller.gd ...
  ... photo_placement_surface.gd ...
  ... free_placed_photo.gd ...
  ... polaroid_photo.gd ...

scenes/
  ... photo_camera.tscn ...
  ... free_placed_photo.tscn ...
  ... polaroid_photo.tscn ...
```

The exact paths for every photo script should be confirmed from the
current repository. Do not assume the examples above are a complete
directory listing.

------------------------------------------------------------------------

## 13. Handover prompt for a future ChatGPT conversation

Copy the following into a new conversation and attach this Markdown
file:

> We are continuing development of **Our Little Home**, a Godot 4.7.2
> low-poly first-person memory-exploration game. Read the attached
> project continuity document carefully and treat it as the project
> history and design baseline.
>
> Be precise about what is confirmed versus what was only reported by
> Copilot. Task 09.17 ground-floor architecture was attempted, but its
> final report is missing. Task 09.18 upper floor/staircase/balcony was
> interrupted when Copilot quota ran out, so its completion state is
> unknown. Do not assume either task is fully complete.
>
> The next priority is to establish the actual repository state and
> finish only the missing parts of Task 09.18 before moving to Task
> 09.19 furniture, Task 09.20 integration of the 19 gallery walls, and
> Task 09.21 exterior/lighting.
>
> **Critical Copilot constraint:** Never ask Copilot to perform desktop
> visual testing, screenshot capture or a separate visual audit. The
> user has limited Copilot quota. Use Copilot only for necessary code
> changes, with focused and comprehensive prompts. Do not waste quota on
> routine checks or repeat tasks.
>
> The physical photo system already supports import, carrying, free
> placement, preview/crosshair, Q/R rotation, pickup/reposition and
> persistence according to previous implementation reports. Preserve
> SaveManager, MemoryRecord, image files, placement IDs and rotation
> data. Never delete a memory because a placement is invalid.
>
> Known unresolved issue: an existing photo frame behind a wall prevents
> placement on both sides of that wall. Diagnose narrowly; do not
> redesign the placement system.
>
> The source of truth for villa spatial data is
> `content/architecture/villa_layout.json`. Coordinate mapping: plan X
> -\> Godot X, plan Y -\> Godot Z, Godot Y vertical; floor height 3.0 m;
> wall height 2.7 m; exterior wall thickness 0.25 m; interior wall
> thickness 0.15 m.
>
> First, ask for or inspect the smallest useful evidence needed to
> determine the actual repository state. Do not ask the user to repeat
> information already in the continuity document. Do not immediately
> generate a new Copilot prompt before identifying what is actually
> missing.

------------------------------------------------------------------------

## 14. Change log for this continuity document

Update this document when a major task is completed or a key
architectural decision changes. For each update, record:

-   Date.
-   Task ID.
-   Files changed.
-   What was implemented.
-   Automated checks and exact outcomes.
-   Whether the user verified the feature in a normal game session.
-   Known issues or deferred work.
-   Any migration or compatibility changes affecting saved data.

Do not mark a feature "complete" solely because Copilot says it edited
the relevant files. Record the evidence level.

### 4 December 2026 --- repository state check + villa regression fix

-   **Evidence:** all headless tests were run with Godot 4.7.2 console
    build. Before the fix, `interaction_system_test`,
    `letter_system_test` and `birthday_ending_test` failed.
-   **Root cause 1 (real regression):** when the villa replaced the old
    room scenes, `house.tscn` kept only the villa and living room. The
    Library (letter mailbox + envelope) and Balcony (birthday lantern)
    were no longer in the game at all.
-   **Fix:** `scenes/house/house.tscn` now has `Study/LetterMailbox`
    (wall-mounted on the study east wall, x 3.785, z 6.5, beside the
    door), `Study/LetterEnvelope` (lying on the study desk) and
    `Balcony/BirthdayEndingTrigger` (east end of the master-bedroom
    balcony, x 5.2, y 3.0, z -1.2). These follow the PDF handover
    decisions (letters in the study; finale on the master balcony). Old
    `library.tscn`, `balcony.tscn`, `bedroom.tscn` remain unused on disk.
-   **Root cause 2 (test fixture):** `interaction_system_test` placed the
    player's feet at frame height, which put the camera above the 3.0 m
    upper slab. The helper now places the camera at the requested point.
-   **Tests changed:** `interaction_system_test.gd`,
    `letter_system_test.gd`, `birthday_ending_test.gd` (new node paths
    and villa coordinates only; no assertions removed).
-   **Results after fix (exit codes):** house_environment 0,
    interaction_system 0, memory_store 0, photo_placement 0,
    camera_import 0, letter_system 0, birthday_ending 0,
    birthday_scene_flow 0, release_settings 0, backend_foundation 0,
    memory_ui_flow 1 (known headless mouse-recapture assertion, see
    6.8).
-   **Not desktop visually checked.** Envelope/mailbox/lantern placement
    should be looked at during a normal play session.
-   **Saved data:** no change to memory/letter formats or surface IDs.
-   **(Resolved the same day: the root layout was adopted, see next
    entry.) Open decision --- two layout files:** the project root contains a
    newer `villa_layout.json` (from the PDF handover) that differs from
    `content/architecture/villa_layout.json`, which the game uses. The
    root file moves the staircase (bottom x 12.4, top x 7.2), shrinks the
    WC to 1.6 x 1.6 m, widens the upper void to x 7.2--11.4, removes
    `G09_hall_south` and changes some gallery ranges. The current content
    file was kept; the stair already works with the headroom cut. Adopting
    the root file would change floor-0/1 geometry and possibly surface
    IDs, so it is a user decision.

### 4 December 2026 --- switched to the revised (PDF) villa layout

-   **Decision (user):** the root `villa_layout.json` from the PDF
    handover is now the source of truth. It was copied to
    `content/architecture/villa_layout.json`; the previous file is kept
    at `docs/archive/villa_layout_pre_2026-12-04.json`.
-   **Layout changes:** stair x 7.2--12.4 (bottom step x 12.4, top x
    7.2, y 8.8--10); hall lobby x 12.4--14, y 7.6--10 leads to the bottom
    step; WC 1.6 x 1.6 m (y 6--7.6); upper void x 7.2--11.4;
    `G09_hall_south` removed, so there are now **19** gallery walls; some
    gallery ranges changed.
-   **Generator:** no stair code change was needed (it reads the `stair`
    and `void` rooms). The headroom cut now falls entirely inside the new
    void. **Added** `_build_stairwell_guardrails()` in
    `villa_ground_floor.gd`: collision-backed rails on the void's north
    edge (facing the upper hall) and east edge. Before this, a player
    could fall from the upper hall into the stairwell (old layout too).
-   **Tests:** `house_environment_test.gd` now reads stair/void/balcony
    bounds from the JSON instead of hard-coded old coordinates, and
    checks the new stairwell rail. Walk probe: up to (4.72, 3.00, 9.4),
    down to (13.56, 0.00, 9.4).
-   **Saved data:** all 83 photo-placement surface IDs are identical
    before and after the switch (dumped and diffed headlessly). Photos
    saved on the WC walls keep their surface ID but those walls are
    shorter/moved, so such a photo may sit at a slightly different spot.
-   **Results (exit codes):** house_environment 0, interaction_system 0,
    memory_store 0, photo_placement 0, camera_import 0, letter_system 0,
    birthday_ending 0, birthday_scene_flow 0, release_settings 0,
    backend_foundation 0. memory_ui_flow not rerun (known headless
    failure, unrelated).
-   **Not desktop visually checked.**

### 4 December 2026 --- house integrity fixes after user play check

-   **User report (desktop play, screenshot):** stair OK, but walls and
    "house integrity" wrong in the living room.
-   **Causes found:** (1) `living_room.tscn` still generated the old
    prototype furnishings (sofa, table, TV unit, lamp) on top of the JSON
    villa furniture; (2) ground-floor walls stop at 2.7 m while the upper
    slab is at 3.0 m, leaving a sky-visible gap; (3) no ceiling above the
    upper floor; slab undersides showed the wood floor material.
-   **Fixes:** `house.tscn` sets `generate_furnishings = false` on
    LivingRoom; the PhotoCamera moved onto the JSON coffee table
    (`living_room.tscn`). `villa_ground_floor.gd` adds
    `_add_wall_header()` (separate ground-floor bodies from 2.7 m to 3.0
    m, no photo surface, so surface IDs and saved local positions are
    unchanged), `_add_ceiling_face()` (plaster underside on upper slabs)
    and `_build_top_ceiling()` (flat ceiling at 5.7 m; pitched roof is
    09.21). The 3 old prepared living-room frames remain on the west
    wall.
-   **Tests:** `camera_import_test.gd` fixture now stands the player on
    the floor and waits one physics frame before the ray. All 10 tests
    exit 0 (memory_ui_flow not rerun).
-   **Visual check:** Claude captured six in-game screenshots (living,
    hall/stair, study, upper hall, balcony) with a temporary windowed
    capture scene (deleted afterwards). Living room shows no duplicate
    furniture and no wall/ceiling gap; envelope sits on the desk; lantern
    on the balcony; void guardrail visible. Lighting is still flat
    (09.21). The user has not yet re-checked.

### 4 December 2026 --- Task 09.20 gallery walls + frame-behind-wall fix

-   **Implemented:** `villa_ground_floor.gd` `_build_gallery_walls()`
    registers each `gallery_walls` entry as a `PhotoPlacementSurface`
    whose `surface_id` is exactly the JSON id. 19 walls: G01_living_west,
    G02_living_south_a, G03_living_south_b, G04_living_stub_n,
    G05_living_stub_s, G06_kitchen_south, G07_study_west,
    G08_study_north, G10_hall_west, U01_master_west, U02_girl_west,
    U03_girl_east, U04_boy_west, U05_boy_east, U06_hall_west,
    U07_hall_north_a, U08_hall_north_b, U09_hall_north_c,
    U10_hall_north_d.
-   **Geometry:** axis/fixed/from/to/normal from JSON with the existing
    plan->Godot mapping; usable height 0.4--2.2 m above the floor; face
    offset by the actual wall thickness; span ends trimmed where they run
    into a crossing wall (e.g. G04, G05, G10, U10). Surfaces sit 0.016 m
    in front of the wall face (generic surfaces: 0.012 m), so the ray
    picks the gallery inside its span and the generic surface elsewhere.
    Invalid/duplicate entries are skipped with a warning, not a crash.
-   **Compatibility:** generic `villa.floorN.*` surfaces unchanged, so
    existing placements keep working. New placements inside a gallery span
    get the gallery id. No save-format change. Gallery surfaces have no
    visible marking (same as generic wall surfaces).
-   **Frame-behind-wall fix (6.9):** root cause confirmed. The
    prepared-frame overlap check in `photo_placement_surface.gd` compared
    only the surface-local x/y and ignored depth, so a frame on one face
    blocked the other face. Now only frames within 0.12 m of the
    surface plane count. The new regression test fails without the fix
    and passes with it.
-   **Tests added (`photo_placement_test.gd`):** all 19 ids registered
    once; 0.4 m bottom / 1.8 m height; normals face into the villa; the
    ray hits G01 before the wall surface; out-of-span rejection;
    place-on-G07 + reload keeps id, position, rotation 0.2 and no frame
    id; frame-behind-wall regression. `house_environment_test` allows
    gallery ids.
-   **Results (exit codes):** house_environment 0, interaction_system 0,
    memory_store 0, photo_placement 0, camera_import 0, letter_system 0,
    birthday_ending 0, birthday_scene_flow 0, release_settings 0,
    backend_foundation 0, memory_ui_flow 1 (known, 6.8).
-   **Not done in 09.20:** automatic collage layout / folder auto-loading
    from the PDF (section 5). The three old living-room prepared frames
    still hang on G01 and block gallery placement around them.
-   **Not desktop visually checked** for placing on a gallery wall.

### 4 December 2026 --- seam fix + Task 09.21 exterior, roof, lighting

-   **User report:** striped z-fighting at wall junctions/thresholds
    upstairs and at the balcony entrance. **Cause:** the ground-floor
    wall headers added earlier ended exactly at 3.0 m, flush with the
    upper floor's top face, visible in upper door/glass openings.
    **Fix:** headers stop 1 cm lower (`HEADER_TOP_GAP`). Verified in a
    captured screenshot of an upper doorway and the balcony threshold.
-   **New `scripts/house/villa_exterior.gd`** (node `House/VillaExterior`,
    reads `site` from the layout JSON, world = plot - house origin):
    grass ground with a pool cut-out, visual surrounding land, stone
    terrace, pool deck, 1.3 m pool basin with transparent water, coping
    and invisible barrier (cannot fall in), two loungers, driveway to the
    front door, stepping-stone path, 6 x 6 m pergola with deck, slats,
    picnic table, two benches, three paper lanterns + one warm light, the
    6 JSON trees (trunk collision, low-poly canopy), hedges on the plot
    edges with the driveway left open, invisible plot boundary, and a
    gable roof (ridge east-west, 2.1 m rise, 0.45 m overhang).
-   **New `scripts/house/villa_lighting.gd`** (node `House/VillaLighting`):
    one pendant lamp (emissive shade + shadowless OmniLight3D) per lived-in
    room from the JSON (stair, void and balcony skipped).
-   **Environment:** `game.tscn` uses a warm procedural sunset sky,
    filmic tonemap, light glow and +5% saturation; ambient lowered to 0.5.
    The sun (`house.tscn`) is low, warm and comes from the north-west so it
    shines through the north glass doors. New palette keys in
    `house_materials.gd` (grass, stone, paving, pool_tile, pool_water,
    roof, hedge, bark, foliage, foliage_light, lamp_glow).
-   **Renderer note:** the project uses `gl_compatibility`; SSAO/SDFGI
    are not available there, so the atmosphere relies on sky, sun,
    tonemap, glow and lamps. Switching renderer was not done.
-   **Tests:** `house_environment_test` now checks tree count, roof, lamp
    budget (6--14, no shadows), terrace walkable at floor level and that
    a body walking at the pool stays on the deck. All 10 tests exit 0.
-   **Visual:** Claude captured screenshots (living room, master bedroom
    to balcony, terrace/pool, pergola, front door, elevated exterior).
    The user has not yet checked in play.
-   **Not done:** baked lighting, string lights, curtains/clutter,
    window glass panes, textures (all flat colours), audio.

**Current handover point:** Tasks 09.17--09.21 are implemented and
covered by passing headless tests. The user will next describe their own
vision; continue from that rather than from the old task list.

### 4 December 2026 --- user feedback batch (pool, photos, letters, menu)

Done autonomously while the user was away; the user has not yet checked
these in play.

-   **Pool exit:** the invisible barrier is gone; pool walls have
    collision and a 5-tread stone staircase with metal handrails sits at
    the east end. The treads are visual; a hidden 2 m ramp underneath
    (`PoolStepRamp`) is what the player walks on, because the controller
    cannot climb vertical steps. Test: a body walking +x from the pool
    floor ends above the deck.
-   **Fullscreen:** `window/size/mode=3` in `project.godot`; F11 toggles
    fullscreen/windowed (`AppManager.toggle_fullscreen`).
-   **Photo picker:** the camera uses the native OS file dialog when the
    platform supports it, starting in the Pictures folder.
-   **Photo viewer:** redesigned like an "inspect item" screen: the photo
    as a cream polaroid card in the middle (intro tilt/scale animation,
    Q/R rotate it), title in ink under the photo, description below,
    key hints in the bottom-right corner (F pick up, M memories, E close).
-   **Gallery walls:** every gallery wall has a slightly lighter backing
    panel (`gallery_wall` material). G01 (living west), U01 (master west)
    and U02 (girl west) also get scalloped string lights with paper
    lanterns and one warm OmniLight (counted in the lamp budget, 13/14).
-   **Letters (new design):**
    -   The study desk has a stack of writing paper with a pen
        (`House/Study/LetterMailbox`, class `LetterMailbox` kept for
        compatibility). Interact = "Write a letter" -> **Writing Desk**
        screen: letter list on the left, a sheet of paper on the right
        (title, open-when category, from/to, body) and "Where should it
        wait?": desk drawer / fridge / study corkboard.
    -   `LetterBoard` (`scripts/interaction/letter_board.gd`) on the study
        east wall (`House/Study/LetterCorkboard`, cork board with frame,
        2x3) and on the fridge door (`House/Kitchen/FridgeLetters`,
        magnets, 2x3). Each pinned letter (`PinnedLetter`) is a folded
        paper with its open-when label and title written on the front,
        a wax seal while unread, and a pin or magnet.
    -   Interacting with a pinned letter opens the viewer: the letter
        appears folded in half and unfolds (`shaders/letter_fold.gdshader`
        on a SubViewportContainer), then reads like paper. F = edit,
        E = close. Opening marks it read (seal disappears).
    -   Data: `pin_spot`/`pin_slot` added to letter records, backwards
        compatible (see `docs/letter_data_format.md`). New API
        `SaveManager.set_letter_pin`, `get_letters_pinned_at`.
    -   The fridge door now faces west (into the kitchen) instead of the
        wall. The old wall mailbox is gone; the envelope is now a small
        flat envelope on the desk.
-   **Main menu:** "Play" became **My Homes**: a card for the home on
    this device (Enter, no login), and shared homes: an explanatory note
    when the online service is not configured (current build), a Sign in
    card when signed out, or create/join forms / the shared home card
    when signed in. Shared homes still open the local house; there is no
    sync. New `scripts/ui/homes_panel.gd`, test `homes_menu_test`.
-   **Tests:** 12 headless tests; 11 exit 0. `memory_ui_flow_test` still
    fails only on the known headless mouse-recapture checks (6.8).
    `letter_system_test` now also covers pinning, capacity, the unfold
    animation and pin persistence.
-   **Noticed in data:** the local letter store contains leftover test
    letters such as "Editor-created note" from earlier test runs. They
    were not deleted; the user can remove them in the Writing Desk.

### 4 December 2026 --- ideas batch (photo strings, textures, sealed letter, audio, menu)

Chosen by the user from the idea list; done in one autonomous run. The
user has not yet checked these in play.

-   **Photo strings:** `PhotoStringSurface` (extends
    `PhotoPlacementSurface`) draws sagging twine rows with nails; a photo
    placed there snaps its top edge to the nearest string, tilt is
    clamped to ±0.12 rad and a wooden clothespin is added. Placement data
    is the same as a normal gallery wall. Two new gallery entries with
    `"style": "strings"`: `S01_master_bed` (upper floor) and
    `S02_hall_north` (ground-floor hall), 2 rows each. Both copies of
    `villa_layout.json` are kept identical.
-   **Polaroids smaller:** max image 0.24 x 0.23 m, thinner card;
    `tests/photo_placement_test.gd` bounds use the constants.
-   **Old 3 living-room frames removed** from `living_room.tscn`. Tests
    that exercised prepared frames re-add them at runtime via
    `tests/test_frame_fixture.gd`; prepared-frame data in saves stays
    supported. No user memory used `living_frame_*`.
-   **Textures:** CC0 ambientCG 1K sets in `assets/textures/` (credits in
    `assets/CREDITS.md`), applied centrally in `house_materials.gd`
    (`TEXTURED`, world triplanar, metres per tile). Missing files only
    warn and keep the flat colour.
-   **Glass:** panes with collision in every window and over the fixed
    55% of glass doors (`villa_glass` group); wall segment indices, and so
    wall surface IDs, are unchanged.
-   **Letters:** Caveat handwriting font (OFL) for title and body, paper
    texture behind the viewer and editor. New boards: hallway by the
    front door ("Before you go...") and master bedroom ("Goodnight
    notes"), 6 slots each. Birthday letters are sealed until
    2026-12-16 (category `unlock_date`; see
    `docs/letter_data_format.md`).
-   **Audio:** `ProceduralAudio` synthesises a 38 s F-major music-box
    loop (built on a worker thread, cached as
    `user://cache/music_box_v1.wav`) plus footstep, paper, photo-place and
    chime sounds. Kenney's free packs could not be downloaded from this
    environment, so everything is generated. The music has not been
    listened to by a person yet.
-   **Main menu backdrop:** `MenuBackdrop` renders the house in its own
    world behind a dark wash, slowly orbiting; the menu panel sits on the
    left. The environment was extracted to
    `scenes/main/world_environment.tres` so the game and the menu share it.
-   **Roof shadow acne fix:** the visible roof no longer casts shadows; a
    shadow-only copy 0.15 m lower (`RoofShadow`) does.
-   **Tests:** 12 headless tests; 11 exit 0. `memory_ui_flow_test` fails
    only on the known headless mouse-recapture checks (6.8). Screenshots
    checked: menu backdrop, sealed letter, hallway and bedroom boards.

### 4 December 2026 --- play-test fixes (doors, gallery paint, room cameras, photo edit)

From the user's first play of the ideas batch.

-   **Front door was blocked** by `shoe_bench` (x 5.0-6.0 in front of
    the 5.5-6.5 door). Moved against the hall west wall (x 4.1-4.5,
    y 8.4-9.4).
-   **Master bedroom door:** the `S01_master_bed` photo strings ran
    across the 6.0-6.9 door (strings visibly crossed the opening). Now
    2.4-5.85.
-   **New regression test** (`house_environment_test`): a player-sized
    capsule must fit in and on both sides of every door, and no gallery
    or string wall may overlap a door opening on its wall. Verified it
    fails on the old layout.
-   **Gallery backing panels removed:** walls no longer have lighter
    patches; photos can go on any wall anyway. String lights stay.
-   **Photo camera in every lived-in room:** `House/PhotoCameras/*`
    (kitchen dining table, study desk, hall shoe bench, master
    nightstand, both children's desks, upper hall console, balcony
    table) plus the existing living-room camera, lowered 3 cm so it rests
    on the coffee table. New furniture `hall_console` (upper hall west
    wall). Bathrooms/WC have none. Test: each room has a camera resting
    on furniture.
-   **Edit a photo from the wall:** the photo viewer has "T Edit": title
    and description editable in place, Save/Cancel, Esc cancels; empty
    title refused. Placement is unchanged. Covered in
    `photo_placement_test`.
-   **Tests:** 12 headless; 11 exit 0; `memory_ui_flow_test` only the
    known mouse-recapture checks.

### 4 December 2026 --- KayKit furniture models

User asked for better free assets instead of box furniture.

-   Kenney's site only serves downloads through JavaScript, so the pack
    used is **KayKit Furniture Bits 1.0** (Kay Lousberg, CC0), fetched
    from its official GitHub repository into
    `assets/models/kaykit_furniture/` (glTF + one shared palette
    texture, about 1 MB). Credited in `assets/CREDITS.md`.
-   `VillaFurniture.MODEL_FOR_ID` maps layout ids to models; each model
    is fitted per axis to its JSON footprint and height and turned so
    its back matches `_back_direction()`. Chairs are 0.9 m tall (the
    layout height is the seat). Collision boxes are unchanged. A missing
    model warns and falls back to the procedural shape.
-   Still procedural: kitchen counters/island, fridge, wardrobes,
    bookshelf, bathroom pieces (no matching models in the pack).
-   Test: mapped pieces must have a `Model` child. Screenshots checked
    for living room, dining, study, master and children's rooms.

### 4 December 2026 --- bigger house, kitchen, children's rooms, prompt box

User play-test feedback with 7 images.

-   **House ×1.25:** `tools/scale_villa_layout.py` scaled walls, rooms,
    openings (centres scaled, widths kept), gallery walls and site in
    both layout copies. Plan is now 17.5 × 12.5 m. Furniture keeps its
    size; an edge touching a wall keeps its gap. Hand-placed scene nodes
    (letters, cameras, gift, player spawn, menu orbit) moved to match.
    Tests now derive plan size and stair width from the layout.
-   **Fixes:** fridge no longer enters the wall; dining chairs are 0.85 m
    from the wall so the player can pass; driveway centred on the front
    door (plot x 12.5–18.5).
-   **Photo strings:** a photo snaps to a string only inside a band from
    just above the string down to 1.2 photo heights below it; anywhere
    else on that wall is free placement without clothespins. Overlap
    rejection still applies to both kinds.
-   **Sun loungers:** rebuilt as slatted wooden loungers with legs, seat
    and back cushions and an angled backrest; side table and parasol
    between them.
-   **Birthday gift:** the yellow lantern was replaced by a pink wrapped
    box with gold ribbon, bow and tag, on the balcony at (6.6, 3, -1.5),
    clear of the chairs and inside the railing. Prompt "Open your
    birthday gift".
-   **Interaction prompt:** bottom-right box with a key-cap badge.
-   **Kitchen:** east counter is now a full kitchen run: oven, 4-burner
    hob, sink and tap, splashback, hood, wall cabinets, kettle, board,
    canisters, herbs. Island has a fruit bowl and placemats.
-   **Children's rooms:** girl room pink walls, bed with pink duvet and
    teddy, vanity desk with bulb mirror, armchair, floor lamp, floating
    shelves, rug, plant. Boy room grey-blue walls, navy duvet, desk with
    laptop and lamp, cube shelf, bean bag, ball, rug, plant. Room paint
    is clipped to each room's own wall stretch.
-   **Tests:** 12 headless; 11 exit 0; `memory_ui_flow_test` only the
    known mouse-recapture checks. Screenshots checked for kitchen, both
    children's rooms, driveway, loungers, gift and prompt.

### 4 December 2026 --- neighbourhood around the plot

User: the empty ground outside the garden looked bad; asked for a town
or anything beyond the plot.

-   New `scripts/house/villa_neighbourhood.gd`, built by
    `VillaExterior` after the roof. Visual only (no collision; the plot's
    invisible walls still keep the player in the garden). Fixed seed, so
    the layout is the same every run.
-   Street grid: 4 east-west and 4 north-south roads (asphalt, dashed
    centre line, sidewalks), the main street in front of the driveway.
    Street lamps every 32 m, 7 parked cars on the main street.
-   126 neighbour houses on 22 m lots: 1–2 floors, gable roofs in three
    colours or flat modern roofs, windows (some lit), door with canopy,
    optional garage, chimney, path/driveway, hedge or white fence,
    garden trees (round or conifer).
-   Park behind the garden: pond with stone rim, path loop, 4 benches,
    about 34 trees, bushes.
-   Horizon: 22 apartment towers to the north, two rings of hills.
    Depth fog (70–1100 m, sky unaffected) in `world_environment.tres`.
-   All parts are scaled unit meshes batched into about 70 MultiMesh
    nodes. Measured 144 fps (vsync cap) at 1280×720 in every view;
    scene load about 1.2 s.
-   **Bug fixed:** the 400 m surrounding land plane lay over the whole
    plot, so the pool basin showed green ground instead of water. The
    land is now four strips around the plot. Test: no land strip covers
    the plot; the neighbourhood has houses, only MultiMesh children and
    no collision.
-   **Tests:** 12 headless; 11 exit 0; `memory_ui_flow_test` only the
    known mouse-recapture checks. Screenshots checked: aerial, street,
    balcony (park), garden, main menu.

### 4 December 2026 --- furnishing, bathrooms, artworks, fixes

User feedback batch (5 screenshots): tiny laptop, boy-room rug looked
like a ball, drawers facing the wrong way, wardrobes were plain boxes,
girl shelf inside the string lights, empty master bedroom, empty ensuite
and WC, empty hallways, house covered only by photos, oven overlapping a
cabinet. Also asked for a file of post-release ideas.

-   **Future ideas file:** `Our_Little_Home_Future_Ideas.md` (aquarium
    with fish, a pet, general release notes). Not scheduled.
-   **Facing:** cabinet-type pieces (nightstand, cabinet, wardrobe,
    bookshelf, toilet, vanity, media, console, bathtub) now face away
    from the nearest room wall automatically (`_WALL_KINDS`,
    `_nearest_wall_direction` in `villa_furniture.gd`). Fixes drawers on
    the narrow side.
-   **Procedural pieces** (`_oriented()` holder, back = -Z): wardrobes
    (plinth, doors, handles; girl white/pink, boy charcoal, master dark
    wood with a mirror door), bookshelf, TV media unit, hall console,
    bench, vanity (one or two basins, mirror, sconces), bathtub, shower
    with glass panels, toilet with paper roll, table lamps, vases.
-   **Bathrooms:** ensuite and WC get tiled floors and walls
    (`bath_floor`/`bath_wall`, Tiles141). Ensuite: double vanity, tub,
    shower, bath mat, towel stand, laundry basket, plant. WC: toilet and
    small vanity.
-   **Master bedroom:** desk with chair and lamp, dresser, reading
    armchair with floor lamp on a corner rug, bench at the bed foot,
    bigger rug, plant.
-   **Hallways:** ground hall runners (terracotta), coat stand, console,
    plant; upper hall runner (sage), reading corner (armchair, side
    table, floor lamp), plant.
-   **Living room rearranged:** sofa faces the west wall, wall-mounted TV
    over a media unit, coffee table and armchairs moved, floor lamp. The
    living-room photo camera moved to the new coffee table; player spawn
    moved to (5, 0.15, 6.4).
-   **Children's rooms:** bigger laptop with a lit screen; the boy rug is
    a flat charcoal procedural rug (bean bag removed); girl shelf lowered
    to 0.85 m below the lanterns. Boy-room camera moved onto the shelf.
-   **Kitchen:** hob snapped to a cabinet bay, so the oven no longer
    overlaps a door; tiled splashback.
-   **Artworks:** new `scripts/house/villa_artworks.gd` builds the
    layout's `artworks` list (20 pieces): living TV + 2 paintings,
    3 gold-framed master paintings, hall quote print ("Home is wherever
    I'm with you", 16.12), skyline, mirror, 3 upper-hall prints, 4 girl
    posters, 4 boy posters. Each has a thin box on layer 3 so photos
    can't be placed over it; the player never collides. Images are
    original, drawn by `tools/generate_art.gd` (run windowed once) into
    `assets/art/*.png`.
-   **Tests:** `house_environment_test` checks every artwork (built once,
    PNG exists, blocks placement, no player collision, no overlap) and
    furniture fronts (console, sideboard, TV unit, nightstands, toilet,
    wardrobe) plus oven-vs-door overlap; a deliberate wrong expectation
    made it fail. 12 headless tests, 11 exit 0; `memory_ui_flow_test`
    only the known mouse-recapture checks. Screenshots checked for every
    changed room.
-   **Known limits:** the art is simple and flat; plants reuse the
    cactus model; tiles are one beige set.

### 4 December 2026 --- shared-home sync design

User asked to move to the backend and chose sync design first (before
live-testing the existing auth foundation).

-   New `docs/sync_design.md`: local-first sync for photos, memories and
    letters in a shared home. Status: designed, not implemented. The
    birthday build stays offline.
-   Key decisions: one local store per home (`user://homes/<uuid>/`), the
    device home is never uploaded automatically; server tables
    `home_memories`, `home_letters`, `home_letter_reads` with a global
    revision sequence and tombstones; writes only through RPCs with a
    base revision; private Storage bucket `home-media` keyed by home;
    outbox + push/pull `SyncManager`; per-field-group merge, losing local
    versions kept in `conflicts/`, edit beats delete.
-   Open questions for the owner (recommended defaults in the doc):
    copying the device home into a shared home, author-only letter
    edits, server-side hiding of sealed letter bodies, orphan media
    cleanup in v1.
-   Phases 0--1 (local Supabase tests, per-home stores) are safe before
    16 December; schema and sync engine after it.

### 4 December 2026 --- owner decisions on backend and sync

-   **Correction:** "Do not add a cloud dependency to the birthday
    version" (8.3) was not the owner's decision. The owner wants sync
    working **before 16 December 2026**: he adds photos and letters,
    then gives the home to Naz, and both use it online. Offline play
    must still work.
-   Device home: copied into the online home when it is created; the
    local files stay as a backup.
-   Letters: only the author edits the text; both can open, move and
    delete. No date seal: the author writes a free "open when" sentence
    on the envelope; the reader may open any time.
-   Leftover uploads: no server cleanup needed for the birthday.
-   Code is on GitHub: `PrintOzgurYavuz/our-little-home` (public, renamed
    from the old game-jam repo; user photos and the handover PDF are not
    in it).
-   Supabase: the owner has an account linked to GitHub, no
    organization or project yet.

### 4 December 2026 --- Supabase project live, sync implemented

-   Supabase project `pkongghflmbmcxbrxvyo` (Frankfurt) set up by the
    owner. Both migrations applied through the SQL editor; email
    confirmation turned off. The game's config lives only in
    `user://supabase/config.json` (not in git).
-   Two throw-away accounts `test-a@ourlittlehome.test` and
    `test-b@ourlittlehome.test` (passwords in the session scratchpad
    only) own the homes "Test home A" and "Test home B only". The owner
    may delete them in Authentication → Users.
-   New: `scripts/sync/sync_manager.gd` (autoload), per-home stores in
    `SaveManager`, photo upload/download in `BackendClient.request_raw`,
    "On the envelope" open-when sentence in the writing desk, author-only
    letter words, My Homes enters the shared home and copies the device
    home into a newly created home. The birthday date seal is gone.
-   Tests: server check 28/28, end-to-end sync probe 19/19 (two accounts),
    headless suite 11/12 (`memory_ui_flow_test` only the known
    mouse-recapture checks). The owner's device-home files were compared
    before and after: unchanged. Writing desk and letter preview checked
    by screenshot.
-   Still open: "Remember this device" stores the refresh token in plain
    local storage; no conflict screen; no member removal.

### 4 December 2026 --- keep signed in securely, sync status in game

-   Chrome with the Claude extension now works for browser tasks (Opera
    does not: no tab-group API).
-   Screens checked by screenshot: My Homes signed out/in, account panel
    signed out/in, pause menu in a shared home.
-   **Keep me signed in** is on by default and stores the refresh token
    encrypted (new `scripts/backend/secure_store.gd`: Windows DPAPI via
    PowerShell on a background thread, macOS Keychain untested). Live
    check: file version 2 without the plain token, restore after a
    simulated restart works, sign-out removes the file. Unit checks in
    `backend_foundation_test`.
-   Account panel text no longer says letters stay on this device.
-   Pause menu: sync line ("Everything is in sync (last at HH:MM)",
    offline/waiting count/problem) and **Sync now**, only in a shared
    home.
-   Tests: headless 11/12 (known `memory_ui_flow_test` mouse checks),
    live sync probe 19/19, server check 28/28; the owner's device-home
    files unchanged.

### 4 December 2026 --- Windows and Mac builds

-   Naz's computer is a Mac. Export templates 4.7.2 installed; new
    `export_presets.cfg` with **macOS** (universal, ad-hoc signed, not
    notarized) and **Windows Desktop** (x86_64, one exe) presets. Tests,
    tools, docs and SQL are left out of the builds.
-   `config/supabase.json` (gitignored, publishable key only) is packed
    into the build; a `user://` config still wins. Project setting
    "Import ETC2 ASTC" turned on (required for Apple Silicon).
-   `--self-check` user argument writes `user://self_check.txt`
    (version, OS, online config, server reachable, secure storage).
-   Windows build tested: self-check with the user config moved aside
    gave online_configured=true, server status 200, secure_storage=dpapi;
    a 12 s windowed run had no script errors.
-   Mac build: `build/macos/Our Little Home.zip` (82 MB) contains the
    `.app` with an executable binary, the pck and the bundled config.
    **Not run on a Mac yet**; Keychain path untested. First launch needs
    right-click → Open because it is not notarized.
-   Headless suite after reimport: 11/12 (known `memory_ui_flow_test`
    mouse-recapture checks).

### 4 December 2026 --- itch.io and first Mac test

-   Builds are on itch.io (restricted page
    `printozguryavuz.itch.io/our-little-home`, channels `mac` and
    `windows`, pushed with butler so the itch app updates installs). A
    download key link was made for the friend's Mac test.
-   First Mac test: the game opens (macOS shows the unsigned-app
    warning), sign-up and joining the shared home worked, but the panel
    said "Supabase returned an unreadable response". Cause: `get_my_home`
    answers a literal `null` for an account without a home, and
    `JSON.parse_string("null")` returns null, so it was treated as a parse
    error. Fixed in `backend_client.gd` (real parse errors only); joining
    and a later successful refresh replace the old message.
-   Headless suite 11/12 (known `memory_ui_flow_test`), live sync probe
    0 failures. Pushed as 0.1.1.

### 4 December 2026 --- owner's wish list, first batch (0.1.2)

-   Owner's long list after the Mac test (boards, wall colours, study,
    TV unit, letters placeable like photos, doors with animation, garage
    and car, wider modern fridge, stair snag, leaving the garden / back
    garden / nicer boundary, record player by the pool, string lights and
    decor on the pergola, lounge seating and BBQ, stair texture, dog house
    and bowl, mirrored photos, automatic sync, characters seeing each
    other, My Homes with "add a home" (offline or shared, create or join),
    clearer sign-in/sign-up errors, several homes per account).
-   Done in this batch:
    -   Mirrored photos: 53 of 104 wall surfaces had a left-handed basis;
        `PhotoPlacementSurface.photo_local_transform` flips the card so
        saved positions do not move. Preview uses the same transform.
    -   Corkboards: a new photo is either fully on the cork (lies on the
        cork, red push pin at top centre, kept 3 cm inside the frame) or
        fully beside the board; never over the frame. Existing photos are
        not re-checked against this rule (load-time validation skips it).
    -   Stairs: the hall-side rails stopped poking through the upper hall
        floor next to the stairwell guardrail (now end at a newel post
        below the slab); the space under the stairs is closed with a
        sloped side wall and an end wall (players could walk under the
        high end and wedge). Clearance probe: no hits on the stair lanes.
    -   TV unit: real open middle compartment instead of a dark box flush
        with the front (z-fighting).
    -   Pause menu: "Sync now" removed; sync is automatic (2 s after a
        change, fetch every 10 s instead of 30 s).
-   Incident: the first board-rule probe ran against the owner's device
    home and the load-time check cleared one photo's wall placement in
    `memories.json`. Restored from `memories.json.bak` (only that field
    differed) and the load-time path no longer applies new rules.
-   Tools: `tools/board_rule_probe`, `tools/stair_clearance_probe`,
    `tools/shot_capture` (fixed views to PNG).
-   Tests: headless 11/12 (known `memory_ui_flow_test`), live sync probe
    0 failures, owner's device-home files unchanged.

### 4 December 2026 --- My Homes, several homes, clearer sign-in (0.1.3)

-   The server already allowed one account in several homes; only the
    client read the first. `SessionManager.refresh_home()` now reads every
    membership (`home_members` with embedded `homes(name)`, allowed by the
    existing RLS policies, so no migration), `get_shared_homes()`,
    `select_home()`.
-   Homes only on this computer: `SaveManager.get_offline_homes()`,
    `create_offline_home(name)` (registry `user://homes/offline_homes.json`,
    each home in `user://homes/<uuid>/`). The original device home is
    listed as "Our Little Home" only when it holds photos or letters, so a
    fresh install shows no home until one is added.
-   My Homes rewritten (`scripts/ui/homes_panel.gd`): saved homes list,
    "Add a home" → "Just for me" (name) or "Shared with someone" (sign in
    first, then create or join with a code); owners have "Invite someone"
    with a copyable one-time code on the home card. A new shared home
    starts empty (no copy of the device home any more).
-   Account panel: separate "Sign in" and "Create an account" screens
    (name required, password typed twice); home controls moved to My
    Homes. Refusals say why: wrong email/password (Supabase does not reveal
    whether the email exists), email already registered, too short/long
    password with counts, bad email, rate limit, network.
-   Tests: `homes_menu_test` covers the add flow (and removes what it
    adds); live probe checks the three refusal messages and that B sees
    both of B's homes. Headless 11/12 (known `memory_ui_flow_test`),
    live probe 0 failures, owner's device-home files unchanged.
    Screens checked by screenshot (`tools/ui_capture`).

### 5 December 2026 --- letters hang like photos (0.1.4)

-   Server (`supabase/migrations/20261205000000_letter_placement.sql`,
    applied in the SQL editor): `home_letters.placement jsonb` (object,
    ≤1000 bytes), `put_letter` stores it when sent and keeps it when an
    older build leaves it out, new `set_letter_place` (any member: pin
    spot, free placement or drawer), `delete_letter` clears it.
    `set_letter_pin` is kept for older builds.
-   A letter is in one place: a fixed pin spot, a free place on a wall /
    corkboard (`LetterRecord.placement`, same shape as a photo's), or the
    drawer. `SaveManager.place_letter_on_surface()`,
    `get_letters_on_surface()`; `set_letter_pin()` clears the free place.
    A bad saved placement drops back to the drawer instead of losing the
    letter.
-   Carrying: `PhotoCarryController.start_letter_carry()`; hands hold one
    thing (photo or letter). Q/R rotate, green/red preview like photos.
    On a bare wall the letter is taped (two tape strips, flat flap); on a
    corkboard it gets a pin. Frames refuse letters with a message.
-   Letter viewer: "Take it to hang up" and "Put it in the drawer". The
    desk editor shows "Leave it hanging where it is" for a hung letter so
    saving its words never takes it down.
-   Sync: placement in the payload, hash and merge; non-authors move a
    letter with `set_letter_place`.
-   Tests: new `tests/letter_hanging_test` (throwaway home folder),
    live probe: B hangs A's letter, A sees it, A puts it in the drawer and
    a fresh download agrees. Headless 12/13 (known `memory_ui_flow_test`),
    live probe 0 failures, owner's files unchanged. Screenshots via
    `tools/letter_shot`.

### 5 December 2026 --- house and garden wishes (0.1.5)

-   Wall colours: every room has its own paint (`ROOM_PAINT` in
    `villa_ground_floor.gd`; living warm off-white, kitchen pale green,
    study grey-green, hall/stairs stone beige, main bedroom soft blush,
    girl's room pink, boy's room blue-grey, baths tiled).
    Paint materials use only the plaster normal map so the colour is true.
-   Kitchen: wider French-door stainless fridge with a pantry strip, a
    cupboard above and a water dispenser; the fridge letter board moved
    onto its door.
-   Stairs: white risers, oak treads with nosing, a carpet runner with
    brass rods.
-   Doors: every doorway has a panelled leaf with casing, brass handles and
    hinges (`HouseDoor`), which swings open/shut with E. The front door,
    the WC and the ensuite start closed; the rest start open.
-   Study: wider desk with lamp, laptop, books, pen pot and bin, curtains,
    rug, floor lamp, side table and a dresser with a globe and a plant.
-   Garden (`VillaGardenExtras`): festoon bulbs, vines and pots on the
    pergola; a lounge corner with sofas and a fire table; a barbecue; a
    record player by the pool that plays the music on a speaker (the
    background music pauses meanwhile); a dog house with food and water
    bowls, a ball and a bone.
-   Boundary: the hedges became a stone plinth with slatted wooden fence,
    pillars with globe lamps and shrubs. A back gate (`GardenGate`, x 26.3)
    opens onto stepping stones and a gravel path into the park behind the
    house, which now has a floor and its own invisible edge.
-   Garage on the east side (x 19--25.5, z 4--11.5) with a driveway to the
    street: up-and-over door (`GarageDoor`, starts open), side door,
    strip light, workbench, pegboard, shelves, a bike and a family car
    (`FamilyCar`) with seats, dashboard and a driver's door that opens
    (`CarDoor`).
-   Incident and fix: while a new class was still unregistered the house
    failed to build, the tests loaded the device home, found no wall
    surfaces and the startup check cleared the wall place of 8 photos in
    `memories.json` (no photo deleted). The file was restored from the
    backup and checksums match. `reconcile_missing_photo_surfaces` now
    does nothing when fewer than 40 surfaces were built
    (`MIN_HEALTHY_SURFACES`) and only clears a place whose surface is
    really missing or duplicated; a failed validation only logs.
-   Tests: new `tests/garden_extras_test` (gate blocks/opens into the
    park, street fence holds, garage/car doors and record player toggle);
    `house_environment_test` toggles every house door and opens them all
    before the walkability probe. Headless 13/14 (known
    `memory_ui_flow_test`), owner's files unchanged. Screenshots checked
    with `tools/shot_capture`. New `tools/placement_reason_probe` prints
    why a photo place would be refused, on a throwaway copy.

### 5 December 2026 --- memory_ui_flow_test fixed for headless runs

-   The test's two mouse-capture checks failed only because a headless
    run has no window, so the OS cannot capture the mouse (in a real
    window the test always passed). Those two checks now count only when
    `DisplayServer.get_name()` is not "headless"; the rest of the test
    (library opens, pause kept, closes, reusable) runs everywhere.
    Headless suite now 14/14; windowed run also passes.

### 5 December 2026 --- batch 3 wishes (0.1.6)

Owner's list in `Wish_List_Batch_3.md` (21 items), done in one go.

-   Texture glitches were z-fighting (two different materials on the
    same plane). New `tools/zfight_probe` lists every such pair; materials
    now carry their palette name. Fixed: dog bowls (inside raised), the
    downstairs WC (hall and WC paint lay on the same wall; each wall
    piece now gets the paint of the smallest room it faces, one layer
    only), TV unit top, barbecue hood, and smaller ones (fence slats,
    garage floor, vice, bench legs, lounge rug, car arch, towels, scarf,
    console legs).
-   Wardrobes: handles paired on the outer door pairs, single handle on
    the middle (mirror) door. The boy's and girl's wardrobes and the
    bathtub faced the wrong way: when two walls are almost equally near,
    the long side now goes to the wall.
-   Paint: the upstairs stair wall (room "void") gets the hall paint;
    ceilings are a soft white (`ceiling`), and the outside walls a warm
    plaster (`paint_facade`) over a 0.5 m stone plinth (`facade_stone`).
-   Stairs: the owner's two videos showed the player stopping dead at the
    foot of the stairs while holding forward. Cause: the hand rails were
    cut square to the slope, so at the foot their ends stuck out about
    0.4 m past the first step at hip height. `tools/stair_probe` walks the
    paths from the videos: the old code stalls at (15.9, 0, 11.4) on every
    one, the new code on none. Rails now end 0.6 m before the foot
    (`FOOT_RAIL_SETBACK`) with a newel post inside the stair edge. The
    hall console that was moved earlier went back to its old place.
-   Controls: movement and jump are ignored while a photo is edited, a
    letter is written or any panel or text field has focus
    (`UIManager.blocks_player_movement`). The photo viewer hides its key
    hints while editing, so they no longer overlap Cancel/Save.
-   Footsteps: four soft variants (low-passed heel thump and toe brush)
    at -12 dB with a little pitch change, instead of the sharp click.
-   The game starts in the main bedroom next to the bed (6.5, 3.15, 5.9).
-   My Homes: each home card has a small "⋯" button: rename, and remove
    (with an "Are you sure?" step). A home on this computer is never
    deleted: its folder moves to `user://homes_removed/<id>-<time>`. The
    first device home (the photos made before homes existed) can be
    renamed but not removed. A shared home can be renamed by its owner
    and left by any member (new migration
    `20261206000000_home_rename_leave.sql`, functions `rename_home` and
    `leave_home`); leaving deletes nothing on the server, and when the
    owner leaves the longest member becomes owner.
-   World: the land around the plot is solid ground with collision
    everywhere (it was a one-sided plane, so from below there was "no
    ground"). The park pond is a real pool, about 15 x 8 m and 0.6 m
    deep, with steps; a jump (about 1 m) gets you out anywhere.
-   Fridge: both fridge doors take photos and letters like a wall, held
    by a magnet; the strip by the handles stays free.
-   Letters: the editor no longer picks a pin spot; it offers "Take it in
    hand and hang it up" (saves, closes, and the letter is in your hands)
    or the desk drawer. Letters already pinned to a spot stay there
    ("Leave it where it is").
-   Corkboards: the pin must be in the cork; the photo or letter may hang
    over the frame and then lies in front of it (never under).
-   Tests: headless suite 14/14 (`house_environment_test` now checks the
    land is solid and allows the fridge surface ids; `homes_menu_test`
    renames and removes a home and checks the folder is kept;
    `letter_hanging_test` hangs a letter on the fridge (magnet) and over
    a corkboard edge; `letter_system_test` checks the editor's "take in
    hand"). Probes: zfight (only hidden or back-to-back faces left),
    stair (no stalls on the video paths), escape (no way out of the plot;
    the probe's outside start point walks on the new solid land).
    Screenshots: `tools/board_shot` (fridge magnet, letter over a frame)
    and `tools/shot_capture`.
-   Released as 0.1.6 on itch.io (mac and windows). The migration
    `20261206000000_home_rename_leave.sql` was applied in the Supabase SQL
    editor; `rename_home` and `leave_home` exist, callable by signed-in
    users only.

### 5 December 2026 --- garage, open streets, park pond, stairs, steps (0.1.7)

Owner's next wishes, sent while 0.1.6 was being finished.

-   Garage: modern and tidy. Epoxy-grey floor, three slim LED ceiling
    panels, a run of anthracite base and wall cabinets on the east wall
    with an oak worktop, LED strip and a slatted oak panel with a few
    tools, an oak slat accent wall at the back with a proper road bike on
    wall hooks (frame tubes, spoked wheels, saddle, bars), a car mat and a
    wall charger. The old pegboard, metal shelf and stick bike are gone.
-   Invisible walls: the one along the street side and the three around
    the park are gone. At the owner's follow-up ("not removed completely,
    two blocks away") a far edge now runs on the outer side of the outer
    streets, two blocks from the house in every direction
    (`VillaNeighbourhood.walk_limits`). The plot's east and west walls
    stay. Since the streets can now be walked, the neighbours' houses and
    garages get box collision (`NeighbourHouseCollision`).
-   Stairs: the hand rails on the staircase itself are removed (no
    `villa_stair_railings`); the upper-floor guardrail around the
    stairwell stays. "1. kat" was read as the staircase on the ground
    floor and "2. kat" as the upper floor.
-   Park pond: back to its old oval and stone ring, but now real water in
    a 0.6 m tiled basin, no steps. Built as one generated mesh (grass ring
    from the oval out to the cut-out rectangle, stone ring, tiled wall and
    floor) with a matching trimesh collision, so no two faces overlap: the
    old box walls shared a plane with the land, which gave the striped
    inner walls.
-   Footsteps: new sounds. Indoors a muffled sole on a wooden floor (band
    around 150--450 Hz, gentle 7 ms start, faint scuff), on lawn and land a
    soft brushing rustle; four variants each, quieter (-15 / -17 dB).
-   Tests: headless 14/14; `garden_extras_test` now checks there is no
    invisible wall in the park, the four far edges, solid neighbour
    houses and walking out through the drive. Screenshots of garage,
    pond and stairs checked. The owner's data: no photo, letter or media
    file was lost; two photos and a letter had been moved by hand in the
    game (corkboards, study wall) at about 00:06, which is kept.

### 5 December 2026 --- stairwell rails flush with the floor edge

-   The upper-floor rails around the stairwell were centred on the edge
    line of the opening, so half of every post and rail hung over the
    drop. They now stand fully on the floor with their void-side face
    flush with the edge (moved back by half a rail, 4 cm, on the north and
    east sides; `GUARDRAIL_THICKNESS`). `house_environment_test` checks
    the flush position. Screenshot checked; owner's data unchanged.
-   From now on: no itch.io release per batch and GitHub push only every
    few batches (owner's wish); batches are committed locally.

### 5 December 2026 --- sealed letters wait for Open

-   An unread letter no longer opens by itself. Interacting with it (on a
    wall, a board, the fridge, or from the desk drawer) shows it folded in
    the viewer with its wax seal unbroken. The outside says its "Open
    when..." sentence; without one its Open When category; a plain letter
    shows its title. "To ..." is added when the letter names a reader.
-   An "O   Open" button (key O) asks first: "Are you sure you want to
    open it? Once the seal is broken it cannot be sealed again." with
    "Yes, open it" and "Not yet". Only "Yes" marks the letter read, plays
    the chime and unfolds it. "Not yet" leaves it folded and unread.
    Letters already read unfold straight away as before.
-   `letter_ui.gd`: `_show_sealed_letter`, `_set_seal_cover`,
    `_hold_folded`, `_ask_to_open`, `_cancel_open`, `_break_seal`,
    `_build_seal_cover`, `is_sealed_view`.
-   `letter_system_test` checks the whole flow (stays folded, not marked
    read, cover text, Not yet, Yes, a read letter unfolds at once). It now
    counts letters relative to what the store already holds and uses
    another board when the fridge is full. `tools/letter_shot` also saves
    the sealed and the confirm screens.
-   Lesson: a first draft of the test hit a script error mid-way (it used
    a fridge note node that had been rebuilt). The test still printed
    "passed" and left its test letters ("Fridge note 0-6" and others) in
    the local letter store. Found with the owner-data checksums, the store
    was put back from the backup taken before the session, and the
    checksums matched again. The suite script now also counts
    "SCRIPT ERROR" lines per test.

### 5 December 2026 --- Blender asset library (123 models, not placed yet)

-   Owner's brief: a reusable Blender library of alternative models for the
    villa and garden, for later home customization. No UI, no swapping,
    no layout or system changes in this step.
-   Plan first: `docs/BLENDER_ASSET_VARIATION_PLAN.md`. It holds:
    -   the inventory of the 89 layout pieces plus the code-only garden
        objects and the photo camera;
    -   priorities, target sizes and conventions.
-   Pipeline in `assets/blender/scripts/`:
    -   `olh_kit.py` and `parts.py`: bmesh kit, shared palette taken from
        `house_materials.gd`;
    -   `families/*.py`: the designs;
    -   `build_library.py`: GLB plus `.blend` plus a contact sheet per
        family, and `assets/models/asset_library.json`;
    -   `verify_exports.py` and `write_catalog.py`.
-   Built with Blender 5.3 (headless): 123 models in 38 families.
    -   Special: 5 cameras (retro SLR, cream compact, rangefinder, pink
        instant, sage digital).
    -   Furniture, appliances, decor, plants and outdoor: sofas, armchairs,
        tables, chairs, stools, TV units, TVs, fridges, beds, nightstands,
        wardrobes, dressers, bookshelves, desks, lamps, rugs, plants,
        vases, consoles, mirrors, coat stands, vanities, toys, BBQs, garden
        seating, loungers, planters, parasols and lanterns.
-   Conventions:
    -   front faces Godot +Z (the KayKit convention `_add_model()` already
        expects);
    -   origin at the bottom centre;
    -   metres;
    -   one mesh per GLB;
    -   no collision inside.
-   Godot only sees the GLBs: `assets/blender/.gdignore` stops it trying
    to import the `.blend` sources, which failed headless without a
    Blender path.
-   Validation:
    -   builder checks 123/123;
    -   Blender re-import of every GLB 123/123;
    -   Godot `--import` clean;
    -   new `tests/asset_library_test` (loads, instances and measures every
        GLB against the manifest) passes.
-   Visual quality was checked only on the Blender contact sheets
    (`docs/asset_previews/`), not in the game.
-   Catalog: `docs/ASSET_CATALOG.md`. Log:
    `docs/BLENDER_ASSET_GENERATION_LOG.md`.
-   The villa is unchanged: nothing loads these models yet.

### 5 December 2026 --- Blender backlog batches 7-8 (17 models, not placed)

- New `docs/BLENDER_BACKLOG.md`: a prioritised queue of every model still worth making, worked top to bottom.
- New families in `families/home_extras.py`: sideboard ×3, side_table ×3, bed_bench ×3, shoe_bench ×2, wall_shelf ×3, wall_clock ×3.
- Library now 140 models; verify_exports, Godot import and `asset_library_test` pass. Nothing is placed in the villa.

### 5 December 2026 --- Blender backlog batches 9-11 (16 models, not placed)

- Living: sofa_05-06, armchair_05-06, coffee_table_04-05. Bedrooms: bed_double_05-06, bed_single_04-05, nightstand_04. Dining: dining_table_04-05, dining_chair_05-06, bar_stool_04.
- Ideas that would have repeated an existing design were swapped for new ones; `docs/BLENDER_BACKLOG.md` notes each change.
- Python `__pycache__` folders were committed by mistake earlier; they are now untracked and ignored.
- Library now 156 models; verify, Godot import and `asset_library_test` pass.

### 5 December 2026 --- Blender backlog batches 12-14 (25 models, not placed)

- Bathrooms (new `families/bath_garden.py`): towel_stand ×2, laundry_basket ×3, toilet ×2, bathtub ×2.
- Garden: park_bench ×3, garden_swing ×2, bird_bath ×2, fire_table ×2, outdoor_rug ×3; plus bbq_04, garden_sofa_04, garden_table_04, garden_lounger_04.
- Library now 181 models; verify, Godot import and `asset_library_test` pass.

### 5 December 2026 --- Blender backlog batches 15-16 (21 models, not placed)

- Props (new `families/props.py`): record_player ×3, photo_frame ×4, dog_house ×2, pet_bed ×2. Models only; the interactive record player and frames are unchanged.
- P2 variants: wardrobe_04, dresser_04, bookshelf_04, desk_04, desk_chair_04, tv_unit_04, refrigerator_04 (doors on the same front plane as the live fridge), television_04, console_table_04, vanity_04.
- Library now 202 models; verify, Godot import and `asset_library_test` pass.

### 5 December 2026 --- Blender backlog batch 17 (20 models, not placed)

- Decor variants: floor_lamp_05-06, table_lamp_05-06, rug_05-06, plant_06-08, flower_vase_05, vase_04-05, wall_mirror_04, toy_04-06, coat_stand_03; outdoor planter_04, parasol_03, garden_lantern_04.
- Library now 222 models; verify, Godot import and `asset_library_test` pass.

### 5 December 2026 --- Blender backlog batches 18-24 (54 models, not placed)

- Batch 18 seasonal (in `families/props.py`): christmas_tree ×2, gift_box ×2, candles ×2.
- New module `families/party_home.py`:
  - Batch 19, the birthday: birthday_cake ×2, balloons ×2 (heart balloons built from stacked heart prisms), party_decor ×2 (bunting, champagne bucket).
  - Batch 20, living: pouf ×3, bar_cart ×2, piano ×2, magazine_rack ×2.
  - Batch 21, bedroom: dressing_table ×2, floor_mirror ×2, clothes_rail_01.
  - Batch 22, children's rooms: teepee_01, toy_chest_01, kids_table_01, rocking_chair_01, easel_01.
  - Batch 23, kitchen counter: coffee_machine ×2, kettle_01, toaster_01, stand_mixer_01, fruit_bowl_01, bread_board_01.
  - Batch 24, garden: hammock_01, rose_arch_01, fountain_01, wheelbarrow_01, watering_can_01, potting_bench_01, mailbox_01 (model only), garden_gnome_01.
- Every item in `docs/BLENDER_BACKLOG.md` is now ticked.
- Library now 268 models; verify, Godot import and `asset_library_test` pass.
- Visual checks come only from Blender Workbench contact sheets. Nothing is placed in the villa, and no game logic changed.

### 5 December 2026 --- Backup, showroom, style libraries begin

- The user changed the rule: models may now be tried in the game, as long as a clear backup is made first.
  - Backup: tag `backup-2026-12-05-pre-showroom` (pushed), plus `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-showroom\`, which holds a git bundle, a project zip and a save-data zip.
- New `tools/showroom.tscn`: lays out library models on a floor with the game's environment and lighting, and saves screenshots. Pages are kept in `docs/showroom/`, which git ignores.
  - All 268 models load and render in Godot.
  - The warm villa light makes whites and greys read cream, and woods read lighter than in Blender.
- The library now records `type` and `style` for each asset.
- New `docs/STYLE_LIBRARIES_PLAN.md`: 10 styles × 21 types, about 40 wall finishes and 25 floors, and how a Decorate mode would save choices per room. Purchases are an idea only; no payment code exists.
- Style 1, minimalist: 21 models (`families/style_minimalist.py`). Library now 289; verify, Godot import and `asset_library_test` pass. Nothing is placed in the villa yet.

### 5 December 2026 --- Style libraries 2-10 (189 models, not placed)

- The user said "finish the models first", so the wall and floor finishes and the Decorate mode wait until all style sets exist.
- Nine more style sets, 21 types each, every one built, imported into Godot and photographed in the showroom:
  - Scandinavian, mid-century modern, industrial, rustic, bohemian, modern luxury, classic and traditional, vintage (1900s-1940s), retro (1950s-1990s).
  - Each set lives in its own module, `assets/blender/scripts/families/style_<name>.py`. Shared builders (rugs, frames, potted plants, cords, books) are in `families/style_common.py`.
- After the in-game check, several palette colours were too bright under the warm villa light and were darkened:
  - cognac, reclaimed, knotty pine, mahogany, burgundy, damask, faded rose.
  - Models that used them were rebuilt.
- Library now 478 assets: 268 core plus 210 style models.
  - verify, Godot import and `asset_library_test` pass.
  - Nothing is placed in the villa yet.
- Next, when the user decides: second variants per style, then the wall paint and floor finishes and the Decorate mode.
  - The Decorate mode changes the villa and the save data, so it needs a new dated backup first.

### 5 December 2026 --- Style variants 02-03, wall and floor finishes, Decorate mode

- The user asked for the second and third variants of every style, then the wall and floor system with many different finishes, without stopping.
- Variants: every style now has `_01`, `_02` and `_03` of all 21 types. `_02` is a new build; `_03` is a recolour.
  - The modules are `families/style_<name>_more.py`.
  - The library is now 898 assets. verify, Godot import and `asset_library_test` pass.
- Backup before the villa and save changes:
  - Tag `backup-2026-12-05-pre-decorate` (pushed).
  - Folder `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-decorate\`, which holds a git bundle, a project zip and a save-data zip.
- Finishes: `content/finishes.json` is made by `tools/make_finishes.py`.
  - Walls (60):
    - 24 paints.
    - 14 wallpapers.
    - Panelling and wainscot.
    - Tiles.
    - Brick, concrete, limewash, marble, cork and plaster.
  - Floors (39):
    - Woods, including herringbone, chevron and parquet.
    - Marble, terrazzo, checker, hexagon, encaustic, terracotta, slate and limestone.
    - Carpets in six colours, cork and sisal.
  - Kinds:
    - Plain paint on plaster relief.
    - A tinted CC0 photo texture.
    - A pattern drawn by `shaders/finish_pattern.gdshader` (30 patterns, world-space, so they line up across walls).
  - `scripts/house/finish_library.gd` reads the list and caches one material per finish.
- Decorate mode:
  - Pause menu → Decorate opens a panel at the right, starting in the room the player stands in.
  - Choose the room, Walls or Floors, an optional group, then a swatch. The room changes at once.
  - "Keep this look" saves. "Undo" and "Close" put back what was saved.
  - Saved per room as `{schema_version: 1, rooms: {room_id: {wall, floor}}}` in `user://decor.json`, or in `homes/<id>/decor.json` for a shared home. The file is written atomically with a .bak copy. A damaged file is never overwritten.
  - Old saves without the file keep today's look.
  - `scripts/house/villa_decor.gd` swaps only materials on the existing villa meshes; nothing is rebuilt.
- Tools:
  - `tools/finish_showroom.tscn` shows all finishes page by page.
  - `tools/decor_shot.tscn` shows chosen sets in real villa rooms without saving.
  - The showroom light is warmer than the villa, so judge colours with `decor_shot`.
- Tests: the new `tests/decorate_test.tscn` and all 15 existing tests pass.
- Not done yet: decor choices stay on this device. They are not synced to the partner's device through Supabase.

### 5 December 2026 --- Object material system (sandbox only, not in the villa yet)

- The user asked for a reusable system to change the materials of furniture and decor in the game. It had to be a real foundation, not recolouring.
- Backup first:
  - Tag `backup-2026-12-05-pre-materials` (pushed).
  - Folder `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-materials\`, which holds a git bundle and a save-data zip.
- What the audit found:
  - The 898 library models share 106 named Blender materials, which Godot keeps as surface materials.
  - None of these models are in the villa yet; the villa uses KayKit models, each with a single texture atlas.
- What was built (full details in `docs/MATERIAL_SYSTEM.md`):
  - `content/materials.json`, made by `tools/make_materials.py`: 12 categories and 107 shared materials. It also has slot rules for all 106 palette names and a slot-to-category compatibility table.
  - `scripts/customization/`: `material_library.gd`, `asset_catalog.gd`, `customizable_object.gd` (`CustomizableObject`) and `customize_target.gd` (`CustomizeTarget`).
    - Slots come from each model's own materials.
    - Changes are per-instance surface overrides, so imported assets are never edited and identical pieces can differ.
  - `scripts/ui/material_panel.gd` (`MaterialPanel`): aim at a piece and press E. Pick a slot, filter by category and preview swatches. Then Keep, Undo, All original or Close (Close and Esc drop anything not kept).
  - `SaveManager`: new store `object_materials.json`, one per home, with `{schema_version: 1, objects: {id: {asset_id, slots, updated_at}}}`.
    - Atomic writes with a .bak copy; a damaged file is never overwritten.
    - Other stores are unchanged.
  - Wiring: `UIManager` (open, close and Esc; blocks movement), `interaction_controller.gd` (blocks input while the panel is open) and `game.gd` (builds the panel).
  - `tools/material_sandbox.tscn`: the real game with seven library pieces on the terrace, saving to a sandbox file.
- Checks:
  - The new `tests/material_customization_test.tscn` passes. It also fails, as it should, when the line that applies materials is broken on purpose.
  - All 16 existing tests pass.
  - A windowed sandbox run was checked with screenshots:
    - one sofa turned navy velvet while its twin stayed the same;
    - the panel showed;
    - the interaction ray hit the sofa, showed the prompt and opened the panel.
  - No real save file was written.
- Not done yet:
  - Library pieces are not placed in the villa, so the real game has nothing customisable yet.
  - KayKit pieces cannot be customised per part.
  - Glowing parts are locked.
  - There is no sync to the partner's device.

### 5 December 2026 --- Extra decoration: 71 models (not placed)

- The user asked to keep producing in Blender, with extra decoration pieces. Blender 5.3 was opened on the desktop, and the new `cloche.blend` was left open there.
- New module `assets/blender/scripts/families/decor_extras.py`. It has 14 families and 71 models, all in category `decor`:
  - cushions (8): piped linen, buttoned velvet, ticking stripe, cable knit, mustard lumbar, round pleated, kilim, sheepskin
  - throws (4)
  - book stacks (6)
  - candle holders (6)
  - decorative trays (5)
  - sculptures (8)
  - baskets (5)
  - lanterns (4)
  - table clocks (4)
  - desk pieces (5): globe, hourglass, pen cup, letter rack, notebook and magnifier
  - cloches and terrariums (4)
  - kitchen jars (4)
  - bookends (4)
  - wall hangings (4)
- New palette material `clear_glass`. It is see-through: alpha 0.28, exported as glTF BLEND, and imported by Godot as transparent.
  - The older `glass` stays opaque, so the 58 models that use it keep their look.
  - `clear_glass` is added to the slot rules in `content/materials.json` (glass slot).
- Fixes after the contact sheets and the Godot showroom:
  - cushion patterns sat inside the cushion and were moved onto the surface;
  - the marble half-moon bookends were lying flat and now stand upright;
  - the plate wall got bolder rims.
- Checks:
  - `verify_exports` reports 969 assets with 0 problems.
  - Godot import works.
  - `asset_library_test` (969 assets) and `material_customization_test` pass.
  - Showroom pages were checked for cushions, book stacks, candle holders, cloches and lanterns.
- Library now 969 assets. Nothing is placed in the villa yet.

### 5 December 2026 --- Furnish: choosing the furniture at each place

- The user asked for a system to choose, for every place in the house, which library model stands there (sofas, loungers and the rest). They asked me to decide the plan myself and keep going without questions.
  - The plan is in `docs/YOL_HARITASI.md`.
  - The user's idea of shops in the neighbourhood buildings is listed there as a later idea.
  - A running report for the user was kept in `docs/SENIN_ICIN_RAPOR.md` (deleted on the evening of 5 Dec 2026 at the user's request; it is in git history).
- Backup first:
  - Tag `backup-2026-12-05-pre-furnish`.
  - Folder `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-furnish\`, which holds a git bundle and a save-data zip.
- What was built (full details in `docs/FURNITURE_SYSTEM.md`):
  - `content/furniture_places.json`: 36 kinds and 77 indoor places.
    - Each kind lists the families and style types it offers, a fit rule and a decor rule.
    - The fridge, kitchen run, island, shower and runners stay out.
  - `scripts/house/furniture_places.gd` (`FurniturePlaces`) finds places, offers the models that suit and fit them, and previews, keeps and shows choices.
    - The original piece is only hidden.
    - The model keeps its proportions, is centred and faces like the original.
    - Dressing on the piece moves, hides or stays by the kind's rule.
    - The chosen model is a `CustomizableObject` (`<place>:<asset>`), so its materials can change too.
  - Outdoor places, made with `FurniturePlaces.wrap_place`: two pool loungers, two lounge sofas, two lounge armchairs and the fire table.
  - `villa_furniture.gd` now tags each piece with its facing, footprint, nearest wall and base/decor parts. Window curtains are tagged as fixtures. The look is unchanged.
  - `scripts/ui/furnish_panel.gd` (`FurnishPanel`), opened with the new **Furnish** button in the pause menu:
    - room, place and style menus;
    - a model grid with pictures and live preview;
    - "Whole room" in one style;
    - Keep, Undo, Change materials (opens the material panel and comes back) and Close.
  - `SaveManager`: new store `furniture_choices.json`, one per home, with `{schema_version: 1, places: {id: {asset_id, updated_at}}}`.
    - Atomic writes with a .bak copy; a damaged file is never overwritten.
    - Switching homes reloads it.
    - Other stores are unchanged.
  - `MaterialPanel` gets a `closed` signal. `UIManager` gets open, close and is-open for Furnish, Esc support and movement blocking.
  - `tools/thumbnails.tscn` rendered 712 model pictures into `assets/thumbnails/models/` (9.4 MB).
  - `tools/furnish_shot.tscn` renders rooms in whole-room styles and only previews.
- Checks:
  - The new `tests/furniture_places_test.tscn` passes.
  - All 17 other tests pass.
    - `material_customization_test` and `release_settings_test` sometimes end with exit code 139 after printing "passed".
    - On a second run they ended cleanly. It looks like a crash on exit.
    - I am not sure whether it happened before this change.
  - In-game screenshots were checked: the living room in five styles, the kitchen, study, hall, main bedroom, kids' rooms, en-suite, landing, lounge corner, pool loungers, the panel and the pause menu.
  - Found and fixed in the screenshots: desk dressing floated above desks with a hutch. It now hides when the new top is more than 15 cm away, and the curtains stay.
  - No real save file was written.
- Not done yet:
  - Choices are not synced to the partner's device.
  - Things placed by other systems on furniture (cameras, letters) keep their height.
  - Library lamps do not light the room.

### 5 December 2026 --- Furnish follow-ups: lamp shades, decor check

- Lamp shades can now change in the material panel and keep glowing.
  - `lampshade` is a new slot-only category `shade` in `content/materials.json` (made by `tools/make_materials.py`). It accepts fabric, paint and fibre.
  - `MaterialLibrary.get_glow_material` builds a shared glowing copy as bright as the imported shade. The shared fabric itself never glows.
  - `material_customization_test` checks this. A dark test render showed navy, sage and terracotta shades glowing.
- The four decor families never looked at in Godot (table clocks, desk pieces, storage jars, bookends) were checked in the showroom. No problems were found.
- Not done on purpose: aiming at furniture and pressing E to open Furnish. A target box around each piece could block the cameras, letters and memory objects on it. Furnish opens from the pause menu instead.
- Pushed to GitHub: the material system, extra decoration, Furnish and the `backup-2026-12-05-pre-furnish` tag.
- Furnish "Whole room": pressing Try again with the same style now moves every place to its next variant of that style. This is covered by `furniture_places_test`.
- An occasional exit code 139 in `release_settings_test` (and once in `material_customization_test`) was traced. The test quits while `SessionManager._in_background` still runs its sign-in restore thread. Godot warns "A Thread object is being destroyed without its completion having been realized". The code is from before Furnish and was left unchanged; it only affects quitting mid-restore.

### 5 December 2026 --- The player's character (woman or man)

- The user asked for a visible character with two genders, chosen when creating a home, with simple animation, as a step towards both partners being in the house at the same time. They left the design to me.
- Backup first: tag `backup-2026-12-05-pre-character`, folder `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-character\` (git bundle and save-data zip).
- Built (details in `docs/CHARACTER.md`):
  - `scripts/player/avatar.gd` (`Avatar`): two soft low-poly figures made in code from capsules, spheres and boxes, with joints at the hips, shoulders and neck. Procedural walk, idle breathing, blinking and a jump pose.
    - `get_network_state()` and `apply_network_state()` are ready for the partner's avatar later (smoothed position and turn).
  - `PlayerController` carries the avatar. In first person it only casts a shadow. **V** switches to a view from behind the shoulder; the camera is pulled in before walls, and the interaction reach is kept. Carrying a photo returns to first person.
  - `scripts/ui/avatar_chooser.gd` (`AvatarChooser`): two cards with turning 3D previews. Shown when creating a home ("Who will you be in this home?") and in Settings.
  - `SaveManager`: setting `"avatar"` (`"female"` or `"male"`, default `"female"`), validated on load and save; `get_avatar_kind`, `set_avatar_kind` and the `avatar_changed` signal. Other settings keep it.
  - Input action `toggle_view` (V). README controls updated.
- Checks:
  - New `tests/avatar_test.tscn` passes; all 18 other tests pass (`release_settings_test` again printed "passed" and then exited with 139, the known thread-on-quit crash).
  - Screenshots with `tools/avatar_shot.tscn` and `tools/avatar_game_shot.tscn`: both characters front, face, side walking and back; in the living room and the street in third person; first person looking down; the Settings panel. The Settings panel first ran off a 720-pixel-high window and was made more compact.
- Not done yet: sending the avatar state between the two computers (live presence). See `docs/YOL_HARITASI.md`.

### 5 December 2026 --- Performance check: fewer draw calls

- The user asked for a performance check (roadmap item 2). Details and numbers are in `docs/PERFORMANCE.md`.
- `tools/perf_probe.tscn` measures frame time, draw calls and objects at seven places. Up to 7,800 draw calls per frame were found, about 85% of them from the sun's four-split shadow map.
- Changed:
  - The sun's shadow now uses two splits (`house.tscn`).
  - The new `RenderBudget` node (added by `game.gd`): objects under 35 cm cast no sun shadow; objects under 70 cm are not drawn beyond 22 m and those under 1.6 m beyond 45 m. Big objects, meshes with their own range and the player's character are left alone. Later meshes are tuned as they appear.
- Result: draw calls fell by 22--63% (living room 7,799 → 3,076; upstairs 7,340 → 2,838). Frame times fell by 7--39%. Before/after screenshots look the same apart from a slightly weaker far patio shadow.
- New `tests/render_budget_test.tscn` passes, and all 19 other tests pass.

### 5 December 2026 --- Furnish, Decorate and material choices sync in shared homes

- The user asked for the choices to reach the partner's computer (roadmap item 4).
- Server: new migration `supabase/migrations/20261207000000_home_choices.sql`. It adds the table `home_choices` (one row per choice, value null = original, never deleted) and the functions `put_home_choices` and `get_home_choices`. It only adds; nothing existing changes.
- Client:
  - `SyncManager` pulls and pushes choices after memories and letters.
  - Per key: the server's value is taken unless this computer has an unsent change; then ours is sent (last to sync wins).
  - `SaveManager.get_choice_snapshot` and `apply_remote_choices` write each store once and send the usual signals, so the house changes at once.
  - The waiting count includes choices.
  - A server without the new functions switches choice sync off without breaking the rest.
- Checks: the new `tests/choice_sync_test.tscn` (fake server) passes. Details in `docs/sync_design.md`.
- Applied live the same evening: the user signed in to the Supabase dashboard in Chrome, and the migration was run in the SQL Editor ("Success. No rows returned"). The dashboard warned about a destructive operation; this came from `drop policy if exists` on the new table's own policy. `tools/live_sync_probe.tscn` gained choice checks (sent, received, changed by the partner, back to original after a fresh download); all 33 checks passed with the two test accounts.

### 5 December 2026 --- Characters remade in Blender; sharper shadows; photo in hands

- User feedback after playing:
  - shadows and textures blur a few metres away;
  - the run is too fast and the body does not turn where it walks;
  - picking up a photo leaves the view from behind, and there is no holding pose;
  - the code-built characters were not wanted: they should be made in Blender with real animations.
- Shadows: back to four splits, with the distance cut to 45 m and `blend_splits` on. Textures use 16x anisotropic filtering (`project.godot`, and `RenderBudget` switches textured house materials to it). See `docs/PERFORMANCE.md`.
- Characters:
  - `assets/blender/scripts/build_characters.py` (Blender 5.3) builds, rigs (18 bones) and animates both characters and exports `assets/characters/woman.glb` and `man.glb`.
  - The animations are Idle, Walk, Run, HoldIdle, HoldWalk and HoldRun. `.blend` copies are in `assets/blender/characters/`.
  - `Avatar` was rewritten to load them. The animation speed follows the movement speed (Walk 1.4 m and Run 3.6 m per cycle), and the body turns smoothly towards the movement direction.
- Photo in hands:
  - `PlayerController` no longer leaves the view from behind when something is carried.
  - The avatar switches to the Hold animations, and `PhotoCarryController` puts the photo or letter between the hands (`Avatar.get_hold_transform()`).
  - In first person, the photo goes back before the eyes.
- Checks:
  - `tests/avatar_test.tscn` was rewritten for the Blender models: animations, speed, facing, holding, photo in hands. It passes.
  - The other 21 tests pass. `material_customization_test` failed once in the full run; it passed twice alone.
  - Screenshots with `tools/avatar_shot.tscn` and `tools/avatar_game_shot.tscn`.

### 5 December 2026 --- Home Studio: change the home at the Study computer

- The user disliked the menu-based Furnish and sent a long brief:
  - an in-game 3D home-design experience at a computer in the Study;
  - room cards, then the real room in 3D with orbit, zoom and pan;
  - hover highlighting and per-object panels for models and materials;
  - preview, apply and cancel, with persistence;
  - an exclusive editing lock with a lease, ownership checked on commit, no stale locks, and server-side enforcement for the two-account home.
- Backup first: tag `backup-2026-12-05-pre-design-studio`, folder `C:\Users\yavuz\OurLittleHome_Backups\2026-12-05_pre-design-studio\` (git bundle and save-data zip).
- Built (details in `docs/HOME_STUDIO.md`):
  - `DesignComputer` on the Study desk. The room cards use live pictures.
  - `DesignRoomView` (cutaway by render layer, trimesh picking colliders, highlight overlay), `DesignCamera` and `DesignStudio`.
  - Rooms are found by `DesignRooms` from the villa layout and the furniture places.
  - Models, materials and finishes use the existing `FurniturePlaces`, `CustomizableObject` and `VillaDecor` systems and the same save files.
- Lock:
  - `DesignLock`: a 45 s lease renewed every 12 s. In shared homes it lives in Supabase; for homes kept on one computer it is a local folder created atomically.
  - `SaveManager.design_write_guard` checks every furniture, finish and material write.
  - New migration `20261208000000_home_design_lock.sql`: the lock table and functions, plus `put_home_choices` refusing writes while someone else holds a live lock.
- Sync: for the same key, the change confirmed on the server now wins over an unsent local change. The local one is kept as a conflict copy. `choice_sync_test` was updated.
- The pause menu lost Decorate and Furnish; the old panels stay in the code. Aiming at a library piece and pressing E opens the studio on it.
- Checks:
  - New `tests/design_studio_test.tscn` passes. It covers rooms, cutaway, picking, hover, panel, preview, discard and apply, the restore on leave, and the seven lock scenarios with the local lease and with a fake server.
  - The other 21 tests pass. `material_customization_test` prints "passed" and then segfaults on quit (exit 139); it also did so with tonight's changes set aside, so the crash is not from the studio work.
  - Screenshots in the real game with `tools/design_studio_shot.tscn`.
- Applied live:
  - The migration ran in the Supabase SQL Editor (Chrome, the user's session) with "Success". The dashboard's destructive-operation warning came from replacing `put_home_choices` and from the `revoke` lines.
  - `tools/live_lock_probe.tscn` with the two test accounts, each with its own token: 17 of 17 checks, covering all seven lock scenarios with a 15 s lease.
  - `tools/live_sync_probe.tscn` still passes.
  - Not tested: two machines running the full game at once.

### 5 December 2026 --- Home Studio additions: original-piece materials, room styles, before/after, blockers

- The user asked for more while away. Added to the Home Studio:
  - **Original pieces take materials.** `CustomizableObject.for_original` scans the place's `base` children; a mesh with a named `material_override` becomes a whole-mesh target (surface -1). `FurniturePlaces` adds one per place (`<place>:original`, node `OriginalMaterials`), and `materials_object(place_id)` returns the library model's object or this one. 81 of 84 places have surfaces (not: towel_stand, laundry_basket, coat_stand).
  - **Whole-room style.** "Style the whole room" selects a `room` target whose panel shows style cards. `DesignStudio.preview_room_style(style)` previews a model of that style on every place that has one, the next variant on each repeat; `preview_room_original()` previews the originals. Nothing is saved before Apply.
  - **Before/after.** "Hold to see before" calls `set_comparing(true)`: model, material and finish previews are put aside and the saved look is shown; `set_comparing(false)` brings them back (`CustomizableObject.preview_choices()`). `pending_count()` keeps counting them meanwhile. Choosing, Apply and Discard end comparing first.
  - **Blockers.** `DesignRoomView._build_blockers()` gives colliders to fixed meshes standing inside an indoor room (away from walls, above the floor, not in a furniture place). The ray stops on them and returns no target.
- Checks: `tests/design_studio_test.tscn` covers the four (styles and variants, comparing with a model, a material and a wall, blockers per room with most pieces still pickable).

### 5 December 2026 --- Live togetherness: see each other, changes in a second

- Backup first: tag `backup-2026-12-05-pre-live-together`, plus a bundle and a save zip in `OurLittleHome_Backups/2026-12-05_pre-live-together/`.
- Server: `supabase/migrations/20261209000000_live_home_channel.sql` (applied live). `live_home_topic_allowed(topic)` plus select and insert policies on `realtime.messages`, so only members of a home can use its private channel `home:<id>`.
- Game:
  - `LiveChannel` speaks the Realtime protocol: join, presence, broadcast, heartbeat, reconnect. Not-allowed answers stop; other server errors retry.
  - `LiveSocket` wraps `WebSocketPeer`.
  - Autoload `LiveHome` follows `SyncManager`'s home. It sends `move` (about 8 per second while moving) and `changed` (after a sync that sent our change). It shows the partner as an `Avatar` with a name label beside the player (group `live_partner`), plus notices and a pause-menu line.
  - `SyncManager.is_applying()` keeps changes from the partner from bouncing back as hints.
  - `DesignRoomView` ignores the partner's character.
- Checks:
  - `tests/live_home_test.tscn`, with a fake server.
  - `tools/live_together_probe.tscn`, real server: 14/14.
  - `tools/live_two_windows.tscn`: two real windows, separate `APPDATA` folders, the two test accounts. The partner was seen walking. A wall change arrived in 1–2 s.
  - Full suite: 23 tests.
- Not done: two different computers; collision between the two characters.

### 5 December 2026 --- More characters, Choose Character, partner collision and "Paused"; old panels removed

- **Characters.** `build_characters.py` now has a `CHARACTERS` table (frame, look colours, hair style, outfit, beard, eye height, nose, lips). Seven new characters of different origins on the woman and man frames: Amara, Mei, Priya; Kwame, Kenji, Omar, Mateo. New hair styles (afro, coily, short, side, bob, braid, wavy) and beards (short, full). `Avatar.KINDS` and `SaveManager.AVATAR_KINDS` include them.
- **Chooser.** `AvatarChooser` is now two sides, Women (left) and Men (right), cards with a turning preview and no names; `columns_per_side` is a parameter. `CharacterScreen` adds "Choose Character" to the main menu (saves on click). Settings uses one row per side.
- **Partner collision.** `LiveHome` gives the partner's avatar a `SolidBody` (`AnimatableBody3D`, capsule) on `PARTNER_LAYER`; the player's mask includes it; the interaction ray and studio picking do not. Hidden avatars drop the layer.
- **Paused.** `move` carries `paused` (pause menu open). A paused, "bye" or quiet partner stays visible with "Paused" under the name instead of being hidden.
- **Removed.** `DecoratePanel`, `FurnishPanel` and `tools/furnish_shot`; references in `game.tscn`, `game.gd`, `UIManager`, the pause menu, tests and `tools/decor_shot.gd`.
- Checks: `avatar_test` (sides, no names, every kind, main-menu screen saves), `live_home_test` (collision, Paused on pause, bye and quiet), full suite of 23 tests; screenshots of the chooser screens.
- Not done: collision and Paused seen in two real windows.

### 5 December 2026 --- Nearly everything can change; original pieces all colourable; long walls clipped

- Request: everything in the house should be changeable except the ropes, with Blender alternatives for the fixed things; and fix the two studio limits (three original pieces without materials, long walls shown whole).
- **New models.** `assets/blender/scripts/families/home_fixed.py`, 13 families, 51 models: kitchen_run, kitchen_island, shower, wc_basin, low_shelf, toy_ball, runner, bath_mat, ceiling_lamp, framed_art, garden_tree, record_cabinet, speaker. Library: 1020 assets, all verified by `verify_exports.py`; thumbnails made.
- **New places and kinds** (89 places, 54 kinds):
  - layout items: counter_east, fridge, island, shower_base, sink_wc, shelf_girl, shelf_boy, ball_boy, rug_bath, rug_hall_entry, rug_hall_e, rug_uphall;
  - ceiling lamps per room (`villa_lighting.gd`), wall art and the TV (`villa_artworks.gd`), pool side table, parasol and garden trees (`villa_exterior.gd`), lounge rug, record cabinet and speaker (`villa_garden_extras.gd`).
  - Rule fields `fit: "face"`, `anchor`, `wall`, `only` in `FurniturePlaces`; `furniture_part` `fixture` for things that always stay (the fridge's photo doors).
  - Explicit back directions for counter_east, fridge, island and shelf_girl, found from studio close-ups.
- Still fixed on purpose: photo strings and string lights, photos, letters and their boards, photo cameras, doors, stairs, the birthday gift.
- **Original pieces:** decor-kind items tag their room decor as `base`, so every original piece now has surfaces to colour (137/137).
- **Clipping:** `DesignRoomView` draws long meshes of indoor rooms as world-space clipped copies (Sutherland–Hodgman on four vertical planes, room plus 0.3 m); originals move to a hidden layer and come back on leaving. 11 rooms have clipped meshes.
- Checks: `furniture_places_test` (every layout item is a place, each new kind offers at least two models, TV offers exactly two), `design_studio_test` (137/137 surfaces, clip unit test, no copy outside its room, copies freed), full suite of 23 tests; `tools/fixed_pieces_shot.tscn` before/after and close-up shots.
- `docs/SENIN_ICIN_RAPOR.md` deleted at the user's request.

### 5 December 2026 --- Up to five people in a shared home

- Request: raise the number of people in one home from 2 to 5.
- Found: there was no limit at all, neither in the migrations nor on the live server (checked: no trigger, no count in `join_home_with_invitation`; homes had 1–2 members). The texts spoke of "you and someone else".
- Server: `supabase/migrations/20261210000000_home_member_limit.sql`, applied live. `home_member_limit()` = 5, trigger `home_members_limit` before insert on `home_members` (locks the home row; the same person again is not counted), `create_home_invitation` refuses when full. Checked in a rolled-back transaction with the limit at 1 (refused as expected); afterwards the limit was 5 and no probe home was left.
- Game: `SessionManager.MAX_HOME_MEMBERS = 5`; My Homes texts say "up to 5 people" and "a new code for each". Server refusals are shown as they come.
- Checks: `live_home_test` now has four others at home at once (four characters, all named in the menu line, three leave again); `homes_menu_test`, `backend_foundation_test` pass.


### 6 December 2026 --- Released as 0.2.0 on itch.io

-   Owner asked for a release so two friends can test it. Exported
    Windows and macOS from the current main (b051b6d) and pushed with
    butler to `printozguryavuz/our-little-home` channels `windows` and
    `mac` as 0.2.0 (previous itch.io version was 0.1.7). Both builds
    processed successfully.

### 7 December 2026 --- Studio crash with friends, camera through the ceiling on a jump, a real jump

Owner's report after playing 0.2.0 with two friends: the game stopped
twice in the Home Studio while changing rooms (`DesignRoomView.update_cutaway:
Trying to assign invalid previously freed instance`, design_room_view.gd:189);
the friends were not thrown out. In the view from behind, jumping put the
camera into the upper floor. The jump itself had no animation ("like a stick").

-   Studio crash: in a shared home a friend's change rebuilds a piece's
    model, so meshes the room view had collected are freed under it.
    `update_cutaway` gave such a freed mesh a type before checking it,
    which is a script error every frame. All loops over collected meshes
    and pick bodies now check `is_instance_valid` on a Variant first;
    freed meshes (and their clipped wall copies) are dropped
    (`_forget_freed`). `design_studio_test` frees a clipped wall and a
    plain mesh while the living room is open and moves the camera round
    the room: the old code printed the same script error, the new code
    passes and picking still works.
-   Camera on a jump: the arm turns around a pivot about 1.9 m up; at the
    top of a jump (about 1 m) that pivot was inside the slab above, and a
    ray starting inside the ceiling does not hit it. The pivot is now first
    kept under whatever is above the body (a ray up from 0.9 m,
    `CAMERA_BODY_ANCHOR`). `avatar_test` lifts the player 0, 0.6 and
    1.05 m in the living room and looks four ways: before, the camera went
    to 5.69 m (ceiling 2.78 m); now it stays under the ceiling.
-   Jump animation: `build_characters.py` has `Jump` and `HoldJump`
    (22 frames, played once): push off with arms low, knees tucked and
    arms out at the top, legs reaching down for the landing. All nine
    characters re-exported. `Avatar` plays it at once when the player
    jumps (`jumped()`), after 0.12 s off the floor for a fall (a partner
    seen in a shared home), and keeps walking on a short gap such as a
    stair (before, those gaps flashed Idle). Screenshots:
    `tools/jump_shot.tscn` (side, front, holding a photo).

### 7 December 2026 --- Add a home: create or join first; pause hint gone; blonde characters

Owner's wishes after the friends' test: they searched ten minutes for where
to enter the invitation code (it sat under the name field and a character
chooser); the character is already chosen on the main menu; the line left in
the pause menu where the old Furnish / Decorate buttons were is pointless;
no character had blonde hair.

-   Add a home now offers three cards at once: "Just for me", "A new shared
    home" and "I have an invitation code". Joining has its own screen with
    only the code field (focused). No character chooser in any add-a-home
    screen (Settings and the main menu still have it). Sign-in / online
    service checks are shared (`_shared_homes_ready`). `homes_menu_test`
    checks the join card, no chooser, and the join screen without the
    online service; `avatar_test` checks the chooser is gone there.
-   Pause menu: the "Change furniture, colours, walls and floors at the
    computer in the Study." line is removed.
-   Three blonde characters from `build_characters.py`: Freya (long golden
    hair, skirt), Sofie (light blonde braid) and Lukas (ash blonde, short
    beard), all with blue eyes. Women side has six, Men side six.
-   Headless suite: all pass; `material_customization_test` passes its
    checks but sometimes crashes while Godot quits (exit 139). The same
    happens with the scripts from before this batch (1 of 2 runs), so it is
    an old teardown problem, not from these changes.

### 7 December 2026 --- Studio: real originals, swappable cameras, garden areas

Owner's wishes: in the Home Studio the code-built original pieces (sofa and
the rest) showed only a placeholder, so nobody knew what "Original" looks
like; the many camera models could not be chosen; the garden was nearly
impossible to edit (the lounge pieces in particular) --- the mouse should
first pick an area (poolside, pergola, lounge, dog house), a click should
zoom in, and only then pieces are picked.

-   Originals: `tools/thumbnails.tscn -- originals` renders every place's
    own original piece into `assets/thumbnails/originals/<place id>.png`
    (149 now). The Original model tile and the room style card show them;
    Original colour swatches show the real colour (or the texture's average
    colour, or the piece's picture) instead of stripes.
    `CustomizableObject.original_material`.
-   Photo cameras: the box placeholder in `photo_camera.tscn` is the retro
    camera model; each of the nine cameras is a furniture place
    (`photo_camera_<room>`, kind `photo_camera`, five camera models) and
    stays clickable for photos. `FurniturePlaces.room_for` (from
    `setup_villa`) gives its room.
-   New garden places: the dog house (`dog_house`, two library kennels), the
    pergola's picnic table with its benches (`pergola_table`, garden tables;
    the table dressing rides on the new top, the bench cushions go with the
    old benches) and the barbecue (`barbecue`, four grills). Their originals
    and the kennel and grill thumbnails are rendered.
-   Garden areas: builders mark areas with `FurniturePlaces.mark_zone`
    (group `design_zone`); `zones_in_room` gives each area's outline and
    places. `DesignRooms` adds `zones` to the garden. The studio opens the
    garden on the areas (names floating above, a light ground tint; hover
    lights the area and all its pieces, the tip says how many); a click
    glides the camera in (`DesignCamera.frame_room(..., glide)`) and only
    that area's pieces are pickable; "‹ Garden and pool" or Esc goes back.
    Trees around an open area are cut away so they do not fill the view;
    the dog house is seen from its door. Trees (not in an area) stay
    pickable in the overview.
-   Tests: `design_studio_test` (original tile and swatches, the nine
    cameras, areas and their places, hover/click/zoom, pieces inside, Esc,
    every area found at its middle, kennel and pergola table swaps);
    `furniture_places_test` (the new places and kinds). Screenshots with
    `tools/design_studio_shot.tscn -- <folder> garden`.

### 7 December 2026 --- Christmas: trees, gifts, a door wreath and a snowman

Owner's wish (December, the gift is for 16 Dec): a snowman in the garden,
several Christmas tree choices in the house and some Christmas decoration.

-   New Blender models (`assets/blender/scripts/families/christmas.py`, built
    with `build_library.py -- seasonal snowman christmas_wreath`, checked with
    `verify_exports.py`): trees `christmas_tree_03` (snow-dusted, white pot,
    silver and ice blue), `_04` (red and gold classic with a tinsel spiral and
    a red skirt), `_05` (Scandinavian oak planks with fairy lights); snowmen
    `snowman_01` (top hat), `_02` (beanie and broom), `_03` (earmuffs);
    wreaths `christmas_wreath_01` (fir, red bow), `_02` (sage and gold);
    `gift_box_03` (red and green pile). The trees and gifts join the existing
    families in `props.py`. New palette colours: snow, christmas_red,
    fir_green, silver, ice_blue, carrot, fairy_light (glowing).
-   `scripts/house/villa_christmas.gd` (built by `villa_ground_floor.gd` after
    the furniture places): the living-room tree (by the terrace wall, between
    the floor lamp and the cactus) with gifts in front, the wreath on the
    outside of the front door leaf (it swings with the door) and the snowman
    on the lawn right of the driveway. Each is a furniture place whose
    original piece is a library model (meta `original_asset`, not offered a
    second time); kinds `christmas_tree` (floor trees only), `gift_pile`,
    `snowman`, `christmas_wreath` (wall piece). Tree and snowman are solid.
-   The front door and the snowman are a fifth garden area, "Front door".
-   Tests: `furniture_places_test` (the four places, rooms, choices, the
    wreath on the front door's outside), `design_studio_test` (the front
    area). Screenshots of the studio choices with
    `tools/design_studio_shot.tscn -- <folder> garden`.
-   New colours got slot rules in `content/materials.json` (red, green, ice
    blue as fabric, silver as metal; snow, carrot and the lights fixed).
-   Headless suite: all pass their checks. `birthday_ending_test` and
    `material_customization_test` sometimes crash while Godot quits (exit
    139) after passing; `birthday_ending_test` does it with the Christmas
    builder switched off too (5 of 5 runs), so it is the old teardown
    problem, not this batch.
-   Not done: a "none" choice to take the Christmas pieces away after the
    holidays (each place shows a piece; another tree can be chosen).

### 7 December 2026 --- Every room shows its own photo camera model

-   The five Blender cameras were in the library but all nine photo cameras
    still showed the retro SLR; the others appeared only after a swap in the
    Home Studio.
-   `PhotoCamera` has `model_id`; it swaps the scene's retro model for that
    model before becoming a furniture place, and marks it `original_asset`
    so the studio does not offer it twice. `house.tscn` sets: kitchen and
    upper hall cream compact, study and boy rangefinder, hall and master
    sage digital, girl and balcony pink instant, living room retro SLR.
-   Studio "Original" thumbnails of the cameras redrawn.
-   Test: `design_studio_test` checks all five models appear and no camera
    offers its own model.

### 7 December 2026 --- Studio fixes, study desks, finish samples, gallery and letters list

-   Home Studio top bar: the room title shrinks (cut with "...") so Apply never
    leaves the bar; in a garden area the title is the area's name.
-   "Furniture place 'A01_living_tv' is not valid": artwork place ids are now
    lower case (save keys must be), so pictures, mirrors and the TV can be saved.
-   The chosen piece no longer glows while it is edited; only pieces under the
    mouse glow.
-   Desks turn their back to the nearest wall (library desks faced the wall).
-   FurniturePlaces: dressing on a piece's top stands on the chosen model's main
    flat top (found from its upward faces, so a lamp modelled on a desk does
    not count), slides back onto it if it would hang over, is pulled in on round
    tops, and is hidden if wider than the top (the pergola table runner).
    Dressing on the floor (waste basket) stays down. Window curtains were
    mistaken for desk dressing (engine-renamed nodes) and are now marked.
-   Riders: loose things on furniture (photo cameras, the Home Studio computer,
    the letter paper and envelope) follow the piece chosen under them, and the
    piece's collision box ends at the new top so they stay clickable.
-   Study: a second desk ("Letters desk", north wall, swappable) carries the
    letter paper and envelope, away from the Home Studio computer.
-   Wall and floor finishes show a sample of the finish itself
    (`tools/thumbnails.tscn -- finishes`, assets/thumbnails/finishes).
-   Memory Shelf is a gallery of the photos (picture and title); a click shows
    the photo large, where it can be edited (T). The old form is not shown.
-   Letters (pause menu) shows only the letter titles; a click reads the letter
    (no editing, taking or putting away there). Writing stays at the paper on
    the letters desk.
-   New tools: `tools/place_preview_shot.tscn` (a place previewing a model,
    first person) and `tools/menus_shot.tscn` (gallery and letters list).
-   Tests: furniture places (study desks, riders, dressing, hutch desk),
    design studio (no glow on the chosen piece, every finish has a sample),
    letters (titles-only list), photo placement (gallery).

### 7 December 2026 --- Chairs for a new pergola table, open stairs, the gift in the kitchen

-   Pergola: its own table has built-in benches; when another table is chosen,
    garden chairs (`garden_chair_01`, `extra_seat` parts) stand around it, two
    per side on a long table, one on a small one.
-   Dressing on a chosen top: thin cloths (table runners) now count; a group
    wider than the top first loses only its cloths, and what stood on them
    (vase, candles) is placed again on its own.
-   Stairs: the wall under the stairs was removed (owner's wish). The steps
    have a painted sloped underside, and an invisible block keeps the player
    out where the headroom is under 1.95 m. Over the stairs the wall header
    showed as a sandy strip with a 1 cm sky line on top; it is now painted
    like the staircase walls (`RoomPaint_stair_header`).
-   The staircase is a piece of the entrance hall in the Home Studio
    (`staircase` place, materials only: risers, treads, runner, rods). The
    separate Staircase room card is gone; the stair walls and floor take the
    hall's finishes (`VillaDecor.MERGED_INTO`).
-   Home Studio: the town around the plot (group `villa_neighbourhood`)
    shows only while the garden is edited; in the rooms and on the room cards
    it is hidden (owner: the garden looked absurd without it). The glow under
    the mouse goes away when the mouse moves onto a panel.
-   The birthday gift stands on the kitchen dining table (was on the balcony)
    and follows the table when it is changed.
-   Memory Shelf: a photo opened from the gallery stays open in the pause menu
    (the pause closed it at once before), can be edited (T), and Esc or
    "Return to Memory Shelf" goes back to the gallery. Letters: a letter
    opened from the list shows only "Esc  Return to letters" (no Close), and
    Esc goes back to the list.
-   Boy's room low shelf (original): it was a solid block hiding its cubbies,
    so it looked turned to the wall; it is now an open cube shelf facing the
    room with books and a storage box inside.
-   Tests: furniture places (stair piece, extra chairs), house environment
    (open stairs), birthday ending (kitchen gift), letters and photo placement
    (Esc back).

### 7 December 2026 --- Recorded sounds (CC0), upstairs studio view

-   Home Studio: an upstairs room no longer shows the floor below (walls,
    curtains, lamps, stairs) hanging under it.
-   Sound: the first recorded sounds, all CC0 from OpenGameArt (Kenney,
    rubberduck, isaiah658; `assets/CREDITS.md`), in `assets/audio/`, used
    through `SoundLibrary` (`scripts/audio/sound_library.gd`):
    -   house doors: a real door opening and closing (random of 2 / 4);
    -   car doors: a metal latch;
    -   every button in every menu clicks softly (AudioManager connects new
        buttons; a button with the meta `silent` stays quiet);
    -   birdsong in the garden, faint indoors, fading as the player walks in
        or out (`AmbienceDirector`, Ambience bus, follows the music volume);
    -   water lapping near the pool (3D, heard within about 14 m).
-   The music box, footsteps, paper and chime stay procedural.
-   Test: `tests/sound_test.tscn`.

### 8 December 2026 --- Neighbours, the family dog, crickets; test photos and letters removed

-   Test data removed from this computer's own home (backup first:
    `Desktop/OurLittleHome_save_backup_20261208`): all 17 test photos and
    their files, and the test letters "Editor-created note" and "Birthday
    note". The letter "bisiler" and the shared home's photos (also on the
    server) were left as they are.
-   Neighbours (`scripts/creatures/neighbour.gd`, `neighbourhood_people.gd`):
    eight people within two blocks, using the player characters. Five walk
    sidewalk loops (the home block both ways, the block across the main
    street, the blocks east and west), now and then stopping to look around;
    three stand in front of the nearest houses' doors. Close to the player
    they stop and turn to them; E "Say hello" shows a short line above their
    head (a few are about the dog when it is near). Far away (95 m) their
    bodies are hidden and not animated. They are part of the town, so the
    Home Studio hides them with it.
-   The family dog (`scripts/creatures/family_dog.gd`, model
    `assets/characters/dog.glb` from `assets/blender/scripts/build_dog.py`:
    a golden dog with a red collar, animations Idle, Walk, Run, Sit, Wag).
    It waits sitting by its kennel; when the player comes within 7 m it
    follows them everywhere along their own footsteps (so never through a
    wall), walks or runs depending on the distance, keeps about 1.7 m
    behind, sits when the player stands still. E "Pet the dog": it wags and
    often barks. It barks once at a neighbour walking by (within 9 m), gives
    a happy welcome when the player comes back after a while, and if the
    player is suddenly far away (more than 6 m in one step, or 30 m) it
    appears just behind them. The player walks through it (its own physics
    layer, seen by the interaction ray). Hidden while the Home Studio is
    open.
-   Crickets (CC0) in the garden shrubs: heard only close to a shrub
    (within about 7 m), each shrub at a different point of the loop.
-   Barks: rubberduck's creature pack, crickets: Wolfgang_ (both CC0,
    `assets/CREDITS.md`).
-   Test: `tests/creatures_test.tscn`.

### 8 December 2026 --- Six dog breeds, the dog's name, sitting and lying poses for people

-   Six dog breeds made in Blender (`build_dog.py` rewritten): golden,
    husky, dachshund, dalmatian, corgi and beagle, each with its own legs,
    head, ears, tail and coat pattern. Animations for all: Idle, Wag, Walk,
    Run, Bark (the jaw opens), Sit and Lie. The dog lies down after standing
    still for a while and plays Bark when it barks. Files:
    `assets/characters/dogs/dog_<breed>.glb`; the old single `dog.glb` is
    gone.
-   Name and breed: N while looking at the dog opens "Your dog" (breed
    buttons change it at once, name up to 24 letters). Saved per home in
    `pets.json`; not shared with the partner yet (the server's home store
    only takes furniture, finishes and materials, so it needs a migration).
-   The twelve ready-made characters were exported again with three more
    animations: Sit (on a chair), SitGround and Lie (`rest_pose()` in
    `build_characters.py`). They are in the models but not used in the game
    yet (sitting on sofas, chairs and beds is a later step).
-   Test: `tests/creatures_test.tscn` covers every breed's animations, the
    name and the breed.

### 8 December 2026 --- Character creator: make your own character

-   Two base models (`assets/blender/scripts/build_creator.py` ->
    `assets/characters/creator/creator_woman.glb` and `creator_man.glb`):
    the same skeleton and animations as the ready-made characters, every
    hair style (9), two beards, skirt and glasses as separate meshes, and two
    shape keys per slider: head size, face width, jaw, eye size, eye
    spacing, eye height, brows, nose width, nose length, lips, smile, ears
    and build.
-   `scripts/player/character_look.gd` (CharacterLook): a look is a plain
    dictionary (frame, hair, beard, outfit, glasses, seven colours, the
    sliders, height), always cleaned before use. The twelve ready-made
    characters are presets; random looks; colour palettes for skin, hair,
    eyes, lips and clothes. apply() shows the chosen meshes, recolours the
    materials by name and sets the shape keys.
-   Avatar kind "custom": built from the saved look (SaveManager
    `custom_look` in the settings, `set_custom_look()` saves it and plays as
    it). In a shared home the look goes with the presence data, so the
    partner sees the same character; their avatar always uses the look they
    sent, never the local one.
-   The creator screen (`scripts/ui/character_creator.gd`): a turning
    preview (drag or < >, Face / Full body camera) and four tabs. Body:
    start from one of the twelve characters, feminine or masculine frame,
    height, build, skin. Face: twelve sliders, eye and lip colours. Hair:
    style, colour (also brows and beard), beard, glasses. Clothes: trousers
    or skirt, top, bottom and shoe colours. Every colour also has "Other"
    for any colour. Surprise me, Undo changes, Cancel (Esc), Save and play
    as this.
-   The character chooser (main menu's character screen and Settings) has a
    third side, "Yours", with the player's own character and a Create / Edit
    button. Picking it before one is made opens the creator.
-   Test: `tests/character_creator_test.tscn`. Screenshot tool:
    `tools/character_creator_shot.tscn` (saves nothing).

### 8 December 2026 --- Shared animations for every character, petting the dog, naming at the kennel

-   People's animations are made once per body frame and shared:
    `build_characters.py` now writes `assets/characters/animations/
    human_woman.glb` and `human_man.glb` with every animation; the twelve
    character files and the creator's two base models hold only the body
    and skeleton. `scripts/player/human_animations.gd` (HumanAnimations)
    gives each model an AnimationPlayer with its frame's library, loaded
    once and shared. A new animation is added in one place and every
    character, ready-made or created, has it. Two sets, not one, because
    the two frames' bones lie a little differently, and Godot animations
    store bone rotations relative to each skeleton's own rest. Dogs keep one
    file per breed: their skeletons are reshaped per breed (a dachshund's
    legs are not a husky's), so the same keys would not fit.
-   New animation Pet (crouching, the right hand stroking a dog in front)
    for all people; Avatar.set_action() plays Pet, Sit, SitGround or Lie
    while standing still (moving or jumping ends it), and the action goes
    with the network state, so the partner sees it.
-   The dog has a new animation, Petted: head up into the hand, leaning side
    to side, tail wagging fast.
-   E on the dog pets it: the player's character turns to it and crouches
    (the first-person view goes down with it; the view from behind stays
    up), the dog walks up to the hand and plays Petted for about three
    seconds. Walking or jumping ends it.
-   Name and breed moved from the dog (N, removed) to the kennel: E on the
    kennel opens "Your dog". The kennel's name plate shows the dog's name.
-   Tests: avatar, creator and creatures tests cover the shared library, the
    actions, petting and the kennel. Screenshot tool: `tools/pet_shot.tscn`.

### 8 December 2026 --- Clothes and working wardrobes

-   The creator models have more garments: an open jacket (with a zip line
    and collar), two hats (a beanie with a pompom, a cap with a brim) and a
    striped scarf, beside the earlier trousers, skirt and glasses. Outfits
    are now trousers, shorts, skirt or dress (a dress takes the top's
    colour). Every garment has its own colour swatches.
-   Hair meshes have a new shape key, hat_up: the hair above the hat's rim
    is pressed inside the hat. CharacterLook.apply turns it on while a hat
    is worn, so long hair does not poke through.
-   Wardrobes work: E on any wardrobe in the villa ("Change clothes") opens
    the creator in wardrobe mode, only the Clothes tab, with "Wear this".
    It starts from the player's own look; with a ready-made character it
    starts from that character's look (CharacterLook.preset), and saving
    makes it the player's own character with the same face and hair
    (approximately) and the new clothes. The partner sees the clothes, as
    with any created character.
-   Garments exist only on the creator's two base models, not on the twelve
    ready-made character files; that is why changing clothes turns a
    ready-made character into a created one.
-   Tests: character_creator_test covers the garments, colours and
    wardrobe mode; creatures_test checks the wardrobes are interactable.
    Screenshot tool: `tools/wardrobe_shot.tscn` (saves nothing).

### 8 December 2026 --- Santa on the roof and in the garden, the petting hand, Doggy

-   Three Santa models in the library (`families/christmas.py`, built with
    `build_library.py -- santa roof_santa`): santa_01 waving with a sack,
    santa_03 holding a big gift (family "santa", front garden), and santa_02,
    a brick chimney with Santa stuck in it up to his belly, waving (family
    "roof_santa"). New palette colours santa_skin, brick, brick_dark, sack.
-   In the villa (villa_christmas.gd): the waving Santa stands on the lawn
    left of the front path, across from the snowman; it is a furniture place
    ("garden_santa", the "Front door" area, which now reaches it), so Home
    Studio can swap it for the Santa with the gift. The chimney stands on
    the front roof slope near the east end (x 14.3, z 11.0), 1.3 times life
    size so it reads from the street; it is plain decoration, not a place.
    `VillaExterior.roof_frame()` / `roof_height_at()` give the roof's
    height, used for the roof itself and for the chimney.
-   Petting in first person shows the player's own arm and hand
    (`scripts/player/first_person_hand.gd`): a sleeve in the character's
    top colour from below the right of the view to a skin-coloured hand on
    top of the dog's head (FamilyDog.head_position(), from its Head bone),
    stroking back and forth. Drawing the whole body instead was tried and
    failed: the crouched camera sits inside the chest and sees only the
    jumper. Avatar.surface_colour() reads a body material's colour.
-   The dog is "Doggy" until it is named (SaveManager.DEFAULT_DOG_NAME):
    the kennel plate, the prompt ("Pet Doggy") and the name box start with
    it. The save keeps "" until a name is chosen.
-   Tests: creatures_test (hand on the head, gone after petting; Doggy),
    furniture_places_test (garden Santa place, chimney on the roof).
    Screenshot tool: `tools/santa_shot.tscn`.

### 8 December 2026 --- The wardrobe screen and many more clothes

-   E on a wardrobe opens `WardrobeScreen` (scripts/ui/wardrobe_screen.gd,
    UIManager.open_wardrobe(node)). The screen fades, the player's character
    appears 0.72 m in front of the wardrobe facing the room, and the doors
    swing open on hinges (villa_furniture.gd now builds each door under a
    "DoorHinge" node with meta "swing"). The first time, the inside is built:
    back and side panels, a shelf, a rail with hanging clothes, folded piles,
    shoes and a small light. A camera in the room keeps the character and
    the wardrobe on the left; the right 44 % of the screen is the catalogue
    window. The character turns (A / D, arrow buttons, dragging), the
    camera stays. "Wear these" saves; Esc or Cancel closes without saving;
    the doors close and the screen fades back.
-   The catalogue (scripts/player/wardrobe_catalogue.gd) has 131
    items in eight categories (tops, bottoms, dresses, outerwear, hats,
    scarves, shoes, extras), each a garment in a named colour. Each card shows
    the garment on its own (scripts/ui/wardrobe_thumbnails.gd: an
    offscreen SubViewport draws the creator model with every other surface
    discarded, cached per body frame). Cards say "Wearing", "Takes off: X"
    when the item would replace something, or a note.
-   Rules that keep garments from clashing (CharacterLook._resolve and
    WardrobeCatalogue.wear): a dress has its own top, so a top over a dress
    switches it to a skirt or trousers; a turtleneck takes the scarf off; a
    shirt with a tie under a jacket or coat loses the tie; one hat, one
    outer layer, sunglasses only with glasses.
-   New garments in build_creator.py: Stripes, Festive (jumper prints),
    Turtleneck, Sweatshirt, Collar, Tie, Coat, Vest, SkirtPleated,
    SkirtLong (long dress and long skirt), Hat_santa, Hat_beret,
    Hat_sunhat, Hat_earmuffs, Boots, Mittens; new materials accent, trim,
    gloves. Garments that hug the torso are placed with ray casts from the
    body's centre line at fixed offsets per layer (prints 3-9 mm, collar
    and tie 11 mm, jacket 16 mm, coat 20 mm, vest 24 mm), so no two layers
    share a surface (no z-fighting).
-   The character creator's Clothes tab offers the same tops, bottoms,
    outer layers and hats, plus boots and mittens; its wardrobe mode was
    removed. Sunglasses are on the Hair tab.
-   The first-person hand (petting) is a local node of the player
    controller; it is never sent, so the partner sees one pair of arms.
-   Tests: character_creator_test (meshes on both bodies, every catalogue
    item wears and shows, the rules, the screen opening, trying on, a clash
    label, turning, saving, undo), creatures_test (E opens and Esc closes
    the wardrobe), avatar_test counts only shown meshes for height.
    Screenshot tool: `tools/wardrobe_shot.tscn` (saves nothing).

### 8 December 2026 --- Clothing styles: lumberjack, suits, gothic, sporty and more

-   New garments in build_creator.py (both bodies): Plaid (flannel checks
    round the body and sleeves, with the shirt collar), Hood (hoodie, with
    the sweatshirt pocket), Corset (laced bodice), Track (track top: zip,
    collar, side and sleeve stripes), Bowtie, LegStripes (joggers),
    Overalls (bib, waistband, straps, buttons), Blazer (open V, lapels,
    buttons, pocket flaps, a short skirt over the hips), Biker (slanting
    zip, lapels, belt and buckle), Puffer (puffy rings, high collar),
    Cardigan (open, buttons, pockets), Denim (open denim jacket),
    Hat_fedora, Hat_cowboy, Hat_bucket, Hat_flatcap, Hat_headband,
    Soles_sneaker, Soles_platform, Choker, Chain, Bandana. New materials
    metal (gold, fixed), sole (shoe colour darkened), hat_dark (hat colour
    darkened). The models grew from about 36k to 54k vertices and from
    5.3 to 7.4 MB each.
-   Layer offsets, so nothing shares a surface: prints and checks 5-10 mm,
    tie 11 mm, overall bib 13 mm, jacket, cardigan and denim 16 mm,
    blazer and biker 18 mm, coat 20 mm, vest 24 mm, puffer 24-39 mm.
    Garments on the arms and legs are laid on with ray casts from the
    limb's axis (limb_patch).
-   CharacterLook: tops hoodie, shirt_bow, flannel, corset, track; outfits
    joggers and overalls; outers blazer, biker, puffer, cardigan, denim;
    hats fedora, cowboy, bucket, flatcap, headband; new keys "neckwear"
    (none, choker, chain, bandana; the choker and bandana take the scarf
    colour) and "soles" (none, sneaker, platform). New rules: nothing round
    the neck over a turtleneck; a scarf and a necklace or bandana take the
    same place; a tie or bow tie comes off under a closed jacket, coat,
    biker or puffer, under the overall bib and with a chain (an open
    blazer, cardigan, denim jacket or vest is fine).
-   WardrobeCatalogue: 236 items (was 131). A new first category "Styles"
    has 18 whole looks worn with one click (lumberjack, business suit,
    black tie, gothic, gothic coat, sporty, streetwear, rocker, cowboy,
    gardener, ski trip, preppy, bookworm, detective, Parisian, summer day,
    Christmas, cosy day in). A style first takes off the outer layer, hat,
    scarf, necklace, mittens and sunglasses, then wears its pieces; glasses
    stay. "Scarves" is now "Neck" (scarves, choker, chain, bandanas);
    shoes add sneakers and platform boots.
-   The character creator offers the same: necklace and soles rows, and a
    top chosen over a dress swaps the dress for a skirt or trousers.
-   Tests: character_creator_test (the new rules, every style's pieces
    exist and are worn, the suit and gothic looks, a style clearing the
    last one's extras, the creator's new rows). Screenshot tool
    `tools/wardrobe_shot.tscn` now tries the styles on a masculine and a
    feminine character (saves nothing).

### 8 December 2026 --- Busy neighbours, park walkers with dogs, real footsteps, fixes

-   Character creator: the Clothes tab and the Sunglasses toggle are gone;
    clothes are changed at the wardrobes. "Surprise me" still picks the
    clothes at random with everything else (CharacterLook.random_look).
-   The waving Santa on the front lawn (place "garden_santa") is removed;
    the chimney Santa stays.
-   The birthday gift (BirthdayEndingTrigger) stands on the kitchen island
    beside the fruit bowl, (12.6, 0.9, 2.3), instead of the dining table.
-   Fixes: saving the dog's name crashed when the kennel sign had been
    rebuilt (its refresh callable stayed connected to SaveManager; now
    guarded and disconnected when the sign leaves the tree). Esc while the
    wardrobe's doors were still swinging opened the pause menu over it
    (the wardrobe now always takes Esc and closes once open; AppManager
    leaves Esc to it). The family dog follows trail points recorded only
    while the player is on the floor and is put on the floor under it
    every frame (ray down, layer 1), so a jump or petting can no longer
    lift it into the air. The exact way the user saw it fly was not
    reproduced.
-   Footsteps: recorded steps (Fantozzi's footsteps, CC0, OpenGameArt;
    `assets/audio/footsteps/`, sand for grass, stone for floors, left and
    right), played on Avatar.footstep, which fires when a foot lands in the
    Walk/Run cycle (t = 0.03 left, 0.53 right), so steps match the legs.
    Volume -15 dB on grass, -17 dB indoors. The procedural steps are no
    longer used.
-   Neighbours (`neighbour.gd`, `neighbourhood_people.gd`): chores at the
    six nearest houses, from VillaNeighbourhood's door spots (which now
    note the front path and the biggest clear patch of front lawn):
    mowing in rows behind a mower (twice), watering the hedge, sweeping
    the front path, on the phone at the door, two neighbours chatting at
    a gate (taking turns). In the park: four walkers round the pond (three
    with dogs, one jogging) and two readers on benches. On the sidewalks:
    five walkers (three with dogs, one jogging). (Waving at the player was
    added and then removed the same day at the user's request.)
-   New animations for both body frames (build_characters.py): Push (walk
    behind a mower), Water, Sweep, Talk, Wave, Phone, SitRead. Sweep and
    Phone use a small two-bone reach (arm_reach) so the hands meet the
    broom line and the ear. Avatar: the new actions, walk_style ("Push"),
    bone_position() and get_body().
-   Props (`neighbour_props.gd`): mower, watering can (with a stream while
    watering), broom, book and phone from simple shapes, placed every frame
    from the hands.
-   Neighbours' dogs (`neighbour_dog.gd`): the family dog's models without
    a lead: they trot ahead, stop to sniff, wander off to a side and run
    back, sit when the owner stops; they never enter our garden.
-   18 people and 6 dogs in all; with 12 characters some people appear
    twice. Hidden and still beyond 95 m (people) and 80 m (dogs).
-   Tests: creatures_test (every chore, props, park walkers, dogs, nobody
    in the garden, the mower pushing), sound_test (footstep files, two
    steps a second, left and right in turn), character_creator_test (no
    clothes rows, Surprise me changes clothes), furniture_places_test (no
    garden Santa). Screenshot tool `tools/neighbour_shot.tscn`.

### 8 December 2026 --- Sitting and lying on furniture, skirts that sit, character report

-   Sitting and lying (`scripts/interaction/seat.gd`, class Seat): a seat
    belongs to a piece of furniture, never to a spot in the house. Kinds in
    `content/furniture_places.json` say `"seat": {"pose", "spacing",
    "height"}`: Sit for sofas, armchairs, chairs, stools, benches and garden
    seats; Lie for beds; Recline (new animation: lying with the back raised
    about 40 degrees) for loungers. FurniturePlaces gives every place of
    such a kind a Seat child and refreshes it whenever the shown piece
    changes. The Seat reads the piece's footprint and back_direction and
    its meshes at the moment of use: the box the player looks at fits the
    piece shown now, and the seat's height is the highest flat face under
    the sitter (cushion, mattress, chair seat). So a library sofa, a moved
    piece or a piece added later gets a working seat with no positions
    written anywhere. Several people fit on a sofa or a double bed
    (spacing); the player takes the spot nearest to them.
-   Player (PlayerController.sit_on, stand_up, is_seated): E on a piece
    sits or lies down ("Sit down" / "Lie down"), the body faces away from
    the back (head to the bed head when lying), the eyes go where the head
    is. E with nothing in view, a move key or jump stands up: in front of
    the seat (beside a bed) when there is room, else where the player
    stood. Not while carrying a photo. The partner sees it through the
    avatar's action. Seat boxes are on layer 7 (FamilyDog.PET_LAYER): seen
    by the interaction ray, never bumped into.
-   Measured on the animations: sitting, the thighs' underside is 0.37 m
    over the feet (Seat.SIT_DROP); lying, the back is 0.03 m over them.
    Park benches have seats (seat top 0.49 m), and the park readers now
    sit on the seat instead of 0.12 m inside it.
-   Skirts and coat tails (build_characters.skirt_weights, used by the
    creator's skirts, long skirt, coat and blazer): below the hips they
    follow both thighs (left and right shares by side) and below the knee
    the shins, so sitting lays them over the lap instead of pushing them
    through the seat. All characters and the creator rebuilt.
-   Neighbours no longer wave at the player.
-   `docs/CHARACTER_SYSTEM_REPORT.md`: how characters, clothes, animations
    and the creator work, for the user's own prompt writing.
-   Tests: seat_test (seats from the kind rules, sitting height and facing
    on the sofa, an armchair and a chair, lying on the big bed, reclining
    on a lounger, standing up, the ray finding the sofa's seat, a library
    sofa keeping its seat, a moved sofa taking it along, park benches).


### 8 December 2026 --- Character overhaul, part 1: hands, faces, fabrics, boutique UI

Development log for the "complete character, clothing and customization
overhaul" prompt. Before/after renders are in
`docs/renders/character_overhaul/` (baseline_* before any change, after_*
now; `tools/character_compare_shot.tscn -- <folder> <prefix>` renders the
same eight looks: full bodies, faces and hands).

-   Body (build_characters.sculpt_body): soft anatomy on the tube body:
    bust or chest, belly, glutes, small of the back, shoulder blades, a
    narrower waist for the woman frame, calves, knee caps, outer thighs and
    shoulder caps. The painted-on clothes' borders (neck, waist, shorts,
    shoes, both cuffs) are cut into the mesh (cut_clothes_lines), so every
    edge is a clean line instead of a staircase of faces.
-   Hands (build_hand): modelled hands instead of mitten-like blobs: a soft
    palm, a knuckle line, four slightly curled fingers with rounded tips and
    a two-part thumb with its pad. The skin goes past the wrist as a thin
    stub that tapers into the palm, so forearm and palm meet without a
    seam. The mittens are rebuilt around the new hands.
-   Faces (head_shape, build_face): a finer head (jaw, chin, cheeks, eye
    sockets, a soft nose ridge), eyes with a white, iris, pupil, two
    highlights, an upper lid and a lash line (thicker at the outer corner),
    arched brows, a rounder nose with small nostril wings, an upper lip
    with a cupid's bow and a lower lip. The cheek discs became a soft blush
    painted into the skin as vertex colour (add_blush; Godot multiplies it
    with the skin colour, so it follows every skin tone).
-   Fabric library (`assets/blender/scripts/fabrics.py`): knit, rib,
    fleece, cotton, twill, denim, suiting, wool, leather, nylon and velvet,
    each a small tileable albedo pattern and normal map made with numpy in
    Blender (no downloaded images) plus its own roughness. Garments get
    box-projected UVs in metres, so a stitch has the same size on every
    piece. A material keeps its colour name and adds the fabric after two
    underscores ("top__knit"); CharacterLook.colour_key reads the colour
    part, so recolouring, the wardrobe pictures and Avatar.surface_colour
    work as before. Bare legs drop the trousers' weave (the texture comes
    back with trousers). Which garment is which fabric: build_creator's
    OBJECT_FABRIC / FABRIC_TRIMS and build_characters' READY_MADE_FABRICS.
-   Hoodie: the hood lies as a thick rolled rim that meets in a V at the
    front, with its bulk folded on the back and a darker lining; metal
    eyelets, flat drawstrings with aglets, a kangaroo pocket with slanted
    openings and a top seam, ribbed hem and cuffs.
-   UI design system (`scripts/ui/ui_style.gd`, UiStyle): ivory panels,
    espresso text, a terracotta accent, sage for "wearing"; rounded buttons
    with hover and chosen states, pill tabs, soft sliders with a round
    knob, slim scroll bars, small-capital section headings and one primary
    button style. Used by the character creator and the wardrobe.
-   Character creator: a larger preview on a light studio stage (key, fill
    and rim light, AgX), four categories (Body, Face, Hair, Appearance; skin,
    eyes, lips and glasses moved to Appearance), round colour swatches with
    a ring on the chosen one, the save button as the primary action.
-   Wardrobe: the catalogue window in the same style, shop-like cards (ivory,
    a fine line, the accent on hover, a sage frame on what is worn) and the
    categories named Complete styles, Tops, Bottoms, Dresses, Outerwear,
    Headwear, Neckwear, Shoes and Accessories (the saved keys are the same).
-   Compatibility: the look data, saves, partner sync and animations are
    unchanged (same bones, same mesh and material names before "__", same
    shape keys). All ready-made characters, both creator files and the
    animation sets were rebuilt. Godot extracts each glb's fabric textures
    next to it (about 0.4 MB per character).

### 9 December 2026 --- Character overhaul, part 2: a designed body

The body is no longer a tube figure with bumps added: it is designed as one
sculpted form (`assets/blender/scripts/anatomy.py`, used by
build_characters.skin_body while DESIGNED_BODY is True; False brings the
old skin body back). Before/after: `docs/renders/character_overhaul/`
body_before*.png and body_after*.png, rendered by
`tools/body_prototype_shot.tscn -- <folder> <prefix>`: both frames in a
slim, the default and a heavy build, front, side, three-quarter and back,
walking, sitting and crouching; and the fitting sheet with a fitted jumper,
the hoodie with joggers, a shirt with a skirt and a coat over a jumper on
the slim and the heavy build.

-   Form: the torso is lofted from keyframed superellipse sections (width,
    front and back depth, forward shift, squareness per height) with a
    shoulder yoke that the arm comes out from under, a ribcage, a waist and
    a pelvis per frame; neck, arms (deltoid, biceps, elbow, forearm, wrist)
    and legs (thigh, knee, calf, ankle) are lofted the same way, with
    Catmull-Rom curves through the keys so there are no steps; bust or
    pecs, glutes, shoulder blades and the belly are soft volumes. Everything
    is united by a fine voxel remesh, filleted at the joins (neck, armpits,
    shoulder tops, crotch, hips, ankles, under the bust), cleaned to one
    manifold shell, remeshed again at the game's density (about 15 000
    quads per body) and finally rounded wherever the surface still folds
    (_soften_creases finds the folds itself).
-   Body sliders: shoulders, chest, waist, hips, arms and legs next to
    build (CharacterLook.BODY_SLIDERS, one slider each in the creator's Body
    tab). Each moves flesh over a region with smooth falloffs; torso, arms
    and legs blend into each other over a few centimetres, so no slider
    leaves a step where they meet; the build slider likewise scales out
    from the nearby bones blended by distance. Clothes over a region move
    the same way and a little further when the body grows (outer layers
    such as coats, jackets and cardigans further again), so a fuller body
    never shows through. Bones do not move: animations and seats are
    unchanged. Missing slider values in old saves read as 0.
-   Deformation: across the shoulder joint the flesh turns from the
    shoulder bone to the upper arm over a band about 12 cm wide, so
    lowering the arms rolls the shoulder round instead of leaving a corner.
-   The clothing border cuts at the cuffs now cut only the forearm (the
    plane used to slice the torso as well) and the five-sided faces they
    leave are split.
-   Size: shape-key movements under 0.2 mm are dropped and the exporter
    stores sparse shape keys; the creator glbs are about 32-34 MB (13 MB
    before, because every slider holds the denser body and the clothes that
    follow it). The creator export retries when OneDrive holds the old file.
-   SessionManager waits for its background sign-in thread when the game
    quits (a test that quit while it still ran crashed on exit now and
    then). The creator test no longer assumes the top is the body's first
    material (the order of the body's materials is free).
-   All ready-made characters and both creator files were rebuilt; the
    test suite passes.

### 9 December 2026: seats, wardrobe by frame, library-only furniture, kids' rooms, a real town, hair library

-   Seats: a seated or lying body stays square to the seat and only the
    head turns (HeadTurn, within neck limits); sofa sitters keep inside the
    arms, a pillow lifts a lying body, park-bench readers keep reading
    instead of turning to the player. The dog roams by itself at real
    walking and running speeds and no longer follows the player.
-   Wardrobe: one card per garment design, women's / men's / shared
    garments and hair (each frame sees only its own), saved outfits,
    front / side / back views.
-   Furniture: the pieces built in code ("Original") are gone; every place
    shows a Blender model of the house collection by default.
-   Kids' rooms: 59 Blender pieces in four styles (girl: Blossom, Rainbow
    meadow; boy: Space explorer, Adventure camp), first in their own room
    and never elsewhere; Style whole room uses only them; kids' wall papers
    (patterns 31-35: stars, clouds, polka dots, rainbows, puzzle mat).
-   Town (assets/blender/scripts/families/town.py, group "town"): 13
    neighbour house designs, 4 towers, 8 car kinds. villa_neighbourhood.gd
    places the house models (door spot from the model's "door" anchor) and
    tower models on the skyline. TownTraffic (scripts/house/town_traffic.gd)
    drives 16 cars on the street grid out to about 4 blocks (beyond the walk
    limits), right-hand traffic, random turns, waits for the car ahead and
    for people on the road, parks at kerb spots and leaves; 40 parked cars.
    Traffic is local to each player (not synced). tests/traffic_test.
    verify_exports.py -- --unchecked re-imports only unchecked assets.
-   Hair library (assets/blender/scripts/hair_kit.py): hair made of
    tapering clumps grown from scalp roots under gravity, kept on the head
    and behind the shoulders, each with a lighter streak (material
    hair_light). New styles: long layers, long bob, pixie, long curls,
    ponytail, top bun (women); buzz, crew, undercut, slicked back, man bun,
    curly top (men). Facial hair: stubble (material stubble, hair mixed with
    skin), boxed, goatee, moustache, sideburns, beside short and full.
    HAIR_FOR keeps each frame to its own styles. tools/hair_lineup_shot.

### 9 December 2026 --- Released as 0.3.0 on itch.io

-   Owner asked for a release. Exported Windows and macOS from main
    (262aee6) and pushed with butler to `printozguryavuz/our-little-home`
    channels `windows` and `mac` as 0.3.0 (previous: 0.2.0). Both builds
    processed successfully. Only the publishable Supabase key ships.

### 9 December 2026 --- Wardrobe doors open again; a wide wardrobe in the parents' room

Owner: the wardrobes' doors no longer open, and the parents' wardrobe is
far too small; that room should get its own wardrobe.

-   Cause: the built-in wardrobe (with hinged doors) was replaced by
    library models, which are one mesh. The library now keeps the door
    leaves of every wardrobe apart as well (`Asset.door_leaves` in
    olh_kit.py finds tall front pieces by column, with their mouldings,
    mirrors and handles; the hinge goes on the side away from the handle).
    They are exported to `assets/models/furniture/doors/<id>_doors.glb`
    and listed in the manifest as `"doors": {"res_path", "swing"}`; the
    model itself is unchanged.
-   FurniturePlaces adds a `WardrobeFrame` (the model's own space) with a
    hidden `DoorHinge<n>` per leaf. The wardrobe screen takes the hinges of
    the visible wardrobe, hides the model while open, shows the leaves
    (dressed in the model's chosen materials) and the inside, swings them,
    and puts the model back after closing.
-   New family `wardrobe_wide` (families/master_wardrobes.py): six 2.5 m
    wardrobes (white with mirrors, oak shaker, walnut five-door, grey
    handleless, sage panelled, black with smoked glass). The parents'
    wardrobe place is kind `wardrobe_wide` and offers only these.
-   tests/wardrobe_doors_test, tools/wardrobe_doors_shot.
