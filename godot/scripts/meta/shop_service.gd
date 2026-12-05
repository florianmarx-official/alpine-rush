extends RefCounted
class_name ShopService

var _store: SaveStore


func configure(store: SaveStore) -> void:
	_store = store


func buy(skin_id: String) -> bool:
	var skin = SkinCatalog.find(skin_id)
	if skin == null or _store == null:
		return false
	if _store.owns(skin_id):
		return false
	if _store.coins < skin.price:
		return false
	_store.add_coins(-skin.price)
	_store.grant_skin(skin_id)
	_store.save_to_disk()
	return true


func equip(skin_id: String) -> bool:
	if _store == null or not _store.owns(skin_id):
		return false
	_store.equipped_skin = skin_id
	_store.save_to_disk()
	return true
