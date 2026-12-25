# Phase 1 — Saubere Windows-11- / XOS-ISO bauen

## Option A: Offizielle Stock-ISO (am einfachsten)
1. Offizielle Windows-11-ISO von Microsoft laden (`24H2` / `25H2` / `26H2`, `x64`).
2. Mit **Ventoy** oder **Rufus** auf USB bringen.
3. Nach der Installation direkt `Win11-Setup-Universal\START.ps1` ausführen.

## Option B: Schlanke XOS-ISO bauen (Fortgeschrittene)
Projekt: [`imribiy/XOS`](https://github.com/imribiy/XOS)

1. Offizielle Windows-11-ISO bereitstellen (Edition `Pro` empfohlen).
2. Mit dem offiziellen **XOS Toolkit** (in einer VM oder lokal) eine verschlankte ISO erstellen.
3. **WICHTIGER BUG-FIX — niemals `nul` als Benutzernamen verwenden!**
   Manche Vorlagen enthalten `<Name>nul</Name>` in `autounattend.xml`. **`nul`** ist unter Windows ein **reservierter DOS-Gerätename** (`CON`, `PRN`, `AUX`, `NUL`, `COM1`…) und verursacht kaputte Benutzerordner, fehlende Registry-Tweaks und fehlerhafte Tasks!
   Ersetze in `autounattend.xml` alle Vorkommen durch einen kurzen generischen Namen (z. B. `user`):
   ```bash
   sed -i -e 's|<Name>nul</Name>|<Name>user</Name>|g' \
          -e 's|<DisplayName>nul</DisplayName>|<DisplayName>user</DisplayName>|g' \
          -e 's|<Username>nul</Username>|<Username>user</Username>|g' \
          autounattend.xml
   ```
4. **Bootfähige ISO unter Linux sauber neu bauen (`xorriso`):**
   > **Achtung:** Nicht `-boot_image any replay/keep` auf Windows-ISOs verwenden — das kann den UEFI-El-Torito-Eintrag beschädigen!
   ```bash
   bsdtar -xf input.iso -C work_tree
   chmod -R u+w work_tree
   # Optional: Post-Install-Ordner ins ISO-Root legen
   cp -r Win11-Setup-Universal work_tree/_Win11-Setup
   cd work_tree
   xorriso -dev ../Win11-Custom.iso -compliance iso_9660_level=3 -add . -- \
     -boot_image any bin_path=/boot/etfsboot.com -boot_image any boot_info_table=on -boot_image any next \
     -boot_image any efi_path=/efi/microsoft/boot/efisys.bin \
     -volid "CCCOMA_X64FRE_EN-US_DV9" -commit
   ```
5. ISO per **SHA-256** verifizieren, bevor sie auf den Ventoy-Stick kopiert wird.
