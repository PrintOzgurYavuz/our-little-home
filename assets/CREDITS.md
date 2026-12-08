# Third-party assets

All of these are free to use, including commercially.

| Asset | Source | License |
|---|---|---|
| `textures/WoodFloor051`, `Plaster001`, `Carpet016`, `Tiles141`, `Grass004`, `Wood098`, `Paper001`, `PavingStones138` (1K colour + OpenGL normal maps) | ambientCG (https://ambientcg.com) | CC0 1.0 (public domain) |
| `models/kaykit_furniture/*` (KayKit Furniture Bits 1.0, glTF) | Kay Lousberg, www.kaylousberg.com (via https://github.com/KayKit-Game-Assets/KayKit-Furniture-Bits-1.0) | CC0 1.0 (`models/kaykit_furniture/LICENSE.txt`) |
| `fonts/Caveat.ttf` | Google Fonts / The Caveat Project Authors | SIL Open Font License 1.1 (`fonts/Caveat_OFL.txt`) |
| `audio/doors/door*.ogg` (RPG Sounds), `audio/ui/*.ogg` (Interface Sounds) | Kenney, www.kenney.nl (via https://opengameart.org/content/50-rpg-sound-effects and /content/interface-sounds) | CC0 1.0 |
| `audio/doors/car_open.ogg`, `car_close.ogg` (100 CC0 metal and wood SFX), `audio/ambience/pool_water.ogg` (30 CC0 SFX loops) | rubberduck (https://opengameart.org/content/100-cc0-metal-and-wood-sfx, /content/30-cc0-sfx-loops) | CC0 1.0 |
| `audio/ambience/birds.ogg` (Ambient Bird Sounds) | isaiah658 (https://opengameart.org/content/ambient-bird-sounds) | CC0 1.0 |
| `audio/animals/barking_01.ogg`, `barking_02.ogg` (80 CC0 creature SFX) | rubberduck (https://opengameart.org/content/80-cc0-creature-sfx) | CC0 1.0 |
| `audio/footsteps/*.ogg` (Fantozzi's Footsteps, sand and stone, left and right) | Fantozzi (https://opengameart.org/content/fantozzis-footsteps-grasssand-stone) | CC0 1.0 |
| `audio/ambience/crickets.mp3` (Crickets ambient noise, loopable) | Wolfgang_ (https://opengameart.org/content/crickets-ambient-noise-loopable) | CC0 1.0 |

The models in `models/furniture`, `models/appliances`, `models/decor`,
`models/plants`, `models/outdoor` and `models/special` are original, generated
for this project by the Blender scripts in `blender/scripts/` (sources in
`blender/`). They are listed in `models/asset_library.json` and
`docs/ASSET_CATALOG.md`.

The music box tune, paper and chime sounds are synthesised in code (`scripts/audio/procedural_audio.gd`). The recorded sounds above (doors, the car, button clicks, birdsong, pool water, the dog's barks, crickets, footsteps) are CC0 files in `audio/`.

The dog (`characters/dog.glb`) is original, made by `blender/scripts/build_dog.py`.

The paintings and posters in `art/*.png` are original images drawn in code
(`tools/generate_art.gd`) for this project.
