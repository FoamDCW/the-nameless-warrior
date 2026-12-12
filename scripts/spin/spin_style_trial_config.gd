class_name SpinStyleTrialConfig
extends RefCounted
## TEMPORARY PLAYTEST VALUES ONLY. Replace after user validates the gameplay feel.
## These values are intentionally isolated from the approved design contract.

const STACK_CAPACITIES := {
	"attack": 20,
	"defense": 20,
	"recovery": 20,
	"citrine": 10,
}

const ATTACK_DAMAGE_PER_UNIT := 10.0
const DEFENSE_REDUCTION_PER_UNIT := 0.05
const DEFENSE_REDUCTION_CAP := 0.50
const POTION_BASE_RECOVERY_RATIO := 0.30
const POTION_RECOVERY_PER_EMERALD_UNIT := 0.02
const CITRINE_EFFECT_PER_UNIT := 0.02
const CITRINE_EFFECT_CAP := 0.30

static func validate() -> bool:
	return SpinStyleResolver.validate_capacities(STACK_CAPACITIES).ok
