# Equipment Systems Proposal v0.1 — The Nameless Warrior

**Status:** Design proposal only — NOT approved gameplay authority.  
**Related authority:** GDD v1.2b remains the only approved gameplay source of truth.  
**Purpose:** Design the MVP Weapon, Armor, Upgrade and Special Ability systems before setting permanent combat-balance values.

## 1. Design goals

- Preserve the simple SPIN → MATCH → EFFECT → ENEMY TURN loop.
- Make equipment choices understandable at a glance and meaningful over repeated play.
- Keep the MVP to the two approved slots: Weapon and Armor.
- Let equipment complement Ruby, Amethyst, defensive gems and Tactical Stances without adding extra combat buttons.
- Avoid runaway power growth, excessive currencies, random upgrade failure and complicated build trees.
- Keep every numerical value provisional until the complete equipment model can be tested together.

## 2. Equipment overview

The player equips exactly:
- **One Weapon** — improves offensive output.
- **One Armor** — improves survivability.

No accessory slot, equipment set bonuses, sockets, random stat rerolls or separate skill tree are proposed for the MVP.

Every item has:
- A stable item ID.
- A localized name and description key.
- A slot and rarity.
- A base stat profile.
- An upgrade level.
- Zero or one special ability.
- A source/drop-pool reference where applicable.

Owned item definitions are immutable. Upgrade level and ownership belong to the player's save/profile state.

## 3. Weapon proposal

A weapon's primary stat is **Power**. Power improves Ruby physical damage and Amethyst magic damage, so both offensive gem colors remain useful.

To create simple choices without introducing weapon classes or complex formulas, weapons may have one clear **Affinity**:
- **Balanced:** no gem-color preference.
- **Ruby affinity:** a modest bonus to Ruby damage.
- **Amethyst affinity:** a modest bonus to Amethyst damage.

Affinity is a preference, not a restriction. Every weapon can still use every gem and stance. Enemy resistance continues to matter.

Weapon special abilities are passive and require no extra button. Example design patterns:
- **First Strike:** once per SPIN, the first qualifying Ruby/Amethyst match receives a small bonus.
- **Cascade Echo:** once per SPIN, one later cascade receives a small bonus.
- **Finisher:** a modest bonus against an enemy below a clearly displayed HP threshold.

These are examples, not approved item effects or balance values. An individual weapon should have at most one special ability.

## 4. Armor proposal

Armor's primary stat is **Defense**. It reduces incoming enemy retaliation by a fixed amount per hit, with a minimum of 1 damage so that weak attacks cannot be made completely harmless.

Suggested resolution order:
1. Start with the enemy's base incoming damage.
2. Apply the existing Guard and Sapphire percentage reductions together, retaining their already-approved 50% combined cap.
3. Subtract the equipped armor's flat Defense.
4. Clamp final damage to at least 1.
5. Consume Shield before HP, as already specified in GDD v1.2b.

This keeps the existing Guard/Sapphire rule intact while giving armor a clear defensive role. The exact Defense values and whether every enemy attack is affected must be validated in playtests.

Armor special abilities are passive and require no extra button. Example design patterns:
- **Ward:** once per SPIN, reduce the first incoming hit further.
- **Recovery:** after winning an encounter, restore a small amount of HP.
- **Steadfast:** modestly improve a clearly defined defensive effect, such as Shield strength or duration, without changing Emerald's proposed role as a potion-effectiveness enhancer.

These are examples only. An individual armor item should have at most one special ability.

## 5. Rarity

Keep the approved rarity ladder:
- Common
- Uncommon
- Rare
- Epic
- Legendary

Proposed MVP interpretation:
- Common / Uncommon / Rare: stat profile only.
- Epic / Legendary: stat profile plus exactly one passive special ability.

Higher rarity should not automatically make every item strictly better in every situation. A lower-rarity item with a useful affinity or stat profile may remain a valid choice.

Mythic rarity is not included in this MVP proposal because it is not part of the current approved GDD v1.2b rarity list.

## 6. Upgrade proposal

- Upgrade range: **+0 to +5**.
- Upgrading costs Gold; no additional upgrade currency is required for the MVP.
- Each successful upgrade increases the item's primary stat.
- Upgrades never fail, destroy an item, downgrade it or reroll its properties.
- Upgrade cost rises by level, but exact costs and stat gains remain unset until combat modelling.
- Special abilities do not gain extra ranks in the MVP; this prevents stat growth and ability growth from multiplying uncontrollably.

The upgrade screen should show the current stat, next-level stat and Gold cost before confirmation.

## 7. Inventory, rewards and drops

- Keep a simple owned-equipment list with Weapon and Armor filters.
- The player can compare an item with the currently equipped item before equipping it.
- Comparison shows only the relevant primary stat, affinity (weapon), special ability (if any), rarity and upgrade level.
- Enemies can drop equipment from their defined drop pools; bosses can have a guaranteed or specially weighted reward, subject to later approval.
- Duplicate items may be sold for Gold. Do not add dismantling, crafting or material conversion to the MVP.
- Do not introduce an inventory capacity limit in the MVP unless testing demonstrates a real need.

Drop rates, Gold rewards and shop prices remain deliberately unspecified.

## 8. Special ability rules

- No special ability adds a new combat button or interrupts the SPIN loop.
- Abilities resolve automatically when their clearly described condition is met.
- Each equipped item can have no more than one ability.
- An ability must state its trigger, effect, limit and duration in plain language.
- Prefer deterministic triggers over random chance so players can understand why an effect happened.
- Once-per-SPIN effects reset at the start of the next SPIN.
- Weapon and Armor abilities may both activate during the same SPIN, but each obeys its own stated limit.
- Abilities must not silently bypass enemy resistance, Guard/Sapphire caps, Shield ordering or other approved rules.

## 9. Balance dependencies — do not finalize yet

Permanent combat values must wait until these are designed and tested together:
- Player base HP and enemy HP.
- Ruby and Amethyst base damage.
- Weapon Power, affinity bonuses and upgrade gains.
- Enemy retaliation damage and armor Defense.
- Guard and Sapphire reduction.
- Potion base recovery, Emerald's potion-effectiveness bonus, Recovery Stack, Shield generation and Armor abilities.
- Enemy resistances and boss phase behavior.
- Gold rewards, item drop rates and upgrade costs.

The 120 player HP / 180 enemy HP / 10 retaliation values currently present in the separate board-scroll PR are **prototype-only** and are not endorsed by this proposal.

## 10. Proposed implementation order

1. Approve or revise this design proposal.
2. Define item data schema and validation tests.
3. Implement equip/compare UI with placeholder values only.
4. Implement Gold-only upgrades with no failure.
5. Implement passive ability trigger rules and tests.
6. Add enemy drop pools and reward presentation.
7. Run combat simulations across gear levels, stances and enemy types.
8. Only then set and approve permanent balance values.

## 11. Explicitly out of scope for MVP

- Accessory slot.
- Equipment sets and set bonuses.
- Gems/sockets inside equipment.
- Randomized affixes and stat rerolls.
- Upgrade failure, breakage or downgrade.
- Crafting and dismantling currencies.
- Active abilities that add more combat buttons.
- Mythic rarity.
- Large skill trees or class/build restrictions.

---

**Approval note:** Nothing in this proposal changes GDD v1.2b. After user approval, the approved parts should be incorporated into a new GDD revision and corresponding data contracts before implementation.
