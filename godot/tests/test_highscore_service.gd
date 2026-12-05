extends RefCounted
class_name TestHighscoreService


func run() -> Array:
	var failures: Array = []
	var path := "user://test_alpine_rush_highscore.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

	var store = load("res://scripts/meta/save_store.gd").new()
	store.configure(path)
	store.load_from_disk()
	var hs = load("res://scripts/meta/highscore_service.gd")
	if not hs.apply_run(store, 250):
		failures.append("first run should be a record")
	if store.high_distance != 250:
		failures.append("highscore 250 got %s" % store.high_distance)
	if hs.apply_run(store, 100):
		failures.append("lower score must not replace highscore")
	if store.high_distance != 250:
		failures.append("highscore stays 250")
	if not hs.apply_run(store, 400):
		failures.append("400 should beat 250")
	if store.high_distance != 400:
		failures.append("highscore 400 got %s" % store.high_distance)
	if store.best_runs.size() != 3:
		failures.append("best_runs should keep 3 runs, got %s" % store.best_runs.size())
	if int(store.best_runs[0].get("distance", 0)) != 400:
		failures.append("best run should be 400")

	var store2 = load("res://scripts/meta/save_store.gd").new()
	store2.configure(path)
	store2.load_from_disk()
	if store2.high_distance != 400:
		failures.append("highscore should persist, got %s" % store2.high_distance)

	DirAccess.remove_absolute(path)
	return failures
