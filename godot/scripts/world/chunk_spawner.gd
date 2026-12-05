extends Node3D
class_name ChunkSpawner

const KEEP := 5

@export var player_path: NodePath

var current_tier: int = 0
var _rng := RandomNumberGenerator.new()
var _chunks: Array[SlopeChunk] = []
var _next_z: float = 0.0
var _player: Node3D


func _ready() -> void:
	_rng.randomize()
	if player_path != NodePath(""):
		_player = get_node_or_null(player_path)
	for i in range(KEEP):
		_spawn_next()


func _process(_delta: float) -> void:
	if _player == null:
		return
	while _chunks.size() > 0 and _player.global_position.z > _chunks[0].origin_z + SlopeChunk.LENGTH + 12.0:
		var old: SlopeChunk = _chunks.pop_front()
		old.queue_free()
		_spawn_next()


func _spawn_next() -> void:
	var chunk := SlopeChunk.new()
	chunk.origin_z = _next_z
	chunk.position.z = _next_z
	add_child(chunk)
	var safe_z := Difficulty.new().intro_safe_until_z()
	chunk.populate(current_tier, _rng, safe_z)
	_chunks.append(chunk)
	_next_z += SlopeChunk.LENGTH
