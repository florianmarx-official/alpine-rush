extends RefCounted
class_name CurrencyCatalog

## Coins 1/2/5 and notes 10/20/50. Higher value = rarer.
const TABLE := [
	{"amount": 1, "weight": 48, "note": false, "tex": "res://assets/ui/coin_1.png"},
	{"amount": 2, "weight": 26, "note": false, "tex": "res://assets/ui/coin_2.png"},
	{"amount": 5, "weight": 14, "note": false, "tex": "res://assets/ui/coin_5.png"},
	{"amount": 10, "weight": 8, "note": true, "tex": "res://assets/ui/note_10.png"},
	{"amount": 20, "weight": 3, "note": true, "tex": "res://assets/ui/note_20.png"},
	{"amount": 50, "weight": 1, "note": true, "tex": "res://assets/ui/note_50.png"},
]


static func roll(rng: RandomNumberGenerator, intro: bool = false) -> Dictionary:
	var pool: Array = []
	for row in TABLE:
		if intro and int(row.amount) > 2:
			continue
		pool.append(row)
	var total := 0
	for row in pool:
		total += int(row.weight)
	var pick := rng.randi_range(1, maxi(total, 1))
	var acc := 0
	for row in pool:
		acc += int(row.weight)
		if pick <= acc:
			return row
	return TABLE[0]


static func texture_path(amount: int) -> String:
	for row in TABLE:
		if int(row.amount) == amount:
			return str(row.tex)
	return str(TABLE[0].tex)


static func is_note(amount: int) -> bool:
	return amount >= 10
