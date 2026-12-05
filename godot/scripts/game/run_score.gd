extends RefCounted
class_name RunScore

var distance: float = 0.0
var coins: int = 0
var multiplier: int = 1


func tick(delta: float, speed: float) -> void:
	distance += speed * delta


func add_coins(amount: int) -> void:
	coins += amount * multiplier


func set_multiplier(m: int) -> void:
	multiplier = maxi(1, m)


func reset() -> void:
	distance = 0.0
	coins = 0
	multiplier = 1
