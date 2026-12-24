# Agent instructions for tmux-nowplaying

## Project shape
- TPM entrypoint: `nowplaying.tmux`
- Runtime launcher: `scripts/nowplaying.sh`
- Native Blood runtime: `src/`
- macOS adapter source: `scripts/nowplaying_mediaremote.swift`
- Native build recipe: `scripts/build.sh`, including `build/nowplaying_mediaremote` on macOS
- Executable contract tests, installer tests, and command fixtures: `tests/contract/`
- Explicit binary installer: `scripts/install.sh`; version pin: `VERSION`
- Native packaging and installed-archive verification: `scripts/package.sh`, `scripts/verify-package.sh`
- Blood artifact auditor and native unit tests: `tools/release/`
- Blood compiler pin and build tasks: `mise.toml`
- PR packaging and tag-only publication: `.github/workflows/release.yml`

## Verification
- Full checks: `mise run test`
- Source build: `mise run build`
- Build, audit, install, and test a native archive: `mise run package`
- Offline binary installation: `./scripts/install.sh --archive-dir /path/to/artifacts`
- Unit tests: `mise exec -- blood test --engine native`
- Executable contracts: `./scripts/contract.sh`
- Baseline comparison: `NOWPLAYING_ROOT=/path/to/old/plugin ./scripts/contract.sh`
- Shell syntax: `bash -n nowplaying.tmux scripts/*.sh`
- Shell lint: `shellcheck -x nowplaying.tmux scripts/*.sh`
- `mise run build` compiles the macOS adapter for arm64 with deployment target 15.0.
- Artifact audit tests: `cd tools/release && mise exec -- blood test --engine native`
- A missing executable must never trigger a download or build from the status command.

Run `blood test` during development. Finish with `blood check`, `blood lint`,
and `blood build`. Contract tests must drive the built executable through its
launcher, not replace it with imports of production helpers. Keep test logic and
fixtures in Blood. Shell scripts only coordinate tools and route test commands.

## Compatibility
- tmux 2.9+
- Linux with D-Bus/MPRIS through `playerctl`. Prebuilt archives require glibc 2.36+.
- Linux release CPUs are baseline x86-64 and Armv8-A. Build and audit with `BLOOD_CPU=generic`.
- macOS arm64 binaries target macOS 15.0 and use the MediaRemote private framework.
- Blood 0.0.19 and Clang 16+ for source builds. macOS builds also need Swift. No compiler at runtime.
- The Blood compiler itself requires x86-64-v3 on Linux x86-64. Do not confuse that with the generated binary's CPU requirement.
- Version 2 drops macOS 10.15 through 14 and Intel Mac support.

## Runtime behavior
- Keep the status command's stderr quiet for platform, metadata, and tmux failures.
- Respect local tmux options before global options, including explicit empty strings.
- Adapter output is one line: `Status<TAB>Artist<TAB>Title`.
- Empty metadata means no display. Recognize Playing, Paused, and Stopped.
- Preserve exact player and client arguments. Do not interpolate them into shell code.
- Do not add a daemon, cache, fallback Bash runtime, or new runtime library.
- Keep all download and installation work in the explicit installer, never the status path.
- Verify checksums before extraction. Extract named payload members to staging files, not an archive-controlled directory tree.
- Preserve existing binaries on download, checksum, or extraction failures.
- Executable shell and Swift files must stay mode `755`.

## Releases
- `VERSION` is the stable release pin. Tags must be `v` plus that exact value.
- Archive names are `tmux-nowplaying-v<VERSION>-<platform>.tar.gz` with `linux-x86_64`, `linux-arm64`, or `macos-arm64`.
- Keep Linux builds native on Ubuntu 24.04 with Clang 18. Inspect actual ELF imports, including `GLIBC_ABI_DT_RELR`, instead of inferring requirements from the runner.
- Reject a Linux effective glibc floor above 2.36 or post-baseline CPU features.
- Check macOS deployment targets, system-only dylibs, and code signatures for both binaries.
- PR jobs upload archives and checksums only. Contents-write permission belongs only to the tag-only publication job after all native checks.
- Keep required CI job names `Linux` and `macOS` unchanged.
- Do not merge a binary-dependent version until its approved release assets exist.
- Release preparation does not authorize a merge, tag, or publication.

## Documentation and Git
- Keep `README.md` user-facing. Document only behavior that the code supports.
- Tie platform claims to actual verification. Record the exact archive checksum and observed OS version for live tests. Native builds and mocks do not prove MediaRemote playback on other macOS versions.
- Keep live-player tests isolated. Mute before playback, restore original state, and stop on permission requests. Never modify an installed plugin or live tmux config during verification.
- Keep `AGENTS.md` as the only agent-instruction filename.
- Do not mention AI tools or agents in commits, PRs, changelog entries, or code comments.
