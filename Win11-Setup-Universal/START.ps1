<#
.SYNOPSIS
    Universal Windows 11 Post-Install Toolkit (Max Performance & Min Latency).
    Primary starter (PowerShell). Double-click fallback: START_ALT.cmd.
#>
$ErrorActionPreference = 'Continue'

# Auto-elevate to Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "[!] Requesting Administrator privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$Host.UI.RawUI.WindowTitle = "Win11-Setup Universal | Max Performance & Min Latency"
$root = $PSScriptRoot

function Invoke-Step($rel) {
    $path = Join-Path $root $rel
    if (-not (Test-Path $path)) {
        Write-Host "[ERROR] Not found: $path" -ForegroundColor Red
        return
    }
    Write-Host "`n>>> Running $rel" -ForegroundColor Cyan
    & $path
}

while ($true) {
    Clear-Host
    Write-Host "==============================================================" -ForegroundColor DarkGray
    Write-Host "  Win11-Setup Universal  |  Max Performance & Min Latency" -ForegroundColor White
    Write-Host "==============================================================" -ForegroundColor DarkGray
    Write-Host "  [1] Drivers Checklist (Chipset -> LAN -> GPU + pnputil)"
    Write-Host "  [2] Performance & Low-Latency Tweaks (auto hardware check)"
    Write-Host "  [3] Apps & Runtimes (VC++, DX, tools via winget)"
    Write-Host "  [4] Taskbar Clean & Dark Mode Dialogs (optional)"
    Write-Host "  [5] Verify System State (read-only health check)"
    Write-Host "  [6] Benchmark Any Game (60s PresentMon)"
    Write-Host "--------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host "  [A] Run [2] + [4] + [5] (post-Windows-Update re-apply)"
    Write-Host "  [R] Rollback Performance Tweaks to Windows defaults"
    Write-Host "  [P] Create System Restore Point first (recommended)"
    Write-Host "  [Q] Quit"
    Write-Host "==============================================================" -ForegroundColor DarkGray
    $choice = (Read-Host "Select option").Trim().ToUpper()

    switch ($choice) {
        '1' { Invoke-Step '01_Drivers\Drivers-Checklist.ps1' }
        '2' { Invoke-Step '02_Performance\Optimize.ps1' }
        '3' { Invoke-Step '03_Apps\Apps.ps1' }
        '4' {
            Invoke-Step '04_Taskbar_UI\Taskbar-Clean.ps1'
            $dm = (Read-Host "Enable native Win11 dark dialogs via ViVeTool? (y/N)").Trim().ToUpper()
            if ($dm -eq 'Y') { Invoke-Step '04_Taskbar_UI\Dark-Dialogs.ps1' }
        }
        '5' { Invoke-Step '05_Verify_Bench\Verify.ps1' }
        '6' {
            $proc = (Read-Host "Game process name without .exe (e.g. bf6, cs2)").Trim()
            if ($proc) { & (Join-Path $root '05_Verify_Bench\Bench-Game.ps1') -ProcessName $proc }
        }
        'A' {
            Invoke-Step '02_Performance\Optimize.ps1'
            Invoke-Step '04_Taskbar_UI\Taskbar-Clean.ps1'
            Invoke-Step '05_Verify_Bench\Verify.ps1'
            Write-Host "`n[INFO] Reboot once for kernel/BCD/MPO/queue-size changes to take full effect." -ForegroundColor Yellow
        }
        'R' { Invoke-Step '02_Performance\Rollback.ps1' }
        'P' {
            try {
                Enable-ComputerRestore -Drive "$env:SystemDrive\" -EA SilentlyContinue
                Checkpoint-Computer -Description "Before Win11-Setup Universal" -RestorePointType MODIFY_SETTINGS
                Write-Host "[OK] Restore point created." -ForegroundColor Green
            } catch {
                Write-Host "[WARN] Could not create restore point: $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
        'Q' { exit }
        default { Write-Host "[!] Unknown option." -ForegroundColor Yellow }
    }
    Write-Host "`nPress Enter to return to menu..." -ForegroundColor DarkGray
    [void](Read-Host)
}
