extends Control
class_name MainMenu


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_backdrop()
	_build_header()
	_build_actions()


func _build_backdrop() -> void:
	if ResourceLoader.exists("res://assets/ui/key_art.jpg"):
		var bg := TextureRect.new()
		bg.texture = load("res://assets/ui/key_art.jpg")
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(bg)
	else:
		UiKit.page_bg(self, Color(0.38, 0.72, 0.95))


func _build_header() -> void:
	var head := VBoxContainer.new()
	head.set_anchors_preset(Control.PRESET_TOP_WIDE)
	head.offset_left = 48
	head.offset_right = -48
	head.offset_top = 64
	head.offset_bottom = 320
	head.add_theme_constant_override("separation", 16)
	add_child(head)

	var title := Label.new()
	title.text = "Alpine Rush"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 70)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.12, 0.24, 0.9))
	title.add_theme_constant_override("outline_size", 16)
	head.add_child(title)

	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 12)
	head.add_child(chips)
	chips.add_child(UiKit.chip("Best", "%d m" % AppState.store.high_distance))
	chips.add_child(UiKit.chip("Münzen", "%d" % AppState.store.coins))


func _build_actions() -> void:
	var holder := VBoxContainer.new()
	holder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	holder.offset_left = 28
	holder.offset_right = -28
	holder.offset_top = -640
	holder.offset_bottom = -56
	holder.alignment = BoxContainer.ALIGNMENT_END
	add_child(holder)

	var sheet := UiKit.sheet_panel(36)
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(sheet)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	sheet.add_child(box)

	box.add_child(UiKit.primary("Spielen", func() -> void:
		get_tree().change_scene_to_file("res://scenes/game.tscn")
	))

	box.add_child(UiKit.secondary("Highscore", func() -> void:
		get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")
	, UiKit.GOLD, 96.0))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(grid)
	grid.add_child(UiKit.secondary("Missionen", func() -> void:
		get_tree().change_scene_to_file("res://scenes/missions.tscn")
	, UiKit.ORANGE, 92.0))
	grid.add_child(UiKit.secondary("Erfolge", func() -> void:
		get_tree().change_scene_to_file("res://scenes/achievements.tscn")
	, UiKit.GREEN, 92.0))

	var play_status := UiKit.body_label("", 18, Color(0.28, 0.36, 0.48))
	if AppState.play and AppState.play.is_signed_in:
		play_status.text = "Angemeldet als %s" % AppState.play.player_name
	elif AppState.play and AppState.play.is_available():
		if AppState.play.last_error.is_empty():
			play_status.text = "Meldet bei Play Games an …  oder tippe unten"
		else:
			play_status.text = AppState.play.last_error
	else:
		play_status.text = "Highscore lokal  ·  Google-Login auf Android"
	box.add_child(play_status)
	if AppState.play and AppState.play.is_available() and not AppState.play.is_signed_in:
		box.add_child(UiKit.secondary("Mit Google anmelden", func() -> void:
			AppState.play.sign_in()
		, UiKit.GREEN, 84.0))
	elif AppState.play and AppState.play.is_signed_in:
		box.add_child(UiKit.ghost("Abmelden", func() -> void:
			AppState.play.sign_out()
			get_tree().reload_current_scene()
		, 72.0))
	box.add_child(UiKit.ghost("Datenschutz", func() -> void:
		get_tree().change_scene_to_file("res://scenes/legal.tscn")
	, 72.0))
	if AppState.play:
		AppState.play.signed_in_changed.connect(func(_ok: bool) -> void:
			get_tree().reload_current_scene()
		)


func _open_board() -> void:
	if AppState.play:
		AppState.play.show_leaderboard()


func _open_achievements() -> void:
	if AppState.play:
		AppState.play.show_achievements()
