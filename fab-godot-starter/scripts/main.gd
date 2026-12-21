extends Node3D

const MODELS: Array[Dictionary] = [
	{"name": "Warrior", "path": "res://assets/fab/warrior.fbx", "scale": 1.0, "offset": Vector3(0.0, 0.0, 0.0)},
	{"name": "Rogue", "path": "res://assets/fab/rogue.fbx", "scale": 1.0, "offset": Vector3(0.0, 0.0, 0.0)},
	{"name": "Viking Axe", "path": "res://assets/fab/viking_axe.glb", "scale": 0.55, "offset": Vector3(0.0, 0.75, 0.0)},
]

var model_root: Node3D
var camera: Camera3D
var name_label: Label
var status_label: Label

var yaw: float = -0.65
var pitch: float = 0.38
var distance: float = 6.0
var target: Vector3 = Vector3(0.0, 1.0, 0.0)
var current_index: int = 0
var auto_rotate: bool = true


func _ready() -> void:
	_build_environment()
	_build_camera()
	_build_ground()
	_build_ui()
	_show_model(0)


func _process(delta: float) -> void:
	if auto_rotate:
		yaw += delta * 0.22
	_update_camera()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		yaw -= motion.relative.x * 0.005
		pitch = clampf(pitch + motion.relative.y * 0.005, 0.05, 1.35)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			distance = clampf(distance - 0.5, 2.5, 14.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			distance = clampf(distance + 0.5, 2.5, 14.0)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		yaw -= drag.relative.x * 0.005
		pitch = clampf(pitch + drag.relative.y * 0.005, 0.05, 1.35)
	elif event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			auto_rotate = false


func _build_environment() -> void:
	var world_env: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.07, 0.08, 0.11, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.72, 0.85, 1.0)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = false
	world_env.environment = env
	add_child(world_env)

	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -32.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18.0, 145.0, 0.0)
	fill.light_energy = 0.35
	fill.light_color = Color(0.65, 0.78, 1.0, 1.0)
	add_child(fill)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.fov = 55.0
	camera.current = true
	add_child(camera)
	_update_camera()


func _update_camera() -> void:
	if camera == null:
		return
	var offset: Vector3 = Vector3(
		sin(yaw) * cos(pitch),
		sin(pitch),
		cos(yaw) * cos(pitch)
	) * distance
	camera.position = target + offset
	camera.look_at(target, Vector3.UP)


func _build_ground() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "GroundBody"
	add_child(body)

	var collision: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(30.0, 1.0, 30.0)
	collision.shape = box
	collision.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(collision)

	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(30.0, 30.0)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.19, 0.24, 1.0)
	material.roughness = 0.92
	plane.material = material
	mesh_instance.mesh = plane
	body.add_child(mesh_instance)

	model_root = Node3D.new()
	model_root.name = "ModelRoot"
	add_child(model_root)


func _build_ui() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)

	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 12.0
	panel.offset_top = 12.0
	panel.offset_right = -12.0
	panel.offset_bottom = 92.0
	root.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	name_label = Label.new()
	name_label.text = "FAB Vault Starter"
	name_label.add_theme_font_size_override("font_size", 22)
	vbox.add_child(name_label)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	vbox.add_child(row)

	for i in MODELS.size():
		var button: Button = Button.new()
		button.text = String(MODELS[i]["name"])
		button.pressed.connect(_show_model.bind(i))
		row.add_child(button)

	var rotate_button: CheckButton = CheckButton.new()
	rotate_button.text = "Auto rotate"
	rotate_button.button_pressed = auto_rotate
	rotate_button.toggled.connect(_on_auto_rotate_toggled)
	row.add_child(rotate_button)

	status_label = Label.new()
	status_label.text = "Drag to orbit. Mouse wheel or pinch to zoom."
	status_label.add_theme_font_size_override("font_size", 14)
	root.add_child(status_label)
	status_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	status_label.offset_left = 12.0
	status_label.offset_right = -12.0
	status_label.offset_top = -36.0
	status_label.offset_bottom = -12.0
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _on_auto_rotate_toggled(pressed: bool) -> void:
	auto_rotate = pressed


func _show_model(index: int) -> void:
	if index < 0 or index >= MODELS.size():
		return
	current_index = index
	for child: Node in model_root.get_children():
		child.queue_free()

	var data: Dictionary = MODELS[index]
	var model_name: String = String(data["name"])
	var path: String = String(data["path"])
	name_label.text = model_name

	var resource: Resource = load(path)
	if resource == null:
		status_label.text = "Missing asset: %s. Run tools/fetch_fab_assets.py or open the project in Godot to import it." % path
		return

	var instance: Node = null
	if resource is PackedScene:
		instance = (resource as PackedScene).instantiate()
	elif resource is Node:
		instance = (resource as Node).duplicate()

	if instance == null:
		status_label.text = "Asset loaded but could not be instantiated: %s" % path
		return

	instance.position = data["offset"] as Vector3
	var s: float = float(data["scale"])
	instance.scale = Vector3.ONE * s
	model_root.add_child(instance)
	status_label.text = "Drag to orbit. Mouse wheel or pinch to zoom."
