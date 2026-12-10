extends CharacterBody2D
## Player locomotion and prototype backstep dodge. Combat effects are separate.

signal state_changed(previous_state: int, current_state: int)
signal dodge_requested
signal dodge_finished

enum PlayerState {
	IDLE,
	RUN,
	JUMP,
	FALL,
	DODGE,
}

@export var move_speed: float = 260.0
@export var gravity: float = 1400.0
@export var jump_velocity: float = -520.0
## Prototype defaults for device testing; final combat balance is deferred.
@export_range(0.05, 1.0, 0.01) var dodge_duration: float = 0.18
@export_range(100.0, 1600.0, 10.0) var dodge_speed: float = 720.0

var current_state: PlayerState = PlayerState.IDLE
var is_dodging: bool = false
var _facing_direction: float = 1.0
var _dodge_direction: float = -1.0
var _dodge_time_remaining: float = 0.0


func _physics_process(delta: float) -> void:
	var move_axis := Input.get_axis("move_left", "move_right")
	var jump_pressed := Input.is_action_just_pressed("jump")
	if Input.is_action_just_pressed("dodge"):
		request_dodge()
	update_motion(move_axis, jump_pressed, delta)


func update_motion(move_axis: float, jump_pressed: bool, delta: float) -> void:
	var axis := clampf(move_axis, -1.0, 1.0)
	if absf(axis) > 0.01:
		set_facing_direction(axis)

	if is_dodging:
		advance_dodge(delta)
	if is_dodging:
		velocity.x = _dodge_direction * dodge_speed
	else:
		velocity.x = axis * move_speed

	if jump_pressed and is_on_floor() and not is_dodging:
		velocity.y = jump_velocity
	elif not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
	update_state(is_on_floor(), axis, velocity.y)


func update_state(grounded: bool, horizontal_axis: float, vertical_speed: float) -> void:
	var next_state: PlayerState
	if is_dodging:
		next_state = PlayerState.DODGE
	elif not grounded:
		next_state = PlayerState.JUMP if vertical_speed < 0.0 else PlayerState.FALL
	elif absf(horizontal_axis) > 0.01:
		next_state = PlayerState.RUN
	else:
		next_state = PlayerState.IDLE
	_set_state(next_state)


func set_facing_direction(direction: float) -> void:
	if absf(direction) > 0.01:
		_facing_direction = signf(direction)


func start_dodge() -> bool:
	if is_dodging:
		return false
	is_dodging = true
	_dodge_time_remaining = dodge_duration
	_dodge_direction = -_facing_direction
	velocity.x = _dodge_direction * dodge_speed
	_set_state(PlayerState.DODGE)
	return true


func request_dodge() -> bool:
	if not start_dodge():
		return false
	dodge_requested.emit()
	return true


func advance_dodge(delta: float) -> void:
	if not is_dodging:
		return
	_dodge_time_remaining = maxf(0.0, _dodge_time_remaining - maxf(0.0, delta))
	if _dodge_time_remaining <= 0.0:
		is_dodging = false
		velocity.x = 0.0
		dodge_finished.emit()
		update_state(is_on_floor(), 0.0, velocity.y)


func get_dodge_direction() -> float:
	return _dodge_direction


func get_dodge_time_remaining() -> float:
	return _dodge_time_remaining


func _set_state(next_state: PlayerState) -> void:
	if next_state == current_state:
		return
	var previous_state := current_state
	current_state = next_state
	state_changed.emit(previous_state, current_state)


func get_state_name() -> String:
	return PlayerState.keys()[current_state]
