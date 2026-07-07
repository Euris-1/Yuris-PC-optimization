$ErrorActionPreference = "Continue"

$reportDir = Join-Path $PSScriptRoot "Reports"
New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
$reportPath = Join-Path $reportDir ("previous-tweak-scan-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
$findings = New-Object 'System.Collections.Generic.List[object]'
$packHits = New-Object 'System.Collections.Generic.Dictionary[string,int]'

function Get-RegValue {
    param([string]$Path, [string]$Name)
    try {
        $item = Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop
        return $item.$Name
    } catch {
        return $null
    }
}

function Add-PackHit {
    param([string]$Name)
    if (!$script:packHits.ContainsKey($Name)) {
        $script:packHits[$Name] = 0
    }
    $script:packHits[$Name]++
}

function Add-Finding {
    param(
        [string]$Category,
        [string]$Severity,
        [string]$Name,
        [string]$Current,
        [string]$Why,
        [string]$Action,
        [string]$Pack = ""
    )

    if (![string]::IsNullOrWhiteSpace($Pack)) {
        Add-PackHit $Pack
    }

    $script:findings.Add([pscustomobject]@{
        Category = $Category
        Severity = $Severity
        Name = $Name
        Current = $Current
        Why = $Why
        Action = $Action
        Pack = $Pack
    })
}

function Test-RegValue {
    param(
        [string]$Category,
        [string]$Severity,
        [string]$Label,
        [string]$Path,
        [string]$Name,
        $MatchValue,
        [string]$Why,
        [string]$Action,
        [string]$Pack = ""
    )

    $value = Get-RegValue $Path $Name
    if ($null -ne $value -and $value -eq $MatchValue) {
        Add-Finding $Category $Severity $Label "$Path\$Name = $value" $Why $Action $Pack
    }
}

function Test-RegPresent {
    param(
        [string]$Category,
        [string]$Severity,
        [string]$Label,
        [string]$Path,
        [string]$Name,
        [string]$Why,
        [string]$Action,
        [string]$Pack = ""
    )

    $value = Get-RegValue $Path $Name
    if ($null -ne $value) {
        Add-Finding $Category $Severity $Label "$Path\$Name = $value" $Why $Action $Pack
    }
}

function Test-RegNonZero {
    param(
        [string]$Category,
        [string]$Severity,
        [string]$Label,
        [string]$Path,
        [string]$Name,
        [string]$Why,
        [string]$Action,
        [string]$Pack = ""
    )

    $value = Get-RegValue $Path $Name
    if ($null -ne $value -and $value -ne 0) {
        Add-Finding $Category $Severity $Label "$Path\$Name = $value" $Why $Action $Pack
    }
}

# Safe/compatible values. These can come from Cold Tweaks or a sane old pack; keep them.
Test-RegValue "Safe / Compatible" "Info" "Game DVR disabled" "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0 "This is compatible with Cold Tweaks and lowers background capture overhead." "Keep."
Test-RegValue "Safe / Compatible" "Info" "App capture disabled" "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0 "This prevents Windows background recording from adding overhead." "Keep."
Test-RegValue "Safe / Compatible" "Info" "Game Mode enabled" "HKCU:\SOFTWARE\Microsoft\GameBar" "AutoGameModeEnabled" 1 "This is a normal Windows gaming setting." "Keep."
Test-RegValue "Safe / Compatible" "Info" "Power throttling disabled" "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 1 "This favors foreground responsiveness while gaming." "Keep."
Test-RegValue "Safe / Compatible" "Info" "MMCSS network throttling disabled" "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" 0xffffffff "This is a common gaming/MMCSS value also used by Cold Tweaks." "Keep."
Test-RegValue "Safe / Compatible" "Info" "MMCSS gaming responsiveness value" "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness" 0 "This is compatible with Cold Tweaks." "Keep."

# Dangerous security changes.
Test-RegValue "Dangerous" "High" "UAC disabled" "HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\System" "EnableLUA" 0 "Disables the normal Windows admin boundary and weakens the machine." "Remove with Clean Previous Tweaks, then reboot." "Security-disabler tweak pack"
Test-RegValue "Dangerous" "High" "Control Flow Guard disabled" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "EnableCfg" 0 "Disables an exploit mitigation. This is not a gaming optimization." "Remove with Clean Previous Tweaks, then reboot." "Memory/security myth pack"
Test-RegValue "Dangerous" "High" "CPU mitigation override forced" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverride" 3 "Forces broad CPU security mitigation overrides used by unsafe tweak packs." "Remove with Clean Previous Tweaks, then reboot." "Memory/security myth pack"
Test-RegValue "Dangerous" "High" "Kernel SEHOP disabled" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "KernelSEHOPEnabled" 0 "Weakens kernel/session-manager exploit protection." "Remove with Clean Previous Tweaks, then reboot." "Security-disabler tweak pack"
Test-RegValue "Dangerous" "High" "Exception chain validation disabled" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "DisableExceptionChainValidation" 1 "Weakens exception-chain validation. Not useful for Fortnite." "Remove with Clean Previous Tweaks, then reboot." "Security-disabler tweak pack"
Test-RegValue "Dangerous" "High" "Windows Defender service disabled" "HKLM:\SYSTEM\CurrentControlSet\Services\WinDefend" "Start" 4 "Disables Defender at the service level. This is not a performance tweak." "Remove with Clean Previous Tweaks where possible, then verify Windows Security." "Defender-disabler tweak pack"
Test-RegValue "Dangerous" "High" "Defender antispyware policy disabled" "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" "DisableAntiSpyware" 1 "Turns off Windows Defender by policy." "Remove with Clean Previous Tweaks." "Defender-disabler tweak pack"
Test-RegValue "Dangerous" "High" "Defender realtime monitoring disabled" "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableRealtimeMonitoring" 1 "Disables realtime protection by policy." "Remove with Clean Previous Tweaks." "Defender-disabler tweak pack"

# Questionable/non-dangerous old tweak leftovers.
Test-RegNonZero "Questionable / Old Tweak" "Medium" "Additional critical worker threads forced" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Executive" "AdditionalCriticalWorkerThreads" "Old memory packs force worker-thread counts that can harm scheduling instead of improving Fortnite." "Remove with Clean Previous Tweaks." "Memory Priority / RAM tweak pack"
Test-RegNonZero "Questionable / Old Tweak" "Medium" "Additional delayed worker threads forced" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Executive" "AdditionalDelayedWorkerThreads" "Old memory packs force worker-thread counts that Windows should manage." "Remove with Clean Previous Tweaks." "Memory Priority / RAM tweak pack"
Test-RegValue "Questionable / Old Tweak" "Medium" "Paging executive disabled" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "DisablePagingExecutive" 1 "Old tweak with little gaming value on modern Windows; can increase memory pressure." "Remove with Clean Previous Tweaks." "Memory Priority / RAM tweak pack"
Test-RegNonZero "Questionable / Old Tweak" "Medium" "Paged pool size forced" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "PagedPoolSize" "Forces old memory-manager behavior that modern Windows should handle automatically." "Remove with Clean Previous Tweaks." "Memory Priority / RAM tweak pack"
Test-RegNonZero "Questionable / Old Tweak" "Medium" "System pages forced" "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "SystemPages" "Forces old memory-manager behavior. Not useful for a high-end Windows gaming PC." "Remove with Clean Previous Tweaks." "Memory Priority / RAM tweak pack"
Test-RegValue "Questionable / Old Tweak" "Medium" "svchost process-count merge trick" "HKLM:\SYSTEM\ControlSet001\Control" "SvcHostSplitThresholdInKB" 0x33554432 "Makes process count look lower by merging services, reducing isolation. It does not remove real work." "Remove with Clean Previous Tweaks." "32GB RAM / svchost merge pack"
Test-RegValue "Questionable / Old Tweak" "Low" "Legacy resolver priority override" "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider" "DnsPriority" 6 "Changes name-resolution provider priority numbers but does not improve Fortnite render FPS or packet latency." "Use Restore Network Defaults to restore Windows resolver priorities." "OverallShotGun / legacy network pack"
Test-RegPresent "Questionable / Old Tweak" "Medium" "LanmanServer old network tuning" "HKLM:\System\CurrentControlSet\Services\LanmanServer\Parameters" "SizReqBuf" "SMB server tuning is not Fortnite latency tuning." "Use Restore Network Defaults to reset." "Network Priority pack"
Test-RegPresent "Questionable / Old Tweak" "Medium" "LanmanWorkstation cache override" "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" "FileInfoCacheEntriesMax" "SMB workstation cache overrides do not improve Fortnite networking." "Use Restore Network Defaults to reset." "Network Priority pack"
Test-RegPresent "Questionable / Old Tweak" "Medium" "AFD receive window override" "HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters" "DefaultReceiveWindow" "Socket myth tuning can hurt compatibility and is not needed for Fortnite." "Use Restore Network Defaults to reset." "Network Priority pack"
Test-RegPresent "Questionable / Old Tweak" "Medium" "TCP window forced" "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TcpWindowSize" "Hard-coded TCP windows are outdated on modern Windows autotuning." "Use Restore Network Defaults to reset." "Network Priority pack"
Test-RegValue "Questionable / Old Tweak" "Low" "TCP task offload disabled globally" "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "DisableTaskOffload" 1 "Global TCP offload overrides are adapter-dependent and often counterproductive." "Use Restore Network Defaults to reset." "Network Priority pack"

$interfaceRoot = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
if (Test-Path $interfaceRoot) {
    Get-ChildItem $interfaceRoot -ErrorAction SilentlyContinue | ForEach-Object {
        foreach ($name in @("TCPNoDelay", "TcpAckFrequency", "TcpDelAckTicks")) {
            $value = Get-RegValue $_.PsPath $name
if ($null -ne $value) {
    Add-Finding "Questionable / Old Tweak" "Low" "Per-interface TCP latency value" "$($_.PSChildName)\$name = $value" "Often copied from old gaming guides. It may be harmless, but it is not a guaranteed Fortnite improvement." "Use Restore Network Defaults to reset." "Network latency myth pack"
}
        }
    }
}

# Downloaded helper or elevated-runner indicators.
foreach ($helper in @(
    @{ Path = Join-Path $env:WINDIR "dmv.exe"; Name = "Downloaded helper EXE in Windows folder: dmv.exe" },
    @{ Path = Join-Path $env:WINDIR "PowerRun.exe"; Name = "Downloaded elevated runner in Windows folder: PowerRun.exe" }
)) {
    if (Test-Path -LiteralPath $helper.Path) {
        Add-Finding "Dangerous" "High" $helper.Name $helper.Path "Some tweak packs download helper executables into the Windows folder. That is not acceptable product behavior." "Manual review and removal. Do not auto-delete until verified." "Aphrodite / downloaded-helper tweak pack"
    }
}

# Cheat/ban-risk filename indicators. Report only; do not delete automatically.
$downloadRoot = Join-Path $env:USERPROFILE "Downloads"
if (Test-Path -LiteralPath $downloadRoot) {
    $cheatPatterns = "aimbot|softaim|triggerbot|silent\s*aim|no[_ -]?recoil|no[_ -]?bloom|headshot|multiheadshot|injector|spoofer|loader|macro|tracking"
    try {
        Get-ChildItem -LiteralPath $downloadRoot -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object {
                $_.FullName -notmatch "\\node_modules\\|\\\.git\\" -and
                $_.Name -match $cheatPatterns -and
                $_.Extension -match "\.(exe|bat|cmd|ps1|dll|ahk|zip|rar|7z)$"
            } |
            Select-Object -First 40 |
            ForEach-Object {
                Add-Finding "Cheat / Ban Risk" "High" "Cheat-like file name detected" $_.FullName "This looks like aim, recoil, bloom, injector, macro, or headshot automation. It can violate Fortnite rules and create malware risk." "Do not integrate. Manually review and remove from the product/customer machine." "Cheat or automation pack indicator"
            }
    } catch {
    }
}

$badBcdPatterns = @(
    @{ Pattern = "nx\s+AlwaysOff"; Name = "BCD NX AlwaysOff"; Why = "Disables Data Execution Prevention globally." },
    @{ Pattern = "nx\s+OptOut"; Name = "BCD NX OptOut"; Why = "Weakens DEP policy and is common in bad tweak packs." },
    @{ Pattern = "vsmlaunchtype\s+Off"; Name = "BCD VSM forced off"; Why = "Forces Virtual Secure Mode off and can weaken Windows security." },
    @{ Pattern = "hypervisorlaunchtype\s+Off"; Name = "BCD hypervisor forced off"; Why = "Breaks virtualization-backed security and virtualization workflows." },
    @{ Pattern = "tpmbootentropy\s+ForceDisable"; Name = "BCD TPM boot entropy disabled"; Why = "Disables TPM boot entropy. Not a gaming optimization." },
    @{ Pattern = "disabledynamictick\s+Yes"; Name = "BCD dynamic tick disabled"; Why = "Timer tweaks are system-dependent and often placebo or harmful." },
    @{ Pattern = "useplatformclock\s+Yes|useplatformtick\s+Yes"; Name = "BCD platform timer forced"; Why = "Forces timer behavior that can hurt modern systems." }
)

$bcd = ""
try {
    $bcd = (bcdedit /enum "{current}" 2>$null) -join "`n"
} catch {
    $bcd = ""
}

foreach ($item in $badBcdPatterns) {
    if ($bcd -match $item.Pattern) {
        Add-Finding "Dangerous" "High" $item.Name $Matches[0] $item.Why "Remove with Clean Previous Tweaks, then reboot." "BCD timer/security tweak pack"
    }
}

try {
    $tcpGlobal = (netsh int tcp show global 2>$null) -join "`n"
    if ($tcpGlobal -match "Receive-Side Scaling State\s*:\s*disabled") {
        Add-Finding "Questionable / Old Tweak" "Medium" "TCP RSS disabled" "RSS disabled" "Can reduce network scalability and is not ideal for a high-end wired gaming PC." "Restore network defaults or use Windows Network Reset if needed." "Network latency myth pack"
    }
    if ($tcpGlobal -match "Receive Segment Coalescing State\s*:\s*enabled") {
        Add-Finding "Questionable / Optional" "Low" "TCP RSC enabled" "RSC enabled" "Can add batching on some adapters; optional low-latency profiles often disable it." "No action required unless there are network symptoms; use Restore network defaults if needed."
    }
} catch {
}

$categoryOrder = @("Dangerous", "Cheat / Ban Risk", "Questionable / Old Tweak", "Questionable / Optional", "Safe / Compatible")
$summary = @{}
foreach ($category in $categoryOrder) {
    $summary[$category] = @($findings | Where-Object { $_.Category -eq $category }).Count
}

$lines = New-Object 'System.Collections.Generic.List[string]'
$lines.Add("Cold Tweaks Previous Tweak Scan")
$lines.Add(("Created: {0}" -f (Get-Date)))
$lines.Add("")
$lines.Add("Summary:")
foreach ($category in $categoryOrder) {
    $lines.Add(("  - {0}: {1}" -f $category, $summary[$category]))
}
$lines.Add("")

if ($packHits.Count -gt 0) {
    $lines.Add("Likely previous tweak packs detected:")
    foreach ($entry in ($packHits.GetEnumerator() | Sort-Object Value -Descending)) {
        $lines.Add(("  - {0}: {1} signature(s)" -f $entry.Key, $entry.Value))
    }
    $lines.Add("")
}

if ($findings.Count -eq 0) {
    $lines.Add("No known previous tweak signatures were detected.")
} else {
    foreach ($category in $categoryOrder) {
        $items = @($findings | Where-Object { $_.Category -eq $category })
        if ($items.Count -eq 0) {
            continue
        }

        $lines.Add($category)
        foreach ($finding in $items) {
            $lines.Add(("[{0}] {1}" -f $finding.Severity, $finding.Name))
            $lines.Add(("  Current: {0}" -f $finding.Current))
            $lines.Add(("  Why: {0}" -f $finding.Why))
            $lines.Add(("  Action: {0}" -f $finding.Action))
            if (![string]::IsNullOrWhiteSpace($finding.Pack)) {
                $lines.Add(("  Pack hint: {0}" -f $finding.Pack))
            }
            $lines.Add("")
        }
    }
}

$lines | Set-Content -LiteralPath $reportPath -Encoding UTF8

Write-Host ""
Write-Host "Cold Tweaks Previous Tweak Scan"
Write-Host ""
Write-Host "Summary:"
foreach ($category in $categoryOrder) {
    $color = switch ($category) {
        "Dangerous" { "Red" }
        "Cheat / Ban Risk" { "Red" }
        "Safe / Compatible" { "Green" }
        default { "Yellow" }
    }
    Write-Host ("  {0}: {1}" -f $category, $summary[$category]) -ForegroundColor $color
}
Write-Host ""

if ($packHits.Count -gt 0) {
    Write-Host "Likely previous tweak packs detected:" -ForegroundColor Yellow
    foreach ($entry in ($packHits.GetEnumerator() | Sort-Object Value -Descending)) {
        Write-Host ("  - {0}: {1} signature(s)" -f $entry.Key, $entry.Value)
    }
    Write-Host ""
}

foreach ($category in $categoryOrder) {
    $items = @($findings | Where-Object { $_.Category -eq $category })
    if ($items.Count -eq 0) {
        continue
    }

    Write-Host $category -ForegroundColor Cyan
    foreach ($finding in $items) {
        $color = if ($finding.Severity -eq "High") { "Red" } elseif ($finding.Severity -eq "Medium") { "Yellow" } elseif ($finding.Severity -eq "Info") { "Green" } else { "Cyan" }
        Write-Host ("[{0}] {1}" -f $finding.Severity, $finding.Name) -ForegroundColor $color
        Write-Host ("  Current: {0}" -f $finding.Current)
        Write-Host ("  Action: {0}" -f $finding.Action)
    }
    Write-Host ""
}

if ($summary["Dangerous"] -gt 0 -or $summary["Questionable / Old Tweak"] -gt 0) {
    Write-Host "Use 'Clean previous tweaks' to remove known registry/BCD leftovers after reviewing the report." -ForegroundColor Yellow
    Write-Host "Use 'Restore network defaults' to fix network issues after reviewing the report." -ForegroundColor Yellow
}
if ($summary["Cheat / Ban Risk"] -gt 0) {
    Write-Host "Cheat/ban-risk files are report-only. Remove them manually; the cleaner will not auto-delete those files." -ForegroundColor Red
}

Write-Host ""
Write-Host "Report saved to:"
Write-Host $reportPath
