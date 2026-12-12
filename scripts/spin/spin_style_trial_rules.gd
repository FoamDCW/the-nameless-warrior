class_name SpinStyleTrialRules
extends RefCounted
## End-to-end temporary playtest rules. Values are not final balance decisions.

static func create_state() -> Dictionary:
	return SpinStyleResolver.create_state()

static func arm_potion(state: Dictionary, selected_style: String) -> Dictionary:
	return SpinStyleResolver.arm_potion(state, selected_style)

static func resolve(
	groups: Array[Dictionary],
	selected_style: String,
	style_state: Dictionary,
	player_state: Dictionary
) -> Dictionary:
	var stack_result := SpinStyleResolver.resolve_spin(
		groups,
		selected_style,
		style_state,
		SpinStyleTrialConfig.STACK_CAPACITIES
	)
	if not bool(stack_result.get("ok", false)):
		return stack_result

	var next_player := player_state.duplicate(true)
	var max_hp := maxi(1, int(next_player.get("max_hp", 100)))
	var hp := clampi(int(next_player.get("hp", max_hp)), 0, max_hp)
	var style_units := int(stack_result.style_units_consumed)
	var citrine_units := int(stack_result.citrine_units_consumed)
	var citrine_bonus := minf(
		SpinStyleTrialConfig.CITRINE_EFFECT_CAP,
		float(citrine_units) * SpinStyleTrialConfig.CITRINE_EFFECT_PER_UNIT
	)
	var damage := 0
	var healing := 0
	var defense_reduction := 0.0
	var ultimate_triggered := bool(stack_result.get("ultimate_triggered", false))

	if bool(stack_result.effect_usable):
		match selected_style:
			SpinStyleResolver.ATTACK:
				damage = roundi(
					float(style_units)
					* SpinStyleTrialConfig.ATTACK_DAMAGE_PER_UNIT
					* (1.0 + citrine_bonus)
				)
			SpinStyleResolver.DEFENSE:
				defense_reduction = minf(
					SpinStyleTrialConfig.DEFENSE_REDUCTION_CAP,
					float(style_units) * SpinStyleTrialConfig.DEFENSE_REDUCTION_PER_UNIT
					+ citrine_bonus
				)
				next_player["trial_defense_reduction"] = defense_reduction
			SpinStyleResolver.RECOVERY:
				if bool(stack_result.potion_used):
					var recovery_ratio := (
						SpinStyleTrialConfig.POTION_BASE_RECOVERY_RATIO
						+ float(style_units) * SpinStyleTrialConfig.POTION_RECOVERY_PER_EMERALD_UNIT
						+ citrine_bonus
					)
					healing = mini(max_hp - hp, roundi(float(max_hp) * recovery_ratio))
					next_player["hp"] = hp + healing

	return {
		"ok": true,
		"style_state": stack_result.state,
		"player_state": next_player,
		"selected_style": selected_style,
		"damage": damage,
		"healing": healing,
		"defense_reduction": defense_reduction,
		"effect_usable": bool(stack_result.effect_usable),
		"enhance_deferred": bool(stack_result.get("enhance_deferred", false)),
		"ultimate_triggered": ultimate_triggered,
		"potion_used": bool(stack_result.potion_used),
		"stacks": stack_result.state.stacks.duplicate(true),
		"style_units_consumed": style_units,
		"citrine_units_consumed": citrine_units,
	}

static func apply_enemy_attack(player_state: Dictionary, incoming_damage: int) -> Dictionary:
	var next_player := player_state.duplicate(true)
	var raw_damage := maxi(0, incoming_damage)
	var reduction := clampf(float(next_player.get("trial_defense_reduction", 0.0)), 0.0, SpinStyleTrialConfig.DEFENSE_REDUCTION_CAP)
	var reduced_damage := roundi(float(raw_damage) * (1.0 - reduction))
	var hp := maxi(0, int(next_player.get("hp", 100)))
	var shield := maxi(0, int(next_player.get("shield", 0)))
	var absorbed := mini(shield, reduced_damage)
	var hp_damage := mini(hp, reduced_damage - absorbed)
	next_player["shield"] = shield - absorbed
	next_player["hp"] = hp - hp_damage
	next_player["trial_defense_reduction"] = 0.0
	return {
		"player_state": next_player,
		"incoming_damage": raw_damage,
		"shield_absorbed": absorbed,
		"hp_damage": hp_damage,
		"damage_reduction": reduction,
	}
