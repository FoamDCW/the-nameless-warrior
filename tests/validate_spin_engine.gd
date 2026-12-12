extends SceneTree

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
	board[0][2] = SpinEngine.GemColor.RUBY
	var groups := SpinEngine.find_groups(board)
	assert(groups.size() == 1 and groups[0].size == 3, "A horizontal line of three must match")
	assert(not groups[0].has_effect, "Match 3 must not activate a gem effect")

	board = _empty_board()
	board[0][2] = SpinEngine.GemColor.RUBY
	board[1][2] = SpinEngine.GemColor.RUBY
	board[2][2] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 1 and groups[0].size == 3, "A vertical line of three must match")

	board = _empty_board()
	board[0][0] = SpinEngine.GemColor.RUBY
	board[0][1] = SpinEngine.GemColor.RUBY
	board[0][2] = SpinEngine.GemColor.RUBY
	board[1][0] = SpinEngine.GemColor.RUBY
	board[2][0] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 1 and groups[0].size == 5, "Intersecting horizontal and vertical lines form one L group")

	board = _empty_board()
	board[0][1] = SpinEngine.GemColor.RUBY
	board[0][2] = SpinEngine.GemColor.RUBY
	board[0][3] = SpinEngine.GemColor.RUBY
	board[1][2] = SpinEngine.GemColor.RUBY
	board[2][2] = SpinEngine.GemColor.RUBY
	board[1][1] = SpinEngine.GemColor.RUBY
	board[1][3] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 1 and groups[0].size == 7, "Intersecting lines merge into one T-shaped group")

	board = _empty_board()
	board[0][0] = SpinEngine.GemColor.RUBY
	board[0][1] = SpinEngine.GemColor.RUBY
	board[1][0] = SpinEngine.GemColor.RUBY
	board[1][1] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.is_empty(), "A 2x2 adjacent block without a line of three must not match")

	board = _empty_board()
	board[0][0] = SpinEngine.GemColor.RUBY
	board[0][1] = SpinEngine.GemColor.RUBY
	board[0][2] = SpinEngine.GemColor.RUBY
	board[1][0] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 1 and groups[0].size == 3, "An adjacent fourth gem outside the line must not be included")

	board = _empty_board()
	for x in range(4):
		board[0][x] = SpinEngine.GemColor.RUBY
	for x in range(4):
		board[2][x] = SpinEngine.GemColor.RUBY
	groups = SpinEngine.find_groups(board)
	assert(groups.size() == 2, "Disconnected qualifying lines remain separate groups")
	assert(SpinEngine.calculate_damage(groups, 1) == 80, "Two Ruby matches both contribute to Attack")
	assert(SpinEngine.calculate_damage(groups, 1, true) == 100, "Citrine adds 25 percent to damage not yet resolved")
	board[4][0] = 4
	assert(not SpinEngine.is_valid_board(board), "Removed fifth gem IDs must be rejected")

	board = _empty_board()
	for x in range(3):
		board[0][x] = SpinEngine.GemColor.SAPPHIRE
	groups = SpinEngine.find_groups(board)
	assert(not SpinEngine.has_effect_group(groups, SpinEngine.GemColor.SAPPHIRE), "Sapphire Match 3 must not activate")
	board[0][3] = SpinEngine.GemColor.SAPPHIRE
	groups = SpinEngine.find_groups(board)
	assert(SpinEngine.has_effect_group(groups, SpinEngine.GemColor.SAPPHIRE), "Sapphire Match 4 must activate")

	assert(SpinEngine.should_enemy_counterattack(groups), "Enemy retaliates after every completed spin")
	assert(SpinEngine.should_enemy_counterattack([]), "Enemy retaliates after a spin with no match")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(1), 1.0), "Cascade 1 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(5), 1.0), "Cascade 5 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(6), 0.75), "Cascade 6 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(7), 0.5), "Cascade 7 multiplier")
	assert(is_equal_approx(SpinEngine.cascade_damage_multiplier(8), 0.25), "Cascade 8+ multiplier")
	assert(SpinEngine.is_valid_board(_empty_board()), "6x6 board should be valid")

	print("SPIN_ENGINE_TESTS_PASSED")
	quit(0)
