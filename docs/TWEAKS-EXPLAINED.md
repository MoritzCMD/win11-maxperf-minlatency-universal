# Alle Tweaks erklärt & begründet

Jeder Eingriff in [`Optimize.ps1`](../Win11-Setup-Universal/02_Performance/Optimize.ps1) ist **bewusst gewählt**, **messbar sinnvoll** und per [`Rollback.ps1`](../Win11-Setup-Universal/02_Performance/Rollback.ps1) rückgängig machbar.

---

## Aktivierte Tweaks

| Tweak | Wert | Nutzen (Leistung / Latenz) | Risiko |
| :--- | :--- | :--- | :---: |
| **Power Plan** | *Ultimate Performance* (oder XOS/High) | Keine Energiespar-Drosselung, PCIe ASPM aus, USB Selective Suspend aus | Gering (+Idle-Watt) |
| **`NetworkThrottlingIndex`** | `0xFFFFFFFF` | Entfernt Windows' künstliche Paket-Drosselung (Default `10`) bei Multimedia/Audio | Keins |
| **`MMCSS\Tasks\Games`** | `Priority=6`, `GPU Priority=8`, `Scheduling=High`, `SFIO=High` | Priorisiert Render- & Game-Threads vor Hintergrundaufgaben | Keins |
| **`GlobalTimerResolutionRequests`** | `1` | Reaktiviert konsistente globale Timer-Auflösung unter Windows 11 24H2+ | Keins |
| **`DisablePagingExecutive`** | `1` *(nur bei `>= 16 GB RAM`)* | Hält Kernel & Treiber im RAM → keine Driver-Page-Faults | Keins bei >=16 GB |
| **`fsutil behavior set memoryusage`** | `2` *(nur bei `>= 16 GB RAM`)* | Größerer NTFS-Metadaten-Cache → schnellere Asset-Lookups | Keins bei >=16 GB |
| **`Win32PrioritySeparation`** | `0x26` (`38`) | Kurze, variable Quantums mit Vordergrund-Boost (guter Allrounder für Gaming) | Keins |
| **`HwSchMode` (HAGS)** | `2` | Hardware-Accelerated GPU Scheduling *(Pflicht für DLSS Frame Gen; vereinzelt testen)* | Gering |
| **`OverlayTestMode` (MPO aus)** | `5` *(nur per `-DisableMPO` / Mixed-Hz)* | Verhindert Ruckler/Blackscreens/Flicker bei **gemischten Bildwiederholraten** (z. B. 144 + 240 Hz) | Gering |
| **MSI Mode (`MSISupported=1`)** | `1` auf PCI GPU, NIC, NVMe, SATA, USB-xHCI | Message Signaled Interrupts statt langsamer Line-IRQs → niedrigere DPC-Latenz | Gering |
| **`DevicePriority`** | `3` (High) auf GPU, NIC, NVMe, SATA | Schnelleres IRQ-Scheduling für kritische Geräte *(NIC/USB bei Audio-Knacksern prüfen)* | Gering |
| **Interrupt-Affinität *(manuell / pro CPU)*** | `DevicePolicy=4` + `AssignmentSetOverride` | Isoliert GPU, USB-HID, USB-Audio & NIC-RSS von **Core 0** (OS/Game-Main-Thread) — immer individuell nach Kernzahl & USB-Topologie setzen! | Gering (Neustart nötig) |
| **USB/HID/NIC PowerSave aus** | `MSPower_DeviceEnable=False`, `PnPCapabilities=24` | Verhindert Aufwachlatenz & Polling-Jitter bei Maus, Tastatur, Audio, LAN | Keins (+Minimalstrom) |
| **NIC Low-Latency Properties** | `*EEE` / `EEELinkAdvertisement`, `*SelectiveSuspend`, `DMACoalescing`, `*FlowControl`, `*InterruptModeration`, `ITR`, `*LsoV2*` → `0` *(nur falls Treiber sie anbietet)* | Kein Packet-Coalescing, sofortige Zustellung von Game-Paketen. *Tipp Intel I225-V/I226-V (Win11 24H2+):* Bei Event `187` oder `100 Mbit/s`-Rückfällen den klassischen **NDIS 6.8 (`e2f.inf`)** statt NetAdapterCx (`e2fn.inf`) testen! | Gering (evtl. minimal mehr CPU bei 10 Gbps) |
| **TCP / RSC** | `TcpAckFrequency=1`, `TCPNoDelay=1`, `TcpDelAckTicks=0`, `RSC=disabled` | Kein Nagle-/Delayed-ACK-Lag auf TCP-Verbindungen | Keins |
| **IPv6 deaktivieren** | Optional per `-DisableIPv6` | Verhindert IPv6-Probe-Pakete im reinen IPv4-LAN *(nicht setzen, wenn Dual-Stack/IPv6 genutzt wird!)* | Situationsabhängig |
| **BCD Timer** | `disabledynamictick=Yes` | Gleichmäßigeres Tick-Verhalten unter Last; **kein** `useplatformclock=true` (HPET)! | Keins |
| **Dienste reduzieren** | `DiagTrack`, `lfsvc`, `MapsBroker`, `WerSvc`, optional `SysMain`/`DPS`/`PcaSvc` | Weniger Hintergrund-I/O, Interrupts & RAM-Druck *(Spooler bleibt an, falls Drucker genutzt wird!)* | Gering |
| **Input & UI** | Maus 1:1 raw (`0/0/0`), `KeyboardDelay=0`, `KeyboardSpeed=31`, `MenuShowDelay=0`, `Mouse/KeyboardDataQueueSize=32` | Direkter Input ohne Beschleunigung, kürzere Queue (sicher für High-Polling) | Keins |
| **GameDVR aus / GameMode an** | `GameDVR=0`, `AppCapture=0`, `AutoGameModeEnabled=1` | Kein Hintergrund-Recording-Overhead | Keins |

---

## Bewusst **NICHT** aktiviert (Sicherheit / Stabilität / Anti-Cheat)
- **`Write Cache Buffer Flushing` aus:** Datenverlustrisiko bei Stromausfall/Crash ohne USV.
- **Secure-Boot- / WHQL- / TPM-Bypässe:** Brechen moderne Anti-Cheats (EA Javelin, Vanguard, Faceit).
- **HPET erzwingen (`useplatformclock=true`):** Bremst moderne AMD- & Intel-CPUs nachweislich aus.
- **Globaler DLL-Injector für Spiele:** Risiko für Anti-Cheat-Konflikte & extra Frame-Time-Varianz.
- **`Network Adapter` blindly killing `RSS`:** RSS bleibt **aktiviert** (bessere Multi-Core-Paketverteilung!).
- **Blindes Deaktivieren von Windows Defender / Updates:** Auf einem Alltags-PC bewusst dem Nutzer überlassen.
