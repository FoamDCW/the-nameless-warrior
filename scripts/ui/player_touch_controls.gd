extends Control
## Optional touch overlay for player movement. Add this scene to a gameplay CanvasLayer.

signal action_tapped(action: StringName)

const BUTTON_SIZE := Vector2(104.0, 104.0)
const BUTTON_COLOR := Color(0.16, 0.13, 0.19, 0.88)
const BUTTON_TEXT_COLOR := Color(0.93, 0.87, 0.75, 1.0)

var _held_actions: Array[StringName] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	## The full-screen overlay and its layout containers must not intercept
	## taps intended for sibling HUD controls such as the Back button.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_control_group(["←", "→"], ["move_left", "move_right"], false)
	_build_control_group(["↑", "↻"], ["jump", "dodge"], true)


func _build_control_group(labels: Array, actions: Array, align_right: bool) -> void:
	var group := HBoxContainer.new()
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	group.add_theme_constant_override("separation", 12)
	group.anchor_top = 1.0
	group.anchor_bottom = 1.0
	if align_right:
		group.anchor_left = 1.0
		group.anchor_right = 1.0
		group.offset_left = -BUTTON_SIZE.x * 2.0 - 36.0
		group.offset_right = -24.0
	else:
		group.anchor_left = 0.0
		group.anchor_right = 0.0
		group.offset_left = 24.0
		group.offset_right = BUTTON_SIZE.x * 2.0 + 48.0
	group.offset_top = -BUTTON_SIZE.y - 28.0
	group.offset_bottom = -28.0
	add_child(group)

	for index in labels.size():
		var button := Button.new()
		button.text = labels[index]
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		button.custom_minimum_size = BUTTON_SIZE
		button.add_theme_font_size_override("font_size", 30)
		button.add_theme_color_override("font_color", BUTTON_TEXT_COLOR)
		var style := StyleBoxFlat.new()
		style.bg_color = BUTTON_COLOR
		style.border_color = Color("#8e7447")
		style.set_border_width_all(2)
		style.set_corner_radius_all(18)
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("pressed", style)
		var action: StringName = actions[index]
		var original_label: String = labels[index]
		button.button_down.connect(_press_action.bind(action, button, original_label))
		button.button_up.connect(_release_action.bind(action, button, original_label))
		group.add_child(button)


func _press_action(action: StringName, button: Button, original_label: String) -> void:
	if action == &"dodge":
		## Give immediate visual feedback on finger-down, then notify gameplay.
		button.text = "✓"
		action_tapped.emit(action)
		return
	if not _held_actions.has(action):
		_held_actions.append(action)
	Input.action_press(action)


func _release_action(action: StringName, button: Button, original_label: String) -> void:
	if action == &"dodge":
		button.text = original_label
		return
	Input.action_release(action)
	_held_actions.erase(action)


func _exit_tree() -> void:
	for action in _held_actions:
		Input.action_release(action)
	_held_actions.clear()
