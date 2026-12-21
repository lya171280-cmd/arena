# FX: camera shake, hit-stop, impact particles, blood, callout labels,
# screen flash and KO slow-motion.
class_name BRFX
extends Node

var _shake := 0.0
var _hitstop := 0.0
var _slowmo := 0.0
var _flash: ColorRect
var _world: Node3D


func _init(world: Node3D, flash: ColorRect) -> void:
	_world = world
	_flash = flash


func update(delta: float) -> bool:
	# returns true while hit-stop should freeze gameplay
	_shake = maxf(_shake - delta * 2.6, 0.0)
	if _flash != null and _flash.modulate.a > 0.0:
		var m := _flash.modulate
		m.a = maxf(m.a - delta * 3.2, 0.0)
		_flash.modulate = m
	if _hitstop > 0.0:
		_hitstop -= delta
		return true
	return false


func shake(amount: float) -> void:
	_shake = minf(_shake + amount, 1.2)


func hitstop(t: float) -> void:
	_hitstop = maxf(_hitstop, t)


func flash(color: Color, alpha: float) -> void:
	if _flash != null:
		_flash.color = color
		var m := _flash.modulate
		m.a = alpha
		_flash.modulate = m


func camera_offset() -> Vector3:
	if _shake <= 0.0:
		return Vector3.ZERO
	var t := Time.get_ticks_msec() / 37.0
	return Vector3(sin(t * 1.7), cos(t * 2.3), sin(t * 1.1)) * _shake * 0.16


func slow_motion(factor: float, dur: float) -> void:
	Engine.time_scale = factor
	var timer := _world.get_tree().create_timer(dur, true, false, true)
	timer.timeout.connect(func() -> void: Engine.time_scale = 1.0)


func impact(pos: Vector3, kind: String, count_scale := 1.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	var amount := int(26 * count_scale)
	if kind == "heavy" or kind == "special":
		amount = int(52 * count_scale)
	p.amount = maxf(amount, 6)
	p.lifetime = 0.55
	p.explosiveness = 0.9
	p.direction = Vector3.UP
	p.spread = 68.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 9.5
	p.gravity = Vector3(0, -14, 0)
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.16
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.09, 0.09, 0.09)
	p.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind == "blood":
		mat.albedo_color = Color(0.62, 0.03, 0.04)
	elif kind == "special":
		mat.albedo_color = Color(1.0, 0.55, 0.12)
	elif kind == "clash":
		mat.albedo_color = Color(1.0, 0.9, 0.55)
	else:
		mat.albedo_color = Color(1.0, 0.85, 0.7)
	p.material_override = mat
	_world.add_child(p)
	p.global_position = pos + Vector3(0, 1.1, 0)
	_world.get_tree().create_timer(1.4).timeout.connect(p.queue_free)
	var light_col := Color(1.0, 0.82, 0.6)
	if kind == "blood":
		light_col = Color(1.0, 0.35, 0.3)
	elif kind == "special":
		light_col = Color(1.0, 0.55, 0.15)
	elif kind == "clash":
		light_col = Color(1.0, 0.95, 0.75)
	flash_light(pos + Vector3(0, 1.2, 0), light_col,
		3.2 if kind in ["heavy", "special"] else 1.8, 0.22)


func flash_light(pos: Vector3, color: Color, energy: float, dur: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = 6.0
	_world.add_child(l)
	l.global_position = pos
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, dur)
	tw.tween_callback(l.queue_free)


func ground_decal(pos: Vector3, size: float, color: Color, dur := 4.0) -> void:
	var mi := MeshInstance3D.new()
	var quad := PlaneMesh.new()
	quad.size = Vector2(size, size)
	mi.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	_world.add_child(mi)
	mi.global_position = pos + Vector3(0, 0.035, 0)
	var tw := mi.create_tween()
	tw.tween_interval(dur * 0.65)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur * 0.35)
	tw.tween_callback(mi.queue_free)


func ring_wave(pos: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.2
	torus.outer_radius = 0.42
	mi.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	_world.add_child(mi)
	mi.global_position = pos + Vector3(0, 0.35, 0)
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3(6.5, 1.2, 6.5), 0.42)
	tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.42)
	tw.tween_callback(mi.queue_free)
