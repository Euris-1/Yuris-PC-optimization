$ErrorActionPreference = "Stop"

$recovery = Join-Path $PSScriptRoot "20 Emergency Smoothness Recovery.ps1"
if (-not (Test-Path -LiteralPath $recovery)) {
    Write-Host "Emergency recovery script was not found."
    exit 1
}

& $recovery
exit $LASTEXITCODE