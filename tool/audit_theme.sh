#!/usr/bin/env bash
# Audita centralización de tema: colores y estilos de texto en lib/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

EXCLUDE_THEME='--glob !lib/core/theme/**'
FAIL=0

check() {
  local label="$1"
  shift
  local matches
  matches="$(rg "$@" lib/ $EXCLUDE_THEME 2>/dev/null || true)"
  if [[ -n "$matches" ]]; then
    echo "FAIL: $label"
    echo "$matches"
    echo
    FAIL=1
  else
    echo "OK: $label"
  fi
}

echo "=== Theme audit (lib/, excluding lib/core/theme/) ==="

check "No inline TextStyle(" \
  'TextStyle\(' \
  --glob '*.dart'

check "No Colors.grey" \
  'Colors\.grey' \
  --glob '*.dart'

check "No Colors.white" \
  'Colors\.white' \
  --glob '*.dart'

check "No Colors.orange/red/green/blue/indigo" \
  'Colors\.(orange|red|green|blue|indigo)' \
  --glob '*.dart'

check "No Color(0x hardcodes outside theme" \
  'Color\(0x' \
  --glob '*.dart'

check "No theme.colorScheme for colors" \
  'colorScheme\.' \
  --glob '*.dart'

if [[ "$FAIL" -ne 0 ]]; then
  echo "Theme audit failed."
  exit 1
fi

echo "Theme audit passed."
