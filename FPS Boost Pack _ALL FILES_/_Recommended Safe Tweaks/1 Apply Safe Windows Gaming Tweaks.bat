@echo off
setlocal EnableExtensions
title Cold Tweaks - Safe Windows Gaming Tweaks

fltmc >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "STAMP=%%I"
set "BACKUP_DIR=%~dp0Backups\%STAMP%"
mkdir "%BACKUP_DIR%" >nul 2>&1

echo Backing up affected registry areas to:
echo %BACKUP_DIR%
reg export "HKCU\System\GameConfigStore" "%BACKUP_DIR%\HKCU_GameConfigStore.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" "%BACKUP_DIR%\HKCU_GameDVR.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "%BACKUP_DIR%\HKCU_Personalize.reg" /y >nul 2>&1
reg export "HKCU\Control Panel\Accessibility" "%BACKUP_DIR%\HKCU_Accessibility.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\GameBar" "%BACKUP_DIR%\HKCU_GameBar.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "%BACKUP_DIR%\HKCU_BackgroundAccessApplications.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" "%BACKUP_DIR%\HKCU_Search.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\SettingSync" "%BACKUP_DIR%\HKCU_SettingSync.reg" /y >nul 2>&1
reg export "HKCU\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "%BACKUP_DIR%\HKCU_PushNotifications.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "%BACKUP_DIR%\HKLM_GameDVR_Policy.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\PolicyManager\default\ApplicationManagement\AllowGameDVR" "%BACKUP_DIR%\HKLM_AllowGameDVR_PolicyManager.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "%BACKUP_DIR%\HKLM_SystemProfile.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe" "%BACKUP_DIR%\HKLM_Fortnite_IFEO.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "%BACKUP_DIR%\HKLM_PowerThrottling.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance" "%BACKUP_DIR%\HKLM_Maintenance.reg" /y >nul 2>&1

echo.
echo Applying safe gaming tweaks...

rem Disable Windows background capture/Game DVR.
Reg.exe add "HKCU\System\GameConfigStore" /v "GameDVR_Enabled" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /t REG_DWORD /d "2" /f
Reg.exe add "HKCU\System\GameConfigStore" /v "GameDVR_HonorUserFSEBehaviorMode" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\System\GameConfigStore" /v "GameDVR_DXGIHonorFSEWindowsCompatible" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\System\GameConfigStore" /v "GameDVR_EFSEFeatureFlags" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" /v "AppCaptureEnabled" /t REG_DWORD /d "0" /f
Reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v "AllowGameDVR" /t REG_DWORD /d "0" /f
Reg.exe add "HKLM\SOFTWARE\Microsoft\PolicyManager\default\ApplicationManagement\AllowGameDVR" /v "value" /t REG_DWORD /d "0" /f

rem Keep Game Mode on while Game Bar capture stays off.
Reg.exe add "HKCU\SOFTWARE\Microsoft\GameBar" /v "AllowAutoGameMode" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\GameBar" /v "AutoGameModeEnabled" /t REG_DWORD /d "1" /f

rem Reduce desktop compositor extras while keeping Windows features intact.
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "EnableTransparency" /t REG_DWORD /d "0" /f

rem Reduce notification/sync/background app wakeups during gaming.
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v "GlobalUserDisabled" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "BackgroundAppGlobalToggle" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\SettingSync" /v "SyncPolicy" /t REG_DWORD /d "5" /f
Reg.exe add "HKCU\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotification" /t REG_DWORD /d "1" /f

rem Prevent accessibility hotkeys from interrupting keyboard/mouse input.
Reg.exe add "HKCU\Control Panel\Accessibility\MouseKeys" /v "Flags" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Accessibility\StickyKeys" /v "Flags" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Accessibility\Keyboard Response" /v "Flags" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Accessibility\ToggleKeys" /v "Flags" /t REG_SZ /d "0" /f

rem Leave scheduler priority, service startup, and power-plan behavior under Windows
rem control. Persistent overrides caused frame-time instability on the reference PC.

echo.
echo Done. Reboot before testing Fortnite.
echo Backups were saved in:
echo %BACKUP_DIR%
pause
exit /b 0
