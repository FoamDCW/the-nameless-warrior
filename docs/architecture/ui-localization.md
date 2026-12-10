# UI Foundation & Localization — Round 0.6

**Status:** Phase 0 / Round 0.6 implementation baseline

## Scope

This round establishes a reusable portrait UI presentation foundation and runtime English/Thai text switching. It does not implement gameplay, combat HUD data, player controls, inventory, equipment, persistence, settings services or audio services.

## UI ownership

- `scenes/core/bootstrap.tscn` remains the application entry scene.
- `scripts/core/bootstrap.gd` owns only composition of the initial foundation screen.
- Shared UI presentation is built from standard Godot Control nodes and theme overrides; no external fonts or image assets are required for this baseline.
- The screen uses full-rect background and centered content containers so layout adapts to the portrait viewport and canvas-items stretch mode.
- UI scripts must not own gameplay state. Future gameplay HUDs should receive display data through explicit interfaces or signals.

## Localization contract

- `scripts/services/localization_service.gd` is registered as the `Localizer` autoload.
- `localization/ui_strings.json` is the source of truth for the current UI strings.
- Supported locale identifiers are `en` and `th`; English is the startup fallback.
- UI code requests stable keys through `Localizer.get_text(key)`; display text must not be used as an identifier.
- `Localizer.set_locale(locale)` rejects unsupported locales and emits `locale_changed` after a real change.
- Missing keys fall back to English, then to the key itself. CI requires identical, non-empty key sets for both locales.
- Locale selection is runtime-only in this round. Persistent user preferences are intentionally deferred to a future approved settings implementation.

## Visual conventions

- Dark charcoal/plum surfaces form the background.
- Muted warm gold is reserved for primary emphasis and borders.
- Secondary text uses a subdued cool neutral for hierarchy.
- Use scalable containers, centered alignment and readable touch targets; avoid fixed screen-position assumptions.

## Validation

`tests/validate_ui_localization.sh` validates required resources, exact locale coverage, non-empty matching keys and a Godot headless startup that confirms both the localization service and UI foundation initialize.

## Explicitly deferred

Gameplay HUD binding, combat controls, menu navigation, settings persistence, font asset selection, audio, animation, player/combat systems and save/load are outside Round 0.6.
