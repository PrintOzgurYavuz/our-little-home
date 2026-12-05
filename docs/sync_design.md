# Shared-home content sync --- design

Status: **implemented (core), live-tested** (4 December 2026). See "Implementation notes" at the end for where the code differs from the first draft. Target: **before
the birthday (16 December 2026)**. The owner fills the home with photos and
letters before the birthday and gives it to his partner with sync working.
(An earlier note that the birthday build stays offline was not the owner's
decision and is withdrawn.) Offline play still works; sync never blocks it.

Builds on the existing foundation in `backend_contract.md` (Auth, `homes`,
`home_members`, invitations, RLS). Owner decisions of 4 December 2026 are
marked **(decided)**.

## 1. Goals and non-goals

Goals:

-   Two partners, each with an account, see and edit the same photos,
    memories and letters in a shared home, on different PCs.
-   Local-first: the game always reads and writes the local store; sync
    runs in the background. No network wait in gameplay. Offline edits
    are queued and sent later.
-   No data loss: a conflict never silently drops a text the user wrote.
-   The existing device home (current `user://memories`, `user://letters`)
    is never uploaded, moved or deleted automatically.

Non-goals (first version):

-   Live presence (seeing the partner walk around), chat, realtime
    multiplayer.
-   Syncing settings (audio, mouse) --- these stay per device.
-   More than one shared home in the UI (the database already allows it).
-   Web or mobile clients.

## 2. Homes on the device

Today there is one local store per device. Sync needs one store per home.

```
user://memories/, user://letters/      device home (unchanged, never synced)
user://homes/<home_uuid>/memories.json shared home store (same format)
user://homes/<home_uuid>/media/        downloaded + locally added images
user://homes/<home_uuid>/letters.json
user://homes/<home_uuid>/sync_state.json   last_revision, user_id
user://homes/<home_uuid>/outbox.json       pending operations
user://homes/<home_uuid>/conflicts/        losing local versions, kept
```

`SaveManager` gets `set_active_home(home_key)` (`""` = device home). All
existing APIs keep working against the active home; scenes do not change.
Entering a home from **My Homes** selects it before the house loads.

**Bring the device home online (decided):** when the owner creates the
online home, the photos and letters already on this PC are copied into it
and uploaded (records keep their IDs). The device-home files stay on disk
as a backup; nothing is deleted.

## 3. Server data model

New migration `2026xxxx_shared_content.sql`. All tables have RLS on, no
direct client writes; reads require `is_home_member(home_id)`; writes go
through `SECURITY DEFINER` RPCs with a fixed empty `search_path`.

Global change counter: `create sequence public.home_change_seq;`. Every
write sets `revision = nextval('home_change_seq')`. Revisions, not client
clocks, order changes (client clocks may be wrong).

`home_memories`

| column | type | notes |
|---|---|---|
| home_id | uuid fk homes | part of PK |
| id | text | client ID `memory_<32 hex>`, part of PK |
| title, description, category | text | length checks (title 1--120, description ≤ 4000) |
| display_order | int | |
| frame_id | text | |
| placement | jsonb | same shape as local; validated server-side for shape only |
| media_path | text | Storage key or null |
| created_by, updated_by | uuid fk auth.users, `on delete set null` | |
| created_at, updated_at | timestamptz default now() | server time |
| revision | bigint not null | |
| deleted_at | timestamptz | tombstone; row kept |

`home_letters`: same pattern with `title`, `body` (≤ 20000), `category_id`,
`sender_label`, `recipient_label`, `recipient_user_id` (nullable),
`opening_condition` jsonb, `unlock_at` date (copied from the category when
written), `pin_spot`, `pin_slot`, `author_id`.

`home_letter_reads`: `(letter_home_id, letter_id, user_id)` PK,
`opened_at`. Read state is per person (the local `opened` boolean becomes
"opened by me").

Indexes: `(home_id, revision)` on both content tables.

## 4. RPCs

-   `get_home_changes(p_home_id uuid, p_since bigint, p_limit int)` →
    memories, letters and my read receipts with `revision > p_since`,
    tombstones included, plus `max_revision`. Paged (limit 200).
-   `put_memory(p_home_id, p_record jsonb, p_base_revision bigint)` and
    `put_letter(...)`: insert if absent; update only if the current
    revision equals `p_base_revision`, otherwise return
    `{conflict: true, server: row}` without writing. Returns the new row.
-   `delete_memory / delete_letter(p_home_id, p_id, p_base_revision)`:
    sets `deleted_at`, clears text fields, bumps revision. Same conflict
    rule. Also removes the Storage object (via a trigger/queue or a later
    cleanup job; see 6).
-   `mark_letter_read(p_home_id, p_letter_id)`: upsert own receipt.

Repeating a `put` after a lost response is safe: the client compares the
returned row with its pending operation (same content → treat as done).

## 5. Permissions

-   Any member may create, edit, place and delete memories.
-   **Letters (decided):** only the author changes the title and text.
    Both members can open, move (pin/unpin) and delete a letter.
-   **When to open (decided):** no date seal and no server-side hiding.
    The author writes a free sentence on the envelope, for example
    "Open on your birthday" or "Open when you feel sad"
    (`open_when_text`, ≤ 120 characters). The reader can open it at any
    time; the sentence is a wish, not a lock. The current date lock on the
    birthday category is removed when this lands.
-   A member who leaves a home keeps nothing on the server; the content
    stays with the home. Their local copy is left on their device (with a
    note in the UI). Owner removal of members is still not built.

## 6. Photos (Supabase Storage)

-   Private bucket `home-media`. Key:
    `<home_id>/<memory_id>/<media_uuid>.<jpg|png|webp>`. A replaced photo
    gets a new key, so caches never serve a stale image.
-   Storage RLS on `storage.objects`: select/insert allowed when
    `bucket_id = 'home-media'` and the first path segment is a home the
    caller is a member of; no update; delete only by the RPC path.
-   Before upload the client downscales to at most 2048 px on the long
    side and saves JPEG quality 85 (PNG kept if it has transparency).
    Bucket limit 10 MB, allowed MIME types image/jpeg, image/png,
    image/webp.
-   Order: upload the file first, then `put_memory` with `media_path`. If
    the upload fails, the operation stays in the outbox. A file uploaded
    whose record was never written (connection lost in between) is left
    over; v1 lets the client remove its own leftover on the next try, a
    server cleanup job comes later (decided: not needed for the
    birthday).
-   Download: signed URL (1 hour) or authenticated GET, stored as
    `user://homes/<id>/media/<media_uuid>.<ext>`; local `image_ref`
    becomes `local://` again, plus a `remote_media` field with the key.
    Missing image → the existing placeholder frame, retried next sync.

## 7. Client sync engine

New code in `scripts/sync/` (no HTTP in scenes, as `backend_contract.md`
requires):

-   `SyncManager` (autoload): state machine `off / idle / syncing /
    offline / error`, signal `sync_status_changed`. Runs only when a
    shared home is active and the session is valid.
-   `RemoteContentRepository`: RPC and DTO mapping (record ↔ row).
-   `MediaRepository`: resize, upload, download.
-   `Outbox`: ordered list of `{op_id, kind, entity, id, base_revision,
    fields, media_local_ref, attempts, last_error}`, saved with the same
    temp-file + backup writer as the stores.
-   `SaveManager` emits `record_changed(entity, id, change)` after each
    successful local write; `SyncManager` turns it into an outbox entry
    (coalescing several edits of one record into one operation).

Cycle (on entering the home, every 60 s, 3 s after a local change, and
on leaving the house):

1.  Push: send outbox entries in order; on success store the new
    revision in the local record (`remote_revision`) and drop the entry.
    Network error → stop, back off (5 s, 15 s, 60 s, 5 min).
2.  Pull: `get_home_changes(since = last_revision)`, apply each row to
    the local store unless the record has a pending outbox entry (then
    the push step handles the conflict), download new media, save
    `last_revision`.
3.  Emit `memories_changed` / `letters_changed` so walls and boards
    refresh as they do today.

The HUD shows a small status (synced / syncing / offline / N waiting) in
the pause menu and My Homes card only, not during play.

## 8. Conflicts

Two people rarely edit the same photo at the same moment, but offline
edits make it possible.

-   Field groups: **content** (title, description, category, media),
    **place** (frame_id, placement, display_order), **pin** (pin_spot,
    pin_slot). On conflict the client re-reads the server row and merges
    per group: a group changed only on one side takes that side.
-   Same group changed on both sides: the server version wins on screen;
    the local version is written to `conflicts/<id>_<time>.json` and the
    record shows a small "edited on both devices" mark in the memory
    viewer with "Keep mine" / "Keep theirs". Nothing is dropped.
-   Edit vs delete: the edit wins (the record is restored) --- deleting a
    memory someone just wrote is the worse loss.
-   Placement overlap (both placed a photo at the same wall spot): no
    data change; the newer one is shown on the shelf until moved. This
    reuses `reconcile_missing_photo_surfaces`-style display logic.
-   Board full (7th letter on the fridge from two devices): the later pin
    falls back to the drawer locally and is pushed as such.

## 9. Security notes

-   Refresh token storage: done (4 Dec 2026) with Windows DPAPI via
    PowerShell and the macOS Keychain via `security`; see
    `scripts/backend/secure_store.gd`.
-   No `service_role` key in the client; the cleanup job runs server-side.
-   Server-side length limits and shape checks on every RPC; the client is
    not trusted.
-   Rate limit: Supabase default plus a cap in `put_*` (for example 600
    writes per user per hour) to stop a broken client from looping.

## 10. Testing

-   Unit (headless, no network): `BackendClient` gets a fake transport;
    tests for DTO mapping, outbox coalescing and persistence, merge rules,
    pull with tombstones, media path validation.
-   Integration: local Supabase in Docker (`npx supabase start`), two
    throw-away accounts: A writes, B pulls; offline edits on both then
    reconnect; sealed letter body hidden from B before `unlock_at`; B
    cannot read another home's rows or Storage objects via direct REST;
    deleted memory removes for both.
-   Manual: two PCs (or two user-data folders on one PC) with screenshots.

## 11. Phases

| # | Phase | Contents | Rough size |
|---|---|---|---|
| 0 | Local Supabase | Docker stack, apply existing migration, live auth/invite/RLS tests | 1 day |
| 1 | Per-home stores | `SaveManager.set_active_home`, store folders, My Homes enters the right home, tests | 1--2 days |
| 2 | Schema + RPCs | migration, RLS, Storage policies, SQL tests | 2 days |
| 3 | Sync engine (text) | outbox, push/pull, memories and letters without photos, read receipts | 3 days |
| 4 | Photos | resize, upload, download, placeholders | 2 days |
| 5 | Conflicts UI + status | merge, conflict files, "keep mine/theirs", status display | 2 days |
| 6 | Hardening | secure token storage, orphan cleanup, rate limits, two-PC test | 2--3 days |

All phases are wanted before 16 December 2026 (12 days from this note);
phase 6 hardening beyond secure token storage may slip after it.

## Implementation notes (4 December 2026)

-   **No outbox file.** `scripts/sync/sync_manager.gd` (autoload
    `SyncManager`) keeps `user://homes/<id>/sync_state.json` with, per
    record, the server revision and a hash of the content it last sent or
    received (plus the photo's storage key). A record whose hash differs,
    a record that is new, or a known record that is gone locally is sent
    on the next sync. Offline edits therefore need no separate queue, and
    several edits of one record collapse into one write.
-   **Conflicts:** pull first, then push. If both sides changed a record,
    the local version is sent with the server's revision (last to sync
    wins) and the other version is saved to `conflicts/`. Edit beats
    delete in both directions. A "keep mine / keep theirs" screen is not
    built yet.
-   **Letters:** `open_when_text` replaces the date seal (the birthday
    category no longer has `unlock_date`). Someone else's letter is
    read-only in the writing desk; the sync sends only its pin.
-   **Photos:** resized to 2048 px max, JPEG 85 % (PNG if transparent),
    uploaded before the record. Failed downloads are retried every sync
    (`missing_media`).
-   **Homes:** `SaveManager.set_active_home(id)` switches all stores;
    creating a home copies the device home's photos and letters into it
    (`copy_device_home_into`); entering it from My Homes starts the sync
    (every 30 s and 2 s after a local change).
-   **Tests:** `tools/live_backend_check.py` (28 server checks) and
    `tools/live_sync_probe.tscn` (19 end-to-end checks with two accounts,
    a wiped folder standing in for the second computer). Both need the
    real project and the throw-away accounts, so they are not in the
    normal headless suite.
-   **Status in game:** the pause menu shows the sync state, the number
    of waiting changes and a "Sync now" button in a shared home.
-   **Not done yet:** conflict screen, leaving or removing members,
    server cleanup of unused photos, a test on a real Mac.

## Choices: Furnish, Decorate and object materials (5 December 2026)

-   **Server:** `supabase/migrations/20261207000000_home_choices.sql` adds the table `home_choices`. It only adds; no existing table or function changes.
    -   One row per choice: `(home_id, store, key) → value jsonb`.
        -   `store` is `furniture`, `finishes` or `materials`.
        -   `key` is a place, room or object id.
        -   `value` is null for "back to the original".
    -   Rows are never deleted, so going back to the original also reaches the partner.
    -   Revisions come from the same `home_change_seq`.
    -   Members can read the rows. Writes go only through `put_home_choices(p_home_id, p_changes)`, which takes up to 300 changes and checks the store, key, type and a 4 KB limit.
    -   Reads go through `get_home_choices(p_home_id, p_since, p_limit)`, which is paged.
-   **Client:** `SyncManager._pull_choices` and `_push_choices` run after the memories and letters pull and push. `sync_state.json` keeps `choices` (`"store/key" → {rev, hash}`) and `choice_revision`.
    -   **Per key:** if this computer has no unsent change, the server's value is taken. Otherwise this computer's value is kept and sent: last to sync wins, as for memories.
    -   **Signals:** `SaveManager.apply_remote_choices(store, changes)` writes each store once and sends the usual signals. The house refurnishes and repaints at once.
    -   **Unknown ids:** model, finish or material ids this game does not know are kept, as in local saves.
    -   **Waiting count:** the pause menu's "waiting" count includes unsent choices.
    -   **Older server:** if the server does not have the two functions yet (404 / PGRST202), choice sync switches itself off for the session. Memories and letters keep syncing.
-   **Tests:** `tests/choice_sync_test.tscn` runs against a fake server in the test. It covers sending, receiving, a clash, back-to-original, a malformed row, paging, a server without the functions, and a network error.
-   **Live:** the migration was applied to the project on 5 December 2026. `tools/live_sync_probe.tscn` now also checks choices between the two test accounts: sent, received, changed by the other account, back to original after a fresh download. All 33 checks passed.
-   `supabase/apply_in_sql_editor.sql` is the first-setup script and still holds only the first two migrations. Apply the later migrations in order after it.
