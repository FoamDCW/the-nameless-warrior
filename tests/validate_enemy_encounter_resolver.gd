extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _enemy(enemy_id: String, hp: int, behavior: String = "fast_attacker", is_boss: bool = false) -> Dictionary:
	return {
		"id": enemy_id,
		"max_hp": hp,
		"behavior": behavior,
		"attack_tell": "tell_" + enemy_id,
		"attack_intent": "intent_" + enemy_id,
		"is_boss": is_boss,
	}


func _run() -> void:
	var invalid_empty := EnemyEncounterResolver.create_encounter([])
	assert(not invalid_empty.ok, "An encounter requires at least one enemy")

	var invalid_behavior := EnemyEncounterResolver.create_encounter([
		_enemy("invalid", 100, "unknown_behavior")
	])
	assert(not invalid_behavior.ok, "Unknown behavior identifiers must be rejected")

	var invalid_resistance := _enemy("resistant", 100)
	invalid_resistance["physical_resistance"] = 1.1
	assert(not EnemyEncounterResolver.create_encounter([invalid_resistance]).ok, "Resistance must stay within 0..1")

	var duplicate := EnemyEncounterResolver.create_encounter([
		_enemy("same", 100),
		_enemy("same", 120, "heavy_attacker"),
	])
	assert(not duplicate.ok, "Enemy IDs must be unique within an encounter")

	var definitions := [
		_enemy("scout", 100, "fast_attacker"),
		_enemy("guardian", 200, "high_defense"),
		_enemy("ancient_boss", 300, "feint_attacker", true),
	]
	var created := EnemyEncounterResolver.create_encounter(definitions)
	assert(created.ok, "Valid encounter definitions should initialize")
	var state: Dictionary = created.state
	assert(EnemyEncounterResolver.get_active_enemy(state).id == "scout", "The first enemy starts active")
	assert(EnemyEncounterResolver.can_enemy_retaliate(state), "A living active enemy can retaliate outside a cascade")

	var started := EnemyEncounterResolver.begin_cascade(state)
	assert(started.ok, "A cascade can begin")
	state = started.state
	assert(not EnemyEncounterResolver.can_enemy_retaliate(state), "An enemy does not retaliate during cascade resolution")

	var hit := EnemyEncounterResolver.apply_cascade_damage(state, 150)
	assert(hit.ok and hit.enemy_defeated, "Damage can defeat the active enemy")
	assert(hit.damage_applied == 100, "Damage is capped at the active enemy's remaining HP")
	state = hit.state
	assert(not EnemyEncounterResolver.can_enemy_retaliate(state), "A defeated enemy cannot retaliate")
	assert(EnemyEncounterResolver.get_active_enemy(state).id == "scout", "The next enemy must not enter mid-cascade")

	var finished := EnemyEncounterResolver.finish_cascade(state)
	assert(finished.ok and finished.enemy_advanced, "The next enemy enters only after the cascade finishes")
	state = finished.state
	assert(finished.active_enemy.id == "guardian", "The second enemy becomes active after cascade completion")

	started = EnemyEncounterResolver.begin_cascade(state)
	state = started.state
	hit = EnemyEncounterResolver.apply_cascade_damage(state, 50)
	assert(not hit.enemy_defeated, "A surviving enemy remains active")
	assert(hit.damage_applied == 50, "Damage is applied to the current enemy")
	state = hit.state
	finished = EnemyEncounterResolver.finish_cascade(state)
	state = finished.state
	assert(not finished.enemy_advanced, "A surviving enemy is not replaced")
	assert(EnemyEncounterResolver.get_active_enemy(state).id == "guardian", "The current enemy remains active")

	var counter_hit := EnemyEncounterResolver.apply_counter_damage(state, 25)
	assert(counter_hit.ok and counter_hit.damage_applied == 25, "Reflected damage is applied to the active enemy outside the cascade")
	assert(counter_hit.active_enemy.hp == 125, "Counter-damage updates the active enemy's HP")
	state = counter_hit.state


	var boss_state_result := EnemyEncounterResolver.create_encounter([
		_enemy("boss", 1000, "heavy_attacker", true)
	])
	var boss_state: Dictionary = boss_state_result.state
	started = EnemyEncounterResolver.begin_cascade(boss_state)
	boss_state = started.state
	hit = EnemyEncounterResolver.apply_cascade_damage(boss_state, 300)
	assert(hit.phase_changed and hit.phase == 2, "Boss enters phase 2 at 70 percent HP")
	boss_state = hit.state
	finished = EnemyEncounterResolver.finish_cascade(boss_state)
	boss_state = finished.state
	started = EnemyEncounterResolver.begin_cascade(boss_state)
	boss_state = started.state
	hit = EnemyEncounterResolver.apply_cascade_damage(boss_state, 400)
	assert(hit.phase_changed and hit.phase == 3, "Boss enters phase 3 at 30 percent HP")
	boss_state = hit.state
	finished = EnemyEncounterResolver.finish_cascade(boss_state)
	boss_state = finished.state
	assert(EnemyEncounterResolver.boss_phase_for_hp(700, 1000) == 2, "The 70 percent threshold is inclusive")
	assert(EnemyEncounterResolver.boss_phase_for_hp(300, 1000) == 3, "The 30 percent threshold is inclusive")

	started = EnemyEncounterResolver.begin_cascade(state)
	state = started.state
	hit = EnemyEncounterResolver.apply_cascade_damage(state, 999)
	state = hit.state
	finished = EnemyEncounterResolver.finish_cascade(state)
	state = finished.state
	assert(EnemyEncounterResolver.get_active_enemy(state).id == "ancient_boss", "The boss enters after the previous enemy's cascade")
	started = EnemyEncounterResolver.begin_cascade(state)
	state = started.state
	hit = EnemyEncounterResolver.apply_cascade_damage(state, 999)
	state = hit.state
	finished = EnemyEncounterResolver.finish_cascade(state)
	assert(finished.encounter_complete, "Encounter completes after the final enemy is defeated")
	assert(not EnemyEncounterResolver.can_enemy_retaliate(finished.state), "No enemy can retaliate after encounter completion")

	print("ENEMY_ENCOUNTER_RESOLVER_TESTS_PASSED")
	quit(0)
