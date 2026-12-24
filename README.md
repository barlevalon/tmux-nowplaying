# tmux-nowplaying

Show the currently playing track in your tmux status bar.

This branch replaces the Bash runtime with a native Blood executable.
Blood is pre-alpha. Build the executable before loading the plugin.

- macOS: reads the system Now Playing state through MediaRemote.
- Linux: reads MPRIS players through `playerctl`.

![tmux-nowplaying screenshot](screenshot.png)

## Requirements

- tmux 2.9+
- Linux with `playerctl`, or macOS 15+ on Apple Silicon
- Blood 0.0.19 and Clang 16+ to build. macOS builds also need Swift.
- No compiler is needed at runtime.

The Blood toolchain supports Linux x86-64-v3, Linux arm64, and macOS arm64.
Intel macOS is a cross-compilation target, not a supported compiler host.
This branch drops the previous macOS 10.15 minimum.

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
set -g @plugin 'barlevalon/tmux-nowplaying#rewrite/blood'
```

Press `prefix + I`, then build the executable:

```bash
cd ~/.tmux/plugins/tmux-nowplaying
mise trust
mise install
mise run build
```

Reload your tmux configuration after the build. Rebuild after each plugin update.
The plugin never downloads or compiles code at runtime.
The `v1.1.1` tag still contains the previous Bash implementation.

### Manual

```bash
git clone --branch rewrite/blood https://github.com/barlevalon/tmux-nowplaying ~/.tmux/plugins/tmux-nowplaying
cd ~/.tmux/plugins/tmux-nowplaying
mise trust
mise install
mise run build
```

Add to `~/.tmux.conf`:

```tmux
run-shell ~/.tmux/plugins/tmux-nowplaying/nowplaying.tmux
```

Reload tmux:

```bash
tmux source-file ~/.tmux.conf
```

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

If the executable is missing or out of date, run `mise run build` in the plugin directory.
The status command does not build a missing executable.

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
The tests include native Blood unit tests, executable contract tests with isolated
command fixtures, and an isolated tmux server. Contract assertions and fixtures
use Blood. Python is not required. ShellCheck checks the remaining shell entrypoints.
The macOS build compiles the Swift adapter. Live MediaRemote playback needs a separate test on a Mac.

## License

MIT. See [LICENSE](LICENSE).
