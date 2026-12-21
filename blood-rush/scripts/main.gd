# BLOOD RUSH — app flow: menus, character select, match orchestration,
# lock-on camera, modes (arcade/survival/boss/training) and results.
extends Node

enum Screen { MENU, MODE, SELECT, MATCH, RESULTS }

const TOUCH_SCRIPT := preload("res://scripts/touch_controls.gd")
const HUD_SCRIPT := preload("res://scripts/hud.gd")
const ARENA_SCRIPT := preload("res://scripts/arena.gd")
const FIGHTER_SCENE := preload("res://scripts/fighter.gd")
const AI_SCRIPT := preload("res://scripts/ai.gd")
const FX_SCRIPT := preload("res://scripts/fx.gd")
const AUDIO_SCRIPT := preload("res://scripts/audio_manager.gd")
const POSTFX_SCRIPT := preload("res://scripts/post_fx.gd")

var screen := Screen.MENU
var ui_layer: CanvasLayer
var ui_root: Control
var world: Node3D
var arena: BRArena
var player: BRFighter
var enemy: BRFighter
var enemy_ai: BRAI
var hud: BRHUD
var touch: BRTouchControls
var fx: BRFX
var audio: BRAudioManager
var post_fx: BRPostFX
var flash_rect: ColorRect
var cam: Camera3D
var cam_pivot: Node3D

var mode := "arcade"
var pick_id := "warrior"
var arena_id := "temple"
var quality := "ultra"
var round_time := BRConfig.MAX_ROUND_TIME
var wave := 1
var wins := 0
var match_over := false
var _cam_dist := 9.0
var _end_t := 0.0
var _fov_punch := 0.0
var _speed_t := 0.0
var _cinematic := ""
var _cinematic_t := 0.0
var _cinematic_center := Vector3.ZERO
var _low_health := false


func _ready() -> void:
	get_window().min_size = Vector2i(960, 540)
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	audio = AUDIO_SCRIPT.new() as BRAudioManager
	add_child(audio)
	hud = HUD_SCRIPT.new() as BRHUD
	add_child(hud)
	hud.visible = false
	touch = TOUCH_SCRIPT.new() as BRTouchControls
	add_child(touch)
	touch.visible = false
	touch.action.connect(_on_touch_action)
	flash_rect = ColorRect.new()
	flash_rect.color = Color(0, 0, 0, 0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var flash_layer := CanvasLayer.new()
	flash_layer.layer = 5
	flash_layer.add_child(flash_rect)
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(flash_layer)
	post_fx = POSTFX_SCRIPT.new() as BRPostFX
	add_child(post_fx)
	fx = FX_SCRIPT.new(world, flash_rect) as BRFX
	cam = Camera3D.new()
	cam_pivot = Node3D.new()
	cam_pivot.add_child(cam)
	world.add_child(cam_pivot)
	cam.position = Vector3(0, 3.2, 9)
	cam.fov = 58.0
	cam.current = true
	_build_menu()
	_apply_quality(quality)


func _build_menu() -> void:
	_clear_ui()
	screen = Screen.MENU
	_build_showcase()
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui_root)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.02, 0.04)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(bg)
	var glow := ColorRect.new()
	glow.color = Color(0.35, 0.02, 0.06, 0.5)
	glow.set_anchors_preset(Control.PRESET_TOP_WIDE)
	glow.offset_bottom = 300.0
	ui_root.add_child(glow)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.position = Vector2(-220, -240)
	v.size = Vector2(440, 480)
	v.add_theme_constant_override("separation", 14)
	ui_root.add_child(v)
	var title := Label.new()
	title.text = "BLOOD RUSH"
	title.add_theme_font_size_override("font_size", 74)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.88, 0.1, 0.14))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	title.add_theme_constant_override("shadow_offset_x", 5)
	title.add_theme_constant_override("shadow_offset_y", 5)
	v.add_child(title)
	var sub := Label.new()
	sub.text = "قتال ثلاثي الأبعاد — سرعة، ضربات، مصير"
	sub.add_theme_font_size_override("font_size", 20)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(0.85, 0.75, 0.7))
	v.add_child(sub)
	_menu_btn(v, "القصة (Arcade)", func() -> void: _open_select("arcade"))
	_menu_btn(v, "البقاء (Survival)", func() -> void: _open_select("survival"))
	_menu_btn(v, "تحدي الزعيم (Boss)", func() -> void: _open_select("boss"))
	_menu_btn(v, "التدريب (Training)", func() -> void: _open_select("training"))
	var qrow := HBoxContainer.new()
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(qrow)
	var q_labels := {
		"ultra": "فائقة", "high": "عالية", "medium": "متوسطة", "low": "منخفضة",
	}
	for q: String in ["ultra", "high", "medium", "low"]:
		var b := _menu_btn(qrow, q_labels[q], func() -> void: _set_quality(q))
		b.custom_minimum_size = Vector2(98, 44)
	var note := Label.new()
	note.text = "وضع الجهاز: أفقي • تحكم متعدد اللمس • أصول FAB Vault • ترقية سينمائية 3D+"
	note.add_theme_font_size_override("font_size", 13)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.modulate = Color(1, 1, 1, 0.55)
	v.add_child(note)


func _menu_btn(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 56)
	b.add_theme_font_size_override("font_size", 22)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.07, 0.1)
	style.border_color = Color(0.8, 0.12, 0.16)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	b.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.32, 0.1, 0.14)
	b.add_theme_stylebox_override("hover", hover)
	var press := style.duplicate() as StyleBoxFlat
	press.bg_color = Color(0.5, 0.12, 0.16)
	b.add_theme_stylebox_override("pressed", press)
	b.pressed.connect(func() -> void:
		audio.play_sfx("click")
		cb.call()
	)
	parent.add_child(b)
	return b


func _build_showcase() -> void:
	# Attract mode: real 3D arena + fighter idling behind the main menu.
	if world != null:
		world.queue_free()
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	fx = FX_SCRIPT.new(world, flash_rect) as BRFX
	cam = Camera3D.new()
	cam_pivot = Node3D.new()
	cam_pivot.add_child(cam)
	world.add_child(cam_pivot)
	cam.position = Vector3(0, 2.6, 6.4)
	cam.fov = 52.0
	cam.current = true
	arena = ARENA_SCRIPT.new() as BRArena
	world.add_child(arena)
	arena.build("temple")
	var pcfg: Dictionary = BRConfig.FIGHTERS[pick_id].duplicate()
	pcfg["id"] = pick_id
	player = FIGHTER_SCENE.new() as BRFighter
	world.add_child(player)
	player.setup(pcfg, true)
	player.position = Vector3(0, 0.2, 0)
	player.rotation.y = -0.6


func _open_select(m: String) -> void:
	mode = m
	screen = Screen.SELECT
	_clear_ui()
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui_root)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.03, 0.06)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(bg)
	var head := Label.new()
	head.text = "اختر المقاتل — " + BRConfig.MODES.get(m, m)
	head.add_theme_font_size_override("font_size", 34)
	head.set_anchors_preset(Control.PRESET_TOP_WIDE)
	head.offset_top = 24.0
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", Color(1, 0.85, 0.6))
	ui_root.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.set_anchors_preset(Control.PRESET_CENTER)
	grid.position = Vector2(-330, -140)
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	ui_root.add_child(grid)
	for fid: String in BRConfig.FIGHTERS:
		var f: Dictionary = BRConfig.FIGHTERS[fid]
		var card := Button.new()
		card.custom_minimum_size = Vector2(210, 150)
		card.text = String(f["name"]) + "\n" + String(f.get("blurb", ""))
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_theme_font_size_override("font_size", 18)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.12, 0.08, 0.12)
		st.border_color = Color(0.85, 0.2, 0.2) if fid == pick_id else Color(0.35, 0.3, 0.4)
		st.set_border_width_all(3)
		st.set_corner_radius_all(14)
		card.add_theme_stylebox_override("normal", st)
		card.add_theme_stylebox_override("hover", st)
		card.pressed.connect(func() -> void:
			audio.play_sfx("click")
			pick_id = fid
			_start_match()
		)
		grid.add_child(card)
	var back := Button.new()
	back.text = "رجوع"
	back.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	back.position = Vector2(30, -80)
	back.custom_minimum_size = Vector2(160, 50)
	back.pressed.connect(func() -> void: audio.play_sfx("click"); _build_menu())
	ui_root.add_child(back)


func _start_match() -> void:
	_clear_ui()
	screen = Screen.MATCH
	hud.visible = true
	touch.visible = true
	wave = 1
	wins = 0
	round_time = BRConfig.MAX_ROUND_TIME
	match_over = false
	_cinematic = "intro"
	_cinematic_t = 0.0
	_low_health = false
	post_fx.letterbox(false, 0.01)
	post_fx.set_grading(0.42, 0.045, 0.0)
	_build_world()
	audio.play_voice("intro")
	hud.show_banner("BLOOD RUSH", 1.8)
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(self):
		audio.play_voice("fight")
		hud.show_banner("FIGHT!", 1.2)


func _build_world() -> void:
	if world != null:
		world.queue_free()
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	fx = FX_SCRIPT.new(world, flash_rect) as BRFX
	cam = Camera3D.new()
	cam_pivot = Node3D.new()
	cam_pivot.add_child(cam)
	world.add_child(cam_pivot)
	cam.position = Vector3(0, 3.2, 9)
	cam.fov = 58.0
	cam.current = true
	arena = ARENA_SCRIPT.new() as BRArena
	world.add_child(arena)
	arena.build(_arena_for_mode())
	arena.prop_destroyed.connect(func(pos: Vector3) -> void:
		fx.impact(pos, "heavy", 1.4)
		audio.play_sfx("heavy", pos, -4.0)
		fx.shake(0.35)
	)
	var pcfg: Dictionary = BRConfig.FIGHTERS[pick_id].duplicate()
	pcfg["id"] = pick_id
	player = FIGHTER_SCENE.new() as BRFighter
	world.add_child(player)
	player.setup(pcfg, true)
	player.position = Vector3(-2.6, 0.2, 0)
	player.rotation.y = PI / 2.0
	player.combo_changed.connect(func(c: int) -> void: hud.set_combo(c))
	player.landed_hit.connect(_on_hit)
	_spawn_enemy()
	player.opponent = enemy
	enemy.opponent = player
	hud.set_names(player.display_name, enemy.display_name)


func _spawn_enemy() -> void:
	var eid := _enemy_for_wave()
	var ecfg: Dictionary = BRConfig.ENEMIES[eid].duplicate()
	ecfg["id"] = eid
	enemy = FIGHTER_SCENE.new() as BRFighter
	world.add_child(enemy)
	enemy.setup(ecfg, false)
	enemy.position = Vector3(2.6, 0.2, 0)
	enemy.rotation.y = -PI / 2.0
	enemy.landed_hit.connect(_on_hit)
	enemy.ko.connect(_on_ko)
	var diff := 1.0 + wave * 0.18
	if mode == "training":
		ecfg["style"] = "defensive"
	enemy_ai = AI_SCRIPT.new(enemy, String(ecfg.get("style", "balanced")), diff) as BRAI
	if mode == "training":
		enemy_ai.aggression = 0.05
		enemy.max_health = 400.0
		enemy.health = 400.0


func _arena_for_mode() -> String:
	var id := "temple"
	match mode:
		"boss":
			id = "boss_arena"
		"survival":
			var ids := ["temple", "battlefield", "underground", "facility"]
			id = ids[(wave - 1) % ids.size()]
		"training":
			id = "facility"
		_:
			var order := ["temple", "battlefield", "underground", "boss_arena"]
			id = order[clampi(wins, 0, 3)]
	return id


func _enemy_for_wave() -> String:
	var eid := "grunt"
	match mode:
		"boss":
			eid = "boss"
		"training":
			eid = "guard"
		"survival":
			if wave % 5 == 0:
				eid = "boss"
			elif wave % 3 == 0:
				eid = "guard"
			else:
				eid = "berserker" if wave % 2 == 0 else "grunt"
		_:
			match wins:
				0:
					eid = "grunt"
				1:
					eid = "berserker"
				2:
					eid = "guard"
				_:
					eid = "boss"
	return eid


func _on_hit(_attacker: BRFighter, defender: BRFighter, dmg: float, blocked: bool) -> void:
	var pos := defender.global_position
	if defender.rig != null:
		defender.rig.set_flash(0.75)
		var rig := defender.rig
		var tw := rig.create_tween()
		tw.tween_method(
			func(v: float) -> void: rig.set_flash(v), 0.75, 0.0, 0.24
		)
	if blocked:
		audio.play_sfx("block", pos)
		fx.impact(pos, "clash", 0.7)
		fx.shake(0.12)
		_fov_punch = maxf(_fov_punch, 0.8)
		return
	var kind := "punch"
	if dmg > 25.0:
		kind = "special"
	elif dmg > 16.0:
		kind = "heavy"
	elif dmg > 10.0:
		kind = "kick"
	audio.play_sfx(kind, pos)
	audio.play_sfx("punch", pos, -6.0)
	fx.impact(pos, "blood", 1.0)
	if kind != "punch":
		fx.impact(pos, kind, 0.8)
	fx.shake(0.22 if kind == "punch" else 0.5)
	fx.hitstop(0.05 if kind == "punch" else 0.09)
	fx.flash(Color(0.7, 0.05, 0.05), 0.18 if kind == "special" else 0.1)
	_fov_punch = maxf(_fov_punch, 1.2 if kind == "punch" else 2.6)
	if kind == "special":
		post_fx.pulse(0.7, Color(1.0, 0.5, 0.1))
		fx.ring_wave(pos, Color(1.0, 0.6, 0.2))
		fx.ground_decal(pos, 2.4, Color(0.05, 0.02, 0.01, 0.5), 3.0)
	elif kind == "heavy":
		fx.ground_decal(pos, 1.5, Color(0.04, 0.03, 0.02, 0.42), 2.4)
	if defender.state == BRFighter.State.KO or defender.health <= 0.0:
		return
	# destructible props near impact on heavy hits
	if kind in ["heavy", "special"] and arena != null:
		arena.try_destroy_near(pos, 2.6)


func _on_ko(f: BRFighter) -> void:
	if match_over:
		return
	match_over = true
	audio.play_sfx("ko")
	audio.play_voice("ko")
	fx.slow_motion(0.35, 1.1)
	fx.shake(0.9)
	fx.flash(Color(1, 0.1, 0.05), 0.45)
	post_fx.pulse(1.0)
	post_fx.letterbox(true, 0.4)
	if f == enemy:
		hud.show_banner("K.O.!", 2.0)
		player.victory()
		wins += 1
		_end_t = 3.4
		_cinematic = "finisher"
		_cinematic_t = 0.0
		_cinematic_center = (player.global_position + enemy.global_position) * 0.5
	else:
		hud.show_banner("DEFEAT", 2.4)
		_end_t = 3.2
		_cinematic = "defeat"
		_cinematic_t = 0.0
		_cinematic_center = player.global_position
		post_fx.set_grading(0.55, 0.07, 0.55)
	BRSignals.match_event.emit("ko")


func _physics_process(delta: float) -> void:
	if screen != Screen.MATCH or player == null:
		return
	post_fx.update(delta)
	if fx != null and fx.update(delta):
		return  # hit-stop freeze
	if match_over:
		_end_t -= delta
		_update_camera(delta)
		if _end_t <= 0.0:
			_after_match()
		return
	round_time -= delta
	hud.set_timer(maxf(round_time, 0.0))
	if round_time <= 0.0:
		if player.health >= enemy.health:
			_on_ko(enemy)
		else:
			_on_ko(player)
		return
	# player input wiring
	player.move_input = touch.move_vector
	player.want_block = touch.block_held or Input.is_physical_key_pressed(KEY_SPACE)
	if enemy_ai != null:
		enemy_ai.update(delta)
	_update_camera(delta)
	# speed lines while dodging / during special lunge
	_speed_t = maxf(_speed_t - delta, 0.0)
	var speedy := _speed_t
	if player.state == BRFighter.State.DODGE:
		speedy = maxf(speedy, 0.85)
	post_fx.speed(speedy)
	# near-death muffling
	var want_low := player.health < player.max_health * 0.3
	if want_low != _low_health:
		_low_health = want_low
		audio.set_low_pass(want_low)
	hud.update_bars(
		player.health, player.max_health, player.stamina, player.special,
		enemy.health, enemy.max_health, enemy.stamina, enemy.special
	)


func _update_camera(delta: float) -> void:
	if player == null or enemy == null:
		return
	if cam != null and not cam.current:
		cam.current = true
	_fov_punch = maxf(_fov_punch - delta * 6.0, 0.0)
	cam.fov = lerpf(cam.fov, 58.0 + _fov_punch, 8.0 * delta)
	if _cinematic != "":
		_update_cinematic_camera(delta)
		return
	var mid: Vector3 = (player.global_position + enemy.global_position) * 0.5
	var axis: Vector3 = enemy.global_position - player.global_position
	axis.y = 0.0
	var dist := axis.length()
	var side := axis.cross(Vector3.UP).normalized()
	if side.length() < 0.01:
		side = Vector3.RIGHT
	var target_pos: Vector3 = mid + side * (8.2 + dist * 0.35) + Vector3.UP * 3.4
	cam_pivot.global_position = cam_pivot.global_position.lerp(target_pos, 4.2 * delta)
	cam_pivot.look_at_from_position(cam_pivot.global_position, mid, Vector3.UP)
	var want_dist := 8.6 + clampf(dist * 0.42, 0.0, 4.5)
	cam.position = cam.position.lerp(Vector3(0, 0.4, want_dist), 3.0 * delta)
	var shake_off: Vector3 = fx.camera_offset()
	cam.h_offset = shake_off.x
	cam.v_offset = shake_off.y


func _update_cinematic_camera(delta: float) -> void:
	_cinematic_t += delta
	if _cinematic == "intro":
		# Opening sweep: camera dives from a hero angle into the fight frame.
		var k := clampf(_cinematic_t / 1.8, 0.0, 1.0)
		var e := 1.0 - pow(1.0 - k, 3.0)
		var mid: Vector3 = (player.global_position + enemy.global_position) * 0.5
		var start := mid + Vector3(9.5, 8.0, 9.5)
		var end_pos := mid + Vector3(0.0, 3.4, 9.2)
		cam_pivot.global_position = start.lerp(end_pos, e)
		cam_pivot.look_at_from_position(cam_pivot.global_position,
			mid + Vector3.UP * 1.1, Vector3.UP)
		cam.position = Vector3(0, 0.6, 5.4).lerp(Vector3(0, 0.4, 9.0), e)
		cam.fov = lerpf(50.0, 58.0, e)
		if k >= 1.0:
			_cinematic = ""
		return
	# Cinematic orbit around the finishing blow / the fallen fighter.
	var ang := _cinematic_t * 0.85
	var center := _cinematic_center
	var radius := 4.6
	var height := 1.6
	var fov_target := 44.0
	if _cinematic == "defeat":
		ang = _cinematic_t * 0.35
		radius = 3.6
		height = 1.1
		fov_target = 40.0
	var target := center + Vector3(sin(ang), 0.0, cos(ang)) * radius + Vector3.UP * height
	cam_pivot.global_position = cam_pivot.global_position.lerp(target, 3.0 * delta)
	cam_pivot.look_at_from_position(cam_pivot.global_position,
		center + Vector3.UP * 1.1, Vector3.UP)
	cam.position = cam.position.lerp(Vector3(0, 0.0, 0.1), 4.0 * delta)
	cam.fov = lerpf(cam.fov, fov_target, 2.4 * delta)
	var shake_off: Vector3 = fx.camera_offset()
	cam.h_offset = shake_off.x
	cam.v_offset = shake_off.y


func _after_match() -> void:
	post_fx.letterbox(false)
	post_fx.set_grading(0.42, 0.045, 0.0)
	_cinematic = ""
	if mode == "training":
		match_over = false
		round_time = BRConfig.MAX_ROUND_TIME
		enemy.health = enemy.max_health
		enemy.state = BRFighter.State.IDLE
		player.health = player.max_health
		player.state = BRFighter.State.IDLE
		hud.show_banner("TRAINING", 1.2)
		return
	if mode == "survival" and player.state != BRFighter.State.KO:
		wave += 1
		player.health = minf(player.health + player.max_health * 0.3, player.max_health)
		_build_world()
		match_over = false
		round_time = BRConfig.MAX_ROUND_TIME
		hud.show_banner("WAVE " + str(wave), 1.5)
		audio.play_voice("fight")
		return
	if mode == "arcade" and player.state != BRFighter.State.KO and wins < 4:
		_build_world()
		match_over = false
		round_time = BRConfig.MAX_ROUND_TIME
		hud.show_banner("ROUND " + str(wins + 1), 1.5)
		audio.play_voice("fight")
		return
	_show_results(player.state != BRFighter.State.KO)


func _show_results(victory: bool) -> void:
	_clear_ui()
	screen = Screen.RESULTS
	hud.visible = false
	touch.visible = false
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui_root)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.04) if victory else Color(0.06, 0.02, 0.02)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.position = Vector2(-230, -180)
	v.size = Vector2(460, 360)
	v.add_theme_constant_override("separation", 16)
	ui_root.add_child(v)
	var t := Label.new()
	t.text = "VICTORY!" if victory else "GAME OVER"
	t.add_theme_font_size_override("font_size", 64)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1, 0.8, 0.2) if victory \
		else Color(0.85, 0.15, 0.15))
	v.add_child(t)
	var stats := Label.new()
	stats.text = "الموجات: %d  •  الضربات: %d" % [wave, wins]
	stats.add_theme_font_size_override("font_size", 22)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(stats)
	if victory:
		audio.play_voice("victory")
		audio.play_sfx("victory")
	_menu_btn(v, "إعادة القتال", func() -> void: _start_match())
	_menu_btn(v, "القائمة الرئيسية", func() -> void: _build_menu())


func _on_touch_action(action: String) -> void:
	if player == null or screen != Screen.MATCH:
		return
	if match_over:
		return
	match action:
		"punch", "kick", "heavy", "special":
			if action == "special" and player.special < BRConfig.SPECIAL_MAX * 0.99:
				BRSignals.callout.emit("SPECIAL NOT READY")
				return
			if action == "heavy" and player.stamina < 12.0:
				return
			player.want_attack = action
			if action == "heavy":
				player.stamina -= 12.0
			if action == "special":
				_speed_t = 0.75
				post_fx.pulse(0.45, Color(1.0, 0.55, 0.12))
			audio.play_sfx("whoosh", player.global_position, -8.0)
		"dodge":
			player.want_dodge = true
		_:
			pass


func _unhandled_key_input(event: InputEvent) -> void:
	# Keyboard fallback (desktop QA): WASD + UIO/JKL.
	if screen != Screen.MATCH or player == null:
		return
	var ke := event as InputEventKey
	if ke == null or not ke.pressed:
		return
	var mv := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):
		mv.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		mv.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		mv.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		mv.y += 1.0
	player.move_input = mv
	match ke.physical_keycode:
		KEY_J:
			player.want_attack = "punch"
		KEY_K:
			player.want_attack = "kick"
		KEY_L:
			player.want_attack = "heavy"
		KEY_U:
			if player.special >= BRConfig.SPECIAL_MAX * 0.99:
				player.want_attack = "special"
		KEY_I:
			player.want_dodge = true
		_:
			pass


func _set_quality(q: String) -> void:
	quality = q
	_apply_quality(q)
	audio.play_sfx("click")
	BRSignals.callout.emit("QUALITY: " + q.to_upper())


func _apply_quality(q: String) -> void:
	var cfg: Dictionary = BRConfig.QUALITY.get(q, BRConfig.QUALITY["high"])
	var msaa_map := {
		0: Viewport.MSAA_DISABLED, 1: Viewport.MSAA_2X,
		2: Viewport.MSAA_4X, 3: Viewport.MSAA_8X,
	}
	get_viewport().msaa_3d = msaa_map.get(cfg["msaa"], Viewport.MSAA_2X)
	get_viewport().scaling_3d_scale = cfg["render_scale"]
	for node in get_tree().get_nodes_in_group("directional_lights"):
		(node as Light3D).shadow_enabled = cfg["shadows"]
	if post_fx != null:
		post_fx.set_grading(
			cfg.get("vignette", 0.42), cfg.get("grain", 0.045), 0.0
		)
	if arena != null and arena.environment != null:
		var env := arena.environment
		env.glow_enabled = cfg["glow"]
		env.ssao_enabled = cfg.get("ssao", false)
		# Volumetric fog needs a RenderingDevice (not GL compatibility).
		env.volumetric_fog_enabled = (
			cfg.get("volumetric", false)
			and RenderingServer.get_rendering_device() != null
		)


func _process(delta: float) -> void:
	if screen == Screen.MENU and cam_pivot != null and is_instance_valid(player):
		# attract mode: slow cinematic orbit around the showcased fighter
		var center: Vector3 = player.global_position + Vector3.UP * 1.2
		var t := Time.get_ticks_msec() / 1000.0
		var ang := t * 0.16
		var target := center + Vector3(sin(ang), 0.0, cos(ang)) * 6.4 + Vector3.UP * 1.4
		cam_pivot.global_position = cam_pivot.global_position.lerp(target, delta * 1.2)
		cam_pivot.look_at_from_position(cam_pivot.global_position, center, Vector3.UP)


func _clear_ui() -> void:
	if ui_layer != null and is_instance_valid(ui_layer):
		ui_layer.queue_free()
	ui_layer = null
	ui_root = null
