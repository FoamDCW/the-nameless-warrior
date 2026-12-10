#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

for file in \
  "scripts/player/player_controller.gd" \
  "scenes/player/player.tscn" \
  "tests/validate_player_dodge.gd"; do
  [[ -s "$file" ]] || fail "Missing player dodge file: $file"
done

grep -Fq 'PLAYER_DODGE_TESTS_PASSED' tests/validate_player_dodge.gd || fail "Dodge test success marker is missing"

echo "Running player dodge runtime tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
timeout 120s godot --headless --path . --script tests/validate_player_dodge.gd 2>&1 | tee "$test_log"
grep -Fq 'PLAYER_DODGE_TESTS_PASSED' "$test_log" || fail "Player dodge runtime tests did not complete"
echo "PASS: Player dodge checks passed."
