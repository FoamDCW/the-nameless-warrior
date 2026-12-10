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
  grep -Fq -- "$expected" "$file" || fail "Expected setting not found in $file: $expected"
}

echo "Checking required project files..."
require_file "project.godot"
require_file "export_presets.cfg"
require_file "scenes/hello_world.tscn"
require_file ".github/workflows/android-debug.yml"

echo "Checking Godot project configuration..."
require_text "project.godot" 'config/name="The Nameless Warrior"'
require_text "project.godot" 'run/main_scene="res://scenes/hello_world.tscn"'
require_text "project.godot" 'window/handheld/orientation=1'
require_text "project.godot" 'renderer/rendering_method="gl_compatibility"'
require_text "project.godot" 'textures/vram_compression/import_etc2_astc=true'

echo "Checking Android export configuration..."
require_text "export_presets.cfg" 'name="Android"'
require_text "export_presets.cfg" 'platform="Android"'
require_text "export_presets.cfg" 'architectures/arm64-v8a=true'
require_text "export_presets.cfg" 'screen/orientation=1'
require_text "export_presets.cfg" 'package/unique_name="com.foamdcw.thenamelesswarrior"'

echo "Checking Hello World scene..."
require_text "scenes/hello_world.tscn" 'text = "THE NAMELESS WARRIOR"'

echo "PASS: Project structure and Android configuration checks passed."
