---
name: win11-desktop-ui-audit
description: Prüft und gestaltet Windows-11-Desktop-Anwendungen (.NET/WinUI3/WPF und Python/PySide6/Tkinter) auf Layout-Struktur, aktive Navigationshervorhebung, Statusleiste mit kopierbarer Build-Info, nicht-blockierende asynchrone Ausführung sowie saubere Persistenz. Verwenden beim Erstellen, Erweitern oder Überprüfen von Desktop-Fenstern, Dialogen, Statusleisten oder asynchronen UI-Operationen.
---

# Win11 Desktop UI & Traceability Skill

Verwende diesen Skill beim Erstellen, Erweitern oder Überprüfen von Windows-11-Desktop-Tools auf Basis von .NET (WinUI 3, WPF) oder Python (PySide6 / Qt 6, Tkinter / ttk).

## Wann anwenden

- Neues Hauptfenster, neue Ansicht oder neuer Dialog wird angelegt.
- Eine Statusleiste, Versions-/Build-Anzeige oder ein Info-Dialog wird implementiert oder geändert.
- Langlaufende Operationen (Datei-/Netzwerk-I/O, Parsing, Build-/Scan-Jobs, API-Calls) werden in die UI integriert.
- Vor Abschluss eines Arbeitspakets als verbindlicher Qualitäts-Check.

## Prüfregeln (Must / Must-Not)

### 1. Layout & Windows-11-Konformität

- **Dreiteiliges Grid prüfen:** Linke Navigation (einklappbar, max. 5–7 Top-Level-Punkte), Hauptarbeitsbereich (einheitliches Padding `16px` oder `24px`, Elementabstand `8px` oder `12px`) und untere Statusleiste (`24–28px` logische Höhe) müssen vorhanden sein.
- **Aktiver Navigationszustand:** Der aktuell aktive Navigationspunkt muss sowohl im ausgeklappten als auch im eingeklappten Zustand eindeutig erkennbar sein (Win11-typischer linker Akzentbalken + getönter Hintergrund + fette Schrift/Akzentfarbe; nicht nur Fettdruck).
- **Resizing & High-DPI:** Fenster muss bis `1024x768 px` ohne abgeschnittene Kernbedienelemente skalieren. High-DPI (`PerMonitorV2` in .NET, Qt 6 High-DPI in PySide6, `SetProcessDpiAwarenessContext(-4)` + DPI-skalierte fixe Höhen in Tkinter) darf nicht deaktiviert oder durch feste Pixel-Überlagerungen ausgehebelt werden.
- **Typografie & Theme:** Systemschriftart (z. B. `Segoe UI Variable`) verwenden; IDs, Pfade, Logs, Hashes und Build-Nummern in Monospace (`Cascadia Mono` / `Consolas`) darstellen. Für Flächen/Chrome System- bzw. Theme-Tokens statt hartcodierter Farben nutzen; semantische Akzent-/Statusfarben kontrastgeprüft einsetzen.
- **Aktionshierarchie:** Maximal eine Primary Action pro Ansicht; Inline-Validierung unter Eingabefeldern bevorzugen.

### 2. Statusleiste & Build-Nachverfolgbarkeit

- **Sichtbare Build-Info:** In der Statusleiste muss Version, Build-Nummer und idealerweise Git-Commit-Hash (z. B. `v1.2.0 • Build 2026.11.28.1 • 9f8e7d6`) dauerhaft sichtbar sein.
- **Copy-to-Clipboard:** Ein Klick auf die Build-Info in der Statusleiste (sowie ein „Systeminfo kopieren“-Button im Info-Dialog) muss die Metadaten inkl. Runtime-Version (.NET / Python) in die Zwischenablage kopieren.
- **Umgebungs- / Profil- & Log-Bezug:** Umgebung bzw. Profil nur dann als UI-Auswahl anbieten, wenn es funktional unterschiedliche Ziele oder isolierte Datenbestände steuert (z. B. `PROD`/`TEST`/`LOCAL` bei Backend-Anbindung oder `Home`/`Lab`/`Office` als getrennte Profile); ansonsten nicht als bedeutungsloses UI-Element anzeigen. Beim Start Runtime-, Build- und Profil-/Umgebungsdaten in das Log schreiben.

### 3. Async-Pattern (UI-Thread schützen)

- **Keine blockierenden Aufrufe im UI-Thread:** Synchrone Warteaufrufe (`.Result`, `.Wait()`, `Thread.Sleep()`, `time.sleep()` oder lange Schleifen im Main/UI-Thread) sind unzulässig.
- **Stack-konforme Asynchronität:**
  - **.NET:** `async`/`await` mit `IProgress<T>` und `CancellationToken` verwenden; UI-Updates nur über den Dispatcher/UI-Kontext.
  - **Python (PySide6):** `QThread` / `QRunnable` + `QThreadPool` oder `asyncio` mit Signal/Slot-Entkopplung nutzen; Widget-Mutationen nur im Main-Thread ausführen.
  - **Python (Tkinter / ttk):** Hintergrund-`threading.Thread` (Daemon) nutzen und sämtliche Widget-Updates über `root.after(0, ...)` in den UI-Thread marshallen.
- **Laufzeit-Feedback:** Operationen über ca. 300 ms erhalten einen Ladeindikator oder Fortschrittsbalken mit Abbruchmöglichkeit, während die auslösende Aktion gegen Doppelklick geschützt wird.

### 4. Konfiguration, Persistenz & Credentials
- Benutzerkonfigurationen, Datenbanken und rotierende Logdateien unter `%LocalAppData%\<AppName>\` (oder `%AppData%\<AppName>\`) ablegen, nicht im Programmordner. Beim Umstellen bestehender Apps auf `%LocalAppData%` eine einmalige, verlustfreie Migration vorhandener Dateien aus dem Programmordner vorsehen.
- Fenstergröße, -position, letzte Pfade und (falls vorhanden) das aktive Profil bzw. die Zielumgebung sauber persistieren; korrupte Dateien abfangen (optional als `.corrupt` sichern) und auf Defaults zurückfallen lassen.
- **Sichere Credential-Speicherung:** Passwörter, Tokens und API-Keys niemals im Klartext, per Base64 oder mit hartcodierten Schlüsseln in Konfigurationsdateien speichern. Stattdessen OS-geschützte Ablage nutzen: **Windows Credential Manager** (Python: `keyring`; .NET Packaged/MSIX: `PasswordVault`; .NET Unpackaged: Credential Manager oder **DPAPI** `ProtectedData.Protect` mit `DataProtectionScope.CurrentUser`).
- **Credential-Hygiene in UI & Laufzeit:** Eingabefelder maskieren (`PasswordBox`, `QLineEdit.Password`, Tkinter `show="*"`), Keys nach App und Profil/Umgebung trennen (`<AppName>:<Profile>:<Key>`), Secrets niemals in Logs/Dialogen/Clipboard ausgeben, Löschen/Abmelden ermöglichen und fehlende oder nicht entschlüsselbare Credentials sauber durch erneute Anmeldung abfangen.
- Konfigurations- und Logpfad im Info-Dialog sichtbar machen und schnelles Öffnen der jeweiligen Ordner ermöglichen.

## Wiederverwendbare Vorlagen & Beispiele

- **Statusleiste, Clipboard & Start-Log Format:** [system-info-format.md](./resources/system-info-format.md)
- **Windows-11-Credential-Speicherung & UI-Hygiene (.NET & Python):** [credentials-win11.md](./resources/credentials-win11.md)
- **PySide6 Async-Worker-Referenz (`QThread` + `QObject`):** [async_worker_pyside6.py](./examples/async_worker_pyside6.py)
- **Tkinter Async-Worker-Referenz (`threading.Thread` + `root.after`):** [async_worker_tkinter.py](./examples/async_worker_tkinter.py)

## Prüfablauf (Workflow)

1. **Ist-Zustand erfassen:** Relevante UI-Dateien, ViewModels/Worker, Statusleiste, Persistenz-/Logpfade und Versions-/Build-Quelle im Workspace lokalisieren.
2. **Regeln abgleichen:** Layout (inkl. aktivem Navigationszustand), Statusleiste/Build-Info, Async-Pattern und Konfiguration/Persistenz gegen die obigen Punkte prüfen.
3. **Abweichungen beheben:** Gefundene Verstöße direkt im Code korrigieren (inkl. sauberer Trennung von UI- und Worker-Logik).
4. **Abschlussbericht liefern:** Kurz auflisten, was geprüft wurde, welche Mängel behoben wurden und welche Punkte ggf. manuell am laufenden Fenster (125 % / 150 % DPI, Dark/Light-Mode, Abbruchverhalten) getestet werden sollten.
