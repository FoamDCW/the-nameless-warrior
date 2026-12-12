# UI Foundation & Localization — Spin Game

**Status:** Current UI foundation aligned to approved GDD v1.2

## Scope

The startup screen and runtime English/Thai switching are application foundations, not gameplay. The approved game UI will present a 6×6 gem board, one primary SPIN action and a Tactical Stance choice. No real-time movement, jump, dodge, or quick/heavy attack controls are part of this UI.

## UI ownership

- `scenes/core/bootstrap.tscn` is the application entry scene.
- `scripts/core/bootstrap.gd` builds the current startup foundation screen only.
- Future board/encounter scenes will display state produced by `scripts/spin/`; they must not duplicate match, cascade or gem-effect logic.
- UI sends player intent through explicit commands and renders authoritative results. It does not own gameplay rules.
- The bundled Noto Sans Thai font is assigned to the UI theme so Thai glyph coverage does not depend on fonts installed on the Android device. Its SIL Open Font License 1.1 is included at `assets/fonts/OFL.txt`.

## Localization contract

- `scripts/services/localization_service.gd` is registered as the `Localizer` autoload.
- `localization/ui_strings.json` is the source of truth for current UI strings.
- Supported locale identifiers are `en` and `th`; English is the startup fallback.
- UI requests stable keys through `Localizer.get_text(key)`.
- `Localizer.set_locale(locale)` rejects unsupported locales and emits `locale_changed` after a real change.
- Missing keys fall back to English, then to the key itself. CI requires identical, non-empty key sets for both locales.
- Locale selection is runtime-only for now; persistent preferences belong to the future settings/save implementation.

## Visual conventions

Use a dark charcoal/plum base, restrained warm-gold emphasis, readable contrast, scalable portrait containers and touch targets. Board and gem readability take priority over decorative effects.

## Android display and responsive layout

- Android export uses `screen/immersive_mode=true` to hide system bars and present the game edge-to-edge in portrait orientation.
- The six-reel gem board calculates each reel's width from the current viewport width, preserving all six columns and their gaps on narrow phones while retaining the original 88px cell width when space allows.
- Cell height, reel pitch, scrolling distance and symbol font size follow the calculated cell width; viewport resize events recalculate the layout.
- Vertical content remains inside a full-viewport `ScrollContainer`, so shorter screens can scroll without clipping the SPIN and stance controls.
- Automated screen tests exercise both a 360px-wide viewport and the standard 720px reference width.

## Validation

`tests/validate_ui_localization.sh` checks required resources, matching English/Thai key sets, bundled Thai glyph coverage and headless startup markers.

## Deferred

The interactive board, SPIN/stance controls, combat HUD, enemy presentation, menus, settings persistence, audio and save/load are not yet implemented. Do not describe the current startup screen as a playable game.
