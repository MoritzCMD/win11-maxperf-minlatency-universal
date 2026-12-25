# Power Plan Hinweise

`Optimize.ps1` aktiviert automatisch **Ultimate Performance** (Windows-eigenes GUID `e9a42b02-d5df-448d-aa00-03f14749eb61`, Fallback: *High Performance*) und deaktiviert **PCIe ASPM** sowie **USB Selective Suspend**.

- **Warum keine fremde `.pow`-Datei im Repo?**
  1. Fremde Power Plans passen oft nicht zu jeder CPU-Architektur (z. B. Intel Hybrid P/E-Cores vs. AMD Single-CCD X3D vs. Dual-CCD X3D).
  2. Keine binären Fremd-Exporte nötig — `powercfg` ist 100 % nativ, transparent und revisionssicher.
- **Tipp für AMD Dual-CCD X3D (7900X3D / 7950X3D / 9900X3D / 9950X3D):** Nutze *Ausbalanciert* (`Balanced`) mit aktuellem AMD Chipset Treiber + Game Bar, damit Windows 3D-V-Cache-CCD korrekt erkennt!
- **Tipp für Laptops:** Auf Akku wieder auf *Ausbalanciert* wechseln (spart Laufzeit & Hitze).
