#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ARCHIVE="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/nowplaying-installed.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
mkdir -p "$TMP_DIR/plugin with spaces/scripts" "$TMP_DIR/archives"
PLUGIN="$TMP_DIR/plugin with spaces"
cp "$ROOT_DIR/VERSION" "$ROOT_DIR/nowplaying.tmux" "$PLUGIN/"
cp "$ROOT_DIR/scripts/install.sh" "$ROOT_DIR/scripts/nowplaying.sh" "$PLUGIN/scripts/"
cp "$ARCHIVE" "$TMP_DIR/archives/"
cp "$ARCHIVE.sha256" "$TMP_DIR/archives/SHA256SUMS.txt"
/bin/bash "$PLUGIN/scripts/install.sh" --archive-dir "$TMP_DIR/archives"
if [[ "$(uname -s)" == Darwin ]]; then
    "$PLUGIN/build/nowplaying_mediaremote" >/dev/null
fi
NOWPLAYING_ROOT="$PLUGIN" /bin/bash "$ROOT_DIR/scripts/contract.sh"
