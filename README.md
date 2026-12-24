# tmux-nowplaying

Show the currently playing track in your tmux status bar.

The status command is a native executable built with Blood 0.0.19.
Blood is pre-alpha. Install a prebuilt binary before loading the plugin.

- macOS: reads the system Now Playing state through MediaRemote.
- Linux: reads MPRIS players through `playerctl`.

![tmux-nowplaying screenshot](screenshot.png)

## Requirements

- tmux 2.9+
- Linux with a D-Bus session and `playerctl`, or macOS with MediaRemote
- Bash, tar, gzip, awk, and a SHA-256 tool for installation. Network installation also needs curl.

Prebuilt archives have these CPU and OS requirements:

| Archive platform | CPU baseline | OS or ABI requirement |
| --- | --- | --- |
| `linux-x86_64` | Baseline x86-64. AVX2 is not required. | glibc 2.36+ |
| `linux-arm64` | Armv8-A. Dot product and LSE are not required. | glibc 2.36+ |
| `macos-arm64` | Apple Silicon | macOS 15+ deployment target |

No Blood, Clang, or Swift compiler is needed at runtime. The macOS archive
includes a read-only AppleScript adapter hosted by Apple's `/usr/bin/osascript`.
Xcode, command line tools, and Spotify Automation permission are not required.
Each archive includes `RUNTIME.txt` with its source commit, compiler versions,
CPU audit, and library requirements.

The Linux requirement includes `GLIBC_ABI_DT_RELR`, even when the highest numeric
symbol version is `GLIBC_2.34`. Ubuntu 22.04's glibc 2.35 is too old. Musl is not supported.
MediaRemote is a private framework. Since macOS 15.4, a standalone compiled
helper can return no metadata even while music is playing. The adapter uses
Apple's signed interpreter to read MediaRemote directly, not Apple Events to Spotify.
See the [MediaRemote identity restriction](https://github.com/ungive/mediaremote-adapter#why-this-works).
Private APIs can change between macOS versions. A deployment target does not prove
live playback on every later version.

Version 2 drops macOS 10.15 through 14 and Intel Mac support.
Use `v1.1.1` for the previous Bash implementation.

Install `playerctl` on Linux:

```bash
# Arch
sudo pacman -S playerctl

# Debian/Ubuntu
sudo apt install playerctl

# Fedora
sudo dnf install playerctl
```

## Install

### TPM

Add to `~/.tmux.conf`:

```tmux
set -g @plugin 'barlevalon/tmux-nowplaying#v2.0.0'
```

Press `prefix + I`, then install the pinned binary:

```bash
cd ~/.tmux/plugins/tmux-nowplaying
./scripts/install.sh
```

Use your TPM plugin directory if it differs from `~/.tmux/plugins`.
Reload tmux after installation. Run the installer again after changing the pinned plugin version.
TPM clones the plugin; it does not download a binary automatically.
The status command never downloads or compiles code.

### Manual

```bash
git clone --branch v2.0.0 https://github.com/barlevalon/tmux-nowplaying ~/.tmux/plugins/tmux-nowplaying
cd ~/.tmux/plugins/tmux-nowplaying
./scripts/install.sh
```

Add to `~/.tmux.conf`:

```tmux
run-shell ~/.tmux/plugins/tmux-nowplaying/nowplaying.tmux
```

Reload tmux:

```bash
tmux source-file ~/.tmux.conf
```

### Installer behavior

`./scripts/install.sh` reads the pinned version from `VERSION`, selects the native
archive, and verifies its entry in `SHA256SUMS.txt`. It stages the complete payload
before replacing files under `build/`. Failed downloads, checksum checks, and extraction
leave the existing binaries unchanged. Each file replacement is atomic.

To install downloaded release or CI artifacts without network access:

```bash
./scripts/install.sh --archive-dir /path/to/artifacts
```

The directory must contain the matching archive and `SHA256SUMS.txt`.
Checksums detect corruption, not a compromised publisher. The macOS Blood executable
is ad-hoc signed, not Developer ID signed or notarized. Its adapter is an AppleScript file. The installer does not
change Gatekeeper or privacy permissions.

### Build from source

Source builds remain available. Install Blood 0.0.19 and Clang 16+, then run:

```bash
mise trust
mise install
mise run build
```

The Blood compiler needs x86-64-v3 on Linux x86-64. That requirement applies to the
compiler, not the prebuilt plugin binary. Builds use `BLOOD_CPU=generic`.
Source-built binaries use the build host's system libraries.

## Use

Add `#{nowplaying}` to `status-left` or `status-right`:

```tmux
set -g status-right '#{nowplaying} | %H:%M'
```

When media is playing, output looks like:

```text
♪ Artist - Title
```

Paused media is shown when the platform reports track metadata. Nothing is shown when no supported player has renderable metadata.

## Options

```tmux
# Prefix for playing media. Default: "♪ "
set -g @nowplaying_playing_icon "🎵 "

# Prefix for paused media. Default: ""
set -g @nowplaying_paused_icon "⏸ "

# Prefix for stopped media with metadata. Default: ""
set -g @nowplaying_stopped_icon "⏹ "

# Enable scrolling for long text. Default: "no"
set -g @nowplaying_scrolling_enabled "yes"

# Width before scrolling/truncation. Default: 50, minimum: 4
set -g @nowplaying_scrollable_threshold 50

# Scroll speed. Default: 1, range: 1-10
set -g @nowplaying_scroll_speed 1

# Gap between repeated scrolling text. Default: "   "
set -g @nowplaying_scroll_padding "   "
```

Numeric options use decimal notation, including leading zeros. Invalid or overflowing
values use the default. Scrolling retains the previous byte-width behavior, which can
split a multibyte character.

### Status refresh

tmux refreshes `#(...)` commands on `status-interval`:

```tmux
set -g status-interval 2
```

For smoother scrolling, the plugin can schedule a client refresh while long text is scrolling. This does not change `status-interval`:

```tmux
# Schedule smoother scrolling refreshes. Default: "no"
set -g @nowplaying_auto_interval "yes"

# Seconds between scheduled refreshes. Default/minimum: 1
set -g @nowplaying_playing_interval 1
```

## Troubleshooting

Test the plugin directly:

```bash
~/.tmux/plugins/tmux-nowplaying/scripts/nowplaying.sh
```

If the executable is missing or out of date, run `./scripts/install.sh` in the plugin directory.
Use `mise run build` only for an explicit source build. The status command stays quiet
when the executable is missing and does not repair the installation.

Linux checks:

```bash
command -v playerctl
playerctl -l
playerctl metadata
```

macOS adapter check:

```bash
~/.tmux/plugins/tmux-nowplaying/build/nowplaying_mediaremote
```

If scrolling settings remain after removing them from your config, unset the tmux options:

```bash
tmux set-option -gu @nowplaying_scrolling_enabled
tmux set-option -gu @nowplaying_scrollable_threshold
tmux set-option -gu @nowplaying_scroll_speed
tmux set-option -gu @nowplaying_scroll_padding
tmux set-option -gu @nowplaying_auto_interval
tmux set-option -gu @nowplaying_playing_interval
```

## Development

Run all checks with the pinned Blood compiler:

```bash
mise run test
```

Development checks require ShellCheck and the system `script` command as well as tmux.
The tests include native Blood unit tests, installer and runtime contracts,
an attached client on an isolated tmux server, and artifact-audit tests.
Assertions and command fixtures use Blood. Python is not required.
ShellCheck checks the shell entrypoints.

Build and verify the native archive:

```bash
mise run package
```

The recipe audits the executable and emitted IR, packages the binaries and licenses,
installs the archive in a temporary plugin directory, and reruns the executable contracts.
`tools/release/` checks ELF glibc imports and CPU targets, or Mach-O deployment targets
and system-library dependencies. The macOS adapter audit rejects a compiled helper
or a non-Apple interpreter path. The Linux glibc ceiling is 2.36.

Pull requests run the same recipe natively on Linux x86-64, Linux arm64, and macOS arm64.
CI uploads three archives and `SHA256SUMS.txt` without publishing a release.
A pushed `vX.Y.Z` tag must match `VERSION`; publication waits for every native package check.
Do not merge a binary-dependent version until its approved release assets exist.

Native CI does not prove live MediaRemote playback. On macOS 27.2.1, read-only
SSH and isolated-tmux comparisons reproduced empty output from the old compiled
helper while Apple's Swift returned the playing track. The AppleScript replacement
returned the same metadata as that control. This does not verify paused or stopped
transitions, or live playback on other macOS versions. Never change playback,
volume, or mute during a read-only verification.

## License

MIT. See [LICENSE](LICENSE). Archives also include the Blood standard-library
and Unicode notices from [licenses/blood](licenses/blood).
