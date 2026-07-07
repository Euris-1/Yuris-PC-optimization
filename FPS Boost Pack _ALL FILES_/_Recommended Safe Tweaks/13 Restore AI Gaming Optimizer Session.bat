@echo off
setlocal EnableExtensions
title Cold Tweaks - Restore AI Gaming Optimizer Session

fltmc >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp013 Restore AI Gaming Optimizer Session.ps1"
echo.
pause
exit /b %errorlevel%
