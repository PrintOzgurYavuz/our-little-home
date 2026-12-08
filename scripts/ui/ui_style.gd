extends RefCounted
class_name UiStyle
## The look shared by the character creator and the wardrobe: a warm,
## boutique-like palette (ivory panels, espresso text, a terracotta accent,
## sage for "wearing"), rounded buttons with clear hover / chosen states,
## soft sliders, pill tabs and slim scroll bars. `theme()` builds one Theme
## (made once) that a screen's root panel uses, so every control in it
## follows the same rules; the constants are there for the few things drawn
## by hand (swatches, cards, status colours).

const PANEL: Color = Color(0.965, 0.94, 0.9, 0.98)
const PANEL_DEEP: Color = Color(0.925, 0.89, 0.84, 1.0)
const CARD: Color = Color(1.0, 0.988, 0.97, 1.0)
const CARD_HOVER: Color = Color(1.0, 0.965, 0.93, 1.0)
const LINE: Color = Color(0.84, 0.78, 0.7, 1.0)
const TEXT: Color = Color(0.22, 0.17, 0.14, 1.0)
const MUTED: Color = Color(0.5, 0.43, 0.37, 1.0)
const ACCENT: Color = Color(0.76, 0.43, 0.35, 1.0)
const ACCENT_DARK: Color = Color(0.62, 0.33, 0.27, 1.0)
const ON_ACCENT: Color = Color(1.0, 0.98, 0.95, 1.0)
const WORN: Color = Color(0.36, 0.56, 0.4, 1.0)
const WARN: Color = Color(0.8, 0.47, 0.14, 1.0)
## Behind the 3D previews: a studio backdrop that suits the ivory panels.
const STAGE: Color = Color(0.86, 0.82, 0.77, 1.0)
const STAGE_FLOOR: Color = Color(0.6, 0.54, 0.48, 1.0)
const RADIUS: int = 10

static var _theme: Theme


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t: Theme = Theme.new()
	t.default_font_size = 15
	# Text.
	for type: String in ["Label", "Button", "CheckButton", "CheckBox", "LinkButton"]:
		t.set_color("font_color", type, TEXT)
	t.set_color("font_hover_color", "Button", TEXT)
	t.set_color("font_focus_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", ON_ACCENT)
	t.set_color("font_hover_pressed_color", "Button", ON_ACCENT)
	t.set_color("font_disabled_color", "Button", MUTED)
	t.set_color("font_hover_color", "CheckButton", TEXT)
	t.set_color("font_pressed_color", "CheckButton", TEXT)
	t.set_color("font_hover_pressed_color", "CheckButton", TEXT)
	# Panels.
	t.set_stylebox("panel", "PanelContainer", box(PANEL, 16, 0, LINE, 20))
	t.set_stylebox("panel", "Panel", box(PANEL, 16, 0, LINE, 0))
	# Buttons: ivory with a fine line; chosen ones filled with the accent.
	t.set_stylebox("normal", "Button", box(CARD, RADIUS, 1, LINE, 8))
	t.set_stylebox("hover", "Button", box(CARD_HOVER, RADIUS, 1, ACCENT, 8))
	t.set_stylebox("pressed", "Button", box(ACCENT, RADIUS, 1, ACCENT_DARK, 8))
	t.set_stylebox("hover_pressed", "Button", box(ACCENT.lightened(0.06), RADIUS, 1, ACCENT_DARK, 8))
	t.set_stylebox("disabled", "Button", box(PANEL_DEEP, RADIUS, 1, LINE, 8))
	var focus: StyleBoxFlat = box(Color(0, 0, 0, 0), RADIUS, 2, ACCENT.lightened(0.2), 8)
	focus.draw_center = false
	t.set_stylebox("focus", "Button", focus)
	# Check buttons: no box, just the switch.
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		t.set_stylebox(state, "CheckButton", StyleBoxEmpty.new())
	# Tabs: pills along the top.
	t.set_stylebox("tab_selected", "TabContainer", box(ACCENT, 18, 0, ACCENT, 14, 7))
	t.set_stylebox("tab_unselected", "TabContainer", box(PANEL_DEEP, 18, 0, LINE, 14, 7))
	t.set_stylebox("tab_hovered", "TabContainer", box(CARD_HOVER, 18, 1, ACCENT, 14, 7))
	t.set_stylebox("panel", "TabContainer", box(PANEL, 12, 0, LINE, 4))
	t.set_stylebox("tabbar_background", "TabContainer", StyleBoxEmpty.new())
	t.set_color("font_selected_color", "TabContainer", ON_ACCENT)
	t.set_color("font_unselected_color", "TabContainer", TEXT)
	t.set_color("font_hovered_color", "TabContainer", TEXT)
	t.set_font_size("font_size", "TabContainer", 16)
	t.set_constant("side_margin", "TabContainer", 0)
	# Sliders: a soft track, the filled part in the accent, a round knob.
	var track: StyleBoxFlat = box(PANEL_DEEP, 4, 0, LINE, 0)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", track)
	var fill: StyleBoxFlat = box(ACCENT.lightened(0.15), 4, 0, ACCENT, 0)
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_icon("grabber", "HSlider", knob(ACCENT_DARK))
	t.set_icon("grabber_highlight", "HSlider", knob(ACCENT))
	# Scroll bars: slim, out of the way.
	var bar: StyleBoxFlat = box(Color(0, 0, 0, 0.05), 4, 0, LINE, 0)
	bar.content_margin_left = 4
	bar.content_margin_right = 4
	t.set_stylebox("scroll", "VScrollBar", bar)
	t.set_stylebox("grabber", "VScrollBar", box(LINE, 4, 0, LINE, 0))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(MUTED, 4, 0, LINE, 0))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(ACCENT, 4, 0, LINE, 0))
	# Tooltips.
	t.set_stylebox("panel", "TooltipPanel", box(TEXT, 6, 0, TEXT, 8))
	t.set_color("font_color", "TooltipLabel", ON_ACCENT)
	_theme = t
	return t


## A rounded flat box: fill, corner radius, border width and colour, inner
## margin (horizontal, and vertical when given).
static func box(fill: Color, radius: int, border: int, border_colour: Color, margin: int, margin_v: int = -1) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border)
	style.border_color = border_colour
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin if margin_v < 0 else margin_v
	style.content_margin_bottom = margin if margin_v < 0 else margin_v
	style.anti_aliasing = true
	return style


## The primary action ("Save", "Wear these"): always in the accent.
static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal", box(ACCENT, RADIUS, 1, ACCENT_DARK, 12))
	button.add_theme_stylebox_override("hover", box(ACCENT.lightened(0.08), RADIUS, 1, ACCENT_DARK, 12))
	button.add_theme_stylebox_override("pressed", box(ACCENT_DARK, RADIUS, 1, ACCENT_DARK, 12))
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, ON_ACCENT)
	button.add_theme_font_size_override("font_size", 17)


## A section heading: small capitals in the muted colour, as shops label
## their shelves.
static func heading(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text.to_upper()
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", MUTED)
	label.add_theme_constant_override("line_spacing", 0)
	return label


static func title(text: String, size: int = 26) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", TEXT)
	return label


## The slider knob: a filled circle with a light rim, drawn once per colour.
static func knob(colour: Color) -> Texture2D:
	var size: int = 20
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c: float = (size - 1) / 2.0
	for y: int in size:
		for x: int in size:
			var d: float = Vector2(x - c, y - c).length()
			var a: float = clampf(c - d + 0.5, 0.0, 1.0)
			var rim: bool = d > c - 2.5
			var pixel: Color = (Color(1, 1, 1) if rim else colour)
			pixel.a = a
			image.set_pixel(x, y, pixel)
	return ImageTexture.create_from_image(image)
