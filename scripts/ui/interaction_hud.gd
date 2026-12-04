extends CanvasLayer
class_name InteractionHUD

signal panel_closed

@onready var prompt: PanelContainer = $Prompt
@onready var prompt_label: Label = $Prompt/PromptContents/PromptLabel
@onready var dialog: PanelContainer = $Dialog
@onready var heading: Label = $Dialog/DialogContents/Heading
@onready var message: Label = $Dialog/DialogContents/Message
@onready var caption: Label = $Dialog/DialogContents/Caption
@onready var crosshair: CrosshairIndicator = $Crosshair

var is_panel_open: bool = false


func _ready() -> void:
	prompt.hide()
	dialog.hide()
	crosshair.show()
	$Dialog/DialogContents/CloseButton.pressed.connect(close_panel)


func set_crosshair_state(is_visible: bool, validity: int = 0) -> void:
	crosshair.visible = is_visible
	crosshair.set_state(validity)


func set_prompt(text: String) -> void:
	if is_panel_open or text.strip_edges() == "":
		prompt.hide()
		return
	prompt_label.text = text
	prompt.show()


func show_panel(title: String, body: String, context: String) -> void:
	heading.text = title
	message.text = body
	caption.text = context
	is_panel_open = true
	prompt.hide()
	dialog.show()
	$Dialog/DialogContents/CloseButton.grab_focus()


func close_panel() -> void:
	if not is_panel_open:
		return
	is_panel_open = false
	dialog.hide()
	panel_closed.emit()
