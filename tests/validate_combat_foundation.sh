#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
for file in scripts/combat/attack_definition.gd scripts/combat/combat_controller.gd data/attacks/player_quick_attack.tres data/attacks/player_heavy_attack.tres tests/validate_combat_foundation.gd; do
  [[ -s "$file" ]] || fail "Missing combat foundation file: $file"
done
echo "Running combat foundation runtime tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_combat_foundation.gd 2>&1 | tee "$test_log"
grep -Fq 'COMBAT_FOUNDATION_TESTS_PASSED' "$test_log" || fail "Combat foundation tests did not complete"
echo "PASS: Combat foundation checks passed."
