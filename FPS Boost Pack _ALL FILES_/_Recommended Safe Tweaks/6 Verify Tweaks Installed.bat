@echo off
setlocal EnableExtensions
title Cold Tweaks - Verify Tweaks Installed

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06 Verify Tweaks Installed.ps1"
echo.
pause
exit /b %errorlevel%
