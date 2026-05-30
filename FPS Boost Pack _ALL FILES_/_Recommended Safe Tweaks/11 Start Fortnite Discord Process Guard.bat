@echo off
setlocal EnableExtensions
title Cold Tweaks - Fortnite Discord Process Guard

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp011 Start Fortnite Discord Process Guard.ps1"
echo.
pause
exit /b %errorlevel%
