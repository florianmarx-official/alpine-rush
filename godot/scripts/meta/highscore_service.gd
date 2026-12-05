extends RefCounted
class_name HighscoreService


static func apply_run(store: SaveStore, distance_meters: int, coins: int = 0, play: PlayGamesBridge = null) -> bool:
	var is_record := store.set_high_distance(distance_meters)
	store.record_run(distance_meters, coins)
	store.save_to_disk()
	if play:
		play.submit_distance(maxi(store.high_distance, distance_meters))
	return is_record
