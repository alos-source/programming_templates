---
name: win11-build-packaging
description: Automatisiert und prüft Build-Versionierung, Git-Commit-Hash-Injektion, High-DPI-Manifeste und Desktop-Packaging für Windows-11-Apps (.NET WinUI 3/WPF und Python PySide6/Tkinter). Verwenden beim Einrichten, Ändern oder Prüfen von Build-Skripten, .csproj, PyInstaller-/Nuitka-Konfigurationen sowie vor Release- oder Test-Builds.
---

# Win11 Build & Packaging Skill

Verwende diesen Skill beim Einrichten, Aktualisieren oder Prüfen von Build-Skripten, Versions-Injektion, DPI-Manifesten und Auslieferungsartefakten (`.exe`, Installer, Bundles) für Windows-11-Desktop-Tools in .NET und Python.

## Wann anwenden

- Build-Skripte, `.csproj`-Dateien, PyInstaller-/Nuitka-Konfigurationen oder Release-Pipelines werden erstellt oder geändert.
- Build-Nummer, Versionsnummer oder Git-Commit-Hash sollen automatisch in die Anwendung einfließen, damit Statusleiste, Info-Dialog und Logs echte Werte zeigen.
- High-DPI-Skalierung (`PerMonitorV2` / Qt 6 / Tkinter) oder Packaging-Verhalten (Single-File, Abhängigkeiten, Zielordner) wird geprüft.
- Vor dem Erstellen eines Release- oder Test-Builds als verbindlicher Check.

## Prüfregeln (Must / Must-Not)

### 1. Deterministische Build-Metadaten (Keine hartcodierten Release-Werte)

- **Automatische Injektion:** Version, Build-Nummer, Build-Zeitstempel und Git-Commit-Hash (inkl. Dirty-Kennzeichen bei uncommitteten Änderungen) müssen beim Build generiert oder injiziert werden – nicht manuell im Quellcode gepflegt werden.
- **Fallback bei lokalem/unversioniertem Build:** Fehlt Git oder eine CI-Build-Nummer, muss ein sauberer, eindeutiger Fallback (z. B. `dev` / `local`) erzeugt werden, ohne den Build abzubrechen.
- **Kompatibilität zu `win11-desktop-ui-audit`:** Die erzeugten Metadaten müssen als strukturierte Werte für Statusleiste, „Systeminfo kopieren“ und Start-Log bereitstehen.
- **Stack-Konventionen:**
  - **.NET:** Versionen und `<SourceRevisionId>` / Git-Hash über MSBuild-Properties oder Build-Targets in Assembly-/Metadaten-Attribute schreiben.
  - **Python:** Generierte Build-Metadaten (z. B. `_build_info.py` oder Paket-Metadaten im Build-Schritt) beim Packaging einbinden; keine Secrets oder Build-Pfade mit sensitiven Daten einbacken.

### 2. Windows-11-High-DPI & Laufzeit-Konfiguration

- **High-DPI aktiv lassen:** In .NET `PerMonitorV2` im App-Manifest aktivieren; in Python/PySide6 High-DPI-Skalierung nicht deaktivieren und benötigte Qt-/Runtime-Ressourcen vollständig bündeln; in Python/Tkinter `PerMonitorV2` im Manifest oder `SetProcessDpiAwarenessContext(-4)` sicherstellen.
- **Saubere Trennung von Build- und Nutzerdaten:** Gebaute Binaries oder Installer dürfen keine benutzerspezifischen Konfigurations- oder Log-Dateien im Installations- oder Programmverzeichnis voraussetzen.

### 3. Reproduzierbares Packaging, Checksums & Release-Auslieferung

- **Nachvollziehbare Ausgabe:** Build-Artefakte müssen einem konkreten Commit und Build-Lauf zuordenbar sein. Versionierte Release-Artefakte in einem eigenen Versionsordner (`dist/v<version>/<AppName>-v<version>-win64.exe`) zusammen mit einer kollisionsfreien SHA-256-Prüfsumme (`<AppName>-v<version>-win64.exe.sha256`) ablegen.
- **Keine versteckten Abhängigkeiten:** Nach dem Packaging muss die Anwendung auch außerhalb der Entwicklungsumgebung (ohne aktives `venv` oder SDK) starten können (gebündelte Ressourcen in Python via `sys._MEIPASS` auflösen).
- **Keine Build- oder User-Secrets im Artefakt:** Code-Signing-Passwörter, Package-Tokens oder API-Keys ausschließlich über CI-Secret-Stores oder flüchtige Umgebungsvariablen zuführen (niemals committen oder in MSBuild-/Build-Logs ausgeben) und lokale `.env`- oder Nutzer-Konfigurationsdateien explizit vom Packaging (`.spec`, Nuitka, MSIX, ZIP) ausschließen.
- **Automatisierte GitHub Releases & Smoke-Test:** Für Tag-Releases (`v*`) CI-Workflows (`windows-latest`, `fetch-depth: 0` für Git-Historie) nutzen, die Tests ausführen, das Artefakt außerhalb des Repos (`%TEMP%`) auf Startfähigkeit und eingebettete Metadaten prüfen und Binary + `.sha256` automatisch veröffentlichen.
- **Kein Blind-Vertrauen in den Build:** Nach Änderungen an Build- oder Packaging-Konfigurationen den Build-Lauf ausführen und das erzeugte Artefakt auf Startfähigkeit und Metadaten-Anzeige prüfen.

## Wiederverwendbare Vorlagen & Skripte

- **High-DPI-Manifest (`.NET` & `PyInstaller`/`Tkinter`):** [app.manifest](./resources/app.manifest)
- **.NET MSBuild-Metadaten-Injektion:** [Directory.Build.props.tmpl](./resources/Directory.Build.props.tmpl)
- **GitHub Actions Release-Workflow (Python / `uv` / Windows 11):** [release-python-win11.yml.tmpl](./resources/release-python-win11.yml.tmpl)
- **Python `_build_info.py`-Generator (PEP 723):** [generate_build_info.py](./scripts/generate_build_info.py) (aus dem Skill-Verzeichnis per absolutem Pfad ausführen oder in `scripts/` des Zielprojekts kopieren: `uv run <pfad-zu>/generate_build_info.py --output <pfad>/_build_info.py`)

## Prüfablauf (Workflow)

1. **Build-Setup erfassen:** Projektdateien (`.csproj`, `pyproject.toml`, `.spec` / Build-Skripte) und vorhandene Versions-/Metadaten-Quellen prüfen.
2. **Metadaten & Packaging abgleichen:** Prüfen, ob Build-Nummer, Git-Hash und High-DPI-Einstellungen automatisiert und konsistent umgesetzt sind.
3. **Lücken schließen:** Fehlende Automatisierung, Fallback-Logik oder Packaging-Parameter direkt ergänzen.
4. **Build verifizieren:** Den Build-Lauf ausführen und prüfen, ob das erzeugte Artefakt valide Build-Metadaten (Version, Build-Nummer, Git-Hash) enthält und ohne Dev-Umgebung startet.
5. **Abschlussbericht liefern:** Zusammenfassen, wie Build-Metadaten erzeugt werden, welche Artefakte entstehen und welche manuellen Tests (Start des gebauten Pakets, 125 % / 150 % Skalierung, Kopieren der Build-Info) noch offen sind.
