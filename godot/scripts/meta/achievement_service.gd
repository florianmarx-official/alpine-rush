extends RefCounted
class_name AchievementService

## Local + Play Games achievements. IDs match PlayGamesConfig keys.


static func catalog() -> Array:
	return [
		{"id": "first_ride", "title": "Erste Abfahrt", "desc": "Beende deinen ersten Run.", "play": PlayGamesConfig.ACH_FIRST_RIDE},
		{"id": "coins_50", "title": "Münzsammler", "desc": "Sammle 50 Münzen in einem Run.", "play": PlayGamesConfig.ACH_COINS_50},
		{"id": "coins_200", "title": "Schatzjäger", "desc": "Sammle 200 Münzen in einem Run.", "play": PlayGamesConfig.ACH_COINS_200},
		{"id": "distance_100", "title": "100 Meter", "desc": "Fahre mindestens 100 m in einem Run.", "play": PlayGamesConfig.ACH_DISTANCE_100},
		{"id": "distance_500", "title": "500 Meter", "desc": "Fahre mindestens 500 m in einem Run.", "play": PlayGamesConfig.ACH_DISTANCE_500},
		{"id": "distance_1000", "title": "Kilometer-Rush", "desc": "Fahre mindestens 1000 m in einem Run.", "play": PlayGamesConfig.ACH_DISTANCE_1000},
		{"id": "first_magnet", "title": "Magnetisch", "desc": "Sammle deinen ersten Magneten.", "play": PlayGamesConfig.ACH_FIRST_MAGNET},
		{"id": "first_boost", "title": "Speed!", "desc": "Nutze deinen ersten Boost.", "play": PlayGamesConfig.ACH_FIRST_BOOST},
		{"id": "slide_10", "title": "Duckmeister", "desc": "Ducke dich 10-mal in einem Run.", "play": PlayGamesConfig.ACH_SLIDE_10},
		{"id": "buy_skin", "title": "Neuer Look", "desc": "Kaufe ein Skin im Shop.", "play": PlayGamesConfig.ACH_BUY_SKIN},
	]


static func unlock(store: SaveStore, local_id: String, play: PlayGamesBridge = null) -> bool:
	if store.has_achievement(local_id):
		return false
	store.unlock_achievement(local_id)
	store.save_to_disk()
	if play:
		for item in catalog():
			if item.id == local_id:
				play.unlock_achievement(str(item.play))
				break
	return true


static func evaluate_run(store: SaveStore, distance: int, coins: int, stats: Dictionary, play: PlayGamesBridge = null) -> Array:
	var freshly: Array = []
	var magnets := int(stats.get("magnets", 0))
	var boosts := int(stats.get("boosts", 0))
	var slides := int(stats.get("slides", 0))
	var checks := {
		"first_ride": store.lifetime_rides >= 1,
		"coins_50": coins >= 50,
		"coins_200": coins >= 200,
		"distance_100": distance >= 100,
		"distance_500": distance >= 500,
		"distance_1000": distance >= 1000,
		"first_magnet": magnets > 0 or store.lifetime_magnets > 0,
		"first_boost": boosts > 0 or store.lifetime_boosts > 0,
		"slide_10": slides >= 10,
	}
	for local_id in checks.keys():
		if checks[local_id] and unlock(store, local_id, play):
			freshly.append(local_id)
	return freshly
