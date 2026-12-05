extends Control
class_name RecapUi


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func show_recap(distance: int, coins: int, result: Dictionary) -> void:
	for c in get_children():
		c.queue_free()
	visible = true
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.08, 0.16, 0.76)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var sheet := UiKit.sheet_panel(32)
	sheet.set_anchors_preset(Control.PRESET_CENTER)
	sheet.offset_left = -360
	sheet.offset_right = 360
	sheet.offset_top = -400
	sheet.offset_bottom = 400
	add_child(sheet)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	sheet.add_child(box)
	box.add_child(UiKit.title_label("Run vorbei", 48, UiKit.NAVY))
	box.add_child(UiKit.body_label("%d m" % distance, 56, UiKit.NAVY))
	box.add_child(UiKit.body_label("Münzen +%d" % coins, 32, Color(0.32, 0.40, 0.50)))
	var high := int(result.get("high_distance", 0))
	var record := bool(result.get("record", false))
	box.add_child(UiKit.body_label("Highscore  %d m%s" % [high, "  NEU!" if record else ""], 28, UiKit.NAVY))
	var reward := int(result.get("mission_reward", 0))
	if reward > 0:
		box.add_child(UiKit.body_label("Missionen +%d Münzen" % reward, 24, UiKit.GREEN))
	var new_achs: Array = result.get("new_achievements", [])
	if new_achs.size() == 1:
		box.add_child(UiKit.body_label("1 neuer Erfolg", 24, UiKit.GREEN))
	elif new_achs.size() > 1:
		box.add_child(UiKit.body_label("%d neue Erfolge" % new_achs.size(), 24, UiKit.GREEN))
	box.add_child(UiKit.primary("Nochmal", _retry, 100.0))
	box.add_child(UiKit.secondary("Highscore", _leaderboard, UiKit.GOLD, 84.0))
	box.add_child(UiKit.ghost("Menü", _menu, 84.0))


func _retry() -> void:
	var gm := get_parent().get_node_or_null("GameManager")
	if gm:
		gm.retry()


func _menu() -> void:
	var gm := get_parent().get_node_or_null("GameManager")
	if gm:
		gm.go_menu()


func _leaderboard() -> void:
	get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")
