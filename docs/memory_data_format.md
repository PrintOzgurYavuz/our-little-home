# Local memory data format

The local memory store is `user://memories/memories.json`; image files are copied to `user://memories/media/`. This keeps user content outside the game's installation directory. The store is written through a temporary file with a backup used for recovery if a write is interrupted.

Example:

```json
{
  "schema_version": 1,
  "memories": [
    {
      "id": "memory_9b6f...",
      "title": "Summer afternoon",
      "description": "A few words remembered.",
      "image_ref": "local://memory_9b6f....jpg",
      "created_at": "2026-12-01T19:00:00",
      "updated_at": "2026-12-01T19:00:00",
      "category": "Family",
      "display_order": 0,
      "frame_id": "",
      "placement": {
        "surface_id": "living_room.north_wall.0",
        "position": [0.0, 0.4, 0.045],
        "rotation": [0.0, 0.0, 0.0],
        "scale": [1.0, 1.0, 1.0]
      }
    }
  ]
}
```

`id` is generated once and remains stable through edits. Timestamps are UTC ISO-style strings. `category`, `description`, `image_ref`, and `frame_id` may be empty; the title is required. `display_order` controls local shelf ordering. `image_ref` is an abstract URI rather than a device path; this client currently resolves `local://` references only. Replacing a photo writes a new uniquely named media file before updating metadata, then removes the old file after a successful save.

`placement` is optional so records written before free wall placement remain valid. When present, it stores a stable `surface_id` plus position, rotation, and optional scale in that surface's local coordinate space. `frame_id` and `placement` are mutually exclusive. Moving a photo changes only metadata; it never duplicates or deletes the associated image. The game validates wall bounds and overlap, and clears an obsolete/invalid placement while retaining the memory if its surface no longer exists.

Photo frames are reusable `PhotoFrame` interactables with stable `frame_id` values. At most one memory can occupy a frame. A memory may remain on the shelf without a frame, and an empty frame remains usable. Frames resolve their assigned record from `SaveManager` and refresh when local data changes.

## Future remote repository

The memory fields and stable ID are independent of UI and scenes. To add Supabase, introduce a repository/service that maps the same record fields to a remote row, extend media reference resolution to a remote storage object key or URL, and define ownership/home authorization, conflict handling, offline queueing, deletion/tombstone behavior, and image upload/download error states. Replace or adapt the persistence calls behind `SaveManager`; do not treat this local store as shared across devices. The current implementation has no sign-in, networking, or cloud synchronization.
