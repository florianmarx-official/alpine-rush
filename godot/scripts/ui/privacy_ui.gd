extends Control
class_name PrivacyUi


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UiKit.page_bg(self)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 36
	box.offset_right = -36
	box.offset_top = 48
	box.offset_bottom = -40
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	box.add_child(UiKit.title_label("Datenschutz", 48, UiKit.NAVY))
	var text := Label.new()
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.text = "Alpine Rush speichert deinen Fortschritt nur lokal auf dem Gerät (Highscore, Münzen, Missionen).\n\nOptional kannst du dich mit Google anmelden, damit dein Highscore online in der Rangliste erscheint. Dafür werden Anzeigename und Distanz an Google Firebase übertragen.\n\nEs gibt keine Werbung und kein Tracking.\nDie App richtet sich nicht an Kinder unter 13 Jahren."
	text.add_theme_font_size_override("font_size", 24)
	text.add_theme_color_override("font_color", UiKit.NAVY)
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(text)
	box.add_child(UiKit.secondary("Datenschutzerklärung öffnen", func() -> void:
		OS.shell_open(PlayGamesConfig.PRIVACY_URL)
	, UiKit.CYAN, 84.0))
	box.add_child(UiKit.secondary("Nutzungsbedingungen", func() -> void:
		OS.shell_open(PlayGamesConfig.TERMS_URL)
	, UiKit.GOLD, 84.0))
	box.add_child(UiKit.primary("Ich bin 13+ und akzeptiere", func() -> void:
		AppState.store.privacy_accepted = true
		AppState.store.age_confirmed = true
		AppState.store.save_to_disk()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	))
