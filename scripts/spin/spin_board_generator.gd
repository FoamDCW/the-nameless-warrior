class_name SpinBoardGenerator
extends RefCounted
## Seeded 6x6 board creation. Each gem appears exactly nine times.
## Nearby pairs / small clusters are favored, but opening matches are forbidden.

static func generate(seed_value: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var board: Array = []
	for y in range(SpinEngine.BOARD_HEIGHT):
		var row: Array[int] = []
		row.resize(SpinEngine.BOARD_WIDTH)
		row.fill(SpinEngine.GemColor.EMPTY)
		board.append(row)

	# A 6x6 board has 36 cells: exactly nine of each of the four gem types.
	var remaining: Array[int] = [9, 9, 9, 9]
	var generated := _fill_balanced_board(board, remaining, 0, rng)
	assert(generated, "A balanced board without an opening match must be generated")
	return board


static func _fill_balanced_board(board: Array, remaining: Array[int], index: int, rng: RandomNumberGenerator) -> bool:
	if index >= SpinEngine.BOARD_WIDTH * SpinEngine.BOARD_HEIGHT:
		return true

	var x := index % SpinEngine.BOARD_WIDTH
	var y := int(index / SpinEngine.BOARD_WIDTH)
	var candidates: Array[int] = [
		SpinEngine.GemColor.RUBY,
		SpinEngine.GemColor.SAPPHIRE,
		SpinEngine.GemColor.EMERALD,
		SpinEngine.GemColor.CITRINE,
	]
	# Shuffle first so equal-priority colors remain seed-randomized.
	for i in range(candidates.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, i)
		var temp: int = candidates[i]
		candidates[i] = candidates[swap_index]
		candidates[swap_index] = temp

	# C-style distribution: gently weight colors that touch an existing
	# matching neighbor. Weighted ordering still leaves room for randomness.
	var weighted_candidates: Array[int] = []
	for color in candidates:
		if remaining[color] <= 0:
			continue
		if x >= 2 and board[y][x - 1] == color and board[y][x - 2] == color:
			continue
		if y >= 2 and board[y - 1][x] == color and board[y - 2][x] == color:
			continue
		var neighbors := 0
		if x > 0 and board[y][x - 1] == color:
			neighbors += 1
		if y > 0 and board[y - 1][x] == color:
			neighbors += 1
		var weight := 1 + neighbors
		for _ticket in range(weight):
			weighted_candidates.append(color)

	for i in range(weighted_candidates.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, i)
		var temp: int = weighted_candidates[i]
		weighted_candidates[i] = weighted_candidates[swap_index]
		weighted_candidates[swap_index] = temp

	var tried: Dictionary = {}
	for color in weighted_candidates:
		if tried.has(color):
			continue
		tried[color] = true
		board[y][x] = color
		remaining[color] -= 1
		if _fill_balanced_board(board, remaining, index + 1, rng):
			return true
		remaining[color] += 1
		board[y][x] = SpinEngine.GemColor.EMPTY

	return false
