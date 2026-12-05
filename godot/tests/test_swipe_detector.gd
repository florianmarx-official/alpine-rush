extends RefCounted
class_name TestSwipeDetector


func run() -> Array:
	var failures: Array = []
	var s = load("res://scripts/game/swipe_detector.gd").new()
	if s.classify(Vector2(0, 0), Vector2(10, 0)) != &"none":
		failures.append("short swipe should be none")
	if s.classify(Vector2(0, 0), Vector2(80, 10)) != &"right":
		failures.append("right swipe")
	if s.classify(Vector2(80, 0), Vector2(0, 10)) != &"left":
		failures.append("left swipe")
	if s.classify(Vector2(0, 80), Vector2(10, 0)) != &"up":
		failures.append("up swipe")
	if s.classify(Vector2(0, 0), Vector2(10, 80)) != &"down":
		failures.append("down swipe")
	return failures
