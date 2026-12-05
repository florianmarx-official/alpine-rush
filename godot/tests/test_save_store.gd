extends RefCounted
class_name TestSaveStore


func run() -> Array:
	var failures: Array = []
	var path := "user://test_alpine_rush_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

	var store = load("res://scripts/meta/save_store.gd").new()
	store.configure(path)
	store.load_from_disk()
	if store.coins != 0:
		failures.append("default coins 0")
	if store.high_distance != 0:
		failures.append("default high_distance 0")
	if store.equipped_skin != "default_blue":
		failures.append("default skin")
	if store.owned_skins != ["default_blue"]:
		failures.append("default owned")

	store.add_coins(50)
	store.set_high_distance(120)
	store.save_to_disk()

	var store2 = load("res://scripts/meta/save_store.gd").new()
	store2.configure(path)
	store2.load_from_disk()
	if store2.coins != 50:
		failures.append("persist coins got %s" % store2.coins)
	if store2.high_distance != 120:
		failures.append("persist high_distance got %s" % store2.high_distance)
	if store2.equipped_skin != "default_blue":
		failures.append("persist equipped")
	if store2.set_display_name("x".repeat(30)).length() != 24:
		failures.append("name max 24")
	if store2.set_display_name("  Flo   Marx  ") != "Flo Marx":
		failures.append("name collapse spaces")
	if store2.set_display_name("   ") != "Flo Marx":
		failures.append("blank name keeps previous")
	store2.save_to_disk()
	var named = load("res://scripts/meta/save_store.gd").new()
	named.configure(path)
	named.load_from_disk()
	if named.player_label() != "Flo Marx":
		failures.append("persist display name")

	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("NOT_JSON{{{")
	f.close()
	var store3 = load("res://scripts/meta/save_store.gd").new()
	store3.configure(path)
	store3.load_from_disk()
	if store3.coins != 0 or store3.equipped_skin != "default_blue":
		failures.append("corrupt should yield defaults")

	DirAccess.remove_absolute(path)
	return failures
