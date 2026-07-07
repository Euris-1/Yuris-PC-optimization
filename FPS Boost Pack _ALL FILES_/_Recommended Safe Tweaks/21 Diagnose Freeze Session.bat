@echo off
setlocal
title Cold Tweaks - Freeze Diagnosis
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp021 Diagnose Freeze Session.ps1"
echo.
pause
