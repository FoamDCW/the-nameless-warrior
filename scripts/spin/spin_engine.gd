class_name SpinEngine
extends RefCounted
## Deterministic rules for the 6x6 spin board. Presentation and random generation stay outside this class.

enum GemColor {
	EMPTY = -1,
	RUBY = 0,
	SAPPHIRE = 1,
	EMERALD = 2,
	CITRINE = 3,
	AMETHYST = 4,
}

const BOARD_WIDTH: int = 6
const BOARD_HEIGHT: int = 6
const MIN_MATCH: int = 3
const EFFECT_MATCH: int = 4
const BASE_DAMAGE_PER_GEM: int = 10
const CITRINE_DAMAGE_BONUS: float = 0.25


static func is_valid_board(board: Array) -> bool:
	if board.size() != BOARD_HEIGHT:
		return false
	for row in board:
		if not row is Array or row.size() != BOARD_WIDTH:
			return false
		for value in row:
			if not (value is int) or value < GemColor.EMPTY or value > GemColor.AMETHYST:
				return false
	return true


static func find_groups(board: Array) -> Array[Dictionary]:
	var groups: Array[Dictionary] = []
	if not is_valid_board(board):
		return groups

	var visited: Dictionary = {}
	for y in range(BOARD_HEIGHT):
		for x in range(BOARD_WIDTH):
			var origin := Vector2i(x, y)
			var color: int = board[y][x]
			if color == GemColor.EMPTY or visited.has(origin):
				continue

			var queue: Array[Vector2i] = [origin]
			var cells: Array[Vector2i] = []
			visited[origin] = true
			while not queue.is_empty():
				var cell: Vector2i = queue.pop_front()
				cells.append(cell)
				for neighbor in _orthogonal_neighbors(cell):
					if _is_inside(neighbor) and not visited.has(neighbor):
						if int(board[neighbor.y][neighbor.x]) == color:
							visited[neighbor] = true
							queue.append(neighbor)

			if cells.size() >= MIN_MATCH:
				groups.append({
					"color": color,
					"size": cells.size(),
					"cells": cells,
					"has_effect": cells.size() >= EFFECT_MATCH,
				})
	return groups


static func should_enemy_counterattack(groups: Array[Dictionary]) -> bool:
	## Any match of three or more prevents the enemy's counterattack for this spin.
	return groups.is_empty()


static func cascade_damage_multiplier(cascade_index: int) -> float:
	## Index is one-based: the first clear is 1; subsequent clears are 2, 3, ...
	if cascade_index <= 0:
		return 0.0
	if cascade_index <= 5:
		return 1.0
	if cascade_index == 6:
		return 0.75
	if cascade_index == 7:
		return 0.5
	return 0.25


static func calculate_damage(groups: Array[Dictionary], cascade_index: int, citrine_active: bool = false) -> int:
	var raw_damage: int = 0
	for group in groups:
		var color: int = int(group.get("color", GemColor.EMPTY))
		var size: int = int(group.get("size", 0))
		if size < EFFECT_MATCH:
			continue
		if color == GemColor.RUBY or color == GemColor.AMETHYST:
			raw_damage += size * BASE_DAMAGE_PER_GEM

	var damage: float = float(raw_damage) * cascade_damage_multiplier(cascade_index)
	if citrine_active:
		damage *= 1.0 + CITRINE_DAMAGE_BONUS
	return roundi(damage)


static func has_effect_group(groups: Array[Dictionary], color: int) -> bool:
	for group in groups:
		if int(group.get("color", GemColor.EMPTY)) == color and int(group.get("size", 0)) >= EFFECT_MATCH:
			return true
	return false


static func _orthogonal_neighbors(cell: Vector2i) -> Array[Vector2i]:
	return [
		Vector2i(cell.x - 1, cell.y),
		Vector2i(cell.x + 1, cell.y),
		Vector2i(cell.x, cell.y - 1),
		Vector2i(cell.x, cell.y + 1),
	]


static func _is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < BOARD_WIDTH and cell.y >= 0 and cell.y < BOARD_HEIGHT
