"""Live check of the Supabase backend with two throw-away accounts.

Usage: python tools/live_backend_check.py <project_url> <publishable_key> <secrets_json>

secrets_json holds {"a": {"email", "password"}, "b": {...}}; it is created on
first run (random passwords) and must live outside the repository. Prints
PASS/FAIL lines and exits 1 on any failure. Never use a service-role key here.
"""
import json
import os
import secrets
import sys
import urllib.error
import urllib.request

BASE, KEY, SECRETS = sys.argv[1].rstrip("/"), sys.argv[2], sys.argv[3]
failures = []


def call(method, path, body=None, token=None, raw=None, content_type="application/json"):
    headers = {"apikey": KEY, "Content-Type": content_type}
    if token:
        headers["Authorization"] = "Bearer " + token
    data = raw if raw is not None else (json.dumps(body).encode() if body is not None else None)
    request = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            text = response.read()
            status = response.status
    except urllib.error.HTTPError as error:
        text, status = error.read(), error.code
    try:
        return status, json.loads(text) if text else None
    except ValueError:
        return status, text


def check(name, condition, detail=""):
    print(("PASS " if condition else "FAIL ") + name + ("" if condition else "  -> " + str(detail)[:300]))
    if not condition:
        failures.append(name)


def account(label, creds):
    status, data = call("POST", "/auth/v1/token?grant_type=password", creds)
    if status != 200:
        status, data = call("POST", "/auth/v1/signup", dict(creds, data={"display_name": "Test " + label.upper()}))
        check(f"signup {label}", status == 200 and data.get("access_token"), (status, data))
    return data.get("access_token"), data.get("user", {}).get("id")


def rpc(name, payload, token):
    return call("POST", "/rest/v1/rpc/" + name, payload, token)


if not os.path.exists(SECRETS):
    creds = {k: {"email": f"test-{k}@ourlittlehome.test", "password": secrets.token_urlsafe(18)} for k in "ab"}
    with open(SECRETS, "w") as handle:
        json.dump(creds, handle)
creds = json.load(open(SECRETS))
token_a, user_a = account("a", creds["a"])
token_b, user_b = account("b", creds["b"])
check("both accounts signed in", token_a and token_b)

# Homes and invitation.
status, home = rpc("get_my_home", {}, token_a)
if not home:
    status, home = rpc("create_home", {"p_name": "Test home A"}, token_a)
    check("A creates home", status == 200 and home.get("role") == "owner", (status, home))
home_id = home["home_id"]
status, home_b = rpc("get_my_home", {}, token_b)
if not home_b or home_b.get("home_id") != home_id:
    status, invite = rpc("create_home_invitation", {"p_home_id": home_id}, token_a)
    check("A creates invitation", status == 200 and len(invite.get("token", "")) == 64, (status, invite))
    status, bad = rpc("create_home_invitation", {"p_home_id": home_id}, token_b)
    check("B (not owner) cannot invite", status >= 400, (status, bad))
    status, joined = rpc("join_home_with_invitation", {"p_token": invite["token"]}, token_b)
    check("B joins with code", status == 200 and joined.get("home_id") == home_id, (status, joined))
    status, again = rpc("join_home_with_invitation", {"p_token": invite["token"]}, token_b)
    check("invitation is single-use", status >= 400, (status, again))

# Memories: create, pull, edit, stale edit -> conflict.
memory_id = "memory_" + secrets.token_hex(16)
status, put = rpc("put_memory", {"p_home_id": home_id, "p_record": {"id": memory_id, "title": "Beach day", "description": "sun", "placement": {"surface_id": "living.west", "position": [0, 1, 0]}}, "p_base_revision": 0}, token_a)
check("A uploads memory", status == 200 and not put["conflict"], (status, put))
rev1 = put["row"]["revision"]
status, changes = rpc("get_home_changes", {"p_home_id": home_id, "p_since": rev1 - 1}, token_b)
check("B pulls A's memory", status == 200 and any(m["id"] == memory_id for m in changes["memories"]), (status, changes))
status, edit = rpc("put_memory", {"p_home_id": home_id, "p_record": {"id": memory_id, "title": "Beach day!", "description": "sun and sea"}, "p_base_revision": rev1}, token_b)
check("B edits memory", status == 200 and not edit["conflict"] and edit["row"]["revision"] > rev1, (status, edit))
status, stale = rpc("put_memory", {"p_home_id": home_id, "p_record": {"id": memory_id, "title": "old"}, "p_base_revision": rev1}, token_a)
check("stale edit returns conflict, no write", status == 200 and stale["conflict"] and stale["row"]["title"] == "Beach day!", (status, stale))
status, deleted = rpc("delete_memory", {"p_home_id": home_id, "p_id": memory_id, "p_base_revision": edit["row"]["revision"]}, token_a)
check("delete leaves a tombstone", status == 200 and deleted["row"]["deleted_at"], (status, deleted))
status, changes = rpc("get_home_changes", {"p_home_id": home_id, "p_since": edit["row"]["revision"]}, token_b)
check("B pulls the delete", any(m["id"] == memory_id and m["deleted_at"] for m in changes["memories"]), changes)

# Letters: author-only text, anyone pins/deletes, per-person read.
letter_id = "letter_" + secrets.token_hex(16)
status, letter = rpc("put_letter", {"p_home_id": home_id, "p_record": {"id": letter_id, "title": "For you", "body": "Hello", "open_when_text": "Open on your birthday", "pin_spot": "fridge", "pin_slot": 0}, "p_base_revision": 0}, token_a)
check("A writes letter", status == 200 and letter["row"]["open_when_text"] == "Open on your birthday", (status, letter))
lrev = letter["row"]["revision"]
status, forbidden = rpc("put_letter", {"p_home_id": home_id, "p_record": {"id": letter_id, "title": "Changed", "body": "Changed"}, "p_base_revision": lrev}, token_b)
check("B cannot change A's letter text", status >= 400, (status, forbidden))
status, pinned = rpc("set_letter_pin", {"p_home_id": home_id, "p_id": letter_id, "p_pin_spot": "bedroom", "p_pin_slot": 1, "p_base_revision": lrev}, token_b)
check("B can move A's letter", status == 200 and pinned["row"]["pin_spot"] == "bedroom", (status, pinned))
status, read = rpc("mark_letter_read", {"p_home_id": home_id, "p_letter_id": letter_id}, token_b)
status_a, changes_a = rpc("get_home_changes", {"p_home_id": home_id, "p_since": 0}, token_a)
status_b, changes_b = rpc("get_home_changes", {"p_home_id": home_id, "p_since": 0}, token_b)
check("read state is per person", any(r["letter_id"] == letter_id for r in changes_b["reads"]) and not any(r["letter_id"] == letter_id for r in changes_a["reads"]), (changes_a.get("reads"), changes_b.get("reads")))
status, gone = rpc("delete_letter", {"p_home_id": home_id, "p_id": letter_id, "p_base_revision": pinned["row"]["revision"]}, token_b)
check("B can delete A's letter", status == 200 and gone["row"]["deleted_at"], (status, gone))

# Storage: members upload/read; others cannot.
photo_path = f"{home_id}/{memory_id}/{secrets.token_hex(16)}.png"
png = bytes.fromhex("89504e470d0a1a0a0000000d4948445200000001000000010806000000" "1f15c4890000000d49444154789c6360000002000154a24f5d0000000049454e44ae426082")
status, up = call("POST", "/storage/v1/object/home-media/" + photo_path, token=token_a, raw=png, content_type="image/png")
check("A uploads photo", status == 200, (status, up))
status, down = call("GET", "/storage/v1/object/authenticated/home-media/" + photo_path, token=token_b)
check("B downloads photo", status == 200 and isinstance(down, bytes) and down[:4] == png[:4], (status, str(down)[:100]))
status, anon = call("GET", "/storage/v1/object/authenticated/home-media/" + photo_path)
check("no account cannot download", status >= 400, status)

# Isolation: B's own second home is invisible to A.
status, other = rpc("create_home", {"p_name": "Test home B only"}, token_b)
other_id = other["home_id"]
status, peek = rpc("get_home_changes", {"p_home_id": other_id, "p_since": 0}, token_a)
check("A cannot read a home she is not in", status >= 400, (status, peek))
status, sneak = rpc("put_memory", {"p_home_id": other_id, "p_record": {"id": "memory_" + secrets.token_hex(16), "title": "x"}, "p_base_revision": 0}, token_a)
check("A cannot write into it", status >= 400, (status, sneak))
status, up2 = call("POST", f"/storage/v1/object/home-media/{other_id}/memory_{secrets.token_hex(16)}/{secrets.token_hex(16)}.png", token=token_a, raw=png, content_type="image/png")
check("A cannot upload into it", status >= 400, (status, up2))
status, direct = call("GET", f"/rest/v1/home_memories?home_id=eq.{other_id}&select=*", token=token_a)
check("direct table read of other home is empty", status == 200 and direct == [], (status, direct))
status, nowrite = call("POST", "/rest/v1/home_memories", {"home_id": home_id, "id": "memory_" + secrets.token_hex(16), "title": "x", "revision": 1}, token_a)
check("direct table insert is refused", status >= 400, (status, nowrite))
status, anon_rows = call("GET", f"/rest/v1/home_memories?select=*")
check("no account sees no rows", status >= 400 or anon_rows == [], (status, anon_rows))

print(f"\n{len(failures)} failure(s)")
sys.exit(1 if failures else 0)
