# Birthday ending content

Edit `content/birthday/experience.json` to change the title, subtitle, main
message, optional image, optional saved-memory reference, and final dedication.
The birthday experience loads this file when the Balcony lantern is activated.
Missing or blank required title/message values use safe generic fallback copy;
subtitle and dedication are hidden when empty.

```json
{
  "schema_version": 1,
  "title": "A Birthday Just for You",
  "subtitle": "A little moment, kept warm and close.",
  "main_message": "May this home always remind you how deeply you are loved.",
  "image_path": "",
  "memory_id": "",
  "dedication": "With all my love, today and always."
}
```

`image_path` may point to a texture within `res://content/birthday/` or an image
in `user://`. If the file is absent or unreadable, the ending still displays
the message and a gentle placeholder. Alternatively, set `memory_id` to an
existing local memory ID to show the photo stored by the memory system. Leave
both image fields empty for a text-only ending. The values are content only;
they do not require authentication or a backend.

The birthday gift on the kitchen dining table is an explicit E-key interactable. It can be
activated again after the ending closes; duplicate opens while the ending is
already active are ignored. Pressing Escape dismisses the ending, and the
ending also provides buttons to return to the house or main menu.
