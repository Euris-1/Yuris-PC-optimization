param(
    [switch]$NoBrowser,
    [string]$SafeDirOverride,
    [int]$Port = 57860
)

$ErrorActionPreference = "Stop"

$appDir = $PSScriptRoot
$safeDir = if ($SafeDirOverride) {
    Resolve-Path -LiteralPath $SafeDirOverride
} else {
    Resolve-Path (Join-Path $appDir "..\_Recommended Safe Tweaks")
}
$port = $Port
$token = [guid]::NewGuid().ToString("N")
$prefix = "http://127.0.0.1:$port/"

$actions = @{
    "apply-safe" = @{
        File = Join-Path $safeDir "1 Apply Safe Windows Gaming Tweaks.bat"
        Admin = $true
    }
    "install-config" = @{
        File = Join-Path $safeDir "2 Install Fortnite Optimized Config.bat"
        Admin = $false
    }
    "verify" = @{
        File = Join-Path $safeDir "6 Verify Tweaks Installed.bat"
        Admin = $false
    }
    "aim-input" = @{
        File = Join-Path $safeDir "10 Apply Aim Input Optimizer.bat"
        Admin = $true
    }
    "audit" = @{
        File = Join-Path $safeDir "7 Audit Processes For Gaming.bat"
        Admin = $false
    }
    "ai-optimizer" = @{
        File = Join-Path $safeDir "12 Start AI Gaming Optimizer.bat"
        Admin = $true
    }
    "network-restore" = @{
        File = Join-Path $safeDir "14 Restore Network Defaults.bat"
        Admin = $true
    }
    "danger-scan" = @{
        File = Join-Path $safeDir "15 Danger Scan.bat"
        Admin = $false
    }
    "danger-clean" = @{
        File = Join-Path $safeDir "16 Clean Dangerous Tweaks.bat"
        Admin = $true
    }
    "restore-session" = @{
        File = Join-Path $safeDir "20 Emergency Smoothness Recovery.bat"
        Admin = $true
    }
    "benchmark-baseline" = @{
        File = Join-Path $safeDir "17 Capture Baseline Benchmark.bat"
        Admin = $true
    }
    "benchmark-optimized" = @{
        File = Join-Path $safeDir "18 Capture Optimized Benchmark.bat"
        Admin = $true
    }
    "benchmark-compare" = @{
        File = Join-Path $safeDir "19 Compare Fortnite Benchmarks.bat"
        Admin = $false
    }
    "revert-safe" = @{
        File = Join-Path $safeDir "3 Revert Safe Windows Gaming Tweaks.bat"
        Admin = $true
    }
}

function Send-Text {
    param($Context, [int]$StatusCode, [string]$Text, [string]$ContentType = "text/plain")
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
    $Context.Response.StatusCode = $StatusCode
    $Context.Response.ContentType = "$ContentType; charset=utf-8"
    $Context.Response.ContentLength64 = $bytes.Length
    $Context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $Context.Response.Close()
}

function Send-File {
    param($Context, [string]$Path)
    if (!(Test-Path -LiteralPath $Path)) {
        Send-Text $Context 404 "Not found"
        return
    }

    $extension = [IO.Path]::GetExtension($Path).ToLowerInvariant()
    $contentType = switch ($extension) {
        ".html" { "text/html" }
        ".css" { "text/css" }
        ".js" { "application/javascript" }
        default { "application/octet-stream" }
    }

    $bytes = [IO.File]::ReadAllBytes($Path)
    $Context.Response.StatusCode = 200
    $Context.Response.ContentType = $contentType
    $Context.Response.ContentLength64 = $bytes.Length
    $Context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $Context.Response.Close()
}

function Is-TokenValid {
    param($Context)
    return $Context.Request.QueryString["token"] -eq $token
}

$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add($prefix)

try {
    $listener.Start()
} catch {
    Write-Host "Could not start the local server on $prefix"
    Write-Host $_.Exception.Message
    exit 1
}

$url = "${prefix}index.html?token=$token"
Write-Host ""
Write-Host "Cold Tweaks Control Center is running locally:"
Write-Host $url
Write-Host ""
Write-Host "This server only listens on 127.0.0.1 and only runs whitelisted tweak scripts."
Write-Host ("Loaded actions: " + (($actions.Keys | Sort-Object) -join ", "))
Write-Host "Close this window to stop the control center."
Write-Host ""
if (-not $NoBrowser) {
    Start-Process $url
}

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $path = [Uri]::UnescapeDataString($context.Request.Url.AbsolutePath.TrimStart("/"))

        if ($path -eq "" -or $path -eq "/") {
            $path = "index.html"
        }

        if ($path -eq "api/benchmark") {
            if (!(Is-TokenValid $context)) {
                Send-Text $context 403 "Invalid token"
                continue
            }

            $comparisonPath = Join-Path $safeDir "Reports\Benchmarks\comparison-latest.json"
            if (!(Test-Path -LiteralPath $comparisonPath)) {
                $payload = [pscustomobject]@{
                    available = $false
                    message = "Capture baseline and optimized runs, then compare them."
                } | ConvertTo-Json -Compress
                Send-Text $context 404 $payload "application/json"
                continue
            }

            $comparison = Get-Content -Raw -LiteralPath $comparisonPath | ConvertFrom-Json
            $payload = [pscustomobject]@{
                available = $true
                data = $comparison
            } | ConvertTo-Json -Depth 6 -Compress
            Send-Text $context 200 $payload "application/json"
            continue
        }
        if ($path -like "api/run/*") {
            if (!(Is-TokenValid $context)) {
                Send-Text $context 403 "Invalid token"
                continue
            }

            $action = $path.Substring("api/run/".Length)
            if (!$actions.ContainsKey($action)) {
                Send-Text $context 404 "Unknown action"
                continue
            }

            $entry = $actions[$action]
            $file = [string]$entry.File
            if (!(Test-Path -LiteralPath $file)) {
                Send-Text $context 500 "Script missing: $file"
                continue
            }

            if ($entry.Admin) {
                Start-Process -FilePath "$env:ComSpec" -ArgumentList "/c `"$file`"" -Verb RunAs
            } else {
                Start-Process -FilePath $file -Verb open
            }
            Send-Text $context 200 "Launched $action"
            continue
        }

        if ($path.Contains("..")) {
            Send-Text $context 400 "Bad path"
            continue
        }

        $filePath = Join-Path $appDir $path
        Send-File $context $filePath
    } catch {
        try {
            Send-Text $context 500 $_.Exception.Message
        } catch {
        }
    }
}

