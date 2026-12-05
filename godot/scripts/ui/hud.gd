extends CanvasLayer
class_name RunHud

var _distance: Label
var _coins: Label
var _power: Label
var _pause_btn: Button


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_distance = _label(Vector2(40, 36), 42)
	_coins = _label(Vector2(40, 100), 36)
	_power = _label(Vector2(40, 160), 28)
	root.add_child(_distance)
	root.add_child(_coins)
	root.add_child(_power)

	_pause_btn = Button.new()
	_pause_btn.text = "II"
	_pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pause_btn.offset_left = -136
	_pause_btn.offset_top = 36
	_pause_btn.offset_right = -36
	_pause_btn.offset_bottom = 136
	_pause_btn.custom_minimum_size = Vector2(100, 100)
	UiKit.paint_button(_pause_btn, Color(0.07, 0.14, 0.28, 0.88), Color.WHITE, 100.0, 28)
	_pause_btn.add_theme_font_size_override("font_size", 32)
	_pause_btn.pressed.connect(_on_pause)
	root.add_child(_pause_btn)


func update_run(score: RunScore, player: PlayerController) -> void:
	_distance.text = "%d m" % int(score.distance)
	_coins.text = "Münzen  %d" % score.coins
	var bits: Array[String] = []
	if player.has_boost:
		bits.append("Boost")
	if player.has_shield:
		bits.append("Schild")
	if player.has_magnet:
		bits.append("Magnet")
	if player.multiplier_time > 0.0:
		bits.append("x2")
	_power.text = "  ".join(bits)


func _on_pause() -> void:
	var gm := get_parent().get_node_or_null("GameManager")
	if gm:
		gm.toggle_pause()


func _label(pos: Vector2, size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.08, 0.16, 0.32))
	l.add_theme_color_override("font_outline_color", Color(1, 1, 1))
	l.add_theme_constant_override("outline_size", 8)
	return l
