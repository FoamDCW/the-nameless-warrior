#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

for file in \
  "scripts/services/player_input_service.gd" \
  "scripts/player/player_controller.gd" \
  "scenes/player/player.tscn" \
  "scripts/ui/player_touch_controls.gd" \
  "scenes/ui/player_touch_controls.tscn" \
  "tests/validate_player_foundation.gd"; do
  [[ -s "$file" ]] || fail "Missing player foundation file: $file"
done

grep -Fq 'PlayerInput="*res://scripts/services/player_input_service.gd"' project.godot || fail "PlayerInput autoload missing"
grep -Fq 'PLAYER_FOUNDATION_TESTS_PASSED' tests/validate_player_foundation.gd || fail "Player tests missing success marker"

echo "Running player foundation runtime tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_player_foundation.gd 2>&1 | tee "$test_log"
grep -Fq 'PLAYER_FOUNDATION_TESTS_PASSED' "$test_log" || fail "Player foundation runtime tests did not complete"
echo "PASS: Player foundation checks passed."
