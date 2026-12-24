#!/usr/bin/env bash
set -euo pipefail
umask 077

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(< "$ROOT_DIR/VERSION")"
BUILD_DIR="$ROOT_DIR/build"
SOURCE_DIR=""

fail() {
    printf 'tmux-nowplaying: %s\n' "$*" >&2
    exit 1
}

case "$#" in
    0) ;;
    1)
        [[ "$1" == --help || "$1" == -h ]] || fail 'usage: install.sh [--archive-dir DIRECTORY]'
        printf 'Install pinned tmux-nowplaying v%s. Usage: install.sh [--archive-dir DIRECTORY]\n' "$VERSION"
        exit 0
        ;;
    2)
        [[ "$1" == --archive-dir ]] || fail 'usage: install.sh [--archive-dir DIRECTORY]'
        SOURCE_DIR="$(cd "$2" && pwd)"
        ;;
    *) fail 'usage: install.sh [--archive-dir DIRECTORY]' ;;
esac

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'VERSION must pin a stable X.Y.Z release'
PLATFORM="$(uname -s)"
ARCH="$(uname -m)"
case "$PLATFORM-$ARCH" in
    Linux-x86_64) HOST=linux-x86_64 ;;
    Linux-aarch64) HOST=linux-arm64 ;;
    Darwin-arm64) HOST=macos-arm64 ;;
    *) fail "no v$VERSION archive for $PLATFORM $ARCH" ;;
esac

if [[ "$PLATFORM" == Linux ]]; then
    LIBC="$(getconf GNU_LIBC_VERSION)" || fail 'Linux requires glibc 2.36 or newer'
    [[ "$LIBC" =~ ^glibc\ ([0-9]+)\.([0-9]+)$ ]] || fail 'Linux requires glibc 2.36 or newer; musl is not supported'
    if (( 10#${BASH_REMATCH[1]} < 2 || (10#${BASH_REMATCH[1]} == 2 && 10#${BASH_REMATCH[2]} < 36) )); then
        fail 'Linux requires glibc 2.36 or newer'
    fi
else
    MACOS="$(sw_vers -productVersion)"
    [[ "$MACOS" =~ ^([0-9]+)\.[0-9]+(\.[0-9]+)?$ ]] || fail 'cannot determine the macOS version'
    (( 10#${BASH_REMATCH[1]} >= 15 )) || fail 'macOS 15 or newer is required'
fi

[[ ! -L "$BUILD_DIR" && ( ! -e "$BUILD_DIR" || -d "$BUILD_DIR" ) ]] || fail 'build must be a real directory'
mkdir -p "$BUILD_DIR"
TMP_DIR="$(mktemp -d "$BUILD_DIR/.nowplaying-install.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
ARCHIVE="tmux-nowplaying-v$VERSION-$HOST.tar.gz"
BASE_URL="https://github.com/barlevalon/tmux-nowplaying/releases/download/v$VERSION"
for name in "$ARCHIVE" SHA256SUMS.txt; do
    if [[ -n "$SOURCE_DIR" ]]; then
        cp "$SOURCE_DIR/$name" "$TMP_DIR/$name"
    else
        curl --fail --location --silent --show-error --proto '=https' --proto-redir '=https' --tlsv1.2 \
            -o "$TMP_DIR/$name" "$BASE_URL/$name"
    fi
done

HASH="$(awk -v name="$ARCHIVE" 'NF == 2 && $2 == name { print $1 }' "$TMP_DIR/SHA256SUMS.txt")"
[[ "$HASH" =~ ^[0-9a-fA-F]{64}$ ]] || fail 'missing or ambiguous archive checksum'
printf '%s  %s\n' "$HASH" "$ARCHIVE" > "$TMP_DIR/selected.sha256"
(
    cd "$TMP_DIR"
    if command -v sha256sum >/dev/null; then
        sha256sum -c selected.sha256
    else
        shasum -a 256 -c selected.sha256
    fi
)

FILES=(VERSION LICENSE BLOOD-LICENSE.txt UNICODE-LICENSE.txt RUNTIME.txt)
if [[ "$PLATFORM" == Darwin ]]; then FILES+=(nowplaying_mediaremote); fi
FILES+=(nowplaying)
mkdir "$TMP_DIR/staged"
for name in "${FILES[@]}"; do
    tar -xOf "$TMP_DIR/$ARCHIVE" "$name" > "$TMP_DIR/staged/$name"
    [[ -s "$TMP_DIR/staged/$name" ]] || fail "archive has an empty $name"
    [[ ! -d "$BUILD_DIR/$name" ]] || fail "build/$name must not be a directory"
    chmod 644 "$TMP_DIR/staged/$name"
done
[[ "$(< "$TMP_DIR/staged/VERSION")" == "$VERSION" ]] || fail 'archive VERSION does not match the pinned version'
chmod 755 "$TMP_DIR/staged/nowplaying"
if [[ "$PLATFORM" == Darwin ]]; then chmod 755 "$TMP_DIR/staged/nowplaying_mediaremote"; fi
for name in "${FILES[@]}"; do
    mv -f "$TMP_DIR/staged/$name" "$BUILD_DIR/$name"
done
printf 'Installed tmux-nowplaying v%s (%s) in %s\n' "$VERSION" "$HOST" "$BUILD_DIR"
