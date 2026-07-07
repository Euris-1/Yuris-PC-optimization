@echo off
setlocal EnableExtensions
title Cold Tweaks - Compare Fortnite Benchmarks
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp019 Compare Fortnite Benchmarks.ps1"
echo.
pause
exit /b %errorlevel%
