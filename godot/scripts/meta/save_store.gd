extends RefCounted
class_name SaveStore

var _path: String = "user://save.json"
var coins: int = 0
var high_distance: int = 0
var owned_skins: Array = ["default_blue"]
var equipped_skin: String = "default_blue"
var missions: Array = []
var best_runs: Array = []
var unlocked: Array = []
var lifetime_rides: int = 0
var lifetime_coins: int = 0
var lifetime_slides: int = 0
var lifetime_magnets: int = 0
var lifetime_boosts: int = 0
var privacy_accepted: bool = false
var age_confirmed: bool = false
var online_opt_in: bool = false
var google_uid: String = ""
var google_name: String = ""
var display_name: String = ""
var firebase_uid: String = ""
var firebase_refresh: String = ""


func configure(path: String) -> void:
	_path = path


func load_from_disk() -> void:
	_apply_defaults()
	if not FileAccess.file_exists(_path):
		return
	var f := FileAccess.open(_path, FileAccess.READ)
	if f == null:
		return
	var json := JSON.new()
	var err := json.parse(f.get_as_text())
	f.close()
	if err != OK or typeof(json.data) != TYPE_DICTIONARY:
		_apply_defaults()
		return
	var data: Dictionary = json.data
	coins = int(data.get("coins", 0))
	high_distance = int(data.get("high_distance", 0))
	equipped_skin = str(data.get("equipped_skin", "default_blue"))
	var owned: Variant = data.get("owned_skins", ["default_blue"])
	if typeof(owned) == TYPE_ARRAY:
		owned_skins = owned.duplicate()
	else:
		owned_skins = ["default_blue"]
	if not owned_skins.has("default_blue"):
		owned_skins.insert(0, "default_blue")
	var saved_missions: Variant = data.get("missions", [])
	missions = saved_missions.duplicate() if typeof(saved_missions) == TYPE_ARRAY else []
	var runs: Variant = data.get("best_runs", [])
	best_runs = runs.duplicate() if typeof(runs) == TYPE_ARRAY else []
	var ach: Variant = data.get("unlocked", [])
	unlocked = ach.duplicate() if typeof(ach) == TYPE_ARRAY else []
	lifetime_rides = int(data.get("lifetime_rides", 0))
	lifetime_coins = int(data.get("lifetime_coins", 0))
	lifetime_slides = int(data.get("lifetime_slides", 0))
	lifetime_magnets = int(data.get("lifetime_magnets", 0))
	lifetime_boosts = int(data.get("lifetime_boosts", 0))
	privacy_accepted = bool(data.get("privacy_accepted", false))
	age_confirmed = bool(data.get("age_confirmed", false))
	online_opt_in = bool(data.get("online_opt_in", false))
	google_uid = str(data.get("google_uid", ""))
	google_name = str(data.get("google_name", ""))
	display_name = str(data.get("display_name", ""))
	firebase_uid = str(data.get("firebase_uid", ""))
	firebase_refresh = str(data.get("firebase_refresh", ""))


func save_to_disk() -> void:
	var data := {
		"coins": coins,
		"high_distance": high_distance,
		"owned_skins": owned_skins,
		"equipped_skin": equipped_skin,
		"missions": missions,
		"best_runs": best_runs,
		"unlocked": unlocked,
		"lifetime_rides": lifetime_rides,
		"lifetime_coins": lifetime_coins,
		"lifetime_slides": lifetime_slides,
		"lifetime_magnets": lifetime_magnets,
		"lifetime_boosts": lifetime_boosts,
		"privacy_accepted": privacy_accepted,
		"age_confirmed": age_confirmed,
		"online_opt_in": online_opt_in,
		"google_uid": google_uid,
		"google_name": google_name,
		"display_name": display_name,
		"firebase_uid": firebase_uid,
		"firebase_refresh": firebase_refresh,
	}
	var f := FileAccess.open(_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()


func add_coins(amount: int) -> void:
	coins = maxi(0, coins + amount)


func set_high_distance(distance: int) -> bool:
	if distance <= high_distance:
		return false
	high_distance = distance
	return true


func owns(skin_id: String) -> bool:
	return owned_skins.has(skin_id)


func grant_skin(skin_id: String) -> void:
	if not owned_skins.has(skin_id):
		owned_skins.append(skin_id)


func record_run(distance: int, run_coins: int) -> void:
	lifetime_rides += 1
	lifetime_coins += maxi(0, run_coins)
	var entry := {
		"distance": distance,
		"coins": run_coins,
		"at": Time.get_datetime_string_from_system(),
	}
	best_runs.append(entry)
	best_runs.sort_custom(func(a, b) -> bool:
		return int(a.get("distance", 0)) > int(b.get("distance", 0))
	)
	if best_runs.size() > 10:
		best_runs = best_runs.slice(0, 10)


func has_achievement(id: String) -> bool:
	return unlocked.has(id)


func unlock_achievement(id: String) -> void:
	if not unlocked.has(id):
		unlocked.append(id)


func _apply_defaults() -> void:
	coins = 0
	high_distance = 0
	owned_skins = ["default_blue"]
	equipped_skin = "default_blue"
	missions = []
	best_runs = []
	unlocked = []
	lifetime_rides = 0
	lifetime_coins = 0
	lifetime_slides = 0
	lifetime_magnets = 0
	lifetime_boosts = 0
	privacy_accepted = false
	age_confirmed = false
	online_opt_in = false
	google_uid = ""
	google_name = ""
	display_name = ""
	firebase_uid = ""
	firebase_refresh = ""


func player_label() -> String:
	var custom := display_name.strip_edges()
	if not custom.is_empty():
		return custom
	var google := google_name.strip_edges()
	if not google.is_empty():
		return google
	return "Rider"


func set_display_name(raw: String) -> String:
	var cleaned := raw.strip_edges().replace("\n", " ").replace("\t", " ")
	while cleaned.contains("  "):
		cleaned = cleaned.replace("  ", " ")
	if cleaned.length() > 24:
		cleaned = cleaned.substr(0, 24).strip_edges()
	if cleaned.is_empty():
		return player_label()
	display_name = cleaned
	return display_name
