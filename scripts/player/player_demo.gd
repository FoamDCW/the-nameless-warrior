extends Node2D
## Small, device-testable arena for the player foundation and action-input demo.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const TOUCH_CONTROLS_SCENE: PackedScene = preload("res://scenes/ui/player_touch_controls.tscn")

var _player: CharacterBody2D
var _title_label: Label
var _state_label: Label
var _hint_label: Label
var _action_label: Label
var _attack_label: Label
var _attack_feedback_timer: Timer
var _combat_label: Label
var _combat_controller: Node
var _back_button: Button


func _ready() -> void:
	_build_world()
	_build_hud()
	_player.state_changed.connect(_on_player_state_changed)
	_player.dodge_requested.connect(_on_dodge_requested)
	_player.attack_requested.connect(_on_attack_requested)
	_combat_controller = _player.get_node("CombatController")
	_combat_controller.phase_changed.connect(_on_combat_phase_changed)
	Localizer.locale_changed.connect(_refresh_text)
	_refresh_text()
	print("PLAYER_DEMO_READY")


func _build_world() -> void:
	var background := Polygon2D.new()
	background.name = "ArenaBackground"
	background.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(720, 0), Vector2(720, 1280), Vector2(0, 1280)
	])
	background.color = Color("#100d18")
	background.z_index = -20
	add_child(background)

	_add_wall("LeftBoundary", Vector2(12, 870))
	_add_wall("RightBoundary", Vector2(708, 870))

	var floor_body := StaticBody2D.new()
	floor_body.name = "ArenaFloor"
	floor_body.position = Vector2(360, 1090)
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	add_child(floor_body)

	var floor_shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(720, 40)
	floor_shape.shape = rectangle
	floor_body.add_child(floor_shape)

	var floor_visual := Polygon2D.new()
	floor_visual.polygon = PackedVector2Array([
		Vector2(-360, -20), Vector2(360, -20),
		Vector2(360, 20), Vector2(-360, 20)
	])
	floor_visual.color = Color("#514052")
	floor_body.add_child(floor_visual)

	_player = PLAYER_SCENE.instantiate() as CharacterBody2D
	_player.name = "Player"
	_player.position = Vector2(360, 1010)
	add_child(_player)


func _add_wall(wall_name: String, wall_position: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.name = wall_name
	wall.position = wall_position
	wall.collision_layer = 1
	wall.collision_mask = 0
	add_child(wall)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(32, 400)
	collision.shape = shape
	wall.add_child(collision)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-16, -200), Vector2(16, -200),
		Vector2(16, 200), Vector2(-16, 200)
	])
	visual.color = Color("#292331")
	wall.add_child(visual)


func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "DemoHUD"
	canvas.layer = 5
	add_child(canvas)

	var hud := Control.new()
	hud.name = "HUD"
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ui_theme := Theme.new()
	var ui_font := load("res://assets/fonts/NotoSansThai.ttf") as Font
	if ui_font != null:
		ui_theme.default_font = ui_font
	hud.theme = ui_theme
	canvas.add_child(hud)

	_title_label = _make_label("player_demo_title", 28, Color("#e8d8b5"))
	_title_label.position = Vector2(24, 34)
	_title_label.size = Vector2(470, 58)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hud.add_child(_title_label)

	_back_button = Button.new()
	_back_button.name = "BackButton"
	_back_button.position = Vector2(520, 32)
	_back_button.size = Vector2(176, 62)
	_back_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_back_button.focus_mode = Control.FOCUS_ALL
	_back_button.z_index = 20
	_back_button.add_theme_font_size_override("font_size", 20)
	_back_button.add_theme_color_override("font_color", Color("#f0e5d1"))
	var back_style := StyleBoxFlat.new()
	back_style.bg_color = Color("#39303d")
	back_style.border_color = Color("#8e7447")
	back_style.set_border_width_all(2)
	back_style.set_corner_radius_all(10)
	_back_button.add_theme_stylebox_override("normal", back_style)
	_back_button.pressed.connect(_return_to_bootstrap)
	hud.add_child(_back_button)

	_state_label = _make_label("player_state_idle", 24, Color("#d2b77e"))
	_state_label.position = Vector2(24, 128)
	_state_label.size = Vector2(672, 48)
	_state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hud.add_child(_state_label)

	_hint_label = _make_label("player_demo_hint", 18, Color("#d4cbd8"))
	_hint_label.position = Vector2(24, 190)
	_hint_label.size = Vector2(672, 86)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_hint_label)

	_action_label = _make_label("player_demo_dodge_note", 15, Color("#9b91a3"))
	_action_label.position = Vector2(24, 286)
	_action_label.size = Vector2(672, 56)
	_action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_action_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_action_label)

	_attack_label = _make_label("player_demo_attack_hint", 16, Color("#d2b77e"))
	_attack_label.position = Vector2(24, 350)
	_attack_label.size = Vector2(672, 56)
	_attack_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_attack_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_attack_label)

	_combat_label = _make_label("combat_phase_idle", 18, Color("#c5a4d8"))
	_combat_label.name = "CombatStateLabel"
	_combat_label.position = Vector2(24, 420)
	_combat_label.size = Vector2(672, 48)
	hud.add_child(_combat_label)

	## Attack feedback is transient: show the classified input briefly, then
	## return the HUD to its neutral instruction so it cannot look stuck.
	_attack_feedback_timer = Timer.new()
	_attack_feedback_timer.name = "AttackFeedbackTimer"
	_attack_feedback_timer.one_shot = true
	_attack_feedback_timer.wait_time = 0.8
	_attack_feedback_timer.timeout.connect(_on_attack_feedback_timeout)
	add_child(_attack_feedback_timer)

	var touch_controls := TOUCH_CONTROLS_SCENE.instantiate() as Control
	touch_controls.name = "TouchControls"
	touch_controls.action_tapped.connect(_on_touch_action_tapped)
	hud.add_child(touch_controls)


func _make_label(key: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = key
	label.text = Localizer.get_text(key)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _refresh_text(_locale: String = "") -> void:
	_title_label.text = Localizer.get_text("player_demo_title")
	_back_button.text = Localizer.get_text("player_demo_back")
	_hint_label.text = Localizer.get_text("player_demo_hint")
	_action_label.text = Localizer.get_text("player_demo_dodge_note")
	if _combat_controller != null:
		_on_combat_phase_changed(_combat_controller.current_phase)
	if _attack_feedback_timer != null and _attack_feedback_timer.is_stopped():
		_attack_label.text = Localizer.get_text("player_demo_attack_hint")
	_refresh_state()


func _refresh_state() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var state_key: String = "player_state_" + str(_player.get_state_name()).to_lower()
	_state_label.text = Localizer.get_text(state_key)


func _on_player_state_changed(_previous_state: int, _current_state: int) -> void:
	_refresh_state()


func _on_touch_action_tapped(action: StringName) -> void:
	if action == &"dodge":
		_player.request_dodge()


func _on_dodge_requested() -> void:
	_action_label.text = Localizer.get_text("player_demo_dodge_received")


func _on_attack_requested(attack_kind: StringName) -> void:
	var key := "player_demo_attack_heavy" if attack_kind == &"heavy" else "player_demo_attack_quick"
	_attack_label.text = Localizer.get_text(key)
	_attack_feedback_timer.start()


func _on_combat_phase_changed(phase: int) -> void:
	var keys := ["combat_phase_idle", "combat_phase_startup", "combat_phase_active", "combat_phase_recovery"]
	if phase >= 0 and phase < keys.size():
		_combat_label.text = Localizer.get_text(keys[phase])


func _on_attack_feedback_timeout() -> void:
	_attack_label.text = Localizer.get_text("player_demo_attack_hint")


func _return_to_bootstrap() -> void:
	var result: Error = SceneRouter.change_to("res://scenes/core/bootstrap.tscn")
	if result != OK:
		push_error("Could not return to the main menu. SceneRouter error: %s" % error_string(result))
