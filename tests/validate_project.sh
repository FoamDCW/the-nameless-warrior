#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

require_file() {
  [[ -s "$1" ]] || fail "Required file is missing or empty: $1"
}

require_text() {
  local file="$1"
  local expected="$2"
  grep -Fq -- "$expected" "$file" || fail "Expected text not found in $file: $expected"
}

echo "Checking required project files..."
for file in \
  project.godot export_presets.cfg scenes/hello_world.tscn \
  scenes/core/bootstrap.tscn scripts/core/bootstrap.gd \
  scripts/core/scene_router.gd scripts/services/app_lifecycle.gd \
  scripts/services/localization_service.gd scripts/services/player_input_service.gd \
  scripts/player/player_controller.gd scenes/player/player.tscn scenes/player/player_demo.tscn \
  scripts/combat/attack_definition.gd scripts/combat/combat_controller.gd \
  data/attacks/player_quick_attack.tres data/attacks/player_heavy_attack.tres \
  tests/validate_combat_foundation.gd tests/validate_combat_foundation.sh \
  scripts/player/player_demo.gd tests/validate_player_demo.gd tests/validate_player_demo.sh \
  scripts/ui/player_touch_controls.gd scenes/ui/player_touch_controls.tscn \
  localization/ui_strings.json .github/workflows/android-debug.yml \
  docs/game-design/gdd-v1.2.md README.md \
  docs/architecture/technical-architecture.md docs/architecture/project-structure.md \
  docs/architecture/data-contracts.md docs/architecture/ui-localization.md \
  tests/validate_data_contracts.sh tests/validate_core_runtime.sh \
  tests/validate_ui_localization.sh tests/validate_player_foundation.sh \
  tests/validate_combat_foundation.sh; do
  require_file "$file"
done

echo "Checking Godot project configuration..."
require_text project.godot 'config/name="The Nameless Warrior"'
require_text project.godot 'run/main_scene="res://scenes/core/bootstrap.tscn"'
require_text project.godot 'window/handheld/orientation=1'
require_text project.godot 'renderer/rendering_method="gl_compatibility"'
require_text project.godot 'textures/vram_compression/import_etc2_astc=true'
require_text project.godot 'Localizer="*res://scripts/services/localization_service.gd"'
require_text project.godot 'PlayerInput="*res://scripts/services/player_input_service.gd"'

echo "Checking Android export configuration..."
require_text export_presets.cfg 'name="Android"'
require_text export_presets.cfg 'platform="Android"'
require_text export_presets.cfg 'architectures/arm64-v8a=true'
require_text export_presets.cfg 'screen/orientation=1'
require_text export_presets.cfg 'package/unique_name="com.foamdcw.thenamelesswarrior"'

echo "Checking startup scenes..."
require_text scenes/hello_world.tscn 'text = "THE NAMELESS WARRIOR"'
require_text scenes/core/bootstrap.tscn 'text = "THE NAMELESS WARRIOR"'
require_text scripts/core/bootstrap.gd 'CORE_BOOTSTRAP_READY'
require_text scripts/core/bootstrap.gd 'UI_FOUNDATION_READY'
require_text scripts/core/bootstrap.gd 'player_demo.tscn'

echo "Checking current game design authority..."
require_text README.md "Approved design: GDD v1.2"
require_text README.md "one primary SPIN action"
require_text docs/game-design/gdd-v1.2.md "Status:** User-approved"
require_text docs/game-design/gdd-v1.2.md "SPIN → MATCH → ATTACK/DEFEND → CASCADE"
require_text docs/game-design/gdd-v1.2.md "No manual gem dragging"
require_text docs/game-design/gdd-v1.2.md "Visible 6×6 board and one SPIN button."

echo "Checking retained technical foundations..."
require_text docs/architecture/technical-architecture.md "offline-first"
require_text docs/architecture/technical-architecture.md "atomic"
require_text docs/architecture/data-contracts.md "No gameplay code"
require_text docs/architecture/ui-localization.md "UI Foundation & Localization"
require_text docs/architecture/project-structure.md "Target layout"

echo "PASS: Project structure, current design authority and retained technical baseline checks passed."
