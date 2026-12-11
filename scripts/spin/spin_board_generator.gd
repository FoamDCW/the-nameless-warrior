class_name SpinBoardGenerator
extends RefCounted
## Seeded 6x6 board creation. Generated boards contain no automatic opening match.

static func generate(seed_value: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var board: Array = []
	for y in range(SpinEngine.BOARD_HEIGHT):
		var row: Array[int] = []
		row.resize(SpinEngine.BOARD_WIDTH)
		row.fill(SpinEngine.GemColor.EMPTY)
		board.append(row)

	for y in range(SpinEngine.BOARD_HEIGHT):
		for x in range(SpinEngine.BOARD_WIDTH):
			var candidates: Array[int] = [
				SpinEngine.GemColor.RUBY,
				SpinEngine.GemColor.SAPPHIRE,
				SpinEngine.GemColor.EMERALD,
				SpinEngine.GemColor.CITRINE,
				SpinEngine.GemColor.AMETHYST,
			]
			var chosen := SpinEngine.GemColor.RUBY
			var placed := false
			while not candidates.is_empty():
				var index := rng.randi_range(0, candidates.size() - 1)
				var candidate: int = candidates[index]
				candidates.remove_at(index)
				board[y][x] = candidate
				if SpinEngine.find_groups(board).is_empty():
					chosen = candidate
					placed = true
					break
			if not placed:
				# Safe deterministic fallback with no equal orthogonal neighbors.
				chosen = (x + y) % 5
				board[y][x] = chosen
			else:
				board[y][x] = chosen

	return board
