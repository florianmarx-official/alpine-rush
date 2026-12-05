extends RefCounted
class_name MissionTracker

class Mission:
	var id: String
	var type: String
	var target: int
	var reward: int
	var label: String
	var progress: int = 0
	var complete: bool = false

	func to_dict() -> Dictionary:
		return {
			"id": id,
			"type": type,
			"target": target,
			"reward": reward,
			"label": label,
			"progress": progress,
			"complete": complete,
		}

	static func from_dict(data: Dictionary) -> Mission:
		var m := Mission.new()
		m.id = str(data.get("id", ""))
		m.type = str(data.get("type", ""))
		m.target = int(data.get("target", 0))
		m.reward = int(data.get("reward", 0))
		m.label = str(data.get("label", ""))
		m.progress = int(data.get("progress", 0))
		m.complete = bool(data.get("complete", false))
		return m


const POOL := [
	{"id": "collect_coins", "type": "coins", "target": 200, "reward": 80, "label": "Sammle 200 Münzen"},
	{"id": "travel_far", "type": "distance", "target": 500, "reward": 80, "label": "Fahre 500 m"},
	{"id": "pick_magnets", "type": "magnets", "target": 3, "reward": 60, "label": "Finde 3 Magnete"},
	{"id": "slide_banners", "type": "slides", "target": 10, "reward": 60, "label": "Ducke 10-mal"},
	{"id": "survive_boost", "type": "boosts", "target": 2, "reward": 70, "label": "Nutze 2 Powder Boosts"},
	{"id": "pickup_shields", "type": "shields", "target": 3, "reward": 60, "label": "Finde 3 Schilde"},
]

var active: Array = []
var _rng := RandomNumberGenerator.new()


func seed_rng(seed: int) -> void:
	_rng.seed = seed


func ensure_active() -> void:
	if active.size() == 3:
		return
	active.clear()
	_pick_three()


func make_mission(id: String) -> Mission:
	for entry in POOL:
		if entry["id"] == id:
			return _from_pool(entry)
	return null


func record(stat_type: String, amount: int) -> int:
	var rewarded := 0
	for m in active:
		if m.complete or m.type != stat_type:
			continue
		m.progress = mini(m.target, m.progress + amount)
		if m.progress >= m.target:
			m.complete = true
			rewarded += m.reward
	return rewarded


func completed_count() -> int:
	var n := 0
	for m in active:
		if m.complete:
			n += 1
	return n


func refresh_if_all_complete() -> void:
	if active.is_empty():
		ensure_active()
		return
	for m in active:
		if not m.complete:
			return
	active.clear()
	_pick_three()


func to_save() -> Array:
	var out: Array = []
	for m in active:
		out.append(m.to_dict())
	return out


func from_save(data: Array) -> void:
	active.clear()
	for item in data:
		if typeof(item) == TYPE_DICTIONARY:
			active.append(Mission.from_dict(item))
	if active.size() != 3:
		active.clear()
		ensure_active()


func _pick_three() -> void:
	var pool := POOL.duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	for i in range(mini(3, pool.size())):
		active.append(_from_pool(pool[i]))


func _from_pool(entry: Dictionary) -> Mission:
	var m := Mission.new()
	m.id = entry["id"]
	m.type = entry["type"]
	m.target = entry["target"]
	m.reward = entry["reward"]
	m.label = entry["label"]
	return m
