extends CharacterBody2D
## Minimal player movement foundation. Combat and dodge mechanics are intentionally out of scope.

signal state_changed(previous_state: int, current_state: int)
signal dodge_requested

enum PlayerState {
	IDLE,
	RUN,
	JUMP,
	FALL,
}

@export var move_speed: float = 260.0
@export var gravity: float = 1400.0
@export var jump_velocity: float = -520.0

var current_state: PlayerState = PlayerState.IDLE


func _physics_process(delta: float) -> void:
	var move_axis := Input.get_axis("move_left", "move_right")
	var jump_pressed := Input.is_action_just_pressed("jump")
	update_motion(move_axis, jump_pressed, delta)
	if Input.is_action_just_pressed("dodge"):
		request_dodge()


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
	## Announces intent only; dodge movement, invulnerability and combat effects are deferred.
	dodge_requested.emit()


func get_state_name() -> String:
	return PlayerState.keys()[current_state]
