# Cinematic post-processing: screen shader (vignette, chromatic aberration,
# grain, desaturation, damage pulse), speed lines, letterbox bars.
class_name BRPostFX
extends CanvasLayer

var overlay: ColorRect
var speed_lines: ColorRect
var bar_top: ColorRect
var bar_bottom: ColorRect
var _mat: ShaderMaterial
var _speed_mat: ShaderMaterial
var _pulse := 0.0
var _aberr := 0.0
var _desat := 0.0
var _grain := 0.045
var _vignette := 0.42


func _ready() -> void:
	layer = 8
	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vignette : hint_range(0.0, 1.0) = 0.42;
uniform float aberration : hint_range(0.0, 0.03) = 0.0;
uniform float grain : hint_range(0.0, 0.2) = 0.045;
uniform float pulse : hint_range(0.0, 1.0) = 0.0;
uniform float desat : hint_range(0.0, 1.0) = 0.0;
uniform vec4 pulse_color : source_color = vec4(0.75, 0.03, 0.04, 1.0);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 center = uv - vec2(0.5);
	float d = length(center);
	vec2 off = center * (aberration + pulse * 0.014);
	float r = texture(screen_tex, uv + off).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, uv - off).b;
	vec3 col = vec3(r, g, b);
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(luma), desat);
	float vig = smoothstep(0.92, 0.28, d);
	col *= mix(1.0, vig, vignette);
	col = mix(col, pulse_color.rgb, pulse * 0.38);
	float n = fract(sin(dot(uv * (7.0 + fract(TIME * 13.0)),
		vec2(12.9898, 78.233))) * 43758.5453);
	col += (n - 0.5) * grain;
	COLOR = vec4(col, 1.0);
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("vignette", _vignette)
	_mat.set_shader_parameter("grain", _grain)
	overlay.material = _mat
	add_child(overlay)
	speed_lines = ColorRect.new()
	speed_lines.set_anchors_preset(Control.PRESET_FULL_RECT)
	speed_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh2 := Shader.new()
	sh2.code = """
shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 line_color : source_color = vec4(1.0, 0.86, 0.6, 0.4);

void fragment() {
	vec2 uv = SCREEN_UV - vec2(0.5);
	float ang = atan(uv.y, uv.x);
	float rad = length(uv);
	float lines = pow(sin(ang * 52.0) * 0.5 + 0.5, 7.0);
	float mask = smoothstep(0.24, 0.72, rad);
	COLOR = vec4(line_color.rgb, lines * mask * intensity);
}
"""
	_speed_mat = ShaderMaterial.new()
	_speed_mat.shader = sh2
	speed_lines.material = _speed_mat
	add_child(speed_lines)
	bar_top = ColorRect.new()
	bar_top.color = Color(0, 0, 0, 1)
	bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar_top.offset_bottom = 0.0
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar_top)
	bar_bottom = ColorRect.new()
	bar_bottom.color = Color(0, 0, 0, 1)
	bar_bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_bottom.offset_top = 720.0
	bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar_bottom)


func set_grading(vignette: float, grain: float, desat: float) -> void:
	_vignette = vignette
	_grain = grain
	_desat = desat
	_mat.set_shader_parameter("vignette", vignette)
	_mat.set_shader_parameter("grain", grain)
	_mat.set_shader_parameter("desat", desat)


func pulse(amount: float, color := Color(0.75, 0.03, 0.04)) -> void:
	_pulse = clampf(amount, 0.0, 1.0)
	_mat.set_shader_parameter("pulse", _pulse)
	_mat.set_shader_parameter("pulse_color", color)
	_aberr = _pulse * 0.012
	_mat.set_shader_parameter("aberration", _aberr)


func update(delta: float) -> void:
	if _pulse > 0.0:
		_pulse = maxf(_pulse - delta * 1.9, 0.0)
		_mat.set_shader_parameter("pulse", _pulse)
		_mat.set_shader_parameter("aberration", _pulse * 0.012)
	# slow-mo: gently desaturate while Engine.time_scale is reduced
	var target_desat := _desat
	if Engine.time_scale < 0.95:
		target_desat = maxf(_desat, 0.35)
	var cur: float = _mat.get_shader_parameter("desat")
	_mat.set_shader_parameter("desat", lerpf(cur, target_desat, delta * 5.0))


func speed(intensity: float) -> void:
	_speed_mat.set_shader_parameter("intensity", clampf(intensity, 0.0, 1.0))


func letterbox(on: bool, dur := 0.55) -> void:
	var h := 92.0 if on else 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(bar_top, "offset_bottom", h, dur)
	tw.tween_property(bar_bottom, "offset_top", 720.0 - h, dur)
