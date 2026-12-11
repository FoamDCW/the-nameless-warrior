# The Nameless Warrior

A dark-fantasy, spin-based gem-combat game for Android.

## Current design authority

**Approved design: [GDD v1.2](docs/game-design/gdd-v1.2.md).** It is the single gameplay source of truth and supersedes the earlier real-time action-game specifications v1.1 and v1.1-A.

- Board: 6×6, five gem colors, orthogonal connected matches.
- Player action: choose one Tactical Stance, then press one primary SPIN action.
- Resolution: matches, attacks/defense, gravity and cascades are automatic.
- Platform: Android ARM64, portrait, offline-first.
- Engine: Godot 4.7.2 Stable, GDScript, Compatibility renderer.
- Localization: Thai and English.

No manual gem dragging/rotation, character movement, jumping, dodging, or quick/heavy sword attack controls belong to the current game.

## Core gameplay loop

**SPIN → MATCH → ATTACK/DEFEND → CASCADE → REWARD → PROGRESS → SPIN AGAIN**

## Implementation status

- Implemented and tested rules foundation: 6×6 connected match detection, seeded board generation, gravity/refill, cascade resolution, five gem effects, combat resolution and Tactical Stances.
- Implemented: interactive 6×6 board, Tactical Stance selection, SPIN button, random board shuffle, automatic match/cascade resolution, gem effects, enemy/player HP and Thai/English UI.
- Prototype detail for playtesting: SPIN currently shuffles the existing 36 gems before automatic resolution. This is an implementation choice for the first playable build, not a change to the approved GDD; its feel will be reviewed through user testing.
- Still pending: multiple enemy types/boss, XP/Level/Gold rewards, Weapon/Armor progression, tutorial, local save/resume and full MVP balance/device validation.
- Not yet implemented: visible interactive 6×6 board, SPIN interaction, stance selection UI, enemy encounter presentation, progression/reward screens, save/resume and a complete playable loop.
- An Android Debug APK is currently a build-validation artifact, not a finished or playable game. The MVP is complete only after the actual board and game loop can be installed and tested on the user's Android device.

## Development rules

1. GDD v1.2 is the sole gameplay authority. If another document, prototype or test conflicts with it, update that material; do not change the approved design implicitly.
2. Keep only systems that support the spin-based gem game. Do not retain superseded real-time action-game controls or combat scaffolding as active project code.
3. Work on feature branches and pull requests; do not commit directly to `main`.
4. Review each diff and require all CI checks to pass before merging.
5. Keep gameplay rules deterministic and testable; label unverified balance values as provisional.
6. Preserve offline-first operation, Android portrait layout and Thai/English support.

## Build and validation

Pushes and pull requests targeting `main` run the Android Debug APK workflow. CI imports Godot resources, validates the current project and Spin rules, exports an Android Debug APK, verifies the archive and uploads the artifact.

Run checks from the repository root:

    bash tests/validate_project.sh
    bash tests/validate_data_contracts.sh
    bash tests/validate_core_runtime.sh
    bash tests/validate_ui_localization.sh
    bash tests/validate_spin_engine.sh
    bash tests/validate_cascade_resolver.sh
    bash tests/validate_spin_combat_resolver.sh
    bash tests/validate_spin_board_stance.sh

See [.github/workflows/android-debug.yml](.github/workflows/android-debug.yml).

## Security

Never commit passwords, signing keys, access tokens, keystores, credentials or local editor state. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
