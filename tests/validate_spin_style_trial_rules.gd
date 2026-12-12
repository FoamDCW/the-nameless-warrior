extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(SpinStyleTrialConfig.validate(), "All experimental Stack capacities must be configured")
	var state := SpinStyleTrialRules.create_state()
	var player := {"hp": 50, "max_hp": 100, "shield": 0}
	var sapphire_group: Array[Dictionary] = [{"color": SpinEngine.GemColor.SAPPHIRE, "size": 4}]
	var banked := SpinStyleTrialRules.resolve(sapphire_group, SpinStyleResolver.ATTACK, state, player)
	assert(banked.ok, "Off-style Sapphire should bank")
	assert(banked.style_state.stacks.defense == 4, "Sapphire should fill Defense Stack")
	assert(banked.style_state.stacks.attack == 0, "Sapphire must not fill Attack Stack")
	state = banked.style_state

	var defense := SpinStyleTrialRules.resolve([], SpinStyleResolver.DEFENSE, state, player)
	assert(defense.ok and defense.effect_usable, "Stored Defense Stack should activate when Defense is selected")
	assert(is_equal_approx(defense.defense_reduction, 0.20), "Four Defense units use the provisional 20% reduction")
	assert(defense.style_state.stacks.defense == 0, "Selected Defense Stack must reset")
	var attacked := SpinStyleTrialRules.apply_enemy_attack(defense.player_state, 20)
	assert(attacked.hp_damage == 16, "Defense should reduce the next incoming attack")
	assert(attacked.player_state.trial_defense_reduction == 0.0, "Defense reduction expires after one enemy attack")

	var potion_state := SpinStyleTrialRules.create_state()
	var armed := SpinStyleTrialRules.arm_potion(potion_state, SpinStyleResolver.RECOVERY)
	assert(armed.ok and armed.state.potions_remaining == 4, "Potion is consumed when armed")
	var emerald_group: Array[Dictionary] = [{"color": SpinEngine.GemColor.EMERALD, "size": 4}]
	var recovery := SpinStyleTrialRules.resolve(emerald_group, SpinStyleResolver.RECOVERY, armed.state, player)
	assert(recovery.ok and recovery.potion_used, "Recovery SPIN should use the armed potion")
	assert(recovery.healing == 38, "Base potion plus four Emerald units uses provisional recovery values")
	assert(recovery.style_state.stacks.recovery == 0, "Recovery Stack should reset after potion use")
	assert(not recovery.style_state.potion_armed, "Potion arm state should clear after SPIN")

	var no_potion := SpinStyleTrialRules.resolve(emerald_group, SpinStyleResolver.RECOVERY, potion_state, player)
	assert(no_potion.ok and no_potion.healing == 0, "Emerald must never heal without a potion")
	assert(no_potion.style_state.stacks.recovery == 4, "Emerald should bank when Recovery has no potion")

	var citrine_group: Array[Dictionary] = [{"color": SpinEngine.GemColor.CITRINE, "size": 4}]
	var citrine_banked := SpinStyleTrialRules.resolve(citrine_group, SpinStyleResolver.ATTACK, state, player)
	assert(citrine_banked.style_state.stacks.citrine == 4, "Citrine must use its separate Stack")
	print("SPIN_STYLE_TRIAL_RULES_TESTS_PASSED")
	quit(0)
