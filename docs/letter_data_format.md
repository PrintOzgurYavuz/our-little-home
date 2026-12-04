# Local letter data format

Letters are stored separately from photos and memories in
`user://letters/letters.json`. The file is outside the game installation and is
written through a temporary file with a backup for recovery. The category
catalog is data-driven from `content/letters/categories.json`; scenes and letter
records store category IDs rather than category-specific behavior.

Example record:

```json
{
  "schema_version": 1,
  "letters": [
    {
      "id": "letter_9b6f...",
      "title": "A note for later",
      "body": "Words to keep close.",
      "created_at": "2026-12-01T19:00:00",
      "updated_at": "2026-12-01T19:00:00",
      "category_id": "birthday",
      "sender_label": "Someone at home",
      "recipient_label": "Someone loved",
      "opening_condition": { "type": "birthday" },
      "opened": false,
      "opened_at": "",
      "author_id": "",
      "owner_id": "",
      "pin_spot": "fridge",
      "pin_slot": 2
    }
  ]
}
```

IDs are generated once and retained during edits. Titles and bodies are required.
Sender, recipient, author, owner, and opened timestamp are optional. `opened`
and `opened_at` record local read state. A category's `opening_condition`
may carry an `unlock_date` (`YYYY-MM-DD`, local date). The birthday category in
`content/letters/categories.json` uses `"unlock_date": "2026-12-16"`: before that
date a birthday letter shows only its folded front with "Sealed until 16
December · N days to go" and cannot be read (it can still be edited at the
writing desk). `SaveManager.is_letter_locked()` and
`days_until_letter_unlocks()` read the date from the category, so older records
without a date in their own `opening_condition` are covered too. Tests use
`SaveManager.letter_clock_override` to fake today's date.
Unknown and malformed records are skipped; malformed top-level data is left
untouched rather than replaced with an empty store.

`pin_spot` says where the letter hangs in the house: `""` (kept in the desk
drawer, the default for older records), `"fridge"` or `"corkboard"`. The
allowed spots and their capacity live in `SaveManager.LETTER_PIN_SPOTS`
(6 each). `pin_slot` is the grid position on that board, or `-1`. An unknown
spot or a damaged slot never drops the letter: an unknown spot falls back to
the drawer, and a duplicate or out-of-range slot is shown in the next free
slot. Pinning a letter to a full board is refused; the letter stays saved.

The category JSON includes a regular letter and the initial Open When labels.
Changing their display label or order does not require editing letter scenes.
Opening-condition types are data in the record; manual and birthday are the
current supported types.

## Future shared-home repository

Keep stable IDs and timestamps when mapping letters to a backend. The remote
model should include shared-home membership authorization, author and owner
identity, update conflict behavior, deletion/tombstone semantics, and offline
retry policy. A shared product should not use this one-device file as proof of
ownership or access control. Because two accounts may read a letter
independently, remote opened/read status should be stored per user (for example
in a letter-read receipt table), rather than treating this local boolean as a
shared global fact. The current implementation has no sign-in, networking, or
synchronization.
