extends RefCounted
class_name SwipeDetector

const MIN_PX := 40.0


func classify(from: Vector2, to: Vector2) -> StringName:
	var d := to - from
	if d.length() < MIN_PX:
		return &"none"
	if absf(d.x) > absf(d.y):
		return &"right" if d.x > 0.0 else &"left"
	return &"down" if d.y > 0.0 else &"up"
