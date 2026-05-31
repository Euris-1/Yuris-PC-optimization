$ErrorActionPreference = "Continue"

$logDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logPath = Join-Path $logDir ("ai-gaming-optimizer-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
$log = New-Object 'System.Collections.Generic.List[string]'

$protectedProcessNames = @(
    "Discord","DiscordSystemHelper",
    "ExitLag","ExitLagService","ExitLagHelper","ExitLagSvc",
    "DS4Windows","DualSenseX","reWASD","XOutput","JoyToKey",
    "EpicGamesLauncher","EpicWebHelper","EpicOnlineServicesUserHelper",
    "FortniteClient-Win64-Shipping","FortniteClient-Win64-Shipping_BE","FortniteClient-Win64-Shipping_EAC",
    "EasyAntiCheat","EasyAntiCheat_EOS","BEService",
    "audiodg","RtkAudUService64","MidiSrv",
    "dwm","explorer","sihost","ShellHost",
    "System","Idle","Registry","Secure System","Memory Compression",
    "csrss","smss","wininit","winlogon","services","lsass","LsaIso","fontdrvhost",
    "svchost","WUDFHost","WmiPrvSE","conhost","cmd","OpenConsole","taskhostw",
    "nvcontainer","NVDisplay.Container","NVIDIA Share",
    "SecurityHealthService","MsMpEng","NisSrv","MpDefenderCoreService",
    "NortonSvc","Norton Antivirus","Norton Firewall","Norton Tools","afwServ","aswEngSrv",
    "powershell","WindowsTerminal"
)

$controllerProtectedServices = @(
    "hidserv","GameInputSvc","bthserv","BthAvctpSvc","BTAGService",
    "XboxGipSvc","XblAuthManager","XblGameSave","XboxNetApiSvc",
    "AudioEndpointBuilder","Audiosrv","DeviceAssociationService","DevicesFlowUserSvc",
    "Dhcp","Dnscache","NlaSvc","netprofm","nsi","Wcmsvc","WlanSvc","BFE","mpssvc",
    "ExitLagService","ExitLagSvc",
    "NvContainerLocalSystem","NVDisplay.ContainerLocalSystem"
)

$knownNonEssentialProcesses = @(
    "chrome","msedge","msedgewebview2","MicrosoftEdgeUpdate","identity_helper","browser_broker",
    "Code","CodeHelper","WINWORD","EXCEL","POWERPNT","ONENOTEM","ai","aimgr",
    "WhatsApp","WhatsApp.Root","ms-teams","Teams","msteams",
    "ollama","ollama app",
    "HxOutlook","HxTsr","mscopilot_proxy","OneDrive","WidgetBoard","Widgets",
    "PhoneExperienceHost","YourPhone","Microsoft.Notes","Notepad",
    "GooglePlayGamesServices",
    "steam","steamwebhelper","GameOverlayUI",
    "bash","git-bash","mintty",
    "ApplicationFrameHost","CrossDeviceResume","CrossDeviceService",
    "LockApp","SearchHost","SearchIndexer","SystemSettings","TabTip","TextInputHost",
    "StartMenuExperienceHost","ShellExperienceHost",
    "NortonUI","BraveCrashHandler","BraveCrashHandler64","crashpad_handler",
    "NZXT CAM","cam_helper","CC_Engine_x64",
    "ArmouryCrate","ArmouryCrate.UserSessionHelper","ArmourySocketServer","ArmourySwAgent","asus_framework",
    "RazerAppEngine","RzEngineMon",
    "MSI.CentralServer","MSI.TerminalServer"
)

$knownOptionalServices = @(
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

$optionalServicePatterns = @(
    "CDPUserSvc_*",
    "OneSyncSvc_*",
    "PimIndexMaintenanceSvc_*",
    "PrintWorkflowUserSvc_*",
    "UnistoreSvc_*",
    "UserDataSvc_*",
    "WpnUserService_*"
)

function Log-Line {
    param([string]$Line)
    $stamp = Get-Date -Format "HH:mm:ss"
    $full = "[$stamp] $Line"
    Write-Host $full
    $script:log.Add($full)
}

function Log-FileOnly {
    param([string]$Line)
    $stamp = Get-Date -Format "HH:mm:ss"
    $script:log.Add("[$stamp] $Line")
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

function Test-RiskyAimPackState {
    $warnings = New-Object 'System.Collections.Generic.List[string]'

    $enableLua = Get-RegValue "HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\System" "EnableLUA"
    if ($enableLua -eq 0) {
        $warnings.Add("UAC appears disabled from EnableLUA=0. This is risky and is not part of Cold Tweaks.")
    }

    $seh = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "KernelSEHOPEnabled"
    if ($seh -eq 0) {
        $warnings.Add("Kernel SEHOP appears disabled. This is a risky aim-pack style security change.")
    }

    $chain = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "DisableExceptionChainValidation"
    if ($chain -eq 1) {
        $warnings.Add("Exception chain validation appears disabled. This does not improve aim and weakens exploit protection.")
    }

    $featureOverride = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverride"
    if ($featureOverride -eq 3) {
        $warnings.Add("CPU/security mitigation override is set to 3. This is not a safe tuning default.")
    }

    try {
        $bcd = (& bcdedit /enum "{current}" 2>$null) -join "`n"
        if ($bcd -match "nx\s+OptOut") {
            $warnings.Add("BCD NX is set to OptOut. Cold Tweaks does not recommend this.")
        }
        if ($bcd -match "hypervisorlaunchtype\s+Off") {
            $warnings.Add("Hypervisor launch is forced off. This can break Windows security/virtualization features.")
        }
        if ($bcd -match "vsmlaunchtype\s+Off") {
            $warnings.Add("VSM launch is forced off. This can weaken Windows security features.")
        }
    } catch {
    }

    foreach ($warning in $warnings) {
        Log-Line ("WARNING: {0}" -f $warning)
    }
}

function Set-OptionalUserDword {
    param(
        [string]$Path,
        [string]$Name,
        [int]$Value
    )

    try {
        if (!(Test-Path -LiteralPath $Path)) {
            New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
        }
        New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType DWord -Force -ErrorAction Stop | Out-Null
    } catch {
        Log-FileOnly ("Skipped optional user registry setting {0}\{1}: {2}" -f $Path, $Name, $_.Exception.Message)
    }
}

function Disable-RespawnSources {
    Set-OptionalUserDword "HKCU:\Software\Microsoft\Edge" "StartupBoostEnabled" 0
    Set-OptionalUserDword "HKCU:\Software\Microsoft\Edge" "BackgroundModeEnabled" 0
    Set-OptionalUserDword "HKCU:\Software\Google\Chrome" "BackgroundModeEnabled" 0
}

function Set-GamingPriorities {
    $targets = @(
        @{ Name = "FortniteClient-Win64-Shipping"; Priority = "High" },
        @{ Name = "EpicGamesLauncher"; Priority = "AboveNormal" },
        @{ Name = "Discord"; Priority = "AboveNormal" },
        @{ Name = "DS4Windows"; Priority = "AboveNormal" },
        @{ Name = "DualSenseX"; Priority = "AboveNormal" },
        @{ Name = "reWASD"; Priority = "AboveNormal" }
    )

    foreach ($target in $targets) {
        $matches = Get-Process -Name $target.Name -ErrorAction SilentlyContinue
        foreach ($process in $matches) {
            try {
                if ($process.PriorityClass -ne $target.Priority) {
                    $process.PriorityClass = $target.Priority
                    Log-Line ("Set {0} ({1}) priority to {2}" -f $process.ProcessName, $process.Id, $target.Priority)
                }
            } catch {
            }
        }
    }
}

function Get-ProcessScore {
    param($Process)

    if ($protectedProcessNames -contains $Process.ProcessName) {
        return -100
    }

    $score = 0
    if ($knownNonEssentialProcesses -contains $Process.ProcessName) {
        $score += 100
    }

    $workingSetMb = [math]::Round($Process.WorkingSet64 / 1MB, 0)
    if ($workingSetMb -ge 1000) { $score += 35 }
    elseif ($workingSetMb -ge 400) { $score += 22 }
    elseif ($workingSetMb -ge 150) { $score += 12 }

    try {
        if ($Process.Path -match "\\WindowsApps\\|\\Microsoft Office\\|\\Google\\Chrome\\|\\Microsoft\\Edge\\|\\Steam\\|\\Razer\\|\\ASUS\\|\\NZXT|\\Teams\\|\\WhatsApp") {
            $score += 18
        }
    } catch {
    }

    return $score
}

function Close-ScoredProcesses {
    $closed = 0
    $candidates = Get-Process | ForEach-Object {
        [pscustomobject]@{
            Process = $_
            Score = Get-ProcessScore $_
        }
    } | Where-Object { $_.Score -ge 45 } | Sort-Object Score -Descending

    foreach ($candidate in $candidates) {
        $process = $candidate.Process
        try {
            Stop-Process -Id $process.Id -Force -ErrorAction Stop
            Log-Line ("Closed {0} ({1}) score {2}" -f $process.ProcessName, $process.Id, $candidate.Score)
            $closed++
        } catch {
            Log-FileOnly ("Could not close {0} ({1}): {2}" -f $process.ProcessName, $process.Id, $_.Exception.Message)
        }
    }

    return $closed
}

function Stop-OptionalServices {
    $stopped = 0
    $serviceNames = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($name in $knownOptionalServices) {
        [void]$serviceNames.Add($name)
    }

    foreach ($pattern in $optionalServicePatterns) {
        Get-Service -Name $pattern -ErrorAction SilentlyContinue | ForEach-Object {
            [void]$serviceNames.Add($_.Name)
        }
    }

    foreach ($name in $serviceNames) {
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
                Log-FileOnly ("Could not stop service {0}: {1}" -f $name, $_.Exception.Message)
            }
        }
    }
    return $stopped
}

Write-Host ""
Write-Host "Cold Tweaks AI Gaming Optimizer"
Write-Host ""
Write-Host "This is a local watchdog agent for Fortnite + Discord + controller."
Write-Host "It continuously scores running processes and closes non-essential apps that respawn."
Write-Host ""
Write-Host "Protected: Fortnite/Epic, Discord, ExitLag, controller services, HID/GameInput/Bluetooth/Xbox, audio, networking, GPU, security, anti-cheat, and core Windows."
Write-Host "Targeted: browsers, Steam helpers, VS Code, Office, Teams, WhatsApp, local AI apps, shell extras, search surfaces, RGB suites, update/indexing services, and per-user sync/notification services."
Write-Host "Safety check: warns if older aim-pack scripts changed UAC, exploit mitigations, or BCD security settings."
Write-Host ""
Write-Host "Save work first. Leave this window open while gaming. Close it or press CTRL+C after gaming."
Write-Host ""

$confirm = Read-Host "Type AI to start the optimizer"
if ($confirm -ne "AI") {
    Write-Host "Cancelled."
    exit 0
}

Disable-RespawnSources

$startProcesses = (Get-Process).Count
$startServices = @(Get-Service | Where-Object Status -eq Running).Count
Log-Line ("AI optimizer started")
Log-Line ("Initial process count: {0}" -f $startProcesses)
Log-Line ("Initial running services: {0}" -f $startServices)
Test-RiskyAimPackState

$cycle = 0
while ($true) {
    $cycle++
    Set-GamingPriorities
    $closed = Close-ScoredProcesses
    $stopped = if ($cycle -eq 1 -or ($cycle % 6) -eq 0) { Stop-OptionalServices } else { 0 }

    $processCount = (Get-Process).Count
    $serviceCount = @(Get-Service | Where-Object Status -eq Running).Count
    Log-Line ("Cycle {0}: closed {1}, stopped services {2}, processes {3}, services {4}" -f $cycle, $closed, $stopped, $processCount, $serviceCount)

    $log | Set-Content -LiteralPath $logPath -Encoding UTF8
    Start-Sleep -Seconds 5
}
