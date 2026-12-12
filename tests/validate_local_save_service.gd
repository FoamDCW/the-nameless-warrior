extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	const TEST_PATH := "user://save_service_test.json"
	LocalSaveService.delete_game(TEST_PATH)
	var payload := {
		"profile": {"xp": 0, "level": 1, "gold": 0},
		"settings": {"locale": "th"},
		"equipment": {"weapon_id": "", "armor_id": ""},
	}
	var saved := LocalSaveService.save_game(payload, TEST_PATH)
	assert(saved.ok, "A JSON-safe payload must save successfully")
	var loaded := LocalSaveService.load_game(TEST_PATH)
	assert(loaded.ok, "A valid versioned save must load")
	assert(_json_values_equivalent(loaded.payload, payload), "Loaded payload must preserve the saved JSON data")

	var invalid_payload := {"node": Node.new()}
	var rejected := LocalSaveService.save_game(invalid_payload, TEST_PATH)
	assert(not rejected.ok and rejected.error == "save_payload_not_json_safe", "Godot objects must never enter persistent save data")

	var corrupt_file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	corrupt_file.store_string("{not-json")
	corrupt_file.close()
	var corrupt := LocalSaveService.load_game(TEST_PATH)
	assert(not corrupt.ok and corrupt.error == "save_json_invalid", "Corrupt save data must fail safely")

	var old_file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	old_file.store_string(JSON.stringify({"schema_version": 0, "payload": payload}))
	old_file.close()
	var old_version := LocalSaveService.load_game(TEST_PATH)
	assert(not old_version.ok and old_version.error == "save_schema_version_unsupported", "Unknown save versions must be rejected")

	assert(LocalSaveService.delete_game(TEST_PATH).ok, "Test save must be removable")
	print("LOCAL_SAVE_SERVICE_TESTS_PASSED")
	quit(0)



func _json_values_equivalent(left: Variant, right: Variant) -> bool:
	if (left is int or left is float) and (right is int or right is float):
		return is_equal_approx(float(left), float(right))
	if left is Dictionary and right is Dictionary:
		if left.size() != right.size():
			return false
		for key in left:
			if not right.has(key) or not _json_values_equivalent(left[key], right[key]):
				return false
		return true
	if left is Array and right is Array:
		if left.size() != right.size():
			return false
		for index in range(left.size()):
			if not _json_values_equivalent(left[index], right[index]):
				return false
		return true
	return typeof(left) == typeof(right) and left == right
