#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FLUTTER_VERSION="3.41.2"
SDK_DIR="$ROOT_DIR/node_modules/.cache/flutter-$FLUTTER_VERSION"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$SDK_DIR/bin/flutter" ]; then
    mkdir -p "$(dirname "$SDK_DIR")"
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$SDK_DIR"
  fi
  export PATH="$SDK_DIR/bin:$PATH"
fi

export CI=true
export FLUTTER_SUPPRESS_ANALYTICS=true
cd "$ROOT_DIR/apps/viontria_flutter"
flutter pub get --enforce-lockfile
flutter build web --release --no-web-resources-cdn
