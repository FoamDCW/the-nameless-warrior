# The Nameless Warrior — Approved Game Design Summary v1.2b

**Status:** User-approved baseline with playtest revisions 1.2a and 1.2b applied on 11 December 2026. This document remains the current gameplay source of truth.
**Supersedes:** Detailed Game Specification v1.1, Final Amendment v1.1-A, and earlier real-time action-game control/combat proposals.

## 1. Game identity

A dark-fantasy gem-combat game for Android. The player progresses through hostile lands by using a simple spin action to create gem matches that attack, defend, heal, and build momentum through cascades. The experience should be easy to understand, replayable, and strategically interesting without excessive system complexity.

## 2. Core loop and controls

**SPIN → MATCH → ATTACK/DEFEND → CASCADE → REWARD → PROGRESS → SPIN AGAIN**

- The board is a 6×6 grid using five gem colors. Each SPIN generates a fresh random 6×6 result through six vertical slot reels.
- The player chooses one Tactical Stance before a spin: **Assault**, **Guard**, or **Focus**.
- The player presses one primary **SPIN** button. All six vertical reels accelerate downward together, maintain a steady continuous rotation with symbols changing as they pass the reel boundary, then decelerate smoothly and stop together with a synchronized landing to reveal a fresh random 6×6 result. The game then checks for qualifying matches, clears them, and applies gravity so gems above fall into empty spaces while new gems enter from the top. Cascades resolve automatically.
- No manual gem dragging, manual rotation, real-time movement, jump, dodge, or quick/heavy attack controls.
- All match groups from the same board state resolve together. Gravity and refill then continue cascades until no matches remain.

## 3. Match rules

- A match requires at least three same-color gems in one continuous horizontal or vertical line.
- Intersecting qualifying lines merge into one L, T, or cross group only when they share one or more cells.
- Same-color gems merely adjacent to a qualifying line are excluded unless they belong to another qualifying line. Diagonal adjacency never counts.
- All groups on a board resolve together.
- Match 3 removes the group and counts as a successful match, but causes no damage and activates no gem-color effect.
- Match 4 or more activates the gem's color effect. Match 5 is stronger; match 6+ scales with group size.
- **Playtest revision 1.2b:** Match detection now requires horizontal or vertical lines of at least three. Only intersecting qualifying lines merge; incidental adjacent gems are excluded.
- **Playtest revision 1.2a:** the enemy retaliates after every completed SPIN, even when a match occurs. A successful match no longer grants a risk-free turn.
- Guard reduces that retaliation by 25%; Sapphire reduces the next enemy hit by 25%; both stack up to 50%.
- If the enemy is defeated during the cascade, it does not retaliate.
- If an enemy dies during a cascade, finish resolving the cascade. The defeated enemy receives no further damage; the next enemy enters after the cascade is complete.

## 4. Gem effects

| Gem | Match 4+ effect |
|---|---|
| Ruby | Physical damage |
| Amethyst | Magic damage; useful against enemies resistant to physical damage |
| Sapphire | Reduces the next enemy attack by 25%; applies once even if multiple groups form |
| Emerald | Restores HP; healing beyond full HP becomes Shield |
| Citrine | Adds 25% damage for the current SPIN, including later cascades; multiple groups do not stack |

- Shield absorbs damage before HP and persists until consumed.
- Sapphire's reduction lasts until the next enemy attack.
- Citrine's bonus ends when the current SPIN and its cascades end; it does not retroactively increase damage already resolved.
- Match 3 has no gem-color effect.
- Current balance values are provisional and must be tested: base Ruby/Amethyst damage is 10 per gem; Emerald healing is 3 HP per gem. Player/enemy HP and retaliation values remain at the existing prototype baseline until Weapon, Armor, upgrades and special abilities are designed together.
- Cascade damage falloff is provisional: cascade indices 1–5 = 100%, 6 = 75%, 7 = 50%, 8+ = 25%.

## 5. Tactical Stances

- **Assault:** +15% Ruby and Amethyst damage for the spin.
- **Guard:** reduces the next enemy attack by 25%.
- **Focus:** +25% Emerald healing. With the reduced Emerald base value, a four-gem match restores 15 HP before other effects.
- Guard and Sapphire reductions stack, capped at 50%.
- If no stance is selected, combat resolution is neutral; do not silently apply Assault.
- SPIN generates a fresh random reel result and does not guarantee a match. If the stopped board contains no qualifying match, no gem effect is activated; the normal enemy retaliation rule still applies.

## 6. Enemies and bosses

Enemy types should create different tactical choices, not just different health values:
- Fast Attacker
- Heavy Attacker
- High Defense
- Magic User
- Feint Attacker

Enemy attacks must communicate clear tells/warnings. The player should be able to learn patterns and respond through stance and gem outcomes. Avoid unavoidable attacks without readable warning.

Bosses have three phases, changing at 70% and 30% HP. Phase transitions last approximately 1–2 seconds and must communicate the change clearly. Thresholds and timings are subject to playtesting.

## 7. Progression and content

- Progression includes XP, Level, and Gold.
- MVP equipment has two slots: **Weapon** and **Armor**.
- Rarity tiers: Common, Uncommon, Rare, Epic, Legendary.
- Epic and Legendary items may have special abilities.
- Include a simple shop and upgrade path.
- Long-term content plan: seven regions, with three bosses per region, delivered incrementally.
- Additional advanced systems and special realms are deferred until after Phase 2 and are optional; they must not block completion of the core game.

## 8. MVP scope

The first playable milestone must include:
- Visible 6×6 board and one SPIN button.
- Match detection and automatic cascade resolution.
- All five gem colors and their approved effects.
- Tactical Stance selection.
- Two or three enemy types and one boss.
- HP, XP, Level, Gold, Weapon and Armor.
- Rewards and a basic progression loop.
- Tutorial, local save/resume, Thai/English support.
- Android APK that can be installed and played on the user's device.

The rules engine and an exported debug APK alone do not constitute a playable MVP. The visible board, player interaction, enemy encounter loop, and on-device validation are required.

## 9. Technical and workflow constraints

- Android only; portrait orientation; Godot 4.7.2 Stable; GDScript; Compatibility renderer.
- Offline-first with local save.
- Work through GitHub branches and pull requests. Review diffs and require CI success before merge.
- Keep balance values explicitly provisional until tested.
- Older action-game documents and prototypes are historical/legacy only and must not be treated as gameplay requirements.
