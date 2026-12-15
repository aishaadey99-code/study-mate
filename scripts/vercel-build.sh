#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  FLUTTER_ROOT="${FLUTTER_ROOT:-${HOME}/.cache/flutter}"
  if [[ ! -x "${FLUTTER_ROOT}/bin/flutter" ]]; then
    mkdir -p "$(dirname "${FLUTTER_ROOT}")"
    git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "${FLUTTER_ROOT}"
  fi
  export PATH="${FLUTTER_ROOT}/bin:${PATH}"
fi

flutter config --no-analytics
flutter --version
flutter pub get
flutter build web --release
