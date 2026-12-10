extends CharacterBody2D
## Player locomotion and action-input foundation. Combat resolution is not included.

signal state_changed(previous_state: int, current_state: int)
signal dodge_requested
signal attack_requested(attack_kind: StringName)

enum PlayerState {
	IDLE,
	RUN,
	JUMP,
	FALL,
}

@export var move_speed: float = 260.0
@export var gravity: float = 1400.0
@export var jump_velocity: float = -520.0
## Input-classification threshold only; this is not an attack balance or animation duration.
@export_range(0.1, 1.0, 0.05) var heavy_attack_hold_seconds: float = 0.35

var current_state: PlayerState = PlayerState.IDLE
var _attack_started_at_msec: int = -1


func _physics_process(delta: float) -> void:
	var move_axis := Input.get_axis("move_left", "move_right")
	var jump_pressed := Input.is_action_just_pressed("jump")
	update_motion(move_axis, jump_pressed, delta)
	if Input.is_action_just_pressed("dodge"):
		request_dodge()
	if Input.is_action_just_pressed("attack"):
		_attack_started_at_msec = Time.get_ticks_msec()
	if Input.is_action_just_released("attack") and _attack_started_at_msec >= 0:
		var held_seconds := float(Time.get_ticks_msec() - _attack_started_at_msec) / 1000.0
		_attack_started_at_msec = -1
		request_attack(held_seconds)


func update_motion(move_axis: float, jump_pressed: bool, delta: float) -> void:
	var axis := clampf(move_axis, -1.0, 1.0)
	velocity.x = axis * move_speed

	if jump_pressed and is_on_floor():
		velocity.y = jump_velocity
	elif not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
	update_state(is_on_floor(), axis, velocity.y)


func update_state(grounded: bool, horizontal_axis: float, vertical_speed: float) -> void:
	var next_state: PlayerState
	if not grounded:
		next_state = PlayerState.JUMP if vertical_speed < 0.0 else PlayerState.FALL
	elif absf(horizontal_axis) > 0.01:
		next_state = PlayerState.RUN
	else:
		next_state = PlayerState.IDLE

	if next_state == current_state:
		return
	var previous_state := current_state
	current_state = next_state
	state_changed.emit(previous_state, current_state)


func request_dodge() -> void:
	## Announces intent only; dodge movement and combat effects remain deferred.
	dodge_requested.emit()


func classify_attack(held_seconds: float) -> StringName:
	return &"heavy" if held_seconds >= heavy_attack_hold_seconds else &"quick"


func request_attack(held_seconds: float) -> StringName:
	var attack_kind := classify_attack(maxf(held_seconds, 0.0))
	attack_requested.emit(attack_kind)
	return attack_kind


func get_state_name() -> String:
	return PlayerState.keys()[current_state]
