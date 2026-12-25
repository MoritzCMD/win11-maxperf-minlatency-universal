<#
.SYNOPSIS
    Universal 60-second PresentMon frame-time benchmark for ANY Windows game.
    Downloads official Intel PresentMon (latest x64) if not already present.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$ProcessName,
    [int]$Seconds = 60,
    [string]$OutDir = (Join-Path $env:USERPROFILE 'Agent\benchmarks')
)
$ErrorActionPreference = 'Stop'

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$pmExe = Get-Command PresentMon.exe -EA SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $pmExe) {
    $localPm = Join-Path $PSScriptRoot 'PresentMon.exe'
    if (Test-Path $localPm) {
        $pmExe = $localPm
    } else {
        Write-Host "Fetching latest Intel PresentMon from GitHub..." -ForegroundColor Cyan
        $rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/GameTechDev/PresentMon/releases/latest' -Headers @{ 'User-Agent' = 'PowerShell' }
        $asset = $rel.assets | Where-Object { $_.name -match 'PresentMon-.*-x64\.exe$' -and $_.name -notmatch 'Service' } | Select-Object -First 1
        if (-not $asset) { throw "Could not find PresentMon x64 executable in latest release." }
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $localPm -UseBasicParsing
        $pmExe = $localPm
        Write-Host "Downloaded $($asset.name) -> $pmExe" -ForegroundColor Green
    }
}

$exeName = if ($ProcessName -match '\.exe$') { $ProcessName } else { "$ProcessName.exe" }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$csv = Join-Path $OutDir ("{0}-{1}.csv" -f ($exeName -replace '\.exe$',''), $stamp)

Write-Host "=== Recording $exeName for ${Seconds}s -> $csv ===" -ForegroundColor Cyan
Write-Host "Switch into the game now (press Ctrl+C to abort early)." -ForegroundColor Yellow
& $pmExe -process_name $exeName -output_file $csv -timed $Seconds -terminate_after_timed -no_console_stats

if (-not (Test-Path $csv)) { Write-Host "[WARN] No CSV created (was $exeName running?)." -ForegroundColor Yellow; return }
$rows = Import-Csv $csv
if ($rows.Count -lt 10) { Write-Host "[WARN] Too few frames captured ($($rows.Count))." -ForegroundColor Yellow; return }

$ftCol = if ($rows[0].PSObject.Properties.Name -contains 'FrameTime') { 'FrameTime' } else { 'MsBetweenPresents' }
$fts = @($rows | ForEach-Object { [double]($_.$ftCol) } | Where-Object { $_ -gt 0 } | Sort-Object)
$avgFt = ($fts | Measure-Object -Average).Average
$avgFps = 1000.0 / $avgFt
$p99Ft = $fts[[int][Math]::Floor($fts.Count * 0.99)]
$p999Ft = $fts[[int][Math]::Floor($fts.Count * 0.999)]
$low1 = 1000.0 / $p99Ft
$low01 = 1000.0 / $p999Ft

Write-Host "`n=== Result: $exeName ($($fts.Count) frames) ===" -ForegroundColor Green
Write-Host ("  Avg FPS  : {0:N1}  ({1:N2} ms)" -f $avgFps, $avgFt)
Write-Host ("  1% Low   : {0:N1}  ({1:N2} ms)" -f $low1, $p99Ft)
Write-Host ("  0.1% Low : {0:N1}  ({1:N2} ms)" -f $low01, $p999Ft)
Write-Host "  CSV      : $csv"
