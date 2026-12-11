#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
[[ -s scripts/spin/spin_style_resolver.gd ]] || fail "Missing Spin style resolver"
[[ -s tests/validate_spin_style_resolver.gd ]] || fail "Missing Spin style resolver tests"
echo "Running approved Attack / Defense / Recovery Stack tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_spin_style_resolver.gd 2>&1 | tee "$test_log"
grep -Fq 'SPIN_STYLE_RESOLVER_TESTS_PASSED' "$test_log" || fail "Spin style resolver tests did not complete"
echo "PASS: Spin style resolver checks passed."
