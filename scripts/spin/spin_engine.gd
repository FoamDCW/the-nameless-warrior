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

	var line_runs: Array[Dictionary] = []
	for y in range(BOARD_HEIGHT):
		var run_cells: Array[Vector2i] = []
		var run_color: int = GemColor.EMPTY
		for x in range(BOARD_WIDTH):
			var color: int = int(board[y][x])
			if color != GemColor.EMPTY and color == run_color:
				run_cells.append(Vector2i(x, y))
			else:
				_add_line_run(line_runs, run_color, run_cells)
				run_cells = []
				run_color = color
				if color != GemColor.EMPTY:
					run_cells.append(Vector2i(x, y))
		_add_line_run(line_runs, run_color, run_cells)

	for x in range(BOARD_WIDTH):
		var run_cells: Array[Vector2i] = []
		var run_color: int = GemColor.EMPTY
		for y in range(BOARD_HEIGHT):
			var color: int = int(board[y][x])
			if color != GemColor.EMPTY and color == run_color:
				run_cells.append(Vector2i(x, y))
			else:
				_add_line_run(line_runs, run_color, run_cells)
				run_cells = []
				run_color = color
				if color != GemColor.EMPTY:
					run_cells.append(Vector2i(x, y))
		_add_line_run(line_runs, run_color, run_cells)

	# Merge only runs that share at least one cell. This combines L/T/cross
	# intersections without absorbing merely adjacent same-color gems.
	for run in line_runs:
		var merged_cells: Array[Vector2i] = run.cells.duplicate()
		var index := 0
		while index < groups.size():
			var existing: Dictionary = groups[index]
			if int(existing.color) == int(run.color) and _shares_cell(merged_cells, existing.cells):
				for cell in existing.cells:
					if not merged_cells.has(cell):
						merged_cells.append(cell)
				groups.remove_at(index)
				index = 0
			else:
				index += 1
		groups.append({"color": int(run.color), "cells": merged_cells})

	for group in groups:
		group["size"] = group.cells.size()
		group["has_effect"] = group.cells.size() >= EFFECT_MATCH
	return groups


static func _add_line_run(runs: Array[Dictionary], color: int, cells: Array[Vector2i]) -> void:
	if color != GemColor.EMPTY and cells.size() >= MIN_MATCH:
		runs.append({"color": color, "cells": cells.duplicate()})


static func _shares_cell(first: Array[Vector2i], second: Array[Vector2i]) -> bool:
	for cell in first:
		if second.has(cell):
			return true
	return false


static func should_enemy_counterattack(groups: Array[Dictionary]) -> bool:
	## Enemies retaliate after every completed spin; matching does not grant a free turn.
	return true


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
