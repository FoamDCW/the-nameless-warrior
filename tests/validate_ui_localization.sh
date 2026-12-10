#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

for file in \
  "scripts/services/localization_service.gd" \
  "scripts/core/bootstrap.gd" \
  "localization/ui_strings.json" \
  "assets/fonts/NotoSansThai.ttf" \
  "assets/fonts/OFL.txt" \
  "scenes/core/bootstrap.tscn" \
  "tests/validate_localization_data.gd"; do
  [[ -s "$file" ]] || fail "Required UI/localization file is missing or empty: $file"
done

grep -Fq 'LOCALIZATION_READY' scripts/services/localization_service.gd || fail "Localization startup marker is missing"
grep -Fq 'UI_FOUNDATION_READY' scripts/core/bootstrap.gd || fail "UI startup marker is missing"
grep -Fq 'Localizer' project.godot || fail "Localization autoload is missing"
grep -Fq 'res://assets/fonts/NotoSansThai.ttf' scripts/core/bootstrap.gd || fail "Bundled Thai font is not assigned to the UI theme"

echo "Validating English and Thai localization data with Godot..."
godot --headless --path . --script res://tests/validate_localization_data.gd

echo "Running headless UI startup validation..."
output="$(godot --headless --path . --quit-after 2 2>&1)" || {
  echo "$output"
  fail "Godot headless UI startup failed"
}
echo "$output"
grep -Fq 'LOCALIZATION_READY' <<< "$output" || fail "Localization service did not initialize"
grep -Fq 'CORE_BOOTSTRAP_READY' <<< "$output" || fail "Core bootstrap did not initialize"
grep -Fq 'UI_FOUNDATION_READY' <<< "$output" || fail "UI foundation did not initialize"

echo "PASS: UI foundation and localization checks passed."
