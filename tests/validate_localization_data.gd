extends SceneTree

const REQUIRED_KEYS: Array[String] = [
	"game_title",
	"tagline",
	"foundation_label",
	"language_label",
	"language_english",
	"language_thai",
	"status_label",
	"gameplay_notice",
	"footer_label",
]


func _initialize() -> void:
	var file := FileAccess.open("res://localization/ui_strings.json", FileAccess.READ)
	if file == null:
		push_error("Cannot open localization JSON.")
		quit(1)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Localization JSON root must be an object.")
		quit(1)
		return

	var data: Dictionary = parsed
	var expected_locales: Array[String] = ["en", "th"]
	if data.size() != expected_locales.size():
		push_error("Expected exactly English and Thai locales.")
		quit(1)
		return

	var english: Dictionary = data.get("en", {})
	var thai: Dictionary = data.get("th", {})
	if english.is_empty() or thai.is_empty():
		push_error("Both English and Thai dictionaries must exist.")
		quit(1)
		return

	if english.size() != thai.size():
		push_error("English and Thai key sets must have equal size.")
		quit(1)
		return

	for key in REQUIRED_KEYS:
		if not english.has(key) or not thai.has(key):
			push_error("Missing required translation key: " + key)
			quit(1)
			return
		if str(english[key]).strip_edges().is_empty():
			push_error("English translation is empty: " + key)
			quit(1)
			return
		if str(thai[key]).strip_edges().is_empty():
			push_error("Thai translation is empty: " + key)
			quit(1)
			return

	for key in english.keys():
		if not thai.has(key):
			push_error("Thai translation is missing key: " + str(key))
			quit(1)
			return
	for key in thai.keys():
		if not english.has(key):
			push_error("English translation is missing key: " + str(key))
			quit(1)
			return

	print("PASS: English and Thai localization data are valid and complete.")
	quit(0)
