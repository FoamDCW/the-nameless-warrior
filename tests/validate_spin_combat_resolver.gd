extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _group(color: int, size: int) -> Dictionary:
	return {"color": color, "size": size, "has_effect": size >= SpinEngine.EFFECT_MATCH}


func _run() -> void:
	var state := {"hp": 95, "max_hp": 100, "shield": 0, "sapphire_guard": false, "citrine_active": false}
	var result := SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.RUBY, 4)],
		1,
		state
	)
	assert(result.total_damage == 40, "Four Ruby gems deal 40 physical damage")
	assert(result.player_state.hp == 95, "Ruby does not change player HP")

	result = SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.RUBY, 4), _group(SpinEngine.GemColor.CITRINE, 4)],
		1,
		state
	)
	assert(result.total_damage == 50, "Citrine boosts damage in the same resolved cascade")
	assert(result.citrine_active, "Citrine remains active for later cascades")

	result = SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.RUBY, 4)],
		1,
		state,
		{"physical": 0.5}
	)
	assert(result.physical_damage == 20 and result.magic_damage == 0, "Ruby is the only Attack gem; magic gem damage is removed")

	result = SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.EMERALD, 4)],
		1,
		state
	)
	assert(result.player_state.hp == 100, "Emerald healing cannot exceed maximum HP")
	assert(result.shield_gained == 7, "Three HP per gem restores five HP and converts seven overflow HP to Shield")

	result = SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.SAPPHIRE, 4)],
		1,
		state
	)
	assert(result.player_state.sapphire_guard, "Sapphire Match 4 activates one-attack protection")
	var attack := SpinCombatResolver.apply_enemy_attack(result.player_state, 100)
	assert(attack.damage_after_sapphire == 75, "Sapphire reduces the next enemy attack by 25 percent")
	assert(not attack.player_state.sapphire_guard, "Sapphire protection is consumed after one attack")

	var assault := SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.RUBY, 4)],
		1,
		state,
		{},
		false,
		SpinStanceResolver.ASSAULT
	)
	assert(assault.total_damage == 46, "Assault adds 15 percent damage")

	var focus := SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.EMERALD, 4)],
		1,
		{"hp": 50, "max_hp": 100, "shield": 0},
		{},
		false,
		SpinStanceResolver.FOCUS
	)
	assert(focus.healing == 15, "Focus adds 25 percent to 12 base healing")

	var guard_state := SpinCombatResolver.prepare_spin(state, SpinStanceResolver.GUARD)
	assert(guard_state.stance_guard, "Guard is armed at spin start even before match resolution")
	attack = SpinCombatResolver.apply_enemy_attack(guard_state, 100)
	assert(attack.damage_reduction == 0.25 and attack.hp_damage == 75, "Guard reduces the next enemy attack by 25 percent")
	assert(not attack.player_state.stance_guard, "Guard is consumed after one enemy attack")

	var stacked_guard := {"hp": 100, "max_hp": 100, "shield": 0, "sapphire_guard": true, "stance_guard": true}
	attack = SpinCombatResolver.apply_enemy_attack(stacked_guard, 100)
	assert(attack.damage_reduction == 0.5 and attack.hp_damage == 50, "Sapphire and Guard stack up to a 50 percent cap")

	var shield_state := {"hp": 80, "max_hp": 100, "shield": 20, "sapphire_guard": false}
	attack = SpinCombatResolver.apply_enemy_attack(shield_state, 50)
	assert(attack.shield_absorbed == 20, "Shield absorbs damage before HP")
	assert(attack.hp_damage == 30 and attack.player_state.hp == 50, "Remaining damage reduces HP")

	result = SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.SAPPHIRE, 3), _group(SpinEngine.GemColor.EMERALD, 3)],
		1,
		state
	)
	assert(not result.sapphire_activated, "Match 3 does not activate gem effects")
	assert(result.healing == 0 and not result.player_state.sapphire_guard, "Match 3 has no gem effect")

	var prior_citrine := SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.CITRINE, 4)],
		1,
		state
	)
	var later_cascade := SpinCombatResolver.resolve_cascade_step(
		[_group(SpinEngine.GemColor.RUBY, 4)],
		2,
		prior_citrine.player_state,
		{},
		prior_citrine.citrine_active
	)
	assert(later_cascade.total_damage == 50, "Citrine persists into later cascades of the same spin")

	print("SPIN_COMBAT_RESOLVER_TESTS_PASSED")
	quit(0)
