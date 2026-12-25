<#
.SYNOPSIS
    Universal, hardware-agnostic Windows 11 performance & low-latency optimizer.
    Auto-detects RAM size, active Ethernet adapter, PCI devices (MSI), and mixed-Hz monitors.
    Every tweak is documented in docs/TWEAKS-EXPLAINED.md and reversible via Rollback.ps1.
#>
param(
    [switch]$DisableIPv6,
    [switch]$DisableMPO,
    [switch]$SkipServices,
    [switch]$SkipInputQueue
)
$ErrorActionPreference = 'Continue'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { throw "Run Optimize.ps1 as Administrator." }

function Set-RegDword($path, $name, [uint32]$val) {
    # Use reg.exe to support 0xFFFFFFFF without PS 5.1 Int32 overflow
    $hex = '0x{0:X8}' -f $val
    & reg.exe add $path /v $name /t REG_DWORD /d $hex /f | Out-Null
}

function Set-RegStr($path, $name, [string]$val) {
    & reg.exe add $path /v $name /t REG_SZ /d $val /f | Out-Null
}

# Hardware detection
$ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
Add-Type -AssemblyName System.Windows.Forms -EA SilentlyContinue
$hzList = @()
try {
    $vids = Get-CimInstance Win32_VideoController | Where-Object { $_.CurrentRefreshRate -gt 0 }
    $hzList = @($vids | Select-Object -ExpandProperty CurrentRefreshRate -Unique)
} catch {}
$hasMixedHz = ($hzList.Count -gt 1)

Write-Host "=== Detected: ${ramGb} GB RAM | Monitor Hz: $($hzList -join ', ') ===" -ForegroundColor Cyan

# 1. Power Plan: Duplicate & activate Ultimate Performance (fallback: High Performance)
Write-Host "[1/8] Power Plan..." -ForegroundColor Green
$plans = powercfg /list
if ($plans -notmatch 'Ultimate Performance|Ultimative Leistung') {
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null
}
$upLine = (powercfg /list) | Where-Object { $_ -match 'Ultimate Performance|Ultimative Leistung' } | Select-Object -First 1
if ($upLine -and $upLine -match '([0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12})') {
    $guid = $Matches[1]
    powercfg /setactive $guid | Out-Null
    Write-Host "      Activated Ultimate Performance ($guid)"
} else {
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
    Write-Host "      Activated High Performance (fallback)"
}
# Ensure PCIe ASPM off & USB Selective Suspend off on active scheme
powercfg /setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
powercfg /setactive SCHEME_CURRENT | Out-Null

# 2. MMCSS, Kernel, Timer, HAGS, optional RAM-gated tweaks
Write-Host "[2/8] MMCSS / Kernel / Timer / HAGS..." -ForegroundColor Green
$mm = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
Set-RegDword $mm 'NetworkThrottlingIndex' 0xFFFFFFFF
Set-RegDword $mm 'SystemResponsiveness'   0
$gm = "$mm\Tasks\Games"
Set-RegDword $gm 'GPU Priority'        8
Set-RegDword $gm 'Priority'            6
Set-RegStr   $gm 'Scheduling Category' 'High'
Set-RegStr   $gm 'SFIO Priority'       'High'
Set-RegDword 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel' 'GlobalTimerResolutionRequests' 1
Set-RegDword 'HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl'        'Win32PrioritySeparation'       38
Set-RegDword 'HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'        'HwSchMode'                     2

if ($ramGb -ge 16) {
    Set-RegDword 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' 'DisablePagingExecutive' 1
    fsutil behavior set memoryusage 2 | Out-Null
    Write-Host "      RAM >= 16 GB: DisablePagingExecutive=1, fsutil memoryusage=2"
} else {
    Write-Host "      RAM < 16 GB: skipped DisablePagingExecutive & memoryusage=2" -ForegroundColor Yellow
}

if ($DisableMPO -or $hasMixedHz) {
    Set-RegDword 'HKLM\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode' 5
    Write-Host "      MPO disabled (OverlayTestMode=5) for mixed-Hz / explicit flag"
}

# 3. BCD Timer (do NOT force HPET!)
Write-Host "[3/8] BCD Timer (disabledynamictick=Yes, no forced HPET)..." -ForegroundColor Green
bcdedit /set disabledynamictick yes | Out-Null
bcdedit /deletevalue useplatformclock 2>$null | Out-Null

# 4. MSI Mode & High Interrupt Priority on PCI GPU, NIC, NVMe, SATA (MSI on USB xHCI too)
Write-Host "[4/8] MSI Mode & Interrupt Priority..." -ForegroundColor Green
$pciDevs = Get-CimInstance Win32_PnPEntity | Where-Object {
    $_.DeviceID -like 'PCI\*' -and $_.PNPClass -in @('Display','Net','SCSIAdapter','HDC','USB')
}
$msiCount = 0
foreach ($d in $pciDevs) {
    $base = "HKLM\SYSTEM\CurrentControlSet\Enum\$($d.DeviceID)\Device Parameters\Interrupt Management"
    if (-not (Test-Path "Registry::$base")) { continue }
    Set-RegDword "$base\MessageSignaledInterruptProperties" 'MSISupported' 1
    if ($d.PNPClass -in @('Display','Net','SCSIAdapter','HDC')) {
        Set-RegDword "$base\Affinity Policy" 'DevicePriority' 3
    }
    $msiCount++
}
Write-Host "      Applied MSI (+ High Priority on GPU/NIC/Storage) to $msiCount PCI device(s)"

# 5. Disable Power Saving on USB / HID / Net devices
Write-Host "[5/8] Disabling USB/HID/NIC Power Saving..." -ForegroundColor Green
$psCount = 0
Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -EA SilentlyContinue | ForEach-Object {
    if ($_.Enable) {
        $id = $_.InstanceName -replace '_0$',''
        $pnp = Get-PnpDevice -InstanceId $id -EA SilentlyContinue
        if ($pnp -and $pnp.Class -in @('USB','HIDClass','Keyboard','Mouse','Net')) {
            try { $_.Enable = $false; Set-CimInstance -InputObject $_ -EA Stop; $psCount++ } catch {}
        }
    }
}
Write-Host "      Disabled MSPower_DeviceEnable on $psCount device(s)"

# 6. Network Adapter (vendor-neutral low-latency props) & TCP/IP
Write-Host "[6/8] Network Adapter & TCP Low-Latency..." -ForegroundColor Green
$ethAdapters = Get-NetAdapter -Physical -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and ($_.MediaType -match '802\.3' -or $_.Name -match 'Ethernet') }
$llProps = @('*EEE','*FlowControl','*IdleRestriction','*InterruptModeration','ITR','*GreenEthernet','*PowerSavingMode','*LsoV2IPv4','*LsoV2IPv6','*WakeOnMagicPacket','*WakeOnPattern','EEELinkAdvertisement','AdvancedEEE')
foreach ($nic in $ethAdapters) {
    $drvKey = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*" -EA SilentlyContinue |
              Where-Object { $_.NetCfgInstanceId -eq $nic.InterfaceGuid } | Select-Object -First 1
    if ($drvKey) {
        $regPath = $drvKey.PSPath -replace '^Microsoft\.PowerShell\.Core\\Registry::',''
        Set-RegDword $regPath 'PnPCapabilities' 24
    }
    $props = Get-NetAdapterAdvancedProperty -Name $nic.Name -EA SilentlyContinue
    foreach ($p in $props) {
        if ($llProps -contains $p.RegistryKeyword) {
            try { Set-NetAdapterAdvancedProperty -Name $nic.Name -RegistryKeyword $p.RegistryKeyword -RegistryValue 0 -NoRestart -EA Stop } catch {}
        }
    }
    # Keep RSS enabled, disable RSC
    try { Disable-NetAdapterRsc -Name $nic.Name -EA SilentlyContinue } catch {}
    try { Enable-NetAdapterRss  -Name $nic.Name -EA SilentlyContinue } catch {}
    if ($DisableIPv6) {
        Disable-NetAdapterBinding -Name $nic.Name -ComponentID ms_tcpip6 -EA SilentlyContinue
        Write-Host "      IPv6 disabled on $($nic.Name)"
    }
    # Nagle off per interface
    $ifPath = "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($nic.InterfaceGuid)"
    Set-RegDword $ifPath 'TcpAckFrequency' 1
    Set-RegDword $ifPath 'TCPNoDelay'      1
    Set-RegDword $ifPath 'TcpDelAckTicks'  0
    Write-Host "      Tuned $($nic.Name) ($($nic.InterfaceDescription))"
}

# 7. Safe telemetry / background services reduction
if (-not $SkipServices) {
    Write-Host "[7/8] Disabling safe background telemetry/overhead services..." -ForegroundColor Green
    foreach ($svc in @('DiagTrack','lfsvc','MapsBroker','WerSvc','SysMain','DPS','PcaSvc')) {
        if (Get-Service -Name $svc -EA SilentlyContinue) {
            Stop-Service -Name $svc -Force -EA SilentlyContinue
            Set-Service -Name $svc -StartupType Disabled -EA SilentlyContinue
        }
    }
} else {
    Write-Host "[7/8] Services skipped (-SkipServices)" -ForegroundColor Yellow
}

# 8. Input, GameDVR off, GameMode on, UI latency
Write-Host "[8/8] Input / GameDVR / GameMode / UI..." -ForegroundColor Green
Set-RegStr 'HKCU\Control Panel\Mouse' 'MouseSpeed'      '0'
Set-RegStr 'HKCU\Control Panel\Mouse' 'MouseThreshold1' '0'
Set-RegStr 'HKCU\Control Panel\Mouse' 'MouseThreshold2' '0'
Set-RegStr 'HKCU\Control Panel\Keyboard' 'KeyboardDelay' '0'
Set-RegStr 'HKCU\Control Panel\Keyboard' 'KeyboardSpeed' '31'
Set-RegStr 'HKCU\Control Panel\Desktop'  'MenuShowDelay' '0'
Set-RegStr 'HKCU\Control Panel\Desktop'  'AutoEndTasks'  '1'
Set-RegStr 'HKCU\Control Panel\Desktop'  'HungAppTimeout'    '2000'
Set-RegStr 'HKCU\Control Panel\Desktop'  'WaitToKillAppTimeout' '2000'
if (-not $SkipInputQueue) {
    Set-RegDword 'HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters' 'MouseDataQueueSize'    32
    Set-RegDword 'HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters' 'KeyboardDataQueueSize' 32
}
Set-RegDword 'HKCU\System\GameConfigStore' 'GameDVR_Enabled' 0
Set-RegDword 'HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0
Set-RegDword 'HKCU\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1
Set-RegDword 'HKCU\Software\Microsoft\GameBar' 'AllowAutoGameMode'   1

Write-Host "`n[DONE] Universal optimization applied. Reboot once to activate all changes." -ForegroundColor Green
