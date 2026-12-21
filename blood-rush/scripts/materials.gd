# Themed procedural materials for untextured meshes (vault FBX/glTF without
# embedded textures). Meshes that already carry textures are left untouched.
class_name BRMaterials
extends RefCounted

static var _noise_tex: NoiseTexture2D


static func _detail() -> NoiseTexture2D:
	if _noise_tex == null:
		var n := FastNoiseLite.new()
		n.frequency = 0.14
		n.fractal_octaves = 4
		n.seed = 5
		_noise_tex = NoiseTexture2D.new()
		_noise_tex.noise = n
		_noise_tex.seamless = true
		_noise_tex.width = 128
		_noise_tex.height = 128
	return _noise_tex


static func _base(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.albedo_texture = _detail()
	m.uv1_scale = Vector3(3, 3, 3)
	return m


# Enrich every untextured material under `root`, choosing a theme from the
# material/mesh name. Keeps original textures on already-textured meshes.
static func enrich(root: Node, tint := Color.WHITE) -> void:
	_walk(root, tint)


static func _walk(n: Node, tint: Color) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for s in mi.get_surface_override_material_count():
			var mat := mi.get_active_material(s)
			if mat is StandardMaterial3D:
				var sm := mat as StandardMaterial3D
				if sm.albedo_texture == null:
					var key := (sm.resource_name + " " + mi.name).to_lower()
					mi.set_surface_override_material(s, _themed(key, tint))
	for c in n.get_children():
		_walk(c, tint)


static func _themed(key: String, tint: Color) -> StandardMaterial3D:
	var col := Color(0.55, 0.52, 0.5) * tint
	var rough := 0.8
	var metal := 0.04
	var glow := false
	if key.contains("armor") or key.contains("metal") or key.contains("blade"):
		col = Color(0.62, 0.64, 0.7) * tint
		rough = 0.32
		metal = 0.92
	elif key.contains("sword") or key.contains("axe") or key.contains("steel"):
		col = Color(0.72, 0.74, 0.8) * tint
		rough = 0.24
		metal = 1.0
	elif key.contains("gold") or key.contains("treasure") or key.contains("mask"):
		col = Color(0.92, 0.72, 0.28) * tint
		rough = 0.28
		metal = 1.0
	elif key.contains("skin") or key.contains("body") or key.contains("face"):
		col = Color(0.85, 0.62, 0.48) * tint
		rough = 0.62
	elif key.contains("hair") or key.contains("fur"):
		col = Color(0.16, 0.1, 0.07) * tint
		rough = 0.78
	elif key.contains("cloth") or key.contains("shirt") or key.contains("jacket"):
		col = Color(0.3, 0.32, 0.42) * tint
		rough = 0.88
	elif key.contains("jean") or key.contains("pants") or key.contains("robe"):
		col = Color(0.2, 0.24, 0.36) * tint
		rough = 0.85
	elif key.contains("cape") or key.contains("dress") or key.contains("t-shirt"):
		col = Color(0.5, 0.14, 0.16) * tint
		rough = 0.85
	elif key.contains("glove") or key.contains("shoe") or key.contains("boot"):
		col = Color(0.22, 0.15, 0.1) * tint
		rough = 0.7
	elif key.contains("leather") or key.contains("belt") or key.contains("strap"):
		col = Color(0.32, 0.2, 0.12) * tint
		rough = 0.66
	elif key.contains("wood") or key.contains("crate") or key.contains("barrel"):
		col = Color(0.42, 0.27, 0.15) * tint
		rough = 0.82
	elif key.contains("plank") or key.contains("fence") or key.contains("trunk"):
		col = Color(0.36, 0.23, 0.13) * tint
		rough = 0.85
	elif key.contains("stone") or key.contains("rock") or key.contains("marble"):
		col = Color(0.44, 0.43, 0.42) * tint
		rough = 0.9
		metal = 0.02
	elif key.contains("grave") or key.contains("statue") or key.contains("pillar"):
		col = Color(0.52, 0.5, 0.47) * tint
		rough = 0.88
		metal = 0.02
	elif key.contains("bone") or key.contains("skull"):
		col = Color(0.82, 0.78, 0.68) * tint
		rough = 0.72
	elif key.contains("lava") or key.contains("glow") or key.contains("ember"):
		col = Color(0.9, 0.25, 0.08) * tint
		rough = 0.55
		glow = true
	elif key.contains("plant") or key.contains("leaf") or key.contains("grass"):
		col = Color(0.18, 0.4, 0.16) * tint
	elif key.contains("eye"):
		col = Color(0.08, 0.08, 0.1)
		rough = 0.3
	var m := _base(col, rough, metal)
	if glow:
		m.emission_enabled = true
		m.emission = Color(1.0, 0.32, 0.08)
		m.emission_energy_multiplier = 1.6
	return m
