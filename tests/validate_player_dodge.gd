extends SceneTree

const PLAYER_SCENE := "res://scenes/player/player.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load(PLAYER_SCENE) as PackedScene
	assert(packed != null, "Player scene must load for dodge tests")
	var player := packed.instantiate()
	assert(player is CharacterBody2D, "Player must remain a CharacterBody2D")
	root.add_child(player)
	await process_frame

	var started_count := [0]
	var finished_count := [0]
	player.dodge_requested.connect(func() -> void: started_count[0] += 1)
	player.dodge_finished.connect(func() -> void: finished_count[0] += 1)

	player.set_facing_direction(1.0)
	assert(player.request_dodge(), "A fresh dodge request must start")
	assert(player.is_dodging, "Player must enter the dodge state")
	assert(player.current_state == player.PlayerState.DODGE, "Dodge must be represented in the player state machine")
	assert(is_equal_approx(player.get_dodge_direction(), -1.0), "Dodge must backstep opposite the facing direction")
	assert(started_count[0] == 1, "Dodge start signal must emit exactly once")
	assert(not player.request_dodge(), "A second dodge must not interrupt an active dodge")
	assert(started_count[0] == 1, "Rejected dodge must not emit a start signal")

	player.advance_dodge(player.dodge_duration * 0.5)
	assert(player.is_dodging, "Dodge must remain active before its duration expires")
	player.advance_dodge(player.dodge_duration)
	assert(not player.is_dodging, "Dodge must finish after its duration expires")
	assert(finished_count[0] == 1, "Dodge finish signal must emit exactly once")

	player.set_facing_direction(-1.0)
	assert(player.request_dodge(), "A new dodge must be available after the previous one finishes")
	assert(is_equal_approx(player.get_dodge_direction(), 1.0), "Facing left must produce a rightward backstep")
	player.advance_dodge(player.dodge_duration * 2.0)
	assert(not player.is_dodging, "A large time step must safely finish the dodge")
	assert(finished_count[0] == 2, "Second dodge must finish exactly once")

	print("PLAYER_DODGE_TESTS_PASSED")
	quit(0)
