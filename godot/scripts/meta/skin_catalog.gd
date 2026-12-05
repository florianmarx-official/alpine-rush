extends RefCounted
class_name SkinCatalog


class Outfit:
	var id: String
	var display_name: String
	var price: int
	var color: Color

	func _init(p_id: String, p_name: String, p_price: int, p_color: Color) -> void:
		id = p_id
		display_name = p_name
		price = p_price
		color = p_color


static func all() -> Array:
	return [
		Outfit.new("default_blue", "Default", 0, Color(0.25, 0.45, 0.95)),
		Outfit.new("alpine_red", "Alpine", 150, Color(0.90, 0.20, 0.22)),
		Outfit.new("neon_night", "Neon", 250, Color(0.70, 0.20, 1.00)),
		Outfit.new("penguin", "Penguin", 400, Color(0.12, 0.12, 0.16)),
		Outfit.new("yeti", "Yeti", 600, Color(0.92, 0.95, 1.00)),
		Outfit.new("gold", "Gold", 1200, Color(1.00, 0.78, 0.15)),
	]


static func find(id: String) -> Outfit:
	for skin in all():
		if skin.id == id:
			return skin
	return null
