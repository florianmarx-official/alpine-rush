extends Control
class_name ShopUi


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UiKit.page_bg(self)
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		if c is VBoxContainer or c is ScrollContainer:
			c.queue_free()
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = 48
	box.offset_bottom = -110
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	box.add_child(UiKit.title_label("Shop", 52, UiKit.NAVY))
	var coins := UiKit.body_label("Münzen  %d" % AppState.store.coins, 28, UiKit.NAVY)
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(coins)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)
	for skin in SkinCatalog.all():
		list.add_child(_row(skin))
	box.add_child(UiKit.back("Zurück", func() -> void:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	))


func _row(skin) -> PanelContainer:
	var card := UiKit.sheet_panel(22)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var swatch := ColorRect.new()
	swatch.custom_minimum_size = Vector2(72, 72)
	swatch.color = skin.color
	row.add_child(swatch)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name := Label.new()
	name.text = skin.display_name
	name.add_theme_font_size_override("font_size", 28)
	name.add_theme_color_override("font_color", UiKit.NAVY)
	info.add_child(name)
	var status := Label.new()
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", Color(0.32, 0.40, 0.50))
	if AppState.store.equipped_skin == skin.id:
		status.text = "Ausgerüstet"
	elif AppState.store.owns(skin.id):
		status.text = "Besessen"
	else:
		status.text = "%d Münzen" % skin.price
	info.add_child(status)
	row.add_child(info)
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(220, 76)
	if AppState.store.equipped_skin == skin.id:
		btn.text = "An"
		btn.disabled = true
		UiKit.paint_button(btn, UiKit.MUTED, UiKit.NAVY, 76, 20)
	elif AppState.store.owns(skin.id):
		btn.text = "Anziehen"
		UiKit.paint_button(btn, UiKit.CYAN, UiKit.WHITE, 76, 20)
		btn.pressed.connect(func() -> void:
			AppState.shop.equip(skin.id)
			_rebuild()
		)
	else:
		btn.text = "Kaufen"
		UiKit.paint_button(btn, UiKit.ORANGE, UiKit.WHITE, 76, 20)
		btn.pressed.connect(func() -> void:
			if AppState.shop.buy(skin.id):
				AchievementService.unlock(AppState.store, "buy_skin", AppState.play)
			_rebuild()
		)
	row.add_child(btn)
	return card
