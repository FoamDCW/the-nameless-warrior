#!/usr/bin/env bash
set -euo pipefail
godot --headless --path . --script tests/validate_spin_style_trial_rules.gd
