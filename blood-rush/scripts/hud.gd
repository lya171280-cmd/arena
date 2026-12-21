# In-match HUD: health/stamina/special bars, timer, combo counter,
# callout labels and match banner.
class_name BRHUD
extends CanvasLayer

var p1_health: ProgressBar
var p2_health: ProgressBar
var p1_stamina: ProgressBar
var p2_stamina: ProgressBar
var p1_special: ProgressBar
var p2_special: ProgressBar
var timer_label: Label
var combo_label: Label
var banner: Label
var callout_label: Label
var name_p1: Label
var name_p2: Label
var _callout_t := 0.0
var _banner_t := 0.0


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	# top bars
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18.0
	top.offset_top = 12.0
	top.offset_right = -18.0
	top.offset_bottom = 86.0
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)
	var left := _side_panel(true)
	var right := _side_panel(false)
	top.add_child(left)
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_BEGIN
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_label = Label.new()
	timer_label.text = "99"
	timer_label.add_theme_font_size_override("font_size", 34)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.add_theme_color_override("font_color", Color(1, 0.85, 0.5))
	mid.add_child(timer_label)
	combo_label = Label.new()
	combo_label.text = ""
	combo_label.add_theme_font_size_override("font_size", 22)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.add_theme_color_override("font_color", Color(1, 0.6, 0.15))
	mid.add_child(combo_label)
	top.add_child(mid)
	top.add_child(right)
	# banner + callout
	banner = Label.new()
	banner.set_anchors_preset(Control.PRESET_CENTER)
	banner.position = Vector2(-300, -60)
	banner.size = Vector2(600, 100)
	banner.add_theme_font_size_override("font_size", 72)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_color_override("font_color", Color(1, 0.12, 0.15))
	banner.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	banner.add_theme_constant_override("shadow_offset_x", 4)
	banner.add_theme_constant_override("shadow_offset_y", 4)
	root.add_child(banner)
	callout_label = Label.new()
	callout_label.set_anchors_preset(Control.PRESET_CENTER)
	callout_label.position = Vector2(-300, 70)
	callout_label.size = Vector2(600, 70)
	callout_label.add_theme_font_size_override("font_size", 44)
	callout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	callout_label.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
	root.add_child(callout_label)
	BRSignals.callout.connect(show_callout)


func _side_panel(is_left: bool) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_stretch_ratio = 2.2
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_l := Label.new()
	name_l.text = "PLAYER" if is_left else "ENEMY"
	name_l.add_theme_font_size_override("font_size", 18)
	name_l.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))
	name_l.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_LEFT if is_left else HORIZONTAL_ALIGNMENT_RIGHT
	)
	v.add_child(name_l)
	if is_left:
		name_p1 = name_l
	else:
		name_p2 = name_l
	var hp := _bar(Color(0.78, 0.1, 0.12))
	var st := _bar(Color(0.2, 0.65, 0.3))
	var sp := _bar(Color(0.85, 0.62, 0.1))
	st.custom_minimum_size = Vector2(0, 10)
	sp.custom_minimum_size = Vector2(0, 8)
	v.add_child(hp)
	v.add_child(st)
	v.add_child(sp)
	if is_left:
		p1_health = hp
		p1_stamina = st
		p1_special = sp
	else:
		p2_health = hp
		p2_stamina = st
		p2_special = sp
	return v


func _bar(color: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(0, 18)
	b.show_percentage = false
	b.max_value = 100.0
	b.value = 100.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.06, 0.08, 0.85)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(6)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fill)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func set_names(p1: String, p2: String) -> void:
	name_p1.text = p1
	name_p2.text = p2


func update_bars(h1: float, m1: float, s1: float, sp1: float,
		h2: float, m2: float, s2: float, sp2: float) -> void:
	p1_health.value = h1 / maxf(m1, 1.0) * 100.0
	p2_health.value = h2 / maxf(m2, 1.0) * 100.0
	p1_stamina.value = s1
	p2_stamina.value = s2
	p1_special.value = sp1
	p2_special.value = sp2


func set_timer(t: float) -> void:
	timer_label.text = str(int(ceil(t)))


func set_combo(count: int) -> void:
	combo_label.text = ("COMBO x" + str(count)) if count >= 2 else ""


func show_banner(text: String, dur := 1.6) -> void:
	banner.text = text
	banner.modulate.a = 1.0
	_banner_t = dur


func show_callout(text: String) -> void:
	callout_label.text = text
	callout_label.modulate.a = 1.0
	_callout_t = 0.9


func _process(delta: float) -> void:
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t < 0.5:
			banner.modulate.a = _banner_t * 2.0
		if _banner_t <= 0.0:
			banner.text = ""
	if _callout_t > 0.0:
		_callout_t -= delta
		if _callout_t < 0.3:
			callout_label.modulate.a = _callout_t * 3.3
		if _callout_t <= 0.0:
			callout_label.text = ""
