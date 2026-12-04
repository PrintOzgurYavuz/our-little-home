# Supabase backend foundation

This document covers accounts, shared homes and invitations. Since
4 December 2026 photos, memories and letters of a shared home are synced
(second migration `20261204000000_shared_content_sync.sql`); see
[`sync_design.md`](sync_design.md). Settings stay per device; there is no
realtime presence.

## Supabase project setup

1. Create a Supabase project and keep its project URL and **anon/publishable
   client key**. Never put a `service_role`, secret, or database password in
   this game.
2. Apply
   [`20261202000000_shared_home_foundation.sql`](../supabase/migrations/20261202000000_shared_home_foundation.sql)
   using the Supabase CLI migration workflow or the SQL editor. Apply it once
   to the intended project before enabling online access.
3. Configure Supabase Auth email confirmation and the allowed redirect URLs for
   the eventual release. Signup may require email confirmation; the UI then
   asks the player to confirm and sign in.
4. Create `user://supabase/config.json` using
   [`supabase.example.json`](../config/supabase.example.json) as the shape:

   ```json
   {
     "active_environment": "development",
     "environments": {
       "development": {
         "project_url": "https://YOUR-DEV-PROJECT.supabase.co",
         "anon_key": "YOUR-DEV-ANON-OR-PUBLISHABLE-KEY"
       },
       "production": {
         "project_url": "",
         "anon_key": ""
       }
     }
   }
   ```

   This is stored in Godot's per-user application data, not in `res://` game
   content. The file is optional; blank/missing configuration keeps the game
   offline. It contains only public client configuration, not a server secret.
5. Environment variables override the selected environment's values:
   `OUR_LITTLE_HOME_SUPABASE_ENV` (`development` or `production`),
   `OUR_LITTLE_HOME_SUPABASE_DEVELOPMENT_URL`,
   `OUR_LITTLE_HOME_SUPABASE_DEVELOPMENT_ANON_KEY`,
   `OUR_LITTLE_HOME_SUPABASE_PRODUCTION_URL`, and
   `OUR_LITTLE_HOME_SUPABASE_PRODUCTION_ANON_KEY`. HTTPS is required except
   for localhost HTTP development URLs.

Do not include real project values in source control, screenshots, support
logs, or issue reports. An anon/publishable key is intended for clients, but it
does not replace RLS. A service-role key bypasses RLS and must never be shipped.

## Client architecture and authentication

- `SupabaseConfig` reads optional per-user configuration and validates its
  environment and URL.
- `BackendClient` owns `HTTPRequest` creation, JSON encoding/decoding,
  timeouts, HTTP error messages, and the `apikey`/bearer headers. Requests are
  asynchronous and run independently of UI scripts.
- `SessionManager` owns signup, password login, logout, refresh, session
  restoration, and authenticated RPC calls. It does not expose passwords or
  tokens to scene scripts.
- `AccountPanel` is an optional main-menu interface. It shows account state,
  registration/login, home creation/invitation/joining, logout, and an
  explicit continue-offline/close path. The Play button remains available
  without login.

Passwords are sent over HTTPS to Supabase Auth and are never saved or logged by
the game. The access token stays in memory. **Keep me signed in** (on by
default) saves the refresh token through `SecureStore`: on Windows it is
encrypted with DPAPI for the current Windows user (PowerShell's
`ProtectedData`, secret passed by environment variable, never on the command
line); on macOS it goes to the login Keychain (not tested on a Mac yet). The
session file (version 2) holds only the encrypted value plus user id/email.
On other systems the option is disabled and nothing is saved. Older
plain version-1 files are still read once and rewritten encrypted. Logout
attempts server revocation and removes the local copy; if local removal
fails, the UI reports that explicitly. If offline, it also warns that remote
revocation could not be confirmed.

Expired access tokens are refreshed before authenticated RPCs and retried once
after an HTTP 401. Invalid refresh credentials sign the account out locally.
Network errors leave local gameplay available and preserve a remembered
refresh token for a later attempt. No token, password, or request body is
written to logs.

## Database schema

The migration creates:

- `profiles`: one row per `auth.users` account, display name, timestamps. An
  auth-user trigger creates the profile. Users can read their own profile and
  change only `display_name`.
- `homes`: name, creator, timestamps. Client writes are revoked; creation is
  performed through a transaction-like database function that also creates
  the owner membership.
- `home_members`: unique `(home_id, user_id)` membership with `owner` or
  `member` role and join timestamp. Both roles can read membership for their
  home; client-side insert, update, and delete privileges are revoked. A
  partial unique index allows at most one owner per home.
- `home_invitations`: token hash, creator, expiry, revocation/use timestamps
  and joining user. RLS is enabled and no direct client grants/policies are
  provided.

Indexes cover creator lookup, membership by user/home/role, and invitation
home/expiry lookup. Foreign keys constrain accounts and home membership.

## Row Level Security and permissions

RLS is enabled on all four tables. Profile policies restrict reads and updates
to `auth.uid()`. Home reads and membership reads require membership, using a
narrow `SECURITY DEFINER` membership predicate with a fixed empty
`search_path` to avoid recursive membership-table policies. Homes are not
enumerable to unauthenticated or unrelated accounts.

The client has no direct write grants on homes, memberships, or invitations.
The only membership-creation route is the validated invitation RPC. Home
creation inserts its creator as owner in the same function. The invitation
creation and revoke functions verify that the caller is an owner. Join assigns
the non-privileged `member` role. No client RPC can change a member's role or
promote a caller to owner. The unique constraint makes duplicate membership
impossible.

The UI currently exposes one shared home (the earliest membership) at a time;
the database permits multiple homes. Multi-home selection and owner
administration (member removal/ownership transfer) are not implemented.

## Invitation flow

1. An authenticated user creates a home through `create_home`; the database
   assigns that user the `owner` role.
2. Only an owner can call `create_home_invitation`. The function generates a
   cryptographically random 256-bit hex token, stores only its SHA-256 digest,
   and returns the raw token once. The default expiry is seven days; the
   database caps it at 30 days.
3. The first client displays/copies the token for private transfer. The code
   is not stored locally by the game. The owner can revoke the most recently
   created code during that app session.
4. The second account signs in and calls `join_home_with_invitation`. The
   database locks and validates the token, rejects expired/revoked/used codes,
   adds that user as `member`, and marks the invitation used. Codes are
   single-use.

Internal home and invitation UUIDs are identifiers, not credentials. The
invitation token is the only join credential. Never implement a client-side
direct membership insert or an endpoint that lists public homes.

## Existing local content and future repository seam

`SaveManager` remains the only owner of local memory/photo and letter
persistence. This task neither migrates nor deletes records. `MemoryRecord`
and `LetterRecord` remain independent of API payloads. Future content-sync
work should add repositories that map these stable local records to
versioned remote DTOs and preserve abstract media references; it must not put
HTTP calls into room, frame, mailbox, or editor scripts. Photo uploads,
shared memory/letter writes, per-user letter receipts, offline queueing,
conflict resolution, Supabase Storage policies, and synchronization are all
out of scope here. The planned design for that work is in
[`sync_design.md`](sync_design.md).

## Validation boundaries and security limitations

Local tests can verify offline behavior, configuration validation, scene flow,
and static database policy structure. They cannot prove deployed RLS behavior.
No live registration/login, session refresh, invitation or cross-account
isolation test is valid until a real project URL/public key is configured and
the migration is applied. Test with two disposable accounts and attempt direct
REST access to another home before release.

The client uses a public key and RLS; it is not trusted to authorize data.
Persistent refresh tokens are not OS-encrypted in this implementation. Email
confirmation configuration, production redirect allowlists, account deletion,
privacy/retention policy, secure platform credential storage, multi-home UX,
and remote content synchronization still require setup or implementation.
