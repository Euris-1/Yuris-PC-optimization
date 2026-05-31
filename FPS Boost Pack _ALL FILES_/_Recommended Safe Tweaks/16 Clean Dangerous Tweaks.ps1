$ErrorActionPreference = "Continue"

$backupRoot = Join-Path $PSScriptRoot "Backups"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $backupRoot ("DangerCleanup-" + $stamp)
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

Write-Host ""
Write-Host "Cold Tweaks - Clean Previous Tweaks"
Write-Host ""
Write-Host "This removes known questionable and dangerous values from old tweak packs:"
Write-Host "- UAC disabled"
Write-Host "- BCD NX/VSM/hypervisor/security timer hacks"
Write-Host "- CFG/SEHOP/security mitigation registry overrides"
Write-Host "- svchost merge/process-count trick"
Write-Host "- Defender disable policies"
Write-Host "- old memory/RAM myth values"
Write-Host ""
Write-Host ""
Write-Host "Cheat/ban-risk files are not auto-deleted. Review those manually from the scan report."
Write-Host ""
Write-Host "Backups will be saved to:"
Write-Host $backupDir
Write-Host ""

$confirm = Read-Host "Type CLEAN to continue"
if ($confirm -ne "CLEAN") {
    Write-Host "Cancelled."
    exit 0
}

reg export "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System" (Join-Path $backupDir "Policies_System.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" (Join-Path $backupDir "MemoryManagement.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" (Join-Path $backupDir "Kernel.reg") /y *> $null
reg export "HKLM\SYSTEM\ControlSet001\Control" (Join-Path $backupDir "ControlSet001_Control.reg") /y *> $null
reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" (Join-Path $backupDir "WindowsDefenderPolicies.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive" (Join-Path $backupDir "Executive.reg") /y *> $null

bcdedit /enum "{current}" > (Join-Path $backupDir "bcd-current-before.txt") 2>$null

Write-Host ""
Write-Host "Repairing registry safety values..."

Reg.exe add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableLUA" /t REG_DWORD /d "1" /f | Out-Null

foreach ($item in @(
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive"; Value = "AdditionalCriticalWorkerThreads" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive"; Value = "AdditionalDelayedWorkerThreads" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager"; Value = "HeapDeCommitFreeBlockThreshold" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "EnableCfg" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "FeatureSettings" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "FeatureSettingsOverride" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "FeatureSettingsOverrideMask" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "DisablePagingExecutive" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "MoveImages" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "NonPagedPoolQuota" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "NonPagedPoolSize" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "PagedPoolQuota" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "PagedPoolSize" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "PhysicalAddressExtension" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "PoolUsageMaximum" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "DisablePagedPoolHint" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Value = "SystemPages" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel"; Value = "KernelSEHOPEnabled" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel"; Value = "DisableExceptionChainValidation" },
    @{ Key = "HKLM\SYSTEM\ControlSet001\Control"; Value = "SvcHostSplitThresholdInKB" }
)) {
    Reg.exe delete $item.Key /v $item.Value /f *> $null
}



foreach ($item in @(
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender"; Value = "DisableAntiSpyware" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender"; Value = "DisableRoutinelyTakingAction" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender"; Value = "ServiceKeepAlive" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection"; Value = "DisableBehaviorMonitoring" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection"; Value = "DisableIOAVProtection" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection"; Value = "DisableOnAccessProtection" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection"; Value = "DisableRealtimeMonitoring" },
    @{ Key = "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Reporting"; Value = "DisableEnhancedNotifications" }
)) {
    Reg.exe delete $item.Key /v $item.Value /f *> $null
}

Write-Host "Repairing BCD values..."
foreach ($value in @(
    "nx",
    "hypervisorlaunchtype",
    "vsmlaunchtype",
    "tpmbootentropy",
    "disabledynamictick",
    "useplatformclock",
    "useplatformtick",
    "firstmegabytepolicy",
    "avoidlowmemory",
    "linearaddress57",
    "increaseuserva",
    "nolowmem",
    "allowedinmemorysettings",
    "isolatedcontext",
    "vm",
    "usephysicaldestination",
    "usefirmwarepcisettings"
)) {
    bcdedit /deletevalue $value *> $null
}

foreach ($custom in @("custom:16000067", "custom:16000068", "custom:16000069")) {
    bcdedit /deletevalue "{globalsettings}" $custom *> $null
}

Write-Host ""
Write-Host "Done. Reboot is required for UAC/BCD/security changes to fully settle." -ForegroundColor Green
Write-Host "Backups saved to:"
Write-Host $backupDir

