# Player Foundation & Input Architecture

**Status:** Phase 0 / Round 0.7 implementation baseline  
**Scope:** Player actor structure, movement input contract, touch controls and locomotion states.

## Responsibilities

- `PlayerInput` is the single owner of stable input action definitions.
- `Player` is a scene-owned `CharacterBody2D`; it owns horizontal locomotion, jump velocity, gravity and its local locomotion state.
- `PlayerTouchControls` is an optional Control overlay. It translates press/hold/release into the same InputMap actions used by keyboard input.
- The player emits `dodge_requested` as an intent signal. Dodge movement, invulnerability, stamina/cooldowns and combat consequences are not implemented in this round.

## Input actions

| Action | Keyboard fallback | Touch control |
|---|---|---|
| `move_left` | A / Left Arrow | ← |
| `move_right` | D / Right Arrow | → |
| `jump` | Space / W / Up Arrow | ↑ |
| `dodge` | Shift / X | ↻ |

Touch controls are intentionally a reusable overlay scene and are not attached to the Phase 0 bootstrap screen.

## Player state machine

- `IDLE`: grounded and no horizontal input.
- `RUN`: grounded with horizontal input.
- `JUMP`: airborne with upward vertical velocity.
- `FALL`: airborne with downward or neutral vertical velocity.

The state machine reports transitions through `state_changed`. It does not own animation, hitboxes, attacks or enemy interactions.

## Explicit exclusions

No attack/combo, dodge execution, damage, HP/Armor, stamina, combat, enemy, boss, progression, inventory, equipment, save/load or gameplay HUD implementation. These require later approved rounds.

## Validation

CI imports the Godot project before running the player foundation tests. The tests verify the Player scene type, all four InputMap actions, all locomotion state branches, dodge intent signaling and the reusable touch-controls scene.
