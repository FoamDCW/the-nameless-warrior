# The Nameless Warrior

A 2.5D dark-fantasy Android game project.

## Project status

Phase 0 — Round 0.1: repository and cloud-build foundation.

- Engine: Godot 4.7.2 stable
- Language: GDScript
- Renderer: Compatibility
- Target: Android (ARM64), portrait orientation
- Build: GitHub Actions

## Build

Pushes and pull requests targeting `main` run the Android debug APK workflow. The APK is uploaded as a workflow artifact.

See [the build workflow](.github/workflows/android-debug.yml).

## Security

Never commit passwords, signing keys, access tokens, or other secrets. Public repository contents are visible to everyone.
