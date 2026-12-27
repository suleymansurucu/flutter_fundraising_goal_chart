#!/bin/bash
# Builds the app and the public pages into build/web.
# Pass --deploy to publish them, with the Firestore rules, afterwards.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get
flutter analyze
flutter test
rm -rf build/web
flutter build web --release --pwa-strategy=none
python3 scripts/build_site.py

if [[ "${1:-}" == "--deploy" ]]; then
  firebase deploy --only firestore,hosting
fi
