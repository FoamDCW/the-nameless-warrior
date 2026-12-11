extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _make_board() -> Array:
	var board: Array = []
	for y in range(SpinEngine.BOARD_HEIGHT):
		var row: Array[int] = []
		for x in range(SpinEngine.BOARD_WIDTH):
			row.append((x * 2 + y * 2 + 1) % 5)
		board.append(row)
	# Keep the first two columns controlled so only the intended Ruby group matches.
	var first_column: Array[int] = [4, 1, 3, 0, 0, 0]
	var second_column: Array[int] = [1, 2, 4, 3, 1, 2]
	for y in range(SpinEngine.BOARD_HEIGHT):
		board[y][0] = first_column[y]
		board[y][1] = second_column[y]
	return board


func _run() -> void:
	var board := _make_board()
	var refill: Array[int] = [
		SpinEngine.GemColor.RUBY,
		SpinEngine.GemColor.RUBY,
		SpinEngine.GemColor.RUBY,
		SpinEngine.GemColor.RUBY,
		SpinEngine.GemColor.SAPPHIRE,
		SpinEngine.GemColor.EMERALD,
	]
	var result := CascadeResolver.resolve(board, refill)

	assert(result.ok, "A fully supplied deterministic cascade should resolve")
	assert(result.steps.size() == 2, "The refill should create exactly one follow-up cascade")
	assert(result.steps[0].cascade_index == 1, "First clear index is one")
	assert(result.steps[0].board_before == board, "Each cascade step preserves the board before clearing for animation")
	assert(SpinEngine.is_valid_board(result.steps[0].board_after), "Each cascade step exposes a valid post-gravity board")
	assert(result.steps[0].cleared_count == 3, "First match clears three gems")
	assert(result.steps[1].cascade_index == 2, "Follow-up clear increments cascade index")
	assert(result.steps[1].cleared_count == 3, "Refilled Ruby group clears three gems")
	assert(result.refill_used == 6, "Refill consumption is deterministic and reported")
	assert(SpinEngine.is_valid_board(result.board), "Resolved board remains a valid 6x6 board")
	assert(SpinEngine.find_groups(result.board).is_empty(), "Resolution stops only when no matches remain")
	assert(SpinEngine.find_groups(board).size() == 1, "Input board must not be mutated")

	var no_match := CascadeResolver.resolve(_make_no_match_board(), [])
	assert(no_match.ok and no_match.steps.is_empty(), "A board without matches resolves without consuming refill")

	var short_refill := CascadeResolver.resolve(_make_board(), [])
	assert(not short_refill.ok, "Missing refill values must fail safely instead of leaving an invalid board")

	var capped := CascadeResolver.resolve(_make_board(), refill, 1)
	assert(not capped.ok and capped.remaining_matches, "Cascade safety cap must report unresolved matches")

	print("CASCADE_RESOLVER_TESTS_PASSED")
	quit(0)


func _make_no_match_board() -> Array:
	var board: Array = []
	for y in range(SpinEngine.BOARD_HEIGHT):
		var row: Array[int] = []
		for x in range(SpinEngine.BOARD_WIDTH):
			row.append((x + y) % 5)
		board.append(row)
	return board
