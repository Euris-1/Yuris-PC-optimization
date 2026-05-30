$ErrorActionPreference = "Stop"

$stateDir = Join-Path $PSScriptRoot "Backups"
$statePath = Join-Path $stateDir "aggressive-session-services.json"
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null

$servicePlan = @(
    @{
        Name = "WSearch"
        Reason = "Windows Search indexing can cause disk and CPU activity."
        Caveat = "Start menu/file search indexing pauses."
    },
    @{
        Name = "SysMain"
        Reason = "SysMain can prefetch and analyze usage in the background."
        Caveat = "Apps may launch a little slower after stopping it."
    },
    @{
        Name = "Spooler"
        Reason = "Print Spooler is not needed during Fortnite."
        Caveat = "Printing will not work until restored."
    },
    @{
        Name = "DiagTrack"
        Reason = "Connected User Experiences and Telemetry is not needed while gaming."
        Caveat = "Diagnostics upload pauses."
    },
    @{
        Name = "WerSvc"
        Reason = "Windows Error Reporting can wake after app errors."
        Caveat = "Crash report collection pauses."
    },
    @{
        Name = "MapsBroker"
        Reason = "Downloaded Maps Manager is not needed for Fortnite."
        Caveat = "Offline maps pause."
    },
    @{
        Name = "WMPNetworkSvc"
        Reason = "Windows Media Player sharing is not needed for Fortnite."
        Caveat = "Media library sharing pauses."
    },
    @{
        Name = "Fax"
        Reason = "Fax service is not needed while gaming."
        Caveat = "Fax features pause."
    },
    @{
        Name = "wuauserv"
        Reason = "Windows Update can download/install in the background."
        Caveat = "Windows Update pauses until restored or restarted by Windows."
    },
    @{
        Name = "BITS"
        Reason = "Background Intelligent Transfer Service can move update/app data."
        Caveat = "Some background downloads pause."
    },
    @{
        Name = "DoSvc"
        Reason = "Delivery Optimization can download/share update content."
        Caveat = "Store and update delivery optimization pauses."
    }
)

$optionalDeviceServices = @(
    @{
        Name = "bthserv"
        Reason = "Bluetooth Support can be stopped if you use wired peripherals."
        Caveat = "Bluetooth devices may disconnect."
    },
    @{
        Name = "XblAuthManager"
        Reason = "Xbox Live auth is not needed unless using Xbox app/game features."
        Caveat = "Xbox app sign-in features pause."
    },
    @{
        Name = "XblGameSave"
        Reason = "Xbox game save sync is not needed for Fortnite."
        Caveat = "Xbox game save sync pauses."
    },
    @{
        Name = "XboxNetApiSvc"
        Reason = "Xbox networking is not needed for normal Fortnite."
        Caveat = "Xbox party/networking features pause."
    }
)

Write-Host ""
Write-Host "Cold Tweaks aggressive gaming session"
Write-Host "This stops optional services for this session only. It does not disable services permanently."
Write-Host ""
Write-Host "Device-sensitive optional services:"
Write-Host "- Bluetooth Support: skip if your mouse, keyboard, headset, or controller uses Bluetooth."
Write-Host "- Xbox services: skip if you use Xbox app parties or Xbox-specific controller features."
Write-Host ""

$includeDeviceServices = Read-Host "Stop Bluetooth/Xbox optional services too? Type YES to include them"
if ($includeDeviceServices -eq "YES") {
    $servicePlan += $optionalDeviceServices
}

$existingState = @()
if (Test-Path $statePath) {
    try {
        $existingState = Get-Content -Raw -LiteralPath $statePath | ConvertFrom-Json
    } catch {
        $existingState = @()
    }
}

$state = @()
if ($existingState) {
    $state += @($existingState)
}

foreach ($item in $servicePlan) {
    $service = Get-Service -Name $item.Name -ErrorAction SilentlyContinue
    if (-not $service) {
        Write-Host ("Skip {0}: not found on this PC." -f $item.Name)
        continue
    }

    $alreadyTracked = $state | Where-Object { $_.Name -eq $service.Name } | Select-Object -First 1
    if (-not $alreadyTracked) {
        $state += [pscustomobject]@{
            Name = $service.Name
            DisplayName = $service.DisplayName
            WasRunning = ($service.Status -eq "Running")
            StartType = (Get-CimInstance Win32_Service -Filter "Name='$($service.Name)'" -ErrorAction SilentlyContinue).StartMode
            Reason = $item.Reason
            Caveat = $item.Caveat
        }
    }

    if ($service.Status -eq "Running") {
        Write-Host ("Stopping {0} - {1}" -f $service.Name, $item.Reason)
        try {
            Stop-Service -Name $service.Name -Force -ErrorAction Stop
        } catch {
            Write-Warning ("Could not stop {0}: {1}" -f $service.Name, $_.Exception.Message)
        }
    } else {
        Write-Host ("Already stopped {0}." -f $service.Name)
    }
}

$state | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $statePath -Encoding UTF8

Write-Host ""
Write-Host "Aggressive gaming session applied."
Write-Host "State saved to:"
Write-Host $statePath
Write-Host ""
Write-Host "Run '5 Restore Aggressive Gaming Session.bat' after gaming."
