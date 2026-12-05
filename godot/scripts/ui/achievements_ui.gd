extends Control
class_name AchievementsUi


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UiKit.page_bg(self)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = 48
	box.offset_bottom = -110
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var unlocked_n := AppState.store.unlocked.size()
	var total := AchievementService.catalog().size()
	box.add_child(UiKit.title_label("Erfolge", 52, UiKit.NAVY))
	box.add_child(UiKit.body_label("%d / %d freigeschaltet" % [unlocked_n, total], 24, Color(0.32, 0.40, 0.50)))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)
	for item in AchievementService.catalog():
		var done: bool = AppState.store.has_achievement(str(item.id))
		var card := UiKit.sheet_panel(18)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 6)
		card.add_child(col)
		var title := Label.new()
		title.text = ("%s  ✓" % item.title) if done else str(item.title)
		title.add_theme_font_size_override("font_size", 28)
		title.add_theme_color_override("font_color", UiKit.GREEN if done else UiKit.NAVY)
		col.add_child(title)
		var desc := Label.new()
		desc.text = str(item.desc)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 20)
		desc.add_theme_color_override("font_color", Color(0.32, 0.40, 0.50))
		col.add_child(desc)
		list.add_child(card)
	if AppState.play and AppState.play.is_available() and PlayGamesConfig.is_configured():
		box.add_child(UiKit.secondary("Play Games öffnen", func() -> void:
			if AppState.play:
				AppState.play.open_native_achievements()
		, UiKit.GREEN, 88.0))
	box.add_child(UiKit.back("Zurück", func() -> void:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	))
