$ErrorActionPreference = "Continue"

$logDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logPath = Join-Path $logDir ("extreme-discord-fortnite-cleanup-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
$log = New-Object 'System.Collections.Generic.List[string]'

function Log-Line {
    param([string]$Line)
    Write-Host $Line
    $script:log.Add($Line)
}

function Stop-ProcessFamily {
    param(
        [string[]]$Names,
        [string]$Reason
    )

    foreach ($name in $Names) {
        $matches = @(Get-Process -Name $name -ErrorAction SilentlyContinue)
        foreach ($process in $matches) {
            try {
                Log-Line ("Stopping process {0} ({1}) - {2}" -f $process.ProcessName, $process.Id, $Reason)
                Stop-Process -Id $process.Id -Force -ErrorAction Stop
            } catch {
                Log-Line ("Could not stop process {0} ({1}): {2}" -f $process.ProcessName, $process.Id, $_.Exception.Message)
            }
        }
    }
}

function Stop-ServiceFamily {
    param(
        [string[]]$Names,
        [string]$Reason
    )

    foreach ($name in $Names) {
        $service = Get-Service -Name $name -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Running") {
            try {
                Log-Line ("Stopping service {0} - {1}" -f $service.Name, $Reason)
                Stop-Service -Name $service.Name -Force -ErrorAction Stop
            } catch {
                Log-Line ("Could not stop service {0}: {1}" -f $service.Name, $_.Exception.Message)
            }
        }
    }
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

Write-Host ""
Write-Host "Cold Tweaks EXTREME Discord + Fortnite cleanup"
Write-Host ""
Write-Host "This is much more aggressive than Discord-only cleanup."
Write-Host "It closes browsers, VS Code, Steam, Office, Teams, WhatsApp, Copilot, terminals, game launchers not needed for Fortnite, and optional background services."
Write-Host ""
Write-Host "It keeps Discord, Fortnite/Epic, anti-cheat, audio, networking, GPU, security, and core Windows processes alone."
Write-Host ""
Write-Host "Save all work first. VS Code and browsers will be closed."
Write-Host ""

$confirm = Read-Host "Type EXTREME to continue"
if ($confirm -ne "EXTREME") {
    Write-Host "Cancelled."
    exit 0
}

$beforeProcessCount = (Get-Process).Count
$beforeServiceCount = @(Get-Service | Where-Object Status -eq Running).Count
$log.Add(("Started: {0}" -f (Get-Date)))
$log.Add(("Process count before: {0}" -f $beforeProcessCount))
$log.Add(("Running services before: {0}" -f $beforeServiceCount))

Disable-BrowserBackgroundRespawn

$processesToClose = @(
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
    "NortonUI","BraveCrashHandler","BraveCrashHandler64","crashpad_handler"
)

$servicesToStop = @(
    "WSearch","SysMain","Spooler","DiagTrack","WerSvc","MapsBroker","WMPNetworkSvc",
    "Fax","wuauserv","BITS","DoSvc","UsoSvc","PcaSvc","lfsvc","PhoneSvc",
    "GooglePlayGamesServices-26.5.354.0","ClickToRunSvc","CDPSvc",
    "DusmSvc","TrkWks","SSDPSRV","FDResPub","fdPHost","StiSvc",
    "InstallService","InventorySvc","RetailDemo","WpnService"
)

for ($pass = 1; $pass -le 3; $pass++) {
    Log-Line ("Cleanup pass {0}" -f $pass)
    Stop-ProcessFamily -Names $processesToClose -Reason "extreme Discord + Fortnite cleanup"
    Stop-ServiceFamily -Names $servicesToStop -Reason "optional during Fortnite session"
    Start-Sleep -Milliseconds 900
}

$peripheralAnswer = Read-Host "Also close Razer/ASUS/NZXT/MSI RGB and hardware apps? Type YES only if your mouse DPI/polling profiles are stored onboard"
if ($peripheralAnswer -eq "YES") {
    $peripheralProcesses = @(
        "NZXT CAM","cam_helper","CC_Engine_x64",
        "ArmouryCrate","ArmouryCrate.UserSessionHelper","ArmourySocketServer","ArmourySwAgent","asus_framework",
        "RazerAppEngine","RzEngineMon",
        "MSI.CentralServer","MSI.TerminalServer","MSI_Case_Service","LightingService"
    )

    $peripheralServices = @(
        "CAMService","ArmouryCrateService","LightingService","ROG Live Service",
        "Razer Game Manager Service 3","Razer Chroma SDK Server","Razer Chroma SDK Service",
        "Razer Chroma Stream Server","Razer Chroma SDK Diagnostic Service",
        "MSI_Center_Service","MSI_Case_Service"
    )

    for ($pass = 1; $pass -le 2; $pass++) {
        Log-Line ("Peripheral cleanup pass {0}" -f $pass)
        Stop-ProcessFamily -Names $peripheralProcesses -Reason "optional RGB/peripheral cleanup"
        Stop-ServiceFamily -Names $peripheralServices -Reason "optional RGB/peripheral cleanup"
        Start-Sleep -Milliseconds 900
    }
}

$afterProcessCount = (Get-Process).Count
$afterServiceCount = @(Get-Service | Where-Object Status -eq Running).Count

$log.Add(("Process count after: {0}" -f $afterProcessCount))
$log.Add(("Running services after: {0}" -f $afterServiceCount))
$log.Add(("Processes reduced by: {0}" -f ($beforeProcessCount - $afterProcessCount)))
$log.Add(("Services reduced by: {0}" -f ($beforeServiceCount - $afterServiceCount)))
$log | Set-Content -LiteralPath $logPath -Encoding UTF8

Write-Host ""
Write-Host ("Process count before : {0}" -f $beforeProcessCount)
Write-Host ("Process count after  : {0}" -f $afterProcessCount)
Write-Host ("Reduced by           : {0}" -f ($beforeProcessCount - $afterProcessCount))
Write-Host ""
Write-Host ("Running services before: {0}" -f $beforeServiceCount)
Write-Host ("Running services after : {0}" -f $afterServiceCount)
Write-Host ("Reduced by             : {0}" -f ($beforeServiceCount - $afterServiceCount))
Write-Host ""
Write-Host "Log saved to:"
Write-Host $logPath
Write-Host ""
Write-Host "Run Audit Processes again to see the remaining top families."
Write-Host "Run Restore Aggressive Gaming Session or reboot after gaming."

