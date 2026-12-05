extends Node

@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var memory_ui: MemoryUI = $MemoryUI
@onready var letter_ui: LetterUI = $LetterUI
@onready var birthday_ending_ui: BirthdayEndingUI = $BirthdayEndingUI
@onready var settings_panel: SettingsPanel = $SettingsPanel
@onready var decorate_panel: DecoratePanel = $DecoratePanel
var material_panel: MaterialPanel
var furnish_panel: FurnishPanel


func _ready() -> void:
	var surface_recovery: Dictionary = SaveManager.reconcile_missing_photo_surfaces()
	if surface_recovery.has("error"):
		push_error("Could not recover photos from unavailable wall surfaces: %s" % surface_recovery["error"])
	UIManager.register_pause_menu(pause_menu)
	UIManager.register_memory_ui(memory_ui)
	UIManager.register_letter_ui(letter_ui)
	UIManager.register_birthday_ending_ui(birthday_ending_ui)
	UIManager.register_settings_panel(settings_panel)
	UIManager.register_decorate_panel(decorate_panel)
	# The object material panel is built in code; it has no scene of its own.
	material_panel = MaterialPanel.new()
	material_panel.name = "MaterialPanel"
	add_child(material_panel)
	UIManager.register_material_panel(material_panel)
	furnish_panel = FurnishPanel.new()
	furnish_panel.name = "FurnishPanel"
	add_child(furnish_panel)
	UIManager.register_furnish_panel(furnish_panel)
	# Fewer draw calls for small things (shadows, far away); see RenderBudget.
	add_child(RenderBudget.new())
	AppManager.set_paused(false)
	AudioManager.start_background_music()


func _exit_tree() -> void:
	UIManager.unregister_pause_menu(pause_menu)
	UIManager.unregister_memory_ui(memory_ui)
	UIManager.unregister_letter_ui(letter_ui)
	UIManager.unregister_birthday_ending_ui(birthday_ending_ui)
	UIManager.unregister_settings_panel(settings_panel)
	UIManager.unregister_decorate_panel(decorate_panel)
	UIManager.unregister_material_panel(material_panel)
	UIManager.unregister_furnish_panel(furnish_panel)
