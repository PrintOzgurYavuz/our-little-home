extends Control
class_name CrosshairIndicator

const NEUTRAL_COLOR: Color = Color(0.94, 0.89, 0.78, 1.0)
const VALID_COLOR: Color = Color(0.48, 0.9, 0.57, 1.0)
const INVALID_COLOR: Color = Color(1.0, 0.42, 0.32, 1.0)

var _indicator_color: Color = NEUTRAL_COLOR


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func set_state(validity: int) -> void:
	match validity:
		1:
			_indicator_color = VALID_COLOR
		-1:
			_indicator_color = INVALID_COLOR
		_:
			_indicator_color = NEUTRAL_COLOR
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var color_with_shadow: Color = Color(0.04, 0.06, 0.05, 0.85)
	var arms: Array[Vector2] = [
		Vector2(-6.0, 0.0), Vector2(-2.0, 0.0),
		Vector2(2.0, 0.0), Vector2(6.0, 0.0),
		Vector2(0.0, -6.0), Vector2(0.0, -2.0),
		Vector2(0.0, 2.0), Vector2(0.0, 6.0),
	]
	for index: int in range(0, arms.size(), 2):
		draw_line(center + arms[index], center + arms[index + 1], color_with_shadow, 3.2, true)
		draw_line(center + arms[index], center + arms[index + 1], _indicator_color, 1.4, true)
	draw_circle(center, 1.5, color_with_shadow)
	draw_circle(center, 0.8, _indicator_color)
