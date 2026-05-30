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
Write-Host "- old Network Priority myth values"
Write-Host "- network TCP leftovers from previous packs"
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
reg export "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" (Join-Path $backupDir "LanmanServer.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" (Join-Path $backupDir "LanmanWorkstation.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters" (Join-Path $backupDir "AFD.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" (Join-Path $backupDir "TcpipParameters.reg") /y *> $null
reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Winsock" (Join-Path $backupDir "TcpipWinsock.reg") /y *> $null
reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" (Join-Path $backupDir "PschedPolicy.reg") /y *> $null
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

Write-Host "Removing previous network tweak-pack leftovers..."
foreach ($item in @(
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "SizReqBuf" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "IRPStackSize" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MaxWorkItems" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MaxRawWorkItems" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MaxMpxCt" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MaxCmds" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MaxThreads" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MaxFreeConnections" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "MinFreeConnections" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "DisableStrictNameChecking" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "DisableDos" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "autodisconnect" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "Size" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "EnableOplocks" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "SharingViolationDelay" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"; Value = "SharingViolationRetries" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "DisableBandwidthThrottling" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "DisableLargeMtu" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "MaxMpxCt" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "MaxCmds" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "MaxThreads" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "MaxCollectionCount" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "KeepConn" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "RequireSecuritySignature" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "FileNotFoundCacheLifetime" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "CacheFileTimeout" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "DirectoryCacheEntrySizeMax" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "FileInfoCacheEntriesMax" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "DirectoryCacheEntriesMax" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters"; Value = "FileNotFoundCacheEntriesMax" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "DefaultReceiveWindow" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "DefaultSendWindow" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "FastCopyReceiveThreshold" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "FastSendDatagramThreshold" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "DynamicSendBufferDisable" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "IgnorePushBitOnReceives" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "NonBlockingSendSpecialBuffering" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "DisableAddressSharing" },
    @{ Key = "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters"; Value = "DisableRawSecurity" }
)) {
    Reg.exe delete $item.Key /v $item.Value /f *> $null
}

foreach ($name in @(
    "AllowUnqualifiedQuery", "CongestionAlgorithm", "DisableMediaSenseEventLog", "DisableTaskOffload",
    "DisableLargeMTU", "DisableTcpChimneyOffload", "DnsOutstandingQueriesCount", "DnsQueryTimeouts",
    "DelayedAckFrequency", "DelayedAckTicks", "EnableAddrMaskReply", "EnableBcastArpReply",
    "EnableConnectionRateLimiting", "EnableDCA", "EnableHeuristics", "EnableIPAutoConfigurationLimits",
    "EnableTCPA", "EnableRSS", "EnableWsd", "EnableICMPRedirect", "EnablePMTUDiscovery",
    "EnablePMTUBHDetect", "FastCopyReceiveThreshold", "FastSendDatagramThreshold",
    "GlobalMaxTcpWindowSize", "IPEnableRouter", "KeepAliveTime", "MaxConnectionsPer1_0Server",
    "MaxConnectionsPerServer", "MaxUserPort", "MaxFreeTcbs", "MaxHashTableSize", "MultihopSets",
    "SackOpts", "StrictTimeWaitSeqCheck", "SynAttackProtect", "Tcp1323Opts",
    "TcpCreateAndConnectTcbRateLimitDepth", "TcpMaxDataRetransmissions", "TcpNumConnections",
    "TcpTimedWaitDelay", "TcpWindowSize", "TcpMaxDupAcks", "TcpMaxSendFree",
    "QualifyingDestinationThreshold"
)) {
    Reg.exe delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v $name /f *> $null
}

foreach ($name in @("UseDelayedAcceptance", "MaxSockAddrLength", "MinSockAddrLength")) {
    Reg.exe delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Winsock" /v $name /f *> $null
}

Reg.exe delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "NonBestEffortLimit" /f *> $null
Reg.exe delete "HKLM\SYSTEM\CurrentControlSet\Services\Psched" /v "NonBestEffortLimit" /f *> $null
Reg.exe delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\HomeGroup" /v "DisableHomeGroup" /f *> $null
Reg.exe delete "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\DnsClient" /v "EnableMulticast" /f *> $null

try { netsh winsock reset catalog | Out-Null } catch {}
try { netsh int ip reset | Out-Null } catch {}
try { netsh int tcp set heuristics default | Out-Null } catch {}
try { netsh int tcp set global rss=default | Out-Null } catch {}
try { netsh int tcp set global rsc=default | Out-Null } catch {}
try { netsh int tcp set global autotuninglevel=default | Out-Null } catch {}
try { netsh int tcp set global ecncapability=default | Out-Null } catch {}
try { netsh int tcp set global timestamps=default | Out-Null } catch {}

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

