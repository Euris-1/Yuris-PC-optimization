@echo off
setlocal EnableExtensions
title Cold Tweaks - Aim Input Optimizer

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "STAMP=%%I"
set "BACKUP_DIR=%~dp0Backups\AimInput-%STAMP%"
mkdir "%BACKUP_DIR%" >nul 2>&1

echo Backing up mouse, keyboard, and accessibility registry areas to:
echo %BACKUP_DIR%
reg export "HKCU\Control Panel\Mouse" "%BACKUP_DIR%\HKCU_Mouse.reg" /y >nul 2>&1
reg export "HKCU\Control Panel\Accessibility" "%BACKUP_DIR%\HKCU_Accessibility.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" "%BACKUP_DIR%\HKLM_mouclass_Parameters.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" "%BACKUP_DIR%\HKLM_kbdclass_Parameters.reg" /y >nul 2>&1

echo.
echo Applying aim/input consistency tweaks...

rem Disable Windows pointer acceleration.
Reg.exe add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Mouse" /v "MouseSensitivity" /t REG_SZ /d "10" /f

rem Prevent accessibility popups or input filters from interrupting gameplay.
Reg.exe add "HKCU\Control Panel\Accessibility\MouseKeys" /v "Flags" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Accessibility\StickyKeys" /v "Flags" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Accessibility\Keyboard Response" /v "Flags" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Accessibility\ToggleKeys" /v "Flags" /t REG_SZ /d "0" /f

rem Original pack queue values, applied cleanly without opening Regedit.
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v "MouseDataQueueSize" /t REG_DWORD /d "100" /f
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" /v "KeyboardDataQueueSize" /t REG_DWORD /d "100" /f

echo.
echo Done. Sign out/restart before judging mouse feel.
echo Backups were saved in:
echo %BACKUP_DIR%
pause
exit /b 0
