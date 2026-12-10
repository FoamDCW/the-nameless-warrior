# The Nameless Warrior

A 2.5D dark-fantasy Android game project.

## Project status

Phase 0 — Round 0.7: Player foundation, input architecture and on-device movement demo.

- Engine: Godot 4.7.2 stable
- Language: GDScript
- Renderer: Compatibility
- Target: Android (ARM64), portrait orientation
- Design basis: Detailed Game Specification v1.1 + Final Amendment v1.1-A
- Build: GitHub Actions Android Debug APK

## Architecture

- Technical Architecture: docs/architecture/technical-architecture.md
- Project Structure: docs/architecture/project-structure.md
- Data Contracts: docs/architecture/data-contracts.md
- UI and Localization: docs/architecture/ui-localization.md
- Player Foundation: docs/architecture/player-foundation.md

## Current foundations

- Startup bootstrap, guarded scene routing and Android lifecycle handling.
- Dark Fantasy UI foundation and runtime English/Thai switching with bundled Noto Sans Thai.
- Player CharacterBody2D scene with IDLE/RUN/JUMP/FALL locomotion state machine.
- Shared InputMap actions for keyboard and Android touch controls.
- A reachable movement demo with touch buttons, live state display and return navigation.
- Dodge is an intent signal only; its gameplay execution is deferred.

Combat, attacks/combos, HP/Armor, enemies, bosses, progression, inventory, equipment and save/load are not implemented in this round.

## Build and validation

Pushes and pull requests targeting main run the Android debug APK workflow. CI runs project structure, data contract, core runtime, UI/localization, player foundation and player demo checks, imports Godot resources, exports an Android Debug APK, verifies the APK archive and uploads the artifact.

Run project checks locally from the repository root:

    bash tests/validate_project.sh
    bash tests/validate_data_contracts.sh
    bash tests/validate_core_runtime.sh
    bash tests/validate_ui_localization.sh
    bash tests/validate_player_foundation.sh
    bash tests/validate_player_demo.sh

See .github/workflows/android-debug.yml.

## Security

Never commit passwords, signing keys, access tokens, keystores, credentials or local editor state. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
