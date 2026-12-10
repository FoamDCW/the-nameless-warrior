#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

require_file() {
  [[ -s "$1" ]] || fail "Required file is missing or empty: $1"
}

require_text() {
  local file="$1"
  local expected="$2"
  grep -Fq -- "$expected" "$file" || fail "Expected text not found in $file: $expected"
}

doc="docs/architecture/data-contracts.md"
require_file "$doc"

echo "Checking data contract sections..."
for section in \
  "## 1. Purpose and rules" \
  "## 2. Shared conventions" \
  "## 3. Player and runtime state" \
  "## 4. Combat, enemies and bosses" \
  "## 5. Progression and skills" \
  "## 6. Equipment, inventory and loot" \
  "## 7. Save data contract" \
  "## 8. Death telemetry contract" \
  "## 9. Validation boundaries" \
  "## 10. Decisions intentionally deferred" \
  "## 11. Round 0.4 completion boundary"; do
  require_text "$doc" "$section"
done

echo "Checking approved design constraints..."
require_text "$doc" "Detailed Game Specification v1.1 + Final Amendment v1.1-A"
require_text "$doc" "Carried healing items are limited to **3 per run**"
require_text "$doc" "common"
require_text "$doc" "uncommon"
require_text "$doc" "rare"
require_text "$doc" "epic"
require_text "$doc" "legendary"
require_text "$doc" "mythic"
require_text "$doc" "fast sword, heavy sword or balanced sword"
require_text "$doc" "Thai and English are required languages"
require_text "$doc" "Banked and unbanked XP are represented separately"
require_text "$doc" "Pending and permanent equipment are represented separately"
require_text "$doc" "prerequisite graph must be acyclic"
require_text "$doc" "temporary file in the same save directory"
require_text "$doc" "Do not collect account, device-identifying or network analytics"
require_text "$doc" "must not be invented in code"
require_text "$doc" "No gameplay code"

echo "Checking unresolved design decisions are explicitly deferred..."
require_text "$doc" "Exact unbanked XP loss and pending equipment permanence/banking rules."
require_text "$doc" "Inventory starting capacity and expansion costs."
require_text "$doc" "Exact base stats, damage, armor formulas, attack timings and progression curves."

echo "PASS: Data contract structure and approved design invariants are present."
