$ErrorActionPreference = "Stop"

$statePath = Join-Path $PSScriptRoot "Backups\aggressive-session-services.json"

if (!(Test-Path $statePath)) {
    Write-Host "No aggressive session state file found."
    Write-Host "Nothing to restore."
    exit 0
}

$state = Get-Content -Raw -LiteralPath $statePath | ConvertFrom-Json

foreach ($entry in @($state)) {
    $service = Get-Service -Name $entry.Name -ErrorAction SilentlyContinue
    if (-not $service) {
        Write-Host ("Skip {0}: service no longer exists." -f $entry.Name)
        continue
    }

    if ($entry.WasRunning -and $service.Status -ne "Running") {
        Write-Host ("Starting {0} - was running before the gaming session." -f $entry.Name)
        try {
            Start-Service -Name $entry.Name -ErrorAction Stop
        } catch {
            Write-Warning ("Could not start {0}: {1}" -f $entry.Name, $_.Exception.Message)
        }
    } else {
        Write-Host ("Leave {0} as-is." -f $entry.Name)
    }
}

Remove-Item -LiteralPath $statePath -Force

Write-Host ""
Write-Host "Aggressive gaming session restored."
Write-Host "Reboot if Windows Update or indexing does not resume immediately."
