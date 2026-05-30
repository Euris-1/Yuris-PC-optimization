@echo off
setlocal EnableExtensions
title Cold Tweaks - Danger Scan

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp015 Danger Scan.ps1"
pause
exit /b %errorlevel%
