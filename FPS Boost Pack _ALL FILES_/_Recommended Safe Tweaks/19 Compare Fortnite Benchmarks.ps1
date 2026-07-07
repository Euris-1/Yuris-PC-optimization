$ErrorActionPreference = "Stop"

$benchmarkDir = Join-Path $PSScriptRoot "Reports\Benchmarks"
$baselinePath = Join-Path $benchmarkDir "baseline-latest.json"
$optimizedPath = Join-Path $benchmarkDir "optimized-latest.json"

if (!(Test-Path -LiteralPath $baselinePath) -or !(Test-Path -LiteralPath $optimizedPath)) {
    Write-Host "Both baseline and optimized captures are required." -ForegroundColor Yellow
    Write-Host "Capture baseline first, apply the profile, then capture optimized using the same test route."
    exit 1
}

$baseline = Get-Content -Raw -LiteralPath $baselinePath | ConvertFrom-Json
$optimized = Get-Content -Raw -LiteralPath $optimizedPath | ConvertFrom-Json

function Get-PercentChange {
    param([double]$Before, [double]$After)
    if ($Before -eq 0) { return 0 }
    return [math]::Round((($After - $Before) / $Before) * 100, 2)
}

$averageChange = Get-PercentChange $baseline.AverageFPS $optimized.AverageFPS
$lowChange = Get-PercentChange $baseline.OnePercentLowFPS $optimized.OnePercentLowFPS
$p99Change = Get-PercentChange $baseline.P99FrameTimeMs $optimized.P99FrameTimeMs
$deviationChange = Get-PercentChange $baseline.FrameTimeStdDevMs $optimized.FrameTimeStdDevMs

$fpsVerdict = if ($averageChange -ge 2) { "Improved" } elseif ($averageChange -le -2) { "Regressed" } else { "Unchanged" }
$smoothVerdict = if ($lowChange -ge 2 -and $p99Change -lt 0) {
    "Improved"
} elseif ($lowChange -le -2 -or $p99Change -gt 5) {
    "Regressed"
} else {
    "Unchanged"
}

$comparison = [pscustomobject]@{
    ComparedAt = (Get-Date).ToString("o")
    Baseline = $baseline
    Optimized = $optimized
    AverageFPSChangePct = $averageChange
    OnePercentLowChangePct = $lowChange
    P99FrameTimeChangePct = $p99Change
    FrameTimeDeviationChangePct = $deviationChange
    FPSVerdict = $fpsVerdict
    SmoothnessVerdict = $smoothVerdict
}

New-Item -ItemType Directory -Path $benchmarkDir -Force | Out-Null
$jsonPath = Join-Path $benchmarkDir "comparison-latest.json"
$textPath = Join-Path $benchmarkDir "comparison-latest.txt"
$comparison | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $jsonPath -Encoding UTF8

@"
Cold Tweaks benchmark comparison
Average FPS: $($baseline.AverageFPS) -> $($optimized.AverageFPS) ($averageChange%)
1% low FPS: $($baseline.OnePercentLowFPS) -> $($optimized.OnePercentLowFPS) ($lowChange%)
P99 frametime: $($baseline.P99FrameTimeMs) ms -> $($optimized.P99FrameTimeMs) ms ($p99Change%)
Frametime deviation: $($baseline.FrameTimeStdDevMs) ms -> $($optimized.FrameTimeStdDevMs) ms ($deviationChange%)
FPS verdict: $fpsVerdict
Smoothness verdict: $smoothVerdict
"@ | Set-Content -LiteralPath $textPath -Encoding UTF8

Write-Host ""
Write-Host "Cold Tweaks benchmark comparison"
Write-Host ("Average FPS       : {0} -> {1} ({2}%)" -f $baseline.AverageFPS, $optimized.AverageFPS, $averageChange)
Write-Host ("1% low FPS        : {0} -> {1} ({2}%)" -f $baseline.OnePercentLowFPS, $optimized.OnePercentLowFPS, $lowChange)
Write-Host ("P99 frametime     : {0} ms -> {1} ms ({2}%)" -f $baseline.P99FrameTimeMs, $optimized.P99FrameTimeMs, $p99Change)
Write-Host ("FPS verdict       : {0}" -f $fpsVerdict)
Write-Host ("Smoothness verdict: {0}" -f $smoothVerdict)
Write-Host ""
Write-Host ("Saved: {0}" -f $jsonPath)
