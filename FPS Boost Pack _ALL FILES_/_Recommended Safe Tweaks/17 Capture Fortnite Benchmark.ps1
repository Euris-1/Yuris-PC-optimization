param(
    [Parameter(Mandatory)]
    [ValidateSet("baseline", "optimized")]
    [string]$Mode,

    [ValidateRange(15, 300)]
    [int]$DurationSeconds = 60
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "_BenchmarkTools.ps1")

$presentMonCandidates = @(
    "C:\Program Files\NVIDIA Corporation\FrameViewSDK\bin\PresentMon_x64.exe",
    "C:\Program Files\PresentMon\PresentMon.exe"
)
$presentMon = $presentMonCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $presentMon) {
    Write-Host "PresentMon was not found. Install NVIDIA FrameView or Intel PresentMon first." -ForegroundColor Yellow
    exit 1
}

$fortnite = Get-Process -Name "FortniteClient-Win64-Shipping" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $fortnite) {
    Write-Host "Fortnite is not running." -ForegroundColor Yellow
    Write-Host "Open the same repeatable Creative map or replay before starting this capture."
    exit 1
}

$benchmarkDir = Join-Path $PSScriptRoot "Reports\Benchmarks"
New-Item -ItemType Directory -Path $benchmarkDir -Force | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $benchmarkDir ("{0}-{1}.csv" -f $Mode, $stamp)
$summaryPath = Join-Path $benchmarkDir ("{0}-{1}.json" -f $Mode, $stamp)
$latestPath = Join-Path $benchmarkDir ("{0}-latest.json" -f $Mode)
$sessionName = "ColdTweaks-{0}-{1}" -f $Mode, $stamp

Write-Host ""
Write-Host ("Cold Tweaks {0} benchmark" -f $Mode.ToUpperInvariant())
Write-Host ("Capturing Fortnite for {0} seconds." -f $DurationSeconds)
Write-Host "Use the same map, route, camera movement, and duration for baseline and optimized captures."
Write-Host ""

$presentMonArgs = @(
    "--process_id", [string]$fortnite.Id,
    "--output_file", $csvPath,
    "--timed", [string]$DurationSeconds,
    "--terminate_after_timed",
    "--exclude_dropped",
    "--v1_metrics",
    "--no_console_stats",
    "--session_name", $sessionName
)
& $presentMon @presentMonArgs

if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $csvPath)) {
    throw "PresentMon capture failed with exit code $LASTEXITCODE."
}

$summary = Get-ColdTweaksBenchmarkSummary -CsvPath $csvPath -Mode $Mode
$json = $summary | ConvertTo-Json
$json | Set-Content -LiteralPath $summaryPath -Encoding UTF8
$json | Set-Content -LiteralPath $latestPath -Encoding UTF8

Write-Host ""
Write-Host ("Average FPS        : {0}" -f $summary.AverageFPS) -ForegroundColor Cyan
Write-Host ("1% low FPS         : {0}" -f $summary.OnePercentLowFPS) -ForegroundColor Cyan
Write-Host ("P99 frametime      : {0} ms" -f $summary.P99FrameTimeMs) -ForegroundColor Cyan
Write-Host ("Frametime deviation: {0} ms" -f $summary.FrameTimeStdDevMs) -ForegroundColor Cyan
Write-Host ""
Write-Host ("Saved: {0}" -f $summaryPath)
