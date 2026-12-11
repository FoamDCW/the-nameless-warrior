#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
[[ -s scripts/spin/spin_engine.gd ]] || fail "Missing spin engine"
[[ -s scripts/spin/cascade_resolver.gd ]] || fail "Missing cascade resolver"
[[ -s tests/validate_cascade_resolver.gd ]] || fail "Missing cascade resolver tests"
echo "Running deterministic cascade resolver tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_cascade_resolver.gd 2>&1 | tee "$test_log"
grep -Fq 'CASCADE_RESOLVER_TESTS_PASSED' "$test_log" || fail "Cascade resolver tests did not complete"
echo "PASS: Cascade resolver checks passed."
