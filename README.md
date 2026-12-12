# The Nameless Warrior

A dark-fantasy, spin-based gem-combat game for Android.

## Current design authority

**Approved design: [GDD v1.2](docs/game-design/gdd-v1.2.md)**, including the later approved Attack / Defense / Recovery Stack amendment in Section 5.

- Board: 6×6, four gem colors; matches require qualifying horizontal or vertical lines.
- Player action: choose Attack, Defense or Recovery, then press one primary SPIN action.
- Resolution: only the selected style activates; unselected style gems are banked in their own Stack.
- Recovery: potions are activated before SPIN, maximum five per encounter; Emerald enhances potion effectiveness and never heals directly.
- Platform: Android ARM64, portrait, offline-first.
- Engine: Godot 4.7.2 Stable, GDScript, Compatibility renderer.
- Localization: Thai and English.

No manual gem dragging/rotation, character movement, jumping, dodging, or quick/heavy sword attack controls belong to the current game.

## Core gameplay loop

**CHOOSE STYLE → SPIN → MATCH → APPLY STYLE EFFECT → CASCADE → REWARD → PROGRESS → SPIN AGAIN**

## Implementation status

- Approved match-rule revision 1.2b: Match 3+ requires a straight horizontal or vertical line; intersecting qualifying lines merge into L/T/cross groups, while incidental adjacent gems do not match.
- Implemented and tested rules foundation: 6×6 line-match detection, seeded board generation, gravity/refill, cascade resolution, enemy encounter state and the approved SPIN style Stack state resolver.
- Implemented: interactive 6×6 board, six simultaneous slot reels with the approved 0.6s motion, match clearing, gravity/refill and cascades, visible match highlighting, animated cascade beats, enemy/player HP and Thai/English UI.
- The approved Attack / Defense / Recovery Stack rules are represented in a deterministic resolver. Live gauge capacities, Defense conversion, Citrine enhancement rate and potion recovery formula are intentionally not guessed; playable-screen integration is still in progress.
- Runtime prototype HP / enemy HP / retaliation values remain provisional and unchanged pending the equipment/system integration and balance pass.
- A versioned local save storage service is implemented and covered by CI. It is not yet connected to live game/profile state, so save/resume is not yet available in the playable app.
- Still pending: integrate the style resolver and encounter resolver into the playable screen, author the first enemy roster and boss, XP/Level/Gold rewards, Weapon/Armor progression, shop/upgrades, tutorial, live save/resume integration and full on-device validation.

The current Android Debug APK is an early playable board prototype, not the completed MVP. CI success alone does not prove the full game loop is playable.

## Development rules

1. GDD v1.2b and its later approved style amendment are the sole gameplay authority. If another document, prototype or test conflicts with them, update that material; do not change the approved design implicitly.
2. Keep only systems that support the spin-based gem game. Do not retain superseded real-time action-game controls or combat scaffolding as active project code.
3. Work on feature branches and pull requests; do not commit directly to `main`.
4. Review each diff and require all CI checks to pass before merging.
5. Keep gameplay rules deterministic and label unverified balance values as provisional.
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
    bash tests/validate_spin_style_resolver.sh
    bash tests/validate_enemy_encounter_resolver.sh
    bash tests/validate_spin_board_stance.sh
    bash tests/validate_spin_game_screen.sh

See [.github/workflows/android-debug.yml](.github/workflows/android-debug.yml).

## Security

Never commit passwords, signing keys, access tokens, keystores, credentials or local editor state. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.


## Current style/Stack playtest
The visible SPIN screen now uses four gem types (Attack/Ruby, Defense/Sapphire, Recovery/Emerald, Enhance/Citrine), three selectable styles and four Stack gauges and pre-SPIN potion arming on the Phase 5 draft branch. Temporary values are isolated in `scripts/spin/spin_style_trial_config.gd` and documented in `docs/playtest/style-stack-trial-v0.1.md`; they are not final balance and must not be promoted without user approval.
