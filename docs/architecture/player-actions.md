# Player Action Input Foundation — Round 0.8

**Status:** Phase 0 / Round 0.8 implementation candidate  
**Scope:** Touch/keyboard attack input, quick/heavy classification, action feedback and test coverage.

## Attack input contract

- The shared InputMap action is `attack`.
- Keyboard fallback: J or Z.
- Android touch: the central sword button presses the same InputMap action on button-down and releases it on button-up.
- A short press is classified as `quick`; holding for at least the configurable `heavy_attack_hold_seconds` threshold is classified as `heavy`.
- The current threshold is a provisional input-usability default, not a combat balance value. It must be play-tested and tuned before combat balance is finalized.
- The player emits `attack_requested(attack_kind)`; the demo displays localized feedback.

## Boundaries

This round does not implement attack animations, hitboxes, damage, hit validation, HP/Armor, enemies, boss behavior, cooldowns, stamina, or progression. Dodge remains an intent signal; actual dodge movement and combat invulnerability are deferred to a later combat implementation round.

## Validation

Automated checks verify that the attack InputMap action exists, short/held durations classify correctly, the touch button presses/releases the shared action, action signals update localized feedback, and existing movement/dodge/back-navigation behavior remains covered. Android device testing is still required for actual touch behavior and layout.
