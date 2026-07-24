@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================
REM Directory Migrator Script
REM Usage: migrate_dir.bat "source" "target"
REM ============================================

set "SRC=%~1"
set "DST=%~2"

if "%SRC%"=="" (
    echo Usage: %~nx0 "C:\path\to\source" "D:\path\to\target"
    pause
    exit /b 1
)
if "%DST%"=="" (
    echo Please specify target directory on target drive
    pause
    exit /b 1
)

echo.
echo ============================================
echo  Directory Migrator
echo ============================================
echo Source: %SRC%
echo Target: %DST%
echo.

if not exist "%SRC%" (
    echo ERROR: Source not found: %SRC%
    pause
    exit /b 1
)

if not exist "%DST%" mkdir "%DST%"

REM Step 1: Copy
echo [1/3] Copying data (robocopy)...
robocopy "%SRC%" "%DST%" /E /COPY:DAT /DCOPY:T /R:2 /W:2 /NP /NDL
if errorlevel 8 (
    echo ERROR: robocopy failed - check permissions
    pause
    exit /b 1
)
echo [1/3] Complete

REM Step 2: Rename original
echo [2/3] Renaming original as backup...
set "BACKUP=%SRC%_backup"
move /Y "%SRC%" "%BACKUP%"
if errorlevel 1 (
    echo.
    echo WARNING: Source directory is in use by a running process.
    echo Creating startup script for next reboot...
    set "STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
    set "SFILE=dir_migrate_%RANDOM%.bat"
    (
        echo @echo off
        echo chcp 65001 ^>nul
        echo ping -n 5 127.0.0.1 ^>nul
        echo move /Y "%SRC%" "%BACKUP%"
        echo if not exist "%SRC%" mklink /J "%SRC%" "%DST%"
        echo if exist "%SRC%" reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "DirMig_%SRC:\=_%" /f ^>nul 2^>^&1
        echo if exist "%SRC%" del "%%~f0"
    ) > "%STARTUP%\%SFILE%"
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "DirMig_%SRC:\=_%" /d "%STARTUP%\%SFILE%" /f >nul
    echo Startup script created.
    echo To complete: close all apps using this folder, then restart.
    pause
    exit /b 0
)
echo [2/3] Complete

REM Step 3: Junction
echo [3/3] Creating directory junction...
mklink /J "%SRC%" "%DST%"
if errorlevel 1 (
    echo ERROR: Junction failed - restoring backup
    move /Y "%BACKUP%" "%SRC%"
    pause
    exit /b 1
)
echo [3/3] Complete

echo.
echo ============================================
echo  Migration Successful!
echo ============================================
echo   Data stored at: %DST%
echo   Backup at:     %BACKUP%
echo ============================================
echo.
pause
