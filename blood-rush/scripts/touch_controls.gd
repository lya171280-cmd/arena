# Multitouch controls: left virtual stick + right action buttons
# (punch, kick, heavy, block, dodge, special). Mouse emulation for desktop.
class_name BRTouchControls
extends CanvasLayer

signal action(action: String)

var move_vector := Vector2.ZERO
var block_held := false
var _stick_base: Control
var _stick_knob: Control
var _stick_touch := -1
var _stick_origin := Vector2.ZERO
var _buttons := {}


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_stick_base = _circle(Vector2(230, 470), 120.0, Color(1, 1, 1, 0.10))
	root.add_child(_stick_base)
	_stick_knob = _circle(Vector2(230, 470), 52.0, Color(1, 1, 1, 0.28))
	root.add_child(_stick_knob)
	var layout := [
		["punch", Vector2(1030, 470), 62.0, Color(0.9, 0.3, 0.2, 0.42)],
		["kick", Vector2(1150, 390), 58.0, Color(0.9, 0.55, 0.2, 0.42)],
		["heavy", Vector2(1150, 545), 58.0, Color(0.6, 0.25, 0.85, 0.42)],
		["block", Vector2(915, 545), 54.0, Color(0.25, 0.55, 0.9, 0.42)],
		["dodge", Vector2(915, 395), 54.0, Color(0.25, 0.8, 0.85, 0.42)],
		["special", Vector2(1040, 285), 62.0, Color(1.0, 0.75, 0.1, 0.5)],
	]
	for item: Array in layout:
		var btn := _circle(item[1] as Vector2, item[2] as float, item[3] as Color)
		var lbl := Label.new()
		lbl.text = String(item[0]).to_upper().substr(0, 2)
		lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 20)
		btn.add_child(lbl)
		root.add_child(btn)
		_buttons[item[0] as String] = btn


func _circle(pos: Vector2, radius: float, color: Color) -> Control:
	var c := Control.new()
	c.position = pos - Vector2(radius, radius)
	c.size = Vector2(radius * 2, radius * 2)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var draw := _CircleDrawer.new()
	draw.radius = radius
	draw.color = color
	c.add_child(draw)
	draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.set_meta("radius", radius)
	return c


class _CircleDrawer:
	extends Control
	var radius := 60.0
	var color := Color(1, 1, 1, 0.2)

	func _draw() -> void:
		draw_circle(size / 2.0, radius, color)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_on_press(st.index, st.position)
		else:
			_on_release(st.index)
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _stick_touch:
			var delta: Vector2 = sd.position - _stick_origin
			var r: float = _stick_base.get_meta("radius", 120.0)
			if delta.length() > r:
				delta = delta.normalized() * r
			_stick_knob.position = _stick_base.position + Vector2(r, r) + delta - \
				(_stick_knob.size / 2.0)
			move_vector = delta / r
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_on_press(0, mb.position)
		else:
			_on_release(0)
	elif event is InputEventMouseMotion and _stick_touch == 0:
		var mm := event as InputEventMouseMotion
		var delta: Vector2 = mm.position - _stick_origin
		var r2: float = _stick_base.get_meta("radius", 120.0)
		if delta.length() > r2:
			delta = delta.normalized() * r2
		_stick_knob.position = _stick_base.position + Vector2(r2, r2) + delta - \
			(_stick_knob.size / 2.0)
		move_vector = delta / r2


func _on_press(index: int, pos: Vector2) -> void:
	var vp := get_viewport().get_visible_rect().size
	var scale_factor := vp / Vector2(1280, 720)
	var p := pos / scale_factor
	for key in _buttons:
		var btn: Control = _buttons[key]
		var center: Vector2 = btn.position + btn.size / 2.0
		var radius: float = btn.size.x / 2.0 + 24.0
		if p.distance_to(center) < radius:
			if key == "block":
				block_held = true
			else:
				action.emit(key)
			btn.modulate = Color(1.4, 1.4, 1.4)
			return
	# stick zone: left half
	if p.x < vp.x / scale_factor.x * 0.55 and _stick_touch == -1:
		_stick_touch = index
		_stick_origin = p
		_stick_base.position = p - _stick_base.size / 2.0
		_stick_knob.position = p - _stick_knob.size / 2.0


func _on_release(index: int) -> void:
	if index == _stick_touch:
		_stick_touch = -1
		move_vector = Vector2.ZERO
		_stick_base.position = Vector2(230, 470) - _stick_base.size / 2.0
		_stick_knob.position = Vector2(230, 470) - _stick_knob.size / 2.0
	block_held = false
	for key in _buttons:
		(_buttons[key] as Control).modulate = Color.WHITE
