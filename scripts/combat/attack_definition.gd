extends Resource
class_name AttackDefinition
## Authored timing data. Current values are provisional technical defaults.
@export var attack_id: StringName = &""
@export_range(0.01, 5.0, 0.01) var startup_duration: float = 0.1
@export_range(0.01, 5.0, 0.01) var active_duration: float = 0.1
@export_range(0.01, 5.0, 0.01) var recovery_duration: float = 0.1
func is_valid_definition() -> bool:
	return attack_id != &"" and is_finite(startup_duration) and is_finite(active_duration) and is_finite(recovery_duration) and startup_duration > 0.0 and active_duration > 0.0 and recovery_duration > 0.0
