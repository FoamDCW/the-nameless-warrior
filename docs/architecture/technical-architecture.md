# Technical Architecture — The Nameless Warrior

**Status:** Current technical baseline aligned to approved GDD v1.2  
**Engine:** Godot 4.7.2 Stable · GDScript · Compatibility renderer  
**Platform:** Android ARM64 · Portrait · Offline-first

## 1. Authority

[ GDD v1.2 ](../game-design/gdd-v1.2.md) is the sole gameplay authority. This document defines implementation boundaries only. It must not reintroduce the superseded real-time action game or invent new game rules.

The current game is a 6×6 gem board controlled through a Tactical Stance choice and one primary SPIN action. Match detection, gem effects, attacks/defense and cascades resolve automatically.

## 2. Runtime layers

1. **Presentation:** playable Spin board, enemy HUD, reward and settings scenes.
2. **Gameplay rules:** board generation, match groups, gem effects, combat resolution, stance and cascade rules.
3. **Application services:** scene routing, localization, lifecycle and versioned local save storage.
4. **Platform:** Godot runtime, Android lifecycle, local filesystem and export pipeline.

Presentation sends player intent to the gameplay layer and displays returned state. Gameplay rules must not depend on UI nodes or Android APIs.

## 3. System responsibilities

| System | Owns | Must not own |
|---|---|---|
| Board Generator | Seeded 6×6 board creation and initial no-match guarantee | Combat or UI |
| Spin Engine | Orthogonal connected match detection and group results | Presentation |
| Cascade Resolver | Removal, gravity, refill and repeated cascade resolution | Profile persistence |
| Gem/Combat Resolver | Ruby/Amethyst damage, Sapphire reduction, Emerald healing/Shield, Citrine bonus | Board rendering |
| Stance Resolver | Assault, Guard, Focus and neutral handling | UI selection widgets |
| Enemy Encounter | Validated enemy definitions, encounter order, active HP, cascade-safe enemy advancement, retaliation eligibility and boss phase state | Board generation |
| Progression | XP, Level, Gold and approved Weapon/Armor slots (future implementation) | Board rules |
| Save Service | Versioned JSON-safe local storage, atomic replacement and schema validation | Gameplay rule decisions or authoritative payload ownership |
| Localization | Thai/English string lookup | Gameplay balance |
| Scene Router | Validated scene transitions | Gameplay state |
| UI | Render board/state and relay stance/SPIN input | Authoritative rules or persistent state |

## 4. Current implementation boundary

Implemented and covered by automated tests:
- 6×6 orthogonal connected group detection.
- Seeded board generation without opening matches.
- Match 3 versus Match 4+ behavior.
- Automatic cascade/gravity/refill and cascade damage falloff.
- Five gem effect calculations and enemy resistance handling.
- Tactical Stance modifiers and neutral default behavior.
- Data-driven enemy encounter state, cascade-safe enemy advancement and boss phase thresholds.
- Playable SPIN flow opens and closes encounter cascade transactions and applies damage through the encounter resolver.
- Versioned local save service foundation with JSON-safe payload validation and temporary-file/backup replacement.
- Interactive 6×6 board, stance selection, SPIN button and first enemy encounter screen.
- Board shuffle, automatic match/cascade display, gem effects and HP updates.

Not yet implemented:
- Authoring the first balanced enemy roster and wiring its readable attack tells/behavior-specific effects into the playable encounter.
- XP/Level/Gold rewards, Weapon/Armor inventory, shop and upgrades.
- Wiring the save service to live profile/run state, resume restoration and tutorial.
- Device-tested playable Android MVP.

## 5. State and deterministic rules

The initial board and each resolution step should be reproducible from an explicit seed and input state. The current playable prototype shuffles the existing 36 gems when SPIN is pressed, then resolves matches and cascades. This is an implementation detail for the first playtest build, not an amendment to GDD v1.2; retain it only if the user confirms the interaction feels right. Keep mutable battle state in a dedicated encounter/session owner when that layer is implemented. UI reads snapshots and sends commands; it must not mutate authoritative game state directly.

Provisional balance constants must remain centralized and clearly marked as provisional until playtested. Do not add extra color effects, combo meters, manual rotation, movement, dodge, or sword-attack inputs unless GDD v1.2 is explicitly revised.

## 6. Application services and persistence

Keep global autoloads minimal. Current services are SceneRouter, AppLifecycle and Localizer. Add save/settings/audio services only when their behavior is implemented and tested.

The future save system must be local-first, versioned, validated and interruption-resistant. Do not claim save/resume is implemented until it has schema validation, recovery tests and device verification.

## 7. Android performance and lifecycle

- Preserve portrait layout and touch-first interaction.
- Use Compatibility renderer and Android ARM64 export.
- Target 60 FPS on capable devices and a stable 30 FPS fallback on lower supported devices.
- Keep board resolution deterministic and avoid unnecessary per-frame allocations.
- Handle Android pause/resume safely.
- Verify actual behavior on the user's Android device; editor/CI success alone is insufficient.

## 8. Quality gates

Every feature change must pass project structure checks, Godot headless import/tests and Android Debug APK export. Review the complete diff before merge. CI build success proves build integrity, not that the game is playable; the visible board and full loop must still be tested on device.


## 6. Local save storage contract

`LocalSaveService` is an application-level storage boundary. It accepts only JSON-safe dictionaries, wraps them with a schema version, writes through a temporary file and backup replacement, and rejects corrupt or unsupported save versions. Gameplay systems remain responsible for defining the approved payload and restoring it into runtime state. Until that integration is complete, the service must not be described as a playable save/resume feature.
