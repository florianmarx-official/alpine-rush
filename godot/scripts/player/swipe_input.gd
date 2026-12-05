extends Node
class_name SwipeInput

signal swiped(dir: StringName)

var _detector := SwipeDetector.new()
var _down: Vector2 = Vector2.ZERO
var _holding := false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_down = st.position
			_holding = true
		elif _holding:
			_holding = false
			_emit(_detector.classify(_down, st.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_down = mb.position
			_holding = true
		elif _holding:
			_holding = false
			_emit(_detector.classify(_down, mb.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		match key.physical_keycode:
			KEY_A, KEY_LEFT:
				_emit(&"left")
			KEY_D, KEY_RIGHT:
				_emit(&"right")
			KEY_W, KEY_UP, KEY_SPACE:
				_emit(&"up")
			KEY_S, KEY_DOWN:
				_emit(&"down")


func _emit(dir: StringName) -> void:
	if dir != &"none":
		swiped.emit(dir)
