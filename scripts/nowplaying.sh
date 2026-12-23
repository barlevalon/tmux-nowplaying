#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" 2>/dev/null || exit 0
[ -x "$SCRIPT_DIR/../build/nowplaying" ] || exit 0
exec "$SCRIPT_DIR/../build/nowplaying" "$@" 2>/dev/null
