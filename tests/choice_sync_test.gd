extends Node
## Checks the sync of Furnish, Decorate and object-material choices against a
## fake server kept in this test (same answers as put_home_choices and
## get_home_choices in supabase/migrations/20261207000000_home_choices.sql).
## The three stores point to files under user://cache/choice_sync_test/ and
## are put back afterwards; no real choice and no network is touched.

const TEST_DIR: String = "user://cache/choice_sync_test"
const HOME_ID: String = "00000000-0000-4000-8000-00000000c0de"

var _failures: Array[String] = []
var _rows: Dictionary = {}
var _revision: int = 100
var _calls: Array[String] = []
var _fail_next: String = ""


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting choice sync tests.")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR.path_join(file_name)))
	var saved_files: Array[String] = [SaveManager._furniture_file, SaveManager._decor_file, SaveManager._object_materials_file]
	SaveManager._furniture_file = TEST_DIR.path_join("furniture_choices.json")
	SaveManager._decor_file = TEST_DIR.path_join("decor.json")
	SaveManager._object_materials_file = TEST_DIR.path_join("object_materials.json")
	SaveManager._load_furniture_choices()
	SaveManager._load_room_finishes()
	SaveManager._load_object_materials()

	var assets: Array = SaveManager.ASSET_CATALOG.all_ids()
	var asset_a: String = str(assets[0])
	var asset_b: String = str(assets[1])
	SaveManager.FINISH_LIBRARY.ensure_loaded()
	var wall: String = str(SaveManager.FINISH_LIBRARY.walls()[0]["id"])
	var floor_id: String = str(SaveManager.FINISH_LIBRARY.floors()[0]["id"])
	SaveManager.MATERIAL_LIBRARY.ensure_loaded()
	var material: String = str(SaveManager.MATERIAL_LIBRARY.all_materials()[0]["id"])

	var automatic_before: bool = SyncManager.automatic
	SyncManager.automatic = false
	SyncManager.choice_rpc_override = _fake_rpc
	SyncManager._home_id = HOME_ID
	SyncManager._state = {"memories": {}, "letters": {}, "reads": {}, "missing_media": {}, "choices": {}, "last_revision": 0, "choice_revision": 0}
	SyncManager.choices_unavailable = false

	# 1. Local choices are sent.
	_check(SaveManager.set_furniture_choice("sofa", asset_a) == "", "Setting a furniture choice should work.")
	_check(SaveManager.set_room_finish("living", wall, floor_id) == "", "Setting a room finish should work.")
	_check(SaveManager.set_object_materials("sofa:" + asset_a, asset_a, {"body": material}) == "", "Setting object materials should work.")
	_check(SyncManager._dirty_choices().size() == 3, "Three local choices should wait to be sent.")
	_check(await SyncManager._push_choices(HOME_ID) == "", "Pushing choices should work.")
	_check(_rows.has("furniture/sofa") and _rows["furniture/sofa"]["value"] == asset_a, "The sofa choice should reach the server.")
	_check(_rows.has("finishes/living") and (_rows["finishes/living"]["value"] as Dictionary)["wall"] == wall, "The room finish should reach the server.")
	_check(_rows.has("materials/sofa:" + asset_a), "The object materials should reach the server.")
	_check(SyncManager._dirty_choices().is_empty(), "Nothing should wait after a push.")

	# 2. Pulling our own rows changes nothing.
	_check(await SyncManager._pull_choices(HOME_ID) == "", "Pulling should work.")
	_check(SaveManager.get_furniture_choice("sofa") == asset_a, "Our own rows should not change our choices.")
	_check(SyncManager._dirty_choices().is_empty(), "Nothing should wait after pulling our own rows.")

	# 3. The partner changes things; they arrive here.
	_server_put("furniture", "sofa", asset_b)
	_server_put("furniture", "armchair_left", asset_a)
	_server_put("finishes", "living", null)
	_server_put("materials", "sofa:" + asset_a, null)
	var furniture_signals: Array[String] = []
	var on_furniture: Callable = func(place_id: String) -> void: furniture_signals.append(place_id)
	SaveManager.furniture_choices_changed.connect(on_furniture)
	_check(await SyncManager._pull_choices(HOME_ID) == "", "Pulling the partner's changes should work.")
	SaveManager.furniture_choices_changed.disconnect(on_furniture)
	_check(SaveManager.get_furniture_choice("sofa") == asset_b, "The partner's sofa should arrive.")
	_check(SaveManager.get_furniture_choice("armchair_left") == asset_a, "A new place chosen by the partner should arrive.")
	_check(SaveManager.get_room_finish("living")["wall"] == "", "The partner putting the room back to original should arrive.")
	_check(SaveManager.get_object_materials("sofa:" + asset_a).is_empty(), "The partner clearing materials should arrive.")
	_check(furniture_signals.has("sofa") and furniture_signals.has("armchair_left"), "The house should be told which places changed.")
	_check(SyncManager._dirty_choices().is_empty(), "Received changes should not be sent back.")

	# 4. Both changed the same place: the partner's confirmed change wins and
	# ours is kept only as a conflict copy (never overwrite a confirmed change).
	_check(SaveManager.set_furniture_choice("sofa", asset_a) == "", "Changing the sofa again should work.")
	_server_put("furniture", "sofa", asset_b)
	_server_put("furniture", "armchair_left", asset_b)
	_check(await SyncManager._pull_choices(HOME_ID) == "", "Pulling during a local change should work.")
	_check(SaveManager.get_furniture_choice("sofa") == asset_b, "The partner's confirmed change should win.")
	_check(SaveManager.get_furniture_choice("armchair_left") == asset_b, "Other places should still update.")
	_check(SyncManager._dirty_choices().is_empty(), "Nothing of ours should wait to overwrite it.")
	_check(await SyncManager._push_choices(HOME_ID) == "", "Pushing after a clash should work.")
	_check(_rows["furniture/sofa"]["value"] == asset_b, "The server should keep the partner's change.")
	var conflict_folder: String = SaveManager.get_home_directory(HOME_ID).path_join("conflicts")
	var conflict_files: PackedStringArray = DirAccess.get_files_at(conflict_folder)
	var has_copy: bool = false
	for file_name: String in conflict_files:
		has_copy = has_copy or file_name.begins_with("choice_furniture_sofa")
	_check(has_copy, "Our lost change should be kept as a conflict copy.")

	# 5. Back to original here reaches the server as null.
	_check(SaveManager.set_furniture_choice("armchair_left", "") == "", "Going back to the original should work.")
	_check(await SyncManager._push_choices(HOME_ID) == "", "Pushing a removal should work.")
	_check(_rows["furniture/armchair_left"]["value"] == null, "Back to original should be sent as null.")

	# 6. Malformed rows are skipped; paging works.
	_server_put("furniture", "bad", {"x": 1})
	for i: int in 5:
		_server_put("furniture", "dining_chair_%d" % i, asset_a)
	var page_before: int = SyncManager.CHOICE_PAGE_SIZE
	_check(await SyncManager._pull_choices(HOME_ID) == "", "Pulling with a bad row should work.")
	_check(SaveManager.get_furniture_choice("bad") == "", "A malformed value should be skipped.")
	_check(SaveManager.get_furniture_choice("dining_chair_4") == asset_a, "All rows should arrive.")
	_check(page_before == SyncManager.CHOICE_PAGE_SIZE, "The page size should stay.")

	# 7. A server without the functions: choices stay local, no error.
	_fail_next = "missing"
	SaveManager.set_furniture_choice("sofa", asset_a)
	_check(await SyncManager._push_choices(HOME_ID) == "", "A server without choice sync should not be an error.")
	_check(SyncManager.choices_unavailable, "Choice sync should switch itself off on such a server.")
	_check(SyncManager._dirty_choices().is_empty(), "No waiting choices are counted while it is off.")
	SyncManager.choices_unavailable = false
	# 8. A network error is reported.
	_fail_next = "network"
	_check((await SyncManager._push_choices(HOME_ID)).begins_with("network:"), "A network error should be reported as offline.")
	_check(await SyncManager._push_choices(HOME_ID) == "", "The next push should send it.")
	_check(_rows["furniture/sofa"]["value"] == asset_a, "The waiting change should arrive later.")

	# Clean up.
	SyncManager.choice_rpc_override = Callable()
	SyncManager.automatic = automatic_before
	SyncManager._change_timer.stop()
	SyncManager._home_id = ""
	SyncManager._state = {}
	SaveManager._furniture_file = saved_files[0]
	SaveManager._decor_file = saved_files[1]
	SaveManager._object_materials_file = saved_files[2]
	SaveManager._load_furniture_choices()
	SaveManager._load_room_finishes()
	SaveManager._load_object_materials()

	if _failures.is_empty():
		print("Choice sync tests passed.")
	else:
		for failure: String in _failures:
			push_error(failure)
		print("Choice sync tests failed: %d" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _server_put(store: String, key: String, value: Variant) -> int:
	_revision += 1
	_rows[store + "/" + key] = {"store": store, "key": key, "value": value, "revision": _revision}
	return _revision


func _fake_rpc(function_name: String, payload: Dictionary) -> Dictionary:
	await get_tree().process_frame
	_calls.append(function_name)
	if _fail_next == "missing":
		_fail_next = ""
		return {"ok": false, "status": 404, "error": "Could not find the function public.%s (PGRST202)" % function_name}
	if _fail_next == "network":
		_fail_next = ""
		return {"ok": false, "status": 0, "error": "Network request failed."}
	if str(payload.get("p_home_id", "")) != HOME_ID:
		return {"ok": false, "status": 403, "error": "You are not a member of this home."}
	if function_name == "put_home_choices":
		var written: Array = []
		for change: Variant in payload["p_changes"]:
			var revision: int = _server_put(str(change["store"]), str(change["key"]), change["value"])
			written.append({"store": change["store"], "key": change["key"], "revision": revision})
		return {"ok": true, "status": 200, "data": {"written": written}}
	if function_name == "get_home_choices":
		var since: int = int(payload["p_since"])
		var limit: int = mini(int(payload["p_limit"]), 3)
		var newer: Array = []
		for row: Dictionary in _rows.values():
			if int(row["revision"]) > since:
				newer.append(row.duplicate(true))
		newer.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["revision"]) < int(b["revision"]))
		var page: Array = newer.slice(0, limit)
		var max_revision: int = since if page.is_empty() else int(page[-1]["revision"])
		return {"ok": true, "status": 200, "data": {"choices": page, "max_revision": max_revision, "has_more": newer.size() > page.size()}}
	return {"ok": false, "status": 404, "error": "Unknown function"}


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)
