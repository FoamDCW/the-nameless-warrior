# Player Dodge — Round 0.8

**Status:** Phase 0 / Round 0.8 implementation scope  
**Authority:** Detailed Game Specification v1.1 + Final Amendment v1.1-A  
**Engine:** Godot 4.7.2 Stable / GDScript / Compatibility

## Goal

Upgrade the Round 0.7 dodge intent into a visible, controllable short backstep that can be tested on an Android device. This is a player-movement feature, not a complete combat dodge.

## Behavior

- Keyboard Shift/X and the Android touch dodge button use the same player command.
- A dodge moves opposite the player's current facing direction, matching the approved retreat/backstep behavior.
- The player enters a dedicated `DODGE` locomotion state while the backstep is active.
- A second dodge request cannot interrupt an active backstep.
- Start and finish signals let the demo HUD provide immediate feedback.
- Normal physics collision remains authoritative; the dodge does not teleport through walls.
- The prototype exposes `dodge_duration` and `dodge_speed` as tunable player properties. Current defaults are test placeholders, not approved final combat balance.

## Explicit exclusions

This round does not add invulnerability frames, damage avoidance, stamina, cooldown policy, attack/combo behavior, hitboxes, HP/Armor, enemies, bosses or combat resolution. A successful dodge's no-damage rule will be implemented with the combat hit-validation system in a later round. No XP, progression or save behavior is changed.

## Validation and acceptance

CI must import the Godot project, run player foundation and dodge tests, run the existing demo/navigation tests, export a valid Android ARM64 Debug APK and upload the artifact.

On-device acceptance:
1. Hold left/right and verify the player moves.
2. Tap jump and verify the player jumps.
3. Face right and tap dodge: the player visibly backsteps left.
4. Face left and tap dodge: the player visibly backsteps right.
5. Observe the HUD enter DODGE and show start/finish feedback.
6. Verify the player cannot restart or reverse a dodge by tapping again while the backstep is active.
7. Verify the backstep respects arena boundaries and the Back button still returns to the menu.

Round 0.8 is complete only after CI succeeds, an APK is produced and the user confirms these behaviors on their Android device.
