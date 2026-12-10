extends SceneTree

const PLAYER_SCENE := "res://scenes/player/player.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load(PLAYER_SCENE) as PackedScene
	assert(packed != null, "Player scene must load")
	var player := packed.instantiate() as CharacterBody2D
	assert(player != null, "Player root must be CharacterBody2D")
	root.add_child(player)

	for action_name in ["move_left", "move_right", "jump", "dodge", "attack"]:
		assert(InputMap.has_action(action_name), "Missing input action: " + action_name)

	player.update_state(true, 0.0, 0.0)
	assert(player.current_state == player.PlayerState.IDLE, "Grounded neutral state must be IDLE")
	player.update_state(true, 1.0, 0.0)
	assert(player.current_state == player.PlayerState.RUN, "Grounded movement must be RUN")
	player.update_state(false, 0.0, -20.0)
	assert(player.current_state == player.PlayerState.JUMP, "Upward airborne state must be JUMP")
	player.update_state(false, 0.0, 20.0)
	assert(player.current_state == player.PlayerState.FALL, "Downward airborne state must be FALL")

	var dodge_count := [0]
	player.dodge_requested.connect(func() -> void: dodge_count[0] += 1)
	player.request_dodge()
	assert(dodge_count[0] == 1, "Dodge intent signal must be emitted exactly once")

	var attacks: Array[StringName] = []
	player.attack_requested.connect(func(kind: StringName) -> void: attacks.append(kind))
	assert(player.classify_attack(0.1) == &"quick", "Short press must classify as quick attack")
	assert(player.classify_attack(player.heavy_attack_hold_seconds) == &"heavy", "Hold threshold must classify as heavy attack")
	assert(player.request_attack(0.1) == &"quick", "Quick attack request must return its action type")
	assert(player.request_attack(player.heavy_attack_hold_seconds) == &"heavy", "Heavy attack request must return its action type")
	assert(attacks == [&"quick", &"heavy"], "Attack requests must emit their classified action")

	## Simulate a normal touch release.
	player.update_attack_input(true, true, false, 1000)
	assert(player._attack_started_at_msec == 1000, "Press must begin attack tracking")
	player.update_attack_input(false, false, true, 1200)
	assert(player._attack_started_at_msec == -1, "Release must always clear attack tracking")
	assert(attacks.size() == 3 and attacks[2] == &"quick", "Release must emit exactly one quick attack")

	## Simulate a lost just-released edge: the held-state fallback must still clear.
	player.update_attack_input(true, true, false, 2000)
	player.update_attack_input(false, false, false, 2500)
	assert(player._attack_started_at_msec == -1, "A released action without an edge must not remain stuck")
	assert(attacks.size() == 4 and attacks[3] == &"heavy", "Fallback release must classify held duration")

	var controls := load("res://scenes/ui/player_touch_controls.tscn") as PackedScene
	assert(controls != null, "Touch controls scene must load")
	var controls_instance := controls.instantiate()
	assert(controls_instance is Control, "Touch controls root must be Control")
	controls_instance.free()
	player.queue_free()
	print("PLAYER_FOUNDATION_TESTS_PASSED")
	quit(0)
