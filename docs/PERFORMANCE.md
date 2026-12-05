# Performance check (5 December 2026)

Measured with `tools/perf_probe.tscn` on the development laptop (RTX 3050 Ti, Compatibility renderer, 1600×900, vsync off). It stands the player at seven places, waits, and measures 120 frames. Run it windowed:

```
godot --path . --scene res://tools/perf_probe.tscn -- <output.json> [experiment]...
```

Experiments (only for that run, nothing is saved): `noshadow`, `split2`, `smallnoshadow`, `smallcull`, `budget`.

## What it found

- The scene: about 4,800 nodes, 2,600 meshes, 21 lights (one with shadows, the sun), 95 MB of memory, 400 MB of video memory. The house loads in about 1.9 s.
- Frame times were already fine on this laptop (3--10 ms, that is 100--330 FPS). The problem was the **number of draw calls**: up to 7,800 per frame. A weaker computer, a Mac with integrated graphics for example, feels this much more than the GPU work.
- About 85% of the draw calls came from the **sun's shadow map**. It used four splits, and every small cup, book and frame was drawn into each split again. With the sun's shadow switched off, the living room needed 880 draw calls instead of 7,800.

## What was changed

- **Sun shadow** (`scenes/house/house.tscn`): first two splits instead of four. The player saw blurry shadows a few metres away, so on 5 Dec 2026 it went back to **four splits**, with the shadow distance cut to **45 m** and `blend_splits` on (no visible seam between splits). The living room is now about 5,300 draw calls and 7.5 ms. Most of the saving still comes from `RenderBudget` below.
- **Texture sharpness**: anisotropic filtering 16x for every texture (`project.godot`), and `RenderBudget` switches textured materials of the house to the anisotropic filter. Floors and decks no longer blur into a flat colour a few metres away.
- **`RenderBudget`** (`scripts/house/render_budget.gd`), added by `game.gd`:
  - Objects smaller than 35 cm (diagonal) no longer cast sun shadows.
  - Objects smaller than 70 cm are not drawn beyond 22 m. Those up to 1.6 m are not drawn beyond 45 m. This matters from the garden and the street.
  - Bigger objects, meshes with their own draw distance and the player's character are left alone. Meshes added later (Furnish, decor, photos) are tuned as they appear.

## Before and after

| Place | Draw calls before | after | Frame time before (ms) | after |
|---|---|---|---|---|
| Living room | 7,799 | 3,076 (two splits; 5,300 with four) | 8.6 | 5.5 (7.5 with four) |
| Kitchen | 2,023 | 1,567 | 4.1 | 3.8 |
| Hall | 4,166 | 2,857 | 6.7 | 5.6 |
| Upstairs | 7,340 | 2,838 | 7.9 | 4.8 |
| Garden, looking at the house | 7,037 | 3,942 | 10.3 | 7.6 |
| Pool | 6,702 | 2,510 | 7.4 | 4.5 |
| Street | 2,195 | 1,178 | 3.1 | 2.3 |

- Screenshots of the living room, main bedroom, lounge corner and pool before and after the change were compared. The only difference seen: a slightly weaker shadow on the patio far beyond the window.
- `tests/render_budget_test.tscn` checks the rules. All other tests still pass.

## Not done (bigger jobs, only if a weak computer needs them)

- Merging the many small static meshes of the house into fewer meshes.
- Occlusion culling between rooms.
- A "low graphics" setting (no sun shadow, shorter draw distances).
