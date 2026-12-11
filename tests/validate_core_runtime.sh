#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
require_text() {
  grep -Fq -- "$2" "$1" || fail "Expected text not found in $1: $2"
}
for file in scenes/core/bootstrap.tscn scenes/spin/spin_game_screen.tscn scripts/spin/spin_game_screen.gd scripts/core/bootstrap.gd scripts/core/scene_router.gd scripts/services/app_lifecycle.gd; do
  [[ -s "$file" ]] || fail "Required core runtime file missing: $file"
done
require_text project.godot 'run/main_scene="res://scenes/core/bootstrap.tscn"'
require_text project.godot 'SceneRouter="*res://scripts/core/scene_router.gd"'
require_text project.godot 'AppLifecycle="*res://scripts/services/app_lifecycle.gd"'
require_text scenes/core/bootstrap.tscn 'path="res://scripts/core/bootstrap.gd"'
require_text scripts/core/bootstrap.gd 'CORE_BOOTSTRAP_READY'
require_text scripts/core/bootstrap.gd 'SPIN_GAME_FOUNDATION_READY'
require_text scripts/core/bootstrap.gd 'scenes/spin/spin_game_screen.tscn'
require_text scripts/spin/spin_game_screen.gd 'SPIN_GAME_SCREEN_READY'
require_text scripts/core/scene_router.gd 'ResourceLoader.exists'
require_text scripts/core/scene_router.gd 'ERR_BUSY'
require_text scripts/core/scene_router.gd 'change_scene_to_packed'
require_text scripts/core/scene_router.gd 'scene_change_failed'
require_text scripts/services/app_lifecycle.gd 'NOTIFICATION_APPLICATION_PAUSED'
require_text scripts/services/app_lifecycle.gd 'NOTIFICATION_APPLICATION_RESUMED'
require_text scripts/services/app_lifecycle.gd 'PROCESS_MODE_ALWAYS'
require_text scripts/services/app_lifecycle.gd 'get_tree().paused'
echo "Running actual headless startup..."
startup_log="$(mktemp)"
trap 'rm -f "$startup_log"' EXIT
godot --headless --path . --quit-after 2 2>&1 | tee "$startup_log"
grep -Fq 'CORE_BOOTSTRAP_READY' "$startup_log" || fail "Bootstrap did not report successful startup"
grep -Fq 'SPIN_GAME_FOUNDATION_READY' "$startup_log" || fail "Spin game foundation did not initialize"
grep -Fq 'SPIN_GAME_SCREEN_READY' "$startup_log" || fail "Playable Spin screen did not initialize"
echo "PASS: Core runtime and Spin startup checks passed."
