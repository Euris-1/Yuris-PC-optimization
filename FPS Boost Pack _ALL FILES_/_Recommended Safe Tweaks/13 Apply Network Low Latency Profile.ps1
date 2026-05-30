$ErrorActionPreference = "Continue"

$backupRoot = Join-Path $PSScriptRoot "Backups"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $backupRoot ("NetworkLatency-" + $stamp)
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

Write-Host ""
Write-Host "Cold Tweaks - Network Low Latency Profile"
Write-Host ""
Write-Host "This optional profile targets wired/Ethernet latency consistency."
Write-Host "It avoids BCD edits, Defender changes, UAC changes, and random TCP myth values."
Write-Host ""

& reg.exe export "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" (Join-Path $backupDir "NetworkAdaptersClass.reg") /y *> $null
& reg.exe export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" (Join-Path $backupDir "SystemProfile.reg") /y *> $null
& reg.exe export "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" (Join-Path $backupDir "Psched.reg") /y *> $null

try {
    netsh int tcp show global | Set-Content -LiteralPath (Join-Path $backupDir "netsh-tcp-global-before.txt") -Encoding UTF8
} catch {
}

$adapters = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object {
    $_.Status -in @("Up", "Disconnected") -and
    $_.InterfaceDescription -notmatch "Bluetooth|Virtual|VPN|TAP|Wintun|Loopback|Wi-?Fi|Wireless|802\.11" -and
    $_.Name -notmatch "Wi-?Fi|Wireless|WLAN"
})

if ($adapters.Count -eq 0) {
    Write-Host "No wired Ethernet adapters were detected. Nothing changed." -ForegroundColor Yellow
    exit 0
}

foreach ($adapter in $adapters) {
    Write-Host ("Tuning adapter: {0}" -f $adapter.Name) -ForegroundColor Cyan
    try {
        Get-NetAdapterAdvancedProperty -Name $adapter.Name -ErrorAction SilentlyContinue |
            Select-Object Name, DisplayName, RegistryKeyword, RegistryValue |
            Export-Csv -NoTypeInformation -LiteralPath (Join-Path $backupDir ("adapter-" + ($adapter.Name -replace '[\\/:*?""<>|]', '_') + "-before.csv"))
    } catch {
    }

    $propertyTargets = @(
        @{ Keyword = "*RSS"; Value = "1"; Label = "Receive Side Scaling enabled" },
        @{ Keyword = "*InterruptModeration"; Value = "0"; Label = "Interrupt Moderation disabled" },
        @{ Keyword = "*EEE"; Value = "0"; Label = "Energy Efficient Ethernet disabled" },
        @{ Keyword = "EEE"; Value = "0"; Label = "Energy Efficient Ethernet disabled" },
        @{ Keyword = "EnergyEfficientEthernet"; Value = "0"; Label = "Energy Efficient Ethernet disabled" },
        @{ Keyword = "EnableGreenEthernet"; Value = "0"; Label = "Green Ethernet disabled" },
        @{ Keyword = "GreenEthernet"; Value = "0"; Label = "Green Ethernet disabled" },
        @{ Keyword = "PowerSavingMode"; Value = "0"; Label = "NIC power saving disabled" },
        @{ Keyword = "SavePowerNowEnabled"; Value = "0"; Label = "NIC save power now disabled" },
        @{ Keyword = "ReduceSpeedOnPowerDown"; Value = "0"; Label = "Reduce speed on power down disabled" },
        @{ Keyword = "*DeviceSleepOnDisconnect"; Value = "0"; Label = "Device sleep on disconnect disabled" },
        @{ Keyword = "*WakeOnMagicPacket"; Value = "0"; Label = "Wake on magic packet disabled" },
        @{ Keyword = "*WakeOnPattern"; Value = "0"; Label = "Wake on pattern disabled" },
        @{ Keyword = "*LsoV1IPv4"; Value = "0"; Label = "Large Send Offload v1 IPv4 disabled" },
        @{ Keyword = "*LsoV2IPv4"; Value = "0"; Label = "Large Send Offload v2 IPv4 disabled" },
        @{ Keyword = "*LsoV2IPv6"; Value = "0"; Label = "Large Send Offload v2 IPv6 disabled" }
    )

    foreach ($target in $propertyTargets) {
        $prop = Get-NetAdapterAdvancedProperty -Name $adapter.Name -RegistryKeyword $target.Keyword -ErrorAction SilentlyContinue
        if ($prop) {
            try {
                Set-NetAdapterAdvancedProperty -Name $adapter.Name -RegistryKeyword $target.Keyword -RegistryValue $target.Value -NoRestart -ErrorAction Stop
                Write-Host ("  {0}" -f $target.Label)
            } catch {
                Write-Host ("  Could not set {0}: {1}" -f $target.Keyword, $_.Exception.Message) -ForegroundColor DarkYellow
            }
        }
    }
}

Write-Host ""
Write-Host "Applying conservative TCP/MMCSS values..."
Reg.exe add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d "4294967295" /f | Out-Null
Reg.exe add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "SystemResponsiveness" /t REG_DWORD /d "0" /f | Out-Null
Reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "NonBestEffortLimit" /t REG_DWORD /d "0" /f | Out-Null

try { netsh int tcp set global rss=enabled | Out-Null } catch {}
try { netsh int tcp set global rsc=disabled | Out-Null } catch {}
try { netsh int tcp set global ecncapability=disabled | Out-Null } catch {}
try { netsh int tcp set global timestamps=disabled | Out-Null } catch {}
try { netsh int tcp set heuristics disabled | Out-Null } catch {}

Write-Host ""
Write-Host "Done. Reboot before judging network feel." -ForegroundColor Green
Write-Host "Backups saved to:"
Write-Host $backupDir
