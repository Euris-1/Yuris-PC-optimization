$ErrorActionPreference = "Continue"

Write-Host ""
Write-Host "Cold Tweaks - Restore Network Defaults"
Write-Host ""
Write-Host "This resets Windows TCP settings and removes common latency-tweak leftovers."
Write-Host ""

& Reg.exe delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "NonBestEffortLimit" /f *> $null
& Reg.exe delete "HKLM\SYSTEM\CurrentControlSet\Services\Psched" /v "NonBestEffortLimit" /f *> $null

$interfaceRoot = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
if (Test-Path $interfaceRoot) {
    Get-ChildItem $interfaceRoot -ErrorAction SilentlyContinue | ForEach-Object {
        foreach ($name in @("TCPNoDelay", "TcpAckFrequency", "TcpDelAckTicks")) {
            Remove-ItemProperty -Path $_.PsPath -Name $name -ErrorAction SilentlyContinue
        }
    }
}

foreach ($name in @("MaxUserPort", "TcpTimedWaitDelay", "EnableWsd", "Tcp1323Opts", "TCPCongestionControl")) {
    & Reg.exe delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v $name /f *> $null
}

$serviceProviderPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider"
if (Test-Path -LiteralPath $serviceProviderPath) {
    Set-ItemProperty -LiteralPath $serviceProviderPath -Name "LocalPriority" -Value 499 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty -LiteralPath $serviceProviderPath -Name "HostsPriority" -Value 500 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty -LiteralPath $serviceProviderPath -Name "DnsPriority" -Value 2000 -Type DWord -ErrorAction SilentlyContinue
    Set-ItemProperty -LiteralPath $serviceProviderPath -Name "NetbtPriority" -Value 2001 -Type DWord -ErrorAction SilentlyContinue
}
try { netsh winsock reset catalog | Out-Null } catch {}
try { netsh int ip reset | Out-Null } catch {}
try { netsh int tcp set heuristics default | Out-Null } catch {}
try { netsh int tcp set global rss=default | Out-Null } catch {}
try { netsh int tcp set global rsc=default | Out-Null } catch {}
try { netsh int tcp set global autotuninglevel=default | Out-Null } catch {}
try { netsh int tcp set global ecncapability=default | Out-Null } catch {}
try { netsh int tcp set global timestamps=default | Out-Null } catch {}
try { netsh int tcp set global initialRto=3000 | Out-Null } catch {}

Write-Host "Network defaults restored. Reboot before testing." -ForegroundColor Green
