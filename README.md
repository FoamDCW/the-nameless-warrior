# The Nameless Warrior

A 2.5D dark-fantasy Android game project.

## Project status

Phase 0 — Round 0.5: core runtime foundation.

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

These documents define system boundaries and conventions. The current runtime includes only startup bootstrap, guarded scene routing and Android application lifecycle handling. Gameplay systems are not implemented.

## Core runtime

- scenes/core/bootstrap.tscn is the application entry scene.
- SceneRouter validates PackedScene paths and guards scene transitions.
- AppLifecycle handles Android pause/resume notifications and pauses the SceneTree.
- Settings and audio services remain deferred until their first approved implementation round.

## Build and validation

Pushes and pull requests targeting main run the Android debug APK workflow. The workflow runs project structure, data contract and core runtime checks, performs Godot headless import/startup validation, exports an Android Debug APK, verifies the APK archive, and uploads it as a workflow artifact.

Run the project checks locally from the repository root:

    bash tests/validate_project.sh
    bash tests/validate_data_contracts.sh
    bash tests/validate_core_runtime.sh

See .github/workflows/android-debug.yml.

## Security

Never commit passwords, signing keys, access tokens, keystores, or other secrets. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
