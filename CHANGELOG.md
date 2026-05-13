# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-05-13

### Fixed
- Fixed dangling typo `o :eof` at end of AIO script
- Added missing `DisableCMD /d 2` in System Hardening Lock (AIO + standalone script)
- Added error suppression (`>nul 2>&1`) to all `reg delete` commands in `Unlock_Wallpaper.bat`

### Added
- **Logging System**: All actions now logged to `logs/shield.log` with timestamps
- **PIN Protection**: Unlock operations require Admin PIN (configurable via `config/admin_pin.txt`)
- **Adobe Telemetry Blocker**: New menu option [7] to apply/remove Adobe blocklist from `assets/hosts`
- `.gitignore` for GitHub repository
- `LICENSE` file (MIT)
- `CHANGELOG.md` for version tracking
- `config/admin_pin.txt` for configurable PIN
- `logs/` directory for action logs

### Changed
- Main menu now shows version number (v1.0.0)
- Main menu expanded from 7 to 8 options (added Adobe Blocker)
- Stealth mode now also hides `logs/` folder
- Auto-Run mode now includes logging
