$ErrorActionPreference = "Stop"

$logDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logPath = Join-Path $logDir ("discord-only-session-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
$log = New-Object 'System.Collections.Generic.List[string]'

function Stop-ProcessFamily {
    param(
        [string[]]$Names,
        [string]$Reason
    )

    foreach ($name in $Names) {
        $matches = @(Get-Process -Name $name -ErrorAction SilentlyContinue)
        if ($matches.Count -eq 0) {
            continue
        }

        foreach ($process in $matches) {
            $line = "Stopping {0} ({1}) - {2}" -f $process.ProcessName, $process.Id, $Reason
            Write-Host $line
            $script:log.Add($line)
            try {
                Stop-Process -Id $process.Id -Force -ErrorAction Stop
            } catch {
                $err = "Could not stop {0} ({1}): {2}" -f $process.ProcessName, $process.Id, $_.Exception.Message
                Write-Warning $err
                $script:log.Add($err)
            }
        }
    }
}

function Stop-ServiceIfRunning {
    param(
        [string[]]$Names,
        [string]$Reason
    )

    foreach ($name in $Names) {
        $service = Get-Service -Name $name -ErrorAction SilentlyContinue
        if (-not $service -or $service.Status -ne "Running") {
            continue
        }

        $line = "Stopping service {0} - {1}" -f $service.Name, $Reason
        Write-Host $line
        $script:log.Add($line)
        try {
            Stop-Service -Name $service.Name -Force -ErrorAction Stop
        } catch {
            $err = "Could not stop service {0}: {1}" -f $service.Name, $_.Exception.Message
            Write-Warning $err
            $script:log.Add($err)
        }
    }
}

Write-Host ""
Write-Host "Cold Tweaks Discord-only gaming session"
Write-Host ""
Write-Host "This closes heavy non-gaming apps and pauses optional services."
Write-Host "It keeps Discord, core Windows, networking, audio, GPU, security, Epic/Fortnite, and anti-cheat alone."
Write-Host ""
Write-Host "Close/save work first. Browsers, VS Code, Word, terminals, Teams, WhatsApp, and similar apps can be closed."
Write-Host ""

$confirm = Read-Host "Type START to close default non-gaming apps"
if ($confirm -ne "START") {
    Write-Host "Cancelled."
    exit 0
}

$beforeCount = (Get-Process).Count
$log.Add(("Started: {0}" -f (Get-Date)))
$log.Add(("Process count before: {0}" -f $beforeCount))

$defaultClose = @(
    "chrome","msedge","msedgewebview2",
    "Code","WINWORD","ONENOTEM",
    "WhatsApp.Root","ms-teams","Teams",
    "ollama","ollama app",
    "HxOutlook","HxTsr","mscopilot_proxy",
    "GooglePlayGamesServices",
    "bash","git-bash","mintty","OpenConsole","cmd","powershell",
    "ApplicationFrameHost","CrossDeviceResume","CrossDeviceService",
    "LockApp","SystemSettings","TabTip"
)

Stop-ProcessFamily -Names $defaultClose -Reason "default Discord-only gaming cleanup"

Stop-ServiceIfRunning -Names @(
    "WSearch","SysMain","Spooler","DiagTrack","WerSvc","MapsBroker","WMPNetworkSvc",
    "Fax","wuauserv","BITS","DoSvc","UsoSvc","PcaSvc","lfsvc","PhoneSvc",
    "GooglePlayGamesServices-26.5.354.0","ClickToRunSvc"
) -Reason "optional during Fortnite session"

$peripheralAnswer = Read-Host "Also close RGB/peripheral apps like NZXT CAM, Armoury Crate, ASUS Aura, and Razer UI? Type YES only if your DPI/polling profiles are stored onboard"
if ($peripheralAnswer -eq "YES") {
    Stop-ProcessFamily -Names @(
        "NZXT CAM","cam_helper","CC_Engine_x64",
        "ArmouryCrate","ArmouryCrate.UserSessionHelper","ArmourySocketServer","ArmourySwAgent","asus_framework",
        "RazerAppEngine","RzEngineMon"
    ) -Reason "optional peripheral/RGB app cleanup"

    Stop-ServiceIfRunning -Names @(
        "CAMService","ArmouryCrateService","LightingService","ROG Live Service",
        "Razer Game Manager Service 3","Razer Chroma SDK Server","Razer Chroma SDK Service",
        "Razer Chroma Stream Server","Razer Chroma SDK Diagnostic Service"
    ) -Reason "optional peripheral/RGB service cleanup"
}

$afterCount = (Get-Process).Count
$log.Add(("Process count after: {0}" -f $afterCount))
$log.Add(("Reduced by: {0}" -f ($beforeCount - $afterCount)))
$log | Set-Content -LiteralPath $logPath -Encoding UTF8

Write-Host ""
Write-Host ("Process count before: {0}" -f $beforeCount)
Write-Host ("Process count after : {0}" -f $afterCount)
Write-Host ("Reduced by          : {0}" -f ($beforeCount - $afterCount))
Write-Host ""
Write-Host "Log saved to:"
Write-Host $logPath
Write-Host ""
Write-Host "After gaming, run '5 Restore Aggressive Gaming Session.bat' or reboot."

