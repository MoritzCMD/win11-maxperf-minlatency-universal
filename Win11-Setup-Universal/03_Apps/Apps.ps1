<#
.SYNOPSIS
    Installs essential runtimes and lightweight optional tools via winget.
#>
param(
    [switch]$RuntimesOnly
)
$ErrorActionPreference = 'Continue'

$runtimes = @(
    @{ Id='Microsoft.VCRedist.2015+.x64'; Label='Visual C++ 2015-2022 x64' },
    @{ Id='Microsoft.VCRedist.2015+.x86'; Label='Visual C++ 2015-2022 x86' },
    @{ Id='Microsoft.DirectX';            Label='DirectX End-User Runtime' }
)

$optional = @(
    @{ Id='7zip.7zip';                    Label='7-Zip (Archiver & CPU Bench)' },
    @{ Id='ImputNet.Helium';              Label='Helium Browser (Minimal Chromium)' },
    @{ Id='REALiX.HWiNFO';                Label='HWiNFO64 (Sensors)' },
    @{ Id='Guru3D.Afterburner';           Label='MSI Afterburner (GPU OC/Curve)' },
    @{ Id='Guru3D.RTSS';                  Label='RivaTuner Statistics Server' },
    @{ Id='CharlesMilette.TranslucentTB'; Label='TranslucentTB (Glass Taskbar)' },
    @{ Id='Microsoft.Sysinternals.Autoruns'; Label='Sysinternals Autoruns' },
    @{ Id='Obsidian.Obsidian';            Label='Obsidian (Markdown Viewer)' },
    @{ Id='Geeks3D.FurMark.2';            Label='FurMark 2 (GPU Stress/Bench)' },
    @{ Id='PrimateLabs.Geekbench.6';      Label='Geekbench 6' }
)

function Install-Pkg($p) {
    Write-Host "  -> $($p.Label) [$($p.Id)]" -ForegroundColor Cyan
    winget install --id $p.Id --exact --source winget --accept-package-agreements --accept-source-agreements --silent
}

Write-Host "=== Installing core gaming runtimes ===" -ForegroundColor Green
foreach ($p in $runtimes) { Install-Pkg $p }

if ($RuntimesOnly) { return }

Write-Host "`n=== Optional lightweight tools ===" -ForegroundColor Green
for ($i = 0; $i -lt $optional.Count; $i++) {
    Write-Host ("  [{0}] {1} ({2})" -f ($i + 1), $optional[$i].Label, $optional[$i].Id)
}
$sel = (Read-Host "`nEnter numbers separated by commas, 'A' for all, or Enter to skip").Trim().ToUpper()
if (-not $sel) { return }
if ($sel -eq 'A') {
    foreach ($p in $optional) { Install-Pkg $p }
} else {
    foreach ($tok in ($sel -split ',')) {
        $idx = 0
        if ([int]::TryParse($tok.Trim(), [ref]$idx) -and $idx -ge 1 -and $idx -le $optional.Count) {
            Install-Pkg $optional[$idx - 1]
        }
    }
}
