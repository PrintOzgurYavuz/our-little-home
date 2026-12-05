# The player's character

The player has a visible body. It is chosen when a home is created and can be changed in Settings. The roadmap is in `docs/YOL_HARITASI.md`.

## Look

- Two characters: **Woman** and **Man**. They are soft, simple figures that suit the cosy, low-poly house: a round head with dot eyes, rosy cheeks and a small mouth, rounded limbs, and block shoes.
  - Woman: long dark brown hair with face-framing locks, a dusty-rose jumper, an oatmeal skirt.
  - Man: short dark hair with a soft quiff, a sage-green jumper, beige trousers.
- About 1.72 m tall, so the eyes sit near the first-person camera (1.6 m).
- **Made in Blender** (since 5 Dec 2026) by `assets/blender/scripts/build_characters.py`, which builds, rigs, animates and exports both:
  ```
  blender -b --factory-startup -P assets/blender/scripts/build_characters.py -- <project folder>
  ```
  - Output: `assets/characters/woman.glb` and `man.glb`, plus the `.blend` files in `assets/blender/characters/` for editing by hand.
  - The body is a Skin-modifier figure, smoothed (Subdivision level 2); head, eyes, hair and skirt are separate parts joined into one mesh. Colours are material slots (skin, hair, top, bottom, shoes, eyes, cheeks).
  - An 18-bone skeleton (hips, spine, chest, neck, head, shoulders, arms, hands, legs, feet), with weights from the distance to each bone.

## Animation

Six animations made in Blender (24 fps): **Idle** (breathing, slight sway), **Walk**, **Run**, and **HoldIdle**, **HoldWalk**, **HoldRun** with both hands held in front of the chest.

- `Avatar` (`scripts/player/avatar.gd`) picks one by speed: standing, walking below 2.6 m/s, running above.
- **Playback follows speed:** one Walk cycle covers 1.4 m and one Run cycle 3.6 m. The animation speed is set so the feet cover the ground the body moves over (no sliding, and no fast run at walking speed).
- **Facing:** the body turns smoothly towards where the player moves (strafing left turns it left), not only where the mouse looks. While holding something it faces forward.
- Changes blend over 0.22 s.

## In the game

- `PlayerController` adds an `Avatar` child and calls `set_motion(speed, on_floor, direction)` every physics frame.
- **First person:** the body only casts a shadow, so it never blocks the view but its shadow is on the floor.
- **V** switches to a view from behind the right shoulder and back.
  - The camera is pulled in before walls (a physics ray), so it does not go through them indoors.
  - The interaction reach grows by the camera distance, so E reaches the same things as from the eyes. The player's own body is excluded from the ray.
  - Picking up a photo or a letter keeps this view: the character holds it in both hands in front of the chest (the Hold animations). In first person it is held before the eyes as before.
- **Choice:**
  - My Homes → Add a home → "Just for me" or "Shared with someone": "Who will you be in this home?" with two turning previews (`AvatarChooser`). The choice is saved when the home is created.
  - Settings has the same two cards. A change shows at once.
  - Stored as `"avatar": "female" | "male"` in `settings.json` (validated; unknown values are refused, other settings keep it). It is a choice of this device, not of each home.

## Ready for a partner in the same house

The same `Avatar` node is meant for the partner's character in a shared home:

- `get_network_state()` gives a small dictionary: kind, position (cm precision), yaw, speed, on_floor.
- `apply_network_state(state)` takes one. The first state places the avatar at once; later ones are smoothed (position and turn), so a few updates a second are enough. Broken values are ignored.
- Not built yet: sending these states between the two computers. The plan is Supabase Realtime (a WebSocket "broadcast" channel per home plus "presence" for who is inside), which Godot can reach with `WebSocketPeer`. See the roadmap for the feasibility note.

## Files

```
scripts/player/avatar.gd            Avatar: body, animation, network state
scripts/player/player_controller.gd avatar, V view, camera pulled in before walls
scripts/ui/avatar_chooser.gd        AvatarChooser: two cards with 3D previews
scripts/ui/homes_panel.gd           chooser when creating a home
scripts/ui/settings_panel.gd        chooser in Settings
scripts/autoload/save_manager.gd    "avatar" setting, get/set_avatar_kind, avatar_changed signal
tests/avatar_test.tscn              build, walk, network state, setting, player, choosers
tools/avatar_shot.tscn              both characters on a plain floor (front, face, walk, back)
tools/avatar_game_shot.tscn         the character in the house, first person, Settings
```

## Known limitations

- No other faces or clothes yet; only the two looks.
- The head does not follow the up-down look.
- Feet are not placed on stairs; on steps the body moves with the capsule like before.
