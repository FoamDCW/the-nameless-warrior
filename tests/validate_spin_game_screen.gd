extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/spin/spin_game_screen.tscn") as PackedScene
	assert(packed != null, "Playable Spin screen scene must load")
	var screen := packed.instantiate()
	root.add_child(screen)
	await process_frame

	assert(screen._board_cells.size() == 36, "The UI must display exactly 36 gem cells")
	var board_before_scroll: Array = screen._board.duplicate(true)
	screen._scroll_board_down()
	for y in range(1, SpinEngine.BOARD_HEIGHT):
		assert(screen._board[y] == board_before_scroll[y - 1], "Each existing gem row must descend exactly one row")
	var opening_groups := SpinEngine.find_groups(screen._board)
	var guaranteed_attack := false
	for group in opening_groups:
		if int(group.color) in [SpinEngine.GemColor.RUBY, SpinEngine.GemColor.AMETHYST] and int(group.size) >= 4:
			guaranteed_attack = true
	assert(guaranteed_attack, "Every SPIN must create at least one offensive Match 4+ so the player is not trapped in dead turns")
	screen._board = board_before_scroll
	assert(SpinEngine.is_valid_board(screen._board), "The initial board must be a valid 6x6 board")
	assert(SpinEngine.find_groups(screen._board).is_empty(), "The initial board must not contain automatic matches")
	assert(screen._spin_button.disabled, "SPIN must remain disabled until a stance is selected")

	screen._on_stance_pressed(SpinStanceResolver.ASSAULT)
	assert(not screen._spin_button.disabled, "Selecting a stance enables SPIN")
	await screen._on_spin_pressed()
	assert(screen._spin_count == 1, "Pressing SPIN must resolve one spin")
	assert(SpinEngine.is_valid_board(screen._board), "The board must remain valid after spin and cascades")
	assert(screen._enemy_hp >= 0 and screen._enemy_hp <= screen.STARTING_ENEMY_HP, "Enemy HP must stay within bounds")
	assert(screen._player_state.hp >= 0 and screen._player_state.hp <= screen.STARTING_HP, "Player HP must stay within bounds")
	assert(not screen._result_label.text.is_empty(), "A spin must report its result")
	assert(screen._player_state.hp < screen.STARTING_HP or screen._player_state.shield > 0, "Enemy retaliates after a successful match unless defeated")

	screen.queue_free()
	print("PLAYABLE_SPIN_SCREEN_TESTS_PASSED")
	quit(0)
