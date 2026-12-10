# The Nameless Warrior

A 2.5D dark-fantasy Android game project.

## Project status

Phase 0 — Round 0.4: data contracts and validation baseline.

- Engine: Godot 4.7.2 stable
- Language: GDScript
- Renderer: Compatibility
- Target: Android (ARM64), portrait orientation
- Design basis: Detailed Game Specification v1.1 + Final Amendment v1.1-A
- Build: GitHub Actions Android Debug APK

## Architecture

- [Technical Architecture](docs/architecture/technical-architecture.md)
- [Project Structure](docs/architecture/project-structure.md)
- [Data Contracts](docs/architecture/data-contracts.md)

These documents define planned system boundaries and conventions. They do not mean the gameplay systems have been implemented.

## Build and validation

Pushes and pull requests targeting `main` run the Android debug APK workflow. The workflow runs project validation, Godot headless import/validation, exports an Android Debug APK, verifies the APK archive, and uploads it as a workflow artifact.

Run the project checks locally from the repository root:

```bash
bash tests/validate_project.sh
bash tests/validate_data_contracts.sh
```

See [the build workflow](.github/workflows/android-debug.yml).

## Security

Never commit passwords, signing keys, access tokens, keystores, or other secrets. Public repository contents are visible to everyone. Generated build and Godot cache files must remain untracked.
