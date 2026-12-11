extends Node
class_name CombatController
## Player-local attack lifecycle. This controller does not resolve hits or damage.
signal phase_changed(phase: int)
signal attack_started(attack_id: StringName)
signal attack_phase_entered(attack_id: StringName, phase: int)
signal attack_finished(attack_id: StringName)
enum CombatPhase { IDLE, STARTUP, ACTIVE, RECOVERY }
const QUICK_ATTACK: AttackDefinition = preload("res://data/attacks/player_quick_attack.tres")
const HEAVY_ATTACK: AttackDefinition = preload("res://data/attacks/player_heavy_attack.tres")
var current_phase: CombatPhase = CombatPhase.IDLE
var _current_attack: AttackDefinition
var _phase_elapsed: float = 0.0
func _process(delta: float) -> void:
	advance(delta)
func begin_attack(attack_kind: StringName) -> bool:
	if current_phase != CombatPhase.IDLE:
		return false
	var definition: AttackDefinition
	match attack_kind:
		&"quick":
			definition = QUICK_ATTACK
		&"heavy":
			definition = HEAVY_ATTACK
		_:
			return false
	if definition == null or not definition.is_valid_definition():
		return false
	_current_attack = definition
	_phase_elapsed = 0.0
	attack_started.emit(_current_attack.attack_id)
	_enter_phase(CombatPhase.STARTUP)
	return true
func advance(delta: float) -> void:
	if delta <= 0.0 or current_phase == CombatPhase.IDLE:
		return
	var remaining := delta
	while remaining > 0.0 and current_phase != CombatPhase.IDLE:
		var phase_remaining := maxf(_phase_duration() - _phase_elapsed, 0.0)
		if remaining < phase_remaining:
			_phase_elapsed += remaining
			return
		remaining -= phase_remaining
		_phase_elapsed = 0.0
		match current_phase:
			CombatPhase.STARTUP:
				_enter_phase(CombatPhase.ACTIVE)
			CombatPhase.ACTIVE:
				_enter_phase(CombatPhase.RECOVERY)
			CombatPhase.RECOVERY:
				_finish_attack()
func _phase_duration() -> float:
	if _current_attack == null:
		return 0.0
	match current_phase:
		CombatPhase.STARTUP:
			return _current_attack.startup_duration
		CombatPhase.ACTIVE:
			return _current_attack.active_duration
		CombatPhase.RECOVERY:
			return _current_attack.recovery_duration
	return 0.0
func _enter_phase(next_phase: CombatPhase) -> void:
	current_phase = next_phase
	phase_changed.emit(current_phase)
	if _current_attack != null:
		attack_phase_entered.emit(_current_attack.attack_id, current_phase)
func _finish_attack() -> void:
	var finished_id := _current_attack.attack_id if _current_attack != null else &""
	_current_attack = null
	current_phase = CombatPhase.IDLE
	phase_changed.emit(current_phase)
	attack_finished.emit(finished_id)
func get_phase_name() -> String:
	return CombatPhase.keys()[current_phase].to_lower()
