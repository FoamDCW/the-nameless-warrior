#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
[[ -s scripts/spin/spin_combat_resolver.gd ]] || fail "Missing spin combat resolver"
[[ -s tests/validate_spin_combat_resolver.gd ]] || fail "Missing spin combat resolver tests"
echo "Running deterministic spin combat resolver tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_spin_combat_resolver.gd 2>&1 | tee "$test_log"
grep -Fq 'SPIN_COMBAT_RESOLVER_TESTS_PASSED' "$test_log" || fail "Spin combat resolver tests did not complete"
echo "PASS: Spin combat resolver checks passed."
