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

	# C-style distribution: favor a color that touches one existing matching
	# neighbor, forming pairs / small clusters without completing a line of 3.
	var priority_groups: Array = [[], [], []]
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
		priority_groups[neighbors].append(color)

	for priority in range(2, -1, -1):
		for color in priority_groups[priority]:
			board[y][x] = color
			remaining[color] -= 1
			if _fill_balanced_board(board, remaining, index + 1, rng):
				return true
			remaining[color] += 1
			board[y][x] = SpinEngine.GemColor.EMPTY

	return false
