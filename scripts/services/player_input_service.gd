extends Node
## Defines stable input actions shared by keyboard and Android touch controls.

const ACTION_BINDINGS: Dictionary = {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE, KEY_W, KEY_UP],
	"dodge": [KEY_SHIFT, KEY_X],
	"attack": [KEY_J, KEY_Z],
}


func _ready() -> void:
	for action_name in ACTION_BINDINGS:
		_ensure_action(action_name, ACTION_BINDINGS[action_name])


func _ensure_action(action_name: String, key_codes: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key_code in key_codes:
		var event := InputEventKey.new()
		event.physical_keycode = key_code
		if not InputMap.action_has_event(action_name, event):
			InputMap.action_add_event(action_name, event)
