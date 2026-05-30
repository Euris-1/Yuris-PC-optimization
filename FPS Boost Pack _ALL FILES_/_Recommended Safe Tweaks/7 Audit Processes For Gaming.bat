@echo off
setlocal EnableExtensions
title Cold Tweaks - Audit Processes For Gaming

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp07 Audit Processes For Gaming.ps1"
echo.
pause
exit /b %errorlevel%
