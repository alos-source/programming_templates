# Erläuterung der Best Practices (PowerShell)

Abgeglichen mit dem Antigravity-Skill `powershell-scripting-standards`.

## Struktur, Parameter & Kompatibilität

- **Comment-Based Help (`<# ... #>`):** Am Anfang des Skripts stehen `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER` und `.EXAMPLE` (auf Englisch).
- **`[CmdletBinding()]` & `param(...)`:** Einstiegsskripte nutzen `[CmdletBinding()]` und typisierte Parameter (z. B. `[ValidateNotNullOrEmpty()]`, `[string]`).
- **Strict Mode & Fehlerstopp:** Jedes Skript beginnt nach `param(...)` mit `Set-StrictMode -Version Latest` und `$ErrorActionPreference = 'Stop'`.
- **Sprache & Benennung:** Bezeichner, Parameter und Kommentare sind auf Englisch formuliert; Funktionen folgen dem PowerShell-Schema `Verb-Noun` mit genehmigten Verben (`Get-Verb`).
- **PS 5.1 & PowerShell 7+ Kompatibilität:** Keine PS-7-exklusiven Operatoren (`??`, `?:`, `&&`, `||`) verwenden, wenn das Skript auch unter Windows PowerShell 5.1 laufen soll. Bei Umlauten in PS 5.1 auf kompatibles Encoding (UTF-8 mit BOM oder reines ASCII) achten.

## Fehlerbehandlung & Externe Prozesse

- **`try...catch` & `throw`:** Fehler sauber über `throw` oder `Write-Error ... -ErrorAction Continue` + `throw` melden statt stiller `catch {}`-Blöcke.
- **Exit-Codes externer Programme prüfen:** Nach Aufrufen nativer Executables (`git`, `dotnet`, `uv`, Installer) zwingend `$LASTEXITCODE -ne 0` prüfen und mit `throw` abbrechen, da `$ErrorActionPreference = 'Stop'` dort nicht automatisch greift.

## Pfade, Dateioperationen & Sicherheit

- **Sicheres Pfad-Handling:** Pfade immer über `Join-Path` / `Split-Path` zusammensetzen; bei Datei-Checks `-LiteralPath` bevorzugen, um Probleme mit Sonderzeichen (`[`, `]`) zu vermeiden.
- **Destruktive Operationen absichern:** Skripte, die löschen oder Systemänderungen vornehmen, unterstützen `[CmdletBinding(SupportsShouldProcess)]` (`$PSCmdlet.ShouldProcess(...)`) für `-WhatIf` und `-Confirm`.
- **Junctions & Symlinks:** Vor `Remove-Item -Recurse` immer auf `[System.IO.FileAttributes]::ReparsePoint` prüfen, um niemals den Inhalt verlinkter Zielordner zu löschen.
- **Keine Secrets im Skript:** Zugangsdaten niemals hartcodieren; über Umgebungsvariablen, `.env` (ignoriert in `.gitignore`) oder den Windows Credential Manager beziehen.

## Ausgaben & Nachverfolgbarkeit

- **Saubere Streams statt `Write-Host`:** Statusmeldungen über `Write-Information` oder `Write-Verbose` ausgeben und strukturierte Rückgabewerte als `[PSCustomObject]` in die Pipeline schreiben.
