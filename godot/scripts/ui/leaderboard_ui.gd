extends Control
class_name LeaderboardUi

var _status: Label
var _name_edit: LineEdit
var _list: VBoxContainer
var _saving := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_backdrop()
	_build_chrome()
	_refresh_board()


func _build_backdrop() -> void:
	if ResourceLoader.exists("res://assets/ui/highscore_bg.jpg"):
		var bg := TextureRect.new()
		bg.texture = load("res://assets/ui/highscore_bg.jpg")
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	else:
		UiKit.page_bg(self, Color(0.38, 0.72, 0.95))
	var veil := ColorRect.new()
	veil.color = Color(0.04, 0.10, 0.20, 0.28)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)


func _build_chrome() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 28
	root.offset_right = -28
	root.offset_top = 36
	root.offset_bottom = -28
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	var title := Label.new()
	title.text = "Highscore"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.12, 0.24, 0.92))
	title.add_theme_constant_override("outline_size", 14)
	root.add_child(title)

	var sheet := UiKit.sheet_panel(28)
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(sheet)
	var name_box := VBoxContainer.new()
	name_box.add_theme_constant_override("separation", 10)
	sheet.add_child(name_box)
	name_box.add_child(UiKit.body_label("Dein Name", 20, Color(0.32, 0.40, 0.50)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	name_box.add_child(row)
	_name_edit = LineEdit.new()
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.custom_minimum_size.y = 64
	_name_edit.max_length = 24
	_name_edit.placeholder_text = "Name für die Rangliste"
	_name_edit.text = AppState.store.player_label()
	_name_edit.add_theme_font_size_override("font_size", 26)
	_name_edit.add_theme_color_override("font_color", UiKit.NAVY)
	row.add_child(_name_edit)
	var save_btn := UiKit.secondary("OK", _save_name, UiKit.ORANGE, 64.0)
	save_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	save_btn.custom_minimum_size.x = 110
	row.add_child(save_btn)
	_name_edit.text_submitted.connect(func(_t: String) -> void:
		_save_name()
	)
	_status = UiKit.body_label("Lädt Rangliste …", 18, Color(0.32, 0.40, 0.50))
	name_box.add_child(_status)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_list)

	root.add_child(UiKit.back("Zurück", func() -> void:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	))


func _save_name() -> void:
	if _saving:
		return
	_saving = true
	var cleaned := AppState.store.set_display_name(_name_edit.text)
	_name_edit.text = cleaned
	if AppState.play:
		cleaned = await AppState.play.change_display_name(cleaned)
		_name_edit.text = cleaned
	_status.text = "Name gespeichert: %s" % cleaned
	_saving = false
	_refresh_board()


func _refresh_board() -> void:
	for c in _list.get_children():
		c.queue_free()
	if AppState.play == null:
		_status.text = "Keine Online-Verbindung"
		_fill_local_only()
		return
	var rows: Array = await AppState.play.load_online_board()
	if rows.is_empty():
		_status.text = "Noch niemand online — dein Score erscheint nach dem ersten Run."
		_fill_local_only()
		return
	_status.text = "%d Spieler online" % rows.size()
	var my_uid := AppState.play.player_uid
	var my_name := AppState.store.player_label()
	var rank := 1
	var saw_self := false
	for row in rows:
		var who := str(row.get("name", "Spieler"))
		var uid := str(row.get("uid", ""))
		var mine := (not uid.is_empty() and uid == my_uid) or who == my_name
		if mine:
			saw_self = true
			who = my_name
		_list.add_child(_row(rank, who, int(row.get("distance", 0)), mine))
		rank += 1
	if not saw_self and AppState.store.high_distance > 0:
		_list.add_child(_row(0, my_name, AppState.store.high_distance, true))


func _fill_local_only() -> void:
	if AppState.store.high_distance <= 0:
		_list.add_child(UiKit.body_label("Noch kein Score. Spiel einen Run!", 22, Color.WHITE))
		return
	_list.add_child(_row(1, AppState.store.player_label(), AppState.store.high_distance, true))


func _row(rank: int, who: String, distance: int, mine: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var bg := Color(1, 1, 1, 0.92) if not mine else Color(1.0, 0.93, 0.72, 0.96)
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(18)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	s.shadow_color = Color(0.02, 0.05, 0.12, 0.28)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 3)
	if rank == 1:
		s.border_color = Color(0.92, 0.72, 0.12)
		s.set_border_width_all(3)
	elif rank == 2:
		s.border_color = Color(0.70, 0.76, 0.82)
		s.set_border_width_all(2)
	elif rank == 3:
		s.border_color = Color(0.82, 0.50, 0.22)
		s.set_border_width_all(2)
	card.add_theme_stylebox_override("panel", s)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	var place := Label.new()
	if rank <= 0:
		place.text = "—"
	else:
		place.text = "#%d" % rank
	place.custom_minimum_size.x = 72
	place.add_theme_font_size_override("font_size", 28)
	var place_color := UiKit.NAVY
	if rank == 1:
		place_color = Color(0.86, 0.58, 0.06)
	elif rank == 2:
		place_color = Color(0.42, 0.48, 0.56)
	elif rank == 3:
		place_color = Color(0.72, 0.40, 0.14)
	place.add_theme_color_override("font_color", place_color)
	row.add_child(place)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_l := Label.new()
	name_l.text = ("%s  ·  du" % who) if mine else who
	name_l.add_theme_font_size_override("font_size", 24)
	name_l.add_theme_color_override("font_color", UiKit.NAVY)
	info.add_child(name_l)
	row.add_child(info)
	var dist := Label.new()
	dist.text = "%d m" % distance
	dist.add_theme_font_size_override("font_size", 28)
	dist.add_theme_color_override("font_color", UiKit.NAVY)
	row.add_child(dist)
	return card
