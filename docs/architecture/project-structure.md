# Project Structure — The Nameless Warrior

**Status:** Phase 0 / Round 0.3 baseline

This is the target organization for the Godot project. Directories are introduced when the first real file for that area is needed; empty placeholder folders are not required in Git. Keep the existing Phase 0 startup scene until a later approved round replaces it.

## Target layout

```text
.
├── .github/
│   └── workflows/
│       └── android-debug.yml
├── assets/
│   ├── characters/
│   ├── environments/
│   ├── enemies/
│   ├── bosses/
│   ├── weapons/
│   ├── effects/
│   ├── audio/
│   └── ui/
├── data/
│   ├── enemies/
│   ├── attacks/
│   ├── bosses/
│   ├── equipment/
│   ├── skills/
│   ├── loot/
│   └── encounters/
├── docs/
│   └── architecture/
├── localization/
├── resources/
├── scenes/
│   ├── core/
│   ├── player/
│   ├── enemies/
│   ├── bosses/
│   ├── world/
│   ├── encounters/
│   └── ui/
├── scripts/
│   ├── core/
│   ├── player/
│   ├── combat/
│   ├── enemies/
│   ├── progression/
│   ├── inventory/
│   ├── save/
│   ├── world/
│   ├── ui/
│   └── services/
├── tests/
├── project.godot
├── export_presets.cfg
└── README.md
```

## Directory ownership

| Path | Contents and rules |
|---|---|
| `assets/` | Imported art, animation, audio and UI source assets. Keep source assets organized by subject; do not store scripts here. |
| `data/` | Authoritative content definitions (Godot Resources or validated data files), separated by domain. |
| `docs/architecture/` | Architecture decisions, system contracts and project conventions. |
| `localization/` | Thai and English translation source files and localization notes. |
| `resources/` | Shared reusable Godot Resources that are not specific to a single content domain. Avoid duplicating definitions already in `data/`. |
| `scenes/` | Godot scene composition. Scene files should be thin and delegate rules to scripts. |
| `scripts/` | GDScript implementation, grouped by responsibility. |
| `tests/` | CI validation and focused automated tests. Tests must not require a physical device unless explicitly marked as device tests. |
| `.github/workflows/` | CI workflow definitions only. |

## Naming and dependency conventions

- Use `snake_case` for file and folder names; use descriptive, domain-specific names.
- Use `PascalCase` for global class names and `snake_case` for functions and variables.
- One primary responsibility per script. Avoid generic catch-all managers.
- Keep scene scripts adjacent by domain under `scripts/`; do not scatter scripts among asset folders.
- Use typed GDScript annotations for public interfaces and important domain values.
- Prefer signals for notifications and explicit method calls for commands. Avoid hidden cross-system node-path lookups.
- Use stable IDs for content definitions and save references; do not persist display names as identifiers.
- Keep gameplay balance values in validated data definitions where practical, not duplicated literals.
- Do not commit `.godot/`, build outputs, APKs, signing keys, keystores, credentials or local editor state.

## Rules for introducing a new area

1. Identify the owning system in the Technical Architecture.
2. Put scenes, scripts and data in their respective directories; do not create a parallel folder for the same concept.
3. Define the public interface and state owner before wiring dependencies.
4. Add validation/tests for required files and critical data invariants.
5. Update this document when a structural convention changes.

## Current implementation status

The repository currently contains a minimal Hello World scene and Android CI foundation. The target directories above describe the planned organization; they are not a claim that gameplay systems or assets already exist.
