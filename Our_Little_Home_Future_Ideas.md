# Our Little Home --- Future Ideas (after the birthday release)

The birthday build (16 December 2026) comes first. Ideas here are for the
later public release. Nothing in this file is scheduled or promised yet;
each idea gets a short note on what it would need.

Status values: `idea` (not designed), `designed`, `in progress`, `done`.

## Living things

### 1. Aquarium with fish --- `idea`

-   A placeable aquarium (small desk tank and a large living-room tank).
-   Choose and add fish; each fish has a name and swims on a simple path
    (boids or spline wandering) inside the tank volume.
-   Feeding interaction (E): food flakes, fish gather.
-   Optional: plants, rocks and a bubbler as decor items.
-   Needs: fish models (CC0 low-poly or made in Blender), a water/glass
    shader, a small `aquarium_store` for fish data saved with the home
    (Supabase table when the home is shared, so both partners see the same
    fish).

### 2. A pet --- `idea`

-   A cat or dog that lives in the house, with a name chosen by the couple.
-   Wanders between rooms (NavigationRegion3D on the floors), sleeps on
    the sofa or bed, follows the player sometimes.
-   Interactions: pet, feed, play with a ball; a bowl and a bed as items.
-   Needs: an animated rigged model (idle, walk, sit, sleep), navigation
    mesh baking for the generated villa, pet state saved per home.

## Notes for the public release (general)

-   Multiple house layouts / let players pick a home template.
-   Furniture placement mode (move, rotate, buy/unlock decor).
-   Full localisation (Turkish and English at least).
-   Store-ready builds (Steam/itch.io), crash reporting, settings for
    lower-end PCs (shadow quality, neighbourhood detail).
