# Vibe Coding Prompt Templates

Standalone-Prompts für Chats außerhalb von Antigravity, abgeglichen mit den Regeln in `skills/`.

## Python-Prompt-Template 🐍

Ein Prompt-Template, um mit der Entwicklung eines Python-Skripts zu starten, das `python-project-standards` einhält.

```markdown
Erstelle eine Python-Datei mit dem Namen "[Dateiname].py".

Das Skript soll folgende Aufgabe lösen: [Beschreibung der Aufgabe, z.B. "Daten von einer API abrufen, in JSON-Format parsen und in eine CSV-Datei schreiben"].

Berücksichtige dabei die folgenden Best Practices:
- **Abhängigkeiten (`uv` & PEP 723)**: Deklariere Abhängigkeiten direkt im PEP-723-Metadata-Block (`# /// script`), damit das Skript per `uv run` isoliert ausführbar ist.
- **Sprache & Struktur**: Formuliere Bezeichner, Kommentare und Docstrings auf Englisch; beginne mit einem Modul-Docstring und nutze `UPPER_CASE` für Konstanten.
- **Imports**: Organisiere Imports in drei Gruppen: Standardbibliothek, Drittanbieter, lokale Module.
- **Pfade**: Verwende `pathlib.Path` statt String-Verkettung.
- **Type Hints & Docstrings**: Versehe alle Funktionen, Klassen und Methoden mit Type Hints sowie Sphinx-Docstrings (`:param ...:`, `:return:`).
- **Logging & Fehlerbehandlung**: Nutze `logging` statt `print()` und fange spezifische Exceptions ab (keine Secrets in Logs).
- **Konfiguration & Secrets**: Lade Konfiguration zentral und typisiert über Umgebungsvariablen / `.env` (stelle eine `.env.example` bereit, niemals Secrets hartcodieren).
- **Ausführungsschutz**: Kapsele die Hauptlogik in `main() -> int` und rufe sie über `if __name__ == "__main__": raise SystemExit(main())` auf.
```

## PowerShell-Prompt-Template 💻

Ein Prompt-Template für PowerShell-Skripte nach `powershell-scripting-standards` (PS 5.1 & 7+ kompatibel).

```markdown
Erstelle ein PowerShell-Skript mit dem Namen "[Dateiname].ps1".

Das Skript soll folgende Aufgabe lösen: [Beschreibung der Aufgabe, z.B. "Prüfen, ob ein bestimmter Windows-Dienst läuft, und ihn neu starten, falls nicht"].

Berücksichtige dabei die folgenden Best Practices:
- **Hilfe & Parameter**: Beginne mit Comment-Based Help (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`), `[CmdletBinding()]` (bei ändernden Aktionen mit `SupportsShouldProcess`) und typisiertem `param(...)`-Block.
- **Strict Mode & Fehlerstopp**: Setze `Set-StrictMode -Version Latest` und `$ErrorActionPreference = 'Stop'`.
- **Sprache & Benennung**: Formuliere Bezeichner, Parameter und Kommentare auf Englisch; Funktionen folgen dem `Verb-Noun`-Schema mit genehmigten Verben (`Get-Verb`).
- **PS 5.1 & 7+ Kompatibilität**: Verwende keine PS-7-exklusiven Operatoren (`??`, `?:`, `&&`, `||`).
- **Fehlerbehandlung & Externe Tools**: Nutze `try...catch` mit `throw` und prüfe nach Aufrufen externer Programme zwingend `$LASTEXITCODE -ne 0`.
- **Pfade & Sicherheit**: Nutze `Join-Path`/`Split-Path` und `-LiteralPath`; prüfe vor rekursivem Löschen auf `ReparsePoint` (Junctions/Symlinks) und hartcodiere keine Secrets.
- **Saubere Streams**: Nutze `Write-Information`/`Write-Verbose` statt `Write-Host` und gib strukturierte Ergebnisse als `[PSCustomObject]` aus.
```

## Batch-Prompt-Template 🖥️

Ein Template, um ein robustes Batch-Skript für Windows-Umgebungen zu generieren.

```markdown
Erstelle ein Batch-Skript für Windows mit dem Namen "[Dateiname].bat".

Das Skript soll folgende Aufgabe lösen: [Beschreibung der Aufgabe, z.B. "Ein Verzeichnis mit all seinen Unterordnern und Dateien löschen, die älter als 30 Tage sind"].

Berücksichtige die folgenden Best Practices:
- **Kopfzeile & Sprache**: Beginne mit `rem`-Kommentaren (Name, Autor, Version, Zweck) und halte Kommentare sowie Variablennamen auf Englisch.
- **Konfiguration**: Setze `@echo off` und `setlocal enableextensions enabledelayedexpansion`; definiere Variablen sicher mit `set "VAR=Wert"` (ohne verschachtelte Anführungszeichen).
- **Robuste Pfade**: Verwende relative Pfade (`%~dp0`, `%~nx0`) und setze Pfade bei der Verwendung in Anführungszeichen.
- **Fehlerprüfung & Exit-Codes**: Prüfe `if errorlevel 1` nach kritischen Befehlen und beende sauber mit `endlocal` und `exit /b 0` (Erfolg) bzw. `exit /b 1` (Fehler).
- **Subroutinen & Logging**: Platziere Subroutinen (z.B. `:LogMessage`) nach den Exit-Handlern, um ungewolltes Durchlaufen zu verhindern.
```
