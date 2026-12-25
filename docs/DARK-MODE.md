# Dark Mode für Legacy-Windows-11-Fenster (0 % Overhead)

Selbst mit `AppsUseLightTheme = 0` und `SystemUsesLightTheme = 0` bleiben unter Windows 11 viele klassische Dialoge (`Ausführen`, `Systemsteuerung`, `Geräte-Manager`, `Computerverwaltung`, `Datenträgerverwaltung`) hell.

## 1. Native Win11-Dark-Dialoge (`Ausführen`, Ordneroptionen, Datei-Dialoge)
Unter Windows 11 **25H2 / 26H2** enthält Microsoft bereits native Dark-Mode-Flags, die per [`thebookisclosed/ViVe`](https://github.com/thebookisclosed/ViVe) (**0 % Hintergrundlast, keine DLL-Injection!**) aktiviert werden können:
```powershell
.\Win11-Setup-Universal\04_Taskbar_UI\Dark-Dialogs.ps1
```
Rückgängig:
```powershell
ViVeTool.exe /reset /id:57994323,58383338,59270880,59203365
```

## 2. `Systemsteuerung` & Win32-Controls (`SecureUxTheme` — 0 Hintergrundprozesse)
1. **[`namazso/SecureUxTheme`](https://github.com/namazso/SecureUxTheme/releases/latest)** (`v4.x` MSI) installieren → **Secure Boot bleibt aktiv**, hängt sich nur in `winlogon.exe` ein (**0 % CPU, keine Injection in Spiele**).
2. Kompatibles dunkles `.msstyles`-Theme (z. B. aus [`Rectify11/Installer`](https://github.com/Rectify11/Installer) → `Resources/Themes/themes/` oder `niivu` auf DeviantArt) nach `C:\Windows\Resources\Themes\` legen.
   > **Wichtiger Fix für Win11 24H2 / 25H2 / 26H2:** Die ältere Rectify11-`shellstyle.dll` (`10.0.25136`) rendert die Systemsteuerung schwarz! Stattdessen die Windows-eigene `shellstyle.dll` (`C:\Windows\Resources\Themes\aero\Shell\NormalColor\`) ins Theme-`Shell\NormalColor\`-Verzeichnis übernehmen.
3. **1× neu starten**.
4. Unter **Einstellungen → Personalisierung → Designs** das Theme auswählen.

> **Ehrlicher Hinweis zu `mmc.exe` (`Geräte-Manager`, `Datenträgerverwaltung`):** Manche alten TreeView-/ListView-Inhaltsbereiche zeichnen selbst trotz `.msstyles` teilweise weiß. Wer das **unbedingt** komplett dunkel will, braucht ein Hook-Tool wie **Windhawk (`MMC Dark Mode`)** — dort unbedingt im **Whitelist-Modus** (`Exclusion=*`, `Inclusion=mmc.exe;explorer.exe`) betreiben, damit Spiele/Anti-Cheats unberührt bleiben.
