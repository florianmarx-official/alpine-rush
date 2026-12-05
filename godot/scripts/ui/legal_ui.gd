extends Control
class_name LegalUi


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UiKit.page_bg(self)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 36
	box.offset_right = -36
	box.offset_top = 48
	box.offset_bottom = -40
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	box.add_child(UiKit.title_label("Rechtliches", 48, UiKit.NAVY))
	var info := Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.text = "Verantwortlich: Florian Marx\nKontakt: %s\nPaket: com.alpine.rush\n\nRechte nach DSGVO: Auskunft, Berichtigung, Löschung, Einschränkung, Datenübertragbarkeit, Widerspruch. Beschwerde bei einer Aufsichtsbehörde." % PlayGamesConfig.CONTACT_EMAIL
	info.add_theme_font_size_override("font_size", 22)
	info.add_theme_color_override("font_color", UiKit.NAVY)
	info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(info)
	box.add_child(UiKit.secondary("Datenschutzerklärung", func() -> void:
		OS.shell_open(PlayGamesConfig.PRIVACY_URL)
	, UiKit.CYAN, 84.0))
	box.add_child(UiKit.secondary("Nutzungsbedingungen", func() -> void:
		OS.shell_open(PlayGamesConfig.TERMS_URL)
	, UiKit.GOLD, 84.0))
	box.add_child(UiKit.danger("Lokale Daten löschen", func() -> void:
		if AppState.play and AppState.play.is_signed_in:
			AppState.play.delete_online_score()
			AppState.play.sign_out()
		var path := "user://save.json"
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		AppState.store.load_from_disk()
		get_tree().change_scene_to_file("res://scenes/boot.tscn")
	))
	box.add_child(UiKit.back("Zurück", func() -> void:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	))
