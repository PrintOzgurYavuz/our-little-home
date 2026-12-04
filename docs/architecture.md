# Architecture

## Runtime flow

`project.godot` launches `scenes/main/main_menu.tscn` and applies the shared theme in `assets/themes/cozy_theme.tres`. `AppManager` owns scene transitions and pause state. Starting a game loads `scenes/main/game.tscn`, which composes the house, player, and overlays. Escape closes the topmost open overlay (birthday, account/settings, memory/letter UI, or interaction panel) before it pauses or resumes gameplay.

## Main components

- **AppManager** — application-level scene transitions, pause state, and mouse mode.
- **SaveManager** — validates and persists local memory, letter, and settings records; copies images into managed `user://` storage; resolves local media URIs; and retains a previous JSON copy for recovery. A malformed primary store is not silently replaced: valid backup data is loaded read-only while both files are preserved.
- **AudioManager** — creates Music, Ambience, and SFX buses below Master, applies persisted levels/mute state, provides looping-stream and throttled/limited-effect playback hooks, and leaves playback silent when no stream is provided.
- **BackendClient** — asynchronous `HTTPRequest` wrapper for Supabase Auth and PostgREST RPC, with shared JSON decoding, timeout/network handling, and auth headers.
- **SupabaseConfig** — optional development/production URL and public-key loader. It reads per-user configuration and environment-variable overrides; invalid/missing configuration leaves online services disabled.
- **SessionManager** — signup, password login, logout, refresh, optional restart restoration, and authenticated shared-home RPC calls. Passwords are transient. Access tokens stay in memory; remembered refresh tokens are stored in ordinary user data and are not OS-encrypted.
- **AccountPanel** — optional main-menu account/home workflow. Offline Play does not depend on authentication.
- **UIManager** — registers and coordinates pause, account, settings, memory, letter, birthday, and interaction interfaces.
- **SettingsPanel** — shared main/pause settings for mouse sensitivity and master/music/effects volume and mute, saved under `user://settings.json`.
- **PlayerController** — `CharacterBody3D` movement, mouse look, gravity, and jump; uses the saved sensitivity and updates it immediately when settings change.
- **InteractionController** — camera-child `RayCast3D` targeting, range and availability checks, E-key activation, and prompt/panel coordination. The ray sees the world and interactable collision layers, so solid walls occlude targets.
- **Interactable** — reusable `StaticBody3D` base with availability, display label, prompt, and an `interacted` signal. Specialized objects override `interact()` for their response without changing detection.
- **InteractionHUD** — contextual E prompt and a small information/test panel; it is owned by the player interaction component and adds no autoload.
- **MemoryRecord** — data-only memory schema with stable ID, text, abstract media reference, UTC timestamps, optional category, display order, and optional frame slot.
- **PhotoFrame** — reusable interactable frame that resolves its `frame_id` through SaveManager and opens the photo viewer.
- **MemoryUI** — in-game shelf/editor/viewer with native image selection and deletion confirmation; opened from the existing pause menu.
- **LetterRecord** — data-only letter schema with stable ID, text, timestamps, data-driven category ID, sender/recipient labels, opening condition, and local opened state.
- **LetterMailbox** — Library interactable that opens the category-grouped letter list.
- **LetterEnvelope** — reusable physical letter prop that can resolve a specific letter ID or open the mailbox when unassigned.
- **LetterUI** — grouped mailbox, letter editor with preview and confirmation-based deletion, and paper-style reader. Opened from the Library or pause menu.
- **BirthdayContent** — loads editable birthday copy and optional image/memory references from `content/birthday/experience.json`, with safe defaults for missing fields.
- **BirthdayEndingTrigger** — explicit Balcony E-key interactable; never activates from movement alone.
- **BirthdayEndingUI** — short warm presentation with optional saved-photo display, return-to-house, and main-menu controls. It temporarily stops player movement and restores it when dismissed.
- **Cozy theme** — project-wide colors, button normal/hover/pressed/focus states, and consistent input styling. Existing interface-specific paper and panel surfaces retain their local overrides.
- **RoomBlockout** — reusable architectural geometry builder parameterized by room type. The four room scenes are placed by `house.tscn`; shared palette materials live in `scripts/house/house_materials.gd`.
- **RoomFurnishings** — decorative, room-specific primitive furniture builder in `scripts/house/room_furnishings.gd`. Large furniture has simple static box collision; decorative props and wall art remain visual-only and contain no interaction logic.

The room builder uses static box colliders matching floor and wall meshes. Door and window openings are cut from wall panels and framed with trim. Wall runs extend half a wall thickness at their ends so perpendicular corner walls overlap cleanly; adjoining room walls are slightly offset toward their respective interiors to avoid coplanar faces. The living room, bedroom, and library have ceilings and warm point lights. The balcony uses a collision-backed railing instead of enclosing side walls. Room origins and aligned doorways in `house.tscn` connect the living room, bedroom, library, and balcony. Furniture remains mostly static and does not run per-frame scripts; memory photo textures use a small bounded cache.

## Adding an interactable

Create a scene with a `StaticBody3D` root using `res://scripts/interaction/interactable.gd` (or extend `Interactable` for a custom response), add a visible mesh and matching `CollisionShape3D`, then set `display_name` and `interaction_prompt`. Keep its collision layer intersecting the interaction ray's mask (layers 1 and 2). To open a small UI response, extend the base and call `show_info_panel()` or `show_test_panel()` on the `InteractionController` passed to `interact()`. Interaction logic remains independent of room builders; sample objects in the living room demonstrate the shared architecture only.

## Local photos and memories

Memory records are persisted to `user://memories/memories.json`; selected image files are copied to `user://memories/media/`. The versioned JSON schema and remote-repository migration notes are in [memory_data_format.md](memory_data_format.md). Stable frame slots in the living room and bedroom can each show one memory. The local store is device-local and is not shared with another account or device.

Letters are persisted separately to `user://letters/letters.json`. Their category catalog is data-driven from `content/letters/categories.json`; the current birthday category is manually readable and does not enforce a date. Letter schemas and future per-user read-state considerations are in [letter_data_format.md](letter_data_format.md). Local opened state is device-wide for now; a shared backend should track read receipts per account.

## Birthday ending

The final moment is activated intentionally at the Balcony lantern. Its text and optional image or local memory reference are configured in [content/birthday/experience.json](../content/birthday/experience.json), with format and fallback behavior documented in [birthday_content.md](birthday_content.md). The overlay can be dismissed back into exploration or sent to the main menu; Escape also dismisses it. No birthday date restrictions or backend calls are used.

## Audio and settings

The `AudioManager` autoload creates Music, Ambience, and SFX buses. The settings
panel stores mouse sensitivity, master/music/effects levels, and mute state in
`user://settings.json`. Audio playback is intentionally silent until a project
audio stream is supplied through the AudioManager playback methods; the project
currently contains no audio assets. Keep sound routing in AudioManager rather
than individual room or UI scripts.

## Optional Supabase identity and shared homes

The Supabase foundation is isolated from local content:

- Configuration comes from `user://supabase/config.json` or
  `OUR_LITTLE_HOME_SUPABASE_*` environment variables. Only a public anon or
  publishable key is accepted by the client; never include a service-role key.
- `BackendClient` owns HTTP transport and JSON/error handling.
- `SessionManager` owns authentication/session tokens and invokes the
  shared-home RPC functions. UI scripts never construct API requests.
- `AccountPanel` provides optional registration/login, home creation, one-time
  invitation creation/joining, and logout. Missing config or network does not
  block the local game.
- The SQL migration creates `profiles`, `homes`, `home_members`, and
  `home_invitations`. RLS scopes profiles to their account and homes/membership
  to members. Client writes to membership and invitation tables are revoked;
  SECURITY DEFINER RPCs validate owners and invitation codes.

The local `SaveManager` and local `MemoryRecord`/`LetterRecord` formats are not
changed by this backend foundation. No photo, memory, or letter data is sent
online. See [backend_contract.md](backend_contract.md) for project setup,
migration, RLS, session-storage limitations, and follow-on work.

## Release validation

Automated Godot scenes under `tests/` cover room structure, interaction,
memories, letters, birthday flow, settings persistence, backup recovery, and
backend configuration/offline behavior.
Headless scene startup is useful for static/runtime smoke checks but does not
replace a mouse-and-keyboard playthrough or platform-specific exported builds.
The current target operating systems are Windows and macOS; neither export
platform is certified until its export is built and tested on target hardware.

## Extension points

Keep gameplay-facing memory data independent of UI and rendering. A future remote repository should preserve stable IDs and map the existing abstract media reference to authorized storage objects; define conflict, offline, and delete behavior before synchronization. The planned backend responsibilities and constraints are in [backend_contract.md](backend_contract.md).
