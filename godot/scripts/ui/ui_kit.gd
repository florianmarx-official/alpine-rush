extends RefCounted
class_name UiKit

const NAVY := Color(0.08, 0.16, 0.30)
const WHITE := Color(1, 1, 1)
const ORANGE := Color(0.96, 0.38, 0.08)
const ORANGE_HOVER := Color(1.0, 0.48, 0.16)
const ORANGE_PRESS := Color(0.80, 0.26, 0.04)
const CYAN := Color(0.08, 0.58, 0.88)
const GOLD := Color(0.86, 0.58, 0.06)
const GREEN := Color(0.16, 0.64, 0.30)
const DANGER := Color(0.82, 0.18, 0.22)
const SHEET := Color(0.97, 0.98, 1.0, 1.0)
const PAGE := Color(0.90, 0.94, 0.98, 1.0)
const MUTED := Color(0.88, 0.92, 0.96, 1.0)


static func paint_button(b: Button, bg: Color, fg: Color, height: float = 96.0, radius: int = 26) -> Button:
	b.flat = false
	b.custom_minimum_size.y = height
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 30 if height >= 100.0 else 26)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.45))
	var hover := bg.lightened(0.08)
	var press := bg.darkened(0.12)
	var disabled := Color(bg.r, bg.g, bg.b, 0.45)
	b.add_theme_stylebox_override("normal", _box(bg, radius, 10))
	b.add_theme_stylebox_override("hover", _box(hover, radius, 12))
	b.add_theme_stylebox_override("pressed", _box(press, radius, 4))
	b.add_theme_stylebox_override("hover_pressed", _box(press, radius, 4))
	b.add_theme_stylebox_override("focus", _box(bg, radius, 10, WHITE, 3))
	b.add_theme_stylebox_override("disabled", _box(disabled, radius, 0))
	return b


static func primary(text: String, cb: Callable, height: float = 112.0) -> Button:
	var b := Button.new()
	b.text = text
	paint_button(b, ORANGE, WHITE, height, 28)
	b.add_theme_font_size_override("font_size", 36)
	b.pressed.connect(cb)
	return b


static func secondary(text: String, cb: Callable, accent: Color = CYAN, height: float = 96.0) -> Button:
	var b := Button.new()
	b.text = text
	paint_button(b, accent, WHITE, height, 24)
	b.pressed.connect(cb)
	return b


static func ghost(text: String, cb: Callable, height: float = 88.0) -> Button:
	var b := Button.new()
	b.text = text
	paint_button(b, MUTED, NAVY, height, 22)
	b.pressed.connect(cb)
	return b


static func danger(text: String, cb: Callable, height: float = 88.0) -> Button:
	var b := Button.new()
	b.text = text
	paint_button(b, DANGER, WHITE, height, 22)
	b.pressed.connect(cb)
	return b


static func back(text: String, cb: Callable) -> Button:
	return ghost(text, cb, 92.0)


static func page_bg(root: Control, color: Color = PAGE) -> void:
	var bg := ColorRect.new()
	bg.color = color
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)


static func sheet_panel(radius: int = 32) -> PanelContainer:
	var p := PanelContainer.new()
	var s := _box(SHEET, radius, 16)
	s.content_margin_left = 28
	s.content_margin_right = 28
	s.content_margin_top = 28
	s.content_margin_bottom = 28
	p.add_theme_stylebox_override("panel", s)
	return p


static func chip(caption: String, value: String) -> PanelContainer:
	var p := PanelContainer.new()
	var s := _box(Color(0.06, 0.12, 0.24, 0.78), 22, 0)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", s)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	p.add_child(row)
	var cap := Label.new()
	cap.text = caption
	cap.add_theme_font_size_override("font_size", 18)
	cap.add_theme_color_override("font_color", Color(1, 1, 1, 0.78))
	row.add_child(cap)
	var val := Label.new()
	val.text = value
	val.add_theme_font_size_override("font_size", 22)
	val.add_theme_color_override("font_color", WHITE)
	row.add_child(val)
	return p


static func title_label(text: String, size: int = 52, color: Color = NAVY) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func body_label(text: String, size: int = 26, color: Color = NAVY) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func _box(bg: Color, radius: int, shadow: int, border: Color = Color(0, 0, 0, 0), border_w: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border_w)
	s.border_color = border
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	if shadow > 0:
		s.shadow_color = Color(0.02, 0.05, 0.12, 0.35)
		s.shadow_size = shadow
		s.shadow_offset = Vector2(0, 4)
	return s
