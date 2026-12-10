# Data Contracts — The Nameless Warrior

**Status:** Phase 0 / Round 0.4 baseline  
**Authority:** Detailed Game Specification v1.1 + Final Amendment v1.1-A  
**Engine:** Godot 4.7.2 Stable / GDScript / Compatibility  
**Scope:** Data shapes, stable identity, validation boundaries and serialization contracts only. This document does not implement gameplay systems or set unapproved balance values.

## 1. Purpose and rules

These contracts define how future systems exchange and persist game data. They complement the Technical Architecture and do not supersede the approved specification.

- Use stable, unique, machine-readable IDs for content identity. Display names are localized presentation, never save keys.
- Prefer typed Godot Resources for authored content and typed runtime models for mutable state.
- Separate immutable definitions from mutable runtime instances.
- Store only primitive values, arrays and dictionaries with documented schemas in save data. Never serialize live Nodes, Object references, scene-tree paths or UI state.
- Validate data at content-load and save-load boundaries. Invalid required data must fail clearly rather than silently becoming a different item or rule.
- Keep tunable balance values in data. This contract intentionally does not invent damage, defense, XP, cooldown, drop-rate, level-cap or currency values.
- All content definitions must be deterministic and offline-capable.

## 2. Shared conventions

### 2.1 Identifiers and localization

- IDs: lowercase `snake_case`, namespaced by domain where useful (examples: `enemy_fallen_scout`, `attack_scout_slash`, `weapon_ashen_blade`, `skill_quick_followup`).
- IDs are immutable after content ships. Renaming a display label does not change an ID.
- Localized text uses translation keys such as `name_key`, `description_key`, and `lore_key`; Thai and English are required languages.
- References must resolve to exactly one definition of the expected type.

### 2.2 Common definition metadata

Authored definitions should expose:
- `id: StringName` — required stable ID.
- `name_key: StringName` — required localization key.
- `description_key: StringName` — optional localization key where applicable.
- `icon_id: StringName` — optional presentation asset ID; no direct UI node reference.
- `schema_version: int` — version of the definition shape when migration is needed.

### 2.3 Numeric validation

- Numeric values must be finite; reject NaN and infinity.
- Counts, capacities, levels, durations and chances must be within their documented domains.
- Probabilities use a normalized fraction in the inclusive range 0.0–1.0.
- Positive-only values must be greater than zero; non-negative values must be at least zero.
- Runtime calculations must clamp only where the owning rule explicitly defines a clamp. Validation must not silently repair invalid authored content.

## 3. Player and runtime state

### 3.1 Character stats

The player stat model contains:
- `level`
- `experience_total`
- `skill_points_available`
- `max_hp`, `current_hp`
- `max_armor`, `current_armor`
- Combat attributes needed by the approved design, such as attack power, defense, attack speed and movement parameters, when their formulas are defined.

Invariants:
- Level and point counts are non-negative integers; the initial level is defined by the progression implementation.
- Max HP is positive; current HP is between zero and max HP.
- Max Armor is non-negative; current Armor is between zero and max Armor.
- Derived stats must identify their sources (base growth, equipment modifiers, temporary effects); do not persist redundant derived values unless a later performance decision requires it.
- The exact stat list, growth curve and formulas remain balance/design decisions and must be documented before implementation.

### 3.2 Run state versus profile state

**Profile (persistent):** permanent progression, unlocked skills/content, permanent equipment ownership, banked rewards, checkpoint reference and profile settings.

**Run (temporary):** current route and encounter, current HP/Armor, carried healing items, unbanked XP, pending rewards and run-local telemetry.

The run contract must not promote pending rewards to permanent rewards by itself. The banking and loss conditions for unbanked XP and pending equipment remain explicitly unresolved until a separate approved decision.

### 3.3 Healing inventory

- Healing item quantity is an integer and cannot be negative.
- Carried healing items are limited to **3 per run** under the approved design.
- Use is immediate and consumes one item; its restoration amount is defined by the item data.
- The save/run boundary must not create additional healing items through load/retry duplication.

## 4. Combat, enemies and bosses

### 4.1 Attack definition

An attack definition should include:
- `id`, `name_key`
- `damage` (non-negative)
- `startup_duration`, `active_duration`, `recovery_duration` (non-negative durations; positive where a phase must exist)
- `telegraph_id` (required readable warning reference)
- `attack_kind` (controlled enum, e.g. light, heavy, special)
- `armor_penetration` or equivalent explicit heavy-hit rule parameter, only when defined by combat design
- Optional hit shape/range and effect references.

Validation:
- All phase durations are finite and non-negative.
- An attack that can damage the player must have a valid telegraph/warning definition.
- Damage resolution occurs only in the active window and against a valid target/hurt state.
- A dodge's invulnerability and attack recovery behavior must be defined by the combat implementation; content data must not bypass combat validation.

### 4.2 Enemy definition

An enemy definition references:
- Stable ID and localized name/description keys.
- Base stat profile reference.
- One or more attack/pattern definitions.
- Behavior profile describing attack, defend, feint and recovery/opening states as applicable.
- Drop table ID.
- Optional visual/audio presentation IDs.

Every attack pattern must be learnable and provide a clear warning. Enemy difficulty must not rely on attacks with no warning. Enemy definitions may not own global progression or save behavior.

### 4.3 Boss phases

A boss definition references an ordered, non-empty phase list. Each phase includes:
- Stable phase ID.
- Entry condition (for example, an HP threshold or a scripted encounter event).
- Behavior/attack-pattern set.
- Optional transition presentation reference.

Validation:
- Phase IDs are unique within the boss.
- All referenced patterns exist.
- Threshold-based transitions are finite and within 0.0–1.0, and ordering is unambiguous.
- Phase transition behavior must avoid repeated oscillation at a boundary.
- Exact phase thresholds, attack timings and boss balance remain content decisions.

## 5. Progression and skills

### 5.1 XP and rewards

Reward definitions identify the reward type, stable content/resource ID and non-negative quantity. XP, money, materials and rare items remain distinct reward types.

- Banked and unbanked XP are represented separately.
- Pending and permanent equipment are represented separately.
- A reward record must have a stable source/claim ID so checkpoint reload cannot grant the same reward twice.
- Do not implement an assumed percentage loss or banking rule: those conditions require an approved progression/save decision.

### 5.2 Skill definition

A skill definition includes:
- Stable ID and localization keys.
- Non-negative Skill Point cost.
- Prerequisite skill IDs (zero or more).
- Optional unlock level/condition reference.
- Effect definition reference and presentation IDs.

Validation:
- Prerequisite references must exist.
- The prerequisite graph must be acyclic.
- A skill cannot require itself.
- Unlocking requires all prerequisites and sufficient Skill Points.
- Reset cost/resource and refund policy must be explicitly configured before implementation; do not infer it from the existence of a reset feature.

## 6. Equipment, inventory and loot

### 6.1 Equipment definition

Equipment fields:
- Stable ID, localized text keys and equipment slot.
- Rarity enum: `common`, `uncommon`, `rare`, `epic`, `legendary`, `mythic`.
- Weapon subtype where applicable: fast sword, heavy sword or balanced sword.
- Base stat modifiers and optional special ability IDs.
- Upgrade definition/reference and presentation IDs.

Validation:
- Equipment slot must be one of weapon, armor or accessory.
- Rarity and weapon subtype must be valid enum values.
- Modifiers must be finite; stacking rules belong to the owning equipment/combat system.
- Special ability references must resolve.
- Runtime ownership and equipped slot state are separate from the immutable definition.

### 6.2 Inventory

Inventory state contains item/equipment instance IDs, quantities and ownership/availability state. Stackable resource quantities are non-negative integers. Unique equipment instances must have unique instance IDs and reference a valid equipment definition.

Inventory capacity is a profile/run value according to the owning rule; initial capacity and expansion costs remain progression decisions. UI sorting or selection is not persistent gameplay state.

### 6.3 Drop tables

A drop table contains entries with:
- Stable entry ID.
- Reward definition reference.
- Valid probability in [0.0, 1.0].
- Optional eligibility/condition reference.

Validation:
- All reward references resolve.
- Probabilities are finite and in range.
- Whether entries are independent rolls or a weighted exclusive selection must be declared by the table; do not mix both interpretations.
- Drop results must be generated once per reward claim and protected against checkpoint reload duplication.

## 7. Save data contract

### 7.1 Top-level envelope

The versioned save envelope contains:
- `save_format_version: int`
- `profile_id: String` (local opaque identifier, not an account identifier)
- `created_at_unix: int`
- `updated_at_unix: int`
- `profile: Dictionary`
- `checkpoint: Dictionary`
- `integrity: Dictionary` (format/check metadata; not a substitute for validation)

The save must remain local and usable offline. Do not include personal data, account IDs, advertising IDs, device fingerprints or network analytics.

### 7.2 Profile payload

Profile payload stores only durable values:
- Progression level/total XP/available Skill Points and unlocked skill IDs.
- Permanent owned equipment instances and equipped slot references.
- Banked resources.
- Unlocked route/training content and last valid checkpoint ID.
- Settings needed to persist player preferences.

### 7.3 Checkpoint payload

Checkpoint payload stores the approved durable checkpoint state:
- Stable checkpoint ID and route/encounter reference.
- Saved player HP/Armor state as defined by checkpoint rules.
- Reward/profile snapshot or durable reward claim IDs needed to prevent duplication.
- Payload version and validation metadata.

The exact subset of run inventory/rewards that survives a checkpoint must follow the approved design and later explicit reward-boundary decision. Never serialize scene Nodes or transient combat phases.

### 7.4 Atomic write and recovery

Follow the Technical Architecture save procedure: build a complete snapshot, validate it, write a temporary file in the same save directory, flush/close it, preserve a recoverable previous valid copy, safely replace the active save using behavior verified on Android, and validate/recover at startup. Migrations must be explicit by version. Unknown future versions must not be overwritten as if they were current.

## 8. Death telemetry contract

Run-local, bounded telemetry may record:
- Attack ID and enemy ID.
- Hit/dodge outcome.
- Damage received and armor/HP impact.
- Telegraph duration observed.
- Recovery opportunity information.
- Encounter/phase and cause-of-death classification.

Telemetry is for the local death summary and next-attempt suggestions only. Do not collect account, device-identifying or network analytics. Bound event count and payload size; aggregate or discard older low-value events according to a documented policy.

## 9. Validation boundaries

Validate at:
1. Content import/load: unique IDs, references, enums, ranges, prerequisite graph, boss phase ordering and drop semantics.
2. Runtime command boundary: legal state transitions, available resources, item quantities, equipment slots and combat windows.
3. Save write: complete supported schema and all invariants.
4. Save load: version, shape, ranges, references and recovery candidate.
5. Migration: known source version to a supported target version with deterministic tests.

Errors should identify the file/definition ID and invalid field. Do not silently replace missing content with a different ID or grant fallback rewards.

## 10. Decisions intentionally deferred

The following are not determined by this contract and must not be invented in code:
- Exact base stats, damage, armor formulas, attack timings and progression curves.
- XP required per level, Skill Point cadence, skill reset price/refund behavior.
- Inventory starting capacity and expansion costs.
- Drop rates, reward quantities and exclusive-vs-independent roll choices for each table.
- Exact unbanked XP loss and pending equipment permanence/banking rules.
- Checkpoint persistence of run-specific inventory/rewards beyond already approved behavior.
- Exact boss phase thresholds and enemy balance values.

Resolve each decision in the relevant approved design round before implementing the affected rule.

## 11. Round 0.4 completion boundary

Round 0.4 is complete when this contract is documented, CI checks its required sections and invariants, the existing Godot project still imports/exports, and an Android Debug APK artifact is produced. No gameplay code, runtime data resources or new gameplay scenes are part of this round.
