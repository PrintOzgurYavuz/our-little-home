extends Node

@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var memory_ui: MemoryUI = $MemoryUI
@onready var letter_ui: LetterUI = $LetterUI
@onready var birthday_ending_ui: BirthdayEndingUI = $BirthdayEndingUI
@onready var settings_panel: SettingsPanel = $SettingsPanel
@onready var decorate_panel: DecoratePanel = $DecoratePanel
var material_panel: MaterialPanel
var furnish_panel: FurnishPanel
var design_studio: DesignStudio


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
	# The Home Studio and its computer on the Study desk.
	design_studio = DesignStudio.new()
	add_child(design_studio)
	UIManager.register_design_studio(design_studio)
	_place_design_computer.call_deferred()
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
	UIManager.unregister_design_studio(design_studio)


## The computer stands on the Study desk, in front of the window, facing the
## chair. Where the desk is comes from the furniture place "desk".
func _place_design_computer() -> void:
	if get_tree().get_first_node_in_group("design_computer") != null:
		return
	var places: FurniturePlaces = get_tree().get_first_node_in_group(FurniturePlaces.GROUP) as FurniturePlaces
	if places == null or not places.has_place("desk"):
		return
	var desk: Node3D = places.place_node("desk")
	var footprint: Vector3 = desk.get_meta("footprint", Vector3(2.6, 0.75, 0.7))
	var computer: DesignComputer = DesignComputer.new()
	add_child(computer)
	# Left of the laptop, a little back from the front edge.
	computer.global_position = desk.global_position + Vector3(-0.15, footprint.y, 0.08)
