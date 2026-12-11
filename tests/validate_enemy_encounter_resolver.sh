#!/usr/bin/env bash
set -euo pipefail
echo "Running deterministic enemy encounter resolver tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_enemy_encounter_resolver.gd 2>&1 | tee "$test_log"
grep -Fq 'ENEMY_ENCOUNTER_RESOLVER_TESTS_PASSED' "$test_log"
echo "PASS: Enemy encounter resolver checks passed."
