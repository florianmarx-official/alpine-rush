extends RefCounted
class_name TestCurrencyCatalog


func run() -> Array:
	var failures: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var counts := {1: 0, 2: 0, 5: 0, 10: 0, 20: 0, 50: 0}
	for i in 10000:
		var row: Dictionary = CurrencyCatalog.roll(rng, false)
		var amt := int(row.amount)
		if not counts.has(amt):
			failures.append("unknown amount %s" % amt)
			continue
		counts[amt] = int(counts[amt]) + 1
	if int(counts[1]) < int(counts[2]):
		failures.append("1 should be more common than 2")
	if int(counts[2]) < int(counts[5]):
		failures.append("2 should be more common than 5")
	if int(counts[5]) < int(counts[10]):
		failures.append("5 should be more common than 10")
	if int(counts[10]) < int(counts[20]):
		failures.append("10 should be more common than 20")
	if int(counts[20]) < int(counts[50]):
		failures.append("20 should be more common than 50")
	if int(counts[50]) == 0:
		failures.append("50 should appear in 10k rolls")
	for i in 400:
		var intro: Dictionary = CurrencyCatalog.roll(rng, true)
		if int(intro.amount) > 2:
			failures.append("intro must only spawn 1 or 2")
			break
	if CurrencyCatalog.is_note(10) == false or CurrencyCatalog.is_note(5):
		failures.append("note classification")
	return failures
