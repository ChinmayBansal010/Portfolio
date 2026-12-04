#!/usr/bin/env bash
set -euo pipefail

FLUTTER_CACHE_DIR="${NETLIFY_BUILD_BASE:-$HOME}/cache/flutter"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -d "$FLUTTER_CACHE_DIR/.git" ]; then
    mkdir -p "$(dirname "$FLUTTER_CACHE_DIR")"
    git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_CACHE_DIR"
  else
    git -C "$FLUTTER_CACHE_DIR" fetch --depth 1 origin stable
    git -C "$FLUTTER_CACHE_DIR" reset --hard FETCH_HEAD
  fi
  export PATH="$FLUTTER_CACHE_DIR/bin:$PATH"
fi

flutter config --enable-web
flutter --version
flutter pub get
flutter build web --release --base-href /
