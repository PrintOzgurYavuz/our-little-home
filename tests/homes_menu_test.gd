extends Node

## Checks the "My Homes" screen and its "Add a home" flow without leaving the
## menu. Anything this test adds to the list of homes is removed again.

var _failures: int = 0


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting My Homes menu tests.")
	var registry_path: String = ProjectSettings.globalize_path(SaveManager.OFFLINE_HOMES_FILE)
	var registry_before: String = FileAccess.get_file_as_string(registry_path) if FileAccess.file_exists(registry_path) else ""
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	var homes_button: Button = menu.get_node("CenterContainer/MenuPanel/MenuContents/HomesButton")
	_check(homes_button.text == "My Homes", "The main menu should offer My Homes instead of jumping into the house.")
	var panel: HomesPanel = menu.get_homes_panel()
	_check(panel != null and not panel.visible, "The homes screen should start hidden.")

	var configured_before: bool = BackendClient.is_configured
	BackendClient.is_configured = false
	homes_button.pressed.emit()
	await get_tree().process_frame
	_check(panel.visible, "My Homes should open the homes screen.")
	_check(not menu.get_node("CenterContainer").visible, "The main menu buttons should hide behind the homes screen.")
	_check(panel.find_child("AddHomeButton", true, false) != null, "My Homes should offer Add a home.")
	_check(panel.find_child("OfflineNote", true, false) != null, "Without the online service the screen should explain shared homes are unavailable.")
	var device_listed: bool = panel.find_child("EnterLocalHomeButton", true, false) != null
	_check(device_listed == SaveManager.device_home_has_content(), "The home saved on this computer is listed only when it holds something.")
	_check(
		panel.get_index() < menu.get_node("AccountPanel").get_index(),
		"The account panel should draw above the homes screen."
	)

	# Add a home -> Just for me -> empty name is refused with a reason.
	(panel.find_child("AddHomeButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	_check(panel.view == "add_kind", "Add a home should ask who the home is for.")
	_check(panel.find_child("AddSharedButton", true, false) != null, "Add a home should offer a shared home.")
	(panel.find_child("AddOfflineButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	(panel.find_child("CreateOfflineHomeButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	var status: Label = panel.find_child("HomesStatus", true, false)
	_check(status.text.begins_with("Not created"), "An empty name should be refused with a reason (got '%s')." % status.text)

	# A named home is added and shows up in the list.
	(panel.find_child("OfflineHomeNameField", true, false) as LineEdit).text = "Test home from homes_menu_test"
	(panel.find_child("CreateOfflineHomeButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	_check(panel.view == "list", "After creating, the list should show again.")
	var added_id: String = ""
	for home: Dictionary in SaveManager.get_offline_homes():
		if str(home["name"]) == "Test home from homes_menu_test":
			added_id = str(home["id"])
	_check(added_id != "", "The new home should be saved in the list of homes.")
	_check(panel.find_child("EnterOfflineHomeButton", true, false) != null, "The new home should have an Enter button.")

	# Add a home -> Shared without the online service explains why not.
	panel.show_view("add_shared")
	await get_tree().process_frame
	_check(panel.find_child("OfflineNote", true, false) != null, "Shared without the online service should explain it is unavailable.")
	(panel.find_child("BackButton", true, false) as Button).pressed.emit()
	(panel.find_child("BackButton", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	_check(panel.view == "list", "Back should step back to the list.")
	(panel.find_child("BackButton", true, false) as Button).pressed.emit()
	_check(not panel.visible and menu.get_node("CenterContainer").visible, "Back should return to the main menu.")
	BackendClient.is_configured = configured_before

	# Undo what this test added.
	if registry_before == "":
		DirAccess.remove_absolute(registry_path)
	else:
		var file: FileAccess = FileAccess.open(registry_path, FileAccess.WRITE)
		file.store_string(registry_before)
		file.close()
	if SaveManager.is_valid_home_id(added_id):
		var folder: String = ProjectSettings.globalize_path(SaveManager.get_home_directory(added_id))
		DirAccess.remove_absolute(folder.path_join("media"))
		DirAccess.remove_absolute(folder)

	menu.queue_free()
	await get_tree().process_frame
	if _failures == 0:
		print("My Homes menu tests passed.")
		get_tree().quit(0)
	else:
		printerr("My Homes menu tests failed with %d error(s)." % _failures)
		get_tree().quit(1)


func _check(condition: bool, failure: String) -> void:
	if not condition:
		_failures += 1
		push_error(failure)
