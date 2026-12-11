extends SceneTree

const REQUIRED_KEYS: Array[String] = [
	"game_title", "game_subtitle", "enemy_name", "enemy_tell", "enemy_hp",
	"player_hp", "shield_value", "board_legend", "stance_title",
	"stance_assault", "stance_guard", "stance_focus", "spin_button",
	"restart_button", "result_ready", "result_no_match", "result_match", "result_match_preview",
	"result_enemy_defeated", "result_player_defeated", "spin_error",
	"language_english", "language_thai",
]


func _initialize() -> void:
	var file := FileAccess.open("res://localization/ui_strings.json", FileAccess.READ)
	if file == null:
		push_error("Cannot open localization JSON.")
		quit(1)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or parsed.size() != 2:
		push_error("Localization JSON must contain exactly English and Thai dictionaries.")
		quit(1)
		return
	var english: Dictionary = parsed.get("en", {})
	var thai: Dictionary = parsed.get("th", {})
	if english.is_empty() or thai.is_empty() or english.size() != thai.size():
		push_error("English and Thai dictionaries must have matching non-empty key sets.")
		quit(1)
		return
	for key in REQUIRED_KEYS:
		if not english.has(key) or not thai.has(key):
			push_error("Missing required translation key: " + key)
			quit(1)
			return
		if str(english[key]).strip_edges().is_empty() or str(thai[key]).strip_edges().is_empty():
			push_error("Empty translation for key: " + key)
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
	var thai_font := load("res://assets/fonts/NotoSansThai.ttf") as Font
	if thai_font == null:
		push_error("Bundled Noto Sans Thai font could not be loaded.")
		quit(1)
		return
	for codepoint in [0x0E01, 0x0E32, 0x0E34, 0x0E35, 0x0E31, 0x0E48, 0x0E49, 0x0E4D]:
		if not thai_font.has_char(codepoint):
			push_error("Bundled font is missing Thai codepoint: " + str(codepoint))
			quit(1)
			return
	print("PASS: English/Thai playable Spin screen strings and Thai font coverage are valid.")
	quit(0)
