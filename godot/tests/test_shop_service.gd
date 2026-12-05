extends RefCounted
class_name TestShopService


func run() -> Array:
	var failures: Array = []
	var path := "user://test_alpine_rush_shop.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

	var store = load("res://scripts/meta/save_store.gd").new()
	store.configure(path)
	store.load_from_disk()
	store.coins = 100
	var shop = load("res://scripts/meta/shop_service.gd").new()
	shop.configure(store)
	if shop.buy("alpine_red"):
		failures.append("buy alpine_red with 100 should fail")
	store.coins = 200
	if not shop.buy("alpine_red"):
		failures.append("buy alpine_red with 200 should succeed")
	if store.coins != 50:
		failures.append("coins after buy expected 50 got %s" % store.coins)
	if not store.owns("alpine_red"):
		failures.append("owned after buy")
	if not shop.equip("alpine_red"):
		failures.append("equip owned skin")
	if store.equipped_skin != "alpine_red":
		failures.append("equipped alpine_red")
	if shop.equip("gold"):
		failures.append("cannot equip unowned gold")
	if shop.buy("missing_skin"):
		failures.append("unknown skin cannot be bought")

	DirAccess.remove_absolute(path)
	return failures
