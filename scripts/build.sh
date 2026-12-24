#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p build
BLOOD_CPU=generic blood build -o build/nowplaying
if [[ "$(uname -s)" == Darwin ]]; then
    cp scripts/nowplaying_mediaremote.applescript build/nowplaying_mediaremote
    chmod 755 build/nowplaying_mediaremote
fi
