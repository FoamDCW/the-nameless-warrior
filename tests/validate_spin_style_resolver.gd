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
		[_group(SpinEngine.GemColor.RUBY, 4), _group(SpinEngine.GemColor.CITRINE, 4)],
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
		[_group(SpinEngine.GemColor.RUBY, 6)],
		SpinStyleResolver.DEFENSE,
		overflow_state,
		capacities
	)
	assert(result.state.stacks.attack == 6, "Unselected gauge stores the six activated Ruby units collected on this SPIN")
	result = SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.RUBY, 8)],
		SpinStyleResolver.DEFENSE,
		result.state,
		capacities
	)
	assert(result.state.stacks.attack == 12, "Accumulation is capped at capacity and excess units are discarded")

	var match_three := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.EMERALD, 3)],
		SpinStyleResolver.RECOVERY,
		state,
		capacities
	)
	assert(match_three.current_gem_units.recovery == 0, "Match 3 does not fill a style gauge")


	# A full Enhance Stack waits for the selected style; the player does not need
	# to switch away and back. The next matching Attack SPIN consumes it automatically.
	var waiting_enhance_state := SpinStyleResolver.create_state()
	var enhance_full := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.CITRINE, 8)],
		SpinStyleResolver.ATTACK,
		waiting_enhance_state,
		capacities
	)
	assert(enhance_full.ok and enhance_full.state.stacks.citrine == 8, "Full Enhance Stack is banked while the selected style has no Stack to enhance")
	assert(enhance_full.state.stacks.attack == 0, "Filling Enhance alone does not create an Attack effect")
	var next_attack_spin := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.RUBY, 4)],
		SpinStyleResolver.ATTACK,
		enhance_full.state,
		capacities
	)
	assert(next_attack_spin.ok and next_attack_spin.selected_style == SpinStyleResolver.ATTACK, "The next SPIN uses the already-selected style without requiring a style switch")
	assert(next_attack_spin.effect_usable, "The next matching style Stack makes the stored Enhance usable")
	assert(next_attack_spin.style_units_consumed == 4 and next_attack_spin.citrine_units_consumed == 8, "Stored full Enhance automatically boosts the next usable Attack SPIN")
	assert(next_attack_spin.state.stacks.citrine == 0, "Enhance resets only after it has been applied to a usable style")

	# Enhance boosts a partial selected Stack immediately; it does not wait for full capacity.
	var partial_enhance_state := SpinStyleResolver.create_state()
	partial_enhance_state.stacks.attack = 4
	partial_enhance_state.stacks.citrine = 3
	var partial_enhance := SpinStyleResolver.resolve_spin([], SpinStyleResolver.ATTACK, partial_enhance_state, capacities)
	assert(partial_enhance.effect_usable and not partial_enhance.ultimate_triggered, "Enhance boosts a non-full selected Stack immediately")
	assert(partial_enhance.style_units_consumed == 4 and partial_enhance.citrine_units_consumed == 3, "Normal Enhance consumes the available partial Stack and Enhance")
	assert(partial_enhance.state.stacks.attack == 0 and partial_enhance.state.stacks.citrine == 0, "Normal Enhance clears only the applied gauges")

	# If this SPIN fills the selected Stack, keep both full Stack and Enhance for next SPIN.
	var fills_this_spin := SpinStyleResolver.create_state()
	fills_this_spin.stacks.attack = 8
	fills_this_spin.stacks.citrine = 3
	var newly_full := SpinStyleResolver.resolve_spin(
		[_group(SpinEngine.GemColor.RUBY, 4)],
		SpinStyleResolver.ATTACK,
		fills_this_spin,
		capacities
	)
	assert(newly_full.enhance_deferred and not newly_full.ultimate_triggered, "A Stack that becomes full during this SPIN defers Enhance and ultimate")
	assert(newly_full.state.stacks.attack == 12 and newly_full.state.stacks.citrine == 3, "Newly full Stack and Enhance remain banked until next SPIN")
	var next_full_spin := SpinStyleResolver.resolve_spin(
		[],
		SpinStyleResolver.ATTACK,
		newly_full.state,
		capacities
	)
	assert(next_full_spin.ultimate_triggered and next_full_spin.effect_usable, "A Stack already full at the start of the next SPIN triggers the ultimate with Enhance")
	assert(next_full_spin.style_units_consumed == 12 and next_full_spin.citrine_units_consumed == 3, "Ultimate activation consumes the full selected Stack and stored Enhance")
	assert(next_full_spin.state.stacks.attack == 0 and next_full_spin.state.stacks.citrine == 0, "Ultimate activation clears both consumed gauges")

	# A full Stack without Enhance remains a normal full-Stack activation.
	var full_without_enhance := SpinStyleResolver.create_state()
	full_without_enhance.stacks.attack = 12
	var regular_full := SpinStyleResolver.resolve_spin([], SpinStyleResolver.ATTACK, full_without_enhance, capacities)
	assert(regular_full.effect_usable and not regular_full.ultimate_triggered, "A full Stack alone does not trigger the ultimate")

	print("SPIN_STYLE_RESOLVER_TESTS_PASSED")
	quit(0)
