extends Node3D
class_name RiderVisual

const STAND_GLB := "res://assets/models/rider_stand.glb"
const SLIDE_GLB := "res://assets/models/rider_slide.glb"
const JUMP_GLB := "res://assets/models/rider_jump.glb"

var jacket_mats: Array[StandardMaterial3D] = []
var _stand: Node
var _slide: Node
var _jump: Node
var _sliding := false
var _jumping := false


func rebuild(_jacket: Color) -> void:
	for child in get_children():
		child.queue_free()
	jacket_mats.clear()
	rotation_degrees = Vector3.ZERO
	scale = Vector3.ONE
	position = Vector3.ZERO
	_stand = _spawn(STAND_GLB, "Stand")
	_slide = _spawn(SLIDE_GLB, "Slide")
	_jump = _spawn(JUMP_GLB, "Jump")
	_sliding = false
	_jumping = false
	_apply_visibility()


func set_slide(on: bool) -> void:
	_sliding = on
	if on:
		_jumping = false
	_apply_visibility()


func set_jump(on: bool) -> void:
	_jumping = on
	if on:
		_sliding = false
	_apply_visibility()


func _apply_visibility() -> void:
	if _stand:
		_stand.visible = not _sliding and not _jumping
	if _slide:
		_slide.visible = _sliding
	if _jump:
		_jump.visible = _jumping and not _sliding


func recolor_jacket(_color: Color) -> void:
	pass


func _spawn(path: String, node_name: String) -> Node:
	if not ResourceLoader.exists(path):
		push_warning("Missing %s" % path)
		return null
	var packed: PackedScene = load(path)
	if packed == null:
		return null
	var inst := packed.instantiate()
	inst.name = node_name
	add_child(inst)
	return inst
