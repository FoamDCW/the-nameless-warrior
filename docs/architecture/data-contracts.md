# Data Contracts — The Nameless Warrior

**Status:** Current implementation contract, aligned to approved GDD v1.2b  
**Authority:** [GDD v1.2b](../game-design/gdd-v1.2.md)  
**Scope:** Data shapes and validation boundaries for the spin-based gem-combat game. This document does not authorize new gameplay rules.

## 1. Authority and invariants

- GDD v1.2b is the only gameplay authority. This contract describes how its current rules are represented in code and data.
- Data and rule resolution must be deterministic where a seed is supplied.
- Use stable machine-readable IDs; localized display strings are never save keys.
- Keep immutable definitions separate from mutable run state.
- Validate inputs at boundaries. Invalid data must fail clearly rather than silently changing a rule.
- Do not add mechanics, balance values or progression rules that are not approved in GDD v1.2b.

## 2. Board and gem data

- Board dimensions are exactly 6 columns by 6 rows for the current MVP.
- The supported gem colors are Ruby, Amethyst, Sapphire, Emerald and Citrine.
- Board cells contain a supported gem identifier; empty cells are allowed only during an explicitly modeled resolution step.
- A match requires at least three same-color gems in one continuous horizontal or vertical line.
- Qualifying lines merge into one group only when they share one or more cells; this creates L, T and cross shapes.
- Merely adjacent same-color cells outside qualifying lines are not included. Diagonal adjacency never counts.
- All match groups from the same board state resolve together.
- Board generation accepts a seed for reproducible tests and must avoid an opening automatic match.

## 3. Match and cascade results

A match result must identify at least:
- The gem color.
- The connected cell positions.
- The group size.
- Whether the group activates a color effect.
- The resolution/cascade index used for provisional falloff.

Rules represented by the result:
- Match 3 removes a qualifying horizontal or vertical line and counts as a match, but deals no damage and activates no gem effect.
- Adjacent same-color cells do not join a match unless they are part of another qualifying line.
- Match 4+ activates the corresponding gem effect; match 5 is stronger and match 6+ scales by group size.
- Playtest revision 1.2a: the enemy retaliates after every completed SPIN, including successful matches.
- Guard and Sapphire each reduce the next enemy hit by 25%; they stack up to 50%.
- A defeated enemy does not retaliate.
- After removal, gems fall and new gems spawn at the top. Cascades continue until no matches remain.
- If an enemy is defeated during a cascade, finish resolving the cascade; the defeated enemy receives no more damage and the next enemy enters after the cascade.

Each SPIN generates a fresh random 6×6 result through six vertical slot reels. All reels share one motion curve: accelerate, rotate at a steady speed with symbols changing only as cells pass the reel boundary, then decelerate and stop together with a synchronized landing. The resulting board is checked for matches. Matched gems are removed, gems above fall under gravity, and new gems refill from the top. Cascades continue until no matches remain. A SPIN with no qualifying match produces no gem effect. The reel result and animation sequence must be deterministic when the random-number generator is seeded.

## 4. Gem effect data

| Gem | Effect for Match 4+ |
|---|---|
| Ruby | Physical damage |
| Amethyst | Magic damage |
| Sapphire | Reduces the next enemy attack by 25%, applied once |
| Emerald | Restores HP; healing overflow becomes Shield |
| Citrine | Adds 25% damage for the current SPIN, including later cascades; groups do not stack |

- Shield absorbs damage before HP and persists until consumed.
- Sapphire reduction lasts until the next enemy attack.
- Citrine expires after the current SPIN and its cascades; it does not change damage already resolved.
- Match 3 has no gem-color effect.
- Playtest balance baseline: player starts at 120 HP, the first test enemy has 180 HP and deals 10 damage per retaliation. Base damage, healing and cascade falloff values remain provisional and tunable. Emerald heals 3 HP per gem.

## 5. Tactical Stance data

The selected stance is one of:
- `assault`: +15% Ruby and Amethyst damage for the SPIN.
- `guard`: reduces the next enemy attack by 25%.
- `focus`: +25% Emerald healing.

If no stance is selected, resolution is neutral. Guard and Sapphire reductions stack with a 50% cap. Stance selection must not silently default to Assault.

## 6. Enemy and encounter data

Enemy definitions are validated by `EnemyEncounterResolver.create_encounter()` and contain:
- A unique, stable `id`.
- A positive integer `max_hp`.
- A `behavior` identifier from `fast_attacker`, `heavy_attacker`, `high_defense`, `magic_user` or `feint_attacker`.
- Non-empty `attack_tell` and `attack_intent` identifiers so presentation can communicate a readable warning.
- Optional `physical_resistance` and `magic_resistance` values in the inclusive range 0.0–1.0.
- Optional `is_boss` boolean. Localized display text and presentation references remain data/presentation concerns.

The resolver owns encounter order and active enemy HP, but does not invent enemy stats, attack damage, attack cadence or behavior-specific effects. Those values and behavior implementations must come from approved enemy definitions and later GDD-aligned work.

A cascade is an explicit transaction:
1. Call `begin_cascade` before applying its damage.
2. Apply each cascade damage result to the currently active enemy.
3. Once an enemy reaches zero HP, further damage in that cascade is ignored; the next enemy is marked pending and cannot retaliate.
4. Call `finish_cascade` after the entire cascade. Only then does the next enemy become active.
5. An enemy may retaliate only outside cascade resolution, while alive, and while the encounter is not complete.

For bosses, phase 1 is above 70% HP, phase 2 begins at or below 70%, and phase 3 begins at or below 30%. The resolver reports phase changes; presentation owns the clear transition signal and its approximately 1–2 second transition window.

## 7. Progression and equipment data

The approved MVP progression includes XP, Level and Gold, with two equipment slots: Weapon and Armor. Rarity tiers are Common, Uncommon, Rare, Epic and Legendary. Epic/Legendary equipment may have special abilities. A simple shop and upgrade path are in scope.

Do not reintroduce superseded action-game skill trees, sword subtypes, an accessory slot, run-based healing inventory, an armor stat model or old checkpoint/death-run contracts unless a later GDD revision explicitly approves them.

## 8. Save data boundary

Save data must be local and usable offline. It may contain only durable profile/progression values, owned/equipped gear, settings and the current game state needed to resume safely. Never serialize live Godot Nodes, scene-tree references or transient UI objects.

The exact save schema and atomic recovery implementation are not yet complete. Add a versioned schema and migration tests when the save/resume feature is implemented; do not claim persistence exists merely because this contract describes the boundary.

## 9. Validation

Validate:
1. Gem IDs, board dimensions and board cell values.
2. Horizontal/vertical line qualification, intersecting-run merging, and group size.
3. Cascade ordering and termination.
4. Gem effect application and one-use/one-SPIN lifetimes.
5. Stance normalization and neutral default behavior.
6. Enemy resistance and HP boundaries.
7. Save schema/version once save implementation is introduced.

## 10. Deferred scope

Seven regions, three bosses per region, special realms, enemy society, wars, memory network, Apex/evolution and other advanced systems remain deferred beyond the core MVP. They must not block the playable core game.
