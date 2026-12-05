extends RefCounted
class_name LaneModel

const LANE_X := [-2.2, 0.0, 2.2]

var index: int = 1


func try_change(dir: int) -> bool:
	var next := clampi(index + dir, 0, 2)
	if next == index:
		return false
	index = next
	return true


func x_position() -> float:
	return LANE_X[index]
