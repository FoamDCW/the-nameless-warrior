class_name SpinStyleResolver
extends RefCounted
## State rules for the approved Attack / Defense / Recovery SPIN styles.
## Effect magnitudes and live gauge capacities are injected configuration, never guessed here.

const ATTACK := "attack"
const DEFENSE := "defense"
const RECOVERY := "recovery"
const STYLE_IDS := [ATTACK, DEFENSE, RECOVERY]
const STACK_IDS := [ATTACK, DEFENSE, RECOVERY, "citrine"]
const POTION_LIMIT := 5


static func create_state() -> Dictionary:
	return {
		"stacks": {
			ATTACK: 0,
			DEFENSE: 0,
			RECOVERY: 0,
			"citrine": 0,
		},
		"potions_remaining": POTION_LIMIT,
		"potion_armed": false,
	}


static func validate_capacities(capacities: Dictionary) -> Dictionary:
	for stack_id in STACK_IDS:
		var capacity: Variant = capacities.get(stack_id, null)
		if not (capacity is int) or int(capacity) <= 0:
			return {"ok": false, "error": "stack_capacity_not_configured", "stack": stack_id}
	return {"ok": true}


static func arm_potion(state: Dictionary, selected_style: String) -> Dictionary:
	if selected_style != RECOVERY:
		return {"ok": false, "error": "potion_requires_recovery_style"}
	if bool(state.get("potion_armed", false)):
		return {"ok": false, "error": "potion_already_armed"}
	var remaining := int(state.get("potions_remaining", POTION_LIMIT))
	if remaining <= 0:
		return {"ok": false, "error": "no_potions_remaining"}
	var next_state := state.duplicate(true)
	next_state["potions_remaining"] = remaining - 1
	next_state["potion_armed"] = true
	return {"ok": true, "state": next_state}


static func resolve_spin(
	groups: Array[Dictionary],
	selected_style: String,
	state: Dictionary,
	capacities: Dictionary
) -> Dictionary:
	if not STYLE_IDS.has(selected_style):
		return {"ok": false, "error": "invalid_selected_style"}
	var capacity_check := validate_capacities(capacities)
	if not capacity_check.ok:
		return capacity_check

	var stacks: Dictionary = state.get("stacks", {}).duplicate(true)
	for stack_id in STACK_IDS:
		if not (stacks.get(stack_id, null) is int) or int(stacks.get(stack_id, -1)) < 0:
			return {"ok": false, "error": "invalid_stack_state", "stack": stack_id}

	var current := _count_activated_gems(groups)
	var next_stacks := stacks.duplicate(true)
	var selected_stack_before_spin := int(stacks[selected_style])
	var selected_capacity := int(capacities[selected_style])
	var selected_accumulated := selected_stack_before_spin + int(current[selected_style])
	var selected_has_effect := selected_accumulated > 0
	var selected_was_full_before_spin := selected_stack_before_spin >= selected_capacity
	var selected_becomes_full_this_spin := not selected_was_full_before_spin and selected_accumulated >= selected_capacity
	var citrine_accumulated := int(stacks["citrine"]) + int(current["citrine"])
	var has_enhance := citrine_accumulated > 0
	var potion_armed := bool(state.get("potion_armed", false))
	if potion_armed and selected_style != RECOVERY:
		return {"ok": false, "error": "armed_potion_requires_recovery_style"}
	# A Stack that reaches capacity during this SPIN is held full with Enhance
	# for the following SPIN. It must not fire the ultimate in the same round.
	var defer_for_next_spin := selected_becomes_full_this_spin and has_enhance
	var defense_match_found := int(current[DEFENSE]) > 0
	var ultimate_triggered := selected_was_full_before_spin and has_enhance and selected_has_effect and (selected_style != DEFENSE or defense_match_found)
	# Recovery's potion is the base effect; Emerald Stack only enhances it.
	# Enhance works with any usable partial Stack. A full Stack that was already
	# full at SPIN start upgrades that activation to the style's ultimate.
	var base_effect_usable := (selected_style == RECOVERY and potion_armed) or (selected_style == DEFENSE and defense_match_found and selected_has_effect) or (selected_style == ATTACK and selected_has_effect)
	var effect_usable := base_effect_usable and not defer_for_next_spin
	var consumed_style_units := 0
	var consumed_citrine_units := 0

	for stack_id in STACK_IDS:
		var accumulated := int(stacks[stack_id]) + int(current[stack_id])
		var cap := int(capacities[stack_id])
		if stack_id == selected_style and effect_usable:
			consumed_style_units = mini(accumulated, cap)
			next_stacks[stack_id] = 0
		elif stack_id == "citrine" and effect_usable:
			consumed_citrine_units = mini(accumulated, cap)
			next_stacks[stack_id] = 0
		else:
			# Preserve a newly completed Stack and its Enhance for the next SPIN.
			# All other non-selected gauges persist; overflow is discarded at cap.
			next_stacks[stack_id] = mini(accumulated, cap)

	var next_state := state.duplicate(true)
	next_state["stacks"] = next_stacks
	# A deferred Recovery ultimate keeps its already-reserved potion armed for
	# the next SPIN instead of consuming the potion during the waiting round.
	next_state["potion_armed"] = potion_armed if defer_for_next_spin else false

	return {
		"ok": true,
		"state": next_state,
		"selected_style": selected_style,
		"effect_usable": effect_usable,
		"enhance_deferred": defer_for_next_spin,
		"ultimate_triggered": ultimate_triggered,
		"style_units_consumed": consumed_style_units,
		"citrine_units_consumed": consumed_citrine_units,
		"potion_used": potion_armed and not defer_for_next_spin,
		"potion_recovery_units": consumed_style_units if selected_style == RECOVERY and potion_armed else 0,
		"current_gem_units": current,
	}


static func _count_activated_gems(groups: Array[Dictionary]) -> Dictionary:
	var counts := {
		ATTACK: 0,
		DEFENSE: 0,
		RECOVERY: 0,
		"citrine": 0,
	}
	for group in groups:
		var size := int(group.get("size", 0))
		if size < SpinEngine.EFFECT_MATCH:
			continue
		var color := int(group.get("color", SpinEngine.GemColor.EMPTY))
		match color:
			SpinEngine.GemColor.RUBY:
				counts[ATTACK] += size
			SpinEngine.GemColor.SAPPHIRE:
				counts[DEFENSE] += size
			SpinEngine.GemColor.EMERALD:
				counts[RECOVERY] += size
			SpinEngine.GemColor.CITRINE:
				counts["citrine"] += size
	return counts
