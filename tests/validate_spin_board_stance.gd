extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var first := SpinBoardGenerator.generate(123456)
	var second := SpinBoardGenerator.generate(123456)
	assert(first == second, "A fixed seed must reproduce the same board")
	assert(SpinEngine.is_valid_board(first), "Generated board must be valid 6x6")
	assert(SpinEngine.find_groups(first).is_empty(), "Generated board must not contain an opening match")

	for seed_value in range(1, 101):
		var board := SpinBoardGenerator.generate(seed_value)
		assert(SpinEngine.is_valid_board(board), "Every generated board must be valid")
		assert(SpinEngine.find_groups(board).is_empty(), "Every generated board must avoid opening matches")
		var gem_counts := [0, 0, 0, 0]
		var adjacent_pairs := 0
		for y in range(6):
			for x in range(6):
				var gem: int = board[y][x]
				gem_counts[gem] += 1
				if x < 5 and board[y][x + 1] == gem:
					adjacent_pairs += 1
				if y < 5 and board[y + 1][x] == gem:
					adjacent_pairs += 1
		assert(gem_counts == [9, 9, 9, 9], "Every generated board must contain exactly nine of each gem type")
		assert(adjacent_pairs >= 8, "C-style generation should create some nearby pairs / small clusters")

	var state := {"hp": 60, "max_hp": 100, "shield": 0}
	var assault := SpinStanceResolver.prepare_spin(state, SpinStanceResolver.ASSAULT)
	var guard := SpinStanceResolver.prepare_spin(state, SpinStanceResolver.GUARD)
	var focus := SpinStanceResolver.prepare_spin(state, SpinStanceResolver.FOCUS)
	assert(assault.stance == "assault", "Assault stance is selected")
	assert(guard.stance_guard, "Guard stance arms one defensive response")
	assert(focus.stance == "focus", "Focus stance is selected")
	assert(is_equal_approx(SpinStanceResolver.damage_multiplier("assault"), 1.15), "Assault boosts damage by 15 percent")
	assert(is_equal_approx(SpinStanceResolver.healing_multiplier("focus"), 1.25), "Focus boosts healing by 25 percent")
	assert(SpinStanceResolver.normalize("unknown") == "assault", "Unknown stance safely defaults to Assault")

	print("SPIN_BOARD_STANCE_TESTS_PASSED")
	quit(0)
