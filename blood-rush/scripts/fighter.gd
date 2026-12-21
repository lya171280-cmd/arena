# Fighter controller: movement, combos, block, dodge, counters, specials,
# weapons, stamina/special meters, hit reactions and KO.
class_name BRFighter
extends CharacterBody3D

signal health_changed(v: float, max_v: float)
signal stamina_changed(v: float, max_v: float)
signal special_changed(v: float, max_v: float)
signal combo_changed(count: int)
signal ko(fighter: BRFighter)
signal landed_hit(attacker: BRFighter, defender: BRFighter, dmg: float, blocked: bool)

enum State { IDLE, MOVE, ATTACK, BLOCK, DODGE, HITSTUN, KO, WIN, TAUNT }

const GRAVITY := 22.0
const BASE_SPEED := 4.6
const TURN_SPEED := 12.0
const ATTACK_REACH := 2.1

var id := "fighter"
var display_name := "FIGHTER"
var is_player := false
var is_boss := false
var opponent: BRFighter
var rig: BRAnimRig

var max_health := 100.0
var health := 100.0
var power := 1.0
var speed_mult := 1.0
var reach_mult := 1.0
var stamina := BRConfig.STAMINA_MAX
var special := 0.0
var state := State.IDLE
var weapon_path := ""
var weapon_bonus := 1.0

# input intents (written by player controls or AI each physics frame)
var move_input := Vector2.ZERO
var want_block := false
var want_attack := ""  # "", "punch", "kick", "heavy", "special"
var want_dodge := false

var combo_count := 0
var _combo_timer := 0.0
var _attack_t := 0.0
var _attack_dur := 0.0
var _attack_kind := ""
var _attack_hit := false
var _dodge_t := 0.0
var _hitstun_t := 0.0
var _invuln := 0.0
var _counter_window := 0.0
var _regen_delay := 0.0
var _proc_cooldown := 0.0


func setup(cfg: Dictionary, player: bool) -> void:
	is_player = player
	id = cfg.get("id", "fighter")
	display_name = cfg.get("name", "FIGHTER")
	max_health = cfg.get("health", 100.0)
	health = max_health
	power = cfg.get("power", 1.0)
	speed_mult = cfg.get("speed", 1.0)
	reach_mult = cfg.get("reach", 1.0)
	is_boss = cfg.get("boss", false)
	weapon_path = _weapon_model(cfg.get("weapon", ""))
	rig = BRAnimRig.new()
	add_child(rig)
	rig.build(cfg.get("model", ""), cfg.get("tint", Color.WHITE), cfg.get("scale", 1.0))
	if weapon_path != "":
		var wlen := 1.3
		match String(cfg.get("weapon", "")):
			"knife":
				wlen = 0.55
			"axe":
				wlen = 1.05
			"longsword":
				wlen = 1.35
		rig.attach_weapon(weapon_path, wlen)
		weapon_bonus = 1.35 if cfg.get("weapon", "") != "" else 1.0
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.75
	col.shape = capsule
	col.position = Vector3(0, 0.9, 0)
	add_child(col)
	_emit_all()


func _weapon_model(w: String) -> String:
	match w:
		"axe":
			return "res://assets/weapons/viking_axe.glb"
		"knife":
			return "res://assets/weapons/knife.glb"
		"longsword":
			return "res://assets/weapons/longsword.fbx"
		_:
			return ""


func _emit_all() -> void:
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, BRConfig.STAMINA_MAX)
	special_changed.emit(special, BRConfig.SPECIAL_MAX)
	combo_changed.emit(combo_count)


func _physics_process(delta: float) -> void:
	_invuln = maxf(_invuln - delta, 0.0)
	_counter_window = maxf(_counter_window - delta, 0.0)
	_regen_delay = maxf(_regen_delay - delta, 0.0)
	_combo_timer = maxf(_combo_timer - delta, 0.0)
	if _combo_timer <= 0.0 and combo_count > 0:
		combo_count = 0
		combo_changed.emit(0)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	match state:
		State.KO:
			velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		State.HITSTUN:
			_tick_hitstun(delta)
		State.ATTACK:
			_tick_attack(delta)
		State.DODGE:
			_tick_dodge(delta)
		State.BLOCK:
			_tick_block(delta)
		_:
			_tick_free(delta)
	move_and_slide()
	if state != State.KO and state != State.ATTACK and state != State.DODGE:
		_face_opponent(delta)
	if _regen_delay <= 0.0 and state != State.KO:
		stamina = minf(stamina + 16.0 * delta, BRConfig.STAMINA_MAX)
		stamina_changed.emit(stamina, BRConfig.STAMINA_MAX)


func _tick_free(delta: float) -> void:
	if want_attack != "" and state != State.KO:
		_start_attack(want_attack)
		want_attack = ""
		return
	if want_dodge and stamina >= 18.0:
		want_dodge = false
		_start_dodge()
		return
	if want_block:
		state = State.BLOCK
		rig.play("block")
		return
	var dir := _world_dir()
	var spd := BASE_SPEED * speed_mult
	if dir.length() > 0.1:
		state = State.MOVE
		velocity.x = move_toward(velocity.x, dir.x * spd, 30.0 * delta)
		velocity.z = move_toward(velocity.z, dir.z * spd, 30.0 * delta)
		var running := speed_mult > 1.05 and dir.length() > 0.85
		_proc_loop("run" if running else "walk")
	else:
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
		_proc_loop("idle")
	want_attack = ""
	want_dodge = false


func _world_dir() -> Vector3:
	# Camera-relative movement on the arena plane.
	var cam := get_viewport().get_camera_3d()
	var fwd := Vector3.FORWARD
	var right := Vector3.RIGHT
	if cam != null:
		fwd = -cam.global_transform.basis.z
		right = cam.global_transform.basis.x
		fwd.y = 0.0
		right.y = 0.0
		fwd = fwd.normalized()
		right = right.normalized()
	return (right * move_input.x + fwd * -move_input.y).normalized() * move_input.length()


func _proc_loop(action: String) -> void:
	_proc_cooldown -= get_physics_process_delta_time()
	if rig != null and _proc_cooldown <= 0.0:
		rig.play(action)
		_proc_cooldown = 0.22


func _face_opponent(delta: float) -> void:
	if opponent == null:
		return
	var to_opp := opponent.global_position - global_position
	to_opp.y = 0.0
	if to_opp.length() < 0.05:
		return
	var target_yaw := atan2(to_opp.x, to_opp.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, TURN_SPEED * delta)


func _start_attack(kind: String) -> void:
	state = State.ATTACK
	_attack_kind = kind
	_attack_hit = false
	_counter_window = 0.18
	match kind:
		"punch":
			_attack_dur = 0.30 / maxf(power, 0.5)
			rig.play("punch" if combo_count % 2 == 0 else "punch2")
		"kick":
			_attack_dur = 0.46
			rig.play("kick")
		"heavy":
			_attack_dur = 0.62
			rig.play("heavy")
		"special":
			_attack_dur = 0.85
			rig.play("special")
			special = 0.0
			special_changed.emit(special, BRConfig.SPECIAL_MAX)
		_:
			_attack_dur = 0.35
	_attack_t = 0.0
	# Lunge velocity toward opponent
	if opponent != null:
		var to_opp := opponent.global_position - global_position
		to_opp.y = 0.0
		to_opp = to_opp.normalized()
		var lunge := 3.2 if kind != "heavy" else 2.2
		velocity.x = to_opp.x * lunge
		velocity.z = to_opp.z * lunge


func _tick_attack(delta: float) -> void:
	_attack_t += delta
	velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
	var k := _attack_t / maxf(_attack_dur, 0.01)
	# Active hit window
	if not _attack_hit and k > 0.25 and k < 0.72:
		_try_hit()
	if _attack_t >= _attack_dur:
		state = State.IDLE
		rig.play("idle")


func _try_hit() -> void:
	if opponent == null or opponent.state == State.KO:
		return
	var to_opp := opponent.global_position - global_position
	to_opp.y = 0.0
	var dist := to_opp.length()
	var reach := ATTACK_REACH * reach_mult * (1.35 if weapon_path != "" else 1.0)
	if _attack_kind == "special":
		reach *= 1.5
	if dist > reach:
		return
	var facing := -global_transform.basis.z
	facing.y = 0.0
	facing = facing.normalized()
	var dir := to_opp.normalized()
	if facing.dot(dir) < 0.25 and _attack_kind != "special":
		return
	_attack_hit = true
	var dmg := 8.0 * power * weapon_bonus
	var blocked := false
	match _attack_kind:
		"punch":
			dmg = 9.0 * power * weapon_bonus
		"kick":
			dmg = 13.0 * power * weapon_bonus
		"heavy":
			dmg = 20.0 * power * weapon_bonus
		"special":
			dmg = 34.0 * power * weapon_bonus
	# Counter bonus: opponent is inside their own startup
	if opponent._counter_window > 0.0:
		dmg *= 1.5
		if is_player:
			BRSignals.callout.emit("COUNTER!")
	blocked = opponent.receive_hit(dmg, self, _attack_kind == "heavy")
	if not blocked:
		combo_count += 1
		_combo_timer = 1.6
		combo_changed.emit(combo_count)
	special = minf(special + dmg * 0.9, BRConfig.SPECIAL_MAX)
	special_changed.emit(special, BRConfig.SPECIAL_MAX)
	landed_hit.emit(self, opponent, dmg, blocked)


func receive_hit(dmg: float, _attacker: BRFighter, guard_break: bool) -> bool:
	if state == State.KO or _invuln > 0.0:
		return false
	var blocked := false
	if state == State.BLOCK and not guard_break and stamina > 6.0:
		blocked = true
		dmg *= 0.18
		stamina = maxf(stamina - 22.0 * dmg / 9.0, 0.0)
		stamina_changed.emit(stamina, BRConfig.STAMINA_MAX)
		if stamina <= 0.0:
			state = State.HITSTUN
			_hitstun_t = 0.9
			rig.play("hit")
		BRSignals.callout.emit("BLOCK!")
	else:
		state = State.HITSTUN
		_hitstun_t = 0.42 + dmg * 0.006
		rig.play("hit")
	health = maxf(health - dmg, 0.0)
	_regen_delay = 2.2
	health_changed.emit(health, max_health)
	special = minf(special + dmg * 0.55, BRConfig.SPECIAL_MAX)
	special_changed.emit(special, BRConfig.SPECIAL_MAX)
	if health <= 0.0:
		_die()
	return blocked


func _tick_hitstun(delta: float) -> void:
	_hitstun_t -= delta
	velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
	if _hitstun_t <= 0.0:
		state = State.IDLE
		rig.play("idle")


func _start_dodge() -> void:
	state = State.DODGE
	_dodge_t = 0.42
	_invuln = 0.38
	stamina -= 18.0
	stamina_changed.emit(stamina, BRConfig.STAMINA_MAX)
	rig.play("dodge")
	var side := 1.0
	if opponent != null:
		var rel := global_position - opponent.global_position
		side = signf(rel.cross(Vector3.UP).y) if rel.length() > 0.1 else 1.0
	var perp := -global_transform.basis.z.cross(Vector3.UP) * side
	velocity.x = perp.x * 8.5
	velocity.z = perp.z * 8.5


func _tick_dodge(delta: float) -> void:
	_dodge_t -= delta
	velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
	if _dodge_t <= 0.0:
		state = State.IDLE
		rig.play("idle")


func _tick_block(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
	stamina = maxf(stamina - 8.0 * delta, 0.0)
	stamina_changed.emit(stamina, BRConfig.STAMINA_MAX)
	if stamina <= 0.0 or not want_block:
		state = State.IDLE
		rig.play("idle")


func _die() -> void:
	state = State.KO
	rig.play("ko")
	ko.emit(self)


func victory() -> void:
	state = State.WIN
	rig.play("win")


func taunt() -> void:
	rig.play("taunt")
