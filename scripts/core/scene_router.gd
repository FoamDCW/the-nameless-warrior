extends Node
## Coordinates scene changes without owning gameplay or profile state.

signal scene_change_started(target_path: String)
signal scene_changed(target_path: String)
signal scene_change_failed(target_path: String, error_code: int)

var _is_transitioning: bool = false


func change_to(scene_path: String) -> Error:
	if _is_transitioning:
		return ERR_BUSY

	if scene_path.is_empty() or not ResourceLoader.exists(scene_path, "PackedScene"):
		scene_change_failed.emit(scene_path, ERR_FILE_NOT_FOUND)
		return ERR_FILE_NOT_FOUND

	var packed_scene: PackedScene = load(scene_path) as PackedScene
	if packed_scene == null:
		scene_change_failed.emit(scene_path, ERR_CANT_OPEN)
		return ERR_CANT_OPEN

	var current_scene: Node = get_tree().current_scene
	if current_scene != null and current_scene.scene_file_path == scene_path:
		return OK

	_is_transitioning = true
	var result: Error = get_tree().change_scene_to_packed(packed_scene)
	if result != OK:
		_is_transitioning = false
		scene_change_failed.emit(scene_path, result)
		return result

	scene_change_started.emit(scene_path)
	_finish_transition.call_deferred(scene_path)
	return OK


func is_transitioning() -> bool:
	return _is_transitioning


func _finish_transition(scene_path: String) -> void:
	await get_tree().process_frame
	_is_transitioning = false
	scene_changed.emit(scene_path)
