extends Node
## Keeps application lifecycle handling available while the SceneTree is paused.

signal application_paused
signal application_resumed

var is_application_paused: bool = false


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			_handle_application_paused()
		NOTIFICATION_APPLICATION_RESUMED:
			_handle_application_resumed()


func _handle_application_paused() -> void:
	if is_application_paused:
		return

	is_application_paused = true
	application_paused.emit()
	get_tree().paused = true


func _handle_application_resumed() -> void:
	if not is_application_paused:
		return

	get_tree().paused = false
	is_application_paused = false
	application_resumed.emit()
