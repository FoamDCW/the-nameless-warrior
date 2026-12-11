class_name SpinCombatResolver
extends RefCounted
## Applies gem effects to player/enemy combat state. All values are deterministic and testable.

const SAPPHIRE_DAMAGE_REDUCTION: float = 0.25
const EMERALD_HEAL_PER_GEM: int = 10


static func prepare_spin(player_state: Dictionary, stance: String) -> Dictionary:
	return SpinStanceResolver.prepare_spin(player_state, stance)


static func resolve_cascade_step(
	groups: Array[Dictionary],
	cascade_index: int,
	player_state: Dictionary,
	enemy_resistances: Dictionary = {},
	citrine_was_active: bool = false,
	stance: String = SpinStanceResolver.NEUTRAL
) -> Dictionary:
	var next_player: Dictionary = player_state.duplicate(true)
	var max_hp: int = maxi(1, int(next_player.get("max_hp", 100)))
	var hp: int = clampi(int(next_player.get("hp", max_hp)), 0, max_hp)
	var shield: int = maxi(0, int(next_player.get("shield", 0)))
	var selected_stance: String = SpinStanceResolver.normalize(stance)
	var citrine_active: bool = citrine_was_active or SpinEngine.has_effect_group(groups, SpinEngine.GemColor.CITRINE)
	var sapphire_activated: bool = SpinEngine.has_effect_group(groups, SpinEngine.GemColor.SAPPHIRE)

	var ruby_gems: int = _count_effect_gems(groups, SpinEngine.GemColor.RUBY)
	var amethyst_gems: int = _count_effect_gems(groups, SpinEngine.GemColor.AMETHYST)
	var emerald_gems: int = _count_effect_gems(groups, SpinEngine.GemColor.EMERALD)

	var cascade_multiplier: float = SpinEngine.cascade_damage_multiplier(cascade_index)
	var citrine_multiplier: float = 1.0 + SpinEngine.CITRINE_DAMAGE_BONUS if citrine_active else 1.0
	var stance_damage_multiplier: float = SpinStanceResolver.damage_multiplier(selected_stance)
	var physical_resistance: float = clampf(float(enemy_resistances.get("physical", 0.0)), 0.0, 1.0)
	var magic_resistance: float = clampf(float(enemy_resistances.get("magic", 0.0)), 0.0, 1.0)
	var physical_damage: int = roundi(float(ruby_gems * SpinEngine.BASE_DAMAGE_PER_GEM) * cascade_multiplier * citrine_multiplier * stance_damage_multiplier * (1.0 - physical_resistance))
	var magic_damage: int = roundi(float(amethyst_gems * SpinEngine.BASE_DAMAGE_PER_GEM) * cascade_multiplier * citrine_multiplier * stance_damage_multiplier * (1.0 - magic_resistance))
	var total_damage: int = physical_damage + magic_damage

	var healing: int = roundi(float(emerald_gems * EMERALD_HEAL_PER_GEM) * SpinStanceResolver.healing_multiplier(selected_stance))
	var hp_after_heal: int = mini(max_hp, hp + healing)
	var overflow: int = maxi(0, hp + healing - max_hp)
	var shield_after_heal: int = shield + overflow

	next_player["hp"] = hp_after_heal
	next_player["max_hp"] = max_hp
	next_player["shield"] = shield_after_heal
	next_player["sapphire_guard"] = bool(next_player.get("sapphire_guard", false)) or sapphire_activated
	next_player["citrine_active"] = citrine_active

	return {
		"player_state": next_player,
		"physical_damage": physical_damage,
		"magic_damage": magic_damage,
		"total_damage": total_damage,
		"healing": hp_after_heal - hp,
		"shield_gained": overflow,
		"sapphire_activated": sapphire_activated,
		"citrine_active": citrine_active,
		"stance": selected_stance,
		"match_found": not groups.is_empty(),
	}


static func apply_enemy_attack(player_state: Dictionary, incoming_damage: int) -> Dictionary:
	var next_player: Dictionary = player_state.duplicate(true)
	var hp: int = maxi(0, int(next_player.get("hp", 100)))
	var shield: int = maxi(0, int(next_player.get("shield", 0)))
	var raw_damage: int = maxi(0, incoming_damage)
	var sapphire_guard: bool = bool(next_player.get("sapphire_guard", false))
	var stance_guard: bool = bool(next_player.get("stance_guard", false))
	var total_reduction: float = minf(0.5, (SAPPHIRE_DAMAGE_REDUCTION if sapphire_guard else 0.0) + (SAPPHIRE_DAMAGE_REDUCTION if stance_guard else 0.0))
	var reduced_damage: int = roundi(float(raw_damage) * (1.0 - total_reduction))
	var shield_absorbed: int = mini(shield, reduced_damage)
	var hp_damage: int = mini(hp, reduced_damage - shield_absorbed)

	next_player["shield"] = shield - shield_absorbed
	next_player["hp"] = hp - hp_damage
	# Both one-hit defensive effects expire after the next enemy attack.
	next_player["sapphire_guard"] = false
	next_player["stance_guard"] = false

	return {
		"player_state": next_player,
		"incoming_damage": raw_damage,
		"damage_after_sapphire_and_stance": reduced_damage,
		"damage_after_sapphire": reduced_damage,
		"damage_reduction": total_reduction,
		"shield_absorbed": shield_absorbed,
		"hp_damage": hp_damage,
	}


static func _count_effect_gems(groups: Array[Dictionary], color: int) -> int:
	var total: int = 0
	for group in groups:
		if int(group.get("color", SpinEngine.GemColor.EMPTY)) == color:
			var size: int = int(group.get("size", 0))
			if size >= SpinEngine.EFFECT_MATCH:
				total += size
	return total
