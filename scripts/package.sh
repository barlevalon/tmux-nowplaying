#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
export BLOOD_CPU=generic
VERSION="$(< VERSION)"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
if [[ "${GITHUB_REF_TYPE:-}" == tag ]]; then
    [[ "$GITHUB_REF_NAME" == "v$VERSION" ]] || { printf 'Tag must match VERSION\n' >&2; exit 1; }
fi
case "$(uname -sm)" in
    'Linux x86_64') HOST=linux-x86_64 ;;
    'Linux aarch64') HOST=linux-arm64 ;;
    'Darwin arm64') HOST=macos-arm64 ;;
    *) printf 'Unsupported native build host\n' >&2; exit 1 ;;
esac

OUTPUT_DIR="${1:-$ROOT_DIR/dist}"
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/nowplaying-package.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
/bin/bash ./scripts/test.sh
(
    cd tools/release
    mise exec -- blood build -o "$TMP_DIR/audit"
)
mise exec -- blood build --emit ir -o "$TMP_DIR/ir"
mkdir "$TMP_DIR/payload"
cp build/nowplaying LICENSE VERSION "$TMP_DIR/payload/"
cp licenses/blood/LICENSE "$TMP_DIR/payload/BLOOD-LICENSE.txt"
cp licenses/blood/UNICODE-LICENSE.txt "$TMP_DIR/payload/UNICODE-LICENSE.txt"
FILES=(nowplaying VERSION LICENSE BLOOD-LICENSE.txt UNICODE-LICENSE.txt RUNTIME.txt)
AUDIT_ARGS=("$ROOT_DIR/build/nowplaying" "$TMP_DIR/ir")
if [[ "$HOST" == macos-arm64 ]]; then
    cp build/nowplaying_mediaremote "$TMP_DIR/payload/"
    FILES+=(nowplaying_mediaremote)
    AUDIT_ARGS+=("$ROOT_DIR/build/nowplaying_mediaremote")
    codesign --verify --strict build/nowplaying
    codesign --verify --strict -R='anchor apple' /usr/bin/osascript
fi
SOURCE_STATE=clean
if [[ -n "$(git status --porcelain)" ]]; then SOURCE_STATE=dirty; fi
{
    printf 'Version: %s\nSource commit: %s\nSource tree: %s\n' "$VERSION" "$(git rev-parse HEAD)" "$SOURCE_STATE"
    mise exec -- blood --version
    "${BLOOD_CC:-clang}" --version | head -n 1
    "$TMP_DIR/audit" "${AUDIT_ARGS[@]}"
} > "$TMP_DIR/payload/RUNTIME.txt"
cat "$TMP_DIR/payload/RUNTIME.txt"
ARCHIVE="tmux-nowplaying-v$VERSION-$HOST.tar.gz"
(
    cd "$TMP_DIR/payload"
    COPYFILE_DISABLE=1 tar -cf - "${FILES[@]}" | gzip -n > "$OUTPUT_DIR/$ARCHIVE"
)
(
    cd "$OUTPUT_DIR"
    if command -v sha256sum >/dev/null; then
        sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"
    else
        shasum -a 256 "$ARCHIVE" > "$ARCHIVE.sha256"
    fi
)
/bin/bash ./scripts/verify-package.sh "$OUTPUT_DIR/$ARCHIVE"
printf 'Packaged and verified %s\n' "$OUTPUT_DIR/$ARCHIVE"
