$ErrorActionPreference = "Continue"

$logDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logPath = Join-Path $logDir ("fortnite-discord-process-guard-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
$log = New-Object 'System.Collections.Generic.List[string]'

$protectedNames = @(
    "Discord","DiscordSystemHelper",
    "EpicGamesLauncher","EpicWebHelper","EpicOnlineServicesUserHelper",
    "FortniteClient-Win64-Shipping","FortniteClient-Win64-Shipping_BE","FortniteClient-Win64-Shipping_EAC",
    "EasyAntiCheat","EasyAntiCheat_EOS","BEService",
    "audiodg","RtkAudUService64",
    "dwm","explorer","sihost","ShellHost",
    "System","Idle","Registry","Secure System","Memory Compression",
    "csrss","smss","wininit","winlogon","services","lsass","LsaIso","fontdrvhost",
    "svchost","WUDFHost","WmiPrvSE","conhost",
    "nvcontainer","NVDisplay.Container","NVIDIA Share",
    "SecurityHealthService","MsMpEng","NisSrv","MpDefenderCoreService",
    "NortonSvc","Norton Antivirus","Norton Firewall","Norton Tools","afwServ","aswEngSrv",
    "powershell"
)

$killNames = @(
    "chrome","msedge","msedgewebview2","MicrosoftEdgeUpdate","identity_helper","browser_broker",
    "Code","CodeHelper","WINWORD","EXCEL","POWERPNT","ONENOTEM","ai","aimgr",
    "WhatsApp","WhatsApp.Root","ms-teams","Teams","msteams",
    "ollama","ollama app",
    "HxOutlook","HxTsr","mscopilot_proxy",
    "GooglePlayGamesServices",
    "steam","steamwebhelper","GameOverlayUI",
    "bash","git-bash","mintty","OpenConsole","cmd",
    "ApplicationFrameHost","CrossDeviceResume","CrossDeviceService",
    "LockApp","SearchHost","SearchIndexer","SystemSettings","TabTip","TextInputHost",
    "StartMenuExperienceHost","ShellExperienceHost",
    "NortonUI","BraveCrashHandler","BraveCrashHandler64","crashpad_handler",
    "NZXT CAM","cam_helper","CC_Engine_x64",
    "ArmouryCrate","ArmouryCrate.UserSessionHelper","ArmourySocketServer","ArmourySwAgent","asus_framework",
    "RazerAppEngine","RzEngineMon",
    "MSI.CentralServer","MSI.TerminalServer"
)

$serviceStopNames = @(
    "WSearch","SysMain","Spooler","DiagTrack","WerSvc","MapsBroker","WMPNetworkSvc",
    "Fax","wuauserv","BITS","DoSvc","UsoSvc","PcaSvc","lfsvc","PhoneSvc",
    "GooglePlayGamesServices-26.5.354.0","ClickToRunSvc","CDPSvc",
    "DusmSvc","TrkWks","SSDPSRV","FDResPub","fdPHost","StiSvc",
    "InstallService","InventorySvc","RetailDemo","WpnService",
    "CAMService","ArmouryCrateService","LightingService","ROG Live Service",
    "Razer Game Manager Service 3","Razer Chroma SDK Server","Razer Chroma SDK Service",
    "Razer Chroma Stream Server","Razer Chroma SDK Diagnostic Service",
    "MSI_Center_Service","MSI_Case_Service"
)

$controllerProtectedServices = @(
    "hidserv","GameInputSvc","bthserv","BthAvctpSvc","BTAGService",
    "XboxGipSvc","XblAuthManager","XblGameSave","XboxNetApiSvc",
    "AudioEndpointBuilder","Audiosrv","DeviceAssociationService","DevicesFlowUserSvc"
)

function Log-Line {
    param([string]$Line)
    $stamp = Get-Date -Format "HH:mm:ss"
    $full = "[$stamp] $Line"
    Write-Host $full
    $script:log.Add($full)
}

function Disable-BrowserBackgroundRespawn {
    try {
        New-Item -Path "HKCU:\Software\Microsoft\Edge" -Force | Out-Null
        New-ItemProperty -Path "HKCU:\Software\Microsoft\Edge" -Name "StartupBoostEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
        New-ItemProperty -Path "HKCU:\Software\Microsoft\Edge" -Name "BackgroundModeEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
    } catch {
    }

    try {
        New-Item -Path "HKCU:\Software\Google\Chrome" -Force | Out-Null
        New-ItemProperty -Path "HKCU:\Software\Google\Chrome" -Name "BackgroundModeEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
    } catch {
    }
}

function Close-GuardedProcesses {
    $closed = 0
    foreach ($name in $killNames) {
        if ($protectedNames -contains $name) {
            continue
        }

        $matches = @(Get-Process -Name $name -ErrorAction SilentlyContinue)
        foreach ($process in $matches) {
            try {
                Stop-Process -Id $process.Id -Force -ErrorAction Stop
                Log-Line ("Closed {0} ({1})" -f $process.ProcessName, $process.Id)
                $closed++
            } catch {
                Log-Line ("Could not close {0} ({1}): {2}" -f $process.ProcessName, $process.Id, $_.Exception.Message)
            }
        }
    }
    return $closed
}

function Stop-OptionalServices {
    $stopped = 0
    foreach ($name in $serviceStopNames) {
        if ($controllerProtectedServices -contains $name) {
            continue
        }

        $service = Get-Service -Name $name -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Running") {
            try {
                Stop-Service -Name $name -Force -ErrorAction Stop
                Log-Line ("Stopped service {0}" -f $name)
                $stopped++
            } catch {
                Log-Line ("Could not stop service {0}: {1}" -f $name, $_.Exception.Message)
            }
        }
    }
    return $stopped
}

Write-Host ""
Write-Host "Cold Tweaks Fortnite + Discord Process Guard"
Write-Host ""
Write-Host "Controller-safe mode:"
Write-Host "- Keeps HID, GameInput, Bluetooth, Xbox controller, audio, network, GPU, security, Epic/Fortnite, anti-cheat, and Discord protected."
Write-Host "- Continuously re-closes non-essential apps if they respawn."
Write-Host ""
Write-Host "This is intentionally aggressive. Save work first."
Write-Host "Leave this window open while gaming. Press CTRL+C or close this window after gaming."
Write-Host ""

$confirm = Read-Host "Type GUARD to start"
if ($confirm -ne "GUARD") {
    Write-Host "Cancelled."
    exit 0
}

Disable-BrowserBackgroundRespawn

$startProcesses = (Get-Process).Count
$startServices = @(Get-Service | Where-Object Status -eq Running).Count
Log-Line ("Started process guard")
Log-Line ("Initial process count: {0}" -f $startProcesses)
Log-Line ("Initial running services: {0}" -f $startServices)

$cycle = 0
while ($true) {
    $cycle++
    $closed = Close-GuardedProcesses

    if ($cycle -eq 1 -or ($cycle % 6) -eq 0) {
        $stopped = Stop-OptionalServices
    } else {
        $stopped = 0
    }

    $processCount = (Get-Process).Count
    $serviceCount = @(Get-Service | Where-Object Status -eq Running).Count
    Log-Line ("Cycle {0}: closed {1}, stopped services {2}, processes {3}, services {4}" -f $cycle, $closed, $stopped, $processCount, $serviceCount)

    $log | Set-Content -LiteralPath $logPath -Encoding UTF8
    Start-Sleep -Seconds 5
}

