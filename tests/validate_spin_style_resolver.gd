extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _group(color: int, size: int) -> Dictionary:
	return {"color": color, "size": size, "has_effect": size >= SpinEngine.EFFECT_MATCH}


func _run() -> void:
	var capacities := {"attack": 12, "defense": 12, "recovery": 12, "citrine": 8}
	var state := SpinStyleResolver.create_state()
	assert(state.potions_remaining == 5, "Encounter starts with the approved five-potion limit")
	assert(not SpinStyleResolver.validate_capacities({}).ok, "Live gauge capacities must be explicit, not guessed")

	var result := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.RUBY, 4), _group(SpinEngine.GemColor.SAPPHIRE, 5)],
		SpinStyleResolver.RECOVERY,
		state,
		capacities
	)
	assert(result.ok, "A valid selected style and configured capacities resolve")
	assert(result.style_units_consumed == 0, "Recovery without a potion has no active recovery effect")
	assert(result.state.stacks.attack == 4, "Unselected Attack gems accumulate for later")
	assert(result.state.stacks.defense == 5, "Unselected Defense gems accumulate for later")
	state = result.state

	result = SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.AMETHYST, 4), _group(SpinEngine.GemColor.CITRINE, 4)],
		SpinStyleResolver.ATTACK,
		state,
		capacities
	)
	assert(result.style_units_consumed == 8, "Switching to Attack consumes the saved and current Attack Stack")
	assert(result.citrine_units_consumed == 4, "Citrine enhances the selected style through its separate Stack")
	assert(result.state.stacks.attack == 0 and result.state.stacks.citrine == 0, "Consumed Attack and Citrine gauges reset")
	assert(result.state.stacks.defense == 5, "Changing styles never erases another style's gauge")
	state = result.state

	result = SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.EMERALD, 4)],
		SpinStyleResolver.ATTACK,
		state,
		capacities
	)
	assert(result.state.stacks.recovery == 4, "Unselected Emerald builds the Recovery Stack")
	assert(result.state.stacks.recovery == 4, "Recovery Stack persists while another style is selected")
	state = result.state

	var armed := SpinStyleResolver.arm_potion(state, SpinStyleResolver.RECOVERY)
	assert(armed.ok and armed.state.potions_remaining == 4, "A potion is consumed before a Recovery SPIN")
	assert(not SpinStyleResolver.arm_potion(armed.state, SpinStyleResolver.RECOVERY).ok, "Only one potion can be armed for a SPIN")
	result = SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.EMERALD, 4)],
		SpinStyleResolver.RECOVERY,
		armed.state,
		capacities
	)
	assert(result.ok and result.potion_used, "Recovery resolves only with a pre-armed potion")
	assert(result.potion_recovery_units == 8, "Recovery combines stored and current Emerald units")
	assert(result.state.stacks.recovery == 0, "Used Recovery Stack resets")
	state = result.state

	var base_potion := SpinStyleResolver.arm_potion(state, SpinStyleResolver.RECOVERY)
	var base_recovery := SpinStyleResolver.resolve_spin([], SpinStyleResolver.RECOVERY, base_potion.state, capacities)
	assert(base_recovery.effect_usable and base_recovery.potion_used, "A potion still has its base Recovery effect without Emerald")
	assert(base_recovery.potion_recovery_units == 0, "No Emerald Stack means no Emerald enhancement units")
	state = base_recovery.state

	var no_potion := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.EMERALD, 4)],
		SpinStyleResolver.RECOVERY,
		state,
		capacities
	)
	assert(not no_potion.effect_usable, "Emerald has no direct recovery effect without a potion")
	assert(no_potion.state.stacks.recovery == 4, "Emerald units remain banked when no potion is used")

	var overflow_state := SpinStyleResolver.create_state()
	result = SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.RUBY, 6), _group(SpinEngine.GemColor.AMETHYST, 6)],
		SpinStyleResolver.DEFENSE,
		overflow_state,
		capacities
	)
	assert(result.state.stacks.attack == 12, "Unselected gauge stores only up to its configured finite capacity")
	result = SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.RUBY, 6), _group(SpinEngine.GemColor.AMETHYST, 6)],
		SpinStyleResolver.DEFENSE,
		result.state,
		capacities
	)
	assert(result.state.stacks.attack == 12, "Overflow beyond finite capacity is discarded")

	var match_three := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.EMERALD, 3)],
		SpinStyleResolver.RECOVERY,
		state,
		capacities
	)
	assert(match_three.current_gem_units.recovery == 0, "Match 3 does not fill a style gauge")

	print("SPIN_STYLE_RESOLVER_TESTS_PASSED")
	quit(0)
