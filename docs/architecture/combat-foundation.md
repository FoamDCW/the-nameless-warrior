# Combat System Foundation — Round 0.9
**Status:** Phase 0 / Round 0.9 implementation candidate
## Ownership
- PlayerController owns locomotion and forwards the quick/heavy attack event.
- Scene-owned CombatController owns transient attack phases; it is not an autoload.
- AttackDefinition Resources hold stable IDs and phase durations.
- UI observes phase signals but does not own combat state.
## Attack lifecycle
IDLE → STARTUP → ACTIVE → RECOVERY → IDLE. A second attack is rejected until IDLE. Combo/cancel rules are deferred.
## Data and timing
Quick and Heavy use separate Resources. Current durations are provisional technical defaults, not final combat balance, and require later play-testing. All durations must be finite and greater than zero.
## Events
Signals expose attack start, phase changes and completion for future animation, hit validation, enemy tells, audio and telemetry.
## Explicit exclusions
No enemies/bosses, hitboxes, target selection, damage, HP/Armor, armor penetration, stun, hit reactions, dodge execution/invulnerability, combos, cancels, cooldowns, stamina, equipment, skills, progression, rewards or save behavior.
## Validation
Headless tests verify resource validity, unknown-kind rejection, overlap rejection, deterministic phase order and exactly-once completion. Android device testing remains required.
