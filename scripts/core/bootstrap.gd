extends Control
## Builds the current Spin Gem Combat startup foundation screen.

const PANEL_COLOR := Color("#1b1722")
const GOLD_COLOR := Color("#d2b77e")
const TEXT_COLOR := Color("#eee7dc")
const MUTED_COLOR := Color("#b8adbd")


func _ready() -> void:
	var ui_theme := Theme.new()
	var ui_font := load("res://assets/fonts/NotoSansThai.ttf") as Font
	if ui_font == null:
		push_error("Required UI font could not be loaded: Noto Sans Thai")
		return
	ui_theme.default_font = ui_font
	theme = ui_theme
	_build_ui()
	Localizer.locale_changed.connect(_refresh_text)
	_refresh_text()
	print("CORE_BOOTSTRAP_READY")
	print("SPIN_GAME_FOUNDATION_READY")


func _build_ui() -> void:
	var background := ColorRect.new()
	background.name = "Background"
	background.color = Color("#100d18")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.name = "ContentCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.name = "FoundationPanel"
	panel.custom_minimum_size = Vector2(600.0, 700.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_COLOR
	panel_style.border_color = Color("#8e7447")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 28.0
	panel_style.content_margin_right = 28.0
	panel_style.content_margin_top = 36.0
	panel_style.content_margin_bottom = 36.0
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 24)
	panel.add_child(content)
	content.add_child(_make_label("game_title", 34, Color("#e8d8b5")))
	content.add_child(_make_label("tagline", 18, MUTED_COLOR))
	var separator := HSeparator.new()
	separator.add_theme_color_override("separator", Color("#554633"))
	content.add_child(separator)
	content.add_child(_make_label("foundation_label", 22, GOLD_COLOR))
	var notice := _make_label("gameplay_notice", 20, TEXT_COLOR)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(notice)
	var board_status := _make_label("board_status", 17, MUTED_COLOR)
	board_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(board_status)
	content.add_child(_make_label("language_label", 18, MUTED_COLOR))

	var language_row := HBoxContainer.new()
	language_row.name = "LanguageButtons"
	language_row.alignment = BoxContainer.ALIGNMENT_CENTER
	language_row.add_theme_constant_override("separation", 16)
	content.add_child(language_row)
	language_row.add_child(_make_language_button("language_english", "en"))
	language_row.add_child(_make_language_button("language_thai", "th"))
	var footer := _make_label("footer_label", 14, GOLD_COLOR)
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(footer)


func _make_label(key: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = key
	label.text = Localizer.get_text(key)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_language_button(key: String, locale: String) -> Button:
	var button := Button.new()
	button.name = key
	button.text = Localizer.get_text(key)
	button.custom_minimum_size = Vector2(190.0, 64.0)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color("#f0e5d1"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#39303d")
	style.border_color = Color("#8e7447")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(_set_locale.bind(locale))
	return button


func _set_locale(locale: String) -> void:
	Localizer.set_locale(locale)


func _refresh_text(_locale: String = "") -> void:
	for key in ["game_title", "tagline", "foundation_label", "gameplay_notice", "board_status", "language_label", "language_english", "language_thai", "footer_label"]:
		var node := find_child(key, true, false)
		if node is Label:
			node.text = Localizer.get_text(key)
		elif node is Button:
			node.text = Localizer.get_text(key)
