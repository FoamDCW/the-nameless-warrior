extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/spin/spin_game_screen.tscn") as PackedScene
	assert(packed != null, "Playable Spin screen scene must load")
	var screen := packed.instantiate()
	root.add_child(screen)
	await process_frame

	assert(screen._board_cells.size() == 36, "The UI must display exactly 36 visible gem cells")
	assert(screen.GEM_SYMBOLS.size() == 4 and screen.GEM_COLORS.size() == 4, "The board must display exactly four gem types")
	assert(screen._slot_reel_cells.size() == 6, "The board must contain six simultaneous slot reels")
	assert(screen._slot_reel_symbol_ids.size() == 6, "Each reel must keep a stable symbol strip while spinning")
	assert(screen._effects_layer != null, "Match bursts must render on a viewport-level effects layer")
	assert(screen._effects_layer.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Gem effects must not block touch input")
	var original_cell_width: float = float(screen._reel_cell_size.x)
	screen._apply_responsive_layout(360.0)
	assert(screen._reel_cell_size.x < original_cell_width, "Narrow phones must scale reel columns down")
	assert(screen._reel_cell_size.x * 6.0 + 20.0 <= 336.1, "Six columns and their gaps must fit a 360px viewport")
	screen._apply_responsive_layout(720.0)
	assert(is_equal_approx(screen._reel_cell_size.x, 88.0), "Standard-width phones should retain the original readable gem size")
	screen._spawn_gem_burst(screen._board_cells[0], SpinEngine.GemColor.RUBY, 5)
	assert(screen._effects_layer.get_child_count() >= 9, "A large match must create a ring and a burst of gem particles")
	for reel_index in range(screen._slot_reel_cells.size()):
		assert(screen._slot_reel_cells[reel_index].size() == 7, "Each reel must include one hidden buffer gem for continuous vertical scrolling")
		assert(screen._slot_reel_symbol_ids[reel_index].size() == 7, "Each reel symbol strip must match its seven scrolling cells")
	var board_before_spin: Array = screen._board.duplicate(true)
	assert(SpinEngine.find_groups(board_before_spin).is_empty(), "The generated opening board must not contain automatic matches")
	assert(SpinEngine.is_valid_board(screen._board), "The initial board must be a valid 6x6 board")
	assert(SpinEngine.find_groups(screen._board).is_empty(), "The initial board must not contain automatic matches")
	assert(screen._spin_button.disabled, "SPIN must remain disabled until a style is selected")
	assert(screen._stance_buttons.keys().has(SpinStyleResolver.ATTACK), "Attack style must be visible")
	assert(screen._stance_buttons.keys().has(SpinStyleResolver.DEFENSE), "Defense style must be visible")
	assert(screen._stance_buttons.keys().has(SpinStyleResolver.RECOVERY), "Recovery style must be visible")
	assert(screen._stack_labels.size() == 4, "All four Stack gauge labels must be visible")
	assert(screen._stack_bars.size() == 4, "All four Stack gauges must have visible meter bars")
	assert(screen._potion_button != null, "Potion must be available as a pre-SPIN control")
	assert(not screen._encounter_state.is_empty(), "Playable screen must own a validated encounter state")
	assert(EnemyEncounterResolver.get_active_enemy(screen._encounter_state).id == "gloom_wraith", "The prototype enemy must be registered with the encounter resolver")

	screen._rng.seed = 20261211
	screen._on_stance_pressed(SpinStyleResolver.ATTACK)
	assert(not screen._spin_button.disabled, "Selecting a stance enables SPIN")
	await screen._on_spin_pressed()
	assert(screen._spin_count == 1, "Pressing SPIN must resolve one spin")
	assert(not screen._encounter_state.cascade_active, "Enemy encounter cascade transaction must close after the full cascade")
	assert(screen._enemy_hp == EnemyEncounterResolver.get_active_enemy(screen._encounter_state).hp or screen._encounter_state.encounter_complete, "Displayed enemy HP must follow encounter state")
	assert(SpinEngine.is_valid_board(screen._board), "The board must remain valid after spin and cascades")
	assert(SpinEngine.is_valid_board(screen._last_spin_result_board), "The slot reels must produce a valid 6x6 random result")
	assert(screen._last_spin_result_board != board_before_spin, "SPIN must generate a fresh reel result rather than rearrange the old gems")
	for reel_cells in screen._slot_reel_cells:
		for reel_row in range(reel_cells.size()):
			assert(is_equal_approx(reel_cells[reel_row].position.y, float(reel_row - 1) * screen._reel_cell_pitch), "All reels must finish aligned on the same cell pitch")
	assert(SpinEngine.find_groups(screen._board).is_empty(), "All matches and cascades must resolve before SPIN completes")
	assert(screen._enemy_hp >= 0 and screen._enemy_hp <= screen.STARTING_ENEMY_HP, "Enemy HP must stay within bounds")
	assert(screen._player_state.hp >= 0 and screen._player_state.hp <= screen.STARTING_HP, "Player HP must stay within bounds")
	assert(not screen._result_label.text.is_empty(), "A spin must report its result")
	assert(screen._player_state.hp < screen.STARTING_HP or screen._player_state.shield > 0, "Enemy retaliates after a successful match unless defeated")

	screen.queue_free()
	print("PLAYABLE_SPIN_SCREEN_TESTS_PASSED")
	quit(0)
