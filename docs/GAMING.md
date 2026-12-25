# Phase 6 — Universelle Gaming- & Benchmark-Checkliste

## 1. GPU-Treiber (Pro-Spiel-Profil)
- **NVIDIA (App / Control Panel / Profile Inspector):**
  - Fertige Vorlage: [`02_Performance/NVIDIA/Universal_MaxPerf_MinLatency.nip`](../Win11-Setup-Universal/02_Performance/NVIDIA/Universal_MaxPerf_MinLatency.nip) (+ [Anleitung](../Win11-Setup-Universal/02_Performance/NVIDIA/README.md))
  - *Power Management Mode:* `Prefer maximum performance` (**pro Spiel**, damit Desktop-Idle sparsam bleibt!)
  - *Shader Cache Size:* `10 GB` oder `Unlimited`
  - *Texture Filtering – Quality:* `High Performance`
  - *Low Latency Mode:* Auf `Default`/`Off` lassen, wenn das Spiel **NVIDIA Reflex** direkt unterstützt!
- **AMD Adrenalin:**
  - *Anti-Lag* (nur wenn kein In-Game Anti-Lag 2) · *Radeon Chill / Enhanced Sync* aus bei Competitives

## 2. In-Game Grundregeln (Max FPS / Min Input-Lag)
- **Display Mode:** `Exclusive Fullscreen` *(oder Borderless nur, wenn Spiel echtes Flip-Model / Optimizations for Windowed Games nutzt)*
- **V-Sync:** `Aus` *(außer bei G-Sync/FreeSync-Setup mit FPS-Cap `3–4 FPS` unter Max-Hz)*
- **Low Latency:** `NVIDIA Reflex On + Boost` bzw. `AMD Anti-Lag 2`
- **Frame Generation / Motion Blur / Depth of Field / Film Grain / Chromatic Aberration:** `Aus` *(Input-Lag & Bildschärfe)*
- **Future Frame Rendering / Pre-Rendered Frames:** `Aus` / `1`
- **CPU-Thread-Configs (z. B. Frostbite / BF6 `user.cfg`):** Nur echte physische Kerne für Main-Threads testen (`Thread.ProcessorCount` = physische Kerne), immer **mit PresentMon messen**, nicht raten!

## 3. Echte Frame-Time-Messung (`PresentMon`)
```powershell
# Beispiel: 60 Sekunden Messung für jedes Spiel (ohne .exe):
.\Win11-Setup-Universal\05_Verify_Bench\Bench-Game.ps1 -ProcessName "bf6" -Seconds 60
```
Misst objektiv: **Avg FPS**, **1% Low**, **0.1% Low**, **Frame-Time (ms)**, **GPU Busy** — CSV liegt unter `%USERPROFILE%\Agent\benchmarks\`.

## 4. Typischer A/B-Test-Workflow
1. Baseline messen (`Bench-Game.ps1`)
2. **Genau eine** Änderung vornehmen (z. B. GPU-OC, `user.cfg`, MPO aus, Reflex Boost)
3. Neu starten / selbe Szene **60 s** erneut messen
4. Nur behalten, was **1%-Lows, Avg-FPS oder Frame-Time-Konsistenz** wirklich verbessert!
