# App / Approved Design Parity Plan

**Purpose:** Track implementation work required to bring the Android app into alignment with the current approved GDD v1.2b and later user-approved SPIN style decisions. This is an execution checklist, not permission to invent gameplay rules or balance values.

## Non-negotiable authority

- Follow `docs/game-design/gdd-v1.2.md` for all game rules except the three SPIN styles below.
- The latest approved style decisions supersede the older Assault / Guard / Focus and direct-Emerald-healing rules in GDD v1.2b.
- Preserve the approved Attack / Defense / Recovery model:
  - **Attack:** Ruby and Amethyst contribute to attack; uses the Attack Stack.
  - **Defense:** Sapphire contributes to defense; uses the Defense Stack.
  - **Recovery:** uses potions; Emerald enhances potion effectiveness; uses the Recovery Stack.
  - **Citrine:** separate Stack that enhances the selected style.
  - Each SPIN affects only the selected style. Non-selected style effects do not fire.
  - Matching-style Stack combines with the current SPIN result and is consumed; other style gauges persist. Gauges have finite capacity; overflow is lost.
  - Potion carry limit: 5 per encounter.
- Do not invent the unresolved Stack capacities, Citrine enhancement rate, potion recovery percentage, or Emerald enhancement formula. Keep these configurable / blocked until approved values exist.
- Do not silently resolve the conflicting prototype HP / enemy HP / retaliation values. Preserve current runtime values until a deliberate balance decision is made.
- Cosmetic assets and decorative UI polish are deferred. Minimal functional UI needed to operate and verify systems is in scope.

## Current app parity audit

| Area | Current app state | Required alignment |
|---|---|---|
| Board / SPIN | 6×6 board, six synchronized reels, one SPIN action | Keep aligned with GDD and preserve the approved 0.6s synchronized reel motion |
| Match detection | Orthogonal lines of 3+, intersecting lines merge only on shared cells | Keep; automated tests exist |
| Cascades | Automatic clear, gravity, refill and repeated cascades | Keep; wire enemy encounter advancement to finish only after cascade completion |
| Gem / style effects | Legacy damage, defense and direct Emerald healing run together | Replace with exclusive Attack / Defense / Recovery style routing |
| Stack gauges | Not present in playable screen | Add four finite gauges (Attack, Defense, Recovery, Citrine), with approved consume/persist rules; numerical capacities remain blocked |
| Potions | Not present | Add inventory/use flow with max 5 per encounter; recovery amount and enhancement formula remain blocked |
| Enemy encounter | Encounter resolver is integrated with the existing single prototype enemy | Author the documented first enemy roster and boss without inventing stats or behavior values |
| Bosses | No playable phase transitions | Integrate 70% / 30% phase state and readable transition presentation |
| Progression | No XP / Level / Gold loop | Implement data/state and reward flow from approved definitions; do not invent reward amounts |
| Equipment | No Weapon / Armor inventory, shop or upgrades | Implement the two approved slots, rarity data, special-ability hooks and upgrade/shop flow without unapproved stats |
| Save / resume | Versioned JSON save service foundation is implemented and tested; playable run/profile state is not yet connected | Integrate durable profile/run payloads, resume flow, migrations and interruption recovery |
| Tutorial | Not implemented | Add a functional first-run guide for SPIN, matching and the three approved styles |
| Localization | English / Thai runtime strings exist | Extend matching keys for all newly implemented systems |
| Android quality | Debug APK export and automated CI tests work | Continue CI plus on-device verification; CI success alone is not playability proof |

## Implementation sequence

1. Replace legacy stance/effect routing with the approved exclusive style model and Stack state boundaries. Keep unresolved numeric tuning external and explicitly unset.
2. ~~Integrate `EnemyEncounterResolver` into the playable screen~~ (foundation integrated with the existing single prototype enemy); next author the approved enemy roster and boss.
3. Add data-driven enemy definitions, readable tells and boss phase transitions using only approved behavior contracts.
4. Add XP, Level, Gold, Weapon / Armor, rewards, shop and upgrades as data-driven systems.
5. Add potion inventory and Recovery interactions once the unresolved recovery parameters are approved; preserve the approved max-5 inventory limit.
6. Connect the versioned local save service to approved durable profile/run state, then add resume, migrations, interruption recovery and tutorial.
7. Run all automated tests, export APK, and verify the complete loop on the user's Android device.

## Known document / code conflicts to resolve explicitly

- GDD v1.2b still describes Assault / Guard / Focus and direct Emerald HP recovery. These are superseded by the approved Attack / Defense / Recovery exception above; update the GDD text when the style implementation is landed so there is one unambiguous source of truth.
- Runtime prototype starts at 100 player HP, 240 enemy HP and 18 retaliation damage, while the architecture data contract records a different 120 / 180 / 10 playtest baseline. Do not choose between them silently.
- The playable screen now routes its existing single prototype enemy through `EnemyEncounterResolver`. The authored multi-enemy roster, behavior-specific attack execution and boss presentation remain follow-up work.


## Local save service foundation

- `LocalSaveService` stores a JSON-safe payload in `user://profile_save.json` inside a versioned envelope.
- Writes use a temporary file and backup/rename sequence to reduce the risk of a partially written save.
- Loading rejects malformed JSON, unknown schema versions and non-dictionary payloads. Godot Objects/Nodes and other non-JSON values are rejected before writing.
- This is a storage foundation only: the playable screen does not yet serialize or restore its game state, and no XP/equipment/run progression is claimed as saved.
