#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
[[ -s scripts/spin/spin_engine.gd ]] || fail "Missing spin engine"
[[ -s scripts/spin/spin_board_generator.gd ]] || fail "Missing board generator"
[[ -s scripts/spin/spin_stance_resolver.gd ]] || fail "Missing stance resolver"
[[ -s tests/validate_spin_board_stance.gd ]] || fail "Missing board/stance tests"
echo "Running seeded board generation and stance tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_spin_board_stance.gd 2>&1 | tee "$test_log"
grep -Fq 'SPIN_BOARD_STANCE_TESTS_PASSED' "$test_log" || fail "Board/stance tests did not complete"
echo "PASS: Board generation and stance checks passed."
