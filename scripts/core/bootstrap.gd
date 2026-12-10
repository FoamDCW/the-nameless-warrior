extends Control
## Builds the non-gameplay UI foundation screen.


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
	print("UI_FOUNDATION_READY")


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
	panel.custom_minimum_size = Vector2(560.0, 660.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#1b1722")
	panel_style.border_color = Color("#8e7447")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 28.0
	panel_style.content_margin_right = 28.0
	panel_style.content_margin_top = 34.0
	panel_style.content_margin_bottom = 34.0
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 22)
	panel.add_child(content)

	var title := _make_label("game_title", 34, Color("#e8d8b5"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(title)

	var tagline := _make_label("tagline", 18, Color("#b8adbd"))
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(tagline)

	var separator := HSeparator.new()
	separator.add_theme_color_override("separator", Color("#554633"))
	content.add_child(separator)

	var foundation := _make_label("foundation_label", 20, Color("#d2b77e"))
	content.add_child(foundation)

	var notice := _make_label("gameplay_notice", 22, Color("#eee7dc"))
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(notice)

	var language_title := _make_label("language_label", 18, Color("#b8adbd"))
	content.add_child(language_title)

	var language_row := HBoxContainer.new()
	language_row.name = "LanguageButtons"
	language_row.alignment = BoxContainer.ALIGNMENT_CENTER
	language_row.add_theme_constant_override("separation", 16)
	content.add_child(language_row)

	var english_button := _make_language_button("language_english")
	english_button.pressed.connect(_set_locale.bind("en"))
	language_row.add_child(english_button)

	var thai_button := _make_language_button("language_thai")
	thai_button.pressed.connect(_set_locale.bind("th"))
	language_row.add_child(thai_button)

	var demo_button := _make_language_button("try_controls_button")
	demo_button.custom_minimum_size = Vector2(300.0, 68.0)
	demo_button.pressed.connect(_open_player_demo)
	content.add_child(demo_button)

	var status := _make_label("status_label", 15, Color("#9b91a3"))
	content.add_child(status)

	var footer := _make_label("footer_label", 14, Color("#8e7447"))
	content.add_child(footer)


func _make_label(key: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = key
	label.text = Localizer.get_text(key)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_language_button(key: String) -> Button:
	var button := Button.new()
	button.name = key
	button.text = Localizer.get_text(key)
	button.custom_minimum_size = Vector2(190.0, 64.0)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color("#f0e5d1"))
	var button_style := StyleBoxFlat.new()
	button_style.bg_color = Color("#39303d")
	button_style.border_color = Color("#8e7447")
	button_style.set_border_width_all(1)
	button_style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", button_style)
	var hover_style := button_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color("#514052")
	button.add_theme_stylebox_override("hover", hover_style)
	return button


func _set_locale(locale: String) -> void:
	Localizer.set_locale(locale)


func _open_player_demo() -> void:
	SceneRouter.change_to("res://scenes/player/player_demo.tscn")


func _refresh_text(_locale: String = "") -> void:
	for key in ["game_title", "tagline", "foundation_label", "gameplay_notice", "language_label", "language_english", "language_thai", "status_label", "footer_label", "try_controls_button"]:
		var node := find_child(key, true, false)
		if node is Label:
			node.text = Localizer.get_text(key)
		elif node is Button:
			node.text = Localizer.get_text(key)
