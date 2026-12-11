extends Node
class_name LocalSaveService
## Versioned offline save storage. Gameplay systems own the payload schema.

const SCHEMA_VERSION: int = 1
const SAVE_PATH: String = "user://profile_save.json"


static func save_game(payload: Dictionary, path: String = SAVE_PATH) -> Dictionary:
	if not _is_json_value(payload):
		return {"ok": false, "error": "save_payload_not_json_safe"}

	var envelope := {
		"schema_version": SCHEMA_VERSION,
		"payload": payload.duplicate(true),
	}
	var temp_path := path + ".tmp"
	var backup_path := path + ".bak"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "save_temp_open_failed"}
	file.store_string(JSON.stringify(envelope))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return {"ok": false, "error": "save_write_failed"}

	var absolute_path := ProjectSettings.globalize_path(path)
	var absolute_temp := ProjectSettings.globalize_path(temp_path)
	var absolute_backup := ProjectSettings.globalize_path(backup_path)
	var had_previous := FileAccess.file_exists(path)
	if had_previous:
		DirAccess.remove_absolute(absolute_backup)
		var backup_error := DirAccess.rename_absolute(absolute_path, absolute_backup)
		if backup_error != OK:
			DirAccess.remove_absolute(absolute_temp)
			return {"ok": false, "error": "save_backup_failed"}

	var commit_error := DirAccess.rename_absolute(absolute_temp, absolute_path)
	if commit_error != OK:
		if had_previous:
			DirAccess.rename_absolute(absolute_backup, absolute_path)
		DirAccess.remove_absolute(absolute_temp)
		return {"ok": false, "error": "save_commit_failed"}

	if had_previous:
		DirAccess.remove_absolute(absolute_backup)
	return {"ok": true, "schema_version": SCHEMA_VERSION}


static func load_game(path: String = SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "save_not_found"}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "save_open_failed"}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return {"ok": false, "error": "save_json_invalid"}
	if int(parsed.get("schema_version", -1)) != SCHEMA_VERSION:
		return {"ok": false, "error": "save_schema_version_unsupported"}
	var payload: Variant = parsed.get("payload", null)
	if not payload is Dictionary or not _is_json_value(payload):
		return {"ok": false, "error": "save_payload_invalid"}
	return {"ok": true, "schema_version": SCHEMA_VERSION, "payload": payload.duplicate(true)}


static func delete_game(path: String = SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": true, "already_missing": true}
	var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if error != OK:
		return {"ok": false, "error": "save_delete_failed"}
	return {"ok": true}


static func _is_json_value(value: Variant) -> bool:
	if value == null or value is bool or value is int or value is String:
		return true
	if value is float:
		return is_finite(value)
	if value is Array:
		for item in value:
			if not _is_json_value(item):
				return false
		return true
	if value is Dictionary:
		for key in value:
			if not key is String or not _is_json_value(value[key]):
				return false
		return true
	return false
