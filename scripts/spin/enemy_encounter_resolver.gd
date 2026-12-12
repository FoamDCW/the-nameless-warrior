class_name EnemyEncounterResolver
extends RefCounted
## Deterministic encounter state. Definitions are data-driven; this class adds no balance values.

const BEHAVIOR_TYPES: Array[String] = [
	"fast_attacker",
	"heavy_attacker",
	"high_defense",
	"magic_user",
	"feint_attacker",
]
const BOSS_PHASE_TWO_THRESHOLD: float = 0.70
const BOSS_PHASE_THREE_THRESHOLD: float = 0.30


static func create_encounter(enemy_definitions: Array) -> Dictionary:
	if enemy_definitions.is_empty():
		return {"ok": false, "error": "encounter_requires_enemies"}

	var seen_ids: Dictionary = {}
	var enemies: Array[Dictionary] = []
	for definition_variant in enemy_definitions:
		if not definition_variant is Dictionary:
			return {"ok": false, "error": "enemy_definition_must_be_dictionary"}
		var definition: Dictionary = definition_variant.duplicate(true)
		var enemy_id := str(definition.get("id", "")).strip_edges()
		var max_hp_variant: Variant = definition.get("max_hp", null)
		var behavior := str(definition.get("behavior", ""))
		var attack_tell := str(definition.get("attack_tell", "")).strip_edges()
		var attack_intent := str(definition.get("attack_intent", "")).strip_edges()

		if enemy_id.is_empty():
			return {"ok": false, "error": "enemy_id_required"}
		if seen_ids.has(enemy_id):
			return {"ok": false, "error": "duplicate_enemy_id"}
		if not max_hp_variant is int or int(max_hp_variant) <= 0:
			return {"ok": false, "error": "enemy_max_hp_must_be_positive_integer"}
		if not BEHAVIOR_TYPES.has(behavior):
			return {"ok": false, "error": "unsupported_enemy_behavior"}
		if attack_tell.is_empty() or attack_intent.is_empty():
			return {"ok": false, "error": "enemy_attack_tell_and_intent_required"}

		for resistance_key in ["physical_resistance", "magic_resistance"]:
			var resistance: Variant = definition.get(resistance_key, 0.0)
			if not (resistance is int or resistance is float):
				return {"ok": false, "error": "enemy_resistance_must_be_numeric"}
			if float(resistance) < 0.0 or float(resistance) > 1.0:
				return {"ok": false, "error": "enemy_resistance_out_of_range"}

		seen_ids[enemy_id] = true
		definition["id"] = enemy_id
		definition["max_hp"] = int(max_hp_variant)
		definition["hp"] = int(max_hp_variant)
		definition["physical_resistance"] = float(definition.get("physical_resistance", 0.0))
		definition["magic_resistance"] = float(definition.get("magic_resistance", 0.0))
		definition["is_boss"] = bool(definition.get("is_boss", false))
		definition["phase"] = 1
		enemies.append(definition)

	return {
		"ok": true,
		"state": {
			"enemies": enemies,
			"active_index": 0,
			"cascade_active": false,
			"pending_advance": false,
			"encounter_complete": false,
		},
	}


static func begin_cascade(encounter_state: Dictionary) -> Dictionary:
	var next_state := encounter_state.duplicate(true)
	if bool(next_state.get("encounter_complete", true)):
		return {"ok": false, "error": "encounter_complete"}
	if bool(next_state.get("cascade_active", false)):
		return {"ok": false, "error": "cascade_already_active"}
	if bool(next_state.get("pending_advance", false)):
		return {"ok": false, "error": "finish_previous_cascade_first"}
	next_state["cascade_active"] = true
	return {"ok": true, "state": next_state}


static func apply_cascade_damage(encounter_state: Dictionary, damage: int) -> Dictionary:
	var next_state := encounter_state.duplicate(true)
	if not bool(next_state.get("cascade_active", false)):
		return {"ok": false, "error": "cascade_not_active"}
	if bool(next_state.get("pending_advance", false)):
		return {
			"ok": true,
			"state": next_state,
			"damage_applied": 0,
			"enemy_defeated": true,
			"phase_changed": false,
		}

	var enemies: Array = next_state.get("enemies", [])
	var active_index := int(next_state.get("active_index", -1))
	if active_index < 0 or active_index >= enemies.size():
		return {"ok": false, "error": "active_enemy_missing"}

	var enemy: Dictionary = enemies[active_index]
	var previous_hp := int(enemy.get("hp", 0))
	var applied_damage := mini(previous_hp, maxi(0, damage))
	var current_hp := previous_hp - applied_damage
	enemy["hp"] = current_hp

	var previous_phase := int(enemy.get("phase", 1))
	var current_phase := previous_phase
	if bool(enemy.get("is_boss", false)):
		current_phase = boss_phase_for_hp(current_hp, int(enemy.get("max_hp", 1)))
	enemy["phase"] = current_phase
	enemies[active_index] = enemy
	next_state["enemies"] = enemies

	var defeated := current_hp <= 0
	if defeated:
		next_state["pending_advance"] = true

	return {
		"ok": true,
		"state": next_state,
		"damage_applied": applied_damage,
		"enemy_defeated": defeated,
		"phase_changed": current_phase != previous_phase,
		"phase": current_phase,
		"active_enemy": enemy.duplicate(true),
	}


static func finish_cascade(encounter_state: Dictionary) -> Dictionary:
	var next_state := encounter_state.duplicate(true)
	if not bool(next_state.get("cascade_active", false)):
		return {"ok": false, "error": "cascade_not_active"}
	next_state["cascade_active"] = false

	if bool(next_state.get("pending_advance", false)):
		next_state["active_index"] = int(next_state.get("active_index", 0)) + 1
		next_state["pending_advance"] = false

	var enemies: Array = next_state.get("enemies", [])
	var active_index := int(next_state.get("active_index", 0))
	var complete := active_index >= enemies.size()
	next_state["encounter_complete"] = complete
	var active_enemy: Dictionary = {}
	if not complete:
		active_enemy = enemies[active_index].duplicate(true)

	return {
		"ok": true,
		"state": next_state,
		"encounter_complete": complete,
		"enemy_advanced": active_index > int(encounter_state.get("active_index", 0)),
		"active_enemy": active_enemy,
	}


static func apply_counter_damage(encounter_state: Dictionary, damage: int) -> Dictionary:
	var next_state := encounter_state.duplicate(true)
	if bool(next_state.get("encounter_complete", true)) or bool(next_state.get("cascade_active", false)):
		return {"ok": false, "error": "counter_damage_not_available"}
	var enemies: Array = next_state.get("enemies", [])
	var active_index := int(next_state.get("active_index", -1))
	if active_index < 0 or active_index >= enemies.size():
		return {"ok": false, "error": "active_enemy_missing"}
	var enemy: Dictionary = enemies[active_index]
	var previous_hp := int(enemy.get("hp", 0))
	var applied_damage := mini(previous_hp, maxi(0, damage))
	var current_hp := previous_hp - applied_damage
	enemy["hp"] = current_hp
	var previous_phase := int(enemy.get("phase", 1))
	var current_phase := previous_phase
	if bool(enemy.get("is_boss", false)):
		current_phase = boss_phase_for_hp(current_hp, int(enemy.get("max_hp", 1)))
	enemy["phase"] = current_phase
	enemies[active_index] = enemy
	next_state["enemies"] = enemies
	var defeated := current_hp <= 0
	if defeated:
		next_state["active_index"] = active_index + 1
	var next_index := int(next_state.get("active_index", 0))
	var complete := next_index >= enemies.size()
	next_state["encounter_complete"] = complete
	var next_enemy: Dictionary = {}
	if not complete:
		next_enemy = enemies[next_index].duplicate(true)
	return {
		"ok": true,
		"state": next_state,
		"damage_applied": applied_damage,
		"enemy_defeated": defeated,
		"phase_changed": current_phase != previous_phase,
		"phase": current_phase,
		"encounter_complete": complete,
		"active_enemy": next_enemy,
	}


static func can_enemy_retaliate(encounter_state: Dictionary) -> bool:
	if bool(encounter_state.get("encounter_complete", true)):
		return false
	if bool(encounter_state.get("cascade_active", false)):
		return false
	if bool(encounter_state.get("pending_advance", false)):
		return false
	var enemies: Array = encounter_state.get("enemies", [])
	var active_index := int(encounter_state.get("active_index", -1))
	if active_index < 0 or active_index >= enemies.size():
		return false
	return int(enemies[active_index].get("hp", 0)) > 0


static func get_active_enemy(encounter_state: Dictionary) -> Dictionary:
	var enemies: Array = encounter_state.get("enemies", [])
	var active_index := int(encounter_state.get("active_index", -1))
	if active_index < 0 or active_index >= enemies.size():
		return {}
	return enemies[active_index].duplicate(true)


static func boss_phase_for_hp(current_hp: int, max_hp: int) -> int:
	if max_hp <= 0:
		return 1
	var health_ratio := float(clampi(current_hp, 0, max_hp)) / float(max_hp)
	if health_ratio <= BOSS_PHASE_THREE_THRESHOLD:
		return 3
	if health_ratio <= BOSS_PHASE_TWO_THRESHOLD:
		return 2
	return 1
