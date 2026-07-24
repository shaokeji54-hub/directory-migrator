---
name: directory-migrator
version: 1.0.0
license: MIT
spdx-id: MIT
created: 2026-07-24
modified: 2026-07-24
description: Migrate software data directories from C: drive (or any source) to another drive using robocopy + junction (mklink /J). Use when: (1) user asks to move any application's default data folder, workspace, or storage location to D: drive or another disk; (2) C: drive is running low on space and specific app folders need relocation; (3) user wants to redirect a software's data path without reinstalling or reconfiguring the app itself.
---

# Directory Migrator

Safely migrate any software's data directory to another drive using the **robocopy + junction** technique. The app never knows the folder moved -- Windows transparently redirects via the junction point.

## How It Works

1. **robocopy** -- copies all files with permissions and timestamps intact
2. **move** -- renames the original directory as backup (`_backup`)
3. **mklink /J** -- creates a directory junction from original path to new location

A directory junction is Windows native (not a symlink) -- transparent for all apps, no config changes needed, survives reboots.

## Workflow

### 1. Understand the Requirement
Ask the user which app, what's the source path, and target path on D:

### 2. Verify the Source Path
```
powershell: Test-Path "source_path"
```

### 3. Run the Migration
Use the bundled `scripts/migrate_dir.bat`:
```
migrate_dir.bat "C:\Users\user\App\Data" "D:\Data\App"
```

The script handles: copy via robocopy, backup rename, junction creation. If the source is locked, it creates a startup script instead.

### 4. Verify
```
fsutil reparsepoint query "original_path"
```
Expected: `Reparse Tag: 0xA0000003`, `Substitute Name: D:\...`

### 5. Clean Up
Delete the `_backup` folder once confirmed working.

## Script: migrate_dir.bat
- Usage: `migrate_dir.bat "source" "target"`
- On success: source -> source_backup, junction created
- On lock: creates startup script + Run registry entry
- Rollback: restores backup if junction fails

## Troubleshooting
- Access denied: run as Administrator
- Directory in use: close the app or restart (startup script handles it)
- Junction fails: need NTFS + Run as Admin
- App can't find files: restart the app after migration

## Safety
- Original directory is never deleted -- renamed as `_backup`
- robocopy preserves ACLs, timestamps
- Junction is Windows-native, no third-party tools
- Full rollback: delete junction, delete D: data, rename backup back
- Never migrate Windows system directories (C:\Windows, C:\Program Files)
