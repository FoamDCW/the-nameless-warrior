#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

for file in \
  "scripts/services/localization_service.gd" \
  "scripts/core/bootstrap.gd" \
  "localization/ui_strings.json" \
  "scenes/core/bootstrap.tscn"; do
  [[ -s "$file" ]] || fail "Required UI/localization file is missing or empty: $file"
done

python3 - <<'PY'
import json
from pathlib import Path

path = Path("localization/ui_strings.json")
data = json.loads(path.read_text(encoding="utf-8"))
required_locales = {"en", "th"}
required_keys = {
    "game_title", "tagline", "foundation_label", "language_label",
    "language_english", "language_thai", "status_label",
    "gameplay_notice", "footer_label",
}
if set(data) != required_locales:
    raise SystemExit(f"Expected exactly locales {sorted(required_locales)}, got {sorted(data)}")
for locale in sorted(required_locales):
    translations = data[locale]
    if not isinstance(translations, dict):
        raise SystemExit(f"Locale {locale} must contain an object")
    missing = required_keys - set(translations)
    if missing:
        raise SystemExit(f"Locale {locale} is missing keys: {sorted(missing)}")
    empty = [key for key in required_keys if not str(translations[key]).strip()]
    if empty:
        raise SystemExit(f"Locale {locale} has empty values: {sorted(empty)}")
if set(data["en"]) != set(data["th"]):
    raise SystemExit("English and Thai translation keys must match exactly")
print("PASS: English and Thai localization data are valid and complete.")
PY

grep -Fq 'LOCALIZATION_READY' scripts/services/localization_service.gd || fail "Localization startup marker is missing"
grep -Fq 'UI_FOUNDATION_READY' scripts/core/bootstrap.gd || fail "UI startup marker is missing"
grep -Fq 'Localizer' project.godot || fail "Localization autoload is missing"

echo "Running headless UI startup validation..."
output="$(godot --headless --path . --quit-after 2 2>&1)" || {
  echo "$output"
  fail "Godot headless UI startup failed"
}
echo "$output"
grep -Fq 'LOCALIZATION_READY' <<< "$output" || fail "Localization service did not initialize"
grep -Fq 'CORE_BOOTSTRAP_READY' <<< "$output" || fail "Core bootstrap did not initialize"
grep -Fq 'UI_FOUNDATION_READY' <<< "$output" || fail "UI foundation did not initialize"

echo "PASS: UI foundation and localization checks passed."
