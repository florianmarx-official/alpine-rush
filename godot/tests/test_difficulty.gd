extends RefCounted
class_name TestDifficulty


func run() -> Array:
	var failures: Array = []
	var d = load("res://scripts/game/difficulty.gd").new()
	if not is_equal_approx(d.speed_at(0.0), 14.0):
		failures.append("speed_at 0 expected 14 got %s" % d.speed_at(0.0))
	var mid: float = d.speed_at(90.0)
	if mid < 14.0 or mid > 28.0:
		failures.append("speed_at 90 should be between 14 and 28 got %s" % mid)
	if not is_equal_approx(d.speed_at(90.0), 28.0):
		failures.append("speed_at 90 expected 28 got %s" % d.speed_at(90.0))
	if not is_equal_approx(d.speed_at(999.0), 28.0):
		failures.append("speed_at 999 expected 28 got %s" % d.speed_at(999.0))
	if d.tier_at(0.0) != 0:
		failures.append("tier 0 at start")
	if d.tier_at(30.0) != 1:
		failures.append("tier 1 at 30s")
	if d.tier_at(60.0) != 2:
		failures.append("tier 2 at 60s")
	var safe_z: float = d.intro_safe_until_z()
	if not is_equal_approx(safe_z, 4.0 + 14.0 * 5.0):
		failures.append("intro safe z expected 74 got %s" % safe_z)
	if safe_z < 70.0 or safe_z > 80.0:
		failures.append("intro safe window should cover ~5s of travel")
	return failures
