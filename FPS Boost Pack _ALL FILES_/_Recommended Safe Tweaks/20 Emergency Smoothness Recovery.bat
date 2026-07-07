@echo off
setlocal
title Cold Tweaks - Emergency Smoothness Recovery
fltmc >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Requesting administrator access...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File ""%~dp020 Emergency Smoothness Recovery.ps1""'"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp020 Emergency Smoothness Recovery.ps1"
echo.
pause