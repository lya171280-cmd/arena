extends Node3D

const PHYSICS_STEPS := 120


func _ready() -> void:
	call_deferred("_run_smoke_tests")


func _run_smoke_tests() -> void:
	var render_target := get_node_or_null("RenderTarget") as MeshInstance3D
	if not _check(render_target != null, "scene contains the 3D render target"):
		get_tree().quit(1)
		return
	if not _check(render_target.mesh is BoxMesh, "mesh resource is attached to the render target"):
		get_tree().quit(1)
		return

	var camera := get_node_or_null("Camera3D") as Camera3D
	if not _check(camera != null and camera.current, "active 3D camera is configured"):
		get_tree().quit(1)
		return

	var input_action := "smoke_jump"
	if not InputMap.has_action(input_action):
		InputMap.add_action(input_action)
	Input.action_press(input_action, 1.0)
	if not _check(Input.is_action_pressed(input_action), "programmatic input press reaches the InputMap action"):
		get_tree().quit(1)
		return
	Input.action_release(input_action)
	if not _check(not Input.is_action_pressed(input_action), "programmatic input release clears the InputMap state"):
		get_tree().quit(1)
		return

	var body := get_node_or_null("TestBall") as RigidBody3D
	if not _check(body != null, "scene contains the 3D physics body"):
		get_tree().quit(1)
		return
	var initial_y := body.global_position.y
	for _step in range(PHYSICS_STEPS):
		await get_tree().physics_frame
	var final_y := body.global_position.y
	if not _check(final_y < initial_y - 0.5, "gravity advances the rigid body"):
		get_tree().quit(1)
		return
	if not _check(final_y > -0.25 and final_y < 1.25, "rigid body collides with the static floor"):
		get_tree().quit(1)
		return

	print("GODOT_SMOKE_PASS: scene, mesh/camera resources, input map, and 3D physics")
	get_tree().quit(0)


func _check(condition: bool, label: String) -> bool:
	if condition:
		print("PASS: ", label)
		return true
	push_error("FAIL: " + label)
	return false
