function Get-ColdTweaksBenchmarkSummary {
    param(
        [Parameter(Mandatory)][string]$CsvPath,
        [Parameter(Mandatory)][ValidateSet("baseline", "optimized")][string]$Mode
    )

    $rows = @(Import-Csv -LiteralPath $CsvPath)
    if ($rows.Count -eq 0) {
        throw "PresentMon did not capture any frames."
    }

    $available = @($rows[0].PSObject.Properties.Name)
    $frameTimeColumn = @("MsBetweenDisplayChange", "MsBetweenPresents") |
        Where-Object { $available -contains $_ } |
        Select-Object -First 1

    if (-not $frameTimeColumn) {
        throw "No supported frametime column was found. Available columns: $($available -join ', ')"
    }

    $culture = [Globalization.CultureInfo]::InvariantCulture
    $styles = [Globalization.NumberStyles]::Float
    $values = New-Object 'System.Collections.Generic.List[double]'

    foreach ($row in $rows) {
        $value = 0.0
        if ([double]::TryParse([string]$row.$frameTimeColumn, $styles, $culture, [ref]$value) -and $value -gt 0 -and $value -lt 1000) {
            $values.Add($value)
        }
    }

    if ($values.Count -lt 120) {
        throw "Only $($values.Count) valid frames were captured. Capture at least several seconds of active gameplay."
    }

    $averageMs = ($values | Measure-Object -Average).Average
    $sortedAscending = @($values | Sort-Object)
    $worstCount = [math]::Max(1, [math]::Ceiling($values.Count * 0.01))
    $worstAverageMs = (@($values | Sort-Object -Descending | Select-Object -First $worstCount) | Measure-Object -Average).Average
    $p99Index = [math]::Min($sortedAscending.Count - 1, [math]::Floor(($sortedAscending.Count - 1) * 0.99))
    $p99Ms = $sortedAscending[$p99Index]

    $variance = 0.0
    foreach ($value in $values) {
        $variance += [math]::Pow($value - $averageMs, 2)
    }
    $stdDevMs = [math]::Sqrt($variance / $values.Count)

    [pscustomobject]@{
        Mode = $Mode
        CapturedAt = (Get-Date).ToString("o")
        SourceCsv = $CsvPath
        FrameTimeColumn = $frameTimeColumn
        Frames = $values.Count
        DurationSeconds = [math]::Round(($values | Measure-Object -Sum).Sum / 1000, 2)
        AverageFPS = [math]::Round(1000 / $averageMs, 2)
        OnePercentLowFPS = [math]::Round(1000 / $worstAverageMs, 2)
        AverageFrameTimeMs = [math]::Round($averageMs, 3)
        P99FrameTimeMs = [math]::Round($p99Ms, 3)
        FrameTimeStdDevMs = [math]::Round($stdDevMs, 3)
    }
}
