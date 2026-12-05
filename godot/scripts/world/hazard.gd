extends Area3D
class_name Hazard

@export var kind: StringName = &"block"


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	if body is PlayerController:
		(body as PlayerController).hit_hazard(kind)
