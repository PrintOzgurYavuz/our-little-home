extends Node
## Screenshots of the My Homes and account screens.
## Run windowed: godot --path . --scene res://tools/ui_capture.tscn -- <output folder>

func _ready() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]
	get_window().size = Vector2i(1280, 800)
	var menu: Node = (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	for i: int in 60:
		await get_tree().process_frame
	var panel: HomesPanel = menu.get_homes_panel()
	menu.get_node("CenterContainer/MenuPanel/MenuContents/HomesButton").pressed.emit()
	await _wait(90)
	await _shot(out_dir, "homes_list")
	panel.show_view("add_kind")
	await _shot(out_dir, "homes_add_kind")
	panel.show_view("add_offline")
	await _shot(out_dir, "homes_add_offline")
	panel.show_view("add_shared")
	await _shot(out_dir, "homes_add_shared")
	var account: Control = menu.get_node("AccountPanel")
	account.call("open_panel")
	await _wait(30)
	await _shot(out_dir, "account_view")
	if not SessionManager.is_authenticated():
		account.call("set_mode", "sign_up")
		await _shot(out_dir, "account_sign_up")
	get_tree().quit()


func _wait(frames: int) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _shot(out_dir: String, shot_name: String) -> void:
	await _wait(6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join(shot_name + ".png"))
	print("saved ", shot_name)
