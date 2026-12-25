<#
.SYNOPSIS
    Reverts Optimize.ps1 tweaks cleanly back to Windows 11 defaults.
#>
$ErrorActionPreference = 'Continue'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { throw "Run Rollback.ps1 as Administrator." }

Write-Host "=== Reverting Optimize.ps1 to Windows 11 defaults ===" -ForegroundColor Cyan

# Power plan -> Balanced
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e | Out-Null

# MMCSS / Kernel / DWM
& reg.exe add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 10 /f | Out-Null
& reg.exe add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 20 /f | Out-Null
& reg.exe delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v GlobalTimerResolutionRequests /f 2>$null | Out-Null
& reg.exe add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v DisablePagingExecutive /t REG_DWORD /d 0 /f | Out-Null
& reg.exe add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 2 /f | Out-Null
& reg.exe delete "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v OverlayTestMode /f 2>$null | Out-Null
fsutil behavior set memoryusage 0 | Out-Null

# BCD
bcdedit /deletevalue disabledynamictick 2>$null | Out-Null

# Input queues (Windows default = 100)
& reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v MouseDataQueueSize /t REG_DWORD /d 100 /f | Out-Null
& reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" /v KeyboardDataQueueSize /t REG_DWORD /d 100 /f | Out-Null

# Network TCP / IPv6 / RSC
Get-NetAdapter -Physical -EA SilentlyContinue | ForEach-Object {
    Enable-NetAdapterRsc -Name $_.Name -EA SilentlyContinue
    Enable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -EA SilentlyContinue
    $ifPath = "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($_.InterfaceGuid)"
    & reg.exe delete $ifPath /v TcpAckFrequency /f 2>$null | Out-Null
    & reg.exe delete $ifPath /v TCPNoDelay      /f 2>$null | Out-Null
    & reg.exe delete $ifPath /v TcpDelAckTicks  /f 2>$null | Out-Null
}

# Services -> Automatic/Manual defaults
foreach ($svc in @('DiagTrack','DPS','PcaSvc','SysMain')) {
    Set-Service -Name $svc -StartupType Automatic -EA SilentlyContinue
}
foreach ($svc in @('lfsvc','MapsBroker','WerSvc')) {
    Set-Service -Name $svc -StartupType Manual -EA SilentlyContinue
}

# Mouse / Menu defaults
& reg.exe add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 1 /f | Out-Null
& reg.exe add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d 6 /f | Out-Null
& reg.exe add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d 10 /f | Out-Null
& reg.exe add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d 400 /f | Out-Null

Write-Host "[OK] Defaults restored. Reboot once to apply everything." -ForegroundColor Green
