#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
for file in scripts/services/localization_service.gd scripts/core/bootstrap.gd scripts/spin/spin_game_screen.gd scenes/spin/spin_game_screen.tscn localization/ui_strings.json assets/fonts/NotoSansThai.ttf assets/fonts/OFL.txt scenes/core/bootstrap.tscn tests/validate_localization_data.gd; do
  [[ -s "$file" ]] || fail "Required UI/localization file is missing or empty: $file"
done
grep -Fq 'LOCALIZATION_READY' scripts/services/localization_service.gd || fail "Localization startup marker is missing"
grep -Fq 'SPIN_GAME_FOUNDATION_READY' scripts/core/bootstrap.gd || fail "Spin game UI foundation marker is missing"
grep -Fq 'Localizer="*res://scripts/services/localization_service.gd"' project.godot || fail "Localization autoload is missing"
grep -Fq 'res://assets/fonts/NotoSansThai.ttf' scripts/spin/spin_game_screen.gd || fail "Bundled Thai font is not assigned"
echo "Validating English and Thai localization data with Godot..."
godot --headless --path . --script res://tests/validate_localization_data.gd
echo "Running headless startup validation..."
output="$(godot --headless --path . --quit-after 2 2>&1)" || { echo "$output"; fail "Godot startup failed"; }
grep -Fq 'LOCALIZATION_READY' <<< "$output" || fail "Localization service did not initialize"
grep -Fq 'SPIN_GAME_FOUNDATION_READY' <<< "$output" || fail "Spin game foundation did not initialize"
grep -Fq 'SPIN_GAME_SCREEN_READY' <<< "$output" || fail "Playable Spin screen did not initialize"
echo "PASS: Spin UI foundation and localization checks passed."
