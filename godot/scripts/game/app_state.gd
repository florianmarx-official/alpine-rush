extends Node

var store := SaveStore.new()
var missions := MissionTracker.new()
var shop := ShopService.new()
var play: PlayGamesBridge


func _ready() -> void:
	store.load_from_disk()
	missions.from_save(store.missions)
	shop.configure(store)
	play = PlayGamesBridge.new()
	add_child(play)
	play.sign_in()


func persist_missions() -> void:
	store.missions = missions.to_save()
	store.save_to_disk()


func finish_run(distance: int, coins: int, stats: Dictionary) -> Dictionary:
	store.add_coins(coins)
	store.lifetime_slides += int(stats.get("slides", 0))
	store.lifetime_magnets += int(stats.get("magnets", 0))
	store.lifetime_boosts += int(stats.get("boosts", 0))
	var record := HighscoreService.apply_run(store, distance, coins, play)
	var reward := 0
	reward += missions.record("coins", coins)
	reward += missions.record("distance", distance)
	reward += missions.record("magnets", int(stats.get("magnets", 0)))
	reward += missions.record("slides", int(stats.get("slides", 0)))
	reward += missions.record("boosts", int(stats.get("boosts", 0)))
	reward += missions.record("shields", int(stats.get("shields", 0)))
	if reward > 0:
		store.add_coins(reward)
	missions.refresh_if_all_complete()
	persist_missions()
	var new_achs := AchievementService.evaluate_run(store, distance, coins, stats, play)
	return {
		"record": record,
		"mission_reward": reward,
		"high_distance": store.high_distance,
		"new_achievements": new_achs,
	}
