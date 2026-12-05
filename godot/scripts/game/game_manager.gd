extends Node
class_name GameManager

@export var player_path: NodePath
@export var spawner_path: NodePath
@export var hud_path: NodePath
@export var recap_path: NodePath
@export var pause_path: NodePath

var score := RunScore.new()
var difficulty := Difficulty.new()
var elapsed: float = 0.0
var running: bool = false
var stats := {"magnets": 0, "slides": 0, "boosts": 0, "shields": 0}

var _player: PlayerController
var _spawner: ChunkSpawner
var _hud: CanvasLayer
var _recap: Control
var _pause: Control


func _ready() -> void:
	_player = get_node_or_null(player_path)
	_spawner = get_node_or_null(spawner_path)
	_hud = get_node_or_null(hud_path)
	_recap = get_node_or_null(recap_path)
	_pause = get_node_or_null(pause_path)
	if _player:
		_player.apply_skin(AppState.store.equipped_skin)
		_player.crashed.connect(_on_crash)
		_player.picked_up.connect(_on_pickup)
		_player.slid.connect(func() -> void: stats["slides"] = int(stats["slides"]) + 1)
		var swipe := get_parent().get_node_or_null("SwipeInput")
		if swipe:
			swipe.swiped.connect(_player.apply_swipe)
	if _recap:
		_recap.visible = false
	if _pause:
		_pause.visible = false
	start_run()


func _process(delta: float) -> void:
	if not running or _player == null or not _player.alive:
		return
	elapsed += delta
	var speed := difficulty.speed_at(elapsed)
	_player.run_speed = speed
	if _spawner:
		_spawner.current_tier = difficulty.tier_at(elapsed)
	score.set_multiplier(2 if _player.multiplier_time > 0.0 else 1)
	score.tick(delta, _player.run_speed * (1.35 if _player.has_boost else 1.0))
	if _hud and _hud.has_method("update_run"):
		_hud.update_run(score, _player)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()


func start_run() -> void:
	running = true
	elapsed = 0.0
	score.reset()
	stats = {"magnets": 0, "slides": 0, "boosts": 0, "shields": 0}
	get_tree().paused = false


func toggle_pause() -> void:
	if not running:
		return
	var paused := not get_tree().paused
	get_tree().paused = paused
	if _pause:
		_pause.visible = paused


func resume() -> void:
	get_tree().paused = false
	if _pause:
		_pause.visible = false


func give_up() -> void:
	get_tree().paused = false
	if _player and _player.alive:
		_player._crash()


func retry() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func go_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func go_shop() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/shop.tscn")


func _on_pickup(kind: StringName, amount: int = 1) -> void:
	match kind:
		&"coin":
			score.add_coins(maxi(amount, 1))
		&"magnet":
			stats["magnets"] = int(stats["magnets"]) + 1
		&"boost":
			stats["boosts"] = int(stats["boosts"]) + 1
		&"shield":
			stats["shields"] = int(stats["shields"]) + 1


func _on_crash() -> void:
	running = false
	var meters := int(score.distance)
	var result := AppState.finish_run(meters, score.coins, stats)
	if _recap and _recap.has_method("show_recap"):
		_recap.show_recap(meters, score.coins, result)
