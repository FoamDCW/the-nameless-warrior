extends SceneTree

const ENGINE_SCRIPT := "res://scripts/spin/spin_engine.gd"


func _initialize() -> void:
	call_deferred("_run")


func _empty_board() -> Array:
	var board: Array = []
	for _y in range(6):
		var row: Array[int] = []
		row.resize(6)
		row.fill(SpinEngine.GemColor.EMPTY)
		board.append(row)
	return board


func _run() -> void:
	var board := _empty_board()
	board[0][0] = SpinEngine.GemColor.RUBY
	board[0][1] = SpinEngine.GemColor.RUBY
	board[1][0] = SpinEngine.GemColor.RUBY
	var groups := SpinEngine.find_groups(board)
	assert(groups.size() == 1, "An orthogonally connected L group must be one match")
	assert(groups[0].size == 3, "Three connected gems form one group")
	assert(not groups[0].has_effect, "Match 3 must not activate a gem effect")
	assert(SpinEngine.should_enemy_counterattack(groups), "Enemy retaliates after every completed spin, even when a match occurs")
	assert(SpinEngine.calculate_damage(groups, 1) == 0, "Match 3 must deal no damage")

	board = _empty_board()
	board[0][0] = SpinEngine.GemColor.RUBY
	board[0][1] = SpinEngine.GemColor.RUBY
	board[1][0] = SpinEngine.GemColor.RUBY
	board[1][1] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 1 and groups[0].size == 4, "A 2x2 connected cluster must be one group")
	assert(SpinEngine.calculate_damage(groups, 1) == 40, "Four Ruby gems deal 40 base damage")
	assert(SpinEngine.calculate_damage(groups, 1, true) == 50, "Citrine adds 25 percent to damage not yet resolved")

	board = _empty_board()
	for x in range(4):
		board[0][x] = SpinEngine.GemColor.AMETHYST
	for x in range(4):
		board[2][x] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 2, "Disconnected groups of the same or different colors remain separate")
	assert(SpinEngine.calculate_damage(groups, 1) == 80, "Separate Ruby and Amethyst groups both deal damage")

	board = _empty_board()
	board[0][0] = SpinEngine.GemColor.SAPPHIRE
	board[0][1] = SpinEngine.GemColor.SAPPHIRE
	board[0][2] = SpinEngine.GemColor.SAPPHIRE
	groups = SpinEngine.find_groups(board)
	assert(not SpinEngine.has_effect_group(groups, SpinEngine.GemColor.SAPPHIRE), "Sapphire Match 3 must not activate")
	board[0][3] = SpinEngine.GemColor.SAPPHIRE
	groups = SpinEngine.find_groups(board)
	assert(SpinEngine.has_effect_group(groups, SpinEngine.GemColor.SAPPHIRE), "Sapphire Match 4 must activate")

	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(1), 1.0), "Cascade 1 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(5), 1.0), "Cascade 5 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(6), 0.75), "Cascade 6 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(7), 0.5), "Cascade 7 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(8), 0.25), "Cascade 8+ multiplier")
	assert(SpinEngine.should_enemy_counterattack([]), "Enemy retaliates after a spin with no match")
	assert(SpinEngine.is_valid_board(_empty_board()), "6x6 board should be valid")

	print("SPIN_ENGINE_TESTS_PASSED")
	quit(0)
