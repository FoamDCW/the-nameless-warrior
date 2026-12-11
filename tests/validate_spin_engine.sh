#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
[[ -s scripts/spin/spin_engine.gd ]] || fail "Missing spin engine"
[[ -s tests/validate_spin_engine.gd ]] || fail "Missing spin engine tests"
echo "Running deterministic spin engine tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_spin_engine.gd 2>&1 | tee "$test_log"
grep -Fq 'SPIN_ENGINE_TESTS_PASSED' "$test_log" || fail "Spin engine tests did not complete"
echo "PASS: Spin engine checks passed."
