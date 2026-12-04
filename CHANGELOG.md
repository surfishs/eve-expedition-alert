# Changelog

All notable changes to this project are documented in this file.
The format is based on Keep a Changelog and this project adheres to Semantic Versioning.

## [Unreleased]

## [1.0.0] - 2026-12-04

### Added
- Multi-account monitoring: each account keeps its own log directory, channels, keywords and block words, and can be enabled independently.
- Automatic discovery of the EVE `Chatlogs` directory, trying common locations first and then a bounded-depth disk search with file-header validation.
- Log rotation following: re-checks the newest log file every 2 seconds so switching files does not lose messages.
- Screening pipeline: blocked players (with `*` / `?` wildcards), whole-line block words, ignored channel pins and tutorial lines, then keyword matching.
- Alert sound playback from `wav` or `mp3`, with preview, mute and system-sound fallback.
- Bubble notifications: self-drawn popup, 8-second timeout, pause on hover, click to focus the main window.
- Scan panel that enumerates characters × channels and adds the selected ones as accounts in bulk, backed by `.scan_cache.json`.
- Candidate word manager for inserting saved terms while editing keywords.
- System tray support through `pystray`, including a close-to-tray window mode.
- Headless self-test via `--selftest`, writing results to `selftest.txt`.

### Changed
- `build.bat` selects an interpreter automatically and accepts a `PYTHON` override instead of relying on whatever `python` resolves to on `PATH`.
- `README.md` and `使用说明.md` aligned with the current config schema: dropped the removed quiet-words stage and the inert `alert` keys.

[Unreleased]: https://github.com/surfishs/eve-expedition-alert/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/surfishs/eve-expedition-alert/commits/v1.0.0
