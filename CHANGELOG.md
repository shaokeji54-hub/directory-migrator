# Changelog

All notable changes to this skill are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-07-24

### Added

- Initial skill definition: directory migration via robocopy + junction
- Automated migration workflow with verification steps
- `migrate_dir.bat` script: handles copy, backup rename, junction creation
- Locked-directory fallback: creates startup script + Run registry entry
- Rollback procedure: restore backup if junction creation fails

[1.0.0]: https://github.com/shaokeji54-hub/skills/releases/tag/directory-migrator-v1.0.0

