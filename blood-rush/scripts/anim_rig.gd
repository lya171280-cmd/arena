# Model loading, real-animation playback (when the model ships clips),
# procedural combat posing fallback, and weapon attachment.
class_name BRAnimRig
extends Node3D

const BONE_CANDIDATES := {
	"hand_r": ["Prop_R", "Hand_R", "hand_r", "RightHand", "mixamorig:RightHand",
		"lowerarm_r", "LowerArm_R"],
	"hand_l": ["Prop_L", "Hand_L", "hand_l", "LeftHand", "mixamorig:LeftHand"],
	"head": ["Head", "head", "mixamorig:Head"],
	"spine": ["Spine", "spine", "Chest", "chest", "mixamorig:Spine"],
}

# Semantic action -> preferred clip names on animated models.
const CLIP_MAP := {
	"idle": ["Idle", "Crouch_Idle"],
	"walk": ["Walk", "Walk_RM"],
	"run": ["Run", "Run_RM"],
	"punch": ["Attack_1"],
	"punch2": ["Attack_2"],
	"kick": ["Attack_3"],
	"heavy": ["Attack_2"],
	"special": ["Attack_3"],
	"block": ["Block"],
	"dodge": ["Jump_Start"],
	"hit": ["Hit_Front"],
	"hit_back": ["Hit_Back"],
	"ko": ["Death", "Death_Crumble"],
	"win": ["Victory"],
	"taunt": ["Taunt"],
}

var model_root: Node3D
var skeleton: Skeleton3D
var anim_player: AnimationPlayer
var has_clips := false
var weapon_mount: BoneAttachment3D
var current_weapon: Node3D
var overlay_mat: ShaderMaterial
var _proc := {"name": "idle", "t": 0.0, "dur": 0.0}
var _sway := 0.0


func build(model_path: String, tint := Color.WHITE, model_scale := 1.0) -> void:
	var packed: PackedScene = load(model_path)
	if packed == null:
		push_warning("Model missing: " + model_path)
		return
	# ANIMATED WRAPPER: we animate THIS node only. The imported model keeps
	# its own transform (FBX unit/axis corrections live in the root node and
	# must never be overwritten — doing so breaks scale and orientation).
	model_root = Node3D.new()
	model_root.name = "AnimWrapper"
	add_child(model_root)
	var inner := packed.instantiate() as Node3D
	if inner == null:
		return
	model_root.add_child(inner)
	skeleton = _find_skeleton(model_root)
	anim_player = _find_anim_player(model_root)
	if anim_player != null:
		var names := anim_player.get_animation_list()
		has_clips = names.size() > 0
		if has_clips:
			var idle := _pick_clip("idle")
			if idle != "":
				anim_player.play(idle)
				anim_player.speed_scale = 1.0
			else:
				has_clips = false  # clips exist but unusable -> procedural
	# Auto-fit: normalize measured height to ~1.85 units * scale factor.
	var aabb := _mesh_aabb(inner, Transform3D.IDENTITY)
	if aabb.size.y > 0.001:
		var factor := (1.85 * model_scale) / aabb.size.y
		inner.scale = inner.scale * factor
	if tint != Color.WHITE:
		_apply_tint(model_root, tint)
	BRMaterials.enrich(model_root, tint)  # untextured meshes get themed materials
	_apply_overlay(tint)
	# Gun-flip IK bones on UE rigs can fight posed animation; keep defaults.
	if skeleton != null:
		weapon_mount = BoneAttachment3D.new()
		weapon_mount.name = "WeaponMount"
		var bone := find_bone(["Prop_R", "Hand_R", "hand_r", "RightHand"])
		if bone != "":
			weapon_mount.bone_name = bone
			skeleton.add_child(weapon_mount)


func _mesh_aabb(node: Node, parent_xf: Transform3D) -> AABB:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	var aabb := AABB()
	var has := false
	if node is MeshInstance3D:
		aabb = xf * (node as MeshInstance3D).get_aabb()
		has = true
	for c in node.get_children():
		var sub := _mesh_aabb(c, xf)
		if sub.size.length() > 0.0001:
			if has:
				aabb = aabb.merge(sub)
			else:
				aabb = sub
				has = true
	return aabb


func _apply_overlay(tint: Color) -> void:
	# Additive rim + hit-flash layer over every mesh (originals untouched).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_add, unshaded;

uniform vec4 rim_color : source_color = vec4(1.0, 0.92, 0.78, 1.0);
uniform float rim_power : hint_range(0.5, 6.0) = 2.4;
uniform float rim_strength : hint_range(0.0, 3.0) = 0.55;
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0),
		rim_power);
	ALBEDO = rim_color.rgb * rim * rim_strength + vec3(flash * 1.7);
}
"""
	overlay_mat = ShaderMaterial.new()
	overlay_mat.shader = sh
	var warm := Color(1.0, 0.86, 0.66)
	var col := warm.lerp(tint.lightened(0.35), 0.45)
	overlay_mat.set_shader_parameter("rim_color", col)
	if model_root != null:
		_walk_meshes(model_root, func(mi: MeshInstance3D) -> void:
			mi.material_overlay = overlay_mat
		)


func set_flash(v: float) -> void:
	if overlay_mat == null:
		return
	overlay_mat.set_shader_parameter("flash", clampf(v, 0.0, 1.0))


func set_rim(color: Color, strength: float) -> void:
	if overlay_mat == null:
		return
	overlay_mat.set_shader_parameter("rim_color", color)
	overlay_mat.set_shader_parameter("rim_strength", strength)


func _walk_meshes(n: Node, fn: Callable) -> void:
	if n is MeshInstance3D:
		fn.call(n as MeshInstance3D)
	for c in n.get_children():
		_walk_meshes(c, fn)


func _polish_weapon() -> void:
	if current_weapon == null:
		return
	_walk_meshes(current_weapon, func(mi: MeshInstance3D) -> void:
		for s in mi.get_surface_override_material_count():
			var mat := mi.get_active_material(s)
			if mat is BaseMaterial3D:
				var dup := mat.duplicate() as BaseMaterial3D
				dup.metallic = 0.95
				dup.roughness = 0.28
				mi.set_surface_override_material(s, dup)
	)


func find_bone(candidates: Array) -> String:
	if skeleton == null:
		return ""
	for c in candidates:
		for pat: String in BONE_CANDIDATES.get(c, [c]):
			var idx := skeleton.find_bone(pat)
			if idx >= 0:
				return skeleton.get_bone_name(idx)
	# last resort: case-insensitive contains match over all bones
	var lowered: Array = []
	for pat in candidates:
		lowered.append(String(pat).to_lower())
	for i in skeleton.get_bone_count():
		var bn := skeleton.get_bone_name(i).to_lower()
		for pat in lowered:
			if pat.length() >= 4 and bn.contains(pat):
				return skeleton.get_bone_name(i)
	return ""


func attach_weapon(weapon_path: String, target_length := 1.1) -> void:
	if weapon_mount == null:
		return
	if current_weapon != null:
		current_weapon.queue_free()
		current_weapon = null
	if weapon_path == "":
		return
	var packed: PackedScene = load(weapon_path)
	if packed == null:
		return
	current_weapon = packed.instantiate() as Node3D
	if current_weapon == null:
		return
	weapon_mount.add_child(current_weapon)
	# Auto-fit weapon by measured size (units vary between packs).
	var aabb := _mesh_aabb(current_weapon, Transform3D.IDENTITY)
	var max_dim := maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
	if max_dim > 0.001:
		current_weapon.scale = current_weapon.scale * (target_length / max_dim)
	current_weapon.rotation_degrees = Vector3(-80, 0, 90)
	BRMaterials.enrich(current_weapon)
	_polish_weapon()


# Play a semantic action. Uses real clips when available, else procedural.
func play(action: String, speed := 1.0) -> void:
	if has_clips:
		var clip := _pick_clip(action)
		if clip != "":
			var at := anim_player.get_animation(clip)
			if at != null:
				anim_player.speed_scale = speed
				if anim_player.current_animation != clip:
					anim_player.play(clip, 0.12)
				return
	_start_proc(action)


func _pick_clip(action: String) -> String:
	if anim_player == null:
		return ""
	var names := anim_player.get_animation_list()
	for wanted in CLIP_MAP.get(action, []):
		for n in names:
			if n == wanted or n.ends_with("/" + wanted):
				return n
	for wanted in CLIP_MAP.get(action, []):
		for n in names:
			if n.contains(wanted):
				return n
	return ""


func _start_proc(action: String) -> void:
	var dur := 0.3
	match action:
		"idle":
			dur = 2.0
		"walk", "run":
			dur = 0.6
		"punch", "punch2":
			dur = 0.28
		"kick":
			dur = 0.42
		"heavy":
			dur = 0.55
		"special":
			dur = 0.8
		"block":
			dur = 0.5
		"dodge":
			dur = 0.45
		"hit":
			dur = 0.3
		"ko":
			dur = 1.1
		"win":
			dur = 1.6
		_:
			dur = 0.35
	_proc = {"name": action, "t": 0.0, "dur": dur}


func _process(delta: float) -> void:
	if model_root == null or has_clips:
		return
	_sway += delta
	var t: float = _proc["t"] + delta
	_proc["t"] = t
	var dur: float = maxf(_proc["dur"], 0.01)
	var k: float = clampf(t / dur, 0.0, 1.0)
	var name: String = _proc["name"]
	var off := Vector3.ZERO
	var rot := Vector3.ZERO
	match name:
		"idle":
			off.y = sin(_sway * 2.2) * 0.045
			rot.y = sin(_sway * 1.1) * 5.0
			rot.x = sin(_sway * 1.7) * 2.0
		"walk", "run":
			var f := 9.0 if name == "run" else 5.5
			off.y = absf(sin(_sway * f)) * 0.08
			rot.y = sin(_sway * f) * 8.0
			rot.x = -8.0 if name == "run" else -3.0
		"punch", "punch2":
			var e := _impulse(k)
			off.z = -e * 0.55
			rot.y = e * (42.0 if name == "punch" else -42.0)
			rot.x = -e * 12.0
		"kick":
			var e := _impulse(k)
			off.z = -e * 0.6
			rot.y = e * 80.0
			rot.x = -e * 20.0
		"heavy":
			var e := _impulse(k)
			off.z = -e * 0.7
			rot.x = -e * 38.0 + e * e * 16.0
		"special":
			var e := sin(k * PI)
			rot.y = e * 360.0
			off.y = e * 0.35
			off.z = -e * 0.55
		"block":
			rot.x = -14.0 * sin(k * PI)
			off.z = 0.12 * sin(k * PI)
		"dodge":
			var e := sin(k * PI)
			off.y = e * 0.5
			rot.x = e * -200.0
		"hit":
			var e := _impulse(k)
			off.z = e * 0.35
			rot.x = e * 24.0
			rot.y = e * 18.0
		"ko":
			var e := smoothstep(0.0, 1.0, k)
			rot.x = e * -88.0
			off.y = e * -0.25
			off.z = e * 0.4
		"win":
			rot.y = sin(k * PI * 3.0) * 18.0
			off.y = absf(sin(k * PI * 2.0)) * 0.26
		_:
			off = Vector3.ZERO
	model_root.position = off
	model_root.rotation_degrees = rot


func _impulse(k: float) -> float:
	return sin(clampf(k, 0.0, 1.0) * PI) * (1.0 - k * 0.3)


func set_aggro_pose(amount: float) -> void:
	# Additive spine lean toward the fight (works for both clip and proc rigs).
	if skeleton == null:
		return
	var idx := skeleton.find_bone("Spine")
	if idx < 0:
		idx = skeleton.find_bone("Chest")
	if idx < 0:
		return
	var q := Quaternion(Vector3.RIGHT, deg_to_rad(-6.0 * amount))
	skeleton.set_bone_pose_rotation(idx, q)


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null


func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_anim_player(c)
		if r != null:
			return r
	return null


func _apply_tint(n: Node, tint: Color) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for s in mi.get_surface_override_material_count():
			var mat := mi.get_active_material(s)
			if mat is StandardMaterial3D:
				var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.albedo_color = dup.albedo_color * tint
				mi.set_surface_override_material(s, dup)
			elif mat is BaseMaterial3D:
				var dup2 := mat.duplicate() as BaseMaterial3D
				dup2.albedo_color = dup2.albedo_color * tint
				mi.set_surface_override_material(s, dup2)
	for c in n.get_children():
		_apply_tint(c, tint)
