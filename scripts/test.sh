#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

bash -n nowplaying.tmux scripts/*.sh
shellcheck -x nowplaying.tmux scripts/*.sh
mise exec -- blood test --engine native
mise exec -- blood check
mise exec -- blood lint
mise exec -- /bin/bash ./scripts/build.sh
/bin/bash ./scripts/contract.sh
(
    cd tools/release
    mise exec -- blood test --engine native
    mise exec -- blood check
    mise exec -- blood lint
)
