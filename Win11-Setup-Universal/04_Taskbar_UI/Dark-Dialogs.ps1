<#
.SYNOPSIS
    Downloads official ViVeTool from GitHub and enables native Windows 11 25H2/26H2
    dark mode feature flags for Run dialog, Folder Options, and file dialogs (0% overhead).
#>
param(
    [switch]$Reset
)
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { throw "Run Dark-Dialogs.ps1 as Administrator." }

$dir = Join-Path $env:TEMP 'ViVeTool-Win11Setup'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$exe = Join-Path $dir 'ViVeTool.exe'

if (-not (Test-Path $exe)) {
    $rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/thebookisclosed/ViVe/releases/latest' -Headers @{ 'User-Agent' = 'PowerShell' }
    $asset = $rel.assets | Where-Object { $_.name -match 'IntelAmd\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw "Could not locate ViVeTool IntelAmd release zip." }
    $zip = Join-Path $dir $asset.name
    Write-Host "Downloading $($asset.name)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $dir -Force
    Remove-Item $zip -Force
}

if ($Reset) {
    & $exe /reset /id:57994323,58383338,59270880,59203365
    Write-Host "[OK] Dark dialog feature flags reset. Reboot to apply." -ForegroundColor Yellow
} else {
    & $exe /enable /id:57994323
    & $exe /enable /id:58383338,59270880,59203365 /priority:userpolicy
    & $exe /query /id:57994323,58383338,59270880,59203365
    Write-Host "`n[OK] Native dark dialog flags enabled. Reboot once to apply." -ForegroundColor Green
}
