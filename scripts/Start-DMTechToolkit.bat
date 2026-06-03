@echo off
chcp 65001 >nul
title DM Tech Boot & Firmware Toolkit Enterprise Edition
color 09

REM ==========================================================
REM DM Tech Boot & Firmware Toolkit Enterprise Edition v2.2
REM Batch launcher for the PowerShell toolkit.
REM ==========================================================

set SCRIPT_DIR=%~dp0
set PS_SCRIPT=%SCRIPT_DIR%DMTechToolkit.ps1

echo ==========================================================
echo     DM Tech Boot ^& Firmware Toolkit Enterprise v2.2
echo ==========================================================
echo.
echo Recommended: Right-click this file and select:
echo Run as administrator
echo.
echo Security note:
echo This toolkit runs local Windows diagnostic commands only.
echo It does not upload data, collect passwords, or contact servers.
echo.

if not exist "%PS_SCRIPT%" (
    echo ERROR: PowerShell script not found:
    echo %PS_SCRIPT%
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%"

echo.
pause
