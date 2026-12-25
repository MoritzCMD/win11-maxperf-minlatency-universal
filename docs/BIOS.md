# Phase 0 — Universelle BIOS-Checkliste

> Vor der Windows-Installation einmalig das BIOS aktualisieren und nur stabile Einstellungen aktivieren.

## Für AMD (AM4 / AM5, z. B. Ryzen X3D) & Intel (LGA1700 / LGA1851)

| Einstellung | Empfehlung | Warum? |
| :--- | :--- | :--- |
| **EXPO / XMP** | `Enabled` *(stabil getestet!)* | Höhere Bandbreite & niedrigere RAM-Latenz bringen oft **+5–15 % 1%-Lows** |
| **Above 4G Decoding + Resizable BAR (ReBAR)** | `Enabled` | Erlaubt der CPU direkten Zugriff auf den gesamten GPU-VRAM |
| **CSM (Legacy Boot)** | `Disabled` (reines UEFI) | Pflicht für ReBAR & Secure Boot, schnellerer Boot |
| **Secure Boot + TPM / fTPM** | `Enabled` | Pflicht für moderne Kernel-Anti-Cheats (EA Javelin, Vanguard, etc.) |
| **PBO (AMD) / Turbo Limits (Intel)** | *Optional / nach Kühlung* | Höherer konstanter Boost ohne unnötiges Power-Limit-Throttling |
| **Global C-States (AMD)** | `Enabled` *(meist besser bei X3D)* | Ermöglicht höheren Single-Core-Boost im thermischen Budget |
| **Memory Context Restore (AM5)** | `Enabled` *(falls stabil)* | Kürzere Boot-Zeit; bei Instabilität wieder `Auto`/`Disabled` |
| **Ungenutzte Onboard-Geräte** | Optional `Disabled` | Z. B. ungenutztes WLAN/BT/Serieller Port → weniger IRQs & Stromverbrauch |
| **Virtualization (SVM / VT-x)** | `Disabled` nur ohne VM/WSL2/VBS | Spart keinen großen Wert allein — entscheidend ist **VBS/Memory Integrity aus** im OS |
| **HPET (falls im BIOS vorhanden)** | `Disabled` oder `Default` | Unter modernem Windows 11 NICHT erzwingen — bremst sonst Timing & FPS |
| **Onboard RGB / Stealth Mode** | Nach Geschmack | Rein optisch |

> **Tipp:** Nach RAM-Timing-Änderungen immer kurz auf Stabilität testen (z. B. `TestMem5`, `y-cruncher`, `Karhu` oder `OCCT`). Ein einziger stiller RAM-Fehler ruiniert Frame-Times und crasht Spiele!
