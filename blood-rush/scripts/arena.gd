# Arena builder: lighting, sky, fog, ground and destructible props from
# real vault models (temple, statue, crates, gravestones).
class_name BRArena
extends Node3D

signal prop_destroyed(pos: Vector3)

var theme_id := "temple"
var destructibles: Array[Node3D] = []


func build(id: String) -> void:
	theme_id = id
	var cfg: Dictionary = BRConfig.ARENAS.get(id, BRConfig.ARENAS["temple"])
	# Ground
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(46, 46)
	ground.mesh = plane
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = cfg["ground"]
	gmat.roughness = 0.92
	ground.material_override = gmat
	add_child(ground)
	var gcol := StaticBody3D.new()
	var gshape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(46, 1, 46)
	gshape.shape = box
	gshape.position = Vector3(0, -0.5, 0)
	gcol.add_child(gshape)
	add_child(gcol)
	# Ring boundary wall (invisible)
	var wall := StaticBody3D.new()
	var wshape := CollisionShape3D.new()
	var wbox := BoxShape3D.new()
	wbox.size = Vector3(1.2, 3.0, 20.0)
	wshape.shape = wbox
	wall.add_child(wshape)
	for side in 4:
		var ws := wshape.duplicate() as CollisionShape3D
		var ang := side * PI / 2.0
		ws.position = Vector3(cos(ang), 1.5, sin(ang)) * BRConfig.ARENA_RADIUS
		ws.rotation.y = -ang
		wall.add_child(ws)
	add_child(wall)
	# Sky + fog + light
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = cfg["sky_top"]
	sky_mat.sky_horizon_color = cfg["sky_horizon"]
	sky_mat.ground_bottom_color = cfg["ground"]
	sky_mat.ground_horizon_color = cfg["sky_horizon"]
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.fog_enabled = true
	env.fog_light_color = cfg["fog"]
	env.fog_density = cfg["fog_density"]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = cfg.get("glow", true)
	var wenv := WorldEnvironment.new()
	wenv.environment = env
	add_child(wenv)
	var sun := DirectionalLight3D.new()
	sun.light_color = cfg["light"]
	sun.light_energy = cfg["light_energy"]
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-52, -28, 0)
	add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.light_color = cfg["sky_horizon"]
	rim.light_energy = 0.35
	rim.rotation_degrees = Vector3(-38, 150, 0)
	add_child(rim)
	# Props ring
	var props: Array = cfg["props"]
	var n := props.size()
	for i in n:
		var ang := TAU * i / float(n) + 0.4
		var r := BRConfig.ARENA_RADIUS + 2.2 + (i % 2) * 1.6
		_place_prop(String(props[i]), Vector3(cos(ang) * r, 0, sin(ang) * r), ang + PI)
	_place_prop("crates", Vector3(4.8, 0, -5.2), 0.6, true)
	_place_prop("crates", Vector3(-5.4, 0, 4.6), -1.1, true)


func _place_prop(kind: String, pos: Vector3, yaw: float, destructible := false) -> void:
	var path := ""
	var scl := 1.0
	match kind:
		"temple":
			path = "res://assets/arena/temple.glb"
			scl = 1.4
		"statue":
			path = "res://assets/arena/statue.glb"
			scl = 1.2
		"crates":
			path = "res://assets/arena/crates.glb"
			scl = 0.9
		"graves":
			path = "res://assets/arena/graves.glb"
			scl = 1.0
		_:
			return
	var packed: PackedScene = load(path)
	if packed == null:
		return
	var inst := packed.instantiate() as Node3D
	if inst == null:
		return
	add_child(inst)
	inst.position = pos
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scl
	if destructible:
		destructibles.append(inst)
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.6, 1.6, 1.6)
		shape.shape = box
		shape.position = Vector3(0, 0.8, 0)
		body.add_child(shape)
		inst.add_child(body)


func destroy_prop(idx: int) -> Vector3:
	if idx < 0 or idx >= destructibles.size():
		return Vector3.ZERO
	var prop := destructibles[idx]
	var pos: Vector3 = prop.global_position
	destructibles.remove_at(idx)
	var tween := prop.create_tween()
	tween.tween_property(prop, "scale", Vector3(0.02, 0.02, 0.02), 0.45)
	tween.tween_callback(prop.queue_free)
	prop_destroyed.emit(pos)
	return pos


func try_destroy_near(pos: Vector3, radius: float) -> void:
	for i in range(destructibles.size() - 1, -1, -1):
		if destructibles[i].global_position.distance_to(pos) < radius:
			destroy_prop(i)


func prop_positions() -> Array:
	var out: Array = []
	for p in destructibles:
		out.append(p.global_position)
	return out
