extends SceneTree

var _frames := 0
var _scene := "res://scenes/main_menu.tscn"
var _out := "user://shot.png"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 1:
		_scene = args[0]
	if args.size() >= 2:
		_out = args[1]
	change_scene_to_file(_scene)


func _process(_delta: float) -> void:
	_frames += 1
	if _frames < 3:
		return
	var tex := root.get_viewport().get_texture()
	if tex:
		var img := tex.get_image()
		if img:
			img.save_png(_out)
			print("SHOT", _out, img.get_width(), "x", img.get_height())
	quit(0)
