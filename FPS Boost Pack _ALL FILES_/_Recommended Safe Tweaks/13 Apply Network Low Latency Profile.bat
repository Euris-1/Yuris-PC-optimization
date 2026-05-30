@echo off
setlocal EnableExtensions
title Cold Tweaks - Network Low Latency Profile

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp013 Apply Network Low Latency Profile.ps1"
pause
exit /b %errorlevel%
