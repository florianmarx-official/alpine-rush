extends Area3D
class_name JumpRamp

const LAUNCH := 13.0

var _fired := false


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	if _fired:
		return
	if body is PlayerController:
		_fired = true
		(body as PlayerController).launch_from_ramp(LAUNCH)
