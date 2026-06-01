@echo off
setlocal EnableExtensions
title Stop Cold Tweaks 3D Website

powershell -NoProfile -ExecutionPolicy Bypass -Command "$connections = Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue; if (!$connections) { Write-Host 'No website server found on port 3000.'; exit 0 }; $connections | ForEach-Object { try { Stop-Process -Id $_.OwningProcess -Force; Write-Host ('Stopped process ' + $_.OwningProcess) } catch { Write-Host ('Could not stop process ' + $_.OwningProcess + ': ' + $_.Exception.Message) } }"
pause
