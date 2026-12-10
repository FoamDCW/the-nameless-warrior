# The Nameless Warrior

A 2.5D dark-fantasy Android game project.

## Project status

Phase 0 — Round 0.6: UI foundation and English/Thai localization baseline.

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

## Current foundations

- Startup bootstrap and guarded scene routing.
- Android application pause/resume lifecycle handling.
- Responsive portrait UI foundation using standard Godot Control containers.
- Dark charcoal/plum surfaces, muted-gold accents and readable text hierarchy.
- Runtime English/Thai switching through the Localizer autoload and stable translation keys.
- English fallback for missing translation keys; locale selection is runtime-only in this round.

Gameplay systems are not implemented. This round does not add player movement, combat, enemies, gameplay HUD data, inventory, equipment, save/load, settings persistence or audio services.

## Build and validation

Pushes and pull requests targeting main run the Android debug APK workflow. The workflow runs project structure, data contract, core runtime and UI/localization checks, performs Godot headless import/startup validation, exports an Android Debug APK, verifies the APK archive, and uploads it as a workflow artifact.

Run the project checks locally from the repository root:

    bash tests/validate_project.sh
    bash tests/validate_data_contracts.sh
    bash tests/validate_core_runtime.sh
    bash tests/validate_ui_localization.sh

See .github/workflows/android-debug.yml.

## Security

Never commit passwords, signing keys, access tokens, keystores, credentials or local editor state. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
