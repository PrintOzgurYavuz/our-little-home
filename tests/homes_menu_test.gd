extends Node

## Checks the "My Homes" screen of the main menu without leaving the menu.

var _failures: int = 0


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("Starting My Homes menu tests.")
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
	var enter_local: Button = panel.find_child("EnterLocalHomeButton", true, false)
	_check(enter_local != null, "The home on this device should always be enterable without an account.")
	_check(panel.find_child("OfflineNote", true, false) != null, "Without the online service the screen should explain shared homes are unavailable.")
	_check(
		panel.get_index() < menu.get_node("AccountPanel").get_index(),
		"The account panel should draw above the homes screen."
	)
	(panel.find_child("BackButton", true, false) as Button).pressed.emit()
	_check(not panel.visible and menu.get_node("CenterContainer").visible, "Back should return to the main menu.")
	BackendClient.is_configured = configured_before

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
