extends SceneTree
const PLAYER_SCENE := "res://scenes/player/player.tscn"
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var packed := load(PLAYER_SCENE) as PackedScene
	assert(packed != null, "Player scene must load")
	var player := packed.instantiate()
	assert(player != null, "Player scene must instantiate")
	root.add_child(player)
	var combat := player.get_node_or_null("CombatController") as CombatController
	assert(combat != null, "Player must own a CombatController")
	assert(combat.current_phase == CombatController.CombatPhase.IDLE, "Combat begins idle")
	var phases: Array[int] = []
	var finished: Array[StringName] = []
	combat.phase_changed.connect(func(phase: int) -> void: phases.append(phase))
	combat.attack_finished.connect(func(attack_id: StringName) -> void: finished.append(attack_id))
	assert(not combat.begin_attack(&"unknown"), "Unknown attack kind must be rejected")
	assert(combat.begin_attack(&"quick"), "Quick attack must start")
	assert(combat.current_phase == CombatController.CombatPhase.STARTUP, "Attack begins in startup")
	assert(not combat.begin_attack(&"heavy"), "Overlapping attack must be rejected")
	combat.advance(0.13)
	assert(combat.current_phase == CombatController.CombatPhase.ACTIVE, "Startup transitions to active")
	combat.advance(0.09)
	assert(combat.current_phase == CombatController.CombatPhase.RECOVERY, "Active transitions to recovery")
	combat.advance(0.21)
	assert(combat.current_phase == CombatController.CombatPhase.IDLE, "Recovery returns to idle")
	assert(phases == [CombatController.CombatPhase.STARTUP, CombatController.CombatPhase.ACTIVE, CombatController.CombatPhase.RECOVERY, CombatController.CombatPhase.IDLE], "Quick phase order deterministic")
	assert(finished == [&"player_quick_attack"], "Quick completion emits once")
	assert(combat.begin_attack(&"heavy"), "Heavy starts after idle")
	combat.advance(0.29)
	assert(combat.current_phase == CombatController.CombatPhase.ACTIVE, "Heavy startup uses its definition")
	combat.advance(0.13)
	assert(combat.current_phase == CombatController.CombatPhase.RECOVERY, "Heavy active phase completes")
	combat.advance(0.43)
	assert(combat.current_phase == CombatController.CombatPhase.IDLE, "Heavy recovery completes")
	assert(finished == [&"player_quick_attack", &"player_heavy_attack"], "Both attacks finish exactly once")
	assert(CombatController.QUICK_ATTACK.is_valid_definition(), "Quick data valid")
	assert(CombatController.HEAVY_ATTACK.is_valid_definition(), "Heavy data valid")
	player.queue_free()
	print("COMBAT_FOUNDATION_TESTS_PASSED")
	quit(0)
