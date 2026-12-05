# Live togetherness: being home at the same time

Since 5 December 2026, two people who open the same shared home at the same time see each other in the house, and what one changes reaches the other within about a second.

## What it feels like

- **"Naz is home".** When the partner opens the home, a short line appears at the top of the screen. When they leave, it says "Naz left the home".
- **Their character in the house.** The partner walks, runs and turns as they really do, with their name above the head. When they carry a photo, their character holds it.
- **"Paused" in a menu.** When the partner opens the pause menu, goes back to the main menu, or sends nothing for 8 seconds, their character stays where it is and "Paused" appears under their name. It goes away as soon as they play again.
- **You cannot walk through each other.** The partner's character is solid (a capsule like the player's).
- **Changes arrive at once.** After one of you changes something (Home Studio, a memory, a letter) and it is synced, the other game fetches it right away. Before, this took up to 10–20 seconds.
- **The pause menu** shows a line under the sync status: "Together now: Naz is home", "Live: nobody else is home right now", or "Live: reconnecting".

## How it works

- **One private channel per home.** The game joins the Supabase Realtime channel `home:<home id>` with the user's access token (`private: true`).
  - Only members of that home may join, see who is there and send or receive messages. The server enforces this through the policies in `supabase/migrations/20261209000000_live_home_channel.sql` (function `live_home_topic_allowed`, policies on `realtime.messages`).
  - A different home, or no sign-in, is refused by the server (tested).
- **Presence** tells who is home. Each game is one key, so the same account on two computers shows as two people.
- **Broadcast** carries two kinds of message:
  - `move`: our character's state (`Avatar.get_network_state()` plus `paused` while the pause menu is open), about 8 times a second while it changes, and every 2 seconds while standing still. `bye` when we leave the house for the main menu (shown as Paused).
  - `changed`: sent after a sync that pushed a change of ours. The other game then calls `SyncManager.sync_now()`.
- **Nothing is stored through the channel.** The normal sync (`SyncManager`, every 10 seconds) stays the source of truth. The channel only makes things faster and shows the partner. If the channel is down, everything still syncs as before.
- **Lost connection:** retried after 2, 4, 8 … up to 30 seconds. A heartbeat every 25 seconds keeps the connection alive. The access token is refreshed every minute.

| File | What it does |
|---|---|
| `scripts/sync/live_channel.gd` | `LiveChannel`: the Realtime protocol (Phoenix 1.0.0 over a WebSocket): join, presence, broadcast, heartbeat, reconnect. |
| `scripts/sync/live_socket.gd` | `LiveSocket`: the WebSocket, replaceable by a fake in tests. |
| `scripts/sync/live_home.gd` | Autoload `LiveHome`: joins the open shared home's channel, sends our moves, shows the partner's character, notices and "changed" hints. |
| `scripts/backend/backend_client.gd` | `realtime_url()`. |

## Tests

- **`tests/live_home_test.tscn`** (no network): a fake Realtime server that behaves like Supabase's.
  - Joining and presence; broadcast to the other side only; a stranger refused without retrying.
  - A dropped connection comes back; heartbeat; leaving shows on the other side.
  - `LiveHome`: the partner's character appears where they are, with their name, walks smoothly, holds a photo; our moves are sent but not flooded; "changed" goes once and starts a sync on the other side; a paused, "bye" or quiet partner stays visible with "Paused" (and the label clears on return); the partner's body stops the player but not the interaction ray; a partner who leaves is removed with a notice.
- **`tools/live_together_probe.tscn`** against the real Supabase project with the two test accounts, each with its own WebSocket. Run on 5 Dec 2026: 14 of 14 passed.
  - Both join in about 0.4 s and see each other. A move arrives in about 80 ms.
  - A home the account is not in, and the public key alone, are refused.
- **`tools/live_two_windows.tscn`**: two real game windows, each with its own `APPDATA` folder (own saves, own sign-in), signed in to the two test accounts, in "Test home A".
  - One walks in the living room; the other sees their character walk and run there.
  - The walker changes the living room walls in the Home Studio: the other window shows the new walls 1–2 seconds later. Then the walls are put back.
  - Run three times on 5 Dec 2026 on this computer.

## How many people

- A shared home holds **at most five people**, the owner included (`SessionManager.MAX_HOME_MEMBERS`).
- The server enforces it: `supabase/migrations/20261210000000_home_member_limit.sql` adds the trigger `home_members_limit` on `home_members` (it locks the home row, so two people joining at once cannot both become the sixth), and `create_home_invitation` refuses a new code when the home is full. Each code still lets exactly one person in.
- Applied live on 5 Dec 2026. Checked in a rolled-back transaction with the limit set to 1: the owner went in, the same person again was fine, a second person was refused with "This home already has 1 people, the most a home can have." Afterwards the limit read 5 and nothing of the check was left.
- In the game every other person at home gets their own character; `live_home_test` has four others at home at once.

## Known limits

- **Not tested on two different computers yet** (two windows on one computer, through the real server). The network path is the same, so I expect it to work, but it has not been seen.
- **Collision is simple.** The partner's body is an `AnimatableBody3D` capsule on its own layer (`LiveHome.PARTNER_LAYER`); the player's capsule collides with it. The E ray and the Home Studio do not see it. Pushing is not possible: you stop at each other. Tested in the unit test, not yet in two real windows.
- **The first connection of a day** once failed with "MissingPartition" from Supabase. The game now retries that by itself, and it worked a few seconds later.
- **Once, a test window did not close at the end** (an `mbedtls` message, then it hung while signing out). It did not happen again in two more runs. I am not sure what caused it.
