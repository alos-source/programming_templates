---
name: powershell-scripting-standards
description: Setzt PowerShell-Best-Practices für Windows-11-Automatisierung, Build-Skripte, Fehlerbehandlung, Parameter-Design, sichere Dateioperationen und PS-5.1/7-Kompatibilität um. Verwenden beim Erstellen, Refactoring oder Überprüfen von PowerShell-Skripten (.ps1) und -Modulen (.psm1) sowie vor Commits.
---

# PowerShell Scripting Standards Skill

Verwende diesen Skill beim Erstellen, Refactoring oder Überprüfen von PowerShell-Skripten (`.ps1`) und -Modulen (`.psm1`) für Build-Automatisierung, Packaging, Systemeinrichtung und administrative Aufgaben unter Windows 11.

## Wann anwenden

- Ein neues PowerShell-Skript (z. B. Build-, Release-, Setup- oder Wartungsskript) wird erstellt oder erweitert.
- Externe CLI-Tools (`git`, `dotnet`, `uv`, `pyinstaller`) werden automatisiert aufgerufen.
- Datei-, Registry- oder Verzeichnis-Junction-Operationen werden geskriptet.
- Vor Commits als Prüfung auf Robustheit, Encoding und Fehlerbehandlung.

## Prüfregeln (Must / Must-Not)

### 1. Struktur, Parameter & Kompatibilität

- **Strict Mode & Fehlerstopp:** Jedes Skript beginnt mit `Set-StrictMode -Version Latest` und `$ErrorActionPreference = "Stop"`.
- **Kommentarbasierte Hilfe & Parameter:** Einstiegsskripte nutzen `[CmdletBinding()]`, sauber typisierte `param(...)`-Blöcke sowie `.SYNOPSIS` / `.DESCRIPTION` / `.PARAMETER`.
- **Sprache & Benennung:** Bezeichner, Parameter und Kommentare auf Englisch formulieren; Funktionen folgen strikt dem PowerShell `Verb-Noun`-Schema mit genehmigten Verben (`Get-Verb`).
- **PS 5.1 & PowerShell 7+ Kompatibilität:** Keine PS-7-exklusiven Operatoren (`??`, `?:`, `&&`, `||`) verwenden, wenn das Skript auch unter vorinstalliertem Windows PowerShell 5.1 laufen soll. Bei Skripten mit Umlauten in PS 5.1 auf kompatibles Encoding (UTF-8 mit BOM oder reines ASCII) achten.

### 2. Fehlerbehandlung & Externe Prozesse

- **Exit-Codes externer Tools prüfen:** Nach Aufrufen nativer Programme (`git`, `dotnet`, `uv`, `cmd`, Installer) zwingend `$LASTEXITCODE -ne 0` abfangen und mit `throw` abbrechen – `$ErrorActionPreference = "Stop"` greift bei externen Executables nicht automatisch.
- **Saubere Exceptions:** Fehler mit klaren Meldungen über `throw` oder `Write-Error` melden statt stiller `catch {}`-Blöcke.

### 3. Pfade, Dateioperationen & Sicherheit

- **Pfad-Handling:** Pfade immer mit `Join-Path` oder `Split-Path` zusammensetzen statt mit String-Verkettung; bei Datei-Checks `-LiteralPath` bevorzugen, um Probleme mit Sonderzeichen (`[`, `]`) zu vermeiden.
- **Destruktive Operationen absichern:** Skripte, die Dateien löschen, überschreiben oder Systemänderungen vornehmen, unterstützen `[CmdletBinding(SupportsShouldProcess)]` (`$PSCmdlet.ShouldProcess(...)`), damit `-WhatIf` und `-Confirm` funktionieren.
- **Junctions & Symlinks:** Vor `Remove-Item -Recurse` immer prüfen, ob ein Ziel ein echter Symlink oder eine Directory-Junction ist (`$item.LinkType -in @('SymbolicLink', 'Junction')`), um niemals versehentlich den Inhalt des Zielordners zu löschen – nicht nur das rohe `ReparsePoint`-Attribut prüfen, da Cloud-Sync-Ordner wie SynologyDrive oder OneDrive reguläre Ordner ebenfalls als Cloud-ReparsePoint markieren.
- **Keine Secrets im Skript:** Zugangsdaten niemals hartcodieren; über Umgebungsvariablen, `.env` (ignoriert in `.gitignore`) oder den Windows Credential Manager beziehen.

### 4. Ausgaben & Nachverfolgbarkeit

- **Saubere Streams nutzen:** Statusmeldungen über `Write-Information` oder `Write-Verbose` ausgeben, strukturierte Rückgabewerte als `[PSCustomObject]` in die Pipeline schreiben statt formatierter Strings (`Format-Table` nur ganz am Ende für reine Konsolenanzeige).

## Wiederverwendbare Vorlage

- **Skript-Template (PS 5.1 & 7+ kompatibel):** [script-template.ps1](./resources/script-template.ps1) — enthält `Set-StrictMode`, `$ErrorActionPreference = 'Stop'`, `[CmdletBinding(SupportsShouldProcess)]`, `Invoke-NativeCommand` (`$LASTEXITCODE`-Prüfung) sowie `Test-ReparsePoint` / `Remove-PathSafely`.

## Prüfablauf (Workflow)

1. **Skript-Header & Parameter prüfen:** `Set-StrictMode`, `$ErrorActionPreference`, `[CmdletBinding()]`, `param(...)` und `.SYNOPSIS` kontrollieren.
2. **Prozess- & Pfad-Sicherheit prüfen:** Aufrufe externer Executables auf `$LASTEXITCODE`-Checks, Pfade auf `Join-Path`/`-LiteralPath` und Löschoperationen auf `ShouldProcess` sowie ReparsePoint-Schutz prüfen.
3. **Kompatibilität prüfen:** Auf PS-5.1/7-Fallstricke und Secret-Hygiene achten.
4. **Verifizieren:** Skript-Syntax (und falls verfügbar `Invoke-ScriptAnalyzer` oder einen `-WhatIf`-Trockenlauf) ausführen, um Laufzeit- oder Parserfehler auszuschließen.
5. **Kurzbericht ausgeben:** Geprüfte Stellen, behobene Schwachstellen und Testempfehlung (`-WhatIf`-Lauf) knapp zusammenfassen.
