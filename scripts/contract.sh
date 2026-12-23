#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/nowplaying-contract.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

export NOWPLAYING_ROOT="${NOWPLAYING_ROOT:-$ROOT_DIR}"
export NOWPLAYING_CONTRACT_MOCK="$TMP_DIR/mock"
cd "$ROOT_DIR/tests/contract"
mise x github:anomalyco/blood@0.0.19 -- blood build contract.mock.main -o "$NOWPLAYING_CONTRACT_MOCK"
mise x github:anomalyco/blood@0.0.19 -- blood test --engine native "$@"
