# Changelog

All notable changes to this project are documented in this file.
The format is based on Keep a Changelog and this project adheres to Semantic Versioning.

## [Unreleased]

## [1.0.1] - 2026-12-04

### Added
- First-run onboarding: offers to auto-detect the log directory and, once it is set, scans the folder and lists the characters found in it.
- Single-instance behaviour: launching the executable again brings the existing window to the front instead of starting a second copy.
- The main window remembers its size and position between runs, and re-centres itself when the remembered position is off-screen.
- An inline folder button in the log-directory field opens that folder in Explorer, and is disabled while the path is not a valid folder.

### Changed
- Closing the window quits the application by default; keeping it in the tray is now opt-in through the `关闭窗口时直接退出（不驻留托盘）` checkbox.
- Bubble notifications are enabled by default.
- Log-directory controls relabelled for clarity: `浏览…`, `自动查找`, `扫描…`, each with a tooltip.
- All dialogs now open centred instead of at the screen's top-left corner.
- `build.bat` no longer overwrites an existing `dist\config.json` when rebuilding.
- Documentation restructured: `README.md` is now the complete guide, and `使用说明.md` a short quickstart shipped in the release package.

[Unreleased]: https://github.com/surfishs/eve-expedition-alert/compare/v1.0.1...HEAD
[1.0.1]: https://github.com/surfishs/eve-expedition-alert/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/surfishs/eve-expedition-alert/commits/v1.0.0
