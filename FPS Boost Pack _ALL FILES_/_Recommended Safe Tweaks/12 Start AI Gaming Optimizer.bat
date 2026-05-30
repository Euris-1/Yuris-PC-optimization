@echo off
setlocal EnableExtensions
title Cold Tweaks - AI Gaming Optimizer

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp012 Start AI Gaming Optimizer.ps1"
echo.
pause
exit /b %errorlevel%
