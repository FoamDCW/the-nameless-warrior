# Technical Architecture — The Nameless Warrior

**Status:** Phase 0 / Round 0.3 baseline  
**Engine:** Godot 4.7.2 Stable  
**Language:** GDScript  
**Renderer:** Compatibility  
**Platform:** Android, portrait, ARM64, offline-first

## 1. Purpose and authority

This document translates the approved Detailed Game Specification v1.1 and Final Amendment v1.1-A into technical boundaries. It is an architecture baseline, not a claim that the systems below have been implemented.

The approved game vision remains authoritative for player experience: fair and readable challenge, learning enemy patterns, meaningful character growth, distinctive equipment, and mystery/discovery. If a technical proposal conflicts with the approved specification, the specification wins and the conflict must be raised before implementation.

## 2. Runtime layers

The project is divided into four cooperating layers:

1. **Presentation:** scenes, HUD, menus, animations, audio presentation, localization.
2. **Gameplay domain:** player, enemies, combat rules, encounters, progression, equipment and run rules.
3. **Application services:** scene transitions, settings, save coordination, session orchestration and content loading.
4. **Platform/infrastructure:** Godot APIs, Android lifecycle, local filesystem, input and export/build pipeline.

Dependencies should point inward: presentation may call gameplay/application interfaces; gameplay should not depend on UI nodes; domain rules should not depend directly on Android APIs or file paths.

## 3. System responsibilities

| System | Owns | Must not own |
|---|---|---|
| Bootstrap / Game Flow | Startup, initial scene, top-level flow | Combat rules or save file format |
| Scene Router | Scene changes, transition coordination, loading guards | Player progression |
| Run Session | Current run state, route, temporary run values | Permanent profile persistence |
| Player | Movement, jump, dodge, attack input, animation state | Enemy decision logic or save serialization |
| Combat | Hit validation, damage, armor, recovery windows, combat events | HUD rendering |
| Enemy / Boss | Per-enemy state machine, tells, attacks, feints, openings, boss phases | Global progression |
| Encounter / World | Encounter sequencing, branches, rest points, checkpoints, training room | Individual weapon formulas |
| Progression | XP, levels, Skill Points, skill prerequisites and reset costs | Inventory UI |
| Equipment / Inventory | Slots, ownership, rarity, upgrades, special abilities, capacity | Damage application implementation |
| Loot / Rewards | Drop pools, XP/resources/reward generation | Permanent save writing |
| Save Service | Versioned profile data, atomic writes, recovery and migrations | Gameplay decisions about what is earned |
| Settings / Localization | Preferences, language, accessibility and graphics options | Combat balance |
| UI | Display and relay player intent through interfaces | Authoritative game state |
| Audio | Music/SFX routing and settings | Gameplay state ownership |
| Telemetry / Death Summary | Run-local combat events and post-death analysis | Network analytics or personal data collection |

## 4. State ownership

Keep state in the narrowest owner that can authoritatively manage it.

- **Profile state:** permanent progression, unlocked content, permanent equipment, banked XP/resources and checkpoint data.
- **Run state:** current route, current HP/Armor, carried healing items, unbanked XP and pending rewards.
- **Combat state:** transient attack phases, hit windows, telegraph timing, recovery and temporary effects.
- **Settings state:** language, text size, brightness, warning clarity, reduced motion, graphics preset and performance options.

UI reads state and sends commands; it must not become a second source of truth. Avoid storing references to scene nodes in persistent save data.

### Reward and defeat boundary

The specification distinguishes banked from unbanked XP and pending from permanent equipment. The exact banking/loss rules must be explicitly finalized in a later progression/save design decision before those rules are implemented. Do not silently invent loss percentages or permanent-reward conditions.

Approved defeat behavior to preserve:
- Death during a route returns the player to the last checkpoint.
- Death to the final boss ends that run.
- Previously saved progress remains.
- Checkpoints save at defined important points and restore HP/Armor.
- Death summary records cause of death and useful combat analysis, including received attacks and suggestions for the next attempt.

## 5. Scene and data strategy

Scenes compose presentation and runtime actors. Reusable gameplay values should live in typed Resources or other validated data assets rather than being duplicated as magic numbers across scripts.

Recommended data definitions include:
- Enemy definitions and attack-pattern definitions.
- Boss phase definitions.
- Weapon, armor and accessory definitions.
- Skill definitions and prerequisite links.
- Drop tables and reward definitions.
- Encounter and checkpoint definitions.

A data asset describes values and references; a runtime system validates and executes the rules. Do not let editable content bypass validation (for example, negative damage, missing skill prerequisites or invalid drop chances).

## 6. Autoload / singleton policy

Keep the global namespace small. Candidate autoloads, subject to implementation-time validation:

- **SceneRouter:** coordinates scene transitions.
- **SaveService:** owns local save/load operations and migrations.
- **SettingsService:** owns persisted player preferences.
- **AudioService:** coordinates music and sound buses.

Do not make Player, Enemy, Combat, Inventory, SkillTree, HUD or RunSession global singletons. Prefer scene-owned nodes, explicit references, signals, or small typed data objects. Add another autoload only when a concrete cross-scene lifecycle requirement is demonstrated and documented.

## 7. Save and recovery architecture

Save data must be local and work offline. Use a versioned, validated data model; never serialize live scene-node references.

The write path must be interruption-resistant:
1. Build a complete snapshot from authoritative profile/session boundaries.
2. Validate required fields and supported value ranges.
3. Serialize to a temporary file in the same save directory.
4. Flush/close the temporary file before replacing the active save.
5. Preserve a recoverable previous copy and use a safe replacement strategy supported by the target filesystem.
6. On startup, validate the active save and recover from the previous valid copy if needed.
7. Migrate older schema versions explicitly; reject or safely recover unknown future versions.

The exact Android filesystem API and rename/replace behavior must be tested on device before calling the implementation robust. Save boundaries must be explicit; do not save every frame.

## 8. Combat fairness and telemetry

Enemy attacks need readable telegraphs and learnable patterns. Combat owns timing and damage validation, while enemies publish intent/state for presentation to show a warning. A hit must be checked against valid attack and hurt windows, dodge invulnerability rules, armor mitigation and heavy-hit armor penetration.

Run-local telemetry should capture only what is needed for the death summary: attack received, damage, telegraph duration, recovery opportunity and cause of death. Keep it offline and bounded; do not collect account, device-identifying or network analytics.

## 9. Android performance and lifecycle

- Maintain portrait layout and touch-first controls.
- Use Compatibility renderer and Android ARM64 export.
- Target 60 FPS on capable devices and provide a stable 30 FPS fallback on lower supported devices.
- Avoid unbounded per-frame allocations, excessive active particles and unnecessary physics work.
- Pause/resume safely across Android app backgrounding, interruptions and process termination.
- Validate actual behavior on a physical Android device; editor success alone is insufficient.
- Graphics Low/Medium/High and automatic scaling must preserve gameplay readability, especially enemy warning signals.

## 10. Quality gates

Every implementation round must:
- Keep the project opening and exporting with the pinned Godot version.
- Pass project structure checks and Godot headless validation/import.
- Produce a valid Android Debug APK artifact.
- Avoid secrets and generated build/cache files in Git.
- Include focused tests for new deterministic rules where practical.
- Be tested on the user's Android device before the next feature round.

No gameplay feature is authorized by this architecture document alone. Implementation remains round-based and requires the user's approval for each round.
