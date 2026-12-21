# Arena builder: cinematic lighting, procedural-noise ground, ring posts,
# torches with flicker, ember/dust particles, and destructible props from
# real vault models (temple, statue, crates, gravestones).
class_name BRArena
extends Node3D

signal prop_destroyed(pos: Vector3)

var theme_id := "temple"
var destructibles: Array[Node3D] = []
var environment: Environment
var _torch_lights: Array[OmniLight3D] = []
var _t := 0.0


func build(id: String) -> void:
	theme_id = id
	var cfg: Dictionary = BRConfig.ARENAS.get(id, BRConfig.ARENAS["temple"])
	_build_ground(cfg)
	_build_ring_edge(cfg)
	_build_sky_and_light(cfg)
	_build_props(cfg)
	_build_torches(cfg)
	_build_dust_motes(cfg)


func _build_ground(cfg: Dictionary) -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(64, 64)
	ground.mesh = plane
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = cfg["ground"]
	gmat.roughness = 0.88
	gmat.metallic = 0.06
	# Procedural noise textures give the floor real surface detail.
	var noise := FastNoiseLite.new()
	noise.frequency = 0.045
	noise.fractal_octaves = 5
	noise.seed = 7
	var albedo_tex := NoiseTexture2D.new()
	albedo_tex.noise = noise
	albedo_tex.seamless = true
	albedo_tex.width = 512
	albedo_tex.height = 512
	gmat.albedo_texture = albedo_tex
	gmat.uv1_scale = Vector3(9, 9, 9)
	var rnoise := FastNoiseLite.new()
	rnoise.frequency = 0.11
	rnoise.fractal_octaves = 4
	rnoise.seed = 21
	var rough_tex := NoiseTexture2D.new()
	rough_tex.noise = rnoise
	rough_tex.seamless = true
	rough_tex.width = 256
	rough_tex.height = 256
	gmat.roughness_texture = rough_tex
	gmat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if theme_id == "boss_arena" or theme_id == "facility":
		gmat.emission_enabled = true
		gmat.emission = cfg["sky_horizon"]
		gmat.emission_energy_multiplier = 0.22
		gmat.emission_texture = albedo_tex
	ground.material_override = gmat
	add_child(ground)
	var gcol := StaticBody3D.new()
	var gshape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(64, 1, 64)
	gshape.shape = box
	gshape.position = Vector3(0, -0.5, 0)
	gcol.add_child(gshape)
	add_child(gcol)
	# Invisible ring wall keeps fighters inside the arena.
	var wall := StaticBody3D.new()
	var wbox := BoxShape3D.new()
	wbox.size = Vector3(1.2, 3.4, 20.0)
	for side in 4:
		var ws := CollisionShape3D.new()
		ws.shape = wbox
		var ang := side * PI / 2.0
		ws.position = Vector3(cos(ang), 1.7, sin(ang)) * BRConfig.ARENA_RADIUS
		ws.rotation.y = -ang
		wall.add_child(ws)
	add_child(wall)


func _build_ring_edge(cfg: Dictionary) -> void:
	# Glowing boundary ring on the floor.
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = BRConfig.ARENA_RADIUS - 0.09
	torus.outer_radius = BRConfig.ARENA_RADIUS + 0.09
	ring.mesh = torus
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color = cfg["sky_horizon"]
	rmat.emission_enabled = true
	rmat.emission = cfg["sky_horizon"]
	rmat.emission_energy_multiplier = 2.6
	ring.material_override = rmat
	ring.scale = Vector3(1, 0.12, 1)
	ring.position.y = 0.03
	add_child(ring)
	# Corner posts with wrapped rope segments.
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = cfg["ground"].darkened(0.35)
	post_mat.metallic = 0.55
	post_mat.roughness = 0.5
	var rope_mat := StandardMaterial3D.new()
	rope_mat.albedo_color = Color(0.45, 0.28, 0.16)
	rope_mat.roughness = 0.95
	for i in 4:
		var ang := TAU * i / 4.0 + TAU / 8.0
		var base := Vector3(cos(ang), 0, sin(ang)) * (BRConfig.ARENA_RADIUS + 0.35)
		var post := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.13
		cyl.bottom_radius = 0.17
		cyl.height = 2.3
		post.mesh = cyl
		post.material_override = post_mat
		post.position = base + Vector3(0, 1.15, 0)
		add_child(post)
		var cap := MeshInstance3D.new()
		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = 0.17
		cap_mesh.height = 0.34
		cap.mesh = cap_mesh
		cap.material_override = rmat
		cap.position = base + Vector3(0, 2.42, 0)
		add_child(cap)
		var nxt := TAU * ((i + 1) % 4) / 4.0 + TAU / 8.0
		var next_base := Vector3(cos(nxt), 0, sin(nxt)) * (BRConfig.ARENA_RADIUS + 0.35)
		var mid := (base + next_base) * 0.5
		var dist := base.distance_to(next_base)
		var rope := MeshInstance3D.new()
		var rope_mesh := CylinderMesh.new()
		rope_mesh.top_radius = 0.05
		rope_mesh.bottom_radius = 0.05
		rope_mesh.height = dist
		rope.mesh = rope_mesh
		rope.material_override = rope_mat
		rope.position = mid + Vector3(0, 1.35, 0)
		rope.look_at_from_position(rope.position, next_base + Vector3(0, 1.35, 0),
			Vector3.UP)
		rope.rotate_object_local(Vector3.RIGHT, PI / 2.0)
		add_child(rope)


func _build_sky_and_light(cfg: Dictionary) -> void:
	environment = Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = cfg["sky_top"]
	sky_mat.sky_horizon_color = cfg["sky_horizon"]
	sky_mat.ground_bottom_color = cfg["ground"].darkened(0.5)
	sky_mat.ground_horizon_color = cfg["sky_horizon"].darkened(0.3)
	sky_mat.sun_angle_max = 22.0
	sky_mat.sun_curve = 0.12
	var sky := Sky.new()
	sky.sky_material = sky_mat
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.fog_enabled = true
	environment.fog_light_color = cfg["fog"]
	environment.fog_density = cfg["fog_density"]
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.5
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.12
	environment.glow_enabled = true
	environment.glow_intensity = 0.55
	environment.glow_bloom = 0.12
	environment.glow_hdr_threshold = 0.95
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = 1.12
	var wenv := WorldEnvironment.new()
	wenv.environment = environment
	add_child(wenv)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = cfg["light"]
	sun.light_energy = cfg["light_energy"]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	sun.rotation_degrees = Vector3(-54, -26, 0)
	sun.add_to_group("directional_lights")
	add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.name = "RimLight"
	rim.light_color = cfg["sky_horizon"]
	rim.light_energy = 0.5
	rim.rotation_degrees = Vector3(-36, 148, 0)
	rim.add_to_group("directional_lights")
	add_child(rim)


func _build_props(cfg: Dictionary) -> void:
	var props: Array = cfg["props"]
	var n := props.size()
	for i in n:
		var ang := TAU * i / float(n) + 0.4
		var r := BRConfig.ARENA_RADIUS + 2.4 + (i % 2) * 1.8
		_place_prop(String(props[i]), Vector3(cos(ang) * r, 0, sin(ang) * r), ang + PI)
	_place_prop("crates", Vector3(4.9, 0, -5.4), 0.6, true)
	_place_prop("crates", Vector3(-5.6, 0, 4.8), -1.1, true)


func _build_torches(_cfg: Dictionary) -> void:
	for i in 4:
		var ang := TAU * i / 4.0
		var base := Vector3(cos(ang), 0, sin(ang)) * (BRConfig.ARENA_RADIUS - 1.1)
		var stand := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.09
		cyl.bottom_radius = 0.14
		cyl.height = 1.7
		stand.mesh = cyl
		var smat := StandardMaterial3D.new()
		smat.albedo_color = Color(0.16, 0.12, 0.1)
		smat.metallic = 0.7
		smat.roughness = 0.42
		stand.material_override = smat
		stand.position = base + Vector3(0, 0.85, 0)
		add_child(stand)
		var flame := CPUParticles3D.new()
		flame.amount = 18
		flame.lifetime = 0.85
		flame.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		flame.emission_sphere_radius = 0.12
		flame.direction = Vector3.UP
		flame.spread = 14.0
		flame.initial_velocity_min = 0.8
		flame.initial_velocity_max = 1.7
		flame.gravity = Vector3(0, 1.4, 0)
		flame.scale_amount_min = 0.35
		flame.scale_amount_max = 0.9
		var fmesh := QuadMesh.new()
		fmesh.size = Vector2(0.22, 0.3)
		flame.mesh = fmesh
		var fmat := StandardMaterial3D.new()
		fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fmat.albedo_color = Color(1.0, 0.52, 0.12)
		fmat.emission_enabled = true
		fmat.emission = Color(1.0, 0.45, 0.1)
		fmat.emission_energy_multiplier = 3.2
		fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flame.material_override = fmat
		flame.position = base + Vector3(0, 1.95, 0)
		add_child(flame)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.62, 0.28)
		light.light_energy = 2.6
		light.omni_range = 8.5
		light.position = base + Vector3(0, 2.1, 0)
		add_child(light)
		_torch_lights.append(light)


func _build_dust_motes(cfg: Dictionary) -> void:
	var dust := CPUParticles3D.new()
	dust.name = "DustMotes"
	dust.amount = 90
	dust.lifetime = 7.0
	dust.preprocess = 6.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(14, 3.2, 14)
	dust.direction = Vector3.UP
	dust.spread = 180.0
	dust.initial_velocity_min = 0.05
	dust.initial_velocity_max = 0.3
	dust.gravity = Vector3(0, 0.02, 0)
	dust.scale_amount_min = 0.015
	dust.scale_amount_max = 0.05
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.06, 0.06)
	dust.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var dust_col: Color = cfg["sky_horizon"].lerp(Color.WHITE, 0.5)
	mat.albedo_color = Color(dust_col.r, dust_col.g, dust_col.b, 0.16)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust.material_override = mat
	dust.position.y = 1.6
	add_child(dust)


func _process(delta: float) -> void:
	_t += delta
	# Torch flicker (cheap, deterministic)
	for i in _torch_lights.size():
		var l := _torch_lights[i]
		if l == null:
			continue
		var phase := _t * (7.5 + i * 1.3) + i * 2.1
		l.light_energy = 2.4 + sin(phase) * 0.45 + sin(phase * 2.7) * 0.22


func _place_prop(kind: String, pos: Vector3, yaw: float, destructible := false) -> void:
	var path := ""
	var scl := 1.0
	match kind:
		"temple":
			path = "res://assets/arena/temple.glb"
			scl = 1.45
		"statue":
			path = "res://assets/arena/statue.glb"
			scl = 1.25
		"crates":
			path = "res://assets/arena/crates.glb"
			scl = 0.95
		"graves":
			path = "res://assets/arena/graves.glb"
			scl = 1.05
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
