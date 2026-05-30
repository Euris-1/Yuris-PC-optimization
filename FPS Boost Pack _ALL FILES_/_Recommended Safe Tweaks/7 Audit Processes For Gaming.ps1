$ErrorActionPreference = "Stop"

$reportDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
$reportPath = Join-Path $reportDir ("process-audit-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")

$processes = Get-Process | Sort-Object ProcessName
$groups = $processes | Group-Object ProcessName | Sort-Object Count -Descending
$runningServices = Get-Service | Where-Object Status -eq Running | Sort-Object Name

$closeCandidates = @(
    "chrome","msedge","msedgewebview2","Code","WINWORD","WhatsApp.Root","ms-teams","Teams",
    "ollama","ollama app","HxOutlook","HxTsr","mscopilot_proxy","GooglePlayGamesServices",
    "OneDrive","WidgetBoard","Widgets","PhoneExperienceHost","YourPhone",
    "steam","steamwebhelper","GameOverlayUI",
    "bash","git-bash","mintty","OpenConsole","powershell","cmd","ApplicationFrameHost",
    "CrossDeviceResume","CrossDeviceService","LockApp","SearchHost","SearchIndexer",
    "StartMenuExperienceHost","SystemSettings","TabTip","TextInputHost"
)

$optionalPeripheral = @(
    "NZXT CAM","cam_helper","CC_Engine_x64","ArmouryCrate","ArmouryCrate.UserSessionHelper",
    "ArmourySocketServer","ArmourySwAgent","asus_framework","RazerAppEngine","RzEngineMon"
)

$protected = @(
    "Discord","FortniteClient-Win64-Shipping","EpicGamesLauncher","EpicWebHelper",
    "EasyAntiCheat","BEService","audiodg","dwm","explorer","lsass","services",
    "svchost","System","Registry","SecurityHealthService","MsMpEng","NisSrv",
    "WinDefend","NVDisplay.Container","nvcontainer"
)

$lines = New-Object 'System.Collections.Generic.List[string]'
$lines.Add("Cold Tweaks Process Audit")
$lines.Add(("Created: {0}" -f (Get-Date)))
$lines.Add("")
$lines.Add(("Total processes: {0}" -f $processes.Count))
$lines.Add(("Running services: {0}" -f $runningServices.Count))
$lines.Add("")

$lines.Add("Top process families:")
foreach ($group in ($groups | Select-Object -First 35)) {
    $memMb = [math]::Round((($group.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB), 0)
    $lines.Add(("{0,-28} {1,4} processes {2,8} MB" -f $group.Name, $group.Count, $memMb))
}

$lines.Add("")
$lines.Add("Recommended default app/process close candidates:")
$totalCloseCandidateCount = 0
$totalCloseCandidateMemMb = 0
foreach ($name in $closeCandidates) {
    $matches = @($processes | Where-Object ProcessName -eq $name)
    if ($matches.Count -gt 0) {
        $memMb = [math]::Round((($matches | Measure-Object WorkingSet64 -Sum).Sum / 1MB), 0)
        $totalCloseCandidateCount += $matches.Count
        $totalCloseCandidateMemMb += $memMb
        $lines.Add(("{0,-28} {1,4} processes {2,8} MB" -f $name, $matches.Count, $memMb))
    }
}

$lines.Add("")
$lines.Add("Optional peripheral/RGB app candidates:")
$totalPeripheralCount = 0
$totalPeripheralMemMb = 0
foreach ($name in $optionalPeripheral) {
    $matches = @($processes | Where-Object ProcessName -eq $name)
    if ($matches.Count -gt 0) {
        $memMb = [math]::Round((($matches | Measure-Object WorkingSet64 -Sum).Sum / 1MB), 0)
        $totalPeripheralCount += $matches.Count
        $totalPeripheralMemMb += $memMb
        $lines.Add(("{0,-28} {1,4} processes {2,8} MB" -f $name, $matches.Count, $memMb))
    }
}

$lines.Add("")
$lines.Add(("Detected app close candidates: {0} processes, about {1} MB" -f $totalCloseCandidateCount, $totalCloseCandidateMemMb))
$lines.Add(("Detected optional peripheral/RGB candidates: {0} processes, about {1} MB" -f $totalPeripheralCount, $totalPeripheralMemMb))
$lines.Add(("Estimated count after closing detected candidates: about {0} processes" -f ($processes.Count - $totalCloseCandidateCount - $totalPeripheralCount)))
$lines.Add("Note: svchost, conhost, WUDFHost, csrss, audio, network, security, GPU, and anti-cheat families are usually protected or Windows-managed.")

$lines.Add("")
$lines.Add("Protected families to keep for Fortnite, Discord, Windows, drivers, security, and anti-cheat:")
$lines.Add(($protected -join ", "))

$lines | Set-Content -LiteralPath $reportPath -Encoding UTF8

Write-Host ""
Write-Host "Cold Tweaks process audit"
Write-Host ("Total processes: {0}" -f $processes.Count)
Write-Host ("Running services: {0}" -f $runningServices.Count)
Write-Host ""
Write-Host "Top process families:"
foreach ($group in ($groups | Select-Object -First 15)) {
    $memMb = [math]::Round((($group.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB), 0)
    Write-Host ("{0,-26} {1,4} processes {2,7} MB" -f $group.Name, $group.Count, $memMb)
}
Write-Host ""
Write-Host ("Detected app close candidates: {0} processes, about {1} MB" -f $totalCloseCandidateCount, $totalCloseCandidateMemMb) -ForegroundColor Yellow
Write-Host ("Detected optional peripheral/RGB candidates: {0} processes, about {1} MB" -f $totalPeripheralCount, $totalPeripheralMemMb) -ForegroundColor Yellow
Write-Host ("Estimated count after closing detected candidates: about {0} processes" -f ($processes.Count - $totalCloseCandidateCount - $totalPeripheralCount)) -ForegroundColor Cyan
Write-Host ""
Write-Host "Next step for gaming: start the AI Gaming Optimizer, then close the browser/VS Code if you do not need them." -ForegroundColor Green
Write-Host ""
Write-Host "Report saved to:"
Write-Host $reportPath

