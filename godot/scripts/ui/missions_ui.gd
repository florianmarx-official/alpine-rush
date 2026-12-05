extends Control
class_name MissionsUi


func _ready() -> void:
	AppState.missions.ensure_active()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UiKit.page_bg(self)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = 48
	box.offset_bottom = -110
	box.add_theme_constant_override("separation", 18)
	add_child(box)
	box.add_child(UiKit.title_label("Missionen", 52, UiKit.NAVY))
	for m in AppState.missions.active:
		var card := UiKit.sheet_panel(22)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		card.add_child(col)
		var label := Label.new()
		label.text = ("%s  ✓" % m.label) if m.complete else m.label
		label.add_theme_font_size_override("font_size", 28)
		label.add_theme_color_override("font_color", UiKit.NAVY)
		col.add_child(label)
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = m.target
		bar.value = m.progress
		bar.custom_minimum_size = Vector2(0, 28)
		bar.show_percentage = false
		var fill := StyleBoxFlat.new()
		fill.bg_color = UiKit.CYAN
		fill.set_corner_radius_all(10)
		var empty := StyleBoxFlat.new()
		empty.bg_color = Color(0.82, 0.88, 0.93)
		empty.set_corner_radius_all(10)
		bar.add_theme_stylebox_override("fill", fill)
		bar.add_theme_stylebox_override("background", empty)
		col.add_child(bar)
		var meta := Label.new()
		meta.text = "%d / %d   ·   +%d Münzen" % [m.progress, m.target, m.reward]
		meta.add_theme_font_size_override("font_size", 20)
		meta.add_theme_color_override("font_color", Color(0.32, 0.40, 0.50))
		col.add_child(meta)
		box.add_child(card)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(UiKit.back("Zurück", func() -> void:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	))
