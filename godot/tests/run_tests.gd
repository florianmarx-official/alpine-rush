extends SceneTree


func _init() -> void:
	var all_failures: Array = []
	var suites: Array = [
		"res://tests/test_lane_model.gd",
		"res://tests/test_run_score.gd",
		"res://tests/test_difficulty.gd",
		"res://tests/test_swipe_detector.gd",
		"res://tests/test_save_store.gd",
		"res://tests/test_shop_service.gd",
		"res://tests/test_mission_tracker.gd",
		"res://tests/test_highscore_service.gd",
		"res://tests/test_currency_catalog.gd",
	]
	for path in suites:
		if not ResourceLoader.exists(path):
			all_failures.append("%s: missing" % path)
			continue
		var script = load(path)
		if script == null:
			all_failures.append("%s: failed to load" % path)
			continue
		var suite = script.new()
		if suite == null or not suite.has_method("run"):
			all_failures.append("%s: no run()" % path)
			continue
		var fails: Array = suite.run()
		for f in fails:
			all_failures.append("%s: %s" % [path, f])
	if all_failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("TEST FAILURES:")
		for f in all_failures:
			print(" - ", f)
		quit(1)
