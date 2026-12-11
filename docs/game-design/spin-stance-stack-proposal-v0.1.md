# SPIN Stance & Carry-over Stack Proposal v0.1 — The Nameless Warrior

**Status:** Design proposal for user review — NOT approved gameplay authority.  
**Related documents:** GDD v1.2b remains the current approved gameplay source of truth. Equipment Systems Proposal v0.1 remains a separate unapproved draft.  
**Purpose:** Define the proposed Assault / Guard / Recovery stance model, carry-over Stack gauges, Citrine enhancement, and potion interaction before any GDD or gameplay-code changes.

## 1. Design goals

- Keep the core loop simple: choose one stance, optionally prepare a potion, press SPIN, resolve matches, then resolve the enemy turn.
- Make the chosen stance determine the only primary effect category for that SPIN.
- Ensure non-matching gem effects are not wasted: eligible matches bank Stack for later use.
- Allow banked Stack to combine with new matching results on a later SPIN.
- Limit stored power with visible gauge caps to protect combat balance.
- Keep Assault, Guard and Recovery useful in different situations without making one universally optimal.
- Keep numerical tuning provisional until Weapon, Armor, upgrades, enemy behavior and the full encounter loop can be tested together.

## 2. Core stance rule

Each SPIN has exactly one selected stance:

- **Assault:** the SPIN's primary effect is Attack.
- **Guard:** the SPIN's primary effect is Defense.
- **Recovery:** the SPIN's primary effect is potion-based Recovery.

The selected stance does not convert one gem color into another effect. Instead:
- Eligible matches related to the selected stance contribute to that stance's current-SPIN result; they are not also banked.
- Eligible matches related to the other stances are converted into their corresponding stored Stack.
- Citrine enhances the selected stance only when that SPIN produces a valid effect for it; otherwise Citrine is banked.
- A SPIN never directly produces Attack, Defense and Recovery as simultaneous primary effects.

This is a proposed replacement for the current GDD stance/effect mapping, not a change to GDD v1.2b yet. In particular, the current GDD's Focus stance must be reconciled with the proposed Recovery stance during the next GDD revision.

## 3. Gem-to-Stack mapping

| Gem | Associated gauge / role | When its stance is selected | When another stance is selected |
|---|---|---|---|
| Ruby | Attack Stack | Contributes physical attack | Adds to Attack Stack |
| Amethyst | Attack Stack | Contributes magic attack | Adds to Attack Stack |
| Sapphire | Defense Stack | Contributes defense | Adds to Defense Stack |
| Emerald | Recovery Stack | Improves the potion's recovery effect; does not heal independently | Adds to Recovery Stack |
| Citrine | Citrine Stack / enhancement | Enhances the selected stance's result | Adds to Citrine Stack |

Only qualifying effect matches generate an effect or Stack. Match 3 remains a clear-only match under the current approved match rules. Match 4+ and size scaling continue to follow the approved match rules, subject to balance testing.

Ruby and Amethyst share one Attack gauge because both contribute to the same Attack stance, while retaining their physical/magic damage identities when used.

## 4. Stack gauges and carry-over behavior

The proposed UI has four separate, visible gauges:

1. Attack Stack
2. Defense Stack
3. Recovery Stack
4. Citrine Stack

Rules:
- Each gauge has a finite capacity.
- Stack persists across SPINs and stance changes until used or the encounter ends, subject to the final save/encounter rules.
- When a gauge is full, additional Stack of that type is discarded; it does not overflow into another gauge.
- Switching stance never clears unrelated gauges.
- Only matches belonging to a non-selected stance are banked. Matches belonging to the selected stance are resolved in the current SPIN and are not duplicated into Stack.
- Stack gained during cascades follows the same rule as the initial match.
- The exact gauge capacities and the conversion from matched gems / match size to Stack points are intentionally unset.

### 4.1 Using a stance's stored Stack — proposed rule

When the player selects a stance, its stored Stack is released only if the current SPIN produces at least one qualifying Match 4+ result for that stance. The stored amount is combined with all eligible current-SPIN results, including cascades, and used once as a single SPIN total. The consumed gauge then returns to zero. If there is no qualifying current-SPIN result for that stance, its stored Stack remains untouched. This prevents a player from cashing out a stored gauge on a no-match turn.

This follows the user's selected **Option A: consume all stored Stack**.

- Assault consumes all Attack Stack and combines it with current Ruby/Amethyst attack results.
- Guard consumes all Defense Stack and combines it with current Sapphire defense results.
- Recovery consumes Recovery Stack only when a potion is used and the current SPIN produces a qualifying Recovery result; it combines with the potion and eligible Emerald results.
- If Recovery is selected but no potion is used, Recovery Stack and Emerald-derived Recovery points are retained/banked; they do not heal and are not consumed.
- Other gauges remain stored.
- Citrine Stack is consumed only when the selected stance produces a valid effect to enhance. If there is no valid effect, stored Citrine remains, and any eligible Citrine match from that SPIN is added to its gauge.

A small qualifying match is enough to release the stored gauge; a SPIN with no qualifying match for the selected stance cannot release it. The rule is deliberately conservative and must be playtested for feel and fairness.

### 4.2 Recovery without a potion

Emerald is not an independent healing source in this proposal. Its role is to increase the effectiveness of a potion.

Proposed behavior:
- The player may select Recovery and choose whether to use a potion before SPIN.
- A potion provides its base percentage-based HP recovery.
- Eligible Emerald matches and stored Recovery Stack increase the potion's recovery effectiveness.
- If no potion is used, Emerald does not heal by itself.
- If no potion is used, retain Recovery Stack and do not consume it. Emerald matches in that SPIN are added to Recovery Stack rather than being discarded.
- A potion can still provide its base recovery even if no Emerald match occurs.
- Healing cannot exceed maximum HP.

This keeps potions important while making Emerald valuable as a multiplier/enhancer rather than a second independent healing source.

## 5. Potion rules

User-selected design direction:
- Maximum carried quantity: **5 potions per encounter**.
- Recovery model: **percentage of maximum HP**.
- Use timing: before SPIN only.
- Maximum use: one potion per SPIN.
- Potion use is optional; selecting Recovery does not automatically consume one.
- Potion is consumed when confirmed/used.
- The potion's base percentage and Emerald/Citrine bonus formula remain provisional.
- The enemy does not retaliate immediately when the potion is used; normal enemy-turn resolution still occurs after the SPIN if the enemy remains alive.
- Potion use is unavailable at full HP and during SPIN resolution / enemy turn.

No fixed recovery percentage is approved in this proposal.

## 6. Citrine enhancement

Citrine is a universal stance enhancer, not a fourth primary combat stance.

- Citrine increases the effectiveness of the selected stance only when that SPIN has a valid effect to enhance.
- If the selected stance has no valid effect in that SPIN, current eligible Citrine is added to Citrine Stack.
- Stored Citrine Stack enhances the next valid selected-stance result and is consumed only when actually applied.
- Current-spin Citrine and stored Citrine are combined into one enhancement pool and consumed once; the final additive/multiplicative conversion remains a tuning variable.
- Citrine must not independently create damage, defense or healing.
- Citrine's bonus must have a finite cap.
- For Recovery, Citrine enhances potion recovery; it does not heal independently.
- Exact formula, cap, and whether Citrine's current-spin match and banked Citrine Stack are combined additively or multiplicatively remain open for balance testing.

## 7. SPIN resolution order — proposed

1. Player selects Assault, Guard or Recovery.
2. During the preparation window, player may use one potion if Recovery is selected and HP is not full.
3. Player presses SPIN; the board performs its approved movement/refill behavior.
4. Match detection resolves according to the approved horizontal/vertical line rules.
5. Resolve all cascades as part of this SPIN transaction. For every eligible Match 4+ group, collect selected-stance results and bank non-selected-stance results; Match 3 remains clear-only.
6. After all cascades finish, combine the selected stance's current-SPIN results with its eligible stored Stack. Consume that stored gauge at most once; if the required qualifying match is absent, retain the gauge.
7. Combine eligible current-spin Citrine with stored Citrine. Apply and consume that enhancement pool only if the selected stance has a valid effect; otherwise retain stored Citrine and bank current eligible Citrine.
8. Apply the selected primary effect once:
   - Assault: resolve aggregated physical/magic damage.
   - Guard: establish the defensive effect for the next enemy attack.
   - Recovery: if a potion was used, resolve its base recovery and any eligible Emerald / Recovery Stack / Citrine enhancement. Without a potion, do not heal and retain Recovery Stack.
9. If the enemy is defeated, it does not retaliate. Otherwise, the enemy takes its normal turn.
10. Update gauges and present clear feedback showing Stack gained, Stack consumed, and effect applied.

All cascades belong to one SPIN transaction. Each relevant stored gauge can be consumed at most once per SPIN; current-SPIN matches are aggregated before applying effects.

## 8. Balance principles for the three stances

The three stances should have comparable strategic value over a complete encounter, not identical numerical outputs.

### Assault
- Strength: reduces enemy HP and can prevent future retaliation by defeating the enemy sooner.
- Cost / weakness: gives up immediate defensive and recovery effects for that SPIN.
- Balance risk: high burst damage plus stored Attack Stack and Citrine could end encounters too quickly.

### Guard
- Strength: reduces incoming damage and can preserve HP across longer encounters.
- Cost / weakness: gives up immediate Attack and Recovery effects for that SPIN.
- Balance risk: repeated defensive turns could make encounters too safe, especially when Armor and Shield are included.

### Recovery
- Strength: restores HP and can extend the player's ability to continue an encounter or a sequence of encounters.
- Cost / weakness: consumes a limited potion, uses a SPIN, and may not be worthwhile near full HP.
- Balance risk: potion percentage, Emerald enhancement, Recovery Stack and Citrine could create excessive sustain or make potion use feel mandatory.

### Shared fairness requirements
- Every stance must have useful situations and a clear opportunity cost.
- No stance should be the best choice in every encounter or at every HP level.
- Stack caps and conversion rates must be tuned together, not independently.
- Evaluate the value of an Attack SPIN by damage dealt and enemy retaliation prevented; Guard by damage actually prevented; Recovery by HP restored and potion resources spent.
- Compare outcomes over multiple SPINs and full encounters, not only one-turn numbers.
- Gear must be included in final balance tests: Weapon Power / affinity / passives, Armor Defense / passives, upgrades, enemy resistance, enemy damage, Shield and boss phases.

## 9. Numerical values deliberately left open

Do not treat the following as approved values:
- Capacity of each of the four gauges.
- Stack points granted per qualifying gem / match size.
- Whether Attack Stack is converted into physical/magic damage proportionally or by the current matched color mix.
- Defense Stack conversion to damage reduction / Shield / other defensive value.
- Recovery Stack and Emerald percentage bonus.
- Potion base recovery percentage.
- Citrine Stack conversion rate and maximum bonus.
- Any caps on combined Guard, Sapphire, Armor, Shield and passive abilities.
- Whether unused Stack persists between encounters or resets at encounter end.

These values must be modeled and playtested together with the equipment proposal before permanent combat balance is approved.

## 10. Required playtest matrix

At minimum, compare:
- Assault / Guard / Recovery against low-HP, high-damage, high-defense and multi-phase enemies.
- Players with no gear, baseline gear, and upgraded Weapon / Armor.
- Low, medium and high starting HP.
- Recovery with potion + Emerald; potion without Emerald; no potion with stored Recovery Stack.
- Low and full Stack gauges; near-cap overflow; stance switching over many SPINs.
- Citrine stored and applied to each of the three stances.
- Multiple cascades in one SPIN.
- Long encounters and sequences of encounters.

Track:
- Average encounter duration.
- Player HP lost and recovered.
- Enemy damage dealt and prevented.
- Potions consumed per encounter.
- Frequency of gauge overflow.
- Frequency of each stance selected and whether one dominates.
- Win rate and remaining HP by enemy type / gear level.

## 11. Open decisions before final GDD revision

The following are not settled by this proposal and must be resolved before implementation:
1. Exact gauge capacities and Stack point conversion.
2. Exact potion base recovery percentage and Emerald/Citrine bonus formulas.
3. Whether the proposed no-potion Recovery retention rule feels fair in playtesting.
4. Whether requiring a qualifying current-SPIN match before releasing stored stance Stack feels fair and understandable.
5. Whether Citrine enhancement pool should be additive or multiplicative, and its cap.
6. Final gauge caps, conversion rates and potion percentages after playtesting.
7. Confirm the exact encounter boundary for Stack and potion resets; this proposal treats one enemy battle as one encounter for testing, but this must be checked against the intended run structure.
8. Reconcile Recovery with the existing GDD Focus stance and legacy Emerald healing / Shield rule before any GDD revision.
9. Reconcile Emerald and Citrine with equipment passives only after those passives are approved.

## 12. Approval and implementation boundary

- This document is a proposal only.
- It does not amend GDD v1.2b and does not authorize code changes.
- The existing approved match geometry and core SPIN interaction remain unchanged unless a later approved GDD revision says otherwise.
- After review, the user may approve, reject or request revisions to this proposal.
- Only after explicit approval should the agreed rules be incorporated into a new GDD revision and implementation/data contracts.
- Numerical tuning should remain provisional until playtests include Weapon, Armor, upgrades, special abilities and enemy variations.

---
