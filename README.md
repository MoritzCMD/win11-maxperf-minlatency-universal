# Win11 Max Performance & Min Latency — Universal Edition

> Hardware-unabhängiges, reproduzierbares **End-to-End-Guide & PowerShell-Toolkit** für ein maximales Gaming- und Low-Latency-Windows-11-Setup — **für AMD & Intel, NVIDIA / AMD / Intel Arc**.

- **Maximale FPS & stabile 1%-Lows**
- **Minimale Frame-Times, Input- & Netzwerk-Latenz**
- **0 % Bloat, 100 % transparent & reversibel** (`Rollback.ps1` enthalten!)
- **Anti-Cheat-sicher:** Secure Boot bleibt aktiv, keine Kernel-Cheats, keine WHQL-Bypässe

---

## Ablauf (Phase 0 → Phase 6)

```mermaid
flowchart LR
    P0["0. BIOS\nXMP/EXPO · ReBAR · Secure Boot"] --> P1["1. Clean / XOS-ISO\nKein Bloat · Kein 'nul'-User"]
    P1 --> P2["2. Treiber-Reihenfolge\nChipset -> LAN -> GPU"]
    P2 --> P3["3. Leistung & Latenz\nPower · MMCSS · MSI · NIC · Input"]
    P3 --> P4["4. Apps & Runtimes\nVC++ · DX · Tools via winget"]
    P4 --> P5["5. Taskleiste & Dark Mode\nClean Tray · Win32 Dark"]
    P5 --> P6["6. Verify & PresentMon\nHealth-Check · Game-Bench"]
```

| Phase | Guide / Skript | Beschreibung |
| :--- | :--- | :--- |
| **0. BIOS** | [`docs/BIOS.md`](./docs/BIOS.md) | EXPO/XMP, Resizable BAR, PBO/Turbo, Secure Boot, fTPM |
| **1. ISO** | [`docs/ISO-BUILD.md`](./docs/ISO-BUILD.md) | Saubere Win11-/XOS-ISO erstellen (inkl. Fix für den `nul`-User-Bug!) |
| **2. Treiber** | [`01_Drivers/Drivers-Checklist.ps1`](./Win11-Setup-Universal/01_Drivers/Drivers-Checklist.ps1) | Erkennt CPU/GPU/NIC automatisch & liefert offizielle Links (**Chipset → LAN → GPU**) |
| **3. Tweaks** | [`02_Performance/Optimize.ps1`](./Win11-Setup-Universal/02_Performance/Optimize.ps1) · [`docs/TWEAKS-EXPLAINED.md`](./docs/TWEAKS-EXPLAINED.md) | Alle sicheren, messbaren Low-Latency-Tweaks mit **Begründung, Risiko & Rollback** |
| **4. Apps** | [`03_Apps/Apps.ps1`](./Win11-Setup-Universal/03_Apps/Apps.ps1) | Runtimes (`VC++`, `DirectX`) & schlanke Tools interaktiv via `winget` |
| **5. UI & Dark Mode** | [`04_Taskbar_UI/`](./Win11-Setup-Universal/04_Taskbar_UI) · [`docs/DARK-MODE.md`](./docs/DARK-MODE.md) | Minimal-Taskleiste, native Win11-Dark-Dialoge (`ViVeTool`) & `SecureUxTheme` |
| **6. Verify & Bench** | [`05_Verify_Bench/`](./Win11-Setup-Universal/05_Verify_Bench) · [`docs/GAMING.md`](./docs/GAMING.md) | Universelle Systemprüfung + 60-s-`PresentMon`-Benchmark für **jedes** Spiel |

---

## Schnellstart

```powershell
# PowerShell als Administrator öffnen:
Set-ExecutionPolicy -Scope Process Bypass -Force
.\Win11-Setup-Universal\START.ps1
```
> **Starter-Hinweis:** **`START.ps1`** ist der primäre Starter (nativ & mächtig). **`START_ALT.cmd`** ist die Doppelklick-Alternative (startet lediglich `START.ps1` als Admin).

---

## Design-Prinzipien
1. **Hardware-agnostisch:** Erkennt RAM-Größe (`>= 16 GB`), CPU-Hersteller (AMD/Intel), aktive LAN-Karte, GPU und gemischte Monitor-Hz automatisch.
2. **Kein blindes Deaktivieren:** Jeder Eingriff ist in [`docs/TWEAKS-EXPLAINED.md`](./docs/TWEAKS-EXPLAINED.md) begründet — inkl. bewusster Ausschlüsse (z. B. *Write Cache Buffer Flushing*, *Secure Boot Bypass*, *HPET erzwingen*).
3. **100 % reversibel:** [`02_Performance/Rollback.ps1`](./Win11-Setup-Universal/02_Performance/Rollback.ps1) setzt die Registry-/BCD-/Netzwerk-/Dienst-Änderungen sauber auf Windows-Defaults zurück.
4. **Rechtlich sauber:** Dieses Repo enthält **keine** Microsoft-/Treiber-/Spiel-Binaries, sondern ausschließlich eigene Skripte, Dokumentation und offizielle Download-Links.

---

## Lizenz
[MIT](./LICENSE) — Nutzung auf eigene Verantwortung. Vor größeren Änderungen empfiehlt sich ein Wiederherstellungspunkt (`Checkpoint-Computer`).

> **Inspirationen:** [`FR33THYFR33THY/Ultimate`](https://github.com/FR33THYFR33THY/Ultimate) · [`imribiy/XOS`](https://github.com/imribiy/XOS) · [`FSOS-X`](https://fsosx.com/) · [`namazso/SecureUxTheme`](https://github.com/namazso/SecureUxTheme) · [`thebookisclosed/ViVe`](https://github.com/thebookisclosed/ViVe)
