@echo off
setlocal EnableExtensions
title Cold Tweaks - Discord Only Gaming Session

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp08 Start Discord Only Gaming Session.ps1"
echo.
pause
exit /b %errorlevel%
