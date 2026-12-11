class_name CascadeResolver
extends RefCounted
## Resolves all matches in one spin. Refill values are injected for deterministic tests.

const MAX_CASCADES: int = 36


static func resolve(board: Array, refill_values: Array, max_cascades: int = MAX_CASCADES) -> Dictionary:
	if not SpinEngine.is_valid_board(board):
		return {"ok": false, "error": "invalid_board", "board": [], "steps": [], "refill_used": 0}
	if max_cascades <= 0:
		return {"ok": false, "error": "invalid_max_cascades", "board": board.duplicate(true), "steps": [], "refill_used": 0}

	var current: Array = board.duplicate(true)
	var steps: Array[Dictionary] = []
	var refill_index: int = 0

	while steps.size() < max_cascades:
		var groups: Array[Dictionary] = SpinEngine.find_groups(current)
		if groups.is_empty():
			return {
				"ok": true,
				"board": current,
				"steps": steps,
				"refill_used": refill_index,
				"remaining_matches": false,
			}

		var board_before: Array = current.duplicate(true)
		var clear_cells: Dictionary = {}
		var cleared_count: int = 0
		for group in groups:
			for cell in group.cells:
				if not clear_cells.has(cell):
					clear_cells[cell] = true
					cleared_count += 1
		for cell in clear_cells.keys():
			current[cell.y][cell.x] = SpinEngine.GemColor.EMPTY

		var refill_count: int = _apply_gravity_and_refill(current, refill_values, refill_index)
		if refill_count < 0:
			return {"ok": false, "error": "insufficient_or_invalid_refill_values", "board": current, "steps": steps, "refill_used": refill_index}
		refill_index += refill_count
		var board_after: Array = current.duplicate(true)
		steps.append({
			"board_before": board_before,
			"board_after": board_after,
			"cascade_index": steps.size() + 1,
			"groups": groups,
			"cleared_count": cleared_count,
			"refilled_count": refill_count,
		})

		if not SpinEngine.is_valid_board(current):
			return {"ok": false, "error": "invalid_board_after_refill", "board": current, "steps": steps, "refill_used": refill_index}

	var remaining: bool = not SpinEngine.find_groups(current).is_empty()
	return {
		"ok": not remaining,
		"error": "max_cascades_reached" if remaining else "",
		"board": current,
		"steps": steps,
		"refill_used": refill_index,
		"remaining_matches": remaining,
	}


static func _apply_gravity_and_refill(board: Array, refill_values: Array, refill_start: int) -> int:
	var refill_index: int = refill_start
	for x in range(SpinEngine.BOARD_WIDTH):
		var write_y: int = SpinEngine.BOARD_HEIGHT - 1
		for y in range(SpinEngine.BOARD_HEIGHT - 1, -1, -1):
			if int(board[y][x]) != SpinEngine.GemColor.EMPTY:
				board[write_y][x] = board[y][x]
				write_y -= 1
		while write_y >= 0:
			if refill_index >= refill_values.size():
				return -1
			var color: int = int(refill_values[refill_index])
			if color < SpinEngine.GemColor.RUBY or color > SpinEngine.GemColor.AMETHYST:
				return -1
			board[write_y][x] = color
			refill_index += 1
			write_y -= 1
	return refill_index - refill_start
