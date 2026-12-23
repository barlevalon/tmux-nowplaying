#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

bash -n nowplaying.tmux scripts/*.sh
shellcheck -x nowplaying.tmux scripts/*.sh
mise exec -- blood test --engine native
mise exec -- blood check
mise exec -- blood lint
mkdir -p build
mise exec -- blood build -o build/nowplaying
/bin/bash ./scripts/contract.sh
