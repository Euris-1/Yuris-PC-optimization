$ErrorActionPreference = "Continue"

$logDir = Join-Path $PSScriptRoot "Reports"
$logPath = Join-Path $logDir ("gaming-session-monitor-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt")
New-Item -ItemType Directory -Path $logDir -Force | Out-Null

function Write-Log {
    param([string]$Message)
    $line = "[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $Message
    Write-Host $line
    Add-Content -LiteralPath $logPath -Value $line -Encoding UTF8
}

Write-Host ""
Write-Host "Cold Tweaks Safe Gaming Session Monitor"
Write-Host ""
Write-Host "This recovery-safe version does not disable services, force process priority,"
Write-Host "or repeatedly kill respawning Windows processes. It observes Fortnite only."
Write-Host ""

$confirm = Read-Host "Type START to monitor the Fortnite session"
if ($confirm -ne "START") {
    Write-Host "Cancelled."
    exit 0
}

Write-Log "Session monitor started; no Windows services or startup modes were changed"
$fortniteWasSeen = $false
$lastFortnitePid = 0
$missingChecks = 0

while ($true) {
    $fortnite = Get-Process -Name "FortniteClient-Win64-Shipping" -ErrorAction SilentlyContinue |
        Select-Object -First 1

    if ($fortnite) {
        if (-not $fortniteWasSeen -or $lastFortnitePid -ne $fortnite.Id) {
            $fortniteWasSeen = $true
            $lastFortnitePid = $fortnite.Id
            $missingChecks = 0
            Write-Log ("Fortnite detected ({0}); Windows controls process scheduling" -f $fortnite.Id)
        }
    } elseif ($fortniteWasSeen) {
        $missingChecks++
        if ($missingChecks -ge 3) {
            Write-Log "Fortnite closed; session monitor stopped"
            break
        }
    }

    Start-Sleep -Seconds 10
}

Write-Host "No restoration is required because this monitor made no system changes."