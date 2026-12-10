# Player Foundation & Input Architecture

**Status:** Phase 0 / Round 0.7 implementation baseline  
**Scope:** Player actor structure, movement input contract, touch controls, locomotion states and an on-device test arena.

## Responsibilities

- `PlayerInput` is the single owner of stable input action definitions.
- `Player` is a scene-owned `CharacterBody2D`; it owns horizontal locomotion, jump velocity, gravity and its local locomotion state.
- `PlayerTouchControls` translates press/hold/release into the same InputMap actions used by keyboard input.
- `PlayerDemo` provides a small arena reachable from the bootstrap screen. It displays the current locomotion state, includes the touch overlay and offers a return button.
- The player emits `dodge_requested` as an intent signal. Dodge movement, invulnerability, stamina/cooldowns and combat consequences are not implemented in this round.

## Input actions

| Action | Keyboard fallback | Touch control |
|---|---|---|
| `move_left` | A / Left Arrow | ← |
| `move_right` | D / Right Arrow | → |
| `jump` | Space / W / Up Arrow | ↑ |
| `dodge` | Shift / X | ↻ |

The demo can be opened with **Try Controls / ทดลองควบคุม** from the bootstrap screen. Touch controls sit along the bottom edge; the back button remains at the top.

## Player state machine

- `IDLE`: grounded and no horizontal input.
- `RUN`: grounded with horizontal input.
- `JUMP`: airborne with upward vertical velocity.
- `FALL`: airborne with downward or neutral vertical velocity.

The demo shows the live state and a message when the dodge intent signal is emitted. Dodge is deliberately not animated or executed yet.

## Explicit exclusions

No attack/combo, dodge execution, damage, HP/Armor, stamina, combat, enemy, boss, progression, inventory, equipment, save/load or gameplay HUD implementation. These require later approved rounds.

## Validation

CI imports Godot resources before tests, verifies the player foundation and instantiates the player demo headlessly. The demo test checks the player, HUD, return button and attached touch overlay. Android device testing is still required to validate actual touch feel and layout.
