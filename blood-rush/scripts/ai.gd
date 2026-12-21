# Enemy AI: style-driven state machine with reaction time, spacing,
# combos, blocking, dodging and special usage. Difficulty scales by wave.
class_name BRAI
extends RefCounted

enum AIState { NEUTRAL, APPROACH, ATTACK, RETREAT, BLOCK, DODGE, THINK }

var fighter: BRFighter
var style := "balanced"
var aggression := 0.5
var reaction := 0.32
var block_chance := 0.25
var dodge_chance := 0.18
var special_threshold := 0.7
var _think_t := 0.0
var _state := AIState.THINK
var _state_t := 0.0
var _rng := RandomNumberGenerator.new()
var _attack_cd := 0.0
var _attack_kind := "punch"


func _init(f: BRFighter, style_id: String, difficulty := 1.0) -> void:
	fighter = f
	style = style_id
	_rng.randomize()
	match style:
		"rushdown":
			aggression = 0.85
			reaction = 0.24
			block_chance = 0.12
			dodge_chance = 0.3
		"defensive":
			aggression = 0.35
			reaction = 0.3
			block_chance = 0.55
			dodge_chance = 0.22
		"counter":
			aggression = 0.5
			reaction = 0.2
			block_chance = 0.4
			dodge_chance = 0.45
		"grappler":
			aggression = 0.6
			reaction = 0.36
			block_chance = 0.35
			dodge_chance = 0.1
		"boss":
			aggression = 0.72
			reaction = 0.16
			block_chance = 0.45
			dodge_chance = 0.3
			special_threshold = 0.45
		_:
			aggression = 0.55
	# difficulty scaling (wave/mode)
	aggression = clampf(aggression * (0.75 + 0.25 * difficulty), 0.1, 1.0)
	reaction = maxf(reaction / (0.8 + 0.2 * difficulty), 0.1)
	block_chance = clampf(block_chance * difficulty, 0.05, 0.9)
	dodge_chance = clampf(dodge_chance * difficulty, 0.05, 0.8)


func update(delta: float) -> void:
	if fighter == null or fighter.opponent == null:
		return
	if fighter.state == BRFighter.State.KO or fighter.state == BRFighter.State.HITSTUN:
		return
	_attack_cd = maxf(_attack_cd - delta, 0.0)
	_state_t -= delta
	_think_t -= delta
	var opp: BRFighter = fighter.opponent
	var to_opp: Vector3 = opp.global_position - fighter.global_position
	var dist: float = to_opp.length()
	# Defensive reactions to incoming attacks
	if _state == AIState.THINK or _state == AIState.NEUTRAL:
		if opp.state == BRFighter.State.ATTACK and dist < 3.2:
			var roll := _rng.randf()
			if roll < block_chance and _state_t <= 0.0:
				_state = AIState.BLOCK
				_state_t = 0.55
			elif roll < block_chance + dodge_chance and _state_t <= 0.0:
				_state = AIState.DODGE
				_state_t = 0.45
	if _state_t > 0.0 and (_state == AIState.BLOCK or _state == AIState.DODGE):
		_execute_current(dist)
		return
	if _think_t > 0.0:
		_execute_current(dist)
		return
	_decide(dist)
	_think_t = reaction + _rng.randf_range(0.05, 0.3)
	_execute_current(dist)


func _decide(dist: float) -> void:
	var opp: BRFighter = fighter.opponent
	var roll := _rng.randf()
	if dist > 4.2:
		_state = AIState.APPROACH if roll < 0.85 else AIState.THINK
		_state_t = 0.4
	elif dist > 2.0:
		if roll < aggression:
			_state = AIState.APPROACH
		elif roll < 0.8:
			_state = AIState.NEUTRAL
		else:
			_state = AIState.RETREAT
		_state_t = 0.35
	else:
		# inside striking range
		if fighter.special >= BRConfig.SPECIAL_MAX * special_threshold and roll < 0.5:
			_state = AIState.ATTACK
			_attack_kind = "special"
		elif roll < aggression * 0.75:
			_state = AIState.ATTACK
			var r2 := _rng.randf()
			if r2 < 0.45:
				_attack_kind = "punch"
			elif r2 < 0.75:
				_attack_kind = "kick"
			else:
				_attack_kind = "heavy"
		elif roll < aggression * 0.75 + 0.15:
			_state = AIState.BLOCK
			_state_t = 0.5
		elif roll < aggression * 0.75 + 0.28:
			_state = AIState.DODGE
			_state_t = 0.4
		else:
			_state = AIState.RETREAT
			_state_t = 0.3
	if opp.state == BRFighter.State.KO:
		_state = AIState.NEUTRAL


func _execute_current(dist: float) -> void:
	var opp: BRFighter = fighter.opponent
	var dir: Vector3 = (opp.global_position - fighter.global_position)
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
	match _state:
		AIState.APPROACH:
			fighter.move_input = Vector2(dir.x, dir.z) * 0.9
			fighter.want_block = false
		AIState.RETREAT:
			fighter.move_input = Vector2(-dir.x, -dir.z) * 0.7
			fighter.want_block = false
		AIState.NEUTRAL:
			var strafe := Vector3(-dir.z, 0.0, dir.x) * _rng.randf_range(-0.6, 0.6)
			fighter.move_input = Vector2(strafe.x, strafe.z)
			fighter.want_block = false
		AIState.ATTACK:
			fighter.move_input = Vector2.ZERO
			fighter.want_block = false
			if _attack_cd <= 0.0 and dist < 3.0:
				fighter.want_attack = _attack_kind
				_attack_cd = 0.55 + _rng.randf_range(0.1, 0.5)
				_state = AIState.THINK
				_state_t = 0.2
		AIState.BLOCK:
			fighter.move_input = Vector2.ZERO
			fighter.want_block = true
		AIState.DODGE:
			fighter.want_block = false
			fighter.want_dodge = true
			_state = AIState.THINK
		_:
			fighter.move_input = Vector2.ZERO
			fighter.want_block = false
