# The Nameless Warrior

A dark-fantasy, spin-based gem-combat game for Android.

## Current design authority

**Approved design: [GDD v1.2](docs/game-design/gdd-v1.2.md).** It is the single gameplay source of truth and supersedes the earlier real-time action-game specifications v1.1 and v1.1-A.

- Board: 6×6, five gem colors; matches require qualifying horizontal or vertical lines.
- Player action: choose one Tactical Stance, then press one primary SPIN action.
- Resolution: matches, attacks/defense, gravity and cascades are automatic.
- Platform: Android ARM64, portrait, offline-first.
- Engine: Godot 4.7.2 Stable, GDScript, Compatibility renderer.
- Localization: Thai and English.

No manual gem dragging/rotation, character movement, jumping, dodging, or quick/heavy sword attack controls belong to the current game.

## Core gameplay loop

**SPIN → MATCH → ATTACK/DEFEND → CASCADE → REWARD → PROGRESS → SPIN AGAIN**

## Implementation status

- Approved match-rule revision 1.2b: Match 3+ requires a straight horizontal or vertical line; intersecting qualifying lines merge into L/T/cross groups, while incidental adjacent gems do not match.

- Implemented and tested rules foundation: 6×6 horizontal/vertical line-match detection, seeded board generation, gravity/refill, cascade resolution, five gem effects, combat resolution and Tactical Stances.
- Implemented: interactive 6×6 board, Tactical Stance selection, six simultaneous slot reels with acceleration, sustained rotation, smooth deceleration and a synchronized stop, match clearing, gravity/refill and cascades, visible match highlighting, animated cascade beats, gem effects, enemy/player HP and Thai/English UI.
- Playtest revision 1.2a: enemy retaliates after every completed SPIN; Guard/Sapphire reduce the hit up to 50%; Emerald base healing reduced to 3 HP per gem. Encounter HP and retaliation values remain at the existing prototype baseline pending equipment-system design.
- Board interaction: all six reels accelerate together, maintain a continuous symbol stream at steady speed, decelerate smoothly and lock together on a fresh random 6×6 result, then resolve qualifying matches. The simultaneous downward slot-reel SPIN animation keeps symbols moving as continuous vertical reels before the synchronized stop. Matched gems clear; gems above fall under gravity and new gems refill from the top. Cascades continue until no matches remain.
- Still pending: multiple enemy types/boss, XP/Level/Gold rewards, Weapon/Armor progression, tutorial, local save/resume and full MVP balance/device validation.

- The current Android Debug APK is an early playable board prototype, not the completed MVP. The full game still needs additional enemy content, progression, save/resume, tutorial, balance work and on-device testing.

## Development rules

1. GDD v1.2b is the sole gameplay authority. If another document, prototype or test conflicts with it, update that material; do not change the approved design implicitly.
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
    bash tests/validate_spin_game_screen.sh

See [.github/workflows/android-debug.yml](.github/workflows/android-debug.yml).

## Security

Never commit passwords, signing keys, access tokens, keystores, credentials or local editor state. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
