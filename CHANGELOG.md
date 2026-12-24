# Changelog

## [2.0.0] - Unreleased

### Added
- Native Linux x86-64, Linux arm64, and macOS arm64 release archives with SHA-256 checksums.
- Explicit version-pinned installer with offline archive support and checksum verification.
- Native Blood installer and artifact-audit tests, plus installed-archive tmux contracts.
- PR packaging checks and a version-tag release workflow. PR checks cannot publish releases.

### Changed
- Replaced the Bash runtime with a Blood 0.0.19 executable. Source builds remain available.
- macOS reads MediaRemote through Apple's `/usr/bin/osascript` with a bundled AppleScript adapter. No Xcode, command line tools, or Spotify Automation permission is needed at runtime.
- Linux archives target baseline x86-64 or Armv8-A and require glibc 2.36 or newer.
- Numeric options use decimal notation, including leading zeros. Invalid and overflowing values use defaults.

### Fixed
- Replaced the standalone compiled macOS helper, which silently returned no metadata under the macOS 15.4+ process-identity restriction. Read-only playback was verified on macOS 27.2.1 against Apple's Swift control.
- Artifact checks reject a compiled MediaRemote helper or a non-Apple interpreter path.

### Breaking
- macOS binaries require Apple Silicon and a macOS 15 deployment target. macOS 10.15 through 14 and Intel Macs are no longer supported.
- Install the binary explicitly after cloning or updating the plugin. The status command never downloads or builds it.
- Blood is pre-alpha. MediaRemote remains a private framework, and playback behavior needs verification on each macOS version.

## [1.1.1] - 2026-08-22
### Added
- Linux and macOS CI coverage for shell tests, static checks, and Swift type-checking.

### Changed
- Scrolling now schedules client-targeted refreshes without changing tmux's `status-interval`.
- Linux reads the selected player's final status and metadata from one coherent snapshot.
- Simplified status interpolation and scrolling wrap logic.
- Installation documentation now recommends pinning a stable release tag.

### Fixed
- Explicitly empty tmux options are preserved, while empty or invalid numeric options use built-in defaults before clamping.
- Empty, title-only, and artist-only adapter metadata render correctly.
- Adapter metadata containing tabs or line breaks no longer corrupts the record protocol.
- Positive macOS playback rates are classified as playing.
- Every `#{nowplaying}` placeholder in a status option is expanded safely, including plugin paths containing spaces.

## [1.1.0] - 2026-05-31
### Added
- Linux MPRIS adapter now reports playback status and metadata separately.
- Paused and stopped media can render with configurable icons when metadata is available.
- Shell regression suite for option parsing, adapter parsing, and mocked Linux playback states.

### Changed
- Simplified README around install, usage, options, and troubleshooting.
- Centralized tmux option defaults in shared helpers.
- Isolated automatic `status-interval` management from display formatting.
- Removed legacy agent-file symlinks; `AGENTS.md` is the source of truth.

### Fixed
- Invalid numeric tmux options now fall back or clamp instead of causing shell comparison errors.

## [1.0.0] - 2025-06-26
### Added
- Initial release
- MediaRemote framework integration for system-wide now playing info
- TPM compatibility
- Customizable playing/paused/stopped icons
- Support for all macOS media apps
