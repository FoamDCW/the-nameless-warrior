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
  docs/architecture/combat-foundation.md \
  scripts/player/player_demo.gd tests/validate_player_demo.gd tests/validate_player_demo.sh \
  scripts/ui/player_touch_controls.gd scenes/ui/player_touch_controls.tscn \
  localization/ui_strings.json .github/workflows/android-debug.yml \
  docs/architecture/technical-architecture.md docs/architecture/project-structure.md \
  docs/architecture/data-contracts.md docs/architecture/ui-localization.md \
  docs/architecture/player-foundation.md tests/validate_data_contracts.sh \
  tests/validate_core_runtime.sh tests/validate_ui_localization.sh \
  tests/validate_player_foundation.sh tests/validate_combat_foundation.sh; do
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

echo "Checking architecture baseline..."
require_text docs/architecture/technical-architecture.md "offline-first"
require_text docs/architecture/technical-architecture.md "atomic"
require_text docs/architecture/technical-architecture.md "unbanked"
require_text docs/architecture/technical-architecture.md "No gameplay feature is authorized"
require_text docs/architecture/project-structure.md "Target layout"
require_text docs/architecture/project-structure.md "Current implementation status"
require_text docs/architecture/data-contracts.md "Round 0.4 baseline"
require_text docs/architecture/data-contracts.md "No gameplay code"
require_text docs/architecture/ui-localization.md "UI Foundation & Localization"
require_text docs/architecture/player-foundation.md "Round 0.7 implementation baseline"

echo "PASS: Project structure, architecture and data-contract baseline checks passed."
