#!/usr/bin/env bash
# Release: incrementa versión, genera APK + web y despliega Hosting.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PUBSPEC_FILE="pubspec.yaml"

echo "==> incrementando version en ${PUBSPEC_FILE}"
CURRENT_VERSION="$(awk '/^version:/{print $2; exit}' "$PUBSPEC_FILE")"
if [[ -z "${CURRENT_VERSION:-}" ]]; then
  echo "No se encontro una linea 'version:' valida en ${PUBSPEC_FILE}" >&2
  exit 1
fi

SEMVER="${CURRENT_VERSION%%+*}"
BUILD_NUMBER="${CURRENT_VERSION#*+}"
if [[ "$CURRENT_VERSION" == "$SEMVER" ]]; then
  BUILD_NUMBER="0"
fi

IFS='.' read -r MAJOR MINOR PATCH <<< "$SEMVER"
if [[ -z "${MAJOR:-}" || -z "${MINOR:-}" || -z "${PATCH:-}" ]]; then
  echo "Formato de version invalido en ${PUBSPEC_FILE}: ${CURRENT_VERSION}" >&2
  exit 1
fi

NEXT_PATCH=$((PATCH + 1))
NEXT_BUILD=$((BUILD_NUMBER + 1))
NEXT_VERSION="${MAJOR}.${MINOR}.${NEXT_PATCH}+${NEXT_BUILD}"

python3 - "$PUBSPEC_FILE" "$NEXT_VERSION" <<'PY'
from pathlib import Path
import sys

pubspec_path = Path(sys.argv[1])
next_version = sys.argv[2]
content = pubspec_path.read_text(encoding="utf-8")

lines = content.splitlines()
replaced = False
for i, line in enumerate(lines):
    if line.startswith("version:"):
        lines[i] = f"version: {next_version}"
        replaced = True
        break

if not replaced:
    raise SystemExit("No se encontro la linea version: en pubspec.yaml")

pubspec_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY

echo "    Version actualizada: ${CURRENT_VERSION} -> ${NEXT_VERSION}"

echo "==> flutter pub get"
flutter pub get

echo "==> flutter build apk --release --flavor prod --dart-define=APP_FLAVOR=prod"
flutter build apk --release --flavor prod --dart-define=APP_FLAVOR=prod

echo "==> flutter build web --release --dart-define=APP_FLAVOR=prod"
flutter build web --release --dart-define=APP_FLAVOR=prod

echo "==> firebase deploy --only hosting"
firebase deploy --only hosting

echo "==> Listo"
echo "    APK:  build/app/outputs/flutter-apk/app-release.apk"
echo "    Web:  build/web"