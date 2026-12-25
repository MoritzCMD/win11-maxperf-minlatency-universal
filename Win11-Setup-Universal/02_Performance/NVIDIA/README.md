# NVIDIA Profile Inspector — Universelles Profil

Offizieller Download: [`Orbmu2k/nvidiaProfileInspector`](https://github.com/Orbmu2k/nvidiaProfileInspector/releases/latest) *(siehe `.url`-Link in diesem Ordner)*.

## Import (mit Backup!)
```powershell
# 1. Backup deiner aktuellen DRS-Datenbank anlegen
Copy-Item "C:\ProgramData\NVIDIA Corporation\Drs\nvdrsdb*.bin" "$env:USERPROFILE\Desktop\" -Force

# 2. Universelles Basisprofil importieren
nvidiaProfileInspector.exe -silentImport ".\Universal_MaxPerf_MinLatency.nip"
```

## Enthaltene Settings (sicher, ohne GPU-ID-Lock-in)
- **Shader Cache:** `Unlimited` (`0xFFFFFFFF` — weniger Shader-Stutter)
- **Texture Filtering:** `High Performance` + *Trilinear/Aniso Optimization* + *Negative LOD Bias = Allow*
- **V-Sync:** `Force Off` · **Refresh Rate:** `Highest available` · **Frame Limiter:** `Off`
- **Low Latency:** `On` (`Pre-Rendered Frames = 1`; wird von In-Game **NVIDIA Reflex** automatisch übersteuert!)
- **Threaded Optimization:** `On` · **CUDA Force P2:** `Off` · **CUDA Sysmem Fallback:** `No Sysmem Fallback` · **Ansel:** `Off`

## Tipp: `Power Management` & `rBAR - Feature` pro Spiel!
Im **Base Profile** ist *Prefer maximum performance* bewusst **nicht** gesetzt, damit die GPU im Desktop-Idle sparsam & kühl heruntertaktet. Setze es gezielt im Profil deines jeweiligen Hauptspiels (z. B. `Battlefield 6`, `CS2`, `Valorant`)!
Für Spiele, deren Treiberprofil **Resizable BAR** nicht standardmäßig aktiviert (z. B. einzelne Titel oder neue Releases), kannst du im jeweiligen Spielprofil zusätzlich **`rBAR - Feature` (`SettingID 983226 = 1`)** setzen und anschließend per Benchmark prüfen, ob Avg-FPS / 1%-Lows steigen.

## Bewusst NICHT übernommen (aus Referenzprofilen wie `FR33THYFR33THY/Ultimate`)
- Keine hardcodierte fremde **`Preferred OpenGL GPU`**-ID (z. B. RTX-4090-ID `268410DE` auf anderen Karten!)
- Kein **`Anisotropic Filtering = 1x`** (macht schräge Texturen matschig für ~0,2 % FPS)
- Kein **`EnableGR535 = 0`** (Legacy-Sharpening-Override, unnötig/riskant mit neueren GPUs & DLSS)
