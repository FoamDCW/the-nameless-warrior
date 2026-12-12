extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(SpinStyleTrialConfig.validate(), "All experimental Stack capacities must be configured")
	var state := SpinStyleTrialRules.create_state()
	var player := {"hp": 50, "max_hp": 100, "shield": 0, "defense": 10}
	var sapphire_group: Array[Dictionary] = [{"color": SpinEngine.GemColor.SAPPHIRE, "size": 4}]
	var banked := SpinStyleTrialRules.resolve(sapphire_group, SpinStyleResolver.ATTACK, state, player)
	assert(banked.ok, "Off-style Sapphire should bank")
	assert(banked.style_state.stacks.defense == 4, "Sapphire should fill Defense Stack")
	assert(banked.style_state.stacks.attack == 0, "Sapphire must not fill Attack Stack")
	state = banked.style_state

	var no_sapphire_group: Array[Dictionary] = [{"color": SpinEngine.GemColor.RUBY, "size": 4}]
	var missed_defense := SpinStyleTrialRules.resolve(no_sapphire_group, SpinStyleResolver.DEFENSE, state, player)
	assert(missed_defense.ok and not missed_defense.effect_usable, "Defense without a Sapphire match must not activate")
	assert(missed_defense.style_state.stacks.defense == 4, "A missed Defense match must preserve the saved Defense Stack")
	assert(missed_defense.style_state.stacks.attack == 4, "Other gem Stacks continue accumulating while Defense is selected")
	var missed_attack := SpinStyleTrialRules.apply_enemy_attack(missed_defense.player_state, 18)
	assert(missed_attack.hp_damage == 18, "Without a Sapphire match, the enemy deals full damage")

	var defense := SpinStyleTrialRules.resolve(sapphire_group, SpinStyleResolver.DEFENSE, state, player)
	assert(defense.ok and defense.effect_usable, "A Sapphire match activates the saved Defense Stack")
	assert(defense.defense_value == 10, "Defense uses the character's flat Defense stat")
	assert(defense.style_state.stacks.defense == 0, "Selected Defense Stack resets after activation")
	var attacked := SpinStyleTrialRules.apply_enemy_attack(defense.player_state, 18)
	assert(attacked.damage_after_defense == 8 and attacked.hp_damage == 8, "An attack of 18 against Defense 10 deals only 8 damage")
	assert(attacked.reflected_damage == 9, "Spending Defense Stack reflects half of the enemy's 18 damage")
	assert(not attacked.player_state.trial_defense_active, "Defense expires after one enemy attack")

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
