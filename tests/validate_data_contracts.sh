#!/usr/bin/env bash
set -euo pipefail
fail() { echo "FAIL: $1" >&2; exit 1; }
require_text() {
  grep -Fq -- "$2" "$1" || fail "Expected text not found in $1: $2"
}
doc="docs/architecture/data-contracts.md"
[[ -s "$doc" ]] || fail "Data contract document is missing"
require_text "$doc" "approved GDD v1.2b"
require_text "$doc" "Board dimensions are exactly 6 columns by 6 rows"
require_text "$doc" "A match requires at least three same-color gems in one continuous horizontal or vertical line"
require_text "$doc" "Qualifying lines merge into one group only when they share one or more cells"
require_text "$doc" "Merely adjacent same-color cells outside qualifying lines are not included"
require_text "$doc" "Match 3 removes a qualifying horizontal or vertical line"
require_text "$doc" "Ruby"
require_text "$doc" "Amethyst"
require_text "$doc" "Sapphire"
require_text "$doc" "Emerald"
require_text "$doc" "Citrine"
require_text "$doc" "Tactical Stance"
require_text "$doc" "Weapon and Armor"
if grep -Eq 'v1\.1|v1\.1-A|healing items are limited|dodge invulnerability|Skill Point' "$doc"; then
  fail "Superseded action-game design language remains in the data contract"
fi
echo "PASS: Data contracts align with GDD v1.2b."
