#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

for file in \
  "scenes/player/player_demo.tscn" \
  "scripts/player/player_demo.gd" \
  "tests/validate_player_demo.gd"; do
  [[ -s "$file" ]] || fail "Missing player demo file: $file"
done

grep -Fq 'player_demo.tscn' scripts/core/bootstrap.gd || fail "Bootstrap does not link to the player demo"
grep -Fq 'TouchControls' scripts/player/player_demo.gd || fail "Demo does not attach touch controls"
grep -Fq 'PLAYER_DEMO_TESTS_PASSED' tests/validate_player_demo.gd || fail "Demo test success marker is missing"

echo "Running player demo scene tests (120-second limit)..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
timeout 120s godot --headless --path . --script tests/validate_player_demo.gd 2>&1 | tee "$test_log"
grep -Fq 'PLAYER_DEMO_TESTS_PASSED' "$test_log" || fail "Player demo tests did not complete"
echo "PASS: Player demo checks passed."
