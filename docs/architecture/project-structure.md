# Project Structure — The Nameless Warrior

**Status:** Current structure aligned to approved GDD v1.2

This document describes the current spin-based gem-combat project. GDD v1.2 remains the gameplay source of truth.

## Current and planned layout

```text
.
├── .github/workflows/       # Android CI
├── assets/fonts/            # Bundled fonts and licenses
├── docs/
│   ├── game-design/         # Approved GDD
│   └── architecture/        # Technical contracts
├── localization/            # Thai and English strings
├── scenes/
│   ├── core/                # Bootstrap and application flow
│   └── spin/                # Playable board and encounter presentation
├── scripts/
│   ├── core/                # Bootstrap and scene routing
│   ├── services/            # Lifecycle and localization
│   ├── spin/                # Board rules, screen interaction, match/cascade and effects
│   └── ui/                  # Planned spin-game UI
├── tests/                   # Project and Spin rule tests
├── project.godot
├── export_presets.cfg
└── README.md
```

## Ownership rules

- `scripts/spin/` owns deterministic gameplay rules. Keep board generation, match detection, cascade resolution, gem effects and stance calculations independently testable.
- `scenes/spin/` and `scripts/ui/` own presentation and player interaction only; they must call the rules layer rather than duplicate its logic.
- `scripts/core/` owns startup and scene routing.
- `scripts/services/` contains cross-scene application services such as lifecycle and localization. Add services only for concrete needs.
- `data/` is introduced when authored enemy, equipment or progression definitions are implemented; do not create unused placeholder files.
- `tests/` contains automated checks for current project behavior and approved Spin rules. Remove tests for superseded mechanics instead of keeping obsolete gameplay as a build requirement.
- Keep generated `.godot/`, build outputs, APKs, credentials and local editor state out of Git.

## Naming and dependencies

- Use `snake_case` for files, folders, functions and variables; use `PascalCase` for global class names.
- Use typed GDScript for public interfaces and important domain values.
- Prefer explicit method calls for commands and signals for notifications.
- Gameplay rules must not depend on UI nodes. UI must not become a second source of truth.
- Avoid hidden cross-system node-path lookups and unnecessary global autoloads.

## Implementation status

The repository currently has the tested Spin rules foundation and a playable 6×6 board screen with stance selection, SPIN interaction, match/cascade resolution, gem effects, HP display and Thai/English UI. Multiple enemy types/bosses, progression/rewards, save/resume, tutorial and full playable MVP validation are still pending.
