extends Control
## First playable Spin screen. UI relays intent to the deterministic rules layer.

const GEM_SYMBOLS := ["R", "S", "E", "C"]
const GEM_COLORS := [
	Color("#a93643"),
	Color("#347eae"),
	Color("#3b9567"),
	Color("#c49a3d"),
]
const STARTING_HP := 100
const STARTING_ENEMY_HP := 240
const PROVISIONAL_ENEMY_DAMAGE := 18

var _rng := RandomNumberGenerator.new()
var _board: Array = []
var _board_cells: Array[Button] = []
var _slot_reel_cells: Array = []
var _slot_reel_symbol_ids: Array = []
var _last_spin_result_board: Array = []
var _reel_previous_wraps: Array = []
var _reel_cell_pitch: float = 81.0
var _reel_length: float = 567.0
var _gem_grid: HBoxContainer
var _reel_cell_size := Vector2(88, 76)
var _stance_buttons: Dictionary = {}
var _stance_group := ButtonGroup.new()
var _selected_stance: String = ""
var _style_state: Dictionary = SpinStyleTrialRules.create_state()
var _stack_labels: Dictionary = {}
var _stack_bars: Dictionary = {}
var _potion_button: Button
var _player_state: Dictionary = {}
var _enemy_hp: int = STARTING_ENEMY_HP
var _enemy_max_hp: int = STARTING_ENEMY_HP
var _encounter_state: Dictionary = {}
var _spin_count: int = 0
var _is_spinning: bool = false

var _title_label: Label
var _subtitle_label: Label
var _enemy_name_label: Label
var _enemy_tell_label: Label
var _enemy_hp_label: Label
var _enemy_hp_bar: ProgressBar
var _player_hp_label: Label
var _player_hp_bar: ProgressBar
var _shield_label: Label
var _stance_title_label: Label
var _spin_button: Button
var _restart_button: Button
var _result_label: Label
var _legend_label: Label
var _language_buttons: Dictionary = {}
var _effects_layer: Control


func _ready() -> void:
	_rng.randomize()
	var ui_theme := Theme.new()
	var ui_font := load("res://assets/fonts/NotoSansThai.ttf") as Font
	if ui_font == null:
		push_error("Required UI font could not be loaded: Noto Sans Thai")
		return
	ui_theme.default_font = ui_font
	theme = ui_theme
	_player_state = {
		"hp": STARTING_HP,
		"max_hp": STARTING_HP,
		"shield": 0,
		"sapphire_guard": false,
		"stance_guard": false,
		"citrine_active": false,
		"defense": SpinStyleTrialConfig.PLAYER_BASE_DEFENSE,
	}
	_reset_encounter_state()
	_style_state = SpinStyleTrialRules.create_state()
	_board = SpinBoardGenerator.generate(_rng.randi())
	_build_ui()
	_apply_responsive_layout()
	get_viewport().size_changed.connect(_apply_responsive_layout)
	Localizer.locale_changed.connect(_refresh_text)
	_refresh_text()
	_render_board()
	_update_hud()
	print("SPIN_GAME_SCREEN_READY")


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#100d18")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.name = "GameScroll"
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 12.0
	scroll.offset_right = -12.0
	scroll.offset_top = 8.0
	scroll.offset_bottom = -8.0
	add_child(scroll)

	var content := VBoxContainer.new()
	content.name = "GameContent"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	_title_label = _make_label("game_title", 28, Color("#ead9b8"))
	content.add_child(_title_label)
	_subtitle_label = _make_label("game_subtitle", 14, Color("#b8adbd"))
	content.add_child(_subtitle_label)

	var enemy_panel := _make_panel()
	content.add_child(enemy_panel)
	var enemy_content := VBoxContainer.new()
	enemy_content.add_theme_constant_override("separation", 4)
	enemy_panel.add_child(enemy_content)
	_enemy_name_label = _make_label("enemy_name", 19, Color("#e4b5ad"))
	enemy_content.add_child(_enemy_name_label)
	_enemy_tell_label = _make_label("enemy_tell", 13, Color("#c4b6c8"))
	_enemy_tell_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	enemy_content.add_child(_enemy_tell_label)
	_enemy_hp_bar = ProgressBar.new()
	_enemy_hp_bar.custom_minimum_size = Vector2(0, 18)
	_enemy_hp_bar.show_percentage = false
	enemy_content.add_child(_enemy_hp_bar)
	_enemy_hp_label = _make_label("enemy_hp", 13, Color("#e8d8b5"))
	enemy_content.add_child(_enemy_hp_label)

	var player_panel := _make_panel()
	content.add_child(player_panel)
	var player_content := VBoxContainer.new()
	player_content.add_theme_constant_override("separation", 4)
	player_panel.add_child(player_content)
	_player_hp_label = _make_label("player_hp", 15, Color("#d4e4d1"))
	player_content.add_child(_player_hp_label)
	_player_hp_bar = ProgressBar.new()
	_player_hp_bar.custom_minimum_size = Vector2(0, 16)
	_player_hp_bar.show_percentage = false
	player_content.add_child(_player_hp_bar)
	_shield_label = _make_label("shield_value", 13, Color("#9bc9e8"))
	player_content.add_child(_shield_label)

	var board_panel := _make_panel()
	content.add_child(board_panel)
	var board_content := VBoxContainer.new()
	board_content.add_theme_constant_override("separation", 8)
	board_panel.add_child(board_content)
	_legend_label = _make_label("board_legend", 13, Color("#c8bdcc"))
	board_content.add_child(_legend_label)
	_gem_grid = HBoxContainer.new()
	_gem_grid.name = "GemBoard"
	_gem_grid.alignment = BoxContainer.ALIGNMENT_CENTER
	_gem_grid.add_theme_constant_override("separation", 5)
	board_content.add_child(_gem_grid)
	_board_cells.resize(SpinEngine.BOARD_WIDTH * SpinEngine.BOARD_HEIGHT)
	_slot_reel_cells.clear()
	_slot_reel_symbol_ids.clear()
	for x in range(SpinEngine.BOARD_WIDTH):
		var reel := Control.new()
		reel.name = "Reel_%d" % x
		reel.custom_minimum_size = Vector2(88, 481)
		reel.size = reel.custom_minimum_size
		reel.clip_contents = true
		_gem_grid.add_child(reel)
		var reel_cells: Array[Button] = []
		var reel_symbol_ids: Array[int] = []
		for reel_row in range(SpinEngine.BOARD_HEIGHT + 1):
			var cell := Button.new()
			cell.custom_minimum_size = Vector2(88, 76)
			cell.size = Vector2(88, 76)
			cell.position = Vector2(0, float(reel_row - 1) * 81.0)
			cell.focus_mode = Control.FOCUS_NONE
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.add_theme_font_size_override("font_size", 27)
			cell.add_theme_color_override("font_color", Color.WHITE)
			reel.add_child(cell)
			reel_cells.append(cell)
			reel_symbol_ids.append(_rng.randi_range(0, GEM_SYMBOLS.size() - 1))
			if reel_row > 0:
				_board_cells[(reel_row - 1) * SpinEngine.BOARD_WIDTH + x] = cell
		_slot_reel_cells.append(reel_cells)
		_slot_reel_symbol_ids.append(reel_symbol_ids)

	_stance_title_label = _make_label("stance_title", 17, Color("#e8d8b5"))
	content.add_child(_stance_title_label)
	var stance_row := HBoxContainer.new()
	stance_row.add_theme_constant_override("separation", 6)
	content.add_child(stance_row)
	for stance in [SpinStyleResolver.ATTACK, SpinStyleResolver.DEFENSE, SpinStyleResolver.RECOVERY]:
		var stance_button := Button.new()
		stance_button.name = "Stance_" + stance
		stance_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stance_button.custom_minimum_size = Vector2(0, 54)
		stance_button.toggle_mode = true
		stance_button.button_group = _stance_group
		stance_button.add_theme_font_size_override("font_size", 15)
		stance_button.pressed.connect(_on_stance_pressed.bind(stance))
		stance_row.add_child(stance_button)
		_stance_buttons[stance] = stance_button

	var stack_panel := VBoxContainer.new()
	stack_panel.name = "StackGauges"
	stack_panel.add_theme_constant_override("separation", 3)
	content.add_child(stack_panel)
	for stack_id in SpinStyleResolver.STACK_IDS:
		var stack_label := _make_label("stack_" + stack_id, 13, Color("#d7c6a5"))
		stack_panel.add_child(stack_label)
		_stack_labels[stack_id] = stack_label
		var stack_bar := ProgressBar.new()
		stack_bar.name = "StackBar_" + stack_id
		stack_bar.custom_minimum_size = Vector2(0, 10)
		stack_bar.show_percentage = false
		stack_panel.add_child(stack_bar)
		_stack_bars[stack_id] = stack_bar
	_potion_button = Button.new()
	_potion_button.name = "PotionButton"
	_potion_button.custom_minimum_size = Vector2(0, 46)
	_potion_button.pressed.connect(_on_potion_pressed)
	content.add_child(_potion_button)

	_spin_button = Button.new()
	_spin_button.name = "SpinButton"
	_spin_button.custom_minimum_size = Vector2(0, 76)
	_spin_button.add_theme_font_size_override("font_size", 28)
	_spin_button.add_theme_color_override("font_color", Color("#fff3d7"))
	_spin_button.add_theme_stylebox_override("normal", _button_style(Color("#78572f"), Color("#d4b77b")))
	_spin_button.add_theme_stylebox_override("hover", _button_style(Color("#98713c"), Color("#f0d69c")))
	_spin_button.pressed.connect(_on_spin_pressed)
	content.add_child(_spin_button)

	_result_label = _make_label("result_ready", 14, Color("#e3d6bf"))
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_label.custom_minimum_size = Vector2(0, 44)
	content.add_child(_result_label)

	_restart_button = Button.new()
	_restart_button.custom_minimum_size = Vector2(0, 54)
	_restart_button.add_theme_font_size_override("font_size", 17)
	_restart_button.pressed.connect(_restart_encounter)
	_restart_button.hide()
	content.add_child(_restart_button)

	var language_row := HBoxContainer.new()
	language_row.alignment = BoxContainer.ALIGNMENT_CENTER
	language_row.add_theme_constant_override("separation", 10)
	content.add_child(language_row)
	for locale in ["en", "th"]:
		var language_button := Button.new()
		language_button.custom_minimum_size = Vector2(110, 42)
		language_button.pressed.connect(_set_locale.bind(locale))
		language_row.add_child(language_button)
		_language_buttons[locale] = language_button

	# A viewport-level overlay lets burst particles escape the clipped reel cells.
	_effects_layer = Control.new()
	_effects_layer.name = "GemEffectsLayer"
	_effects_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_effects_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effects_layer.z_index = 100
	add_child(_effects_layer)


func _apply_responsive_layout(viewport_width: float = -1.0) -> void:
	if _gem_grid == null or _slot_reel_cells.size() != SpinEngine.BOARD_WIDTH:
		return
	var width := viewport_width if viewport_width > 0.0 else get_viewport_rect().size.x
	if width <= 0.0:
		return
	const SIDE_MARGIN := 24.0
	const COLUMN_GAP := 4.0
	var available_width := maxf(1.0, width - SIDE_MARGIN)
	var cell_width := minf(88.0, (available_width - COLUMN_GAP * float(SpinEngine.BOARD_WIDTH - 1)) / float(SpinEngine.BOARD_WIDTH))
	cell_width = maxf(36.0, cell_width)
	var cell_height := cell_width * (76.0 / 88.0)
	var cell_pitch := cell_height + 5.0
	_reel_cell_size = Vector2(cell_width, cell_height)
	_reel_cell_pitch = cell_pitch
	_reel_length = cell_pitch * float(SpinEngine.BOARD_HEIGHT + 1)
	_gem_grid.add_theme_constant_override("separation", int(COLUMN_GAP))
	for x in range(SpinEngine.BOARD_WIDTH):
		var reel: Control = _gem_grid.get_child(x)
		reel.custom_minimum_size = Vector2(cell_width, cell_pitch * float(SpinEngine.BOARD_HEIGHT))
		reel.size = reel.custom_minimum_size
		for reel_row in range(_slot_reel_cells[x].size()):
			var cell: Button = _slot_reel_cells[x][reel_row]
			cell.custom_minimum_size = _reel_cell_size
			cell.size = _reel_cell_size
			cell.position = Vector2(0.0, float(reel_row - 1) * cell_pitch)
			cell.add_theme_font_size_override("font_size", clampi(roundi(cell_width * 0.31), 13, 27))


func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#211b2a")
	style.border_color = Color("#594a3d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_label(key: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = key
	label.text = Localizer.get_text(key)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _on_stance_pressed(stance: String) -> void:
	if _is_spinning:
		return
	if bool(_style_state.get("potion_armed", false)) and stance != SpinStyleResolver.RECOVERY:
		return
	_selected_stance = stance
	_refresh_ui_state()


func _on_spin_pressed() -> void:
	if _is_spinning or _selected_stance.is_empty() or _enemy_hp <= 0 or int(_player_state.hp) <= 0:
		return
	_is_spinning = true
	_spin_count += 1
	# Each SPIN produces a fresh random 6x6 reel result; all six reels spin together.
	_board = _generate_spin_result_board()
	_last_spin_result_board = _board.duplicate(true)
	_refresh_ui_state()
	await _animate_slot_spin()

	var initial_groups := SpinEngine.find_groups(_board)
	var refill_values := _make_refill_values(SpinEngine.BOARD_WIDTH * SpinEngine.BOARD_HEIGHT * CascadeResolver.MAX_CASCADES)
	var cascade_result := CascadeResolver.resolve(_board, refill_values)
	if not bool(cascade_result.get("ok", false)) and str(cascade_result.get("error", "")) != "max_cascades_reached":
		_result_label.text = Localizer.get_text("spin_error")
		_is_spinning = false
		_refresh_ui_state()
		return

	var cascade_started := EnemyEncounterResolver.begin_cascade(_encounter_state)
	if not bool(cascade_started.get("ok", false)):
		_result_label.text = Localizer.get_text("spin_error")
		_is_spinning = false
		_refresh_ui_state()
		return
	_encounter_state = cascade_started.state

	var all_spin_groups: Array[Dictionary] = []
	for step in cascade_result.steps:
		for group in step.groups:
			all_spin_groups.append(group)
	var trial_effect := SpinStyleTrialRules.resolve(all_spin_groups, _selected_stance, _style_state, _player_state)
	if not bool(trial_effect.get("ok", false)):
		_result_label.text = Localizer.get_text("spin_error")
		_is_spinning = false
		_refresh_ui_state()
		return
	_style_state = trial_effect.style_state
	_player_state = trial_effect.player_state
	var total_damage := int(trial_effect.damage)
	var total_healing := int(trial_effect.healing)
	var total_shield := 0
	var total_groups := 0
	var total_cleared := 0

	for step in cascade_result.steps:
		var groups: Array[Dictionary] = step.groups
		total_groups += groups.size()
		total_cleared += int(step.cleared_count)
		_board = step.board_before
		_render_board()
		await _animate_match_groups(groups)
		_board = step.board_after
		_render_board()
		await _animate_cascade_drop()


	_board = cascade_result.board
	if _enemy_hp > 0 and total_damage > 0:
		var encounter_hit := EnemyEncounterResolver.apply_cascade_damage(_encounter_state, total_damage)
		if bool(encounter_hit.get("ok", false)):
			_encounter_state = encounter_hit.state
			var active_enemy := EnemyEncounterResolver.get_active_enemy(_encounter_state)
			_enemy_hp = int(active_enemy.get("hp", 0))
			total_damage = int(encounter_hit.get("damage_applied", 0))
	var cascade_finished := EnemyEncounterResolver.finish_cascade(_encounter_state)
	if bool(cascade_finished.get("ok", false)):
		_encounter_state = cascade_finished.state
		if bool(cascade_finished.get("encounter_complete", false)):
			_enemy_hp = 0
		else:
			var next_enemy: Dictionary = cascade_finished.get("active_enemy", {})
			_enemy_hp = int(next_enemy.get("hp", 0))
			_enemy_max_hp = int(next_enemy.get("max_hp", STARTING_ENEMY_HP))
	var attack_summary := {"incoming_damage": 0, "shield_absorbed": 0, "hp_damage": 0, "reflected_damage": 0}
	if EnemyEncounterResolver.can_enemy_retaliate(_encounter_state):
		# The enemy retaliates after every spin; a successful Defense match can
		# reduce this hit and reflect half of it back after the enemy attacks.
		attack_summary = SpinStyleTrialRules.apply_enemy_attack(_player_state, PROVISIONAL_ENEMY_DAMAGE)
		_player_state = attack_summary.player_state
		var reflected_damage := int(attack_summary.get("reflected_damage", 0))
		if reflected_damage > 0:
			var counter_hit := EnemyEncounterResolver.apply_counter_damage(_encounter_state, reflected_damage)
			if bool(counter_hit.get("ok", false)):
				_encounter_state = counter_hit.state
				if bool(counter_hit.get("encounter_complete", false)):
					_enemy_hp = 0
				else:
					var counter_target: Dictionary = counter_hit.get("active_enemy", {})
					_enemy_hp = int(counter_target.get("hp", 0))
					_enemy_max_hp = int(counter_target.get("max_hp", STARTING_ENEMY_HP))

	if initial_groups.is_empty():
		_result_label.text = Localizer.get_text("result_no_match") % [
			int(attack_summary.incoming_damage),
			int(attack_summary.shield_absorbed),
			int(attack_summary.hp_damage)
		]
	else:
		_result_label.text = Localizer.get_text("result_match") % [
			total_groups,
			cascade_result.steps.size(),
			total_cleared,
			total_damage,
			total_healing,
			total_shield,
			int(attack_summary.incoming_damage),
			int(attack_summary.shield_absorbed),
			int(attack_summary.hp_damage)
		]

	if int(attack_summary.get("reflected_damage", 0)) > 0:
		_result_label.text += "\n" + (Localizer.get_text("result_reflected") % [int(attack_summary.reflected_damage)])
	if _enemy_hp <= 0:
		_result_label.text += "\n" + Localizer.get_text("result_enemy_defeated")
	if int(_player_state.hp) <= 0:
		_result_label.text += "\n" + Localizer.get_text("result_player_defeated")
	_render_board()
	_update_hud()
	_is_spinning = false
	_refresh_ui_state()


func _animate_slot_spin() -> void:
	# Tween interpolation updates every rendered frame while preserving the approved 0.6s spin.
	var cell_pitch := _reel_cell_pitch
	const SPIN_DURATION := 0.6
	var reel_length := cell_pitch * float(SpinEngine.BOARD_HEIGHT + 1)
	var total_distance := reel_length * 5.0
	var previous_wraps: Array = []
	for x in range(SpinEngine.BOARD_WIDTH):
		var wraps_for_reel: Array[int] = []
		for reel_row in range(SpinEngine.BOARD_HEIGHT + 1):
			wraps_for_reel.append(0)
			var cell: Button = _slot_reel_cells[x][reel_row]
			var gem_id := _rng.randi_range(0, GEM_SYMBOLS.size() - 1)
			if reel_row > 0:
				gem_id = int(_board[reel_row - 1][x])
			_slot_reel_symbol_ids[x][reel_row] = gem_id
			_set_reel_cell_gem(cell, gem_id)
		previous_wraps.append(wraps_for_reel)
	_reel_previous_wraps = previous_wraps
	_reel_cell_pitch = cell_pitch
	_reel_length = reel_length
	var tween := create_tween()
	# Fast pickup, sustained rotation, then a sharp but smooth landing.
	tween.tween_method(_set_reel_scroll_offset, 0.0, total_distance * 0.06, SPIN_DURATION * 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_method(_set_reel_scroll_offset, total_distance * 0.06, total_distance * 0.82, SPIN_DURATION * 0.75)
	tween.tween_method(_set_reel_scroll_offset, total_distance * 0.82, total_distance, SPIN_DURATION * 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished
	for x in range(SpinEngine.BOARD_WIDTH):
		for reel_row in range(SpinEngine.BOARD_HEIGHT + 1):
			var cell: Button = _slot_reel_cells[x][reel_row]
			cell.position.y = float(reel_row - 1) * cell_pitch
	_render_board()
	var stop_tween := create_tween().set_parallel(true)
	for cell in _board_cells:
		cell.scale = Vector2(1.07, 0.94)
		cell.modulate = Color(1.35, 1.25, 1.05, 1.0)
		stop_tween.tween_property(cell, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		stop_tween.parallel().tween_property(cell, "modulate", Color.WHITE, 0.16).set_trans(Tween.TRANS_SINE)
	await stop_tween.finished


func _set_reel_scroll_offset(offset: float) -> void:
	for x in range(SpinEngine.BOARD_WIDTH):
		var reel_cells: Array = _slot_reel_cells[x]
		for reel_row in range(SpinEngine.BOARD_HEIGHT + 1):
			var base_y := float(reel_row - 1) * _reel_cell_pitch
			var wrapped_distance := base_y + offset + _reel_cell_pitch
			var wraps := int(floor(wrapped_distance / _reel_length))
			var cell: Button = reel_cells[reel_row]
			cell.position.y = fposmod(wrapped_distance, _reel_length) - _reel_cell_pitch
			if wraps != int(_reel_previous_wraps[x][reel_row]):
				var gem_id := _rng.randi_range(0, GEM_SYMBOLS.size() - 1)
				_slot_reel_symbol_ids[x][reel_row] = gem_id
				_set_reel_cell_gem(cell, gem_id)
				_reel_previous_wraps[x][reel_row] = wraps


func _set_reel_cell_gem(cell: Button, gem_id: int) -> void:
	cell.text = GEM_SYMBOLS[gem_id]
	var base := _button_style(GEM_COLORS[gem_id], GEM_COLORS[gem_id].lightened(0.32))
	cell.add_theme_stylebox_override("normal", base)
	cell.add_theme_stylebox_override("hover", base)
	cell.add_theme_stylebox_override("pressed", base)

func _generate_spin_result_board() -> Array:
	var result: Array = []
	for _y in range(SpinEngine.BOARD_HEIGHT):
		var row: Array[int] = []
		for _x in range(SpinEngine.BOARD_WIDTH):
			row.append(_rng.randi_range(SpinEngine.GemColor.RUBY, SpinEngine.GemColor.CITRINE))
		result.append(row)
	return result


func _animate_match_groups(groups: Array[Dictionary]) -> void:
	var matched_cells: Array[Button] = []
	var match_strengths: Dictionary = {}
	var flash_tween := create_tween().set_parallel(true)
	for group in groups:
		var group_size: int = group.get("cells", []).size()
		for position in group.cells:
			var cell: Button = _board_cells[position.y * SpinEngine.BOARD_WIDTH + position.x]
			if not matched_cells.has(cell):
				matched_cells.append(cell)
				match_strengths[cell] = group_size
			else:
				match_strengths[cell] = maxi(int(match_strengths[cell]), group_size)
			cell.scale = Vector2.ONE
			cell.rotation = 0.0
			cell.modulate = Color(2.2, 1.9, 1.45, 1.0)
			flash_tween.tween_property(cell, "scale", Vector2(1.24, 1.24), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			flash_tween.parallel().tween_property(cell, "rotation", deg_to_rad(5.0), 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			flash_tween.parallel().tween_property(cell, "modulate", Color(2.8, 2.5, 1.9, 1.0), 0.12)
	await flash_tween.finished
	var pulse_tween := create_tween().set_parallel(true)
	for cell in matched_cells:
		pulse_tween.tween_property(cell, "scale", Vector2(1.10, 1.10), 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		pulse_tween.parallel().tween_property(cell, "modulate", Color(1.5, 1.8, 2.2, 1.0), 0.09)
	await pulse_tween.finished

	# Burst strength is visual-only and follows the largest matched group touching each gem.
	for cell in matched_cells:
		var cell_index := _board_cells.find(cell)
		var row := int(cell_index / SpinEngine.BOARD_WIDTH)
		var column := cell_index % SpinEngine.BOARD_WIDTH
		_spawn_gem_burst(cell, int(_board[row][column]), int(match_strengths[cell]))
	await get_tree().create_timer(0.06).timeout

	var clear_tween := create_tween().set_parallel(true)
	for cell in matched_cells:
		clear_tween.tween_property(cell, "scale", Vector2.ZERO, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		clear_tween.parallel().tween_property(cell, "rotation", deg_to_rad(-12.0), 0.18)
		clear_tween.parallel().tween_property(cell, "modulate", Color(2.0, 1.5, 1.0, 0.0), 0.18)
	await clear_tween.finished


func _spawn_gem_burst(cell: Control, gem_id: int, match_size: int) -> void:
	if not is_instance_valid(_effects_layer):
		return
	# Dark-fantasy impact: a shadowed core, restrained gem light, fractured crystal shards,
	# and broken rune marks. This is presentation only; it never changes combat values.
	var base_color: Color = GEM_COLORS[gem_id]
	var glow_color: Color = base_color.lightened(0.18)
	var shadow_color: Color = base_color.darkened(0.58)
	var global_center := cell.get_global_rect().get_center()
	var local_center: Vector2 = _effects_layer.get_global_transform_with_canvas().affine_inverse() * global_center
	var shard_count := 4 if match_size <= 3 else (6 if match_size == 4 else 8)
	var burst_scale := 1.0 if match_size <= 3 else (1.22 if match_size == 4 else 1.48)
	var duration := 0.28 if match_size <= 3 else (0.34 if match_size == 4 else 0.40)

	# A dark seal sits behind the flash so the effect belongs to the game's occult world.
	var core := Panel.new()
	core.name = "GemShadowCore"
	core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	core.size = Vector2(18, 18)
	core.pivot_offset = core.size * 0.5
	core.position = local_center - core.pivot_offset
	var core_style := StyleBoxFlat.new()
	core_style.bg_color = Color(0.035, 0.025, 0.055, 0.88)
	core_style.border_color = shadow_color
	core_style.set_border_width_all(2)
	core_style.set_corner_radius_all(9)
	core.add_theme_stylebox_override("panel", core_style)
	_effects_layer.add_child(core)
	var core_tween := create_tween().set_parallel(true)
	core_tween.tween_property(core, "scale", Vector2(2.0, 2.0) * burst_scale, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	core_tween.tween_property(core, "modulate", Color(1, 1, 1, 0), duration)
	core_tween.chain().tween_callback(core.queue_free)

	# Broken concentric rune rings replace the generic bright arcade explosion.
	for ring_index in range(2):
		var ring := Panel.new()
		ring.name = "GemRuneRing"
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ring_size := 12.0 + float(ring_index) * 8.0
		ring.size = Vector2(ring_size, ring_size)
		ring.pivot_offset = ring.size * 0.5
		ring.position = local_center - ring.pivot_offset
		var ring_style := StyleBoxFlat.new()
		ring_style.bg_color = Color(0, 0, 0, 0)
		ring_style.border_color = glow_color if ring_index == 0 else shadow_color.lightened(0.12)
		ring_style.set_border_width_all(1 if ring_index == 0 else 2)
		ring_style.set_corner_radius_all(20)
		ring.add_theme_stylebox_override("panel", ring_style)
		_effects_layer.add_child(ring)
		var ring_tween := create_tween().set_parallel(true)
		var ring_factor := 2.2 if ring_index == 0 else 1.65
		ring_tween.tween_property(ring, "scale", Vector2.ONE * ring_factor * burst_scale, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ring_tween.tween_property(ring, "rotation", 0.35 if ring_index == 0 else -0.28, duration)
		ring_tween.tween_property(ring, "modulate", Color(1, 1, 1, 0), duration)
		ring_tween.chain().tween_callback(ring.queue_free)

	# Angular fragments read as fractured gemstone rather than square confetti.
	for shard_index in range(shard_count):
		var shard := Polygon2D.new()
		shard.name = "GemCrystalShard"
		shard.polygon = PackedVector2Array([
			Vector2(0, -5), Vector2(2.2, -1), Vector2(0.8, 5), Vector2(-1.8, 1)
		])
		shard.color = glow_color if shard_index % 2 == 0 else base_color.darkened(0.12)
		shard.position = local_center
		shard.rotation = _rng.randf_range(-PI, PI)
		_effects_layer.add_child(shard)
		var angle := TAU * float(shard_index) / float(shard_count) + _rng.randf_range(-0.18, 0.18)
		var travel := _rng.randf_range(15.0, 26.0) * burst_scale
		var destination := local_center + Vector2.RIGHT.rotated(angle) * travel
		var shard_tween := create_tween().set_parallel(true)
		shard_tween.tween_property(shard, "position", destination, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		shard_tween.tween_property(shard, "rotation", shard.rotation + _rng.randf_range(-1.2, 1.2), duration)
		shard_tween.tween_property(shard, "scale", Vector2(0.15, 0.15), duration)
		shard_tween.tween_property(shard, "modulate", Color(1, 1, 1, 0), duration)
		shard_tween.chain().tween_callback(shard.queue_free)

	# Small radial rune cuts give the burst an ancient, deliberate visual language.
	for mark_index in range(4):
		var mark := ColorRect.new()
		mark.name = "GemRuneMark"
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.size = Vector2(2, 7)
		mark.pivot_offset = mark.size * 0.5
		mark.position = local_center - mark.pivot_offset
		mark.color = glow_color.darkened(0.08)
		var angle := TAU * float(mark_index) / 4.0 + 0.22
		mark.rotation = angle
		_effects_layer.add_child(mark)
		var mark_tween := create_tween().set_parallel(true)
		mark_tween.tween_property(mark, "position", local_center + Vector2.RIGHT.rotated(angle) * 23.0 * burst_scale - mark.pivot_offset, duration * 0.82)
		mark_tween.tween_property(mark, "modulate", Color(1, 1, 1, 0), duration * 0.82)
		mark_tween.chain().tween_callback(mark.queue_free)


func _animate_cascade_drop() -> void:
	# A staggered row rhythm gives the refill a falling, settling feel without moving the board as one block.
	var drop_tween := create_tween().set_parallel(true)
	for y in range(SpinEngine.BOARD_HEIGHT):
		for x in range(SpinEngine.BOARD_WIDTH):
			var cell: Button = _board_cells[y * SpinEngine.BOARD_WIDTH + x]
			cell.scale = Vector2(0.94, 0.72)
			cell.modulate = Color(1.35, 1.45, 1.7, 0.85)
			var delay := float(SpinEngine.BOARD_HEIGHT - 1 - y) * 0.018
			drop_tween.tween_property(cell, "scale", Vector2(1.0, 1.06), 0.15).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			drop_tween.parallel().tween_property(cell, "modulate", Color.WHITE, 0.18).set_delay(delay)
	await drop_tween.finished
	var settle_tween := create_tween().set_parallel(true)
	for cell in _board_cells:
		settle_tween.tween_property(cell, "scale", Vector2.ONE, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await settle_tween.finished


func _make_refill_values(count: int) -> Array[int]:
	var values: Array[int] = []
	for _index in range(count):
		values.append(_rng.randi_range(SpinEngine.GemColor.RUBY, SpinEngine.GemColor.CITRINE))
	return values


func _render_board() -> void:
	for y in range(SpinEngine.BOARD_HEIGHT):
		for x in range(SpinEngine.BOARD_WIDTH):
			var gem := int(_board[y][x])
			var cell := _board_cells[y * SpinEngine.BOARD_WIDTH + x]
			cell.text = GEM_SYMBOLS[gem]
			cell.scale = Vector2.ONE
			cell.rotation = 0.0
			cell.modulate = Color.WHITE
			var base := _button_style(GEM_COLORS[gem], GEM_COLORS[gem].lightened(0.32))
			cell.add_theme_stylebox_override("normal", base)
			cell.add_theme_stylebox_override("hover", base)
			cell.add_theme_stylebox_override("pressed", base)


func _update_hud() -> void:
	_enemy_hp_bar.max_value = _enemy_max_hp
	_enemy_hp_bar.value = _enemy_hp
	_enemy_hp_label.text = Localizer.get_text("enemy_hp") % [_enemy_hp, _enemy_max_hp]
	_player_hp_bar.max_value = STARTING_HP
	_player_hp_bar.value = int(_player_state.hp)
	_player_hp_label.text = Localizer.get_text("player_hp") % [int(_player_state.hp), STARTING_HP]
	_shield_label.text = Localizer.get_text("shield_value") % [int(_player_state.shield)]
	_refresh_stack_hud()
	_enemy_name_label.text = Localizer.get_text("enemy_name")
	_enemy_tell_label.text = Localizer.get_text("enemy_tell")
	_title_label.text = Localizer.get_text("game_title")
	_subtitle_label.text = Localizer.get_text("game_subtitle") % [_spin_count]


func _refresh_ui_state() -> void:
	_spin_button.disabled = _is_spinning or _selected_stance.is_empty() or _enemy_hp <= 0 or int(_player_state.hp) <= 0
	for stance in _stance_buttons:
		var stance_button: Button = _stance_buttons[stance]
		stance_button.disabled = _is_spinning or (bool(_style_state.get("potion_armed", false)) and stance != SpinStyleResolver.RECOVERY)
	for stance in _stance_buttons:
		var button: Button = _stance_buttons[stance]
		var stance_fill := Color("#6d512f") if stance == _selected_stance else Color("#332b3b")
		var stance_border := Color("#e3c58d") if stance == _selected_stance else Color("#66566c")
		var stance_style := _button_style(stance_fill, stance_border)
		button.add_theme_stylebox_override("normal", stance_style)
		button.add_theme_stylebox_override("pressed", stance_style)
		button.add_theme_stylebox_override("hover", stance_style)
	_spin_button.text = Localizer.get_text("spin_button")
	_potion_button.disabled = _is_spinning or _selected_stance != SpinStyleResolver.RECOVERY or bool(_style_state.get("potion_armed", false)) or int(_style_state.get("potions_remaining", 0)) <= 0
	_potion_button.text = Localizer.get_text("potion_button") % [int(_style_state.get("potions_remaining", 0))] + (" ✓" if bool(_style_state.get("potion_armed", false)) else "")
	if _enemy_hp <= 0 or int(_player_state.hp) <= 0:
		_restart_button.show()
	else:
		_restart_button.hide()


func _refresh_text(_locale: String = "") -> void:
	if not is_instance_valid(_title_label):
		return
	_title_label.text = Localizer.get_text("game_title")
	_subtitle_label.text = Localizer.get_text("game_subtitle") % [_spin_count]
	_enemy_name_label.text = Localizer.get_text("enemy_name")
	_enemy_tell_label.text = Localizer.get_text("enemy_tell")
	_stance_title_label.text = Localizer.get_text("stance_title")
	_legend_label.text = Localizer.get_text("board_legend")
	_spin_button.text = Localizer.get_text("spin_button")
	_restart_button.text = Localizer.get_text("restart_button")
	_stance_buttons[SpinStyleResolver.ATTACK].text = Localizer.get_text("style_attack")
	_stance_buttons[SpinStyleResolver.DEFENSE].text = Localizer.get_text("style_defense")
	_stance_buttons[SpinStyleResolver.RECOVERY].text = Localizer.get_text("style_recovery")
	_potion_button.text = Localizer.get_text("potion_button") % [int(_style_state.get("potions_remaining", 0))]
	_language_buttons["en"].text = Localizer.get_text("language_english")
	_language_buttons["th"].text = Localizer.get_text("language_thai")
	_update_hud()
	_refresh_ui_state()


func _on_potion_pressed() -> void:
	if _is_spinning or _selected_stance != SpinStyleResolver.RECOVERY:
		return
	var armed := SpinStyleTrialRules.arm_potion(_style_state, _selected_stance)
	if bool(armed.get("ok", false)):
		_style_state = armed.state
		_refresh_ui_state()
		_refresh_stack_hud()

func _refresh_stack_hud() -> void:
	if _stack_labels.is_empty():
		return
	var stacks: Dictionary = _style_state.get("stacks", {})
	for stack_id in SpinStyleResolver.STACK_IDS:
		var capacity := int(SpinStyleTrialConfig.STACK_CAPACITIES[stack_id])
		var current := int(stacks.get(stack_id, 0))
		_stack_labels[stack_id].text = Localizer.get_text("stack_" + stack_id) % [current, capacity]
		_stack_bars[stack_id].max_value = capacity
		_stack_bars[stack_id].value = current

func _set_locale(locale: String) -> void:
	Localizer.set_locale(locale)


func _reset_encounter_state() -> void:
	# Keep the existing prototype enemy values unchanged; this wires encounter ownership
	# without silently selecting a new balance baseline or inventing a roster.
	var definitions: Array[Dictionary] = [{
		"id": "gloom_wraith",
		"max_hp": STARTING_ENEMY_HP,
		"behavior": "fast_attacker",
		"attack_tell": "enemy_tell",
		"attack_intent": "enemy_attack",
		"physical_resistance": 0.0,
		"magic_resistance": 0.0,
		"is_boss": false,
	}]
	var created := EnemyEncounterResolver.create_encounter(definitions)
	if not bool(created.get("ok", false)):
		push_error("Could not initialize enemy encounter: " + str(created.get("error", "unknown")))
		_encounter_state = {}
		_enemy_hp = 0
		_enemy_max_hp = STARTING_ENEMY_HP
		return
	_encounter_state = created.state
	var active_enemy := EnemyEncounterResolver.get_active_enemy(_encounter_state)
	_enemy_hp = int(active_enemy.get("hp", STARTING_ENEMY_HP))
	_enemy_max_hp = int(active_enemy.get("max_hp", STARTING_ENEMY_HP))


func _restart_encounter() -> void:
	_player_state = {
		"hp": STARTING_HP,
		"max_hp": STARTING_HP,
		"shield": 0,
		"sapphire_guard": false,
		"stance_guard": false,
		"citrine_active": false,
		"defense": SpinStyleTrialConfig.PLAYER_BASE_DEFENSE,
	}
	_reset_encounter_state()
	_is_spinning = false
	_spin_count = 0
	_selected_stance = ""
	_style_state = SpinStyleTrialRules.create_state()
	for button in _stance_buttons.values():
		button.button_pressed = false
	_rng.randomize()
	_board = SpinBoardGenerator.generate(_rng.randi())
	_result_label.text = Localizer.get_text("result_ready")
	_render_board()
	_update_hud()
	_refresh_ui_state()
	print("SPIN_ENCOUNTER_RESTARTED")
