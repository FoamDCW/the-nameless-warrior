extends Node
## Lightweight runtime localization service for the approved UI foundation.

signal locale_changed(locale: String)

const DEFAULT_LOCALE: String = "en"
const SUPPORTED_LOCALES: Array[String] = ["en", "th"]
const TRANSLATION_PATH: String = "res://localization/ui_strings.json"

var _locale: String = DEFAULT_LOCALE
var _translations: Dictionary = {}


func _ready() -> void:
	_load_translations()
	print("LOCALIZATION_READY")


func get_locale() -> String:
	return _locale


func set_locale(locale: String) -> bool:
	if not SUPPORTED_LOCALES.has(locale):
		return false
	if _locale == locale:
		return true
	_locale = locale
	locale_changed.emit(_locale)
	return true


func get_text(key: String) -> String:
	var localized: Variant = _translations.get(_locale, {})
	if localized is Dictionary and localized.has(key):
		return str(localized[key])
	var fallback: Variant = _translations.get(DEFAULT_LOCALE, {})
	if fallback is Dictionary and fallback.has(key):
		return str(fallback[key])
	return key


func _load_translations() -> void:
	if not FileAccess.file_exists(TRANSLATION_PATH):
		push_error("Localization file is missing: " + TRANSLATION_PATH)
		return
	var file: FileAccess = FileAccess.open(TRANSLATION_PATH, FileAccess.READ)
	if file == null:
		push_error("Unable to open localization file.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_translations = parsed
	else:
		push_error("Localization data must be a JSON object.")
