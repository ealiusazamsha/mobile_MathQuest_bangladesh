#!/usr/bin/env bash
# Repeatable local verification (SRS-derived completion gate).
# Stops immediately on the first failure.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== flutter --version =="
flutter --version

echo "== flutter pub get =="
flutter pub get

echo "== dart format check =="
dart format --set-exit-if-changed .

echo "== flutter analyze =="
flutter analyze

echo "== flutter test =="
flutter test

echo ""
echo "All verification steps passed."
echo "Optional next steps:"
echo "  flutter test integration_test   (requires emulator/device)"
echo "  flutter build apk --debug"
