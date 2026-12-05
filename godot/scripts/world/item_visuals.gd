extends RefCounted
class_name ItemVisuals


static func attach(parent: Node3D, kind: StringName, amount: int = 1) -> void:
	var root := Node3D.new()
	root.name = "ItemMesh"
	parent.add_child(root)
	match kind:
		&"coin":
			_money(root, amount)
		&"magnet":
			_magnet(root)
		&"shield":
			_shield(root)
		&"multiplier":
			_multiplier(root)
		&"boost":
			_boost(root)
		_:
			_money(root, 1)


static func _mat(color: Color, glow: float = 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.emission_enabled = glow > 0.0
	m.emission = color
	m.emission_energy_multiplier = glow
	return m


static func _add(parent: Node3D, mesh: Mesh, pos: Vector3, rot: Vector3, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = pos
	n.rotation_degrees = rot
	n.scale = scl
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n


static func _cyl(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 20
	return c


static func _money(root: Node3D, amount: int) -> void:
	var path := CurrencyCatalog.texture_path(amount)
	var spr := Sprite3D.new()
	if ResourceLoader.exists(path):
		spr.texture = load(path)
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spr.transparent = true
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spr.pixel_size = 0.00155 if CurrencyCatalog.is_note(amount) else 0.00135
	spr.position = Vector3(0.0, 0.05, 0.0)
	root.add_child(spr)
	if spr.texture == null:
		_coin_fallback(root)


static func _coin_fallback(root: Node3D) -> void:
	var gold := _mat(Color(1.0, 0.82, 0.12), 0.9)
	_add(root, _cyl(0.28, 0.055), Vector3.ZERO, Vector3(90, 0, 0), gold)


static func _magnet(root: Node3D) -> void:
	var red := _mat(Color(0.92, 0.16, 0.18), 0.7)
	var steel := _mat(Color(0.82, 0.86, 0.92), 0.5)
	# Horseshoe facing camera
	_add(root, _box(0.42, 0.14, 0.16), Vector3(0.0, 0.22, 0.0), Vector3.ZERO, red)
	_add(root, _box(0.14, 0.38, 0.16), Vector3(-0.16, 0.0, 0.0), Vector3.ZERO, red)
	_add(root, _box(0.14, 0.38, 0.16), Vector3(0.16, 0.0, 0.0), Vector3.ZERO, red)
	_add(root, _box(0.16, 0.12, 0.18), Vector3(-0.16, -0.22, 0.0), Vector3.ZERO, steel)
	_add(root, _box(0.16, 0.12, 0.18), Vector3(0.16, -0.22, 0.0), Vector3.ZERO, steel)


static func _shield(root: Node3D) -> void:
	var face := _mat(Color(0.25, 0.62, 1.0), 0.85)
	var rim := _mat(Color(1.0, 0.82, 0.18), 0.7)
	var boss := _mat(Color(0.95, 0.95, 0.98), 0.9)
	var cross := _mat(Color(1.0, 0.88, 0.25), 0.6)
	var disc := SphereMesh.new()
	disc.radius = 0.34
	disc.height = 0.68
	_add(root, disc, Vector3.ZERO, Vector3.ZERO, face, Vector3(1.0, 1.15, 0.22))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.28
	ring.outer_radius = 0.36
	_add(root, ring, Vector3.ZERO, Vector3(90, 0, 0), rim, Vector3(1.0, 1.0, 1.15))
	var knob := SphereMesh.new()
	knob.radius = 0.08
	knob.height = 0.16
	_add(root, knob, Vector3(0.0, 0.0, 0.08), Vector3.ZERO, boss)
	_add(root, _box(0.08, 0.42, 0.06), Vector3(0.0, 0.0, 0.04), Vector3.ZERO, cross)
	_add(root, _box(0.32, 0.08, 0.06), Vector3(0.0, 0.0, 0.04), Vector3.ZERO, cross)


static func _multiplier(root: Node3D) -> void:
	var orange := _mat(Color(1.0, 0.48, 0.08), 0.95)
	var cream := _mat(Color(1.0, 0.92, 0.55), 1.0)
	# Star-ish burst + thick x2 bars
	for i in range(4):
		var a := i * 45.0
		_add(root, _box(0.12, 0.55, 0.08), Vector3.ZERO, Vector3(0, 0, a), orange)
	_add(root, _box(0.10, 0.28, 0.10), Vector3(-0.10, 0.02, 0.08), Vector3(0, 0, 35), cream)
	_add(root, _box(0.10, 0.28, 0.10), Vector3(-0.10, 0.02, 0.08), Vector3(0, 0, -35), cream)
	_add(root, _box(0.08, 0.26, 0.10), Vector3(0.14, 0.02, 0.08), Vector3.ZERO, cream)
	_add(root, _box(0.14, 0.08, 0.10), Vector3(0.16, 0.12, 0.08), Vector3.ZERO, cream)
	_add(root, _box(0.14, 0.08, 0.10), Vector3(0.16, -0.08, 0.08), Vector3.ZERO, cream)
	_add(root, _box(0.08, 0.08, 0.10), Vector3(0.20, 0.02, 0.08), Vector3.ZERO, cream)


static func _boost(root: Node3D) -> void:
	var body := _mat(Color(0.78, 0.22, 1.0), 0.8)
	var nose := _mat(Color(1.0, 0.85, 0.2), 1.0)
	var fin := _mat(Color(0.45, 0.12, 0.7), 0.5)
	var flame := _mat(Color(1.0, 0.45, 0.08), 1.4)
	var core := _mat(Color(1.0, 0.92, 0.35), 1.6)
	var tube := _cyl(0.11, 0.42)
	_add(root, tube, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, body)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.01
	cone.bottom_radius = 0.11
	cone.height = 0.20
	_add(root, cone, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, nose)
	_add(root, _box(0.22, 0.12, 0.04), Vector3(0.0, -0.04, 0.0), Vector3.ZERO, fin)
	_add(root, _box(0.04, 0.12, 0.22), Vector3(0.0, -0.04, 0.0), Vector3.ZERO, fin)
	var fire := CylinderMesh.new()
	fire.top_radius = 0.02
	fire.bottom_radius = 0.10
	fire.height = 0.28
	_add(root, fire, Vector3(0.0, -0.28, 0.0), Vector3(180, 0, 0), flame)
	_add(root, fire, Vector3(0.0, -0.22, 0.0), Vector3(180, 0, 0), core, Vector3(0.55, 0.7, 0.55))


static func _box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b
