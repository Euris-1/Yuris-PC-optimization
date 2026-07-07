@echo off
setlocal EnableExtensions
title Cold Tweaks Desktop App

where npm.cmd >nul 2>&1
if not "%errorlevel%"=="0" (
    echo npm was not found. Repair Node.js, then run npm install in this folder.
    pause
    exit /b 1
)

if not exist "%~dp0node_modules\electron\dist\electron.exe" (
    echo Desktop dependencies are not installed.
    echo Run: npm install --save-dev electron electron-builder
    echo Then run: npm rebuild electron
    pause
    exit /b 1
)

set "ELECTRON_RUN_AS_NODE="
cd /d "%~dp0"
call npm.cmd start
exit /b %errorlevel%
