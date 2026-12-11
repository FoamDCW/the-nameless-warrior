# The Nameless Warrior

A dark-fantasy, spin-based gem-combat game for Android.

## Current design authority

**Approved design: GDD v1.2.** This supersedes the earlier action-game specifications v1.1 and v1.1-A. The current game is a 6×6 gem board with one primary SPIN action. Do not implement the previous real-time swordsman controls, manual movement, jump, dodge, quick/heavy attacks, or old action-combat loop.

- Authoritative gameplay summary: [docs/game-design/gdd-v1.2.md](docs/game-design/gdd-v1.2.md)
- Engine: Godot 4.7.2 Stable
- Language: GDScript
- Renderer: Compatibility
- Platform: Android ARM64, portrait orientation, offline-first
- Localization: Thai and English
- Build: GitHub Actions Android Debug APK

## Core gameplay loop

**SPIN → MATCH → ATTACK/DEFEND → CASCADE → REWARD → PROGRESS → SPIN AGAIN**

The player chooses a Tactical Stance (Assault, Guard, or Focus), then presses SPIN. The game resolves matches and cascades automatically. No manual gem dragging or rotation is part of the approved design.

## Current implementation status

- Implemented rules foundation: 6×6 match detection, cascade/gravity/refill, seeded board generation, five gem effects, combat resolution, and Tactical Stances.
- Automated headless tests cover the current rules foundation.
- **Not yet implemented:** the visible playable board UI, SPIN interaction, complete enemy encounter presentation, progression/reward screens, and a complete playable game.
- Android Debug APK export is a build validation artifact; it must not be described as a finished or playable game until the actual game UI and loop are implemented and tested on device.

## Development rules

1. GDD v1.2 is the gameplay source of truth. If any older document or prototype conflicts with it, GDD v1.2 wins.
2. Treat old movement/action-combat scaffolding as legacy technical material only. Do not extend it as the game's intended controls or gameplay.
3. Work on feature branches and pull requests; do not commit directly to `main`.
4. Review each diff and require CI success before merging.
5. Keep gameplay rules deterministic and testable; label unverified balance values as provisional.
6. Preserve offline-first operation, Android portrait layout, and Thai/English support.

## Build and validation

Pushes and pull requests targeting `main` run the Android debug APK workflow. CI imports Godot resources, runs project and gameplay-rule tests, exports an Android Debug APK, verifies the APK archive, and uploads the artifact.

Run project checks locally from the repository root:

    bash tests/validate_project.sh
    bash tests/validate_data_contracts.sh
    bash tests/validate_core_runtime.sh
    bash tests/validate_ui_localization.sh
    bash tests/validate_player_foundation.sh
    bash tests/validate_player_demo.sh
    bash tests/validate_spin_engine.sh
    bash tests/validate_cascade_resolver.sh
    bash tests/validate_spin_combat_resolver.sh
    bash tests/validate_spin_board_stance.sh

See [.github/workflows/android-debug.yml](.github/workflows/android-debug.yml).

## Security

Never commit passwords, signing keys, access tokens, keystores, credentials or local editor state. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
