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
require_file "project.godot"
require_file "export_presets.cfg"
require_file "scenes/hello_world.tscn"
require_file "scenes/core/bootstrap.tscn"
require_file "scripts/core/bootstrap.gd"
require_file "scripts/core/scene_router.gd"
require_file "scripts/services/app_lifecycle.gd"
require_file "scripts/services/localization_service.gd"
require_file "localization/ui_strings.json"
require_file ".github/workflows/android-debug.yml"
require_file "docs/architecture/technical-architecture.md"
require_file "docs/architecture/project-structure.md"
require_file "docs/architecture/data-contracts.md"
require_file "docs/architecture/ui-localization.md"
require_file "tests/validate_data_contracts.sh"
require_file "tests/validate_core_runtime.sh"
require_file "tests/validate_ui_localization.sh"

echo "Checking Godot project configuration..."
require_text "project.godot" 'config/name="The Nameless Warrior"'
require_text "project.godot" 'run/main_scene="res://scenes/core/bootstrap.tscn"'
require_text "project.godot" 'window/handheld/orientation=1'
require_text "project.godot" 'renderer/rendering_method="gl_compatibility"'
require_text "project.godot" 'textures/vram_compression/import_etc2_astc=true'
require_text "project.godot" 'Localizer="*res://scripts/services/localization_service.gd"'

echo "Checking Android export configuration..."
require_text "export_presets.cfg" 'name="Android"'
require_text "export_presets.cfg" 'platform="Android"'
require_text "export_presets.cfg" 'architectures/arm64-v8a=true'
require_text "export_presets.cfg" 'screen/orientation=1'
require_text "export_presets.cfg" 'package/unique_name="com.foamdcw.thenamelesswarrior"'

echo "Checking startup scenes..."
require_text "scenes/hello_world.tscn" 'text = "THE NAMELESS WARRIOR"'
require_text "scenes/core/bootstrap.tscn" 'text = "THE NAMELESS WARRIOR"'
require_text "scripts/core/bootstrap.gd" 'CORE_BOOTSTRAP_READY'
require_text "scripts/core/bootstrap.gd" 'UI_FOUNDATION_READY'

echo "Checking architecture baseline..."
require_text "docs/architecture/technical-architecture.md" "offline-first"
require_text "docs/architecture/technical-architecture.md" "atomic"
require_text "docs/architecture/technical-architecture.md" "unbanked"
require_text "docs/architecture/technical-architecture.md" "No gameplay feature is authorized"
require_text "docs/architecture/project-structure.md" "Target layout"
require_text "docs/architecture/project-structure.md" "Current implementation status"
require_text "docs/architecture/data-contracts.md" "Round 0.4 baseline"
require_text "docs/architecture/data-contracts.md" "No gameplay code"
require_text "docs/architecture/ui-localization.md" "UI Foundation & Localization"

echo "PASS: Project structure, architecture and data-contract baseline checks passed."
