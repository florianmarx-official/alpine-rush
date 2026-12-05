extends Node3D
class_name SlopeChunk

const LENGTH := 48.0
const LANE_X := [-2.2, 0.0, 2.2]

var origin_z: float = 0.0
var _safe_until_z: float = 0.0


func populate(tier: int, rng: RandomNumberGenerator, safe_until_z: float = 0.0) -> void:
	_safe_until_z = safe_until_z
	_clear_dynamic()
	_build_ground(rng)
	_place_pattern(tier, rng)


func _clear_dynamic() -> void:
	for child in get_children():
		if child.is_in_group("dynamic"):
			child.queue_free()


func _build_ground(rng: RandomNumberGenerator) -> void:
	if has_node("Ground"):
		return
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var box := BoxMesh.new()
	box.size = Vector3(14.0, 0.4, LENGTH)
	ground.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.93, 0.97, 1.0)
	mat.roughness = 0.85
	if ResourceLoader.exists("res://assets/textures/snow_tile.jpg"):
		mat.albedo_texture = load("res://assets/textures/snow_tile.jpg")
		mat.uv1_scale = Vector3(4, 8, 1)
	ground.material_override = mat
	ground.position = Vector3(0.0, -0.2, LENGTH * 0.5)
	add_child(ground)

	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(14.0, 0.4, LENGTH)
	col.shape = shape
	body.position = ground.position
	body.add_child(col)
	add_child(body)

	for side in [-1, 1]:
		for i in range(6):
			var tree := _make_tree()
			tree.position = Vector3(side * rng.randf_range(5.2, 6.8), 0.0, 6.0 + i * 7.2 + rng.randf_range(-1.0, 1.0))
			add_child(tree)


func _make_tree() -> Node3D:
	var root := Node3D.new()
	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.18
	cyl.height = 0.8
	trunk.mesh = cyl
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(0.45, 0.28, 0.16)
	trunk.material_override = tm
	trunk.position.y = 0.4
	root.add_child(trunk)
	var leaves := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.02
	cone.bottom_radius = 0.85
	cone.height = 2.2
	leaves.mesh = cone
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(0.12, 0.55, 0.28)
	leaves.material_override = lm
	leaves.position.y = 1.7
	root.add_child(leaves)
	return root


func _place_pattern(tier: int, rng: RandomNumberGenerator) -> void:
	var z0 := 10.0
	var rows := 3 + tier
	var span := LENGTH - 20.0
	for r in range(rows):
		var z := z0 + r * span / float(maxi(rows - 1, 1))
		if origin_z + z < _safe_until_z:
			_place_intro_coins(z, rng)
			continue
		if z + 9.0 < LENGTH - 2.0 and rng.randf() < (0.24 + tier * 0.08):
			_place_ramp_set(z, rng)
			continue
		var blocked := _choose_blocked(tier, rng)
		var kind := _choose_kind(tier, rng)
		for lane in range(3):
			if blocked[lane]:
				_spawn_hazard(kind, lane, z)
			elif rng.randf() < 0.55:
				_spawn_money(lane, z, rng, false)
		if rng.randf() < 0.12 + tier * 0.04:
			var powers: Array[StringName] = [&"magnet", &"shield", &"multiplier", &"boost"]
			var power: StringName = powers[rng.randi_range(0, 3)]
			var free_lane := 1
			for lane in range(3):
				if not blocked[lane]:
					free_lane = lane
					break
			_spawn_pickup(power, free_lane, z + 3.0)


func _place_intro_coins(z: float, rng: RandomNumberGenerator) -> void:
	for lane in range(3):
		if rng.randf() < 0.72:
			_spawn_money(lane, z, rng, true)
			if rng.randf() < 0.45:
				_spawn_money(lane, z + 2.2, rng, true)


func _place_ramp_set(z: float, rng: RandomNumberGenerator) -> void:
	var count := 1
	if rng.randf() < 0.4:
		count = 2
	var lanes := [0, 1, 2]
	lanes.shuffle()
	var used := {}
	for i in range(count):
		var lane: int = lanes[i]
		used[lane] = true
		_spawn_ramp(lane, z)
		_spawn_hazard(&"jump", lane, z + 8.5)
	for lane in range(3):
		if not used.has(lane) and rng.randf() < 0.7:
			_spawn_money(lane, z + 2.0, rng, false)
			_spawn_money(lane, z + 4.5, rng, false)


func _choose_blocked(tier: int, rng: RandomNumberGenerator) -> Array:
	var count := 1
	if tier >= 1 and rng.randf() < 0.45:
		count = 2
	if tier >= 2 and rng.randf() < 0.25:
		count = 2
	var lanes := [0, 1, 2]
	lanes.shuffle()
	var blocked := [false, false, false]
	for i in range(count):
		blocked[lanes[i]] = true
	return blocked


func _choose_kind(tier: int, rng: RandomNumberGenerator) -> StringName:
	var roll := rng.randf()
	if tier == 0:
		if roll < 0.2:
			return &"jump"
		return &"block"
	if roll < 0.33:
		return &"jump"
	if roll < 0.6:
		return &"slide"
	return &"block"


func _spawn_hazard(kind: StringName, lane: int, z: float) -> void:
	var h := Hazard.new()
	h.kind = kind
	h.add_to_group("dynamic")
	h.position = Vector3(LANE_X[lane], 0.0, z)
	var visual := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	var shape := CollisionShape3D.new()
	match kind:
		&"jump":
			_style_jump_log(h, visual, mat, shape)
		&"slide":
			var banner := BoxMesh.new()
			banner.size = Vector3(1.6, 0.7, 0.2)
			visual.mesh = banner
			mat.albedo_color = Color(0.95, 0.2, 0.35)
			visual.position.y = 1.35
			var bs2 := BoxShape3D.new()
			bs2.size = Vector3(1.6, 0.7, 0.2)
			shape.shape = bs2
			shape.position.y = 1.35
		_:
			var sph := SphereMesh.new()
			sph.radius = 0.55
			sph.height = 1.1
			visual.mesh = sph
			mat.albedo_color = Color(0.55, 0.62, 0.72)
			visual.position.y = 0.55
			var ss := SphereShape3D.new()
			ss.radius = 0.55
			shape.shape = ss
			shape.position.y = 0.55
	if visual.mesh != null:
		visual.material_override = mat
		h.add_child(visual)
	h.add_child(shape)
	add_child(h)


func _style_jump_log(h: Hazard, visual: MeshInstance3D, mat: StandardMaterial3D, shape: CollisionShape3D) -> void:
	var log := CylinderMesh.new()
	log.top_radius = 0.28
	log.bottom_radius = 0.32
	log.height = 1.7
	log.radial_segments = 10
	visual.mesh = log
	mat.albedo_color = Color(0.42, 0.26, 0.14)
	visual.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	visual.position.y = 0.32
	var cap := CylinderMesh.new()
	cap.top_radius = 0.30
	cap.bottom_radius = 0.30
	cap.height = 0.06
	var ring := MeshInstance3D.new()
	ring.mesh = cap
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.72, 0.58, 0.38)
	ring.material_override = rm
	ring.position = Vector3(0.82, 0.32, 0.0)
	ring.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	h.add_child(ring)
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.7, 0.62, 0.62)
	shape.shape = bs
	shape.position.y = 0.32


func _spawn_ramp(lane: int, z: float) -> void:
	var ramp := JumpRamp.new()
	ramp.add_to_group("dynamic")
	ramp.position = Vector3(LANE_X[lane], 0.0, z)
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color(0.92, 0.96, 1.0)
	snow.roughness = 0.78
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.45, 0.28, 0.14)
	var deck := MeshInstance3D.new()
	var deck_mesh := BoxMesh.new()
	deck_mesh.size = Vector3(1.7, 0.16, 4.0)
	deck.mesh = deck_mesh
	deck.material_override = snow
	deck.rotation_degrees.x = -17.0
	deck.position = Vector3(0.0, 0.62, 0.0)
	ramp.add_child(deck)
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(0.08, 0.28, 4.05)
		rail.mesh = rail_mesh
		rail.material_override = wood
		rail.rotation_degrees.x = -17.0
		rail.position = Vector3(side * 0.82, 0.72, 0.0)
		ramp.add_child(rail)
	var lip := MeshInstance3D.new()
	var lip_mesh := BoxMesh.new()
	lip_mesh.size = Vector3(1.72, 0.18, 0.22)
	lip.mesh = lip_mesh
	lip.material_override = wood
	lip.position = Vector3(0.0, 1.18, 1.82)
	ramp.add_child(lip)
	# Trigger at the ramp entrance so the rider launches immediately
	# instead of skating halfway through the mesh.
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.85, 1.8, 1.5)
	shape.shape = box
	shape.position = Vector3(0.0, 0.9, -1.55)
	ramp.add_child(shape)
	add_child(ramp)


func _spawn_money(lane: int, z: float, rng: RandomNumberGenerator, intro: bool) -> void:
	var row: Dictionary = CurrencyCatalog.roll(rng, intro)
	_spawn_pickup(&"coin", lane, z, int(row.amount))


func _spawn_pickup(kind: StringName, lane: int, z: float, amount: int = 1) -> void:
	var p := Pickup.new()
	p.kind = kind
	p.amount = amount
	p.add_to_group("dynamic")
	p.position = Vector3(LANE_X[lane], 0.95, z)
	var shape := CollisionShape3D.new()
	var ss := SphereShape3D.new()
	ss.radius = 0.58 if CurrencyCatalog.is_note(amount) else 0.45
	shape.shape = ss
	p.add_child(shape)
	add_child(p)
