$ErrorActionPreference = "Continue"

$reportDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$reportPath = Join-Path $reportDir ("freeze-diagnosis-" + $stamp + ".txt")
$lines = New-Object 'System.Collections.Generic.List[string]'

function Add-Line {
    param([string]$Text = "")
    $script:lines.Add($Text)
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

function Add-Check {
    param(
        [string]$Name,
        [bool]$Match,
        [string]$Current,
        [string]$Why
    )

    $state = if ($Match) { "MATCH" } else { "OK" }
    Add-Line ("[{0}] {1}" -f $state, $Name)
    Add-Line ("  Current: {0}" -f $Current)
    Add-Line ("  Why: {0}" -f $Why)
    Add-Line
}

Add-Line "Cold Tweaks Freeze Diagnosis"
Add-Line ("Created: {0}" -f (Get-Date))
Add-Line
Add-Line "Purpose:"
Add-Line "Compare this PC against the known freeze pattern previously fixed on the reference system."
Add-Line

$isAdmin = $false
try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
} catch {
    $isAdmin = $false
}

Add-Line ("Administrator: {0}" -f $isAdmin)
Add-Line

Add-Line "Known freeze-pattern checks"
Add-Line "---------------------------"

$hwSchMode = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode"
Add-Check "Graphics scheduling forced off" ($hwSchMode -eq 1) "$hwSchMode" "The reference freeze case had HwSchMode=1 stuck on the PC."

$priorityClass = Get-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe\PerfOptions" "CpuPriorityClass"
Add-Check "Fortnite priority forced to High" ($priorityClass -eq 3) "$priorityClass" "Forced High priority can starve audio, input, networking, and streaming threads."

$networkThrottling = Get-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex"
Add-Check "NetworkThrottlingIndex forced to gaming-myth value" ($networkThrottling -eq 4294967295) "$networkThrottling" "This broad scheduler override was part of the older unstable tweak state."

$systemResponsiveness = Get-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness"
Add-Check "SystemResponsiveness forced to 0" ($systemResponsiveness -eq 0) "$systemResponsiveness" "Another broad scheduler override commonly found in bad tweak packs."

$powerThrottlingOff = Get-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff"
Add-Check "PowerThrottlingOff forced on" ($powerThrottlingOff -eq 1) "$powerThrottlingOff" "This global power override can be left behind by tweak packs."

$maintenanceDisabled = Get-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance" "MaintenanceDisabled"
Add-Check "Automatic maintenance disabled globally" ($maintenanceDisabled -eq 1) "$maintenanceDisabled" "This was another persistent leftover from older packs."

$serviceChecks = @(
    "WSearch",
    "SysMain",
    "DiagTrack",
    "Spooler",
    "MapsBroker",
    "TrkWks",
    "WpnService",
    "bthserv",
    "Razer Chroma SDK Diagnostic Service",
    "Razer Chroma SDK Server",
    "Razer Chroma SDK Service",
    "Razer Chroma Stream Server",
    "Razer Elevation Service",
    "Razer Game Manager Service 3"
)

foreach ($name in $serviceChecks) {
    $service = Get-Service -Name $name -ErrorAction SilentlyContinue
    if (-not $service) { continue }
    $start = Get-RegValue ("HKLM:\SYSTEM\CurrentControlSet\Services\" + $name) "Start"
    Add-Check ("Service disabled: " + $name) ($start -eq 4) ("Start=" + $start + ", Status=" + $service.Status) "Persistent disabled services were a major cause of the earlier freezing case."
}

Add-Line "Fortnite config checks"
Add-Line "----------------------"

$fortniteConfig = Join-Path $env:LOCALAPPDATA "FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini"
if (Test-Path -LiteralPath $fortniteConfig) {
    $configText = Get-Content -Raw -LiteralPath $fortniteConfig
    $frameRateMatch = [regex]::Match($configText, "(?m)^FrameRateLimit=([0-9.]+)")
    $frameRateLine = if ($frameRateMatch.Success) { $frameRateMatch.Value } else { "Missing" }
    $mouseAccel = (($configText | Select-String -Pattern "bDisableMouseAcceleration=.*").Matches.Value -join ", ")
    $viewDistance = (($configText | Select-String -Pattern "sg.ViewDistanceQuality=.*").Matches.Value -join ", ")
    $resQuality = (($configText | Select-String -Pattern "sg.ResolutionQuality=.*").Matches.Value -join ", ")
    $featureLevel = (($configText | Select-String -Pattern "PreferredFeatureLevel=.*").Matches.Value -join ", ")

    Add-Line ("Config file: {0}" -f $fortniteConfig)
    Add-Line ("  {0}" -f $frameRateLine)
    Add-Line ("  {0}" -f $mouseAccel)
    Add-Line ("  {0}" -f $viewDistance)
    Add-Line ("  {0}" -f $resQuality)
    Add-Line ("  {0}" -f $featureLevel)
    Add-Line
} else {
    Add-Line "Config file missing."
    Add-Line
}

Add-Line "Latest Fortnite log analysis"
Add-Line "----------------------------"

$logPath = Join-Path $env:LOCALAPPDATA "FortniteGame\Saved\Logs\FortniteGame.log"
if (Test-Path -LiteralPath $logPath) {
    $logItem = Get-Item -LiteralPath $logPath
    Add-Line ("Log path: {0}" -f $logPath)
    Add-Line ("Last write time: {0}" -f $logItem.LastWriteTime)
    Add-Line ("Size MB: {0}" -f [math]::Round($logItem.Length / 1MB, 2))
    Add-Line

    $hitchLines = Select-String -Path $logPath -Pattern "HITCHHUNTER: Hitch in .* of ([0-9.]+) ms"
    $durations = foreach ($hit in $hitchLines) {
        if ($hit.Line -match "of ([0-9.]+) ms") {
            [double]$matches[1]
        }
    }
    $over100 = @($durations | Where-Object { $_ -gt 100 }).Count
    $over200 = @($durations | Where-Object { $_ -gt 200 }).Count
    $over500 = @($durations | Where-Object { $_ -gt 500 }).Count
    $maxHitch = if ($durations.Count -gt 0) { ($durations | Measure-Object -Maximum).Maximum } else { 0 }

    Add-Line ("Total hitches: {0}" -f $durations.Count)
    Add-Line ("Hitches >100 ms: {0}" -f $over100)
    Add-Line ("Hitches >200 ms: {0}" -f $over200)
    Add-Line ("Hitches >500 ms: {0}" -f $over500)
    Add-Line ("Max hitch ms: {0}" -f $maxHitch)
    Add-Line

    $exitHitch = Select-String -Path $logPath -Pattern "Before: Viewport=.*Fullscreen=1|After: Viewport=.*Fullscreen=0|Preparing to exit" | Select-Object -Last 6
    if ($exitHitch) {
        Add-Line "Exit/focus transition indicators:"
        foreach ($entry in $exitHitch) {
            Add-Line ("  " + $entry.Line)
        }
        Add-Line
    }

    $asyncLoadErrors = (Select-String -Path $logPath -Pattern "AsyncLoadNotInstalled").Count
    $flushAsync = (Select-String -Path $logPath -Pattern "FlushAsyncLoading").Count
    Add-Line ("AsyncLoadNotInstalled count: {0}" -f $asyncLoadErrors)
    Add-Line ("FlushAsyncLoading count: {0}" -f $flushAsync)
    Add-Line

    $recentHeavy = Select-String -Path $logPath -Pattern "HITCHHUNTER: Hitch in .* of ([0-9.]+) ms" |
        Where-Object { $_.Line -match "of ([0-9.]+) ms" -and [double]$matches[1] -gt 200 } |
        Select-Object -Last 12
    if ($recentHeavy) {
        Add-Line "Recent heavy hitches (>200 ms):"
        foreach ($entry in $recentHeavy) {
            Add-Line ("  " + $entry.Line)
        }
        Add-Line
    }
} else {
    Add-Line "Latest Fortnite log not found."
    Add-Line
}

Add-Line "How to compare against the reference fixed PC"
Add-Line "---------------------------------------------"
Add-Line "A strong match to the old freeze issue usually means one or more of these are true:"
Add-Line "  - HwSchMode = 1"
Add-Line "  - Fortnite CpuPriorityClass = 3"
Add-Line "  - Services above are Start=4 Disabled"
Add-Line "  - Multiple heavy hitches happen during actual play, not only during startup or exit"
Add-Line "  - The log shows repeated huge hitches while still in fullscreen gameplay"
Add-Line
Add-Line "If this script shows those matches, use:"
Add-Line "  1. 20 Emergency Smoothness Recovery.bat"
Add-Line "  2. Reboot"
Add-Line "  3. Test Fortnite once without any optimizer/guard script"
Add-Line "  4. Run 6 Verify Tweaks Installed.bat"
Add-Line "  5. If needed, run 15 Danger Scan.bat"
Add-Line

$lines | Set-Content -LiteralPath $reportPath -Encoding UTF8

Write-Host ""
Write-Host "Cold Tweaks freeze diagnosis"
Write-Host "Report saved to:"
Write-Host $reportPath
Write-Host ""
Write-Host "Suggested run order for a freeze case:"
Write-Host "1. 21 Diagnose Freeze Session.bat"
Write-Host "2. 20 Emergency Smoothness Recovery.bat"
Write-Host "3. Reboot"
Write-Host "4. 6 Verify Tweaks Installed.bat"
Write-Host "5. Test Fortnite with no optimizer"
