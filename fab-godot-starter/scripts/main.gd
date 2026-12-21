extends Node3D

## FAB Vault mini-game: collect gold orbs, avoid red hunters, beat the clock.
## Player model: Warrior (FBX) from FAB_ASSETS_VAULT. Special pickup: Viking Axe (GLB).

class Orb:
	var node: Node3D
	var base_y: float = 1.2
	var phase: float = 0.0


class Enemy:
	var node: Node3D
	var vel: Vector3 = Vector3.ZERO


const STATE_MENU: int = 0
const STATE_PLAYING: int = 1
const STATE_OVER: int = 2

const ARENA_HALF: float = 13.0
const PLAYER_SPEED: float = 7.5
const ROUND_TIME: float = 60.0
const ORB_COUNT: int = 12
const ENEMY_COUNT: int = 4
const JOY_RADIUS: float = 110.0

var state: int = STATE_MENU
var score: int = 0
var time_left: float = ROUND_TIME
var elapsed: float = 0.0
var invuln_time: float = 0.0
var flash_time: float = 0.0
var axe_time: float = 8.0

var player_root: Node3D
var player_visual: Node3D
var camera: Camera3D
var axe_holder: Node3D
var orbs: Array = []
var enemies: Array = []

var score_label: Label
var time_label: Label
var message_label: Label
var hint_label: Label
var flash_label: Label
var start_button: Button
var joy_ring: Control

var joy_touch_index: int = -1
var joy_origin: Vector2 = Vector2.ZERO
var joy_vector: Vector2 = Vector2.ZERO


func _ready() -> void:
	_build_environment()
	_build_world()
	_build_player()
	_build_pickups()
	_build_enemies()
	_build_ui()
	_reset_round()
	state = STATE_MENU
	message_label.text = "FAB VAULT ARENA"
	start_button.text = "TAP TO START"
	start_button.visible = true


func _process(delta: float) -> void:
	elapsed += delta
	_animate_orbs(delta)

	if axe_holder != null and axe_holder.visible:
		axe_holder.rotate_y(delta * 1.4)

	if state == STATE_PLAYING:
		_update_player(delta)
		_update_enemies(delta)
		_check_pickups(delta)

		invuln_time = maxf(0.0, invuln_time - delta)
		flash_time = maxf(0.0, flash_time - delta)

		time_left -= delta
		if time_left <= 0.0:
			time_left = 0.0
			_end_game()

		_update_hud()

	_update_camera(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and joy_touch_index == -1 and touch.position.x < _screen_size().x * 0.55:
			joy_touch_index = touch.index
			joy_origin = touch.position
			joy_vector = Vector2.ZERO
			_show_joy(touch.position)
		elif not touch.pressed and touch.index == joy_touch_index:
			joy_touch_index = -1
			joy_vector = Vector2.ZERO
			_hide_joy()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == joy_touch_index:
			var delta: Vector2 = (drag.position - joy_origin).limit_length(JOY_RADIUS)
			joy_vector = delta / JOY_RADIUS
			_show_joy(drag.position)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if state == STATE_MENU or state == STATE_OVER:
				# Clicking outside the button still starts the game.
				pass


func _read_move_direction() -> Vector2:
	var dir: Vector2 = joy_vector
	var kb: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if kb.length() > 0.05:
		dir = kb
	if dir.length() > 1.0:
		dir = dir.normalized()
	return dir


func _update_player(delta: float) -> void:
	var dir: Vector2 = _read_move_direction()
	var dir3: Vector3 = Vector3(dir.x, 0.0, dir.y)
	player_root.position += dir3 * PLAYER_SPEED * delta
	player_root.position.x = clampf(player_root.position.x, -ARENA_HALF, ARENA_HALF)
	player_root.position.z = clampf(player_root.position.z, -ARENA_HALF, ARENA_HALF)

	if dir3.length() > 0.05 and player_visual != null:
		var target_yaw: float = atan2(dir3.x, dir3.z)
		var turn: float = clampf(10.0 * delta, 0.0, 1.0)
		player_visual.rotation.y = lerp_angle(player_visual.rotation.y, target_yaw, turn)

	# Player flash while invulnerable.
	if player_visual != null:
		var s: float = 1.0 + 0.06 * sin(elapsed * 12.0)
		player_visual.scale = Vector3.ONE * s


func _update_enemies(delta: float) -> void:
	for e in enemies:
		var node: Node3D = e.node
		node.position += e.vel * delta
		if node.position.x > ARENA_HALF or node.position.x < -ARENA_HALF:
			e.vel.x = -e.vel.x
			node.position.x = clampf(node.position.x, -ARENA_HALF, ARENA_HALF)
		if node.position.z > ARENA_HALF or node.position.z < -ARENA_HALF:
			e.vel.z = -e.vel.z
			node.position.z = clampf(node.position.z, -ARENA_HALF, ARENA_HALF)

		if invuln_time <= 0.0 and node.position.distance_to(player_root.position) < 2.1:
			invuln_time = 1.5
			flash_time = 0.9
			score = maxi(0, score - 15)


func _check_pickups(delta: float) -> void:
	for orb in orbs:
		if orb.node.position.distance_to(player_root.position) < 1.9:
			score += 10
			orb.node.position = _random_pos(orb.base_y)

	if axe_holder != null and axe_holder.visible:
		if axe_holder.position.distance_to(player_root.position) < 2.2:
			score += 50
			axe_holder.visible = false
			axe_time = 12.0
			flash_time = 0.9
	else:
		axe_time -= delta
		if axe_time <= 0.0:
			axe_holder.position = _random_pos(1.0)
			axe_holder.visible = true


func _animate_orbs(delta: float) -> void:
	for orb in orbs:
		orb.node.position.y = orb.base_y + sin(elapsed * 2.2 + orb.phase) * 0.4
		orb.node.rotate_y(delta * 1.8)


func _update_camera(delta: float) -> void:
	if camera == null:
		return
	var target_pos: Vector3 = player_root.position + Vector3(0.0, 9.5, 12.5)
	camera.position = camera.position.lerp(target_pos, clampf(5.0 * delta, 0.0, 1.0))
	var look_target: Vector3 = player_root.position + Vector3(0.0, 1.0, -1.5)
	if camera.position.distance_to(look_target) > 0.5:
		camera.look_at(look_target, Vector3.UP)


func _update_hud() -> void:
	score_label.text = "SCORE %d" % score
	time_label.text = "TIME %d" % ceili(time_left)
	if flash_time > 0.0:
		flash_label.visible = true
		flash_label.text = "-15 HIT!" if invuln_time > 0.0 else "+"
	else:
		flash_label.visible = false


func _start_game() -> void:
	_reset_round()
	state = STATE_PLAYING
	message_label.visible = false
	start_button.visible = false


func _end_game() -> void:
	state = STATE_OVER
	message_label.visible = true
	message_label.text = "TIME'S UP!\nFINAL SCORE: %d" % score
	start_button.text = "PLAY AGAIN"
	start_button.visible = true


func _reset_round() -> void:
	score = 0
	time_left = ROUND_TIME
	invuln_time = 0.0
	flash_time = 0.0
	axe_time = 8.0
	player_root.position = Vector3.ZERO
	if player_visual != null:
		player_visual.rotation.y = 0.0
		player_visual.scale = Vector3.ONE

	for orb in orbs:
		orb.node.position = _random_pos(orb.base_y)
	for e in enemies:
		e.node.position = _random_pos(1.1)
		var speed: float = randf_range(3.5, 5.5)
		var angle: float = randf_range(0.0, TAU)
		e.vel = Vector3(sin(angle), 0.0, cos(angle)) * speed

	axe_holder.position = _random_pos(1.0)
	axe_holder.visible = true


func _random_pos(y: float) -> Vector3:
	var x: float = randf_range(-ARENA_HALF + 1.5, ARENA_HALF - 1.5)
	var z: float = randf_range(-ARENA_HALF + 1.5, ARENA_HALF - 1.5)
	return Vector3(x, y, z)


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size


func _show_joy(pos: Vector2) -> void:
	joy_ring.visible = true
	joy_ring.position = pos - Vector2(60, 60)


func _hide_joy() -> void:
	joy_ring.visible = false


# ---------- world building ----------

func _build_environment() -> void:
	var world_env: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.06, 0.10, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.60, 0.68, 0.82, 1.0)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.environment = env
	add_child(world_env)

	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)

	camera = Camera3D.new()
	camera.fov = 58.0
	camera.current = true
	camera.position = Vector3(0.0, 9.5, 12.5)
	add_child(camera)


func _build_world() -> void:
	var ground: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(34.0, 34.0)
	var ground_mat: StandardMaterial3D = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.14, 0.17, 0.23, 1.0)
	ground_mat.roughness = 0.95
	plane.material = ground_mat
	ground.mesh = plane
	add_child(ground)

	# Arena border walls (visual only).
	var wall_mat: StandardMaterial3D = StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.25, 0.30, 0.42, 1.0)
	var wall_size: Vector3 = Vector3(2.0, 1.2, 28.0)
	for i: int in 4:
		var wall: MeshInstance3D = MeshInstance3D.new()
		var box: BoxMesh = BoxMesh.new()
		box.size = wall_size
		box.material = wall_mat
		wall.mesh = box
		match i:
			0:
				wall.position = Vector3(14.0, 0.6, 0.0)
			1:
				wall.position = Vector3(-14.0, 0.6, 0.0)
			2:
				wall.position = Vector3(0.0, 0.6, 14.0)
				wall.rotation.y = PI * 0.5
			3:
				wall.position = Vector3(0.0, 0.6, -14.0)
				wall.rotation.y = PI * 0.5
		add_child(wall)


func _build_player() -> void:
	player_root = Node3D.new()
	player_root.name = "Player"
	add_child(player_root)

	var scene: Resource = load("res://assets/fab/warrior.fbx")
	if scene is PackedScene:
		player_visual = (scene as PackedScene).instantiate()
	else:
		player_visual = Node3D.new()
		player_visual.add_child(_make_ball(Color(0.3, 0.6, 1.0), 1.0, true))
	player_root.add_child(player_visual)

	# Shadow blob under the player.
	var blob: MeshInstance3D = MeshInstance3D.new()
	var quad: PlaneMesh = PlaneMesh.new()
	quad.size = Vector2(1.8, 1.8)
	var blob_mat: StandardMaterial3D = StandardMaterial3D.new()
	blob_mat.albedo_color = Color(0.0, 0.0, 0.0, 0.35)
	blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quad.material = blob_mat
	blob.mesh = quad
	blob.position = Vector3(0.0, 0.05, 0.0)
	player_root.add_child(blob)


func _build_pickups() -> void:
	for i: int in ORB_COUNT:
		var orb: Orb = Orb.new()
		orb.node = Node3D.new()
		orb.node.add_child(_make_ball(Color(1.0, 0.78, 0.15), 0.55, true))
		orb.base_y = 1.2
		orb.phase = float(i) * 0.7
		orb.node.position = _random_pos(orb.base_y)
		add_child(orb.node)
		orbs.append(orb)

	# Special pickup: real Viking Axe model from the vault.
	axe_holder = Node3D.new()
	axe_holder.name = "VikingAxe"
	var axe_res: Resource = load("res://assets/fab/viking_axe.glb")
	if axe_res is PackedScene:
		var axe_model: Node = (axe_res as PackedScene).instantiate()
		axe_model.scale = Vector3.ONE * 0.5
		axe_holder.add_child(axe_model)
	else:
		axe_holder.add_child(_make_ball(Color(0.9, 0.2, 0.2), 0.8, true))
	axe_holder.position = _random_pos(1.0)
	add_child(axe_holder)


func _build_enemies() -> void:
	for i: int in ENEMY_COUNT:
		var e: Enemy = Enemy.new()
		e.node = Node3D.new()
		e.node.add_child(_make_ball(Color(0.92, 0.18, 0.22), 0.95, true))
		e.node.position = _random_pos(1.1)
		var speed: float = randf_range(3.5, 5.5)
		var angle: float = randf_range(0.0, TAU)
		e.vel = Vector3(sin(angle), 0.0, cos(angle)) * speed
		add_child(e.node)
		enemies.append(e)


func _make_ball(color: Color, radius: float, emissive: bool) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 1.1
	mesh.material = mat
	mi.mesh = mesh
	return mi


# ---------- UI ----------

func _build_ui() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)

	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	# Top HUD.
	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 12.0
	panel.offset_top = 12.0
	panel.offset_right = -12.0
	panel.offset_bottom = 64.0
	root.add_child(panel)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	panel.add_child(row)

	score_label = Label.new()
	score_label.text = "SCORE 0"
	score_label.add_theme_font_size_override("font_size", 22)
	row.add_child(score_label)

	time_label = Label.new()
	time_label.text = "TIME 60"
	time_label.add_theme_font_size_override("font_size", 22)
	row.add_child(time_label)

	flash_label = Label.new()
	flash_label.text = ""
	flash_label.add_theme_font_size_override("font_size", 22)
	flash_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3))
	row.add_child(flash_label)

	# Bottom hint.
	hint_label = Label.new()
	hint_label.text = "Move: WASD / arrows / touch left side" \
		+ "   -   Gold orbs: +10   -   Viking axe: +50   -   Red hunters: -15"
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint_label)
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_left = 12.0
	hint_label.offset_right = -12.0
	hint_label.offset_top = -40.0
	hint_label.offset_bottom = -12.0

	# Center menu box.
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var menu_box: VBoxContainer = VBoxContainer.new()
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_box.add_theme_constant_override("separation", 18)
	center.add_child(menu_box)

	message_label = Label.new()
	message_label.text = "FAB VAULT ARENA"
	message_label.add_theme_font_size_override("font_size", 40)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_box.add_child(message_label)

	start_button = Button.new()
	start_button.text = "TAP TO START"
	start_button.custom_minimum_size = Vector2(260, 60)
	start_button.add_theme_font_size_override("font_size", 22)
	start_button.pressed.connect(_on_start_pressed)
	menu_box.add_child(start_button)

	# Virtual joystick indicator.
	joy_ring = PanelContainer.new()
	joy_ring.visible = false
	joy_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_ring.custom_minimum_size = Vector2(120, 120)
	var ring_style: StyleBoxFlat = StyleBoxFlat.new()
	ring_style.bg_color = Color(1.0, 1.0, 1.0, 0.12)
	ring_style.set_corner_radius_all(60)
	ring_style.border_width_bottom = 2
	ring_style.border_width_top = 2
	ring_style.border_width_left = 2
	ring_style.border_width_right = 2
	ring_style.border_color = Color(1.0, 1.0, 1.0, 0.35)
	joy_ring.add_theme_stylebox_override("panel", ring_style)
	root.add_child(joy_ring)


func _on_start_pressed() -> void:
	_start_game()
