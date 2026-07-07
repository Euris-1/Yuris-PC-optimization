$ErrorActionPreference = "Stop"

if (Get-Process -Name "FortniteClient-Win64-Shipping" -ErrorAction SilentlyContinue) {
    Write-Host "Fortnite is running. Close the game completely before installing the config."
    Write-Host "Otherwise Fortnite will overwrite the new cap and input settings when it exits."
    exit 1
}

$source = Resolve-Path (Join-Path $PSScriptRoot "..\11 Fortnite Optimization\GameUserSettings_Optimized_2026.ini")
$targetDir = Join-Path $env:LOCALAPPDATA "FortniteGame\Saved\Config\WindowsClient"
$target = Join-Path $targetDir "GameUserSettings.ini"
$backupDir = Join-Path $PSScriptRoot ("Backups\" + (Get-Date -Format "yyyyMMdd-HHmmss"))

function Get-IniValues {
    param(
        [string]$Path,
        [string[]]$Keys
    )

    $values = @{}
    if (!(Test-Path -LiteralPath $Path)) {
        return $values
    }

    $keyLookup = @{}
    foreach ($key in $Keys) {
        $keyLookup[$key] = $true
    }

    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -match '^([^=]+)=(.*)$') {
            $key = $matches[1].Trim()
            if ($keyLookup.ContainsKey($key) -or $key -match '(?i)(refresh|frequency)') {
                $values[$key] = $matches[2]
            }
        }
    }

    return $values
}

function Set-IniValue {
    param(
        [string]$Text,
        [string]$Key,
        [string]$Value
    )

    $escapedKey = [regex]::Escape($Key)
    if ($Text -match "(?m)^$escapedKey=.*$") {
        return [regex]::Replace($Text, "(?m)^$escapedKey=.*$", "$Key=$Value")
    }

    return $Text.TrimEnd() + "`r`n$Key=$Value`r`n"
}

$displayKeysToPreserve = @(
    "FullscreenMode",
    "LastConfirmedFullscreenMode",
    "PreferredFullscreenMode",
    "ResolutionSizeX",
    "ResolutionSizeY",
    "LastUserConfirmedResolutionSizeX",
    "LastUserConfirmedResolutionSizeY",
    "DesiredScreenWidth",
    "DesiredScreenHeight",
    "LastUserConfirmedDesiredScreenWidth",
    "LastUserConfirmedDesiredScreenHeight",
    "PreferredRefreshRate",
    "LastConfirmedRefreshRate",
    "RefreshRate"
)

$preservedDisplayValues = Get-IniValues -Path $target -Keys $displayKeysToPreserve

$fpsCapInput = Read-Host "Enter a tested Fortnite FPS cap, or press Enter for 360 (use 360 first on a 360 Hz display; test higher caps only after frametime is stable)"
if ([string]::IsNullOrWhiteSpace($fpsCapInput)) {
    $fpsCap = 360 # Neutral default for high refresh
} elseif ($fpsCapInput -match "^\d+$" -and [int]$fpsCapInput -ge 30 -and [int]$fpsCapInput -le 1000) {
    $fpsCap = [int]$fpsCapInput
} else {
    Write-Host "Invalid FPS cap. Using an optimized default."
    $fpsCap = 360
}

if (!(Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
}

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

if (Test-Path $target) {
    Copy-Item -LiteralPath $target -Destination (Join-Path $backupDir "GameUserSettings.ini.bak") -Force
}

if (!(Test-Path -LiteralPath $target)) {
    Copy-Item -LiteralPath $source -Destination $target -Force
}

$configText = Get-Content -Raw -LiteralPath $target
foreach ($entry in $preservedDisplayValues.GetEnumerator()) {
    $configText = Set-IniValue -Text $configText -Key $entry.Key -Value $entry.Value
}

$configText = Set-IniValue -Text $configText -Key "FrameRateLimit" -Value ("{0}.000000" -f $fpsCap)
$configText = Set-IniValue -Text $configText -Key "bUseVSync" -Value "False"
$configText = Set-IniValue -Text $configText -Key "bUseDynamicResolution" -Value "False"
$configText = Set-IniValue -Text $configText -Key "bMotionBlur" -Value "False"
$configText = Set-IniValue -Text $configText -Key "bShowFPS" -Value "True"
Set-Content -LiteralPath $target -Value $configText -Encoding ASCII

Write-Host "Installed optimized Fortnite config:"
Write-Host $target
Write-Host ("FPS cap: {0}" -f $fpsCap)
if ($preservedDisplayValues.Count -gt 0) {
    Write-Host "Preserved your existing Fortnite display mode values."
} else {
    Write-Host "No previous Fortnite display mode values were found to preserve."
}
Write-Host ""
Write-Host "Backup folder:"
Write-Host $backupDir
Write-Host ""
Write-Host "Start Fortnite, check your resolution, refresh rate, frame cap, audio devices, and keybinds."
Write-Host "If Fortnite still shows an incorrect refresh, set Windows and Fortnite to your monitor's refresh rate once, then rerun this installer."
