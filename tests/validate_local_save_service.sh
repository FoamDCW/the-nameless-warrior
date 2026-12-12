#!/usr/bin/env bash
set -euo pipefail
echo "Running versioned local save service tests..."
test_log="$(mktemp)"
trap 'rm -f "$test_log"' EXIT
godot --headless --path . --script tests/validate_local_save_service.gd 2>&1 | tee "$test_log"
grep -Fq 'LOCAL_SAVE_SERVICE_TESTS_PASSED' "$test_log"
echo "PASS: Local save service tests passed."
