extends Node3D
class_name WeatherController

const HOLD_MIN := 14.0
const HOLD_MAX := 22.0
const BLEND_SECONDS := 2.4
const FIRST_SWITCH_AFTER := 8.0

@export var environment_path: NodePath
@export var sun_path: NodePath
@export var player_path: NodePath

var current: StringName = &"sun"

var _env: Environment
var _sun: DirectionalLight3D
var _player: Node3D
var _snow: GPUParticles3D
var _rain: GPUParticles3D
var _hold_left := FIRST_SWITCH_AFTER
var _blend := 1.0
var _from: Dictionary = {}
var _to: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	var world := get_node_or_null(environment_path) as WorldEnvironment
	if world:
		_env = world.environment
	_sun = get_node_or_null(sun_path) as DirectionalLight3D
	_player = get_node_or_null(player_path) as Node3D
	_snow = _make_snow()
	_rain = _make_rain()
	add_child(_snow)
	add_child(_rain)
	_to = _preset(&"sun")
	_from = _to.duplicate()
	_apply(_to)
	_set_precip(&"sun")


func _process(delta: float) -> void:
	if _player:
		global_position = _player.global_position
	if _blend < 1.0:
		_blend = minf(_blend + delta / BLEND_SECONDS, 1.0)
		_apply(_lerp_preset(_from, _to, smoothstep(0.0, 1.0, _blend)))
	_hold_left -= delta
	if _hold_left <= 0.0 and _blend >= 1.0:
		_switch_to(_next_state())


func _next_state() -> StringName:
	var options: Array[StringName] = [&"sun", &"snow", &"rain"]
	options.erase(current)
	return options[_rng.randi_range(0, options.size() - 1)]


func _switch_to(state: StringName) -> void:
	current = state
	_from = _to.duplicate()
	_to = _preset(state)
	_blend = 0.0
	_hold_left = _rng.randf_range(HOLD_MIN, HOLD_MAX)
	_set_precip(state)


func _set_precip(state: StringName) -> void:
	if _snow:
		_snow.emitting = state == &"snow"
	if _rain:
		_rain.emitting = state == &"rain"


func _preset(state: StringName) -> Dictionary:
	match state:
		&"snow":
			return {
				"sky": Color(0.62, 0.72, 0.82),
				"ambient": Color(0.78, 0.86, 0.94),
				"fog": Color(0.86, 0.90, 0.95),
				"fog_density": 0.018,
				"sun_color": Color(0.78, 0.84, 0.95),
				"sun_energy": 0.65,
			}
		&"rain":
			return {
				"sky": Color(0.32, 0.38, 0.46),
				"ambient": Color(0.55, 0.62, 0.70),
				"fog": Color(0.50, 0.56, 0.62),
				"fog_density": 0.014,
				"sun_color": Color(0.70, 0.74, 0.80),
				"sun_energy": 0.40,
			}
		_:
			return {
				"sky": Color(0.45, 0.75, 0.95),
				"ambient": Color(0.85, 0.92, 1.0),
				"fog": Color(0.78, 0.88, 0.98),
				"fog_density": 0.006,
				"sun_color": Color(1.0, 0.96, 0.88),
				"sun_energy": 1.65,
			}


func _lerp_preset(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	return {
		"sky": (a["sky"] as Color).lerp(b["sky"] as Color, t),
		"ambient": (a["ambient"] as Color).lerp(b["ambient"] as Color, t),
		"fog": (a["fog"] as Color).lerp(b["fog"] as Color, t),
		"fog_density": lerpf(a["fog_density"], b["fog_density"], t),
		"sun_color": (a["sun_color"] as Color).lerp(b["sun_color"] as Color, t),
		"sun_energy": lerpf(a["sun_energy"], b["sun_energy"], t),
	}


func _apply(p: Dictionary) -> void:
	if _env:
		_env.background_color = p["sky"]
		_env.ambient_light_color = p["ambient"]
		_env.fog_light_color = p["fog"]
		_env.fog_density = p["fog_density"]
	if _sun:
		_sun.light_color = p["sun_color"]
		_sun.light_energy = p["sun_energy"]


func _make_snow() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = "Snow"
	p.amount = 220
	p.lifetime = 2.8
	p.preprocess = 1.4
	p.visibility_aabb = AABB(Vector3(-16, -8, -8), Vector3(32, 24, 40))
	p.position = Vector3(0.0, 8.0, 8.0)
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(9.0, 4.0, 14.0)
	mat.direction = Vector3(0.12, -1.0, 0.18)
	mat.spread = 18.0
	mat.initial_velocity_min = 1.4
	mat.initial_velocity_max = 3.2
	mat.gravity = Vector3(0.4, -1.6, 0.6)
	mat.scale_min = 0.035
	mat.scale_max = 0.08
	mat.color = Color(0.96, 0.98, 1.0, 0.9)
	p.process_material = mat
	var mesh := SphereMesh.new()
	mesh.radius = 0.05
	mesh.height = 0.10
	mesh.radial_segments = 6
	mesh.rings = 3
	var draw := StandardMaterial3D.new()
	draw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw.albedo_color = Color(0.96, 0.98, 1.0, 0.85)
	draw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mesh.material = draw
	p.draw_pass_1 = mesh
	p.emitting = false
	return p


func _make_rain() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = "Rain"
	p.amount = 280
	p.lifetime = 0.55
	p.preprocess = 0.4
	p.visibility_aabb = AABB(Vector3(-16, -8, -8), Vector3(32, 24, 40))
	p.position = Vector3(0.0, 8.0, 8.0)
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(8.0, 3.5, 13.0)
	mat.direction = Vector3(0.08, -1.0, 0.22)
	mat.spread = 4.0
	mat.initial_velocity_min = 14.0
	mat.initial_velocity_max = 20.0
	mat.gravity = Vector3(0.0, -28.0, 0.0)
	mat.scale_min = 0.7
	mat.scale_max = 1.15
	mat.color = Color(0.70, 0.80, 0.92, 0.55)
	mat.particle_flag_align_y = true
	p.process_material = mat
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.012, 0.32, 0.012)
	var draw := StandardMaterial3D.new()
	draw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw.albedo_color = Color(0.72, 0.82, 0.94, 0.45)
	draw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = draw
	p.draw_pass_1 = mesh
	p.emitting = false
	return p
