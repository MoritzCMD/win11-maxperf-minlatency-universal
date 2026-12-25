<#
.SYNOPSIS
    Detects CPU, GPU, and active Ethernet adapter and guides STRICT driver install order:
    1) Chipset  ->  2) Ethernet (INF only, no bloat)  ->  3) GPU (clean install)  ->  4) Reboot
#>
param(
    [string]$LocalInfDir = ''
)
$ErrorActionPreference = 'Continue'

Write-Host "=== Hardware Detection ===" -ForegroundColor Cyan
$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
$board = Get-CimInstance Win32_BaseBoard | Select-Object -First 1
$gpus = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty Name
$nics = Get-NetAdapter -Physical -EA SilentlyContinue | Where-Object { $_.MediaType -match '802\.3' -or $_.Name -match 'Ethernet' }

Write-Host "CPU       : $cpu"
Write-Host "Mainboard : $($board.Manufacturer) $($board.Product)"
Write-Host "GPU(s)    : $($gpus -join ' | ')"
if ($nics) {
    foreach ($n in $nics) {
        Write-Host "NIC       : $($n.InterfaceDescription) [$($n.Name)] | Driver $($n.DriverVersion) ($($n.DriverDate))"
    }
}

Write-Host "`n=== Strict Driver Install Order ===" -ForegroundColor Green
Write-Host "  1. CHIPSET (always first — PPM, GPIO, SMBus, PCIe power)"
if ($cpu -match 'AMD') {
    Write-Host "     -> Detected AMD CPU. Install latest AMD Chipset Drivers (links\AMD Chipset (Latest).url)"
} elseif ($cpu -match 'Intel') {
    Write-Host "     -> Detected Intel CPU. Install latest Intel Chipset INF (links\Intel Chipset (Latest).url)"
} else {
    Write-Host "     -> Install vendor chipset drivers from your motherboard support page."
}

Write-Host "  2. ETHERNET (INF-only via pnputil — skip PROSet / Killer bloat suites!)"
Write-Host "     -> Extract only the Win11 x64 *.inf/*.sys/*.cat files, then run:"
Write-Host "        pnputil /add-driver <path\to\driver.inf> /install"
Write-Host "     -> Links: links\Intel Ethernet (Latest).url  |  links\Realtek Ethernet (Latest).url"

Write-Host "  3. GPU (clean install, strip telemetry if desired)"
foreach ($g in $gpus) {
    if ($g -match 'NVIDIA') { Write-Host "     -> NVIDIA detected: use NVCleanstall (Display Driver + optional PhysX only)." }
    elseif ($g -match 'AMD|Radeon') { Write-Host "     -> AMD GPU detected: Adrenalin 'Minimal' or 'Driver Only' install." }
    elseif ($g -match 'Intel|Arc') { Write-Host "     -> Intel GPU detected: latest Intel Arc / Graphics driver." }
}

Write-Host "  4. REBOOT before running Optimize.ps1!" -ForegroundColor Yellow

# Optional: install INF drivers from a user-supplied folder
if ($LocalInfDir -and (Test-Path $LocalInfDir)) {
    Write-Host "`n=== Installing local INF drivers from $LocalInfDir ===" -ForegroundColor Cyan
    Get-ChildItem $LocalInfDir -Filter '*.inf' -Recurse | ForEach-Object {
        Write-Host "pnputil /add-driver $($_.FullName) /install"
        pnputil /add-driver $_.FullName /install
    }
}

$open = (Read-Host "`nOpen official links folder in Explorer? (y/N)").Trim().ToUpper()
if ($open -eq 'Y') {
    $linksDir = Join-Path $PSScriptRoot 'links'
    if (Test-Path $linksDir) { Start-Process explorer.exe $linksDir }
}
