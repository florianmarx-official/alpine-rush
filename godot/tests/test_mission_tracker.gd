extends RefCounted
class_name TestMissionTracker


func run() -> Array:
	var failures: Array = []
	var tracker = load("res://scripts/meta/mission_tracker.gd").new()
	tracker.seed_rng(1)
	tracker.ensure_active()
	if tracker.active.size() != 3:
		failures.append("ensure_active should create 3 missions got %s" % tracker.active.size())

	var ids := {}
	for m in tracker.active:
		if ids.has(m.id):
			failures.append("duplicate mission %s" % m.id)
		ids[m.id] = true

	var coins_mission = _find_or_force_coins(tracker)
	if coins_mission == null:
		failures.append("could not force collect_coins mission")
		return failures

	var reward: int = coins_mission.reward
	var completed: int = tracker.record("coins", 50)
	if completed != 0:
		failures.append("50 coins should not complete 200 target")
	if coins_mission.progress != 50:
		failures.append("progress expected 50 got %s" % coins_mission.progress)
	completed = tracker.record("coins", 200)
	if completed != reward:
		failures.append("complete reward expected %s got %s" % [reward, completed])
	if not coins_mission.complete:
		failures.append("mission should be complete")
	if tracker.completed_count() != 1:
		failures.append("completed_count expected 1")

	for m in tracker.active:
		if not m.complete:
			m.progress = m.target
			m.complete = true
	var before_ids: Array = []
	for m in tracker.active:
		before_ids.append(m.id)
	tracker.refresh_if_all_complete()
	if tracker.active.size() != 3:
		failures.append("refresh should keep 3 missions")
	var same := true
	for i in range(3):
		if tracker.active[i].id != before_ids[i] or tracker.active[i].complete:
			same = false
			break
	if same:
		failures.append("refresh should replace completed set")
	return failures


func _find_or_force_coins(tracker):
	for m in tracker.active:
		if m.type == "coins":
			return m
	tracker.active[0] = tracker.make_mission("collect_coins")
	return tracker.active[0]
