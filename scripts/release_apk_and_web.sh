#!/usr/bin/env bash
# Release: APK + web + Firebase Hosting (usa la versión actual de pubspec.yaml).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> flutter pub get"
flutter pub get

echo "==> flutter build apk --release"
flutter build apk --release

echo "==> flutter build web --release"
flutter build web --release

echo "==> firebase deploy --only hosting"
firebase deploy --only hosting

echo "==> Listo"
echo "    APK:  build/app/outputs/flutter-apk/app-release.apk"
echo "    Web:  build/web"
