@echo off
setlocal EnableExtensions
title Cold Tweaks Control Center

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
echo.
pause
exit /b %errorlevel%
