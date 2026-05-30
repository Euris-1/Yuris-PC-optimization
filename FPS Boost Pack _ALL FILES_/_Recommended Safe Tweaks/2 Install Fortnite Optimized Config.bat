@echo off
setlocal EnableExtensions
title Cold Tweaks - Install Fortnite Optimized Config

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp02 Install Fortnite Optimized Config.ps1"
echo.
pause
exit /b %errorlevel%
