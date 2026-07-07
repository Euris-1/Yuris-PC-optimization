$ErrorActionPreference = "Continue"

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Run this recovery as administrator."
    exit 1
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $PSScriptRoot ("Backups\SmoothnessRecovery-" + $stamp)
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

function Set-ServiceStartupMode {
    param(
        [string]$Name,
        [string]$Startup
    )

    if ($Startup -eq "AutomaticDelayedStart") {
        & sc.exe config $Name start= delayed-auto | Out-Null
        return
    }

    Set-Service -Name $Name -StartupType $Startup -ErrorAction Stop
}

$serviceDefaults = @(
    @{ Name = "DiagTrack"; Startup = "Automatic"; StartNow = $false },
    @{ Name = "Spooler"; Startup = "Automatic"; StartNow = $true },
    @{ Name = "MapsBroker"; Startup = "AutomaticDelayedStart"; StartNow = $false },
    @{ Name = "TrkWks"; Startup = "Automatic"; StartNow = $true },
    @{ Name = "StiSvc"; Startup = "Manual"; StartNow = $false },
    @{ Name = "WpnService"; Startup = "Automatic"; StartNow = $true },
    @{ Name = "bthserv"; Startup = "Manual"; StartNow = $true },
    @{ Name = "WSearch"; Startup = "AutomaticDelayedStart"; StartNow = $false },
    @{ Name = "SysMain"; Startup = "Automatic"; StartNow = $false },
    @{ Name = "WerSvc"; Startup = "Manual"; StartNow = $false },
    @{ Name = "BITS"; Startup = "Manual"; StartNow = $false },
    @{ Name = "wuauserv"; Startup = "Manual"; StartNow = $false },
    @{ Name = "DoSvc"; Startup = "Manual"; StartNow = $false },
    @{ Name = "WMPNetworkSvc"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Fax"; Startup = "Manual"; StartNow = $false },
    @{ Name = "XblAuthManager"; Startup = "Manual"; StartNow = $false },
    @{ Name = "XblGameSave"; Startup = "Manual"; StartNow = $false },
    @{ Name = "XboxNetApiSvc"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Razer Chroma SDK Diagnostic Service"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Razer Chroma SDK Server"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Razer Chroma SDK Service"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Razer Chroma Stream Server"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Razer Elevation Service"; Startup = "Manual"; StartNow = $false },
    @{ Name = "Razer Game Manager Service 3"; Startup = "Manual"; StartNow = $false }
)

$serviceState = foreach ($entry in $serviceDefaults) {
    $service = Get-Service -Name $entry.Name -ErrorAction SilentlyContinue
    $keyPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$($entry.Name)"
    if ($service -and (Test-Path -LiteralPath $keyPath)) {
        $properties = Get-ItemProperty -LiteralPath $keyPath
        [pscustomobject]@{
            Name = $entry.Name
            Status = [string]$service.Status
            Start = [int]$properties.Start
            DelayedAutoStart = if ($null -ne $properties.DelayedAutoStart) { [int]$properties.DelayedAutoStart } else { $null }
        }
    }
}
$serviceState | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath (Join-Path $backupDir 'services-before.json') -Encoding UTF8

reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" (Join-Path $backupDir 'SystemProfile-before.reg') /y *> $null
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe" (Join-Path $backupDir 'Fortnite-IFEO-before.reg') /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" (Join-Path $backupDir 'PowerThrottling-before.reg') /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" (Join-Path $backupDir 'GraphicsDrivers-before.reg') /y *> $null
powercfg /getactivescheme | Set-Content -LiteralPath (Join-Path $backupDir 'power-plan-before.txt') -Encoding UTF8

Write-Host 'Restoring service startup modes changed by the optimizer...'
foreach ($entry in $serviceDefaults) {
    $service = Get-Service -Name $entry.Name -ErrorAction SilentlyContinue
    if (-not $service) { continue }

    try {
        Set-ServiceStartupMode -Name $entry.Name -Startup $entry.Startup

        if ($entry.StartNow -and (Get-Service -Name $entry.Name).Status -ne 'Running') {
            Start-Service -Name $entry.Name -ErrorAction Stop
        }
        Write-Host ('Restored {0} ({1})' -f $entry.Name, $entry.Startup)
    } catch {
        Write-Warning ('Could not restore {0}: {1}' -f $entry.Name, $_.Exception.Message)
    }
}

Write-Host 'Removing persistent Fortnite High-priority, graphics scheduling, and global scheduler overrides...'
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe\PerfOptions" /v "CpuPriorityClass" /f *> $null
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d 10 /f *> $null
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "SystemResponsiveness" /t REG_DWORD /d 20 /f *> $null
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v "PowerThrottlingOff" /f *> $null
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance" /v "MaintenanceDisabled" /f *> $null
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /f *> $null

Write-Host 'Restoring Balanced power behavior and USB selective suspend...'
powercfg -setactive SCHEME_BALANCED *> $null
powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1 *> $null
powercfg -setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1 *> $null
powercfg -setactive SCHEME_CURRENT *> $null

$sessionStates = @(
    (Join-Path $PSScriptRoot 'Backups\ai-optimizer-session-services.json'),
    (Join-Path $PSScriptRoot 'Backups\aggressive-session-services.json')
)
foreach ($statePath in $sessionStates) {
    if (Test-Path -LiteralPath $statePath) {
        Copy-Item -LiteralPath $statePath -Destination $backupDir -Force
        Remove-Item -LiteralPath $statePath -Force
    }
}

Write-Host ''
$fortniteConfig = Join-Path $env:LOCALAPPDATA 'FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini'
if (Test-Path -LiteralPath $fortniteConfig) {
    Copy-Item -LiteralPath $fortniteConfig -Destination (Join-Path $backupDir 'GameUserSettings-before.ini') -Force
    Write-Host 'Backed up the active Fortnite config. Recovery does not change your Fortnite cap or display settings.'
}

$nextSteps = @(
    'Next clean test after recovery:',
    '1. Reboot Windows before launching Fortnite.',
    '2. Test Fortnite once without running any optimizer or guard script.',
    '3. If freezes remain, reset NVIDIA Control Panel global settings and the Fortnite program profile to defaults.',
    '4. If freezes still remain, test one run with the DisplayLink dock and extra monitors disconnected.',
    '5. Re-run ''6 Verify Tweaks Installed.bat'' to confirm persistent leftovers are gone.'
) -join [Environment]::NewLine
Set-Content -LiteralPath (Join-Path $backupDir 'NEXT-STEPS.txt') -Value $nextSteps -Encoding ASCII

Write-Host 'Smoothness recovery completed. Reboot before testing Fortnite.' -ForegroundColor Green
Write-Host "Recovery backup: $backupDir"
