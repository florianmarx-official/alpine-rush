extends CharacterBody3D
class_name PlayerController

signal crashed
signal picked_up(kind: StringName, amount: int)
signal slid

const GRAVITY := 24.0
const JUMP_VELOCITY := 9.5
const SLIDE_SECONDS := 0.7
const LANE_LERP := 14.0
const MAGNET_RADIUS := 6.0

var lane := LaneModel.new()
var run_speed: float = Difficulty.BASE_SPEED
var alive: bool = true
var sliding: bool = false
var jumping: bool = false
var has_shield: bool = false
var has_magnet: bool = false
var has_boost: bool = false
var magnet_time: float = 0.0
var boost_time: float = 0.0
var multiplier_time: float = 0.0

@onready var collision: CollisionShape3D = $CollisionShape3D
@onready var rider: RiderVisual = $Visual
@onready var camera: Camera3D = $Camera3D

var _stand_height := 1.6
var _slide_left := 0.0
var _air_lock := 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	if rider:
		rider.rebuild(Color.WHITE)
	_aim_camera()


func apply_skin(id: String) -> void:
	var skin = SkinCatalog.find(id)
	if skin == null or rider == null:
		return
	if id == "default_blue":
		rider.recolor_jacket(Color.WHITE)
	else:
		rider.recolor_jacket(skin.color)


func apply_swipe(dir: StringName) -> void:
	if not alive:
		return
	match dir:
		&"left":
			lane.try_change(1)
		&"right":
			lane.try_change(-1)
		&"up":
			if is_on_floor() and not sliding:
				_begin_jump(JUMP_VELOCITY)
		&"down":
			if not sliding:
				sliding = true
				_slide_left = SLIDE_SECONDS
				_set_slide_pose(true)
				slid.emit()


func launch_from_ramp(boost: float = 13.0) -> void:
	if not alive or _air_lock > 0.0:
		return
	if sliding:
		sliding = false
		_slide_left = 0.0
		_set_slide_pose(false)
	if global_position.y < 0.65:
		global_position.y = 0.65
	_air_lock = 0.4
	_begin_jump(boost)


func _begin_jump(up_speed: float) -> void:
	velocity.y = up_speed
	jumping = true
	if rider:
		rider.set_jump(true)


func hit_hazard(kind: StringName) -> void:
	if not alive:
		return
	if has_boost:
		return
	var avoided := false
	match kind:
		&"jump":
			avoided = jumping
		&"slide":
			avoided = sliding
		&"block":
			avoided = false
		_:
			avoided = false
	if avoided:
		return
	if has_shield:
		has_shield = false
		_flash_body(Color.WHITE)
		return
	_crash()


func collect(kind: StringName, amount: int = 1) -> void:
	if not alive:
		return
	match kind:
		&"magnet":
			has_magnet = true
			magnet_time = 8.0
		&"shield":
			has_shield = true
		&"multiplier":
			multiplier_time = 10.0
		&"boost":
			has_boost = true
			boost_time = 5.0
	picked_up.emit(kind, amount)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	if magnet_time > 0.0:
		magnet_time -= delta
		if magnet_time <= 0.0:
			has_magnet = false
	if boost_time > 0.0:
		boost_time -= delta
		if boost_time <= 0.0:
			has_boost = false
	if multiplier_time > 0.0:
		multiplier_time -= delta
	if sliding:
		_slide_left -= delta
		if _slide_left <= 0.0:
			sliding = false
			_set_slide_pose(false)

	if _air_lock > 0.0:
		_air_lock = maxf(_air_lock - delta, 0.0)
		velocity.y -= GRAVITY * delta
	elif not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		if jumping and velocity.y <= 0.0:
			jumping = false
			if rider:
				rider.set_jump(false)
		if not jumping:
			velocity.y = 0.0

	var target_x := lane.x_position()
	global_position.x = lerpf(global_position.x, target_x, clampf(LANE_LERP * delta, 0.0, 1.0))
	var speed := run_speed * (1.35 if has_boost else 1.0)
	velocity.z = speed
	move_and_slide()
	_aim_camera()

	if has_magnet:
		_pull_coins(delta)


func _pull_coins(delta: float) -> void:
	var coins := get_tree().get_nodes_in_group("coins")
	for node in coins:
		if node is Node3D:
			var n := node as Node3D
			if global_position.distance_to(n.global_position) <= MAGNET_RADIUS:
				n.global_position = n.global_position.lerp(global_position, clampf(10.0 * delta, 0.0, 1.0))


func _aim_camera() -> void:
	if camera == null:
		return
	camera.position = Vector3(0.0, 3.1, -5.8)
	var target := global_position + Vector3(0.0, 1.05, 2.4)
	if not target.is_equal_approx(camera.global_position):
		camera.look_at(target, Vector3.UP)


func _crash() -> void:
	alive = false
	velocity = Vector3.ZERO
	crashed.emit()


func _set_slide_pose(on: bool) -> void:
	if collision and collision.shape is CapsuleShape3D:
		var cap := collision.shape as CapsuleShape3D
		cap.height = 1.05 if on else _stand_height
		collision.position.y = (0.55 if on else 0.8)
	if rider:
		rider.rotation_degrees = Vector3.ZERO
		rider.position = Vector3.ZERO
		rider.scale = Vector3.ONE
		rider.set_slide(on)


func _flash_body(_color: Color) -> void:
	if rider == null:
		return
	var n := rider.get_node_or_null("Torso") as MeshInstance3D
	if n and n.material_override is StandardMaterial3D:
		var mat := n.material_override as StandardMaterial3D
		var old := mat.albedo_color
		mat.albedo_color = Color.WHITE
		await get_tree().create_timer(0.2).timeout
		mat.albedo_color = old
