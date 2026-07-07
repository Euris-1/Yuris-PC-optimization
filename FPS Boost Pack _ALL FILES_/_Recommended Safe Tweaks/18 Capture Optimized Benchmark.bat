@echo off
setlocal EnableExtensions
title Cold Tweaks - Optimized Fortnite Benchmark
fltmc >nul 2>&1
if not "%errorlevel%"=="0" (
    echo This benchmark requires administrator access for ETW capture.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp017 Capture Fortnite Benchmark.ps1" -Mode optimized -DurationSeconds 60
echo.
pause
exit /b %errorlevel%
