<#
.SYNOPSIS
    Read-only universal health & low-latency verification report.
#>
$ErrorActionPreference = 'Continue'

Write-Host "=== System ===" -ForegroundColor Cyan
$os = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
Write-Host "OS          : $($os.DisplayVersion) (Build $($os.CurrentBuild).$($os.UBR))"
Write-Host "CPU / RAM   : $cpu | $ram GB"
Write-Host "Power Plan  : $(powercfg /getactivescheme)"
try { Write-Host "Secure Boot : $(Confirm-SecureBootUEFI)" } catch { Write-Host "Secure Boot : N/A" }
$vbs = (Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard -EA SilentlyContinue).VirtualizationBasedSecurityStatus
Write-Host "VBS Status  : $vbs (0 = Off)"

Write-Host "`n=== Kernel / MMCSS / DWM / Input ===" -ForegroundColor Cyan
$mm = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
$gm = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games'
$kn = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel' -EA SilentlyContinue
$mem = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -EA SilentlyContinue
$dwm = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -EA SilentlyContinue
$gfx = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -EA SilentlyContinue
$mq  = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters' -EA SilentlyContinue
$kq  = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters' -EA SilentlyContinue
Write-Host "NetThrottlingIndex : $($mm.NetworkThrottlingIndex) (expect 4294967295)"
Write-Host "SysResponsiveness  : $($mm.SystemResponsiveness) (expect 0)"
Write-Host "Games Task         : Prio=$($gm.Priority) GPU=$($gm.'GPU Priority') Sched=$($gm.'Scheduling Category') SFIO=$($gm.'SFIO Priority')"
Write-Host "GlobalTimerRes     : $($kn.GlobalTimerResolutionRequests)"
Write-Host "DisablePagingExec  : $($mem.DisablePagingExecutive)"
Write-Host "HAGS (HwSchMode)   : $($gfx.HwSchMode)"
Write-Host "MPO OverlayTestMode: $($dwm.OverlayTestMode) (5 = MPO Off)"
Write-Host "DataQueueSize      : Mouse=$($mq.MouseDataQueueSize) Kbd=$($kq.KeyboardDataQueueSize)"

Write-Host "`n=== BCD Timers ===" -ForegroundColor Cyan
bcdedit /enum '{current}' 2>$null | Select-String -Pattern 'disabledynamictick|useplatformclock|tscsyncpolicy'

Write-Host "`n=== MSI Mode & Interrupt Priority ===" -ForegroundColor Cyan
Get-CimInstance Win32_PnPEntity | Where-Object {
    $_.DeviceID -like 'PCI\*' -and $_.PNPClass -in @('Display','Net','SCSIAdapter','HDC','USB')
} | ForEach-Object {
    $mp = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($_.DeviceID)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    $ap = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($_.DeviceID)\Device Parameters\Interrupt Management\Affinity Policy"
    [PSCustomObject]@{
        Class = $_.PNPClass
        MSI   = (Get-ItemProperty $mp -Name MSISupported -EA SilentlyContinue).MSISupported
        Prio  = (Get-ItemProperty $ap -Name DevicePriority -EA SilentlyContinue).DevicePriority
        Name  = $_.Name
    }
} | Format-Table -AutoSize

Write-Host "=== Active Ethernet & Services ===" -ForegroundColor Cyan
Get-NetAdapter -Physical -EA SilentlyContinue | Where-Object Status -eq 'Up' | Select-Object Name, InterfaceDescription, LinkSpeed, DriverVersion | Format-Table -AutoSize
Get-Service -Name DiagTrack, lfsvc, MapsBroker, WerSvc, SysMain, DPS, PcaSvc -EA SilentlyContinue | Select-Object Name, Status, StartType | Format-Table -AutoSize
