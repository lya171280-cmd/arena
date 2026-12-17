extends SceneTree

const ROCK_SCENE_PATH := "res://assets/polyhaven_rock_moss_set_01/rock_moss_set_01.gltf"
const CHARACTER_SCENE_PATH := "res://assets/kenney_animated_characters/character-medium.glb"
const IDLE_SCENE_PATH := "res://assets/kenney_animated_characters/idle.glb"

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var rock_root := _load_scene(ROCK_SCENE_PATH, "photogrammetry rock set")
	if rock_root != null:
		_check_model_and_textures(rock_root, "rock set", true)
		rock_root.free()

	var character_root := _load_scene(CHARACTER_SCENE_PATH, "Kenney medium character")
	if character_root != null:
		_check_skeleton(character_root, "character model")
		_check_bounds(character_root, "character model", 0.1, 20.0)

	var idle_root := _load_scene(IDLE_SCENE_PATH, "Kenney idle animation")
	if idle_root != null:
		_check_skeleton(idle_root, "idle animation scene")
		_check_idle_animation(idle_root)

	if character_root != null and idle_root != null:
		_check_matching_rigs(character_root, idle_root)
	if character_root != null:
		character_root.free()
	if idle_root != null:
		idle_root.free()

	if failures.is_empty():
		print("PASS: all selected glTF/GLB fixtures imported and passed structure, texture, skeleton, animation, and scale checks")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)

func _load_scene(path: String, label: String) -> Node3D:
	var resource := ResourceLoader.load(path)
	if not resource is PackedScene:
		_fail("%s did not load as PackedScene (%s)" % [label, path])
		return null
	var instance := (resource as PackedScene).instantiate()
	if not instance is Node3D:
		_fail("%s root is not Node3D (%s)" % [label, path])
		instance.free()
		return null
	root.add_child(instance)
	return instance as Node3D

func _check_model_and_textures(instance: Node3D, label: String, require_textures: bool) -> void:
	var mesh_instances: Array[MeshInstance3D] = []
	_collect_type(instance, MeshInstance3D, mesh_instances)
	_check(not mesh_instances.is_empty(), "%s contains at least one MeshInstance3D" % label)

	var texture_count := 0
	var surface_count := 0
	for mesh_instance in mesh_instances:
		if mesh_instance.mesh == null:
			continue
		surface_count += mesh_instance.mesh.get_surface_count()
		for surface_index in mesh_instance.mesh.get_surface_count():
			var material := mesh_instance.mesh.surface_get_material(surface_index)
			if material is BaseMaterial3D:
				var base_material := material as BaseMaterial3D
				if base_material.albedo_texture != null:
					texture_count += 1
				if base_material.normal_enabled and base_material.normal_texture != null:
					texture_count += 1
				if base_material.roughness_texture != null:
					texture_count += 1

	_check(surface_count > 0, "%s has imported mesh surfaces" % label)
	print("INFO: %s mesh instances=%d surfaces=%d material texture slots=%d" % [label, mesh_instances.size(), surface_count, texture_count])
	if require_textures:
		_check(texture_count >= 3, "%s retained color, normal, and roughness texture assignments" % label)
	_check_bounds(instance, label, 0.01, 100.0)

func _check_skeleton(instance: Node3D, label: String) -> void:
	var skeletons: Array[Skeleton3D] = []
	_collect_type(instance, Skeleton3D, skeletons)
	_check(not skeletons.is_empty(), "%s contains a Skeleton3D" % label)
	var max_bones := 0
	for skeleton in skeletons:
		max_bones = maxi(max_bones, skeleton.get_bone_count())
	print("INFO: %s skeletons=%d max_bones=%d" % [label, skeletons.size(), max_bones])
	_check(max_bones >= 40, "%s retains the expected 45-joint character rig (got %d)" % [label, max_bones])

func _check_matching_rigs(character_instance: Node3D, animation_instance: Node3D) -> void:
	var character_skeletons: Array[Skeleton3D] = []
	var animation_skeletons: Array[Skeleton3D] = []
	_collect_type(character_instance, Skeleton3D, character_skeletons)
	_collect_type(animation_instance, Skeleton3D, animation_skeletons)
	if character_skeletons.is_empty() or animation_skeletons.is_empty():
		_fail("character and idle-animation scenes both contain skeletons for compatibility comparison")
		return
	var character_skeleton := character_skeletons[0]
	var animation_skeleton := animation_skeletons[0]
	var bones_match := character_skeleton.get_bone_count() == animation_skeleton.get_bone_count()
	var matching_bones := 0
	for bone_index in mini(character_skeleton.get_bone_count(), animation_skeleton.get_bone_count()):
		if character_skeleton.get_bone_name(bone_index) == animation_skeleton.get_bone_name(bone_index):
			matching_bones += 1
		else:
			bones_match = false
	print("INFO: shared-rig name/order matches=%d/%d" % [matching_bones, character_skeleton.get_bone_count()])
	_check(bones_match and matching_bones >= 40, "separate character and idle GLBs use the same ordered rig (got %d matching bones)" % matching_bones)

func _check_idle_animation(instance: Node3D) -> void:
	var animation_players: Array[AnimationPlayer] = []
	_collect_type(instance, AnimationPlayer, animation_players)
	var found_idle := false
	var idle_track_count := 0
	var names: Array[String] = []
	for animation_player in animation_players:
		for animation_name in animation_player.get_animation_list():
			names.append(animation_name)
			if animation_name == "Idle":
				var animation := animation_player.get_animation(animation_name)
				if animation != null:
					found_idle = animation.length > 0.0
					idle_track_count = animation.get_track_count()
	print("INFO: imported animation names=%s Idle tracks=%d" % [str(names), idle_track_count])
	_check(found_idle and idle_track_count >= 10, "separate idle GLB retains a non-zero-length multi-track 'Idle' animation (got %d tracks)" % idle_track_count)

func _check_bounds(instance: Node3D, label: String, min_extent: float, max_extent: float) -> void:
	var mesh_instances: Array[MeshInstance3D] = []
	_collect_type(instance, MeshInstance3D, mesh_instances)
	var has_bounds := false
	var bounds := AABB()
	for mesh_instance in mesh_instances:
		if mesh_instance.mesh == null:
			continue
		var transformed_bounds: AABB = mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
		if not has_bounds:
			bounds = transformed_bounds
			has_bounds = true
		else:
			bounds = bounds.merge(transformed_bounds)
	if not has_bounds:
		_fail("%s has no mesh bounds to measure" % label)
		return
	var size := bounds.size
	var largest_extent := maxf(size.x, maxf(size.y, size.z))
	print("INFO: %s aggregate bounds size=%s m" % [str(size), "%.4f" % largest_extent])
	var finite_bounds := is_finite(size.x) and is_finite(size.y) and is_finite(size.z)
	_check(finite_bounds, "%s has finite imported bounds" % label)
	_check(finite_bounds and largest_extent >= min_extent and largest_extent <= max_extent, "%s bounding extent is non-zero and below the broad safety limit (%.4f m)" % [label, largest_extent])

func _collect_type(node: Node, type: Variant, output: Array) -> void:
	if is_instance_of(node, type):
		output.append(node)
	for child in node.get_children():
		_collect_type(child, type, output)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: " + message)
	else:
		_fail(message)

func _fail(message: String) -> void:
	failures.append(message)
