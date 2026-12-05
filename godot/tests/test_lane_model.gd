extends RefCounted
class_name TestLaneModel


func run() -> Array:
	var failures: Array = []
	var lane = load("res://scripts/game/lane_model.gd").new()
	if lane.index != 1:
		failures.append("start lane should be 1 got %s" % lane.index)
	if not is_equal_approx(lane.x_position(), 0.0):
		failures.append("center x should be 0 got %s" % lane.x_position())
	if not lane.try_change(-1):
		failures.append("change to left should succeed")
	if lane.index != 0:
		failures.append("left lane should be 0 got %s" % lane.index)
	if not is_equal_approx(lane.x_position(), -2.2):
		failures.append("left x should be -2.2 got %s" % lane.x_position())
	if lane.try_change(-1):
		failures.append("cannot leave leftmost lane")
	if lane.index != 0:
		failures.append("still leftmost after blocked change")
	if not lane.try_change(1):
		failures.append("back to center should succeed")
	if lane.index != 1:
		failures.append("center after right from left")
	if not lane.try_change(1):
		failures.append("change to right should succeed")
	if not is_equal_approx(lane.x_position(), 2.2):
		failures.append("right x should be 2.2 got %s" % lane.x_position())
	if lane.try_change(1):
		failures.append("cannot leave rightmost lane")
	return failures
