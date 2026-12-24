#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p build
BLOOD_CPU=generic blood build -o build/nowplaying
if [[ "$(uname -s)" == Darwin ]]; then
    swiftc -O -target arm64-apple-macosx15.0 \
        scripts/nowplaying_mediaremote.swift -o build/nowplaying_mediaremote
fi
