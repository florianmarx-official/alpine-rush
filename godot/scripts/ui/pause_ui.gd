extends Control
class_name PauseUi


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.08, 0.16, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var sheet := UiKit.sheet_panel(32)
	sheet.set_anchors_preset(Control.PRESET_CENTER)
	sheet.offset_left = -320
	sheet.offset_right = 320
	sheet.offset_top = -250
	sheet.offset_bottom = 250
	add_child(sheet)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	sheet.add_child(box)
	box.add_child(UiKit.title_label("Pause", 48, UiKit.NAVY))
	box.add_child(UiKit.primary("Weiter", _resume, 100.0))
	box.add_child(UiKit.danger("Aufgeben", _give_up, 88.0))


func _resume() -> void:
	var gm := get_parent().get_node_or_null("GameManager")
	if gm:
		gm.resume()


func _give_up() -> void:
	var gm := get_parent().get_node_or_null("GameManager")
	if gm:
		gm.give_up()
