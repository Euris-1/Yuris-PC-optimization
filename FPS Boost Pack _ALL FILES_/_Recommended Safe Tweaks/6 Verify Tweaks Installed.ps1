$checks = @()

function Add-Check {
    param(
        [string]$Name,
        [bool]$Pass,
        [string]$Current,
        [string]$Expected
    )

    $script:checks += [pscustomobject]@{
        Name = $Name
        Pass = $Pass
        Current = $Current
        Expected = $Expected
    }
}

function Get-RegValue {
    param(
        [string]$Path,
        [string]$Name
    )

    try {
        $item = Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop
        return $item.$Name
    } catch {
        return $null
    }
}

function Test-RegValue {
    param(
        [string]$Label,
        [string]$Path,
        [string]$Name,
        $Expected
    )

    $value = Get-RegValue -Path $Path -Name $Name
    Add-Check -Name $Label -Pass ($value -eq $Expected) -Current (($value | Out-String).Trim()) -Expected "$Expected"
}

Test-RegValue "Game DVR disabled" "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0
Test-RegValue "Game DVR FSE behavior set" "HKCU:\System\GameConfigStore" "GameDVR_FSEBehaviorMode" 2
Test-RegValue "Game DVR FSE honor disabled" "HKCU:\System\GameConfigStore" "GameDVR_HonorUserFSEBehaviorMode" 0
Test-RegValue "Game DVR DXGI compatibility set" "HKCU:\System\GameConfigStore" "GameDVR_DXGIHonorFSEWindowsCompatible" 1
Test-RegValue "Game DVR EFSE feature flags off" "HKCU:\System\GameConfigStore" "GameDVR_EFSEFeatureFlags" 0
Test-RegValue "App capture disabled" "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0
Test-RegValue "Game DVR policy disabled" "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 0
Test-RegValue "Game DVR policy manager disabled" "HKLM:\SOFTWARE\Microsoft\PolicyManager\default\ApplicationManagement\AllowGameDVR" "value" 0
Test-RegValue "Game Mode allowed" "HKCU:\SOFTWARE\Microsoft\GameBar" "AllowAutoGameMode" 1
Test-RegValue "Game Mode enabled" "HKCU:\SOFTWARE\Microsoft\GameBar" "AutoGameModeEnabled" 1
Test-RegValue "Transparency disabled" "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "EnableTransparency" 0
Test-RegValue "Background apps disabled" "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1
Test-RegValue "Search background apps disabled" "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" "BackgroundAppGlobalToggle" 0
Test-RegValue "Settings sync reduced" "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SettingSync" "SyncPolicy" 5
Test-RegValue "Toast notifications reduced" "HKCU:\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoToastApplicationNotification" 1
Test-RegValue "Network throttling disabled" "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" 4294967295
Test-RegValue "System responsiveness gaming value" "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness" 0
Test-RegValue "Power throttling off" "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 1
Test-RegValue "Automatic maintenance disabled" "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance" "MaintenanceDisabled" 1
Test-RegValue "Fortnite high CPU priority" "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe\PerfOptions" "CpuPriorityClass" 3
Test-RegValue "Windows pointer acceleration off" "HKCU:\Control Panel\Mouse" "MouseSpeed" "0"
Test-RegValue "Mouse acceleration threshold 1 off" "HKCU:\Control Panel\Mouse" "MouseThreshold1" "0"
Test-RegValue "Mouse acceleration threshold 2 off" "HKCU:\Control Panel\Mouse" "MouseThreshold2" "0"
Test-RegValue "Mouse data queue size" "HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" "MouseDataQueueSize" 100
Test-RegValue "Keyboard data queue size" "HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" "KeyboardDataQueueSize" 100

$enableLua = Get-RegValue "HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\System" "EnableLUA"
Add-Check -Name "Safety: UAC not disabled" -Pass ($enableLua -ne 0) -Current "$enableLua" -Expected "Not 0"

$enableCfg = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "EnableCfg"
Add-Check -Name "Safety: Control Flow Guard not disabled" -Pass ($enableCfg -ne 0) -Current "$enableCfg" -Expected "Not 0"

$featureOverride = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverride"
Add-Check -Name "Safety: CPU mitigation override not forced" -Pass ($featureOverride -ne 3) -Current "$featureOverride" -Expected "Not 3"

$seh = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "KernelSEHOPEnabled"
Add-Check -Name "Safety: Kernel SEHOP not disabled" -Pass ($seh -ne 0) -Current "$seh" -Expected "Not 0"

$splitThreshold = Get-RegValue "HKLM:\SYSTEM\ControlSet001\Control" "SvcHostSplitThresholdInKB"
Add-Check -Name "Safety: svchost split threshold not merged" -Pass ($splitThreshold -ne 0x33554432) -Current "$splitThreshold" -Expected "Not 0x33554432"

$activePlan = ""
try {
    $activePlan = (powercfg /getactivescheme) -join " "
} catch {
    $activePlan = ""
}
Add-Check -Name "High Performance power plan active" -Pass ($activePlan -match "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c|High performance") -Current $activePlan -Expected "High performance"

$bcd = ""
try {
    $bcd = (bcdedit /enum "{current}" 2>$null) -join " "
} catch {
    $bcd = ""
}
Add-Check -Name "Safety: BCD NX not disabled" -Pass ($bcd -notmatch "nx\s+(AlwaysOff|OptOut)") -Current $bcd -Expected "No nx AlwaysOff/OptOut"
Add-Check -Name "Safety: BCD VSM not forced off" -Pass ($bcd -notmatch "vsmlaunchtype\s+Off") -Current $bcd -Expected "No vsmlaunchtype Off"
Add-Check -Name "Safety: BCD hypervisor not forced off" -Pass ($bcd -notmatch "hypervisorlaunchtype\s+Off") -Current $bcd -Expected "No hypervisorlaunchtype Off"

$usbSuspend = ""
try {
    $usbSuspend = (powercfg /query SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226) -join " "
} catch {
    $usbSuspend = ""
}
Add-Check -Name "USB selective suspend disabled" -Pass ($usbSuspend -match "Current AC Power Setting Index:\s+0x00000000") -Current $usbSuspend -Expected "Current AC Power Setting Index: 0x00000000"

$fortniteConfig = Join-Path $env:LOCALAPPDATA "FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini"
if (Test-Path $fortniteConfig) {
    $configText = Get-Content -Raw -LiteralPath $fortniteConfig
    Add-Check -Name "Fortnite config installed" -Pass $true -Current $fortniteConfig -Expected "File exists"
    Add-Check -Name "Fortnite FPS cap 860" -Pass ($configText -match "FrameRateLimit=860\.000000") -Current (($configText | Select-String -Pattern "FrameRateLimit=.*").Matches.Value -join ", ") -Expected "FrameRateLimit=860.000000"
    Add-Check -Name "Fortnite VSync off" -Pass ($configText -match "bUseVSync=False") -Current (($configText | Select-String -Pattern "bUseVSync=.*").Matches.Value -join ", ") -Expected "bUseVSync=False"
    Add-Check -Name "Fortnite low latency on" -Pass ($configText -match "LowInputLatencyModeIsEnabled=True") -Current (($configText | Select-String -Pattern "LowInputLatencyModeIsEnabled=.*").Matches.Value -join ", ") -Expected "LowInputLatencyModeIsEnabled=True"
    Add-Check -Name "Fortnite mouse acceleration off" -Pass ($configText -match "bDisableMouseAcceleration=True") -Current (($configText | Select-String -Pattern "bDisableMouseAcceleration=.*").Matches.Value -join ", ") -Expected "bDisableMouseAcceleration=True"
} else {
    Add-Check -Name "Fortnite config installed" -Pass $false -Current "Missing" -Expected $fortniteConfig
}

$passed = @($checks | Where-Object Pass).Count
$total = @($checks).Count

Write-Host ""
Write-Host "Cold Tweaks verification"
Write-Host "Passed $passed / $total checks"
Write-Host ""

foreach ($check in $checks) {
    if ($check.Pass) {
        Write-Host ("[PASS] {0}" -f $check.Name) -ForegroundColor Green
    } else {
        Write-Host ("[NEEDS ATTENTION] {0}" -f $check.Name) -ForegroundColor Yellow
        Write-Host ("  Current : {0}" -f $check.Current)
        Write-Host ("  Expected: {0}" -f $check.Expected)
    }
}

Write-Host ""
if ($passed -eq $total) {
    Write-Host "Everything looks installed." -ForegroundColor Green
} else {
    Write-Host "Some checks did not match. Re-run the related installer as administrator, then verify again." -ForegroundColor Yellow
}
