<#
.SYNOPSIS
    Cleans Windows 11 taskbar bloat (search, widgets, task view, chat, copilot, bell)
    and collapses extra tray icons so only Clock / Network / Volume stay visible.
#>
$ErrorActionPreference = 'Continue'

function Set-D($path, $name, [int]$val) {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Type DWord -Value $val -Force
}

$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-D 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'SearchboxTaskbarMode' 0
Set-D $adv 'TaskbarDa'          0   # Widgets off
Set-D $adv 'ShowTaskViewButton' 0   # Task View off
Set-D $adv 'TaskbarMn'          0   # Chat off
Set-D $adv 'ShowCopilotButton'  0   # Copilot off
Set-D $adv 'TaskbarBadges'      0   # Notification badges off

# Notification bell & toasts off
Set-D 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer' 'ShowNotificationIcon' 0
Set-D 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'       'DisableNotificationCenter' 1
Set-D 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings' 'NOC_GLOBAL_SETTING_TOASTS_ENABLED' 1
Set-D 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications'      'ToastEnabled' 0

# Auto-hide tray overflow (manual unpromote)
Set-D 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer' 'EnableAutoTray' 1
$notify = 'HKCU:\Control Panel\NotifyIconSettings'
if (Test-Path $notify) {
    Get-ChildItem $notify -EA SilentlyContinue | ForEach-Object {
        Set-ItemProperty -Path $_.PSPath -Name 'IsPromoted' -Type DWord -Value 0 -Force -EA SilentlyContinue
    }
}

Write-Host "[OK] Taskbar cleaned. Restarting Explorer..." -ForegroundColor Green
Stop-Process -Name explorer -Force -EA SilentlyContinue
Start-Sleep -Seconds 2
if (-not (Get-Process explorer -EA SilentlyContinue)) { Start-Process explorer.exe }
