#!/usr/bin/env bash
set -euo pipefail
echo "Running playable Spin screen interaction test..."
godot --headless --path . --script res://tests/validate_spin_game_screen.gd
echo "PASS: Playable Spin screen tests passed."
