# The Nameless Warrior — Approved Game Design Summary v1.2b

**Status:** User-approved baseline with playtest revisions 1.2a and 1.2b applied on 11 December 2026. This document remains the current gameplay source of truth, with the later approved SPIN-style amendment in Section 5 taking precedence over the earlier stance/effect descriptions.
**Supersedes:** Detailed Game Specification v1.1, Final Amendment v1.1-A, and earlier real-time action-game control/combat proposals.

## 1. Game identity

A dark-fantasy gem-combat game for Android. The player progresses through hostile lands by using a simple spin action to create gem matches that attack, defend, and recover through potions, while building momentum through cascades. The experience should be easy to understand, replayable, and strategically interesting without excessive system complexity.

## 2. Core loop and controls

**CHOOSE STYLE → SPIN → MATCH → APPLY STYLE EFFECT → CASCADE → REWARD → PROGRESS → SPIN AGAIN**

- The board is a 6×6 grid using five gem colors. Each SPIN generates a fresh random 6×6 result through six vertical slot reels.
- Before each SPIN, the player selects one of three styles: **Attack**, **Defense**, or **Recovery**. A potion, when used, must be activated before SPIN.
- The player presses one primary **SPIN** button. All six vertical reels accelerate downward together, maintain a steady continuous rotation with symbols changing as they pass the reel boundary, then decelerate smoothly and stop together with a synchronized landing to reveal a fresh random 6×6 result. The game then checks for qualifying matches, clears them, and applies gravity so gems above fall into empty spaces while new gems enter from the top. Cascades resolve automatically.
- No manual gem dragging, manual rotation, real-time movement, jump, dodge, or quick/heavy attack controls.
- All match groups from the same board state resolve together. Gravity and refill then continue cascades until no matches remain.

## 3. Match rules

- A match requires at least three same-color gems in one continuous horizontal or vertical line.
- Intersecting qualifying lines merge into one L, T, or cross group only when they share one or more cells.
- Same-color gems merely adjacent to a qualifying line are excluded unless they belong to another qualifying line. Diagonal adjacency never counts.
- All groups on a board resolve together.
- Match 3 removes the group and counts as a successful match, but causes no damage and activates no style gauge.
- Match 4 or more activates the corresponding gem's style contribution. Match 5 is stronger; match 6+ scales with group size.
- **Playtest revision 1.2b:** Match detection now requires horizontal or vertical lines of at least three. Only intersecting qualifying lines merge; incidental adjacent gems are excluded.
- **Playtest revision 1.2a:** the enemy retaliates after every completed SPIN, even when a match occurs. A successful match no longer grants a risk-free turn.
- If the enemy is defeated during the cascade, it does not retaliate.
- If an enemy dies during a cascade, finish resolving the cascade. The defeated enemy receives no further damage; the next enemy enters after the cascade is complete.

## 4. Gem contributions

| Gem | Contribution for Match 4+ |
|---|---|
| Ruby | Attack Stack; contributes physical attack |
| Amethyst | Attack Stack; contributes magic attack |
| Sapphire | Defense Stack |
| Emerald | Recovery Stack; enhances a potion's recovery effect, never direct HP healing |
| Citrine | Separate Citrine Stack that enhances the currently selected style |

- Match 3 has no gem-color effect and does not add to a style Stack.
- Gems of a style that is not currently selected are banked in that style's Stack for later use.
- Only the selected style's effect is applied during a SPIN. Non-selected style effects do not activate.
- Attack uses Ruby and Amethyst contributions. Existing provisional base damage is 10 per activated gem before enemy resistance and cascade falloff; the selected Attack Stack combines stored and current Attack contributions.
- Defense uses Sapphire contributions. Its final conversion to damage reduction is a balance parameter and must not be guessed.
- Recovery uses a potion. Emerald contributes only to the potion's effectiveness; Emerald never heals HP by itself. Without a potion, Emerald has no recovery effect.
- Shield, if produced by a separately approved effect, absorbs damage before HP and persists until consumed. Do not create Shield from Emerald overflow under this amended style model.

## 5. Approved SPIN styles, Stack and potion rules

This section records the user's later approved design decisions and supersedes the older Assault / Guard / Focus modifiers and direct Emerald healing described in earlier drafts.

**Approved style model: Attack / Defense / Recovery.**
The carry limit is at most 5 potions per encounter.

### Attack
- Ruby and Amethyst Match 4+ contributions fill the Attack Stack when Attack is not selected.
- When Attack is selected, its stored Stack combines with the current SPIN's Ruby/Amethyst contributions and is consumed; the Attack gauge then resets to zero.
- Attack damage remains subject to the existing enemy resistance and cascade rules.

### Defense
- Sapphire Match 4+ contributions fill the Defense Stack when Defense is not selected.
- When Defense is selected, its stored Stack combines with current Sapphire contributions and is consumed; the Defense gauge then resets to zero.
- The final conversion from Defense Stack units to defense strength remains a balance parameter, not an approved numeric formula.

### Recovery
- Recovery uses potions as its main healing source. Potions are activated before SPIN, not during cascade resolution.
- The player may carry at most **5 potions per encounter**, and may use at most one potion for a SPIN.
- Emerald Match 4+ contributions fill the Recovery Stack when Recovery is not selected.
- When Recovery is selected with a potion armed, the stored Recovery Stack combines with current Emerald contributions and is consumed. Emerald enhances that potion's recovery effect; it does not heal HP directly.
- Without a potion, Emerald has no recovery effect and Recovery Stack is not consumed.
- Potion recovery is percentage-based. The exact percentage and Emerald enhancement formula remain unapproved and must not be invented.

### Shared Stack rules
- Attack, Defense and Recovery each have their own separate, finite-capacity gauge.
- A selected style uses all of its accumulated Stack plus the current SPIN contribution, then resets that style's gauge to zero.
- All other style gauges persist when switching styles; changing the selected style never erases them.
- Each gauge has a finite capacity. Any amount that would exceed capacity is lost rather than carried over.
- Citrine has a separate Stack. It enhances the selected style's current effect; it is not an independent attack, defense or healing effect.
- Exact capacities for all four gauges, Citrine's enhancement rate, Defense conversion and potion recovery parameters remain unresolved. Implement these as required configuration values; do not insert illustrative values into the live game.

## 6. Enemies and bosses

Enemy types should create different tactical choices, not just different health values:
- Fast Attacker
- Heavy Attacker
- High Defense
- Magic User
- Feint Attacker

Enemy attacks must communicate clear tells/warnings. The player should be able to learn patterns and respond through style choice and gem outcomes. Avoid unavoidable attacks without readable warning.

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
- All five gem colors and their approved style contributions.
- Attack, Defense and Recovery style selection with separate Stack gauges.
- Potion inventory and Recovery flow with the approved five-potion encounter limit.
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
