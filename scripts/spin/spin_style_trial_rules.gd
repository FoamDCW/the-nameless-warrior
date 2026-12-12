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
	var defense_value := 0
	var defense_reflect_enabled := false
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
				# Defense is a flat character stat. A successful Sapphire match
				# arms it for the next enemy hit; spending Defense Stack also
				# enables a 50% counter-reflection of that hit.
				var base_defense := maxi(0, int(next_player.get("defense", 0)))
				defense_value = roundi(float(base_defense) * (1.0 + citrine_bonus))
				defense_reflect_enabled = style_units > 0
				next_player["trial_defense_active"] = true
				next_player["trial_defense_value"] = defense_value
				next_player["trial_defense_reflect_enabled"] = defense_reflect_enabled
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
		"defense_value": defense_value,
		"defense_reflect_enabled": defense_reflect_enabled,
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
	var defense_active := bool(next_player.get("trial_defense_active", false))
	var defense_value := maxi(0, int(next_player.get("trial_defense_value", 0))) if defense_active else 0
	var damage_after_defense := maxi(0, raw_damage - defense_value)
	var reflect_enabled := defense_active and bool(next_player.get("trial_defense_reflect_enabled", false))
	var reflected_damage := roundi(float(raw_damage) * SpinStyleTrialConfig.DEFENSE_REFLECT_RATIO) if reflect_enabled else 0
	var hp := maxi(0, int(next_player.get("hp", 100)))
	var shield := maxi(0, int(next_player.get("shield", 0)))
	var absorbed := mini(shield, damage_after_defense)
	var hp_damage := mini(hp, damage_after_defense - absorbed)
	next_player["shield"] = shield - absorbed
	next_player["hp"] = hp - hp_damage
	# Defense is valid for one enemy hit only, whether or not it fully blocks it.
	next_player["trial_defense_active"] = false
	next_player["trial_defense_value"] = 0
	next_player["trial_defense_reflect_enabled"] = false
	return {
		"player_state": next_player,
		"incoming_damage": raw_damage,
		"damage_after_defense": damage_after_defense,
		"defense_value": defense_value,
		"shield_absorbed": absorbed,
		"hp_damage": hp_damage,
		"reflected_damage": reflected_damage,
		"reflection_ratio": SpinStyleTrialConfig.DEFENSE_REFLECT_RATIO if reflect_enabled else 0.0,
	}
