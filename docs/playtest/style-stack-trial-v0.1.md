# Style / Stack Playtest Values v0.1

**Status:** Temporary playtest configuration only. These values are not approved final balance and do not amend GDD v1.2b.

This configuration exists solely to make Attack / Defense / Recovery and all four Stack gauges playable for user testing. If the playtest passes, these values will be reviewed and only then promoted into the live balance configuration.

| Parameter | Temporary value |
|---|---:|
| Attack Stack capacity | 20 units |
| Defense Stack capacity | 20 units |
| Recovery Stack capacity | 20 units |
| Citrine Stack capacity | 10 units |
| Attack damage per consumed Attack unit | 10 |
| Temporary prototype character Defense stat | 10 (trial only; matches the example) |
| Defense mitigation | Flat character Defense stat after a Sapphire match |
| Defense Stack counter-reflection | 50% of the incoming enemy attack |
| Potion base recovery | 30% max HP |
| Recovery bonus per consumed Emerald unit | 2% max HP |
| Citrine bonus per consumed Citrine unit | 2% |
| Citrine bonus cap | 30% |

## Board distribution — C-style small clusters

- Every generated 6×6 board contains exactly 9 Ruby, 9 Sapphire, 9 Emerald, and 9 Citrine gems.
- The generator gently favors placing a gem beside one of the same type, creating nearby pairs and small clusters while retaining randomized positions.
- Straight matches of three or more are still forbidden on the initial board; the player must SPIN to create matches.
- The seeded generator remains reproducible. Automated tests check exact counts, absence of opening matches, and a minimum amount of adjacency across 100 seeds.

## Implemented playtest behavior

- Ruby is the only Attack gem and contributes to Attack Stack.
- Sapphire contributes to Defense Stack.
- Emerald contributes to Recovery Stack and only enhances a potion.
- Citrine is the Enhance gem; it contributes to its own Stack and enhances the selected style.
- The selected style consumes its own stored + current units when its effect is usable; other gauges persist.
- Enhance boosts the selected style as soon as that style has a usable Stack/effect; the selected Stack does not need to be full.
- If the selected Stack becomes full during the current SPIN while Enhance is available, defer the entire activation: preserve the full Stack and Enhance for the next SPIN.
- At the start of the next SPIN, a Stack that was already full plus available Enhance triggers that style's ultimate move. Consume the full selected Stack and Enhance together.
- If a selected Stack is already full but no Enhance is available, it resolves as the normal full-Stack effect.
- If the selected style has no usable Stack/effect, retain Enhance until that style can use it; no style switch is required.
- Enhance is consumed only when normal enhancement or the ultimate is actually activated.
- Overflow is discarded at the configured capacity.
- A potion is armed before SPIN, only while Recovery is selected; max five per encounter and one per SPIN.
- Recovery without a potion does not heal and does not consume Recovery/Citrine Stack.
- When Defense is selected and the current SPIN finds no Sapphire match, the enemy attack deals full damage; the saved Defense Stack remains banked and other gem Stacks continue accumulating.\n- When the current SPIN finds Sapphire, activate the character's flat Defense stat for the next enemy hit: incoming damage 18 against Defense 10 becomes 8 damage.\n- Spending Defense Stack also reflects 50% of the enemy's raw incoming attack back to the enemy. The playable encounter applies this reflected damage to enemy HP and reports it in Thai/English UI.\n- The current prototype initializes character Defense to 10 solely as a temporary test value; it is not final character or equipment balance.\n- Defense mitigation and reflection each apply to one enemy attack only.

## Promotion gate

Do not copy these values into the approved GDD or final balance data until the user has tested the APK and explicitly accepts the results. Record feedback on: perceived Attack value, Defense survivability, potion usefulness, Stack pacing, Citrine impact, and whether any style feels mandatory or weak.


## Build status
The branch is configured to run the Android Debug APK workflow on every push. Treat CI success as code/build validation only; on-device playtesting is still required before promotion.
