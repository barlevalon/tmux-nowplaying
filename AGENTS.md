# Agent instructions for tmux-nowplaying

## Project shape
- TPM entrypoint: `nowplaying.tmux`
- Runtime launcher: `scripts/nowplaying.sh`
- Native Blood runtime: `src/`
- macOS adapter source: `scripts/nowplaying_mediaremote.swift`
- Native build recipe: `scripts/build.sh`, including `build/nowplaying_mediaremote` on macOS
- Executable contract tests and command fixtures: `tests/contract/`
- Blood compiler pin and build tasks: `mise.toml`

## Verification
- Full checks: `mise run test`
- Build: `mise run build`
- Unit tests: `mise exec -- blood test --engine native`
- Executable contracts: `./scripts/contract.sh`
- Baseline comparison: `NOWPLAYING_ROOT=/path/to/old/plugin ./scripts/contract.sh`
- Shell syntax: `bash -n nowplaying.tmux scripts/*.sh`
- Shell lint: `shellcheck -x nowplaying.tmux scripts/*.sh`
- macOS adapter: `swiftc -typecheck scripts/nowplaying_mediaremote.swift`
- A missing executable must never trigger a download or build from the status command.

Run `blood test` during development. Finish with `blood check`, `blood lint`,
and `blood build`. Contract tests must drive the built executable through its
launcher, not replace it with imports of production helpers. Keep test logic and
fixtures in Blood. Shell scripts only coordinate tools and route test commands.

## Compatibility
- tmux 2.9+
- Linux with D-Bus/MPRIS through `playerctl`
- macOS 15+ on Apple Silicon with the MediaRemote private framework. Swift is a build dependency only.
- Blood 0.0.19 and Clang 16+ for builds. No compiler at runtime.
- This experimental branch intentionally raises the previous macOS 10.15 minimum.

## Runtime behavior
- Keep the status command's stderr quiet for platform, metadata, and tmux failures.
- Respect local tmux options before global options, including explicit empty strings.
- Adapter output is one line: `Status<TAB>Artist<TAB>Title`.
- Empty metadata means no display. Recognize Playing, Paused, and Stopped.
- Preserve exact player and client arguments. Do not interpolate them into shell code.
- Do not add a daemon, cache, fallback Bash runtime, or new runtime library.
- Executable shell and Swift files must stay mode `755`.

## Documentation and Git
- Keep `README.md` user-facing. Document only behavior that the code supports.
- Tie platform claims to actual verification. Linux mocks do not prove MediaRemote works.
- Keep `AGENTS.md` as the only agent-instruction filename.
- Do not mention AI tools or agents in commits, PRs, changelog entries, or code comments.
