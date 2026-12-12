#!/usr/bin/env bash
set -euo pipefail

fail() { echo "FAIL: $1" >&2; exit 1; }
require_file() { [[ -s "$1" ]] || fail "Required file is missing or empty: $1"; }
require_text() {
  local file="$1" expected="$2"
  grep -Fq -- "$expected" "$file" || fail "Expected text not found in $file: $expected"
}

echo "Checking current project files..."
for file in \
  project.godot export_presets.cfg scenes/core/bootstrap.tscn scenes/spin/spin_game_screen.tscn \
  scripts/core/bootstrap.gd scripts/core/scene_router.gd scripts/spin/spin_game_screen.gd \
  scripts/services/app_lifecycle.gd scripts/services/localization_service.gd scripts/services/local_save_service.gd \
  localization/ui_strings.json .github/workflows/android-debug.yml \
  README.md docs/game-design/gdd-v1.2.md \
  docs/architecture/technical-architecture.md docs/architecture/project-structure.md \
  docs/architecture/data-contracts.md docs/architecture/ui-localization.md \
  scripts/spin/spin_engine.gd scripts/spin/cascade_resolver.gd \
  scripts/spin/spin_board_generator.gd scripts/spin/spin_combat_resolver.gd \
  scripts/spin/spin_stance_resolver.gd scripts/spin/spin_style_resolver.gd scripts/spin/spin_style_trial_config.gd scripts/spin/spin_style_trial_rules.gd scripts/spin/enemy_encounter_resolver.gd \
  tests/validate_spin_style_resolver.gd tests/validate_spin_style_resolver.sh tests/validate_spin_style_trial_rules.gd tests/validate_spin_style_trial_rules.sh tests/validate_enemy_encounter_resolver.gd tests/validate_enemy_encounter_resolver.sh \
  tests/validate_spin_game_screen.gd tests/validate_spin_game_screen.sh \
  tests/validate_local_save_service.gd tests/validate_local_save_service.sh; do
  require_file "$file"
done

echo "Checking Android and runtime configuration..."
require_text project.godot 'config/name="The Nameless Warrior"'
require_text project.godot 'run/main_scene="res://scenes/core/bootstrap.tscn"'
require_text project.godot 'window/handheld/orientation=1'
require_text project.godot 'renderer/rendering_method="gl_compatibility"'
require_text project.godot 'Localizer="*res://scripts/services/localization_service.gd"'
require_text project.godot 'SaveService="*res://scripts/services/local_save_service.gd"'
require_text export_presets.cfg 'platform="Android"'
require_text export_presets.cfg 'architectures/arm64-v8a=true'
require_text export_presets.cfg 'screen/orientation=1'
require_text export_presets.cfg 'screen/immersive_mode=true'
require_text scripts/spin/spin_game_screen.gd 'func _apply_responsive_layout'

echo "Checking approved Spin game authority..."
require_text README.md "Approved design: [GDD v1.2]"
require_text README.md "one primary SPIN action"
require_text docs/game-design/gdd-v1.2.md "Status:** User-approved"
require_text docs/game-design/gdd-v1.2.md "CHOOSE STYLE → SPIN → MATCH → APPLY STYLE EFFECT → CASCADE"
require_text docs/game-design/gdd-v1.2.md "Attack / Defense / Recovery"
require_text docs/game-design/gdd-v1.2.md "at most 5 potions per encounter"
require_text scripts/spin/spin_style_resolver.gd "stack_capacity_not_configured"
require_text scripts/spin/spin_style_trial_config.gd "TEMPORARY PLAYTEST VALUES ONLY"
require_text scripts/spin/spin_game_screen.gd "StackGauges"
require_text scripts/spin/spin_engine.gd "CITRINE = 3"
require_text scripts/spin/spin_board_generator.gd "var remaining: Array[int] = [9, 9, 9, 9]"
require_text scripts/spin/spin_board_generator.gd "static func _fill_balanced_board"
require_text scripts/spin/spin_board_generator.gd "C-style distribution"
if grep -ni "AMETHYST" scripts/spin/*.gd localization/ui_strings.json tests/validate_spin_engine.gd tests/validate_spin_style_resolver.gd tests/validate_spin_combat_resolver.gd tests/validate_spin_game_screen.gd docs/game-design/gdd-v1.2.md docs/architecture/data-contracts.md; then
  fail "Removed fifth gem type AMETHYST remains in active code, tests, or current design docs"
fi
require_text scripts/spin/spin_game_screen.gd "SpinStyleTrialRules.resolve"
require_text docs/game-design/gdd-v1.2.md "Visible 6×6 board and one SPIN button."
require_text docs/architecture/data-contracts.md "approved GDD v1.2"
require_text docs/architecture/technical-architecture.md "sole gameplay authority"
require_text README.md "six simultaneous slot reels"
require_text scripts/spin/enemy_encounter_resolver.gd "class_name EnemyEncounterResolver"
require_text scripts/spin/enemy_encounter_resolver.gd "BOSS_PHASE_TWO_THRESHOLD"
require_text scripts/spin/enemy_encounter_resolver.gd "BOSS_PHASE_THREE_THRESHOLD"

echo "Checking obsolete action-game scaffolding is absent..."
legacy_paths=(
  docs/architecture/player-actions.md
  docs/architecture/player-foundation.md
  docs/architecture/combat-foundation.md
  scripts/player/player_controller.gd
  scripts/player/player_demo.gd
  scripts/combat/combat_controller.gd
  scripts/combat/attack_definition.gd
  scripts/ui/player_touch_controls.gd
  scripts/services/player_input_service.gd
  scenes/player/player.tscn
  scenes/player/player_demo.tscn
  scenes/ui/player_touch_controls.tscn
  data/attacks/player_quick_attack.tres
  data/attacks/player_heavy_attack.tres
  tests/validate_player_foundation.sh
  tests/validate_player_demo.sh
  tests/validate_combat_foundation.sh
)
for path in "${legacy_paths[@]}"; do
  [[ ! -e "$path" ]] || fail "Superseded action-game file still exists: $path"
done
if grep -RniE 'dodge|quick attack|heavy attack|jump button|move_left|move_right' scripts scenes localization; then
  fail "Superseded action-game controls remain in active project material"
fi

echo "PASS: Project structure and GDD v1.2 alignment checks passed."
