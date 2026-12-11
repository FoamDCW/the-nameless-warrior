class_name SpinStanceResolver
extends RefCounted
## Small, readable pre-spin choice. Values are prototype tuning, not final balance.

const NEUTRAL := "neutral"
const ASSAULT := "assault"
const GUARD := "guard"
const FOCUS := "focus"

static func normalize(stance: String) -> String:
	var value := stance.strip_edges().to_lower()
	if value == NEUTRAL or value == GUARD or value == FOCUS:
		return value
	return ASSAULT

static func prepare_spin(player_state: Dictionary, stance: String) -> Dictionary:
	var next_state := player_state.duplicate(true)
	var selected := normalize(stance)
	next_state["stance"] = selected
	# Guard is banked for the next enemy attack, even if this spin finds no match.
	if selected == GUARD:
		next_state["stance_guard"] = true
	return next_state

static func damage_multiplier(stance: String) -> float:
	return 1.15 if normalize(stance) == ASSAULT else 1.0

static func healing_multiplier(stance: String) -> float:
	return 1.25 if normalize(stance) == FOCUS else 1.0
