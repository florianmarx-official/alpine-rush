extends Area3D
class_name Pickup

@export var kind: StringName = &"coin"
@export var amount: int = 1

var _base_y: float = 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	monitorable = true
	if kind == &"coin":
		add_to_group("coins")
	if get_node_or_null("ItemMesh") == null:
		ItemVisuals.attach(self, kind, amount)
	_base_y = position.y
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	if CurrencyCatalog.is_note(amount):
		rotate_y(1.2 * delta)
	else:
		rotate_y(2.8 * delta)
	position.y = _base_y + sin(Time.get_ticks_msec() * 0.006 + global_position.z) * 0.08


func _on_body(body: Node) -> void:
	if body is PlayerController:
		(body as PlayerController).collect(kind, amount)
		queue_free()
