extends RefCounted
class_name TestRunScore


func run() -> Array:
	var failures: Array = []
	var score = load("res://scripts/game/run_score.gd").new()
	score.tick(0.5, 14.0)
	if not is_equal_approx(score.distance, 7.0):
		failures.append("tick distance expected 7 got %s" % score.distance)
	score.add_coins(5)
	if score.coins != 5:
		failures.append("add_coins x1 expected 5 got %s" % score.coins)
	score.set_multiplier(2)
	score.add_coins(5)
	if score.coins != 15:
		failures.append("add_coins x2 expected 15 got %s" % score.coins)
	score.reset()
	if score.distance != 0.0 or score.coins != 0 or score.multiplier != 1:
		failures.append("reset should clear distance/coins and restore multiplier 1")
	return failures
